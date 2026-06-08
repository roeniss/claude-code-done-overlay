# Releasing

How to cut a new version. **Follow every step — skipping the version bump or
the tag will silently break installs.**

## How distribution works (read this first)

On the first hook trigger, `scripts/notify.sh`:

1. reads the version from `.claude-plugin/plugin.json`,
2. downloads `claude-code-done-overlay-<target>` from the GitHub Release
   tagged **`v<version>`**,
3. verifies it against that release's `SHA256SUMS`,
4. caches it under `bin/` (falls back to `cargo build` only if the download
   or verification fails and a Rust toolchain is present).

Consequences:

- **The plugin version, the git tag, and a published Release must all match.**
  If `plugin.json` says `1.1.0` but there is no `v1.1.0` Release, every user
  gets a 404 and silently falls back to building from source.
- **The repository must be public.** On a private repo, anonymous
  `curl` of release assets returns 404, so users without a Rust toolchain get
  no overlay. (After flipping a repo to public, asset access can lag a few
  tens of seconds before it returns 200.)
- `claude plugin update` is **version-based** — bumping the version is what
  makes existing users pick up the new release.

## Release steps

1. **Bump the version in all three manifests to the same value** (e.g. `1.1.0`):
   - `.claude-plugin/plugin.json` → `"version"`
   - `.claude-plugin/marketplace.json` → `plugins[0].version`
   - `Cargo.toml` → `[package] version`

2. Commit and push to `main`:
   ```bash
   git add -A && git commit -m "Release v1.1.0" && git push origin main
   ```

3. **That's it.** The `release` workflow (`.github/workflows/release.yml`)
   triggers on the push, reads the version from `plugin.json`, and — if no
   release exists for it yet — builds the macOS universal binary
   (arm64 + x86_64 via `lipo`) and Linux `x86_64` / `aarch64` binaries,
   generates `SHA256SUMS`, and publishes the `v1.1.0` Release (creating the
   tag automatically). If the version already has a release, the workflow
   no-ops. Watch it:
   ```bash
   gh run watch "$(gh run list --workflow=release.yml -L1 --json databaseId --jq '.[0].databaseId')" --exit-status
   ```
   > Prefer to cut it by hand? Pushing a `v1.1.0` tag also triggers a release.

## Verify the release

```bash
# 1. All four assets present
gh release view v1.1.0 --json assets --jq '.assets[].name'
#    -> linux-aarch64, linux-x86_64, macos-universal, SHA256SUMS

# 2. Anonymous (unauthenticated) download works — i.e. repo is public
curl -fsSL -o /dev/null -w "HTTP %{http_code}\n" \
  https://github.com/roeniss/claude-code-done-overlay/releases/download/v1.1.0/SHA256SUMS

# 3. End-to-end: clear the cache and let the launcher fetch + verify + run
rm -f bin/claude-code-done-overlay-*
bash scripts/notify.sh   # should download, pass the checksum, and show the overlay
```

A successful run leaves a verified binary in `bin/` whose `shasum -a 256`
matches the entry in the release `SHA256SUMS`. If instead you get an arm64-only
binary built locally, the download/verification failed — re-check the version
match and repo visibility above.

## Notes

- `bin/` is a gitignored runtime cache; nothing in it is committed.
- The macOS asset is a true universal (fat) binary; `scripts/build.sh` only
  produces a host-arch binary, so it is for local dev/fallback, not releases.
