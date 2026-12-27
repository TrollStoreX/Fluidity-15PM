# Fluidity

Fluidity is a focused iOS app for tuning SpringBoard's app open/close animation
speed and wallpaper scale live. It uses the Terminus kernel exploit.

> **已添加对 iPhone 15 Pro Max（15pm，`iPhone16,2`）iOS 27.0.1（`24A446`）系统的适配，并加入壁纸缩放控制。**
> **iPhone 15 Pro Max (15pm, `iPhone16,2`) / iOS 27.0.1 (`24A446`) support added, with live wallpaper scale controls.**
>
> 未签名 IPA：[latest release](https://github.com/yc2334756386-tech/Fluidity-15PM/releases/latest/download/Fluidity-unsigned.ipa)

## Supported devices

Animation speed and wallpaper scale controls are available only on the exact
device/build pairs with a verified offset table:

| Device | iOS version | Build |
| --- | --- | --- |
| iPhone Duo (`iPhone19,4`) | 27.1 | `24A94425` |
| iPhone 18 Pro (`iPhone19,2`) | 27.0.1 | `24A446` |
| iPhone 17 Pro (`iPhone18,1`) | 27.2.1 | `24B156` |
| iPhone 15 Pro Max (`iPhone16,2`) | 27.0.1 | `24A446` |

On `iPhone16,2` / `24A446`, the `proc_task` and `thread_ro` task offsets are
resolved from the live kernel at runtime.

## Usage

1. Build and install `Fluidity.xcodeproj`, or install the latest unsigned IPA
   from the download link above.
2. Choose the open and close animation speeds (`1.00x` is stock; lower values
   are slower and smoother, higher values are faster).
3. Tap **Apply to SpringBoard**.
4. Use the **Wallpaper Scale** slider (`0.50x`–`1.50x`; `1.00x` is stock) and
   optionally toggle **Enable Parallax**, then tap **Apply Wallpaper Scale**.
5. A log is written to `Documents/Fluidity.log` and can be viewed from the
   status section in the app.

Fluidity resolves KASLR, initializes the kernel read/write primitive, connects
to its in-process foreground worker, and uses RemoteCall to divide SpringBoard's
live `SBFluidSwitcherAnimationSettings` response values by the chosen speed. The
wallpaper controls set the live `PBUIWallpaperView` zoom factor and parallax
setting for the Home and Lock Screen views. No respring is required.

Settings are applied live for the current SpringBoard session. If an apply
fails, reboot before retrying.

## Building

- Open `Fluidity.xcodeproj` in Xcode and set your development team.
- The target builds for `arm64e` and iOS 27.0+.
- The kernelcache is downloaded on demand from Apple's firmware CDN by the
  vendored `libgrabkernel2` and cached under the app's Caches directory.

## Cloud build

Every push to `main` builds on GitHub Actions with both `macos-latest` and
`macos-15-intel` runners. Both upload unsigned IPA artifacts, and the
`macos-latest` build publishes a new GitHub Release. The link at the top always
resolves to the latest `Fluidity-unsigned.ipa`.

## Layout

- `Fluidity/FluidityApp.swift`, `ContentView.swift` — SwiftUI interface
- `Fluidity/FluidityRun.m`, `bridging_header.h` — apply pipeline and UI phases
- `Fluidity/remotecall/duo_milestone.{h,m}` — RemoteCall core, animation-speed and wallpaper-scale logic
- `Fluidity/remotecall/duo_worker_io.{h,m}` — authenticated worker I/O
- `Fluidity/remotecall/offsets_24a94425.h` — exact x1 target layouts
- `sources/krw`, `sources/kaslr` — Terminus kernel read/write and KASLR recovery
- `resources/` — ANE HWX templates
- `third_party/` — libgrabkernel2 and partial (MIT)

## Credits

Based on Terminus by 0xjohnny.

- 0xjohnny for the ANE kernel exploit
- ecc521 for the freed-page KASLR slide resolver
- forcequit for the RemoteCall work
- htrowii for ANE research
- weezerOSINT and Zword
- Alfie CG for libgrabkernel2
- opa334 for XPF and Dopamine
- wh1te4ever for darksword-kexploit-fun
- Siguza for libkrw

## License

Fluidity is licensed under the GNU General Public License 3.0. See
[`LICENSE.txt`](LICENSE.txt). Vendored dependencies keep their own licenses in
`third_party/`.
