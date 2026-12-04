# Dell NixOS recovery

This guide applies to the active `xana-dell` laptop and the repository at
`/etc/nixos-config`. AORUS is installed and booting; its storage/install procedure
is documented in [AORUS_INSTALL.md](AORUS_INSTALL.md). The post-install graphical
login fix and owner-operated deployment are in [AORUS_LOGIN_FIX.md](AORUS_LOGIN_FIX.md).

Commands below are owner-operated recovery actions.
Building, activating, changing boot defaults or mounting filesystems requires
separate authorization. Prefer an existing working generation while
troubleshooting. See [IMPLEMENTATION.md](IMPLEMENTATION.md) for current build results.

## Preserve recovery options

- Keep old system generations; do not run garbage collection or `nh clean all`.
- Preserve uncommitted files, stashes and untracked backups. Do not automatically
  stash, restore a stash, reset or clean the worktree during recovery.
- Do not use `sudo git`, force-push or rewrite history.
- Keep a recovery TTY available before desktop/authentication tests.
- Use UEFI installer media for bootloader recovery.
- The SanDisk external SSD is never an installation target. Disconnect it before
  any installation work; do not infer a target from Linux device numbering.

The baseline captured on 2026-11-29 is generation 32; see
[CONSOLIDATION_STAGE1.md](CONSOLIDATION_STAGE1.md). This is a historical checkpoint,
not an instruction to select generation 32 after later deployments.

## Boot an earlier generation

Select an earlier NixOS generation from the systemd-boot menu. Once it boots,
check both the running system and selected profile:

```zsh
readlink -f /run/current-system
readlink /nix/var/nix/profiles/system
sudo nix-env --profile /nix/var/nix/profiles/system --list-generations
```

Booting an older menu entry does not necessarily change the system profile.
To select a verified working generation persistently, replace the placeholder
with its number, then update the next-boot configuration:

```zsh
sudo nix-env --profile /nix/var/nix/profiles/system --switch-generation GENERATION_NUMBER
sudo /nix/var/nix/profiles/system/bin/switch-to-configuration boot
```

These commands change the selected profile and boot configuration. Verify the
number first. They do not require a new system build.

To roll back the selected profile and activate its previous generation from a
running system, when that is the intended recovery action:

```zsh
sudo nixos-rebuild switch --rollback
```

## Build a reviewed revision without disturbing current work

Existing tags `xana-v1.0.0` and `xana-v1.1.0` are historical releases that predate
Caelestia/Zen. Do not assume either is appropriate for today's hardware or desktop.
`main` now contains the completed two-host implementation. Review any historical
revision and its Dell hardware configuration before using it for recovery.

Inspect current work and available tags without changing them:

```zsh
cd /etc/nixos-config
git status --short --branch
git stash list
git tag -n
```

After choosing a reviewed revision, create a separate recovery worktree. Replace
the literal placeholder with a commit or tag; use a new path if this one exists.
Do not delete an existing worktree to make room.

```zsh
git worktree add --detach /tmp/nixos-recovery-xana-dell 'REPLACE_WITH_REVIEWED_COMMIT_OR_TAG'
cd /tmp/nixos-recovery-xana-dell
rev=$(git rev-parse --verify HEAD)
source_ref="git+file:///etc/nixos-config?rev=$rev"
sudo nixos-rebuild build --flake "$source_ref#xana-dell" --no-write-lock-file
```

A successful build does not activate the system. After reviewing the result and
when deployment is authorized, prepare it for the next boot:

```zsh
sudo nixos-rebuild boot --flake "$source_ref#xana-dell" --no-write-lock-file
sudo systemctl reboot
```

The original worktree, branches, stash and backup remain intact. Do not remove the
recovery worktree until its contents and ongoing use have been checked.

## Recover using installer media

First identify the installed Dell filesystems using model, serial, UUID and the
reviewed `hosts/x86_64-linux/xana-dell/hardware-configuration.nix`:

