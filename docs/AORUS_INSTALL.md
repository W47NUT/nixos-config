# Install AORUS

AORUS has since been installed and boots successfully. The original installation
steps below are retained for reference; do not reinstall to address the graphical
login loop. Its targeted fix is deployed and working; see
[AORUS_LOGIN_FIX.md](AORUS_LOGIN_FIX.md) for the historical correction and
[SYNCHRONIZATION.md](SYNCHRONIZATION.md) for the current Git-clone migration.

The actual installer-generated hardware configuration is integrated, and the real
`aorus` target is the installation target. **Never install `aorus-preflight`.**
See [IMPLEMENTATION.md](IMPLEMENTATION.md) for final real-target build evidence.

## Current machine state

On 2026-11-29 the owner reported the NixOS 26.05 minimal installer booted in native
UEFI mode, Windows removed, and the internal WD_BLACK NVMe partitioned as GPT:

- 1 GiB FAT32 EFI filesystem mounted at `/mnt/boot`.
- Remaining space as ext4 mounted at `/mnt`.
- No encryption or swap; external SanDisk disconnected.

The transferred `/tmp/aorus-hardware-configuration.nix` is preserved byte-for-byte
at `hosts/x86_64-linux/aorus/hardware-configuration.nix`. It identifies root UUID
`434f3094-c812-4007-ac2a-41508aa7e075` and EFI UUID `A3A4-CAFA`, Intel KVM,
storage/USB initrd modules and Intel microcode. AORUS retains stateVersion `26.05`;
no Dell storage or monitor configuration is imported. Do not import the installer's
generic `configuration.nix` or regenerate/reformat storage to follow this guide.

Read-only SSH inspection reached the installer but noninteractive authentication
was rejected. Mounts, GPT/size and native UEFI are therefore owner-reported until
the checks below are run locally. No remote installation, activation, partitioning,
formatting or reboot was performed. Keep the SanDisk disconnected.

The RTX 3070 Ti must drive the display (the 12900KF has no integrated graphics).
Unsigned systemd-boot requires Secure Boot disabled unless a separate signing setup
is provided. Do not flash firmware merely to follow this guide.

## Transfer the final installation source (on Dell)

The final archive contains the reviewed working source, including new files and
`flake.lock`; it excludes `.git`, the untracked Dell backup and generated/runtime
files. A remote clone or `git archive HEAD` would omit the uncommitted cleanup and
hardware integration. Preserve the Dell checkout, branches, stash and backup. Old
Git history contains previously reported conversation material, removed from the
current tree at Stage 1. Consolidation preserves existing history without copying
that material into new files. Restore the authoritative history by cloning main;
do not initialize an unrelated replacement history on AORUS.

