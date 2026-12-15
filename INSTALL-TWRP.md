# Updating from TWRP (flashable zip)

For phones that **already run Evolution X from this repo** and have
[TWRP for the NX789J](https://github.com/devnotcc/nx789j-twrp). This is a dirty flash:
**your apps and data stay**. For a first install, use the
[installer app](https://github.com/devnotcc/nx789j-installer) or the [manual EDL steps](MANUAL.md).

> Coming from stock RedMagicOS, LineageOS or anything else? Don't use this zip on its own: the
> phone will boot loop on the old data. Format data in TWRP first (Wipe → Format Data → `yes`),
> which erases everything on the phone.

## 1. Download and join

GitHub only takes files up to 2 GiB, so the zip comes in parts. From the
[release](../../releases), download every `EvolutionX-…-nx789j-twrp.zip.00*` part and the
`.sha256` file into one folder, then join them.

**Windows (PowerShell)**, in that folder:

```powershell
$z = (Get-ChildItem *.zip.001).Name -replace '\.001$'
cmd /c copy /b "$z.001+$z.002+$z.003" "$z"
(Get-FileHash $z).Hash; Get-Content "$z.sha256"
```

**Linux / macOS:**

```sh
cat EvolutionX-*-nx789j-twrp.zip.0* > EvolutionX-nx789j-twrp.zip
sha256sum EvolutionX-nx789j-twrp.zip; cat EvolutionX-*.sha256
```

The two hashes must match (letter case doesn't matter). If they don't, download the parts again.

## 2. Copy it to the phone

Start TWRP (from Android: `adb reboot recovery`, or the installer app's **Device tools → Recovery and
restart**), enter your PIN or
password when it asks so it can read internal storage, then copy the joined zip over USB (MTP) or:

```powershell
adb push EvolutionX-17.0-20261214.2-nx789j-twrp.zip /sdcard/
```

No room or storage locked? Use sideload instead: in TWRP go to **Advanced → ADB Sideload**, swipe,
and run `adb sideload <zip>` on the PC.

## 3. Flash

1. **Don't switch slots in TWRP first.** The zip installs to the slot the phone started from.
2. **Install** → pick the zip → swipe to confirm. It takes about half a minute.
3. It should end with a list of `ok` lines and **Done. Data was not touched.**
4. **Reboot → System.** The first start can take a little longer.

If a line says **BAD**, or it stops with `!!`, **don't reboot**: flash the zip again. If that
doesn't help, reinstall with the installer app over EDL.

## What it writes

The same as an installer-app update, to the active slot only: `boot`, `init_boot`,
`vendor_boot`, `dtbo`, `vbmeta`, `vbmeta_system` and the system side of `super`. It checks that
the phone is an NX789J before writing anything, reads every write back and compares checksums.
Firmware (bootloaders, modem, TrustZone) and the bootloader unlock are never touched. Root
(KernelSU-Next is in the included kernel), your modules and Play Integrity setup stay, since they
live on the data partition. Details: [tools/twrp-zip](tools/twrp-zip).
