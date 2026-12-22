# Executable Shell Scripts for /bin/zsh

![Shell](https://img.shields.io/badge/Shell-zsh-blue?logo=gnu-bash&logoColor=white)
![License](https://img.shields.io/badge/License-Freeware-green)
![Platform](https://img.shields.io/badge/Platform-macOS-lightgrey?logo=apple&logoColor=white)
![Status](https://img.shields.io/badge/Status-Active-brightgreen)

Run these zsh scripts from the repository directory. If the directory is on
your PATH, omit `./`. Quote URLs and paths with spaces.

### Safe macOS cleanup

Start with a preview. The size report groups selected paths by category and
estimates allocated space using `du`. APFS sharing and snapshots affect actual
space recovered. External commands such as Homebrew and Docker are excluded.

```zsh
./cleanUp.zsh --dry-run --size --all-safe
./cleanUp.zsh -n --developer --developer-days 21 --size
./cleanUp.zsh --developer --developer-days 21
./cleanUp.zsh -n --archives --archive-days 180
./cleanUp.zsh -n --logs --log-days 60 --package-caches --cache-days 45
./cleanUp.zsh --help
```

Every run includes home-level metadata, shell history fragments and old crash
reports. Editor swap files are preserved. Run as your own user. Without
`--dry-run`, the script asks for confirmation unless you pass `--yes`.

| Option | Scope | Included in `--all-safe` |
| --- | --- | --- |
| `--logs` | User logs and crash reports older than 30 days | Yes |
| `--developer` | DerivedData older than 14 days and Xcode documentation cache older than 30 days | Yes |
| `--package-caches` | Homebrew cleanup, old Gradle version caches, npm verification and pnpm pruning | Yes |
| `--browser-caches` | Chrome and Firefox caches, skipping running browsers | Yes |
| `--archives` | Xcode archives older than 90 days. Back up release builds and dSYMs first | No |
| `--trash` | All items in your Trash, including mounted volumes | No |
| `--cores` | System core dumps, with sudo when needed | No |
| `--simulators` | Devices unavailable to the selected Xcode | No |
| `--privacy` | Shell history, Chrome history and selected browser cookies/session files | No |
| `--docker` | Docker system prune with `until=720h` | No |

**Changed defaults.** Archives now require `--archives`, even with
`--developer`. Trash, cores and unavailable simulators also require their own
flags. Retention values are positive whole days. `--cache-days` applies to
Homebrew, Gradle and Xcode documentation. npm and pnpm use their own rules.
The script keeps old build directories if any descendant is recent.
Preview prints external commands without running them.

### Homebrew and system maintenance

```zsh
./brew_update_all.zsh --dry-run
PRUNE_BROWSERS=0 PRUNE_LARGE_DISPOSABLE_DATA=0 ./brew_update_all.zsh --dry-run
```

Omit `--dry-run` to update and upgrade Homebrew packages and run maintenance.
This includes broader cleanup than `cleanUp.zsh`, including simulator data,
restore images and cache contents. Preview skips privileged scans. Trash is
excluded unless you set `PRUNE_TRASH=1`, which can empty it completely.

### Largest first-level directories

`top10.zsh` lists the ten directories with the most immediate children anywhere
beneath the selected path. Its default path for these modes is the macOS root:

```zsh
./top10.zsh entries
./top10.zsh dirs 10 /
./top10.zsh files 10 /Users
```

The output shows full paths plus separate directory and file counts. Hidden
entries are included; symbolic links count as files and are not followed.
Mounted volumes and macOS's duplicate Data-volume view are skipped in a root
scan. Run without `sudo`; inaccessible directories are counted in the summary,
but their contents cannot be counted and may affect the ranking. `size` remains
available for ranking the immediate children of a chosen path by recursive disk
usage. Run `./top10.zsh --help` for the complete interface.


### Video conversion helpers

Install FFmpeg (including ffprobe) and yt-dlp for URLs. Local inputs only
require FFmpeg. For clips up to 30 seconds, `twt2gif.zsh` tries Supergif at 20 fps.
It increases `--rate` from 1 to 2.5 before reducing width and frame rate.
Longer clips and unknown durations skip Supergif because it buffers all frames.
If an encoder is missing or fails, the script tries gifski and then FFmpeg.

```zsh
brew install ffmpeg yt-dlp
brew install jordanful/tap/supergif  # optional
brew install gifski  # optional
```

Each converter writes a timestamped file in the current directory. Use
`--start` for the offset in seconds or HH:MM:SS and `--duration` for the
length in seconds. With only a duration the clip starts at zero. With only
a start time it continues to the end. `--crop` detects black borders.

```zsh
url='https://x.com/Ndagije__sam/status/2134416608567476580/video/1'

# First ten seconds, GIF capped at 16 decimal MB
./twt2gif.zsh --duration 10 --max-size 16 "$url"

# Ten seconds starting five minutes in, with audio when available
./twt2Mp4.zsh --start 00:05:00 --duration 10 --crop "$url"

# VP9 with Opus audio, then a silent local clip
./twt2webm.zsh --start 30 --duration 5 --crop "$url"
./twt2webm.zsh --mute --duration 8 "My clip.mp4"

# Local input and signed-in browser examples
./twt2gif.zsh "My clip.mp4" --start 2 --duration 5 --max-size 15
./twt2Mp4.zsh --cookies-from-browser firefox --duration 12 "$url"
```

For trimmed X/Twitter URLs all three converters resolve the media URL with
yt-dlp and let FFmpeg seek and stop reading the stream. Buffering, server
support and crop detection can increase traffic. Other sites and untrimmed
URLs generally download the source first. GIF and MP4 default to Safari
cookies for YouTube. Use `--cookies-from-browser` to select another browser.

| Script | Output | Size control |
| --- | --- | --- |
| `twt2gif.zsh` | Silent looping GIF | 19,500,000 bytes by default. `--max-size` takes positive whole decimal MB and limits the output only. Encoding retries at lower quality and fails if still oversized. |
| `twt2Mp4.zsh` | H.264 and AAC | No size cap |
| `twt2webm.zsh` | VP9 and Opus unless muted | Targets 19.5 MiB (20,447,232 bytes). May keep a larger file with a warning. |

For local H.264/AAC conversion, `./mp4ToModernMp4.zsh "My clip.mp4"`
creates `My clip_modern.mp4` next to the input. `./video_transcode.sh input.avi enhanced.mp4`
adds video and audio filters and can overwrite the specified output.

### File operations

Preview from the directory containing the files. Remove `--dry-run` to apply.
Both scripts skip existing destinations.

```zsh
~/userbashscripts/without-Kopie.zsh --dry-run
~/userbashscripts/massRenameMediaInOrder.sh --dry-run Holiday
```

The first command recursively removes `- Kopie` before an extension.
The second numbers all visible regular files in the current directory in
shell filename order, including non-media files. Example output is
`Holiday-001.jpg`. The legacy default prefix is `2007.09.DR.Boris`.

### Other utilities

| Script | Purpose and prerequisites |
| --- | --- |
| `./myLocalInstalledSoft.zsh` | List applications and check Homebrew and App Store metadata |
| `./docx2pdf.zsh input.docx output.pdf` | CV-specific LibreOffice conversion. Requires a local `avenir.ott` file, adds personal metadata and may install qpdf and ExifTool via Homebrew |
| `backup2Proton.zsh` | Copy selected Time Machine folders with rsync. Review the machine-specific destination and included paths before running |
| `clean_artefacts.zsh` | Privileged filesystem search for names containing `kpm`. Review each proposed move individually |
| `fix_applepay_security.zsh` | Changes system update settings with administrator privileges |
| `totalCommanderWin64.sh` | Launch an existing Total Commander installation under Wine |
| `scan_ip.zsh` | Network diagnostic script for authorized systems |

### Checks

```zsh
for script in *.sh *.zsh tests/*.zsh; do zsh -n "$script" || break; done
zsh -f tests/cleanup.zsh
```

The cleanup test creates a temporary home and exercises preview, retention,
archive selection and symbolic link protection there.
