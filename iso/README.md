# Stillo installation image

`iso/` is an archiso profile. The image boots into the Stillo desktop (Wayland, signed in as `live`) and opens the
installer, `stillo-installer`.

## Building

First time only:

    sudo pacman -S --needed archiso

Then, from the top of the tree:

    iso/build

What it does:

1. Rebuilds the Stillo packages with `packaging/arch/build-package` when any file in the tree is newer than the
   newest `stillo` package in `packaging/arch/out/`. `iso/build --rebuild` always rebuilds them, and
   `iso/build --reuse` (or `STILLO_SKIP_PACKAGES=1`) never does.
2. Picks the newest `stillo`, `stillo-terminal`, `stillo-greeter` and `stillo-calendar` by version and checks that all
   four come from the same build. They go into a small pacman repository in `iso/repo/`.
3. Assembles the profile in `iso/work/profile/` from archiso's `releng` boot files and this directory, and runs
   `mkarchiso` as your user. Downloads come from three Arch mirrors (see `pacman.conf`) into a private cache,
   `iso/work/cache/`, because Manjaro's cache has files with the same names and other signatures.
4. Writes `iso/out/stillo-YYYY.MM.DD-x86_64.iso` with a `.sha256` and a `.packages` list. `iso/out/` keeps the
   three newest images.

The build needs about 8 GB free and holds a lock, so a second `iso/build` waits for the first.

To upload each image after building, copy `publish.conf.example` to `publish.conf` and set
`STILLO_PUBLISH_DEST`.

## What is on the image

`packages.x86_64` lists the live system, which is also what the installer copies to the disk. The installer's Apps
page (`src/installer/apps.c`) offers more apps to download from the Arch repositories while installing, and lets
the person leave out the everyday apps that are on the image. Keep the `on_image` items there in step with
`packages.x86_64`.

Streaming and video: Firefox is on the image and is the default browser (`airootfs/etc/xdg/stillo-mimeapps.list`;
Web is next when Firefox is left out). `airootfs/usr/lib/firefox/defaults/pref/stillo.js` turns on DRM, so Firefox
downloads Google's Widevine module on its first start and plays Netflix and similar services (Linux browsers get
720p from Netflix). Google Chrome and Chromium with `chromium-widevine` are AUR choices on the Apps page. The
GStreamer good/bad/ugly/libav plugins and ffmpeg cover the common formats; VA-API hardware decoding comes from mesa
(AMD, nouveau), `intel-media-driver` and `libva-intel-driver` (Intel), and `libva-nvidia-driver` with the NVIDIA
driver from the Apps page. `vainfo` shows what the hardware decodes.

The AUR: `yay` (built by `iso/build` from the reviewed recipe in `aur/yay-bin`, see `aur/README.md`) and
`base-devel` are on the image, so installed systems can `yay -S` right away. The installer builds the Apps page's
AUR items and any More Packages name that is not in the Arch repositories with yay, as the new account, through a
temporary `/etc/sudoers.d/zz-stillo-installer-aur` rule (it must sort after the stock `wheel` rule) that it removes
afterwards.

Size: the image stays under 2 GiB so it is one file on a GitHub release (the release workflow refuses larger ones).
It has one kernel (linux-lts) and no CJK fonts or kernel headers; the installer downloads linux when Latest is chosen
and noto-fonts-cjk for Chinese, Japanese or Korean, and Drivers adds broadcom-wl-dkms on Macs that use wl. The
squashfs is xz. Check `ls -l iso/out` before publishing.

Requirements: 2 GB of memory for the live system (4 GB works best; below about 1.8 GB a greetd drop-in shows a
message instead of starting the desktop, `stillo.nomemcheck` on the kernel line skips it) and a 10 GB disk (the
system takes about 5 GB; the swap file shrinks on small disks). Without GPU rendering (a VM without 3D) the desktop
draws in software.

`airootfs/` holds the live-only parts: the `live` account, the greetd autologin into `stillo-live-session`, and
the pacman keyring service. The installer removes them from the installed system and gives that system its own
pacman keyring.

## Testing

Boot the image in a private VM with a scratch disk, never on a real machine's disks:

    qemu-img create -f qcow2 /tmp/stillo-test.qcow2 32G
    cp /usr/share/edk2/x64/OVMF_VARS.4m.fd /tmp/stillo-vars.fd
    qemu-system-x86_64 -enable-kvm -machine q35 -cpu host -smp 4 -m 6144 \
      -drive if=pflash,format=raw,readonly=on,file=/usr/share/edk2/x64/OVMF_CODE.4m.fd \
      -drive if=pflash,format=raw,file=/tmp/stillo-vars.fd \
      -drive file=/tmp/stillo-test.qcow2,if=virtio,format=qcow2 \
      -device virtio-vga -nic user,model=virtio-net-pci \
      -cdrom iso/out/stillo-YYYY.MM.DD-x86_64.iso -boot order=d

Leave out `-drive if=pflash...` lines to test BIOS booting.
