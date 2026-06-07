# Security Policy

## Supported Versions

This project follows a rolling release model: only the latest released version
receives security updates. Please upgrade to the newest release before
reporting an issue.

| Version | Supported |
| ------- | --------- |
| latest  | ✅        |
| older   | ❌        |

## Reporting a Vulnerability

Please report security issues **privately** via GitHub's
[Report a vulnerability](https://github.com/roeniss/claude-code-done-overlay/security/advisories/new)
(Security → Advisories) so a fix can be prepared before public disclosure.

Do **not** open a public issue for a suspected vulnerability.

What to include: affected version, platform, and clear reproduction steps.
You can expect an initial response within about a week.

## Binary Distribution & Supply Chain

This plugin does not ship a binary in the repository. On first use, the hook
script (`scripts/notify.sh`) downloads the prebuilt binary for your OS and
architecture from this project's **GitHub Releases** over HTTPS and verifies it
against the `SHA256SUMS` file published in the same release. If verification
fails, the binary is discarded and **not executed**; the script falls back to
building from source with a local Rust toolchain when available.

- Release binaries are built by the GitHub Actions workflow in
  `.github/workflows/release.yml` (no third-party build hosts).
- The downloaded binary is cached under the plugin's `bin/` directory.
- If you prefer to avoid the download entirely, build from source
  (`scripts/build.sh`) so the hook uses your locally compiled binary.

If you discover a checksum mismatch you cannot explain, or a release artifact
that does not match the source at its tag, please report it through the private
channel above.
