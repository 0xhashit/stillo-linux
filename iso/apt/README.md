# Building a Stillo live image with APT

Use a disposable amd64 Ubuntu build VM and a complete source tree. Build the [native packages](../../packaging/debian/README.md)
first, then install `debootstrap ubuntu-keyring debian-archive-keyring grub-pc-bin grub-efi-amd64-bin
grub-common xorriso mtools squashfs-tools` in the build VM. Allow at least 12 GiB free in addition to
the package build roots. From the project root run one of these commands.

```sh
sudo iso/apt/build noble
sudo iso/apt/build resolute
sudo iso/apt/build trixie
```

The builder installs the selected distro kernel, firmware, desktop and installer into a fresh root,
makes a live-boot squashfs and writes an ISO, SHA-256 and package list in `iso/out/`. The builder
caches downloaded packages under `/var/cache/stillo-live/SUITE`. It keeps the base os-release so
APT, driver tools and Stillo agree on the release. Test images leave the public Stillo source disabled.
For release images add `--release` after the suite. APT then has to authenticate the public repository
and retrieve matching copies of all local Stillo packages before the builder proceeds.

The installer needs Secure Boot off. The confirmed target gets a GPT, an EFI partition, a separate
2 GiB boot partition, GRUB, and an ext4, XFS or Btrfs root with optional LUKS2. Choose a swap file
or no swap. Optional app downloads and driver recommendations can be completed after an offline install.
Installation replaces the live account and removes its sudo rule. The installed system uses the Stillo greeter.

Copy all three output files together to the KVM host. Use
`./vm/start stillo --check-install --iso /path/to/image.iso` to install on a temporary blank disk and
boot that disk offline. The lab checks the disk serial, the live marker, the checksum, package versions,
boot mounts, a signed-in shell and management backends. Verify BIOS, encryption, suspend, graphics
and recovery on separate test machines before release. A successful package build alone does not qualify an image.
