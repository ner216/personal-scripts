# Personal Scripts

A collection of personal Linux setup and hardware-management scripts. The tools
target different distributions and machines.

## Repository structure

```text
.
├── config/
│   ├── configure-ubuntu-lts.sh
│   ├── set-dolphin-fedora-udev.sh
│   ├── set-dolphin-ubuntu-udev.sh
│   └── setup-ros-container-env.sh
├── tools/
│   ├── dell-conf
│   ├── extract.sh
│   ├── nvswap
│   ├── prime-configure
│   └── set-fan
├── LICENSE
└── README.md
```

## Configuration scripts

| Script | Purpose and problem it solves |
| --- | --- |
| [`config/configure-ubuntu-lts.sh`](config/configure-ubuntu-lts.sh) | Configures a fresh Ubuntu installation: updates packages, optionally installs GNOME components and Flatpak, replaces the Snap Store, and can hide `~/Snap`. Its feature switches are at the top of the script, and it previews enabled actions before asking for confirmation. It is restricted to Ubuntu 24.04 and 26.04. **Only use on fresh Ubuntu install.** |
| [`config/set-dolphin-fedora-udev.sh`](config/set-dolphin-fedora-udev.sh) | Installs Fedora udev rules for Wii Remote/DolphinBar USB and `hidraw` access, then reloads the rules. This avoids requiring elevated access for Dolphin to use the controller. |
| [`config/set-dolphin-ubuntu-udev.sh`](config/set-dolphin-ubuntu-udev.sh) | Installs Ubuntu udev rules for Wii Remote/DolphinBar USB and `hidraw` access, then reloads the rules. The rules assign the device to `plugdev`, including for Bluetooth passthrough. |
| [`config/setup-ros-container-env.sh`](config/setup-ros-container-env.sh) | Sets up an Ubuntu container for ROS 2 Jazzy development. It installs developer and ROS packages, adds ROS environment setup to `.bashrc`, configures SSH access, and clones/updates the configured workspace. |

## Hardware and desktop tools

| Tool | Purpose and problem it solves |
| --- | --- |
| [`tools/dell-conf`](tools/dell-conf) | Unified Dell/Alienware firmware-control CLI for GPU mode, ACPI BlockSleep, and thermal profile. Changing settings requires root and the corresponding Dell firmware interface. |
| [`tools/nvswap`](tools/nvswap) | Fedora-oriented NVIDIA/Nouveau driver switcher and NVIDIA driver installer. It stages proprietary NVIDIA or Nouveau driver settings, can disable or re-enable the NVIDIA PCI device, and supports Dell HybridGraphics firmware options. |
| [`tools/prime-configure`](tools/prime-configure) | Sets Ubuntu NVIDIA Prime mode (`intel`, `hybrid`, or `nvidia`) and updates Dell's HybridGraphics firmware setting to match. NVIDIA mode blacklists the Intel `i915` and `xe` drivers; other modes remove that blacklist. Use `--set MODE` to change it or `--query` to read the current HybridGraphics value. |
| [`tools/set-fan`](tools/set-fan) | Sets an NVIDIA GPU fan to one of three preset speeds (`min`, `mid`, or `max`) or returns fan control to automatic (`auto`). Requires root and a working `nvidia-settings` installation. |
| [`tools/extract.sh`](tools/extract.sh) | Extracts files from a compiled GTK `gresource` bundle into the `extracted_theme/` directory, preserving the resource paths. |

## Important Notes

- These scripts are independent utilities, not a single installer.
- Hardware and firmware controls are model-dependent; a missing interface or
  unsupported device may prevent a tool from working.
