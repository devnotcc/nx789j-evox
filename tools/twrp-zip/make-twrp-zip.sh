#!/bin/bash
# Build a TWRP-flashable dirty-flash zip for NX789J from a stock-vendor super_raw.img + the boot
# chain of the installer packages (same for Evolution X and LineageOS).
# Defaults build Evolution X. LineageOS, e.g.:
#   ROM="LineageOS" ZIPNAME=LineageOS-24.0-20261214-gapps X=/mnt/d/nx789j-build/los24-gapps \
#   VER=24.0-20261214 OUTDIR=/mnt/c/zte/backup/out/los24-twrp bash make-twrp-zip.sh
# Installer script: twrp-update-binary.sh (writes active slot only, verifies every write).
set -euo pipefail
B=$HOME/evox/out/host/linux-x86/bin; O=$HOME/evox/out/target/product/nx789j
ROM=${ROM:-Evolution X}
X=${X:-/mnt/c/zte/backup/out/evox-nx789j/edl-stockvendor}   # super_raw.img + vbmeta_system.img
W=$HOME/lineage/twrpzip_work${TAG:+_$TAG}; S=$W/stage
VER=${VER:-17.0-$(date -u -d @$(grep ^ro.build.date.utc $O/system/build.prop | cut -d= -f2) +%Y%m%d)}
ZIPNAME=${ZIPNAME:-EvolutionX-$VER}
OUTZ=${OUTDIR:-/mnt/c/zte/backup/out/evox-nx789j}/$ZIPNAME-nx789j-twrp.zip; mkdir -p "$(dirname $OUTZ)"
rm -rf $W; mkdir -p $W/img $S/META-INF/com/google/android; cd $W
$B/lpunpack $X/super_raw.img img >/dev/null
# slot-B variant of the same super (same extents) -> its on-disk 1 MiB head
ARGS=( --metadata-size 65536 --super-name super --metadata-slots 3 --virtual-ab --device super:17179869184
  --group qti_dynamic_partitions_a:17175674880 --group qti_dynamic_partitions_b:17175674880 )
for p in system system_ext product vendor vendor_dlkm odm system_dlkm; do
  ARGS+=( --partition ${p}_a:readonly:0:qti_dynamic_partitions_a
          --partition ${p}_b:readonly:$(stat -c%s img/${p}_a.img):qti_dynamic_partitions_b --image ${p}_b=img/${p}_a.img ); done
$B/lpmake "${ARGS[@]}" --sparse --output b.simg >/dev/null 2>&1; $B/simg2img b.simg b.raw; rm b.simg
head -c 1048576 $X/super_raw.img > $S/super_head_a.img; head -c 1048576 b.raw > $S/super_head_b.img
diff <($B/lpdump $X/super_raw.img | grep "linear super") <($B/lpdump b.raw | grep "linear super") >/dev/null || { echo "slot B extents differ"; exit 1; }
rm b.raw
$B/lpdump $X/super_raw.img | awk '/Name: .*_a$/{n=$2; sub(/_a$/,"",n)} /linear super/{if(n!=""){print n, $6*512; n=""}}' |
while read n off; do [ $off -ge 1048576 ] && [ $((off % 1048576)) = 0 ] || { echo "bad offset $n $off"; exit 1; }
  sz=$(stat -c%s img/${n}_a.img); echo "$n $((off/1048576)) $sz $(( (sz+1048575)/1048576 ))"; ln img/${n}_a.img $S/$n.img; done > $S/layout.txt
[ $(wc -l < $S/layout.txt) = 7 ] || { echo "layout incomplete"; exit 1; }
cp /mnt/c/zte/backup/out/gki-susfs/boot_susfs240_linux.img $S/boot.img
cp /mnt/c/zte/backup/out/gki-susfs/init_boot_clean.img $S/init_boot.img
for p in vendor_boot dtbo vbmeta; do cp /mnt/c/zte/nx-packages/inputs/evox-full/$p.img $S/; done
cp $X/vbmeta_system.img $S/
sed -e "s/@VERSION@/$VER/" -e "s/@ROM@/$ROM/g" /mnt/c/zte/backup/tools/evox/twrp-update-binary.sh > $S/META-INF/com/google/android/update-binary
echo "# dummy - update-binary is a shell script" > $S/META-INF/com/google/android/updater-script
cat > $S/README.txt <<EOT
$ROM $VER for RedMagic 10 Pro / 10S Pro (NX789J) - TWRP flashable, DIRTY FLASH.
Data is NOT erased. Only for phones that already run $ROM from these builds.
Coming from another ROM: format data in TWRP first (Wipe > Format Data), or the phone will boot loop.
Writes to the ACTIVE slot only: boot, init_boot, vendor_boot, dtbo, vbmeta, vbmeta_system, super.
Firmware (bootloaders, modem, TrustZone) is never touched. Every write is read back and SHA-256 checked.
Don't switch slots in TWRP before flashing; flash on the slot you boot from.
EOT
cd $S; sha256sum *.img > sha256.txt
rm -f $OUTZ; zip -1 -q -r $OUTZ META-INF README.txt layout.txt sha256.txt *.img
sha256sum $OUTZ | sed "s#  .*/#  #" > $OUTZ.sha256; ls -l $OUTZ; cat $OUTZ.sha256
