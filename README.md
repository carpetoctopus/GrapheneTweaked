> **Disclaimer**: this project is not affiliated with GrapheneOS. 

# GrapheneTweaked
This project is a fork of GrapheneOS called 'GrapheneTweaked'. As the name implies, it adds some tweaks to the original OS.
The source code is available on [Github](https://github.com/carpetoctopus/GrapheneTweaked).
The Github repo also contains pre-built images.

## Features implemented
See the README.md files inside the tweaks folders for the detailed list. In short:
- User toggleable system-wide immersive mode
- More flexible screen rotations
- Better Xbox Wireless Controller support
- Custom boot animation
- More flexible SystemUpdater app
- User toggleable exploit protection for system apps
- Miracast wireless screen mirroring

## Features planned
In no particular order:
- VR desktop
- Wireless ADB without wifi connection
- Aeroplane mode control of NFC
- Userscript support in Vanadium
- Extended reboot menu
- You tell me

# Install from released image
If downloading the image file manually, make sure to download the one corresponding to your device's codename, the desired GrapheneOS build number and the desired GrapheneTweaked build number.

## First time install
When installing GrapheneTweaked for the first time, or from a different ROM, flashing the factory image is necessary since the signing keys will differ between the old and new ROM.

This will wipe all data on the phone, so a backup is necessary beforehand.

After backing-up, follow the instructions at [GrapheneOS/install](https://grapheneos.org/install/cli#flashing-factory-images) using the install zip file provided in this repo's releases.

## OTA install
If the device is already running GrapheneTweaked, an updated version can be installed without having to erase all the data on the phone.

### Sideloading using adb
Follow the instructions at [GrapheneOS/sideloading](https://grapheneos.org/usage#updates-sideloading) using the full OTA zip file provided in this repo's releases.

### Using the SystemUpdater app
On the device, go to Settings / System / System updates. Check that the update server url is correct and tap the 'Check for updates' button.  

# Build from source
Follow the instructions at [GrapheneOS/build](https://grapheneos.org/build) to setup and build a stock image. Set `OFFICIAL_BUILD=true` to include the SystemUpdater app in the image.

Afterwards, apply the patches and rebuild.

For example, building a Pixel 10a image based on GrapheneOS tag n°2026061600 and GrapheneTweaked tag n°2026060403, patch using the following command:

```
$ GrapheneTweaked/stallion/2026061600/2026060403/apply_kernel_patches.sh /path/to/kernel/
$ GrapheneTweaked/stallion/2026061600/2026060403/apply_android_patches.sh /path/to/grapheneos/
```

Then rebuild as normal.

It is possible to try and apply patches made against a build tagged with a different version than the version of the build where they are applied. In that case, the patching process may give errors which will need to be fixed manually.

# Structure
The files are stored in subdirectories, arranged in the following folder hierarchy:
1. _device-codename_: the device used as target during the build process
1. _grapheneos-build-number_: build number of the GrapheneOS release the patches were made and tested against.
1. _graphenetweaked-build-number_: build number of the GrapheneTweaked release.
1. _build-type_: where the patches should be applied, either android (GrapheneOS build folder) or kernel (device-specific kernel build folder).
1. _feature-number_: numbered folder containing the patches pertaining to a specific feature. Patches are applied in order.

# Porting to other devices
There is nothing inherently device-specific to the tweaks provided in this project, the patches can be easily ported to other GrapheneOS devices. However since I only have access to a Pixel 10a, I can only test the provided images specific to this device. The provided images specific to other devices are untested by me (but should work).
If anyone wants me to port the patches to a new GrapheneOS compatible device, send me a message.

# Credits
- [GrapheneOS](https://grapheneos.org)
- [LineageOS](https://lineageos.org)
- [Xpadneo](https://atar-axis.github.io/xpadneo/)
- Qwen3.6-35B-A3B
