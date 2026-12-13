# AUR packages on the image

The image's `[stillo]` repository also carries these AUR packages, built by `iso/build` from the reviewed copies here
(not fetched from the AUR at build time, so a changed AUR recipe never reaches the image unreviewed):

- `yay-bin/`: yay, the AUR helper. Installed systems use it to build AUR packages (`yay -S name`), and the installer
  uses it for AUR apps and for names in More Packages that are not in the Arch repositories.
- `mbpfan/`: fan control for Intel Macs (MacBook Pro, Air, iMac), written for the image from the upstream v2.4.0
  release with a pinned checksum. It is enabled on the image, but a drop-in starts it only where Apple's SMC is
  (`/sys/devices/platform/applesmc.768`), so other computers never run it.

To update one, copy the new PKGBUILD from `https://aur.archlinux.org/<name>.git`, read the diff, and run `iso/build`.
A package is rebuilt only when its pkgver-pkgrel has no built file in `iso/work/aur`.
