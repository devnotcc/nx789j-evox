# TWRP zip tools

How the `EvolutionX-<version>-nx789j-twrp.zip` releases are made.

- **`update-binary.sh`**: the installer script inside the zip (`META-INF/com/google/android/update-binary`,
  with `@VERSION@` filled in). It runs in TWRP's own shell (mksh).
- **`make-twrp-zip.sh`**: builds the zip in the Evolution X build tree (Linux/WSL), from the
  stock-vendor `super_raw.img` and the same boot images the installer app's package uses. The paths
  at the top are the ones on the build PC; change them for yours. The defaults build Evolution X;
  `ROM`, `NAME`, `X` (folder with `super_raw.img` + `vbmeta_system.img`), `VER` and `OUTDIR` build
  any other ROM made the same way, such as the
  [LineageOS](https://github.com/devnotcc/nx789j-lineageos) zips (example at the top of the script).

## What the zip does

It writes the same partitions as the [installer app](https://github.com/devnotcc/nx789j-installer)
does for an Evolution X update, to the **slot the phone booted from**:

- `boot`, `init_boot`, `vendor_boot`, `dtbo`, `vbmeta`, `vbmeta_system`
- `super`: a 1 MiB metadata header for that slot (`super_head_a.img` / `super_head_b.img`, the same
  layout with the partitions named `_a` or `_b`), then each logical partition image (system,
  system_ext, product, vendor, vendor_dlkm, odm, system_dlkm) at its fixed offset from `layout.txt`
  (`name offset_MiB size_bytes size_MiB`).

It does not format data and never writes firmware. Before writing it checks the device name, the size
of `super`, that every partition exists and that every image fits. Afterwards it reads every write back
and compares its SHA-256 with `sha256.txt`.

It's a script, not a standard Android OTA (`payload.bin`): a standard OTA would install to the
*other* slot and switch to it, which would also start that slot's older stock firmware.

## Notes for changing the script

TWRP runs it with mksh, which has two limits that bash on a PC hides:

- Arithmetic is 32-bit, so byte offsets over 2 GiB overflow. Keep big numbers in MiB, or compare
  them in `awk`.
- `>&$OUTFD` fails for file descriptors above 9. Print with `>> /proc/self/fd/$OUTFD`.

Test changes on a phone in TWRP: point `BB=` at sparse files in `/data/local/tmp` (and replace
`-b`/`blockdev --getsize64` with `-e`/`stat -c%s`) so nothing real is written.
