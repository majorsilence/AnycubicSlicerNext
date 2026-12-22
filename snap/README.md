# Snap package

This snap repackages the official Anycubic Slicer Next `.deb`. It does **not**
build from the source in this repository.

## Build

```bash
sudo snap install snapcraft --classic
sudo snap install lxd
sudo lxd init --auto
snapcraft pack   # run from the repository root
```

## Install and run

```bash
sudo snap install --dangerous ./anycubic-slicer-next_*_amd64.snap
# only needed to open files under /media or /run/media
sudo snap connect anycubic-slicer-next:removable-media
anycubic-slicer-next
```

## Update to a new release

Get the version, file name and SHA256 from the
[package index](https://cdn-universe-slicer.anycubic.com/prod/dists/noble/main/binary-amd64/Packages),
then set `version`, `source` and `source-checksum` in `snapcraft.yaml`.

## Known limitations

- amd64 only.
- Uses X11 (`GDK_BACKEND=x11`).
- Confinement blocks the single-instance check, so a second launch does not hand
  files over to the running window.
