//! Fullscreen overlay notification shown when Claude Code finishes responding.
//!
//! Cross-platform (macOS + Linux/X11) rewrite of the original AppKit overlay,
//! built on eframe (egui + winit). Covers the active screen with a dark
//! translucent overlay and a centered message, plays the system notification
//! sound, and dismisses on any key or click (or after an optional timeout).

use std::time::{Duration, Instant};

use eframe::egui;
use fs2::FileExt;

const DEFAULT_MESSAGE: &str = "Ready for input";
const ACCENT: egui::Color32 = egui::Color32::from_rgb(217, 140, 51); // 0.85 / 0.55 / 0.20

struct Args {
    message: String,
    timeout: Option<u64>,
}

fn parse_args() -> Option<Args> {
    let mut message = DEFAULT_MESSAGE.to_string();
    let mut timeout: Option<u64> = None;
    let mut args = std::env::args().skip(1);
    while let Some(arg) = args.next() {
        match arg.as_str() {
            "-m" | "--message" => {
                if let Some(v) = args.next() {
                    message = v;
                }
            }
            "-t" | "--timeout" => {
                if let Some(v) = args.next() {
                    if let Ok(secs) = v.parse::<u64>() {
                        timeout = Some(secs);
                    }
                }
            }
            "-h" | "--help" => {
                println!(
                    "Usage: claude-code-done-overlay [options]\n  \
                     -m, --message <text>    Message to display (default: \"{DEFAULT_MESSAGE}\")\n  \
                     -t, --timeout <sec>     Auto-dismiss after N seconds (default: manual dismiss)\n  \
                     -h, --help              Show this help"
                );
                return None;
            }
            _ => {}
        }
    }
    Some(Args { message, timeout })
}

/// Acquire a single-instance lock. Returns the held file handle on success, or
/// `None` if another overlay is already showing (caller should exit quietly).
fn acquire_lock() -> Option<std::fs::File> {
    let path = std::env::temp_dir().join("claude-code-done-overlay.lock");
    let file = std::fs::OpenOptions::new()
        .create(true)
        .write(true)
        .truncate(true)
        .open(path)
        .ok()?;
    match file.try_lock_exclusive() {
        Ok(()) => Some(file),
        Err(_) => None,
    }
}

struct OverlayApp {
    message: String,
    deadline: Option<Instant>,
    // Number of initial frames during which we keep grabbing keyboard focus —
    // a window launched from a background process is often not made key, so a
    // single Focus request can be missed.
    focus_frames: u32,
    // Kept alive for the lifetime of the process so the lock is not released early.
    _lock: std::fs::File,
}

impl OverlayApp {
    fn new(message: String, timeout: Option<u64>, lock: std::fs::File) -> Self {
        play_sound();
        Self {
            message,
            deadline: timeout.map(|s| Instant::now() + Duration::from_secs(s)),
            focus_frames: 10,
            _lock: lock,
        }
    }
}

/// Play the notification sound, matching the OS. Best-effort, non-blocking,
/// non-fatal — spawns a player process and returns immediately.
fn play_sound() {
    #[cfg(target_os = "macos")]
    {
        let _ = std::process::Command::new("afplay")
            .arg("/System/Library/Sounds/Ping.aiff")
            .spawn();
    }
    #[cfg(not(target_os = "macos"))]
    {
        // Try common Linux sound players; ignore if none are present.
        let candidates: [(&str, &[&str]); 2] = [
            ("canberra-gtk-play", &["-i", "message"]),
            (
                "paplay",
                &["/usr/share/sounds/freedesktop/stereo/message.oga"],
            ),
        ];
        for (cmd, cmd_args) in candidates {
            if std::process::Command::new(cmd)
                .args(cmd_args)
                .spawn()
                .is_ok()
            {
                break;
            }
        }
    }
}

/// Load the platform's native UI font so text matches the OS — egui's bundled
/// font otherwise looks foreign. Best-effort; on failure egui keeps its default.
fn install_fonts(ctx: &egui::Context) {
    #[cfg(target_os = "macos")]
    let path = "/System/Library/Fonts/SFNS.ttf";
    #[cfg(not(target_os = "macos"))]
    let path = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf";

    if let Ok(bytes) = std::fs::read(path) {
        let mut fonts = egui::FontDefinitions::default();
        fonts
            .font_data
            .insert("system".to_owned(), egui::FontData::from_owned(bytes));
        if let Some(family) = fonts.families.get_mut(&egui::FontFamily::Proportional) {
            family.insert(0, "system".to_owned());
        }
        ctx.set_fonts(fonts);
    }
}

