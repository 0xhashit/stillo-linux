<img src="docs/readme/icon.svg" width="96" height="96" alt="">

# Stillo Linux

The Stillo installation image: an Arch Linux based live system that boots straight into the [Stillo desktop](https://github.com/stillo-org/stillo-desktop) and opens the Stillo installer. It carries Firefox, the Stillo apps, yay for the AUR, media codecs and Stillo's automatic updates, drivers and backups. The image is about 1.7 GB and boots with the LTS kernel; the newest kernel, CJK fonts and the Wi-Fi headers for older Macs are downloaded during installation when you choose them.

![The installer](docs/readme/st-installer.webp)

| Choosing a disk | Software Update |
| --- | --- |
| ![Disk](docs/readme/cut-inst-disk.webp) | ![Updates](docs/readme/st-updates.webp) |

## Download

Get the newest image from [Releases](https://github.com/stillo-org/stillo-linux/releases/latest) or [stillo.org](https://stillo.org/download.html): one `.iso` file with a `.sha256` file. Check the download with `sha256sum -c stillo-*.iso.sha256`, then write it to a USB stick or boot it in a VM. You need 2 GB of memory (4 GB works best) and a 10 GB disk.

## Building

`iso/` is the archiso profile, and `iso/build` builds the image from a full Stillo source tree (the desktop with every app). Put the tree together and build it on Arch or Manjaro with `archiso` installed:

    tools/assemble-tree ~/stillo-tree        # stillo-desktop + app repositories + iso/
    ~/stillo-tree/packaging/arch/build-package
    ~/stillo-tree/iso/build --reuse

The image lands in `iso/out/`. Details, what is on the image and how to test it in a VM: [iso/README.md](iso/README.md).

## Release workflow

[Release ISO](.github/workflows/release-iso.yml) does the same on a GitHub runner, inside an Arch Linux container, and publishes the image as a release. A GitHub Release file must be under 2 GiB, so the run stops without publishing when the image is larger. Run it from the Actions tab (it builds `main` of every repository as a pre-release by default) or push a `v*` tag. While the Stillo repositories were private it read them with the secret `STILLO_SOURCES_TOKEN`; with public repositories the secret is optional.

## Package workflow

[Publish packages](.github/workflows/publish-packages.yml) builds every Stillo package for Arch, Ubuntu 24.04, Ubuntu 26.04 and Debian 13 after each push to `main` in any Stillo repository, then signs them and publishes them to the pacman and APT repositories on [stillo.org](https://stillo.org/packages.html). The other repositories only start it. It publishes when the repository variable `STILLO_PUBLISH` is `true`; otherwise the packages can be downloaded from the run.

## License

Apache-2.0, see [LICENSE](LICENSE) and [NOTICE](NOTICE). `iso/profiledef.sh` and `iso/airootfs/etc/mkinitcpio.conf.d/archiso.conf` are adapted from archiso's releng profile and stay under GPL-3.0-or-later. The image itself carries the licenses of the Arch Linux packages on it.
