---
name: Bug report
about: Something is broken
title: "[BUG] "
labels: bug
---

## What is broken

A short description.

## Steps to reproduce

1. Run `siphon` and paste: URL
2. Choose options
3. See error

## Environment

- OS and version:
- Siphon version (`siphon --version`):
- yt-dlp version (`yt-dlp --version`):
- ffmpeg version (`ffmpeg -version | head -1`):
- Install method (installer, source, other):

## Diagnostics

Paste the output of:

```bash
siphon --doctor
```

Remove any personal paths or URLs you do not want to share.

## Full error output

```
Paste error here
```

If the download failed, re-run with `SIPHON_DEBUG=1` and include the relevant
lines from `~/.local/state/siphon/runs/`.
