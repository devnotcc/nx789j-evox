# Evolution X 12.5 (Android 17) for the REDMAGIC 10 Pro / 10S Pro (NX789J)

Unofficial [Evolution X](https://evolution-x.org) 12.5 (Android 17) build for the nubia
REDMAGIC 10 Pro and 10S Pro (model **NX789J**), with Google apps, a KernelSU-Next + SUSFS
kernel and **RedMagic Tools** for the hardware extras (cooling fan, side slider, RGB lighting,
shoulder triggers, performance modes, charge separation).

<p>
  <img src="screenshots/evox-lock.png" width="24%" alt="Lock screen">
  <img src="screenshots/evox-home.png" width="24%" alt="Home screen">
  <img src="screenshots/evox-qs.png" width="24%" alt="Quick settings">
  <img src="screenshots/evox-aod.png" width="24%" alt="Always-on display while charging">
</p>
<p>
  <img src="screenshots/evox-settings.png" width="24%" alt="Settings">
  <img src="screenshots/evox-evolver.png" width="24%" alt="The Evolver, Evolution X's customization settings">
  <img src="screenshots/evox-about.png" width="24%" alt="About phone: Android 17, build CP2A.260605.016">
  <img src="screenshots/evox-about2.png" width="24%" alt="Model details: SM8750, 12 GB RAM, 2688 x 1216 at 144 Hz, 7050 mAh">
</p>
<p>
  <img src="screenshots/evox-ksu.png" width="24%" alt="KernelSU-Next manager: built-in, SuSFS v2.4.0, Zygisk Next">
  <img src="screenshots/evox-parts-3d.png" width="24%" alt="RedMagic Tools: interactive 3D view of the phone, tap a part to control it">
  <img src="screenshots/evox-parts-rgb.png" width="24%" alt="RedMagic Tools: RGB lighting modes">
  <img src="screenshots/evox-parts1.png" width="24%" alt="RedMagic Tools list view: live thermals, fan, slider, power, hardware settings">
</p>

> [!WARNING]
> **Flash at your own risk** — bricks, data loss, dead eFuse, all on you. Read the whole page first.
> Needs an **unlocked bootloader**. Unofficial — not made or supported by the Evolution X team,
> nubia or ZTE. No keybox is included.

**Download:** [Releases](../../releases) (latest: **17.0-20261214**; TWRP zip with the Play Integrity spoof fix: **17.0-20261214.2**).

## What works

| | |
|---|---|
| Display | 144 Hz, touch, always-on display |
| Fingerprint | Under-display sensor, also from the always-on display |
| Calls and data | Calls, VoLTE, SMS, mobile data, both SIMs |
| Audio | Speakers with DTS sound (switches itself off on Bluetooth so earbuds sound right), call audio, louder media volume curve |
| Wi-Fi, Bluetooth, NFC | Wi-Fi, Bluetooth audio (classic and LE audio), NFC |
| Cameras | All rear cameras (main, ultra-wide, macro) through the stock RedMagic camera app |
| RedMagic hardware | Cooling fan (manual, in games, while fast charging), side slider (flashlight and more), shoulder triggers (touch mapping & F7/F8 keys), RGB lighting (stock presets, per-zone 24-bit custom colors & smooth rainbow wave), performance modes, live CPU/battery temperatures, and an interactive 3D RedMagic Tools UI (with Classic List option) |
| Root | KernelSU-Next with SUSFS built into the kernel (install the KernelSU Next manager app) |
| Play Integrity and Wallet | Strong integrity and Google Wallet tap-to-pay work with your own keybox and the usual modules (no keybox is included) |
| Debian | **Restart into Debian** in RedMagic Tools, when [Debian](https://github.com/devnotcc/nx789j-installer) is installed |

## What doesn't (yet)

- **Bluetooth call audio is sometimes silent**, seen with one earbud in and music playing when
  the call comes in. Being looked into.
- The **Restart into Debian** description still says a plain restart brings you back to Android;
  since Debian 13-20261107 a plain restart stays in Debian (use **Restart into Android** in
  Debian's app menu).

Found something else? [Open an issue](../../issues) with what you did and, if you can, a
`adb logcat` from when it happened.

## Support & Community

- Telegram: [t.me/redmagic10pro](https://t.me/redmagic10pro) — not owned by me, but I will be active there for support and questions.

## Install

You need an **unlocked bootloader** first. The free unlock for the 10 Pro is the
**ZTE Family Toolbox** (中兴家族工具箱) **1.2.8-beta4**, from
[this XDA thread](https://xdaforums.com/t/red-magic-11-pro-guide-bootloader-unlock-free-also-support-rm10-pad3pro-z70u-z80u-unlock-zte-family-toolbox.4780930/).
Don't update the stock firmware to 11.0.13 or later before unlocking: the thread reports that
it blocks the unlock.

Works on stock firmware **RedMagicOS 11.0.4** (baseband `...1.82720.133`) and **11.0.5**
(baseband `...1.82720.138`). On both, everything works, including mobile data, calls and VoLTE
(11.0.5 report: [nx789j-installer#1](https://github.com/devnotcc/nx789j-installer/issues/1#issuecomment-6722257866);
if VoLTE calls drop to 3G, turn on VoLTE for the SIM in Settings → Network & internet → SIMs).
Firmware isn't replaced by this ROM. Make a full backup first (installer: Tools → Back up every
partition). Other versions aren't tested.

### Recommended: the installer app

The [NX789J Installer](https://github.com/devnotcc/nx789j-installer) does everything: it checks
the phone and the bootloader unlock, backs up what it replaces, writes the images over EDL,
reads them back and checks the phone after it starts. Updates keep your apps and data.

1. Set up the installer: see its [Getting started](https://github.com/devnotcc/nx789j-installer#getting-started).
2. Pick **Evolution X** and follow the steps.

### Update from TWRP: flashable zip

Already on Evolution X from this repo, with [TWRP](https://github.com/devnotcc/nx789j-twrp)
installed? Flash the release's `EvolutionX-…-nx789j-twrp.zip` like any custom ROM zip. Your
apps and data stay. Download, join and flash: **[INSTALL-TWRP.md](INSTALL-TWRP.md)**.

### Manual: EDL with the toolbox's tools

Step by step with `fh_loader`, for when you can't or don't want to use the app:
**[MANUAL.md](MANUAL.md)**.

## Updating

Install the new release the same way. Coming from an older Evolution X build of this ROM, your
apps and data stay (the app does this by itself; manually, skip the wipe step; the TWRP zip
never wipes).

## Source

- Device tree (with every change to Evolution X source in `patches/evox`):
  [android_device_nubia_nx789j](https://github.com/devnotcc/android_device_nubia_nx789j) (branch `cnb`)
- Vendor blobs (from RedMagicOS 11.0.4): [android_vendor_nubia_nx789j](https://github.com/devnotcc/android_vendor_nubia_nx789j)
- Kernel (GKI 6.6.92 + KernelSU-Next + SUSFS): [android_kernel_nubia_nx789j](https://github.com/devnotcc/android_kernel_nubia_nx789j)

## Credits

The [Evolution X](https://github.com/Evolution-X) and [LineageOS](https://github.com/LineageOS)
teams, [KernelSU-Next](https://github.com/KernelSU-Next/KernelSU-Next) and SUSFS, and @SYXZ (某贼)
for the ZTE Family Toolbox and the bootloader unlock.
