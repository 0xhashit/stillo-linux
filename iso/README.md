# Stillo installation image

`iso/` is an archiso profile. The image boots into the Stillo desktop (Wayland, signed in as `live`) and opens the
installer, `stillo-installer`.

## Building

First time only:

    sudo pacman -S --needed archiso python libisoburn libarchive squashfs-tools

Then, from the top of the tree:

    iso/build

What it does:

1. Rebuilds the Stillo packages with `packaging/arch/build-package` when any file in the tree is newer than the
   newest `stillo` package in `packaging/arch/out/`. `iso/build --rebuild` always rebuilds them, and
   `iso/build --reuse` (or `STILLO_SKIP_PACKAGES=1`) never does.
2. Picks the newest version of each Stillo desktop package, checks that they come from the same build
   and puts the selected archives into a small pacman repository in `iso/repo/`.
3. Assembles the profile in `iso/work/profile/` from archiso's `releng` boot files and this directory, and runs
   `mkarchiso` as your user. Downloads come from three Arch mirrors (see `pacman.conf`) into a private cache,
   `iso/work/cache/`, because Manjaro's cache has files with the same names and other signatures.
4. Verifies the new image against the selected archives before replacing a same-day image,
   pruning older builds or uploading anything. `iso/out/` keeps the three newest verified
   `stillo-YYYY.MM.DD-x86_64.iso` images, each with a `.sha256` and a `.packages` list.

The build needs about 8 GB free and holds a lock, so a second `iso/build` waits for the first.

To upload each image after building, copy `publish.conf.example` to `publish.conf` and set
`STILLO_PUBLISH_DEST`.

## Local Stillo GTK builds

Use the same `STILLO_GTK_PACKAGES` directory for the desktop and image.
The local repository includes both GTK archives and the profile requests
them explicitly. With the variable unset, the image uses Arch GTK.
Switching between those modes triggers a desktop rebuild in automatic
mode. Reuse requires matching desktop dependencies.

```sh
export STILLO_GTK_PACKAGES=../stillo-repos/gtk3/stillo/out
packaging/arch/build-package
iso/build --check-packages
iso/build --reuse --local-only
```

`--check-packages` inspects existing desktop and GTK archives and exits
before the image build. `--local-only` skips the publish configuration
and upload even if a destination is set.

For VM tests, `iso/build --reuse --gtk-lab` requires the GTK pair and writes to
`iso/out/gtk-lab/`. It always skips publishing and keeps its three newest images
separate from release builds. Pass the resulting ISO to
`./vm/start stillo --verify-gtk --iso PATH` in the desktop checkout.

## Verifying an image

Every build runs `iso/verify`. To repeat the check as an ordinary user, keep
the original ISO filename and both sidecars together. Use `--packages` with
the directory of archives selected for **that build**. The next build replaces
`iso/repo/`. Omit this option for a downloaded release without local archives.

```sh
iso/verify iso/out/stillo-YYYY.MM.DD-x86_64.iso --packages iso/repo
iso/test-verify
```

The verifier checks the 2 GiB limit, ISO SHA-256, volume label and date, BIOS
and UEFI boot entries, kernel, initramfs and embedded SquashFS SHA-512. The
`.packages` file must match the ISO manifest byte for byte. Every name and
version must match the live pacman database. With `--packages`, each archive's
metadata must also match, including the complete desktop set and the paired
GTK packages for fork builds.

Release and lab images use Zstandard level 16 with 1 MiB blocks and duplicate
detection disabled. The verifier checks these settings and streams all file
data through `unsquashfs` without mounting the image or creating device nodes.
`iso/test-verify` creates tiny temporary media for both GTK modes and exercises
failure cases, including corrupt data with freshly recomputed checksums.
These checks require Python, xorriso, bsdtar and squashfs-tools. From a desktop checkout, run
`./vm/start stillo --check-install --iso PATH` to test an offline installation
on a fresh virtual disk followed by a disk-only boot. Keep both sidecars
beside the ISO. See `vm/README.md` for the guest checks.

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

The image stays below 2 GiB to fit in one GitHub release asset. It has one kernel (linux-lts)
and omits CJK fonts and kernel headers. The installer downloads linux when Latest is chosen
and noto-fonts-cjk for Chinese, Japanese or Korean. Drivers adds broadcom-wl-dkms on Macs that use wl.

Requirements: 2 GB of memory for the live system (4 GB works best; below about 1.8 GB a greetd drop-in shows a
message instead of starting the desktop, `stillo.nomemcheck` on the kernel line skips it) and a 10 GB disk (the
system takes about 5 GB; the swap file shrinks on small disks). Without GPU rendering (a VM without 3D) the desktop
draws in software.

`airootfs/` holds the live-only parts: the `live` account, the greetd autologin into `stillo-live-session`, and
the pacman keyring service. The installer removes them from the installed system and gives that system its own
pacman keyring.

## Testing

From the assembled Stillo tree, use `./vm/start stillo` to boot the newest image
in a diskless live session. Use `./vm/start stillo --install` to attach its
dedicated virtual install disk and `./vm/start stillo --disk` to boot that
disk after installation. See `vm/README.md` in stillo-desktop for headless
testing, package checks and the separate Ubuntu development guest.

For a standalone ISO checkout, boot QEMU with a private scratch disk.

    qemu-img create -f qcow2 /tmp/stillo-test.qcow2 32G
    cp /usr/share/edk2/x64/OVMF_VARS.4m.fd /tmp/stillo-vars.fd
    qemu-system-x86_64 -enable-kvm -machine q35 -cpu host -smp 4 -m 6144 \
      -drive if=pflash,format=raw,readonly=on,file=/usr/share/edk2/x64/OVMF_CODE.4m.fd \
      -drive if=pflash,format=raw,file=/tmp/stillo-vars.fd \
      -drive file=/tmp/stillo-test.qcow2,if=virtio,format=qcow2 \
      -device virtio-vga -nic user,model=virtio-net-pci \
      -cdrom iso/out/stillo-YYYY.MM.DD-x86_64.iso -boot order=d

Leave out `-drive if=pflash...` lines to test BIOS booting.