impl eframe::App for OverlayApp {
    fn clear_color(&self, _visuals: &egui::Visuals) -> [f32; 4] {
        // The dark tint is applied here (uniform, known alpha) rather than via a
        // semi-transparent panel fill — over a transparent window an egui fill
        // composites much lighter than its nominal alpha. ~0.90 matches the
        // look of the original AppKit overlay.
        [0.0, 0.0, 0.0, 0.95]
    }

    fn update(&mut self, ctx: &egui::Context, _frame: &mut eframe::Frame) {
        // Pull keyboard focus to the overlay for the first few frames, so key
        // presses dismiss it (a background-launched window is often not key).
        if self.focus_frames > 0 {
            self.focus_frames -= 1;
            ctx.send_viewport_cmd(egui::ViewportCommand::Focus);
        }

        // Dismiss on any key press or pointer click.
        let dismissed = ctx.input(|i| {
            i.pointer.any_pressed()
                || i.events
                    .iter()
                    .any(|e| matches!(e, egui::Event::Key { pressed: true, .. }))
        });
        let timed_out = self.deadline.is_some_and(|d| Instant::now() >= d);
        if dismissed || timed_out {
            ctx.send_viewport_cmd(egui::ViewportCommand::Close);
            return;
        }

        // No panel fill — the dark tint comes from clear_color above.
        egui::CentralPanel::default()
            .frame(egui::Frame::none())
            .show(ctx, |ui| {
                let avail = ui.available_height();
                ui.vertical_centered(|ui| {
                    ui.spacing_mut().item_spacing.y = 16.0;
                    ui.add_space(avail * 0.32);

                    // Accent icon — orange ring + filled center dot, drawn (not a
                    // glyph) so it renders regardless of fonts.
                    let (rect, _) =
                        ui.allocate_exact_size(egui::vec2(56.0, 56.0), egui::Sense::hover());
                    let center = rect.center();
                    ui.painter()
                        .circle_stroke(center, 20.0, egui::Stroke::new(4.0, ACCENT));
                    ui.painter().circle_filled(center, 8.0, ACCENT);

                    ui.label(
                        egui::RichText::new("Claude Code")
                            .size(42.0)
                            .strong()
                            .color(egui::Color32::WHITE),
                    );
                    if !self.message.is_empty() {
                        ui.label(
                            egui::RichText::new(&self.message)
                                .size(24.0)
                                .color(egui::Color32::from_white_alpha(217)),
                        );
                    }
                    ui.add_space(8.0);
                    ui.label(
                        egui::RichText::new("Press any key or click to dismiss")
                            .size(14.0)
                            .color(egui::Color32::from_white_alpha(128)),
                    );
                });
            });

        // Keep polling so key/click/timeout are handled promptly.
        ctx.request_repaint_after(Duration::from_millis(80));
    }
}

fn main() -> eframe::Result<()> {
    let Some(args) = parse_args() else {
        return Ok(());
    };

    // Single-instance guard: if an overlay is already showing, exit quietly.
    let Some(lock) = acquire_lock() else {
        return Ok(());
    };

    let options = eframe::NativeOptions {
        // NOTE: do NOT use with_fullscreen(true) — on macOS that triggers
        // native fullscreen, which slides the overlay into its own Space
        // instead of covering the current screen in place. A borderless,
        // maximized, always-on-top window covers the active screen in place.
        viewport: egui::ViewportBuilder::default()
            .with_maximized(true)
            .with_decorations(false)
            .with_transparent(true)
            .with_window_level(egui::WindowLevel::AlwaysOnTop)
            .with_active(true),
        ..Default::default()
    };

    eframe::run_native(
        "Claude Code",
        options,
        Box::new(move |cc| {
            install_fonts(&cc.egui_ctx);
            Ok(Box::new(OverlayApp::new(args.message, args.timeout, lock)))
        }),
    )
}
