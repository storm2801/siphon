# Security Policy

## Supported versions

| Version | Supported |
|---|---|
| 3.x | Yes |
| 2.x and older | No |

## Reporting a vulnerability

Do not open a public issue for a security problem.

Use GitHub's private vulnerability reporting:

1. Open the repository Security tab.
2. Click **Report a vulnerability**.
3. Include the affected version, platform, and a minimal reproduction.

If private reporting is unavailable, contact the maintainer through the profile at
<https://github.com/storm2801>.

You can expect an acknowledgement within 7 days and a fix or mitigation plan
within 30 days for confirmed issues.

## Scope

Siphon is a Bash wrapper around `yt-dlp` and `ffmpeg`. Reports about the
following are in scope:

- Command injection through URLs, filenames, configuration values, or metadata.
- Unsafe temporary files or permissions.
- Update or installer integrity bypasses.
- Credential or cookie leakage in logs, notifications, or error output.
- Path traversal through output templates.

Reports about yt-dlp itself, YouTube access restrictions, or copyright should go
to the respective upstream project.

## Design notes

### Repository hardening

- `main` is protected: no force pushes, no branch deletion, and the CI checks
  (ShellCheck, smoke tests, security checks) must pass.
- Secret scanning and push protection are enabled, so a committed token or
  cookie is rejected before it lands.
- Dependabot tracks GitHub Actions updates and security advisories.
- CI workflows run with read-only permissions and pin every action to a commit
  SHA, so a moved tag cannot change what runs.
- `tests/security.sh` keeps the guarantees above from regressing.

### Code

- URLs must use `http` or `https`; control characters and whitespace are rejected.
- Configuration is parsed as plain `key=value`; values are never evaluated.
- Downloads run through an argument array, not a shell string.
- Temporary files use `mktemp -d` with mode `700`.
- State and logs use mode `700`/`600`.
- The updater and installer validate the downloaded script with `bash -n` and a
  shebang check before replacing the binary.
- Notification payloads are escaped before being passed to AppleScript.
