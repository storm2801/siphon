# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Security

- Repository hardening: branch protection on `main`, required CI checks,
  secret scanning and push protection, Dependabot security updates, and a
  pinned CI workflow with least-privilege permissions.
- New `tests/security.sh` offline checks: no tracked secrets, no `eval`,
  strict mode, and secret-safe `.gitignore`.
- `.github/CODEOWNERS` and `.github/dependabot.yml` added.

## [3.2.0] - 2026-12-14

### Added

- Multi-link input: paste several URLs separated by spaces or glued together
  in one line. Siphon detects every link and downloads them one after another,
  in both the interactive prompt and the command line.
- `--print-urls TEXTO`: prints the URLs detected in a line of text and exits.
  Useful to check how a pasted block is parsed.

### Changed

- The interactive prompt now accepts one or many links, including from the
  clipboard.

## [3.1.0] - 2026-12-14

### Added

- `--cookies-login`: opens Chrome with a private profile, waits for a YouTube
  login, and saves a Netscape `cookies.txt` in `~/.local/state/siphon/`.
  Cookies are extracted over the DevTools protocol, so recent macOS Chrome
  cookie encryption (`v11`) is not a problem.
- `--forget-cookies`: deletes the saved session.
- Saved cookies are reused automatically when no other cookie source is given.
- `--doctor` now reports the cookie source, its age, and PO token provider status.
- `SIPHON_LOGIN_TIMEOUT` to control how long `--cookies-login` waits.

### Changed

- 403 and sign-in errors now suggest `siphon --cookies-login` instead of asking
  for Full Disk Access or a manual browser export.
- The pre-download summary shows which session is in use.

### Fixed

- Echo the correct guidance when a browser cookie database is unreadable or
  missing, instead of a generic message.

## [3.0.0] - 2026-12-13

### Added

- Resilient playlist engine: retries, fragment concurrency, throttling detection,
  per-item error isolation, and 2–6 second pauses between playlist items.
- Resume archive (`.siphon-archive.txt`) for playlists and batch jobs.
- Disk-space estimation and a hard free-space check before large downloads.
- `--dry-run`, `--doctor`, `--archive`, `--no-archive`, `--retries`,
  `--concurrent-fragments`, `--cookies`, and `--cookies-from-browser`.
- Extended `~/.siphonrc` with network, archive, cookie, and notification settings.
- Per-run logs and a download history under `~/.local/state/siphon`.
- Download lock to prevent two instances from writing the same archive.
- Private, owner-only state and log directories.
- Update and installer validation with `bash -n` and a shebang check.
- Packaging smoke tests and a `Makefile`.
- `SECURITY.md` and a rewritten README.

### Fixed

- Unbound `vf` and `af` variables in the duplicate-file check.
- Playlist downloads stopping on the first failed item.
- Existing output files being re-downloaded or overwritten.
- Predictable `/tmp` file names replaced with a private `mktemp -d` directory.
- AppleScript notification injection through filenames.
- Duplicate TOTALS and misleading success counts in batch mode.
- Broken `--update` when the remote file was not a valid script.
- Installer leaving a partial binary if the download was interrupted.
- Broken PATH detection in the installer.

### Changed

- Minimum supported version is now documented as Bash 3.2.
- Batch mode treats playlist URLs as playlists instead of single videos.
- URL validation rejects non-HTTP schemes and control characters.
- README restructured around heavy playlists and recovery.

## [1.6.0] - 2026-11-20

### Added

- Exact file path shown after each download
- macOS system notification on completion
- Download log at ~/.siphon_log
- siphon --update for self-update
- Existing files never overwritten silently

### Changed

- Batch mode logs each file and notifies at the end
- Version bumped to 1.6.0

## [1.5.0] - 2026-11-12

### Added

- Siphon.command - double-click launcher for macOS
- install.sh now supports curl | bash installation
- AUTHORS.md with creator credit
- CONTRIBUTING.md with contribution guidelines
- GitHub issue templates for bug reports and feature requests

### Changed

- README restructured: quick start first, advanced usage at the bottom
- Version bumped to 1.5.0

## [1.4.0] — 2026-11-11

### Added

- Environment variables: SIPHON_MODE, SIPHON_QUALITY, SIPHON_CONTAINER, SIPHON_SUBS, SIPHON_AUDIO
- Prompts are skipped automatically when the matching env var is set
- GitHub Actions ShellCheck workflow on every push
- ShellCheck badge in README


## [1.3.0] — 2026-11-11

### Added

- Batch mode: `siphon --batch urls.txt` downloads every URL in a text file

## [1.2.0] — 2026-11-11

### Added

- Clipboard fallback: pressing Enter on the URL prompt pulls the URL from the clipboard (`pbpaste`)
- ETA and transfer speed shown next to the percentage in the progress bar

### Changed

- Progress bar clears trailing characters when speed or ETA become unknown
- URL prompt hint now reads `[Enter = portapapeles]`

## [1.1.0] — 2026-11-09

### Added

- Multi-platform support: Instagram, TikTok, Facebook, X, Reddit, Vimeo, Twitch, SoundCloud, Dailymotion
- Platform detection shown in the summary header
- `install.sh` script for clone-and-install flow
- Status badges in README
- MIT license

### Changed

- Progress bar rewritten: one bar per stream, percentage never decreases
- Quality detection now queries the actual video before offering choices
- Ctrl+C kills `yt-dlp` and cleans temp files
- Banner capitalized to **Siphon**

### Fixed

- URL prompt no longer leaks into the download argument
- Bash 3.2 compatibility (removed `${var^^}` syntax)

## [1.0.0] — 2026-11-09

### Added

- Initial release
- YouTube support with real quality detection
- Video (MP4/MKV) and audio (MP3/WAV/M4A) modes
- Subtitle embedding and sidecar `.srt` export
- Playlist support
- Interactive menu UI with color and clean progress bar
- Ctrl+C cancellation

[Unreleased]: https://github.com/storm2801/siphon/compare/v1.6.0...HEAD
[1.6.0]: https://github.com/storm2801/siphon/compare/v1.5.0...v1.6.0
[1.5.0]: https://github.com/storm2801/siphon/compare/v1.4.0...v1.5.0
[1.4.0]: https://github.com/storm2801/siphon/compare/v1.3.0...v1.4.0
[1.3.0]: https://github.com/storm2801/siphon/compare/v1.2.0...v1.3.0
[1.2.0]: https://github.com/storm2801/siphon/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/storm2801/siphon/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/storm2801/siphon/releases/tag/v1.0.0
