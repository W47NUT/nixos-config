# AORUS graphical login fix

The owner has deployed this fix, confirmed successful graphical login and made
AORUS the primary desktop. The instructions below preserve the deployment record;
do not reapply its guarded one-time bundle. Continue with
[SYNCHRONIZATION.md](SYNCHRONIZATION.md) for the editable Git checkout.

## Confirmed cause

Read-only SSH inspection on 2026-11-29 confirmed that greetd authenticates w47nut,
then the selected UWSM desktop entry runs `uwsm start` and exits with status 5
because `wayland-session-bindpid@.service` is not installed. UWSM was deliberately
disabled (`programs.hyprland.withUWSM = false`). The pinned Hyprland package still
ships and advertises `hyprland-uwsm.desktop` alongside its native entry. NixOS
links every desktop file in each session package, so the unsupported entry was
selectable in DMS Greeter. The native entry correctly invokes `start-hyprland`.

The compositor never reached startup; no Hyprland logs or Caelestia first-run
state were present. User tmpfiles completed successfully, managed configuration
links were valid and user-owned, and writable scheme/shell files had mode 0600.
A fresh isolated home also passes the default Hyprland parser. DMS Greeter runs
Niri/Quickshell as the separate greeter user. Missing optional DMS colors,
keyring startup messages and duplicate D-Bus advertisements were not the observed
terminating failure; those configurations are preserved.

## Fix and validation

`profiles/caelestia/default.nix` exports a small session-only package containing
the original native Hyprland entry, plus Niri when enabled. It deliberately owns
the supported two-session list; it does not modify the Hyprland package/binary,
introduce UWSM or change the shells. Dell retains its Niri default and AORUS its
Hyprland default. DMS/Wallust stay scoped to Niri and Caelestia to Hyprland.

Validation includes the complete flake evaluation with IFD disabled, real AORUS
system build without activation, both-host session/file/provisioning regression,
read-only Nix formatting/lint and preservation checks. The regression fails on the
original installation source and passes for both corrected hosts. It inspects the
actual generated desktop directory, resolves launch executables through the host
system path, runs actual systemd-tmpfiles in temporary homes twice, checks writable
palette preservation, and runs Hyprland's default parser without an explicit
configuration-file argument. It never starts a desktop. Dell comparison checks
allow only the corrected session-directory path after normalizing source hashes.
NVIDIA, gaming, AI exclusions, network services, hardware, stateVersions, lockfile,
existing history/stash/backup and the running Dell system remain preserved.

Raw live diagnostics and current validation are kept outside Git under
`/tmp/aorus-login-fix-m9wd74ti/`. The deployment artifacts are under `/tmp` on Dell:
`aorus-login-fix.tar.gz`, `aorus-login-fix.before.sha256`,
`aorus-login-fix.after.sha256`, `aorus-login-fix.system-path` and
`aorus-login-fix.sha256`. The bundle contains only changed source/docs/tests; it
includes no runtime logs, credentials or Git history. The manifests guard the
installed source and the exact validated result. No store output path is embedded
here because source-backed links would make that output change again.

## Owner deployment

On Dell:

```sh
cd /tmp
sha256sum -c aorus-login-fix.sha256
scp -F /dev/null aorus-login-fix.tar.gz aorus-login-fix.before.sha256 aorus-login-fix.after.sha256 aorus-login-fix.system-path aorus-login-fix.sha256 w47nut@192.168.1.218:/tmp/
ssh -F /dev/null w47nut@192.168.1.218
```

On AORUS, use SSH or a TTY. This restarts the greeter after deployment, so do not
run it from an active graphical session. The checks stop on changed source, an
existing backup/new-file destination, or a system differing from the validated
build. If a check fails, preserve the files and inspect the difference; do not
force extraction or remove the backup. No root-owned checkout ownership change,
`sudo git`, home cleanup or partition operation is necessary.

```sh
set -eu
cd /tmp
sha256sum -c aorus-login-fix.sha256
cd /etc/nixos-config
sha256sum -c /tmp/aorus-login-fix.before.sha256
test ! -e tests/verify-sessions.py
test ! -L tests/verify-sessions.py
test ! -e docs/AORUS_LOGIN_FIX.md
test ! -L docs/AORUS_LOGIN_FIX.md
test ! -e /etc/nixos-config.before-login-fix
test ! -L /etc/nixos-config.before-login-fix
sudo cp -a /etc/nixos-config /etc/nixos-config.before-login-fix
sudo tar --no-same-owner -xzf /tmp/aorus-login-fix.tar.gz -C /etc/nixos-config
sha256sum -c /tmp/aorus-login-fix.after.sha256
nix build --no-write-lock-file --no-link --print-out-paths path:/etc/nixos-config#nixosConfigurations.aorus.config.system.build.toplevel > /tmp/aorus-login-fix.built-system
cmp /tmp/aorus-login-fix.system-path /tmp/aorus-login-fix.built-system
sudo nixos-rebuild switch --flake path:/etc/nixos-config#aorus --no-write-lock-file
sudo systemctl restart greetd
```

The final restart makes the greeter inherit the corrected session directory even
if `nixos-rebuild` did not restart its unchanged service unit. Select **Hyprland**
explicitly; the unsupported **Hyprland (uwsm-managed)** choice should be absent.
No deletion of remembered greeter state is required. Keep old system generations.

## Acceptance and recovery

After owner deployment, confirm login stays in Hyprland and `hyprctl configerrors`
is empty. Check Caelestia, shortcuts, wallpaper picker/initial palette and rotation.
Confirm DMS is inactive in Hyprland; log out fully, choose Niri and confirm DMS is
active there. Check the failed user/system units. Hardware/login acceptance is
owner-operated. Successful graphical login is now confirmed; individual wallpaper,
Niri, hardware and gaming checks are not inferred from that success.

If deployment regresses boot/login, use the retained earlier boot-menu generation
or the working TTY/SSH. An owner-operated `sudo nixos-rebuild switch --rollback`
selects the previous system; the source backup above remains separate and intact.
Do not delete generations or overwrite a checkout to perform a rollback. If a new
failure remains, collect the current user journal and Hyprland runtime logs before
changing unrelated services.

The EFI random-seed permission warning is independently confirmed and recorded in
[AORUS_INSTALL.md](AORUS_INSTALL.md). Its proposed AORUS-only mount-mask correction
is deliberately separate from this session fix and is not included in the bundle.