Run on Dell (SSH/SCP may prompt for the installer's password):

```sh
cd /tmp
sha256sum -c aorus-install-source-real.tar.gz.sha256
scp -F /dev/null aorus-install-source-real.tar.gz aorus-install-source-real.tar.gz.sha256 aorus-install-source-real.system-path nixos@192.168.1.218:/tmp/
ssh -F /dev/null nixos@192.168.1.218
```

`-F /dev/null` avoids Dell's broken system SSH include permissions. Verify any
first-connection host-key prompt against the installer; never disable host checking.

## Verify and install (owner runs on AORUS)

These commands perform the installation **only when you run them**. First inspect
`lsblk` to confirm both mounted filesystems belong to the internal WD_BLACK and
no SanDisk is attached. Confirm the EFI partition is 1 GiB and the disk uses GPT.
No disk names are guessed and no partition/format commands are needed.

```sh
lsblk -e 7 -o NAME,MODEL,TRAN,SIZE,TYPE,PTTYPE,FSTYPE,UUID,MOUNTPOINTS
findmnt -R /mnt
```

Run the following as one shell block. It stops if UEFI, UUIDs, filesystem types,
checksum or an existing destination fails a check. If `/mnt/etc/nixos-config`
already exists, inspect and preserve it; do not extract over unknown contents.

```sh
set -eu
cd /tmp
sha256sum -c aorus-install-source-real.tar.gz.sha256
test -d /sys/firmware/efi
test "$(findmnt -n -o UUID -M /mnt)" = 434f3094-c812-4007-ac2a-41508aa7e075
test "$(findmnt -n -o FSTYPE -M /mnt)" = ext4
test "$(findmnt -n -o UUID -M /mnt/boot)" = A3A4-CAFA
test "$(findmnt -n -o FSTYPE -M /mnt/boot)" = vfat
test ! -e /mnt/etc/nixos-config
test ! -L /mnt/etc/nixos-config
sudo install -d -m 0755 /mnt/etc
sudo tar --no-same-owner -xzf /tmp/aorus-install-source-real.tar.gz -C /mnt/etc
cd /mnt/etc/nixos-config
nix --extra-experimental-features 'nix-command flakes' eval --no-write-lock-file --option allow-import-from-derivation false --raw path:/mnt/etc/nixos-config#nixosConfigurations.aorus.config.system.build.toplevel.drvPath
nix --extra-experimental-features 'nix-command flakes' build --no-write-lock-file --no-link --print-out-paths path:/mnt/etc/nixos-config#nixosConfigurations.aorus.config.system.build.toplevel > /tmp/aorus-installer-built-system
cmp /tmp/aorus-install-source-real.system-path /tmp/aorus-installer-built-system
sudo nixos-install --root /mnt --flake path:/mnt/etc/nixos-config#aorus --no-write-lock-file --option experimental-features 'nix-command flakes'
sudo nixos-enter --root /mnt -c 'passwd w47nut'
```

The source archive is not a binary system closure. The installer needs Internet
access and sufficient disk space to fetch the locked inputs/packages and build
uncached paths. No dependency update is required. `path:` includes all source even
before Git tracking. The `cmp` check verifies the built system matches the exact archive build
validated on Dell. The evaluation/build and installation must all
succeed; do not substitute the software fixture or bypass a failed check.

Read the installer result and set the root recovery password when prompted. Set
`w47nut`'s password before reboot: no password or SSH authorized key is embedded
in this repository. Track/review the hardware file before using a Git flake reference.
After successful installation and password setup, exit rescue shells, unmount
cleanly, remove installer media and reboot yourself. Retain recovery media.

## First boot acceptance

- Log into Hyprland; check `hyprctl configerrors`, shell/shortcuts, wallpaper picker
  and hourly rotation. Log out fully and try Niri/DMS; DMS must be inactive under
  Hyprland and active under Niri. Both use Zen and preserve the shared customization.
- Check `nvidia-smi`, `vulkaninfo --summary`, and `/run/opengl-driver-32/lib`.
  Check `systemctl --failed` and `systemctl --user --failed`; test audio, Wi-Fi,
  Ethernet, Bluetooth, controller input and suspend/resume. Driver compilation
  does not certify NVIDIA display behavior, VRR or suspend on this motherboard.
- Launch Steam, sign in, enable Steam Play for needed titles, and choose Proton
  or Proton GE per game. Test a known title before importing a whole library.
  Optional Steam launch options: `gamemoderun %command%`, or
  `mangohud gamemoderun %command%`. Verify the overlay and
  `gamemoded -t` separately before combining them.
- Use Lutris for Battle.net/WoW with a managed Wine runner/prefix; use XIVLauncher
  for FFXIV. Runners, game assets, credentials and subscriptions are user-managed,
  not embedded in Nix. Do not run game installers as root. Account, anti-cheat,
  launcher updates and individual game compatibility require live tests.
- Run `sudo tailscale up` interactively when ready. Verify SSH on the intended
  network; current shared SSH policy permits password login and opens TCP 22.
  Install authorized keys before considering password-login restrictions.
- Verify Docker with your normal development workflow. Install Codex separately
  through the official installer. Do not add Ollama, inference frameworks,
  autonomous agents or CUDA AI packages to this machine.

## EFI filesystem permission follow-up

Read-only live inspection on 2026-11-29 confirmed bootctl warnings that both the
`/boot` mount backing the random seed and `/boot/loader/random-seed` are world
accessible. The actual vfat mount uses `fmask=0022,dmask=0022`; both paths report
mode 0755. This matches the preserved generated hardware file.

The correction is recorded separately from the session-launch fix: a future
AORUS host-module override should select `fmask=0077,dmask=0077`, followed by an
owner-operated deployment/remount or reboot and verification of mode 0700. FAT
permissions come from mount masks, so `chmod` is not a persistent correction.
Keep the generated hardware capture unchanged and do not change Dell mounts.
This permission correction is **not applied by the login-fix bundle**.

Read-only inspection on the installed AORUS system:

```sh
findmnt -M /boot -o TARGET,SOURCE,FSTYPE,OPTIONS
stat -c '%a %U:%G %n' /boot
```

No further storage preparation or reinstallation is needed. The login fix is
deployed, and main is authoritative. Use SYNCHRONIZATION.md to replace the source
snapshot and transfer wallpapers without activating another system generation.
