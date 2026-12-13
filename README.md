<img src="docs/readme/icon.svg" width="96" height="96" alt="">

# Stillo Linux

The Stillo installation image: an Arch Linux based live system that boots straight into the [Stillo desktop](https://github.com/0xhashit/stillo-desktop) and opens the Stillo installer. It carries Firefox, the Stillo apps, yay for the AUR, media codecs and Stillo's automatic updates, drivers and backups.

![The installer](docs/readme/st-installer.webp)

| Choosing a disk | Software Update |
| --- | --- |
| ![Disk](docs/readme/cut-inst-disk.webp) | ![Updates](docs/readme/st-updates.webp) |

## Download

Images are published under [Releases](../../releases) as one `.iso` file with a `.sha256` file; check the download with `sha256sum -c stillo-*.iso.sha256`. You need 2 GB of memory (4 GB works best) and a 10 GB disk.

## Building

`iso/` is the archiso profile, and `iso/build` builds the image from a full Stillo source tree (the desktop with every app). Put the tree together and build it on Arch or Manjaro with `archiso` installed:

    tools/assemble-tree ~/stillo-tree        # stillo-desktop + app repositories + iso/
    ~/stillo-tree/packaging/arch/build-package
    ~/stillo-tree/iso/build --reuse

The image lands in `iso/out/`. Details, what is on the image and how to test it in a VM: [iso/README.md](iso/README.md).

## Release workflow

[Release ISO](.github/workflows/release-iso.yml) does the same on a GitHub runner, inside an Arch Linux container, and publishes the image as a release. A GitHub Release file must be under 2 GiB, so the run stops without publishing when the image is larger. Run it from the Actions tab (it builds `main` of every repository as a pre-release by default) or push a `v*` tag. It needs the repository secret `STILLO_SOURCES_TOKEN`, a token that can read the other private Stillo repositories.
