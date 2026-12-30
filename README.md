# scoop-bucket

Personal [Scoop](https://scoop.sh) bucket.

```powershell
scoop bucket add refaim https://github.com/refaim/scoop-bucket
scoop install refaim/nvencc
```

| App | Description | Upstream |
| --- | --- | --- |
| `nvencc` | NVENC/NVDEC hardware video encoder CLI | [rigaya/NVEnc](https://github.com/rigaya/NVEnc) |
| `mkclean` | Optimise and repair Matroska files | [matroska.org](https://www.matroska.org/downloads/mkclean.html) |
| `dovi_tool` | Dolby Vision RPU/metadata CLI (x64 + arm64) | [quietvoid/dovi_tool](https://github.com/quietvoid/dovi_tool) |
| `cjpegli` | jpegli JPEG encoder (pinned, see below) | [libjxl/libjxl](https://github.com/libjxl/libjxl) |
| `vp-bestsource` | VapourSynth source filter (FFmpeg-based) | [vapoursynth/bestsource](https://github.com/vapoursynth/bestsource) |
| `vp-vship` | VapourSynth GPU metrics plugin (CUDA build) | [Line-fr/Vship](https://codeberg.org/Line-fr/Vship) |
| `vp-bwdif` | VapourSynth deinterlacing plugin (FFmpeg bwdif) | [HolyWu/VapourSynth-Bwdif](https://github.com/HolyWu/VapourSynth-Bwdif) |
| `bg3mm` | Baldur's Gate 3 mod manager | [LaughingLeader/BG3ModManager](https://github.com/LaughingLeader/BG3ModManager) |
| `rawwrite` | Write raw disk images to removable drives | [emeric-martineau/rawwritewin](https://github.com/emeric-martineau/rawwritewin) |
| `ccd2iso` | Convert CloneCD .img images to .iso | [jkmartindale/ccd2iso](https://github.com/jkmartindale/ccd2iso) |
| `xdoc2txt` | Extract plain text from PDF/Office/RTF documents | [ebstudio.info](https://ebstudio.info/home/xdoc2txt.html) |
| `coolreader` | CoolReader 3 e-book reader (pinned, see below) | [crengine](https://sourceforge.net/projects/crengine/) |
| `scanner` | Sunburst disk space visualizer (pinned, see below) | [steffengerlach.de](http://www.steffengerlach.de/freeware/) |
| `vdf` | Video Duplicate Finder GUI (rolling nightly) | [0x90d/videoduplicatefinder](https://github.com/0x90d/videoduplicatefinder) |
| `codex-minibar` | Tray monitor for ChatGPT/Codex usage limits | [vertopolkaLF/codex-minibar](https://github.com/vertopolkaLF/codex-minibar) |
| `binskim` | Binary security static analysis (PE/ELF) | [microsoft/binskim](https://github.com/microsoft/binskim) |
| `snapjaw` | Git-based WoW AddOn manager for Vanilla and WotLK 3.3.5 | [refaim/snapjaw](https://github.com/refaim/snapjaw) |
| `gwent-tracker` | Track Gwent card collection progress from The Witcher 3 saves | [rfvgyhn/gwent-tracker](https://github.com/rfvgyhn/gwent-tracker) |
| `divine` | LSLib CLI for Divinity: Original Sin and Baldur's Gate 3 files | [Norbyte/lslib](https://github.com/Norbyte/lslib) |
| `hdr10plus_tool` | HDR10+ metadata CLI (extract, inject, convert) | [quietvoid/hdr10plus_tool](https://github.com/quietvoid/hdr10plus_tool) |
| `shellmenuview` | Disable unwanted static Explorer context-menu items | [nirsoft.net](https://www.nirsoft.net/utils/shell_menu_view.html) |
| `shellexview` | List and disable installed shell extensions | [nirsoft.net](https://www.nirsoft.net/utils/shexview.html) |
| `uninstallview` | Every installed program from every registry hive in one list | [nirsoft.net](https://www.nirsoft.net/utils/uninstall_view.html) |
| `bluescreenview` | Read blue screen crash dumps and blame the driver | [nirsoft.net](https://www.nirsoft.net/utils/blue_screen_view.html) |
| `numi` | Text calculator - write the sum as a sentence, read the answer | [numi.app](https://numi.app) |
| `ffmpeg8-shared` | FFmpeg 8.x shared libraries (pinned, see below) - dependency of `vdf` | [GyanD/codexffmpeg](https://github.com/GyanD/codexffmpeg) |
| `hermesproxy` | WoW connection proxy - modern Classic clients on legacy emulator cores (Xian55 fork) | [Xian55/HermesProxy](https://github.com/Xian55/HermesProxy) |
| `iopenpod` | iTunes alternative for classic iPods - sync, FLAC to ALAC, iTunesDB editing | [TheRealSavi/iOpenPod](https://github.com/TheRealSavi/iOpenPod) |
| `bifrost` | AI gateway with an OpenAI-compatible API and built-in web UI (Windows x64) | [maximhq/bifrost](https://github.com/maximhq/bifrost) |
| `freellmapi` | Desktop app and local OpenAI-compatible gateway with provider routing (Windows x64) | [tashfeenahmed/freellmapi](https://github.com/tashfeenahmed/freellmapi) |
| `ruffle` | Adobe Flash Player emulator for desktop SWF games and animations (Windows x64 + x86) | [ruffle-rs/ruffle](https://github.com/ruffle-rs/ruffle) |
| `gemini-web2api-go` | Gemini web proxy with OpenAI/Gemini APIs, MCP tools and an admin dashboard (Windows x64 + arm64) | [zexadev/gemini-web2api-go](https://github.com/zexadev/gemini-web2api-go) |
| `catvoice` | Offline SAPI voices for the CatChat WoW Forever addon (Windows x64, native installer) | [daniilcathey/catvoice](https://github.com/daniilcathey/catvoice) |
| `zerohook` | Game overlay and background software controls with PC diagnostics (Windows x64) | [GS-ZeroHook/ZeroHook](https://github.com/GS-ZeroHook/ZeroHook) |
| `basalt` | Local inference engine and web console for NVIDIA Blackwell (Windows x64 + ARM64) | [jesdga95/basalt](https://github.com/jesdga95/basalt) |

`vp-bestsource`, `vp-vship` and `vp-bwdif` are VapourSynth plugins, not programs. The
DLL stays inside the package directory - link it into your plugin path yourself. All
keep a stable file name, so a link to `...\apps\<name>\current\<dll-name>` survives
updates.

`cjpegli` is pinned to libjxl v0.11.2 and has no `checkver`: v0.12.0 dropped
`cjpegli.exe` from every Windows archive, so an automatic bump would install a build
without the tool.

`coolreader` is pinned to 3.1.2-49, the last Windows build upstream ever produced
(October 2014). Every newer CoolReader release is Android-only, so there is nothing
for `checkver` to find.

`scanner` is pinned to 2.13 (July 2012): the download URL is versionless, the site is
HTTP-only and upstream has been dormant ever since, so the fixed hash is the whole
integrity story.

`ffmpeg8-shared` is pinned to the FFmpeg 8.x series and exists only so `vdf` can keep
its fast native FFmpeg binding. `VDF.Core` pins `FFmpeg.AutoGen 8.1.0`, which
P/Invokes `avcodec-62.dll`, `avutil-60.dll` and `avformat-62.dll` by name, while
`main/ffmpeg-shared` has moved to 9.x - `avcodec-63`, `avutil-61`, `avformat-63`. It
declares no `env_add_path`, no `env_set` and no shims, so it never fights
`main/ffmpeg-shared` over the `ffmpeg.exe` shim or `FFMPEG_DIR` and the two coexist;
only apps reaching into `...\apps\ffmpeg8-shared\current\bin` themselves see it.
Install it for a general-purpose ffmpeg and you will get nothing on your PATH. A
mismatch is not fatal either way: VDF probes its `bin` for the exact file names,
turns the native binding off when they are missing and scans through the slower
`ffmpeg.exe` process path. Retire the manifest once upstream VDF moves to a 9.x
binding - `vdf` already prefers this package but falls back to `main/ffmpeg-shared`.

The four NirSoft utilities - `shellmenuview`, `shellexview`, `uninstallview` and
`bluescreenview` - also exist in the official
[ScoopInstaller/Nirsoft](https://github.com/ScoopInstaller/Nirsoft) bucket, the first
two named after their exes (`shmnview`, `shexview`) rather than the products. These
copies persist the `.cfg` through a `pre_install` that pre-creates the file, so scoop
links a file rather than turning the missing config into a directory junction. The
utilities rewrite that file in place when the window closes, so the hard link holds
and settings survive an update. The `*_lng.ini` translation file is left unpersisted
on purpose: it only exists once you run `/savelangfile`, and an empty placeholder
would load as an empty translation.

`numi` is not installed from the `numi-setup.exe` the site links, but from the
Squirrel update feed the app itself polls: the same build, shipped as a nupkg under a
per-version URL, so every release gets its own hash and there is no installer to
unpack a second time. In-app updates are dead by design - Squirrel's `Update.exe` is
left out, so the app logs `Can not find Squirrel` once at startup and carries on;
`scoop update numi` does the job instead. Notes and preferences live in
`%APPDATA%\Numi` and are neither persisted nor removed on uninstall.

`hermesproxy` packages the [Xian55](https://github.com/Xian55/HermesProxy) fork, not
the dormant WowLegacyCore original. Its `hermesproxy` command is not a shim of the
exe: `HermesProxy.exe` resolves `appsettings.json`, `CSV\` and everything it writes
against the current directory, so a plain shim only works from inside the app
folder. Install writes a two-line `hermesproxy.ps1` next to the exe that `cd`s into
the app folder, runs the exe with your arguments and `cd`s back, and that script is
what gets shimmed; give `--config` an absolute path. `appsettings.json` (the file
you edit) and `AccountData\` (last character, `!qcomplete` quests, favorites) are
persisted; `Logs\` and `PacketsLog\` are not.

`iopenpod` depends on `main/ffmpeg-shared` and `main/chromaprint` and finds `ffmpeg`,
`ffprobe` and `fpcalc` on PATH, so leave its tool paths empty and turn down its offer
to download its own copies. It checks GitHub for a new release on every start and
offers "Download and Install", which rewrites the version folder behind scoop's back -
decline it and use `scoop update iopenpod`. Settings (`%APPDATA%\iOpenPod`) and data
(`~\iOpenPod`) live outside the app folder and are left behind on uninstall.

`freellmapi` uses the official Windows x64 ZIP, with a Start menu shortcut and a
`freellmapi` command. The ZIP has no NSIS uninstaller, so upstream disables its
in-app installer; use `scoop update freellmapi`. Quit it through its tray menu before
updating. Settings, the database, logs and the encryption key live in
`%APPDATA%\FreeLLMAPI`, outside the version folder, and remain after uninstall. Back
up that whole folder: the encrypted provider keys in the database need the separate
encryption key too. `checkver` accepts only a stable release containing the Windows
ZIP with the same version as its tag; auto-update reads that exact asset's SHA-256
digest from the versioned GitHub release API.

`gemini-web2api-go` packages the standalone Windows x64 and ARM64 binaries; Go and
Docker are not required. Run `gemini-web2api-go`, then open
<http://localhost:8083/admin>; the OpenAI-compatible base URL is
<http://localhost:8083/v1>. The initial `config.json` sets `host` to `127.0.0.1`.
Set `admin_token` before changing it to allow remote access. Scoop persists
`config.json` and `data/`, including the SQLite database, settings, API key, cookie
and proxy pools. The native shim supplies absolute `--config` and `--db` paths, so
starting from another directory uses the same data. Pass those flags explicitly to
override them; use an absolute path for a custom location. Stop the server before
updating. Auto-update uses the matching Windows asset's SHA-256 digest from the
versioned GitHub release API.

`catvoice` runs the official CatVoice installer with administrator rights on
Windows 10/11 x64. It installs to the native location (normally
`C:\Program Files\CatVoice`), registers the SAPI engine and voices, adds the engine's
certificate to Windows certificate stores, and configures startup as upstream
intends. Extraction alone cannot provide this integration. The setup executable
is unsigned; Scoop verifies its SHA-256 without bypassing Windows protections.
CatVoice's own application license is not published; the upstream README lists
the bundled components' licenses.

Close WoW before installing, updating or removing CatVoice. Updates run the new
installer over the existing installation, as upstream recommends. Removal uses
the registered native uninstaller to unregister the engine, voices and
certificate. Install the [CatChat addon](https://github.com/daniilcathey/catvoice/releases/latest)
separately; use the CatVoice tray icon to stop the synthesizer or change startup.
The actual installer is not launched by this repository's tests.

For the first update from CatVoice 0.1.0 in UniGetUI, enable **Run as administrator**
for that operation. The installed 0.1.0 manifest cannot trigger UniGetUI's automatic
elevation retry; updating the bucket alone does not replace that saved hook.

`zerohook` packages the official Windows x64 executable with a `zerohook` command
and a **ZeroHook** Start menu shortcut. Installation does not run the app or apply
its system changes; ZeroHook requests administrator rights when you launch it.
Keep **Install updates automatically** disabled and decline in-app update
installation; use Scoop to update the packaged executable. If you enable
ZeroHook's own Auto-Run, launch the updated Scoop copy after each update so it can
refresh its separate `%ProgramData%\ZeroHook` copy. Settings and logs under
`%LOCALAPPDATA%\ZeroHook`, shared undo records and Auto-Run files under
`%ProgramData%\ZeroHook` remain after Scoop uninstall. To undo applied changes and
Auto-Run, use **Restore Everything** inside ZeroHook before removing it; manage
Defender exclusions separately in the app.

`refaim/basalt` provides the official `basalt`, `basalt-bench`, `basalt-device`
and `basalt-vision` commands. Scoop persists Basalt's private `.venv` and uses
`main/uv` to sync it with each release's `uv.lock`. uv can download a compatible
Python interpreter if needed.

On Windows x64, uv also installs the SHA-256-pinned
[NVIDIA cuBLAS 13.0.2.14 wheel](https://pypi.org/project/nvidia-cublas/13.0.2.14/#files)
(402 MB on first download). Scoop creates hard links to `cublas64_13.dll` and
`cublasLt64_13.dll` next to the executables on each install and update. This
requires the app and persist directories to be on the same volume. The existing
CUDA Toolkit and PATH stay unchanged. Windows ARM64 still needs the ARM64
cuBLAS DLLs from CUDA 13.4 or newer on PATH. See the
[Windows requirements](https://github.com/jesdga95/basalt/blob/main/docs/platforms.md#release-archives)
and run `basalt doctor` to check your setup. The `+scoop.1` suffix identifies
the packaging revision. Downloads use the original release tag.

The first install creates `user-data/basalt_config.json` with the
[upstream Qwen4 example](https://github.com/jesdga95/basalt/blob/main/docs/install.md).
Put [the model pack](https://huggingface.co/jesdga/Qwen4-35B-A3B-Basalt/tree/main)
in `user-data/models` or edit the config to point to your own pack. Model paths
are relative to the config. From PowerShell, start the server with

```powershell
basalt serve --config "$(scoop prefix basalt)\user-data\basalt_config.json"
```

Open <http://127.0.0.1:8080/>. Stop the server before updating. Scoop persists
the whole `user-data` directory so web console edits that replace the config file,
its backup, usage totals and model packs survive updates.

## Updates

`bifrost` packages the open-source HTTP gateway, including its built-in plugins and
web UI, directly from the official versioned Windows x64 binary feed. Node.js is
not required. Run `bifrost` and open <http://localhost:8080>; configuration and
databases stay in `%APPDATA%\bifrost` unless you pass `-app-dir`. Install as
`refaim/bifrost` to distinguish it from the unrelated Samsung firmware downloader
in `extras/bifrost`. The separate Bifrost CLI and Enterprise edition are not included.

The `Excavator` workflow runs every 6 hours: it checks upstream for new releases,
rewrites `version` + `url`, recomputes the hash and commits back to `main`.
No manual work required.

Every `checkver` for a GitHub-hosted app points at a `/releases/latest` endpoint,
which by definition returns the newest release that is neither a prerelease nor a
draft - RC builds are never picked up. The regex matches the asset download URL
rather than the tag, so a release is only accepted if it actually contains the file
the manifest needs. Eleven exceptions: `xdoc2txt` (no GitHub) scrapes the x64 zip link
off the ebstudio.info homepage; `vp-bwdif` (upstream ships binaries only as PyPI
wheels since r5) queries the PyPI JSON API for the win_amd64 wheel URL and hash;
`vdf` tracks the rolling `4.1.x` release. Its version uses the UTC timestamp of
`GUI-win-x64.zip` (`YYYY.MM.DD.HHmmss`) so Excavator picks up same-day rebuilds
and their SHA-256 digests from GitHub.
`binskim` (binaries ship only on NuGet) watches the NuGet version index, which is
the same feed the nupkg is downloaded from; the four NirSoft utilities read the
version out of NirSoft's PAD manifest, since their download URLs are versionless and
only the hashes change; `numi` (the GitHub repo carries only the CLI and plugins,
never the desktop app) takes the last line of the Squirrel `RELEASES` index, the same
file the app reads when it checks for an update; `ffmpeg8-shared` deliberately walks
the whole release list instead of `/releases/latest`, since latest is 9.x, and only
accepts an 8.x shared asset - once 8.x scrolls off that page of 100 the match simply
stops and the version stays put, which is the safe failure; `bifrost` also reads the
first 100 releases, but filters for non-draft, non-prerelease tags matching exactly
`transports/vX.Y.Z`. It excludes Enterprise, plugin, CLI, SDK and Helm releases even
when GitHub marks one of them as latest. A short checkver script sorts the matching
versions numerically and rejects versions older than the manifest, so a maintenance
release from an older branch cannot cause a downgrade. The hash comes from the
versioned binary's `.sha256` file. If no eligible stable gateway release is on that
page, no update is selected. Bifrost regression tests exercise the actual checkver
script in CI.

Check a single manifest locally against upstream:

```powershell
# from a scoop checkout
bin\checkver.ps1 -App nvencc -Dir <path-to>\scoop-bucket\bucket -Update
```
