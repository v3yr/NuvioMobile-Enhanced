# Nuvio Desktop (Windows) Video Upscaler

Adds a GPU shader upscaler panel to the Nuvio Desktop player on Windows.
The player gets an "Upscale: ..." button with 12 libmpv shader profiles and a Film grain removal toggle. Changes apply live and are saved in `%APPDATA%\Nuvio\nuvio_upscaler.properties`.

## Profiles

| Short label | Id | Shaders |
| --- | --- | --- |
| HQ | anime4k_a_hq | Anime4K Mode A HQ |
| Max | anime4k_aa_hq | Anime4K Mode A+A HQ |
| Soft | anime4k_b_hq | Anime4K Mode B HQ |
| Denoise | anime4k_c_hq | Anime4K Mode C HQ |
| Fast | anime4k_a_fast | Anime4K Mode A Fast |
| Live HQ | liveaction_hq | FSRCNNX 16 + KrigBilateral + SSimSuperRes + SSimDownscaler |
| **Overkill** | **liveaction_overkill** | **FSRCNNX 56 + KrigBilateral + SSimSuperRes + SSimDownscaler** |
| Live Fast | liveaction_fast | FSRCNNX 8 + KrigBilateral + SSimSuperRes |
| FSR | amd_fsr | KrigBilateral + FSR 1.0 (EASU + RCAS) |
| Ultra | anime4k_ultra | KrigBilateral + Anime4K-Ultra_DbL |
| ArtCNN | artcnn_hq | ArtCNN C4F16 + KrigBilateral + SSimSuperRes + SSimDownscaler |
| CuNNy | cunny_hq | CuNNy 4x16 DS + KrigBilateral + SSimSuperRes + SSimDownscaler |

### Live Action Overkill

Same idea as the iOS Nuvio Overkill preset: the heaviest upscaler tier plus SSimSuperRes sharpening. For live action it uses the 56-channel FSRCNNX (FSRCNNX_x2_56-16-4-1.glsl) instead of Anime4K.

Note: FSRCNNX 56 has `//!WHEN ... 1.400 >` in all 54 passes. At 1080p -> 1440p the ratio is 1.33x, so the shader would be skipped. `scripts/fix-overkill-shader.ps1` lowers every WHEN line to 1.300 (the same threshold FSRCNNX 16 uses) so Overkill also runs at 1080p -> 1440p.

## Repo layout

- `patches/player_bridge.patch` - libmpv bridge changes (shader chains, state file, web message handler, grain toggle)
- `patches/controls.js.patch` and `patches/controls.html.patch` - player UI (Upscale button and panel)
- `shaders/SOURCES.txt` - where each shader comes from and its licence
- `scripts/update-jar.ps1` - replaces the bridge DLL and the two UI files inside the installed Nuvio jar (run as admin, makes a backup)
- `scripts/fix-overkill-shader.ps1` - patches FSRCNNX_x2_56 WHEN lines in `%APPDATA%\Nuvio\shaders`

## Build and install

Tested against Nuvio Desktop 0.1.44-beta (source commit 6f09938, Dec 14 2026).

1. Clone Nuvio Desktop and apply the patches:
   ```
   git clone https://github.com/NuvioMedia/NuvioDesktop
   cd NuvioDesktop
   git apply <this folder>/patches/player_bridge.patch
   git apply <this folder>/patches/controls.js.patch
   git apply <this folder>/patches/controls.html.patch
   ```
2. Build `player_bridge.dll` from `composeApp/src/desktopMain/native/windows/player_bridge.cpp` with MSVC x64 (the command used here):
   ```
   cl /nologo /EHsc /std:c++17 /LD /DUNICODE /D_UNICODE /DNOMINMAX /DWIN32_LEAN_AND_MEAN /permissive- /O2 player_bridge.cpp /I <jni include> /I <WebView2 include> /Fe:player_bridge.dll /link /NOLOGO /INCREMENTAL:NO WebView2Loader.dll.lib Ole32.lib User32.lib Gdi32.lib Dwmapi.lib Shell32.lib D3d11.lib Advapi32.lib
   ```
3. Put `player_bridge.dll`, `controls.js` and `controls.html` (from `composeApp/src/desktopMain/resources/player-ui/`) in a `build` folder next to `scripts`.
4. In an elevated PowerShell:
   ```
   powershell -ExecutionPolicy Bypass -File scripts\update-jar.ps1
   ```
   The script finds `C:\Program Files\Nuvio\app\composeApp-desktop-*.jar`, backs it up to `%APPDATA%\Nuvio\backup`, and replaces only `native/windows/player_bridge.dll`, `player-ui/controls.js` and `player-ui/controls.html`.
5. Put the shader files listed in `shaders/SOURCES.txt` in `%APPDATA%\Nuvio\shaders`, then run `scripts\fix-overkill-shader.ps1` once so Overkill works at 1440p.
6. Start Nuvio. Nuvio updates replace the jar, so re-run `update-jar.ps1` after an update.

## Notes

- `scripts/update-jar.ps1` does not touch the auto-updater or any other part of the jar.
- Settings file: `enabled=true|false`, `profile=<id>`, `grain=true|false`.
- Tested on RX 9070 XT, Windows 11, 2560x1440: mpv harness runs of the shader chains at 1080p60 -> 1440p and 720p30 -> 1440p, no shader errors, 0 dropped frames (including Live Action Overkill). Shaders are cached by mpv after the first compile. Not verified: long in-app GPU load/temperature measurements; picture preference is subjective.

## Licences

Nuvio Desktop is GPL-3.0. These patches follow the same licence. Shaders keep their own licences; see `shaders/SOURCES.txt`.
