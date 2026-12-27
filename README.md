# Fluidity

Fluidity is a focused iOS app for tuning SpringBoard's app open/close animation
speed, transition wallpaper zoom, Liquid Glass appearance, Notification Center
icon animation, and an experimental Control Center background material setup live. It uses the
Terminus kernel exploit.

> **已添加对 iPhone 15 Pro Max（15pm，`iPhone16,2`）iOS 27.0.1（`24A446`）系统的适配，并加入应用切换壁纸缩放、液态玻璃清理/满血预设、通知中心图标飞入开关与控制中心背景下沉开关（实验性）。**
> **iPhone 15 Pro Max (15pm, `iPhone16,2`) / iOS 27.0.1 (`24A446`) support added, with live app-transition wallpaper zoom, Liquid Glass cleanup/full-glass preset, a Notification Center icon fly-in toggle, and an experimental Control Center background material toggle.**
>
> 未签名 IPA：[latest release](https://github.com/yc2334756386-tech/Fluidity-15PM/releases/latest/download/Fluidity-unsigned.ipa)

## Supported devices

Animation speed, wallpaper zoom, Liquid Glass and Notification Center icon
animation controls are available only on the exact device/build pairs with a
verified offset table:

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
   are slower and smoother, higher values are faster) and tap **应用动画速度**.
3. Toggle app open/close wallpaper zoom and tap **应用切换壁纸缩放**. Enabled
   restores the legacy `1.20x` transition zoom; disabled uses the current
   `1.00x` default.
4. Choose whether to remove the dark rim (ring shadow), highlights, or both,
   disable the Notification Center icon fly-in, and/or enable the full-glass
   preset, enable the Control Center background-sink/button-fade animation, then
   tap **应用玻璃与通知中心**. The full-glass preset switches the system to a
   Clear-style glass appearance and restores the regular glass filter values;
   turning it off does not restore the previous system values.
5. A log is written to `Documents/Fluidity.log` and can be viewed from the
   status section in the app.

Fluidity resolves KASLR, initializes the kernel read/write primitive, connects
to its in-process foreground worker, and uses RemoteCall to divide SpringBoard's
live `SBFluidSwitcherAnimationSettings` response values by the chosen speed. The
wallpaper zoom control edits the live `SBFluidSwitcherAnimationSettings`
`wallpaperScaleInApplication` value and installs the full-screen app-floor
implementation on `SBFullScreenToHomeIconZoomSwitcherModifier` and
`SBHomeScreenZoomSwitcherModifier`, so both opening and closing icon zoom
transitions use it. Liquid Glass cleanup recursively walks
SpringBoard's live view/layer tree from each window's root layer, rewrites the
`glassBackground` CAFilter ring/shadow and key/fill highlight inputs, and zeroes
the SDF highlight effect layers. The same pipeline toggles `iconsFlyIn` on the
cover-sheet transition settings for the Notification Center icon fly-in, and the
full-glass preset sets the system glass legibility setting to Clear, sets the
glass tint amount to zero, and restores the regular glass filter values. The
Control Center path enables zoom/alpha/clip on the overlay background material
view. The earlier status-bar provider replacement and
transition-significance/presentation-gesture swizzles were removed because they
hung SpringBoard; the button fade is not restored in this build. The Notification Center path reads
`CSLockScreenDomain` root settings directly
instead of `SBCoverSheetPresentationManager sharedInstance`, avoiding the
SpringBoard respring that occurred when writing the icon fly-in setting. No
respring is required.

Settings are applied live for the current SpringBoard session. Glass layers may
be rebuilt by SpringBoard, so re-apply after UI changes. The full-glass preset
changes the system glass appearance and tint; turning it off does not restore
the previous system values. If an apply fails, reboot before retrying. The app
interface is localized to Simplified Chinese.

## Known limitations on iOS 27

The following requests are documented but not exposed as toggles, because no
usable settings switch is exposed and Fluidity's RemoteCall path cannot inject
code into replayd:

- **1080p screen-recording cap:** replayd skips its hardware resolution limiter
  for system recordings (sessionType 5), so a settings-only cap has no effect.
- **iOS 18-style pull-down UI (Control Center and Notification Center):** the
  old UI classes are gone and ControlCenterUI has no style switch.
- **iOS 18 lock-screen-to-home animation:** the Genie transition classes expose
  no enable/disable switch.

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
- `Fluidity/remotecall/duo_milestone.{h,m}` — RemoteCall core, animation-speed, wallpaper-zoom, Liquid Glass cleanup/preset and Notification Center icon-fly-in logic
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
