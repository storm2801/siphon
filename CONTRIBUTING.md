# Contributing

Thanks for helping improve Siphon.

## Requirements

- Bash 3.2 or newer (macOS default).
- `shellcheck`.
- `yt-dlp` and `ffmpeg` for manual testing.

## Local checks

Run everything before opening a pull request:

```bash
make check
```

That runs syntax checks, ShellCheck, and the smoke tests.

## Style

- Keep the script compatible with Bash 3.2. Avoid associative arrays, `mapfile`,
  and other Bash 4+ features.
- Use arrays for command arguments. Never build a shell command from untrusted
  values.
- Quote every expansion unless word splitting is intentional.
- Keep user-facing messages in Spanish for consistency with the current UI.
- Keep comments and documentation in English.
- Do not add a dependency without a fallback or a clear reason.

## Pull requests

- One focused change per pull request.
- Update `CHANGELOG.md` under `[Unreleased]`.
- Describe how you tested it. Mention the platform and the yt-dlp version.
- Do not include downloaded media, cookies, or logs containing personal data.

## Testing downloads

Use a short public video and a temporary destination:

```bash
siphon -y --dest /tmp/siphon-test --quality 360 "https://youtu.be/SHORT_VIDEO"
```

For playlist logic, a batch file with two short URLs is enough. Avoid large
downloads in pull request testing.
