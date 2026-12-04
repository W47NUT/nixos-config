# Authoritative main and AORUS synchronization

`main` is authoritative for exactly `xana-dell` and `aorus`. AORUS is installed,
the graphical login fix is deployed, and the owner uses it as the primary desktop.
Repository consolidation preserves existing history, branches, stash and the
ignored, untracked Dell backup. Source synchronization does not activate a system.

The owner has confirmed the editable checkout is synchronized with main and the
complete Dell community collection is present on AORUS. The migration and
transfer procedures below are retained for reference. Keep output state local to
AORUS as described in [AORUS_DISPLAYS.md](AORUS_DISPLAYS.md).

## Replace AORUS's installation snapshot with an editable clone

Before the migration, `/etc/nixos-config` was root-owned and had no `.git`
directory. The current checkout is editable. `/etc/nixos-config.before-login-fix` is a separate retained
recovery copy. Keep both the working installation snapshot and existing system
generations. The repository is public; cloning needs no copied credentials.
Configure GitHub write authentication separately on AORUS when you choose to push;
do not transfer Dell SSH keys or credential stores.

After the consolidated main has been pushed, run on AORUS as `w47nut`. This clones
into a new user-owned staging directory, checks core configuration against the
working snapshot, evaluates the real host without builds, then moves the snapshot
aside and installs the clone at the original canonical path. Git history and
working configuration are preserved. No `sudo git` or recursive ownership change
of the snapshot is used.

```sh
set -eu
test "$(hostname)" = aorus
test "$(id -un)" = w47nut
test ! -e "$HOME/nixos-config-main"
test ! -L "$HOME/nixos-config-main"
test ! -e /etc/nixos-config.installation-snapshot
test ! -L /etc/nixos-config.installation-snapshot
git clone --branch main --single-branch https://github.com/W47NUT/nixos-config.git "$HOME/nixos-config-main"
cd "$HOME/nixos-config-main"
git config pull.ff only
test "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)"
for item in flake.nix flake.lock hosts profiles packages assets; do
    diff -r "/etc/nixos-config/$item" "$HOME/nixos-config-main/$item"
done
diff -r --exclude=backupconfig.kdl /etc/nixos-config/dotfiles "$HOME/nixos-config-main/dotfiles"
nix eval --no-write-lock-file --option allow-import-from-derivation false --raw .#nixosConfigurations.aorus.config.system.build.toplevel.drvPath
cd "$HOME"
sudo mv -T --no-clobber /etc/nixos-config /etc/nixos-config.installation-snapshot
test -d /etc/nixos-config.installation-snapshot
test ! -e /etc/nixos-config
test ! -L /etc/nixos-config
sudo mv -T --no-clobber "$HOME/nixos-config-main" /etc/nixos-config
cd /etc/nixos-config
test -O .git
test -w .git
git status --short --branch
git log -1 --oneline
```

Compare the final commit with the consolidation result. The expected dotfiles
exception is only the unused tracked Niri backup, removed after caller inspection.
Documentation and ignore rules have also changed. If core comparison/evaluation
fails, stop with both directories preserved and inspect the difference; do not
force a move. If a later move fails, retain the staging clone and snapshot and
inspect their paths before retrying. Existing store-backed links and the running
system keep working throughout; the source-directory move does not activate it.

Keep `/etc/nixos-config.installation-snapshot` and
`/etc/nixos-config.before-login-fix`. The former is the exact working source just
replaced; the latter predates the deployed login fix. Neither is an installation
target or a directory to merge into the clone.

For subsequent development:

```sh
cd /etc/nixos-config
git switch main
git pull --ff-only
git switch -c change/describe-the-change
nix develop
```

`nix develop` supplies repository lint tools and Python. The workstation profile
also puts `python3` and `t3code-desktop` on the system PATH after activation.
Commit reviewed source and synchronize
with normal pushes. Future activation is a separate owner decision. Do not run
`rebuild`, `nixos-rebuild switch`, `boot`, or `test` merely to synchronize source.

## Complete Dell wallpaper collection

Inspected on 2026-11-29:

- Dell's collection is `/home/w47nut/.local/share/wallpapers/community`, a manually
  downloaded checkout of `Joao2Pereira1/Wallpapers`. Excluding its `.git`, the
  wallpaper root contains 496 regular files, 469 images and 351,930,681 bytes
  (about 336 MiB), in categorized directories including names with spaces.
