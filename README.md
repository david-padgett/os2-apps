# os2-apps

## About
This repository contains source code for [OS/2](https://en.wikipedia.org/wiki/OS/2)-based apps.  The apps and libraries in this repo are written in [REXX](https://en.wikipedia.org/wiki/Rexx).

Many of these apps served a purpose.  Some did not.

All of this code was written during the golden age of OS/2.  Among the goals of this repo is to preserve as much as possible of the original code.

## OS
* [OS/2](https://en.wikipedia.org/wiki/OS/2)

## Toolchain
* [VirtualBox](https://www.virtualbox.org)
* [OS/2 Warp 4 ISO](https://winworldpc.com/product/os-2-warp-4/os-2-warp-40)

## Setup

### VirtualBox
The easiest way to make these script available to the OS/2 guest in VirtualBox is to create a floppy disk that can be mounted via the VirtualBox UI.

#### MacOS
```shell
hdiutil create -size 1440k -fs "MS-DOS FAT12" -layout NONE -os2-apps/src -format UDRW -ov os2-apps.dmg
```

### Linux (Not tested)
```shell
# Create blank image
dd if=/dev/zero of=os2-apps.img count=1440 bs=1k

# Format to FAT12
mkfs.msdos os2-apps.img

# Mount the image file
mkdir -p /mnt/floppy
sudo mount -o loop,uid=$UID,gid=$(id -g) os2-apps.img /mnt/floppy

# Copy files to image file
cp src/*.CMD /mnt/floppy

# Unmount image file
sudo umount /mnt/floppy

```

## License

[MIT](https://opensource.org/license/mit)