```zsh
lsblk -o NAME,MODEL,SERIAL,TRAN,SIZE,FSTYPE,UUID,MOUNTPOINTS
```

Do not assume labels such as `nixos` or `BOOT` exist. For the current unencrypted
ext4-root/vfat-boot layout, replace both placeholders with verified filesystem
UUIDs before mounting. Encryption or a changed layout requires its own procedure.

```zsh
sudo mount /dev/disk/by-uuid/REPLACE_WITH_VERIFIED_ROOT_UUID /mnt
sudo mkdir -p /mnt/boot
sudo mount /dev/disk/by-uuid/REPLACE_WITH_VERIFIED_EFI_UUID /mnt/boot
findmnt -R /mnt
sudo nixos-enter --root /mnt
```

Inside the installed system, inspect `/etc/nixos-config` before any Git changes.
Prefer a reviewed recovery worktree as above; do not overwrite local work or
assume `main` is ready. A subsequent authorized bootloader/system repair uses the
Dell flake target. Keep the build sandbox enabled; disabling it is an exceptional
diagnostic decision, not a routine recovery step.

Exit the rescue environment before unmounting and rebooting. Mounting and
bootloader repair do not authorize formatting or partition operations.

## Synchronize authoritative main

When the worktree is clean and branch switching is authorized:

```zsh
cd /etc/nixos-config
git status --short --branch
git switch main
git pull --ff-only origin main
```

Changing Git revisions does not change the running system. A build and an
explicitly authorized `boot` or `switch` are separate actions. Never restore or
delete the existing stash automatically.

## Inspect recovery results

```zsh
systemctl --failed --no-legend
systemctl --user --failed --no-legend
journalctl -b -p warning
systemctl status greetd.service
```

In Niri, also inspect:

```zsh
systemctl --user status dms.service
journalctl --user -u dms.service -b --no-pager
```

In Hyprland, DMS should be inactive because Caelestia owns the user shell. Check
`hyprctl configerrors` and Caelestia's UI instead. An inactive DMS service in
Hyprland is expected, not a failed recovery. Test login, lock, wallpaper, portals
and suspend on the actual laptop before declaring recovery complete.

## btop ownership before the next Dell deployment

The deployed Dell has `~/.config/btop` linked to an old Nix source directory.
The corrected configuration seeds a writable settings file and retains a
store-backed Dracula theme directory; btop can then write settings and logs.
No live home-directory change was performed by implementation or tests.

As `w47nut`, inspect `readlink ~/.config/btop`. Only if it is the known symlink
into `/nix/store/...-source/dotfiles/btop`, and the backup name below is absent,
move **the symlink itself** aside before the reviewed deployment:

```sh
mv -n -- ~/.config/btop ~/.config/btop.before-writable-config
mkdir -m 700 -- ~/.config/btop
```

Do not follow/delete its target, move a real directory, or overwrite a backup.
After deployment/relogin, user tmpfiles seeds the repaired repository settings
only if absent and links the theme directory. Confirm the settings file exists
before launching btop. Retain the old generation and backup for rollback. Existing
regular configuration files at other managed links (for example Ranger) likewise
need inspection and a personal backup before replacement; never discard them.
The obsolete `.config/.zshrc` link is no longer managed; the real `~/.zshrc` is
not replaced. NixOS initializes completion/Starship, while any personal startup
file can still override shell behavior and may require owner review.

Ranger now uses three overrides on top of its packaged defaults. If a personal
startup file still exports `RANGER_LOAD_DEFAULT_RC=FALSE`, remove that obsolete
override or unset it before testing Ranger, so the packaged keybindings load.
Personal startup files have not been edited by this implementation.

For AORUS, retain `/etc/nixos-config.before-login-fix` and preserve the installed
snapshot as `/etc/nixos-config.installation-snapshot` when replacing it with the
user-owned Git clone. Follow [SYNCHRONIZATION.md](SYNCHRONIZATION.md); do not merge
or delete those recovery directories merely to make the checkout clean.
