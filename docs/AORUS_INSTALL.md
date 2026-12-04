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

The installer needs Internet access and disk space for the locked inputs and
uncached packages. The `path:` reference here is for the verified, extracted
installation archive. It copies every file in that directory. Use the Git-based
procedure below for deployments from a checkout. The `cmp` check verifies the
built system matches the exact archive build validated on Dell. The evaluation,
build, and installation must all succeed.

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

## Lutris, Battle.net and WowUp-CF

AORUS selects Lutris 0.5.23 and WowUp-CF 2.25.5 from the same dedicated nixpkgs
pin at `e713fda5ec9fad59317d86214b1ee646a11896ea`, the tested package set.
Each app ships its upstream launcher and matching FHS library set. The existing
Battle.net application entry calls `env LUTRIS_SKIP_INIT=1 lutris lutris:rungameid/1`
through PATH. The Steam shortcut also targets Lutris game ID 1.
Leave Steam's forced compatibility tool off for this Linux shortcut. If Steam
cannot resolve the command after a fresh login, set its **Target** to
`"/run/current-system/sw/bin/lutris"` and keep its existing launch options.
The system Steam package, Steam GE-Proton, NVIDIA driver, Vulkan, MangoHud and
32-bit graphics still use the existing system inputs. Lutris settings, prefixes,
runners and UMU runtimes, and WoW Forever's game, addon, WTF, WowUp and Spoken
Players TTS files remain user-managed. Nix owns the
application packages and launcher entries.

An earlier Battle.net launch worked with **GE-Proton 11-15 through UMU** after turning off
**Configure → System options → Enable Feral GameMode** for that entry. Keep
that setting for Battle.net. Lutris prepends `gamemoderun` when enabled, and the
NixOS helper adds both `LD_PRELOAD` and `LD_LIBRARY_PATH` to the UMU launch. The
tested Lutris uses glibc 2.44, whose libc needs the private
`__pointer_chk_guard` symbol exported by its matching loader. An isolated test
with the host's glibc 2.42 loader and Lutris's 2.44 libc reproduced the same
symbol error. This establishes a loader/library mismatch that fits the symptoms.
The exact loader selected by Battle.net during the failure remains unverified.
GameMode stays available to Steam and other games.
See [Battle.net and WoW diagnostics](AORUS_WOW_DIAGNOSTICS.md) to check the
active runner and compare a good launch with a flickering one.

### WowUp-CF sandbox limitation

The pinned WowUp-CF 2.25.5 desktop launcher inherits `--no-sandbox` from the
upstream desktop entry. The flag disables Chromium's sandbox for all processes,
including renderers and utility processes. See [Electron's process sandboxing
documentation](https://www.electronjs.org/docs/latest/tutorial/sandbox#disabling-chromiums-sandbox-testing-only).

The FHS wrapper provides the expected Linux libraries and filesystem layout. It
still allows access to user files. If malicious content gains code execution in
an unsandboxed process, it could read or modify files available to your account,
including WoW addons and settings. The investigation did not complete the
isolated graphical acceptance test and found no evidence of compromise.

The package and launcher remain pinned to preserve the working addon workflow.
Explicit owner acceptance of this security debt is pending. Defer the launcher
correction until a sandboxed launch can be verified with the existing addon
workflow in an isolated graphical session.

## EFI random-seed filesystem permissions

The earlier AORUS ESP mount at `/boot` used `fmask=0022,dmask=0022`, with mode 0755
on both the mount and the random-seed file. The running AORUS mount now uses
`fmask=0077,dmask=0077` for root-only access, as declared in the host module.
The installer-generated hardware file and the existing device and filesystem
type are preserved. VFAT supplies permissions from mount options. A fresh boot
applies them without manually changing the live mount or seed.

## Deploy the reviewed workstation

After approval, verify that the checkout's `HEAD` is the reviewed `main` revision.
Run this in Zsh on AORUS. Both commands use the same commit. The boot action
stages a generation for the next boot.

```zsh
cd /etc/nixos-config &&
  [[ $(hostname) == aorus ]] &&
  rev=$(git rev-parse --verify HEAD) &&
  source_ref="git+file:///etc/nixos-config?rev=$rev" &&
  nix build --no-link --no-write-lock-file \
    "$source_ref#nixosConfigurations.aorus.config.system.build.toplevel" &&
  sudo nixos-rebuild boot --flake "$source_ref#aorus" --no-write-lock-file
```

When applications are closed and you are ready to boot the staged generation:

```zsh
[[ $(hostname) == aorus ]] && sudo systemctl reboot
```

Keep the previous boot-menu generation. If needed, select it from systemd-boot
and follow [RECOVERY.md](RECOVERY.md).

## Post-deployment acceptance

- In Hyprland, run `lutris --version`, open **Lutris** and **WowUp-CF** from the
  launcher, and confirm the same games, runner, addon list and game installation.
  Test the Battle.net desktop and Steam shortcuts separately using the same
  entry. Keep Feral GameMode off for Battle.net. Launch WoW Forever, check the
  WTF preferences and Spoken Players voices, and test fullscreen on the G3223D.
- Run `hyprctl configerrors`, `hyprctl monitors`, and the
  [display and wallpaper checks](AORUS_DISPLAYS.md). Check the speaker popup
  on all monitors by switching output and microphone, scrolling and muting.
- Check the fresh ESP mount and failed units:

  ```zsh
  findmnt -M /boot -o TARGET,FSTYPE,OPTIONS
  sudo stat -c '%a %U:%G %n' /boot /boot/loader/random-seed
  sudo bootctl status
  systemctl --failed
  systemctl --user --failed
  ```

  Expect both `0077` masks and no group or other access to the mount or seed.
  Check that the random-seed permission warning is gone.
