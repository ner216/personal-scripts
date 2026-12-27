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
│   ├── hide-apps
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
| [`tools/hide-apps`](tools/hide-apps) | Interactive desktop application hide/unhide utility. Searches `/usr/share/applications` and `~/.local/share/applications`, supports selecting multiple desktop files, and can either add `Hidden=true`, move desktop files to `~/.config/hidden-desktop-files`, or unhide all found hidden apps. |
| [`tools/nvswap`](tools/nvswap) | Fedora-oriented NVIDIA/Nouveau driver switcher and NVIDIA driver installer. It stages proprietary NVIDIA or Nouveau driver settings, can disable or re-enable the NVIDIA PCI device, and supports Dell HybridGraphics firmware options. |
| [`tools/prime-configure`](tools/prime-configure) | Sets Ubuntu NVIDIA Prime mode (`intel`, `hybrid`, or `nvidia`) and updates Dell's HybridGraphics firmware setting to match. NVIDIA mode blacklists the Intel `i915` and `xe` drivers; other modes remove that blacklist. Use `prime-configure MODE`, `--set MODE`, or `-b/--block-intel` to configure it, `--query` to read the current mode, and `--power-mode` to read the GPU power state. Terminal output uses ANSI coloring when supported; set `NO_COLOR=1` to disable it. |
| [`tools/set-fan`](tools/set-fan) | Sets an NVIDIA GPU fan to one of three preset speeds (`min`, `mid`, or `max`) or returns fan control to automatic (`auto`). Requires root and a working `nvidia-settings` installation. |
| [`tools/extract.sh`](tools/extract.sh) | Extracts files from a compiled GTK `gresource` bundle into the `extracted_theme/` directory, preserving the resource paths. |

### Hide desktop applications

Run the interactive utility:

```bash
./tools/hide-apps
```

Enter one or more application names separated by spaces to search both
`/usr/share/applications` and `~/.local/share/applications`. For example,
`firefox vlc` searches for both applications. Select one or more desktop files
using numbers, comma-separated numbers, ranges, or `all`, for example
`1,3-5` or `all`. Use `c` to cancel a selection and `q` to quit the main menu.

- **Shallow hide** adds `Hidden=true` to the desktop entry. For system desktop
  files, it creates a matching override in `~/.local/share/applications`.
- **Full hide** moves the desktop file to `~/.config/hidden-desktop-files`.
- **Show hidden apps** lists shallow- and full-hidden desktop files. Select
  one or more entries to unhide them, or choose `all` to unhide every found
  hidden app.
- **Unhide** removes the `Hidden=true` override or restores a full-hidden
  desktop file to its original location.

Full hiding or restoring system desktop files uses `sudo -A`. Terminal colors
are enabled only in interactive terminals and can be disabled by setting
`NO_COLOR`.

## Important Notes

- These scripts are independent utilities, not a single installer.
- Hardware and firmware controls are model-dependent; a missing interface or
  unsupported device may prevent a tool from working.