- Its nested `.git` accounts for another roughly 348 MB. That is download history,
  not wallpaper content; exclude it from the transfer and this configuration repo.
- `~/.local/share/wallpapers/xana` is a repository-managed symlink to five bundled
  wallpapers. AORUS already has its own correct link and those five images seeded
  in `community`; preserve them rather than copying Dell's old store path.
- AORUS's live Caelestia `shell.json` picker path and the enabled hourly rotation
  command both use `/home/w47nut/.local/share/wallpapers/community`. The timer's
  last observed invocation succeeded. Niri's Wallust service recolors the active
  DMS wallpaper; choose this same collection in DMS when first using Niri.

The prepared rsync was tested with `--dry-run`: 496 regular files/351,930,681 bytes
would transfer, with zero deletions. No wallpaper data was transferred during
consolidation. Run from Dell, first previewing:

```sh
rsync -rlt --safe-links --ignore-existing --dry-run --itemize-changes --stats --exclude='.git/' --exclude='/xana' -e 'ssh -F /dev/null' "$HOME/.local/share/wallpapers/" w47nut@192.168.1.218:/home/w47nut/.local/share/wallpapers/
```

Then perform the direct transfer:

```sh
rsync -rlt --safe-links --ignore-existing --info=progress2 --stats --exclude='.git/' --exclude='/xana' -e 'ssh -F /dev/null' "$HOME/.local/share/wallpapers/" w47nut@192.168.1.218:/home/w47nut/.local/share/wallpapers/
```

The trailing slash preserves `community/<category>/<file>` under the destination
wallpaper root. Spaces in category names are handled by rsync. No `--delete` is
used, existing AORUS files are not overwritten, and user ownership is retained.
Only the wallpaper root is sent; `.git` and the machine-specific store symlink are
excluded. The observed source/destination have no filename collisions, so all
Dell collection content will be added while AORUS's seeded images remain. If a
later preview skips a changed existing image, inspect it before choosing to replace
it. Repeating the dry run after transfer should show no new regular files.

No service restart or system activation is required for the files to be present.
Refresh/reopen the picker if needed. No generated theme or palette is transferred.
Do not add the downloaded collection or its history to the Nix configuration repo.

## Other desktop assets and state

The bounded comparison inspected Caelestia, Hyprland, Niri/DMS, Kitty/Wallust,
wallpaper, font/icon/theme/avatar and local launcher directories. It did not scan
or copy unrelated home data.

| Dell item absent/different on AORUS | Ownership/action |
| --- | --- |
| Downloaded community wallpaper directories | Portable missing assets; transfer with the command above. |
| Personal `~/.config/caelestia/shell.json` choices | Writable seeded preferences. Dell's picker setting still points to `wallpapers/xana`, while its current wallpaper is in `community`. AORUS already has the desired community picker path; do not overwrite its file with Dell's settings. |
| `~/.config/DankMaterialShell/settings.json` and its local backups | Personal DMS preferences; AORUS has not generated this directory in the observed Hyprland session. Shared Xana defaults apply on Niri/DMS startup. Review individual portable preferences later; do not copy the backup files or full directory. |
| `~/.config/caelestia/monitors/eDP-1/` | Dell display state; leave on Dell. Discover AORUS outputs independently. |
| `~/.config/niri/dms/*.kdl` | Generated DMS layout/color/output state. AORUS's directory is empty before Niri use; regenerate per session/machine rather than copying Dell monitor/output configuration. |
| Kitty `dank-theme.conf`, `dank-tabs.conf`, palette/theme state | Generated session state; regenerate through AORUS's own shell/Wallust. Keep existing wallpaper/session isolation. |
| Extra fonts, icon packs, themes, avatar, custom application launchers | None found in the inspected Dell locations requiring transfer. Both hosts have the managed font link and Xana emblem; no avatar files were present. |

Dell's saved DMS state also references a nonexistent `~/Pictures/wallpapers` image.
Do not reproduce that stale path on AORUS. Select an existing wallpaper from the
transferred community collection instead. The currently selected Caelestia image
is in `community/Surfaces` and will be included in the transfer.

Browser/Bitwarden/account data, keyrings, credentials, SSH keys, machine identities,
Creature Lab, Ollama, Docker containers/volumes and development projects are outside
this synchronization. No broad home-directory rsync or activation is involved.
The active AORUS EFI mount now uses the root-only masks documented in
[AORUS installation](AORUS_INSTALL.md#efi-random-seed-filesystem-permissions).
