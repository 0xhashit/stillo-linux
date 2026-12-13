#!/usr/bin/env bash
# shellcheck disable=SC2034
# Archiso profile for the Stillo image. The live session is the Stillo desktop
# with stillo-installer opened on top.

iso_name="stillo"
iso_label="STILLO"
iso_publisher="Stillo <https://stillo.org>"
iso_application="Stillo live and install image"
iso_version="$(date +%Y.%m.%d)"
install_dir="stillo"
buildmodes=('iso')
# GRUB on UEFI so the menu can wear Stillo's theme; systemd-boot has no themes.
bootmodes=('bios.syslinux' 'uefi.grub')
arch="x86_64"
# Room for the browser and the installer on the live overlay. quiet keeps the boot text short.
kernel_params_x86_64="quiet splash loglevel=3 rd.udev.log_level=3 cow_spacesize=2G"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
# xz with the x86 filter (as archiso's own image uses) keeps the image under 2 GiB, one GitHub release file.
airootfs_image_tool_options=('-comp' 'xz' '-Xbcj' 'x86' '-b' '1M' '-Xdict-size' '1M')
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/etc/gshadow"]="0:0:400"
  ["/root"]="0:0:750"
  ["/usr/local/bin/stillo-live-session"]="0:0:755"
  ["/usr/local/bin/stillo-live-memory-check"]="0:0:755"
  ["/usr/local/bin/stillo-live-setup"]="0:0:755"
)
