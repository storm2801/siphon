<img width="100%" src="https://capsule-render.vercel.app/api?type=waving&color=0:4D6BFE,100:6E8FFF&height=220&section=header&text=Siphon&fontSize=96&fontColor=ffffff&animation=fadeIn&fontAlignY=40&desc=Draw%20the%20media%20you%20want%2C%20clean.&descAlignY=62&descSize=20" alt="Siphon" />

<div align="center">

**Draw the media you want, clean.**

A terminal downloader for macOS and Linux. Paste a link, pick what you want, and watch it land.

[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-macOS%20%7C%20Linux-lightgrey.svg)](#requirements)
[![Shell](https://img.shields.io/badge/shell-bash%203.2%2B-4EAA25.svg)](siphon)
[![CI](https://github.com/storm2801/siphon/actions/workflows/shellcheck.yml/badge.svg)](https://github.com/storm2801/siphon/actions/workflows/shellcheck.yml)
[![Security](https://img.shields.io/badge/security-policy-4D6BFE.svg)](SECURITY.md)
[![Version](https://img.shields.io/badge/version-3.2.0-4D6BFE.svg)](CHANGELOG.md)

[Quick start](#quick-start) · [Heavy playlists](#heavy-playlists) · [Options](#options) · [Troubleshooting](#troubleshooting) · [Changelog](CHANGELOG.md)

</div>

---

## What it does

Siphon is a small, careful frontend for [yt-dlp](https://github.com/yt-dlp/yt-dlp) and [ffmpeg](https://ffmpeg.org).

- **Multi-platform:** YouTube, Instagram, TikTok, Facebook, X, Reddit, Vimeo, Twitch, SoundCloud, and anything else yt-dlp supports.
- **Video or audio:** MP4/MKV video, or MP3/WAV/M4A audio.
- **Real quality detection:** checks the video first, so the menu only lists resolutions that exist.
- **Subtitles:** download `.srt` files or embed them in the video.
- **Playlists that survive:** resume after a crash, skip completed items, retry failures, and continue when one video is broken.
- **No silent overwrites:** existing files are respected.
- **Logs and diagnostics:** per-run logs, a download history, and `siphon --doctor`.

---

## Quick start

### macOS — one line

```bash
curl -fsSL https://raw.githubusercontent.com/storm2801/siphon/main/install.sh | bash
```

Open a new terminal, then run:

```bash
siphon
```

### Linux — install dependencies first

```bash
# Debian / Ubuntu / Mint
sudo apt update && sudo apt install -y yt-dlp ffmpeg

# Fedora / RHEL
sudo dnf install -y yt-dlp ffmpeg

# Arch / Manjaro
sudo pacman -S --noconfirm yt-dlp ffmpeg

# openSUSE
sudo zypper install -y yt-dlp ffmpeg
```

Then install Siphon:

```bash
curl -fsSL https://raw.githubusercontent.com/storm2801/siphon/main/install.sh | bash
source ~/.bashrc
siphon
```

### From source

```bash
git clone https://github.com/storm2801/siphon.git
cd siphon
bash install.sh
source ~/.zshrc   # or ~/.bashrc
```

The installer puts the binary in `~/bin/siphon`, adds `~/bin` to your shell's `PATH`, and verifies the script before installing it.

### Double-click (macOS)

Download [`Siphon.command`](https://raw.githubusercontent.com/storm2801/siphon/main/Siphon.command), right-click it, choose **Open**, and confirm once. It installs Siphon and opens the interactive downloader.

---

## Usage

Interactive:

```bash
siphon
```

Paste a URL, choose video or audio, quality, and container. Press `q` at the URL prompt to exit. Press Enter with an empty prompt to use the URL in your clipboard.

Several links at once — separated by spaces or glued together:

```bash
siphon "https://youtu.be/ID1 https://youtu.be/ID2"
siphon "https://youtu.be/ID1https://youtu.be/ID2"
```

Siphon detects every link and downloads them one after another.

Check how a pasted block is parsed:

```bash
siphon --print-urls "https://youtu.be/ID1 https://youtu.be/ID2"
```

One URL without prompts:

```bash
siphon -y --quality 1080 "https://youtu.be/VIDEO_ID"
```

Audio:

```bash
siphon --audio-format wav --dest ~/Music "https://youtu.be/VIDEO_ID"
```

Subtitles:

```bash
siphon --subs es "https://youtu.be/VIDEO_ID"          # .srt files
siphon --subs es-embed "https://youtu.be/VIDEO_ID"    # embedded
```

Dry run — show the exact yt-dlp command, download nothing:

```bash
siphon --dry-run -y --quality 1080 "URL"
```

Diagnostics:

```bash
siphon --doctor
siphon --show-config
```

---

## Heavy playlists

Siphon is designed for large jobs: dozens of long videos, slow connections, and videos that fail halfway.

Download a playlist URL directly:

```bash
siphon -y --quality 1080 "https://www.youtube.com/playlist?list=PLAYLIST_ID"
```

Or a file with one URL per line:

```bash
siphon --batch urls.txt -y --quality 1080
```

For a **51-video playlist where each video is 2+ hours**, this is the recommended command:

```bash
siphon -y --quality 1080 \
  --cookies-from-browser safari \
  "https://www.youtube.com/playlist?list=PLAYLIST_ID"
```

Why it is safe to leave running:

| Protection | What it does |
|---|---|
| `--download-archive` | Records completed videos in `$DEST/.siphon-archive.txt`. Re-running skips them. |
| Resume | `.part` files continue from where they stopped. |
| Retries | 15 network retries, 15 fragment retries, 5 extractor retries, with backoff. |
| `--concurrent-fragments 4` | Downloads four fragments in parallel for faster long videos. |
| `--throttled-rate 100K` | Detects YouTube throttling and re-extracts the stream. |
| `--ignore-errors` | One broken video does not stop the other 50. |
| Sleep between items | 2–6 seconds between playlist entries to reduce rate-limit errors. |
| Disk check | Warns or stops if the estimated size does not fit. |
| Lock file | Prevents two Siphon downloads from writing the same archive at once. |
| Per-run log | Full yt-dlp output in `~/.local/state/siphon/runs/`. |

If the download stops for any reason, run the **same command again**. Completed videos are skipped and partial videos continue.

### Cookies (YouTube bot check or 403)

YouTube sometimes asks for sign-in with `Sign in to confirm you're not a bot`, or rejects the media URL with `HTTP Error 403` even though metadata works. Both mean YouTube wants an authenticated session.

The simplest fix is one command:

```bash
siphon --cookies-login
```

Siphon opens Chrome with a private profile, you sign in to YouTube once, and Siphon saves the session to `~/.local/state/siphon/cookies.txt` with mode `600`. Later runs reuse it automatically; no extra flag is needed.

Why not `--cookies-from-browser chrome`: recent Chrome on macOS encrypts its cookie database with an app-bound key (`v11`) that yt-dlp cannot decrypt. `--cookies-login` asks Chrome over the DevTools protocol instead, so the encryption is irrelevant.

If you prefer another browser, where the cookie database is readable:

```bash
siphon --cookies-from-browser safari "URL"
siphon --cookies-from-browser firefox "URL"
```

Or export a Netscape `cookies.txt` yourself:

```bash
siphon --cookies ~/cookies.txt "URL"
```

Cookies expire. If the 403 returns, run `siphon --cookies-login` again. To delete the stored session:

```bash
siphon --forget-cookies
```

### Disk space

A 2-hour 1080p video can be 2–4 GB. A 51-video playlist can easily exceed 100 GB. Siphon estimates the total size before starting and checks free space. If you really want to ignore the check:

```bash
SIPHON_FORCE=1 siphon --batch urls.txt -y --quality 1080
```

---

## Options

```
siphon [options] [URL...]
siphon --batch FILE
siphon --batch - < urls.txt
```

| Option | Description |
|---|---|
| `--batch FILE` | Download every URL in `FILE` (`-` reads stdin). |
| `-y, --yes` | Do not ask; use config/defaults. |
| `--mode video\|audio` | Download type. |
| `--quality best\|2160\|1440\|1080\|720\|480\|360\|240\|180\|144` | Maximum video height. |
| `--container mp4\|mkv` | Video container. |
| `--subs none\|es\|es-embed\|en\|en-embed\|both\|both-embed` | Subtitle mode. |
| `--audio-format mp3\|wav\|m4a` | Audio format (implies audio mode). |
| `--dest DIR` | Download directory. |
| `--archive PATH` | Resume archive path, `auto`, or `off`. |
| `--no-archive` | Disable the resume archive. |
| `--cookies-from-browser BROWSER` | Read cookies from a browser. |
| `--cookies FILE` | Read cookies from a Netscape file. |
| `--cookies-login` | Open Chrome, save a YouTube session, reuse it later. |
| `--forget-cookies` | Delete the saved session. |
| `--limit-rate RATE` | Limit bandwidth, for example `5M`. |
| `--extractor-args ARGS` | Extra yt-dlp extractor arguments. |
| `--playlist-items RANGE` | Only those playlist entries, e.g. `1-10,15,20-`. |
| `--retries N` | Network retries per download. |
| `--concurrent-fragments N` | Parallel fragments per video. |
| `--dry-run` | Print the yt-dlp command and exit. |
| `--doctor` | Check dependencies, paths, space, and logs. |
| `--init` | Create `~/.siphonrc`. |
| `--show-config` | Show the effective configuration. |
| `--update` | Update the installed script from GitHub. |
| `-h, --help` | Help. |
| `-v, --version` | Version. |

Environment variables: `SIPHON_DEST`, `SIPHON_MODE`, `SIPHON_QUALITY`, `SIPHON_CONTAINER`, `SIPHON_SUBS`, `SIPHON_AUDIO`, `SIPHON_ARCHIVE`, `SIPHON_COOKIES_FROM_BROWSER`, `SIPHON_COOKIES`, `SIPHON_LOGIN_TIMEOUT`, `SIPHON_RETRIES`, `SIPHON_CONCURRENT_FRAGMENTS`, `SIPHON_SLEEP_INTERVAL`, `SIPHON_MAX_SLEEP_INTERVAL`, `SIPHON_LIMIT_RATE`, `SIPHON_THROTTLED_RATE`, `SIPHON_EXTRACTOR_ARGS`, `SIPHON_DEBUG`, `SIPHON_FORCE`, `SIPHON_NO_LOCK`, `NO_COLOR`.

---

## Configuration

Create a config file:

```bash
siphon --init
```

Then edit `~/.siphonrc`:

```ini
dest=~/Downloads
mode=video
quality=1080
container=mp4
subs=es
archive=auto
cookies_from_browser=safari
retries=15
concurrent_fragments=4
sleep_interval=2
max_sleep_interval=6
```

Every key is optional. Command-line flags override the file. Environment variables override the file too.

Show what Siphon will actually use:

```bash
siphon --show-config
```

---

## Files

| Path | Purpose |
|---|---|
| `~/Downloads` | Default downloads. |
| `$DEST/.siphon-archive.txt` | Completed playlist/batch items for resume. |
| `~/.siphonrc` | Optional configuration. |
| `~/.local/state/siphon/runs/` | Full yt-dlp log per run. |
| `~/.local/state/siphon/downloads.log` | Download history (URL, file, timestamp). |
| `~/.local/state/siphon/siphon.log` | Program events. |
| `~/.local/state/siphon/lock/` | Temporary download lock. |
| `~/.local/state/siphon/cookies.txt` | Saved YouTube session from `--cookies-login` (mode `600`). |
| `~/.local/state/siphon/chrome-profile/` | Private Chrome profile used only by `--cookies-login` (mode `700`). |

Sensitive files are created with owner-only permissions (`600` for logs, `700` for directories).

---

## Troubleshooting

| Symptom | Fix |
|---|---|
| `Sign in to confirm you're not a bot` | `siphon --cookies-login` (one time), or `--cookies-from-browser safari "URL"`. |
| `HTTP Error 403` | `siphon --cookies-login`. If it persists, change network or use a VPN: YouTube can flag CGNAT and VPN IP ranges. |
| `HTTP Error 429` | Lower concurrency and increase sleep: `SIPHON_CONCURRENT_FRAGMENTS=1 SIPHON_SLEEP_INTERVAL=5 siphon ...` |
| Download stops at 100% | ffmpeg is merging a long video; wait. A 2-hour video can take minutes to merge. |
| `Requested format is not available` | Try `--quality 720` or `--quality best`. |
| Disk full | Free space, lower quality, or use `--dest` on another drive. |
| Playlist skips a video you deleted | Remove its line from `$DEST/.siphon-archive.txt`, or use `--no-archive`. |
| Need details | Re-run with `SIPHON_DEBUG=1`. Logs are in `~/.local/state/siphon/runs/`. |
| Check the install | `siphon --doctor`. |

Update yt-dlp regularly. YouTube changes often; most extraction errors disappear after an update:

```bash
yt-dlp -U
```

---

## Requirements

- macOS 11+ or a modern Linux distribution.
- Bash 3.2 or newer (the default macOS Bash works).
- `yt-dlp` and `ffmpeg` in `PATH`.
- `python3` is optional; it improves quality detection. Without it, Siphon falls back to yt-dlp metadata queries.
- `curl` is needed for installation and `--update`.

Siphon is a wrapper. It does not bypass DRM or access private content. Respect copyright and each platform's terms.

---

## Security

- No `eval`, no shell injection from URLs or config values.
- URL scheme validation (`http`/`https` only).
- Temporary files live in a private `mktemp -d` directory.
- Logs and state directories are owner-only.
- The updater downloads to a temporary file, validates it with `bash -n` and a shebang check, then replaces the binary atomically.
- The installer validates the downloaded script before installing it.
- Notification text is escaped before being passed to AppleScript.

To report a security issue, see [SECURITY.md](SECURITY.md).

---

## Uninstall

```bash
bash install.sh --uninstall
```

Or manually:

```bash
rm ~/bin/siphon
```

Then remove the `# siphon` block from `~/.zshrc` or `~/.bashrc`. Your downloads, logs, and `~/.siphonrc` are not deleted.

---

## License

[MIT](LICENSE) © 2026 [storm2801](https://github.com/storm2801).

Built on top of [yt-dlp](https://github.com/yt-dlp/yt-dlp) and [ffmpeg](https://ffmpeg.org).
