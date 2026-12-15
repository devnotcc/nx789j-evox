#!/sbin/sh
# NX789J Evolution X - TWRP flashable (dirty flash: data is NOT touched).
# Writes the same set as the NX Installer's evox package: boot, init_boot, vendor_boot, dtbo,
# vbmeta, vbmeta_system to the ACTIVE slot, and system/system_ext/product + stock vendor side
# into super with logical-partition metadata for the active slot. Never touches firmware.
OUTFD=$2; ZIP=$3
# TWRP's mksh: no >&N for N>9, and arithmetic is 32-bit -> big numbers only in awk / MiB units
ui_print() { echo "ui_print $1" >> /proc/self/fd/$OUTFD; echo "ui_print" >> /proc/self/fd/$OUTFD; }
abort() { ui_print "!! $1"; ui_print "!! Nothing more was written."; exit 1; }
BB=/dev/block/by-name
TMP=/tmp/nxevox; rm -rf $TMP; mkdir -p $TMP

ui_print "================================="
ui_print " Evolution X for NX789J (@VERSION@)"
ui_print " dirty flash - data is kept"
ui_print "================================="

# --- checks (nothing written before all pass) ---
for t in unzip dd sha256sum blockdev head awk; do command -v $t >/dev/null || abort "this recovery has no $t"; done
DEV=""; for p in ro.product.device ro.build.product ro.product.vendor.device ro.product.model ro.twrp.target.devices; do DEV="$DEV $(getprop $p)"; done
echo "$DEV" | grep -qi nx789j || abort "This zip is only for the RedMagic NX789J (got:$DEV)"
[ -b $BB/super ] || abort "no super partition"
SZ=$(blockdev --getsize64 $BB/super 2>/dev/null)
[ "$SZ" = "17179869184" ] || abort "super is $SZ bytes, expected 17179869184"
SLOT=$(getprop ro.boot.slot_suffix)
case "$SLOT" in _a|_b) ;; *) abort "can't tell the active slot ($SLOT)";; esac
ui_print "- active slot: $SLOT"
for p in boot init_boot vendor_boot dtbo vbmeta vbmeta_system; do
  [ -b $BB/$p$SLOT ] || abort "missing partition $p$SLOT"
done
unzip -o -q "$ZIP" layout.txt sha256.txt -d $TMP || abort "zip is damaged (layout)"
# layout.txt: name offset_MiB size_bytes size_MiB(rounded up); every image must fit in super
awk 'NF!=4 || $2<1 || $4*1048576<$3 || ($2+$4)*1048576>17179869184 {bad=1; print "bad layout line: " $0} END{exit bad}' $TMP/layout.txt >/dev/null \
  || abort "layout.txt is bad"
[ "$(wc -l < $TMP/layout.txt)" -eq 7 ] || abort "layout.txt incomplete"
for p in boot init_boot vendor_boot dtbo vbmeta vbmeta_system; do
  isz=$(unzip -l "$ZIP" $p.img | awk -v f=$p.img '$4==f{print $1}')
  psz=$(blockdev --getsize64 $BB/$p$SLOT)
  [ -n "$isz" ] && [ "$isz" -le "$psz" ] || abort "$p.img ($isz) does not fit $p$SLOT ($psz)"
done

# --- release anything TWRP has mounted from super ---
for m in /system_root /system /system_ext /product /vendor /odm /vendor_dlkm /system_dlkm; do umount $m 2>/dev/null; done

# --- super: metadata head for this slot, then each partition at its fixed offset ---
ui_print "- super: metadata for slot $SLOT"
unzip -p "$ZIP" super_head$SLOT.img | dd of=$BB/super bs=1048576 conv=notrunc,fsync 2>/dev/null || abort "writing super metadata failed"
while read name offm size sizem; do
  [ -n "$name" ] || continue
  ui_print "- super: $name ($sizem MiB at $offm MiB)"
  unzip -p "$ZIP" $name.img | dd of=$BB/super bs=1048576 seek=$offm conv=notrunc 2>/dev/null || abort "writing $name failed"
done < $TMP/layout.txt
sync

# --- boot chain on the active slot ---
for p in boot init_boot vendor_boot dtbo vbmeta vbmeta_system; do
  ui_print "- $p$SLOT"
  unzip -p "$ZIP" $p.img | dd of=$BB/$p$SLOT bs=1048576 conv=notrunc,fsync 2>/dev/null || abort "writing $p$SLOT failed"
done
sync

# --- read back and verify every write ---
ui_print "- verifying (read back + SHA-256)..."
BAD=0
chk() { # label expected actual
  if [ "$2" = "$3" ]; then ui_print "  ok  $1"; else ui_print "  BAD $1"; BAD=1; fi; }
exp() { awk -v f="$1" '$2==f{print $1}' $TMP/sha256.txt; }
chk "super metadata" "$(exp super_head$SLOT.img)" "$(dd if=$BB/super bs=1048576 count=1 2>/dev/null | sha256sum | cut -d' ' -f1)"
while read name offm size sizem; do
  [ -n "$name" ] || continue
  got=$(dd if=$BB/super bs=1048576 skip=$offm count=$sizem 2>/dev/null | head -c $size | sha256sum | cut -d' ' -f1)
  chk $name "$(exp $name.img)" "$got"
done < $TMP/layout.txt
for p in boot init_boot vendor_boot dtbo vbmeta vbmeta_system; do
  isz=$(unzip -l "$ZIP" $p.img | awk -v f=$p.img '$4==f{print $1}')
  got=$(head -c $isz $BB/$p$SLOT | sha256sum | cut -d' ' -f1)
  chk "$p$SLOT" "$(exp $p.img)" "$got"
done
rm -rf $TMP
if [ $BAD = 1 ]; then
  ui_print "!! VERIFY FAILED - do NOT reboot. Flash the zip again, or restore with the NX Installer (EDL)."
  exit 1
fi
ui_print "================================="
ui_print " Done. Data was not touched."
ui_print " Reboot > System."
ui_print "================================="
exit 0
