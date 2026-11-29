# Workstation cleanup and AORUS implementation

Implementation and consolidation date: 2026-11-29. Stage 2 remains checkpointed
as `0f189fa`; its preceding stage and all existing history are preserved. The
completed cleanup, actual AORUS hardware and graphical-login fix are consolidated
into authoritative `main`. AORUS is installed, the fix is deployed, and the owner
confirms successful graphical use as the primary desktop. Earlier validation and
no-activation statements below describe their original repository-work stages.
No system activation is performed during consolidation.

## Result and changes

The necessary configuration cleanup and AORUS software implementation are complete.
Exactly `aorus` and `xana-dell` are exported. AORUS now directly imports its actual
installer-generated hardware file, preserved byte-for-byte from the transferred
capture. No hardware file or UUID has been invented. The software-only preflight
fixture remains an optional check, never an installation target.

| Change | Problem and correction | Verification |
| --- | --- | --- |
| `profiles/desktop/fonts.nix`, `10-nerd-font-symbols.conf` | Reading a fetched derivation during evaluation required a build. Vendor the identical Nerd Fonts v3.2.1 file; keep font policy unchanged. | Original SHA-256 matches; complete derivation evaluation passes with IFD disabled; font inventory unchanged. |
| `packages/bitwarden-desktop/`, desktop package selection | Historical 2026.5.0 source-build failure and insecure Electron 39 exception. Pin official OSS 2026.11.0 with upstream-published SHA-256 and matching bundled Electron 43.8.6; remove the exception. | Full system builds include Bitwarden; an isolated virtual-X/private-D-Bus smoke test opens application windows without `--no-sandbox`. |
| Bitwarden wrapper | Upstream AppRun can silently disable sandboxing and tries desktop integration; FHS launch fails when cwd is `/etc/nixos-config`. | Launch upstream platform wrapper directly, remove desktop `--no-sandbox`, select an accessible FHS cwd. Patch the standalone browser proxy to the NixOS loader/libraries, since browsers invoke it outside FHS. GUI probe launched from the repository; standalone proxy linkage is verified. |
| `hosts/default.nix`, `flake.nix` | Directory discovery and unused `systemLib`/argument forwarding obscured two-machine inventory. Use explicit host/package exports; retain flake-parts and useful dev tools. | Exact host assertion; builds/evaluation. Remove unused `modules/`, `lib/`, package dispatcher, debug output and unused platform outputs. |
| Retired host and `profiles/xana` | Obsolete hardware target and compatibility shim depended on old tests. | Remove both with coordinated tests for Dell/AORUS. Shared Xana assets and service names remain. |
| Niri/XWayland | Forced DISPLAY=:0 could point X11 applications at the wrong server; Satellite was absent. Install Satellite and let Niri manage DISPLAY automatically. | Both real Niri parsers pass; upstream automatic integration documented below. Session/runtime acceptance remains necessary. |
| Kitty/Wallust | Unrestricted remote control and a public fixed `/tmp` socket; reload did not match per-process sockets. | Use socket-only control in the private runtime directory and reload matching per-process sockets. Both sessions retain their own themes. |
| Wallpaper collection | Caelestia picker, random shortcut and timer referenced a directory absent on fresh installations. | Seed the existing shared collection without overwriting files. Real tmpfiles test creates it and preserves a sentinel on a second run. |
| btop | Linking its entire directory into the immutable store prevents settings/log writes. | Seed writable settings, link themes only; isolated tmpfiles test passes. Existing Dell symlink migration is documented in RECOVERY.md and has not been executed. |
| Zsh | `.config/.zshrc` is not the normal startup file; copied startup code repeated completion/Starship and used an invalid system-profile PATH. | Remove that unused file/link; express intentional interactive settings through NixOS. Leave personal `~/.zshrc` untouched. |
| Ranger | Unprovisioned customization referenced an obsolete store hash; copied reference commands/previews duplicated installed package code. | Compare against packaged defaults: only hidden filtering, Kitty preview and Dracula differ. Retain those three overrides and provision named links; use packaged bindings, commands and current preview paths. Fresh-home links and real Ranger configuration loading pass. |
| Waybar | Unused copied layouts included missing scripts and another user's paths. Neither supported session starts Waybar. | Remove dead layouts, duplicate backup and tmpfiles link; retain both actual desktop shells. The unreferenced Niri backup configuration is also removed during final review. |
| Shared profile boundaries | Dell graphics/SDL/Bluetooth compatibility values were imposed on future hosts. | Move them unchanged into Dell's host module. AORUS uses normal compositor negotiation and dual-mode Bluetooth. |
| Duplicate packages | Git, GitHub CLI, Starship and Wallust were listed in both system/user profiles. | Keep their system providers; remove redundant user entries. No application capability removed. Ripgrep is now a shared development tool. |
| Formatter and validation | `nix fmt` silently ran semantic fixes; tests depended on the retired host. | Formatter runs nixfmt only. Maintain explicit host/session/AI/graphics assertions and both-host desktop validation. |
| Documentation and ignores | Current docs described removed infrastructure, pending extraction and historical blockers as current; Python imports could generate new caches. | Synchronize active docs and install/recovery instructions; label accepted stage reports as historical; scope new Python-cache ignores to actual import directories. |

The old Webpack failure was not assigned an unsupported root cause. Replacement
with a current, fixed-hash official OSS release resolves the present build path;
it does not establish why that historical renderer build failed. No global insecure
allowance, blanket sandbox disable, Bitwarden removal or lockfile update is used.
Future Bitwarden updates require reviewing its release, bundled runtime and hash;
the application is managed through Nix, not an in-place update of the store.

## AORUS capability and hardware boundary

AORUS imports workstation, Caelestia, Zen, NVIDIA and gaming capabilities. It uses
kernel-matched stable NVIDIA 595.71.05 with open kernel modules, modesetting,
normal NVIDIA video acceleration and 64/32-bit graphics. No PRIME/iGPU configuration
is used. Desktop suspend support is enabled; laptop fine-grained offload power
management is disabled. Steam supplies Proton, Proton GE and controller rules;
Lutris, XIVLauncher, GameMode, MangoHud, Protontricks and Winetricks are included.
Game installation, runner downloads, accounts and credentials remain user-managed.
Extra inbound Steam/game-streaming ports are not opened.

The Dell retains its default Niri session; AORUS defaults to Hyprland. Both have
the same Caelestia customization, Zen, shortcuts, wallpaper system and alternate
Niri/DMS session. Both installed session identifiers were inspected. NVIDIA display,
VRR, suspend, gaming, audio and physical connectors still need actual AORUS tests.

No Ollama, Hermes, ComfyUI, dedicated inference service, AI framework or managed
Codex is added to AORUS/shared profiles. CUDA is not globally enabled. Package and
service assertions check the AORUS boundary. A recursive built-closure scan also
finds no dedicated AI/framework matches (including PyTorch/TensorFlow/ONNX Runtime). Dell's external Creature Lab/Ollama,
Docker data and personal files are outside this implementation. Docker remains
enabled on both machines. SSH keeps its existing password policy and TCP 22 rule;
no keys or passwords are introduced and no access-breaking policy change is made.

## Earlier software validation (before hardware integration)

The following passed during implementation; final build output paths and logs
are recorded outside the repository in `/tmp/aorus-final-builds.json` and
`/tmp/aorus-final-builds.log`:

- Complete Dell system evaluation with import-from-derivation disabled and full
  non-activating system build, including Bitwarden.
- Complete AORUS software-fixture evaluation and full non-activating build,
  including NVIDIA and gaming packages. This does not validate physical boot/storage.
- Host inventory, desktop/session isolation, Zen, network/development capabilities,
  graphics/gaming selections and AORUS AI exclusions.
- Actual Hyprland parser: `config ok`, 137 registrations/135 described chords,
  one Super+slash binding; Caelestia CLI, PAM/source adaptation, real wallpaper
  palette and Kitty/Fuzzel template generation in a temporary home.
- Four shortcut unit tests and Lua shortcut-description validation.
- Both generated Niri configurations through the actual Niri parser.
- Real tmpfiles application in a temporary home, writable state and non-overwriting
  wallpaper seeding. Tests did not run against the owner's home.
- Bitwarden isolated GUI startup, without account access. Initial headless/harness
  attempts were corrected; a private bus with service activation disabled avoids
  activating desktop portals during the final smoke test. Vault sign-in, biometric
  integration and browser/native messaging remain owner-operated acceptance tests.
- Nix syntax for all expressions; nixfmt/deadnix/statix for maintained expressions;
  generated Dell hardware is deliberately preserved byte-for-byte and retains
  its existing generated-file formatting/unused-argument lint notices.
- Git diff/lockfile/preservation checks. Original hardware file, Dell stateVersion,
  stash, backup, branch tips and deployed generation remain preserved.

Dell comparison against `0f189fa` is recorded in `/tmp/aorus-dell-final-comparison`.
The intended differences are host inventory; Bitwarden version/security policy;
Satellite installation; removal of forced Niri DISPLAY/SDL entries; changed
state/configuration links, wallpaper seeding and socket reload; and redundant user
package entries. Effective system providers for those applications remain.
Dell hardware/filesystems/swap/boot, font inventory, desktop selection, security,
networking, Docker and service enablement are unchanged in the selected snapshot.
Shell initialization additions are explicit above; personal shell overrides are
not certified by system evaluation.

Before hardware capture, the real `aorus` target correctly failed with the missing
hardware assertion, and the complete flake check stopped there. Those are historical
results, superseded by the real-target validation below. No system was activated.
Builds do not prove login, authentication, per-game compatibility or hardware behavior.

## Real AORUS hardware integration (2026-11-29)

Integration is on `implementation/aorus-real-hardware`, carrying all existing
uncommitted cleanup without overwriting it. The actual installer-generated file
from `/tmp/aorus-hardware-configuration.nix` is copied byte-for-byte into the AORUS
host. `default.nix` imports it directly; the temporary missing-file assertion and
conditional import are removed. The existing software fixture is retained only as
an optional check. Caelestia's evaluation helper now evaluates the real AORUS host.
The existing invariants additionally enforce the selected ext4-root/vfat-EFI,
unencrypted, swap-free UEFI layout and AORUS stateVersion 26.05.

Current real-target validation:

- Full real `aorus` system evaluation with IFD disabled, and non-activating build.
- Complete `nix flake check --no-build`, with IFD disabled and no lockfile writes:
  all outputs and both real NixOS configurations pass, including inventory,
  session-isolation, graphics/gaming and AI-exclusion assertions.
- Read-only nixfmt/statix/deadnix checks on maintained changed Nix expressions;
  actual generated hardware remains unformatted, including its generated unused
  `pkgs` argument. `git diff --check` passes.
- Lockfile, Dell host files/backup, unrelated source, previous refs/stash and the
  running/selected Dell system are preserved. No Dell deployment or data cleanup.

Final source packaging uses existing tracked files plus reviewed new source files,
respecting deletions; it excludes Git/history, the Dell backup and runtime caches.
The hardware capture and lockfile are included. The archive is extracted into an
isolated directory, and that exact source is evaluated and built as the real
`aorus` system. Build records, effective configuration/Dell comparison, closure and
fstab inspection, source hashes and preservation evidence are retained outside Git
under `/tmp/aorus-hardware-final-ia9_ui_y/`. The final artifacts are:

- `/tmp/aorus-install-source-real.tar.gz`
- `/tmp/aorus-install-source-real.tar.gz.sha256` (archive and system-path checksums)
- `/tmp/aorus-install-source-real.system-path` (exact validated system output)

No store path is embedded in this source report: the configuration contains links
through the flake's own source path, so embedding its resulting output path would
change the source and hence the output again. The external build record avoids
that circular dependency. Owner commands compare the installer build to this
record before installation. The archive is source, not an offline binary closure.

The owner reports UEFI mode, GPT/1 GiB EFI/ext4 mounts on the internal WD_BLACK and
SanDisk disconnected. SSH reached AORUS but noninteractive authentication failed;
remote physical/mount state was not independently inspected. The install guide
checks actual mounted UUIDs/types locally. No remote mutations were performed.
Boot, login, authentication, NVIDIA display/VRR, audio/networking, suspend and
per-game acceptance remain owner-operated tests after installation.

## Post-install graphical login correction (2026-11-29)

AORUS is now installed and booting the exact validated system, as confirmed over
SSH. TTY/sudo/SSH and NVIDIA work; the greeter authenticates the user, then the
selected `hyprland-uwsm.desktop` command exits because UWSM's bind-PID unit is not
installed. Native `hyprland.desktop` already invokes `start-hyprland`, and NixOS
UWSM was intentionally disabled. The package nevertheless advertised both entries;
NixOS exports every desktop file in a session package. Hyprland never reached its
own startup, so there were no compositor logs or Caelestia first-run state.

The shared profile now exports native Hyprland and Niri only, preserving both
hosts' defaultSession choices, compositor binaries, desktop customization and
session isolation. The existing assertions enforce those two identifiers and
UWSM-disabled policy. A new integration check inspects generated desktop files,
resolves their executables through each host's system path, provisions a real
fresh home with systemd-tmpfiles, preserves writable palette state on a second
run, and validates Hyprland without an explicit config-file override. It fails
against the original installation source on the unwanted UWSM entry.

See [AORUS_LOGIN_FIX.md](AORUS_LOGIN_FIX.md) for validation evidence, the guarded
source-update bundle and exact owner deployment/recovery commands. No live desktop
or system has been activated during this investigation. DMS's missing optional
colors, keyring startup messages and duplicate D-Bus advertisements are not the
observed terminating failure and are left unchanged. EFI random-seed accessibility
is confirmed and recorded in AORUS_INSTALL.md for a separate host-specific correction.

Before Dell deployment, inspect and migrate only its old btop configuration
symlink as documented in [RECOVERY.md](RECOVERY.md). This does not block a fresh
AORUS installation.

Sources: [official Bitwarden release](https://github.com/bitwarden/clients/releases/tag/desktop-v2026.11.0),
[release metadata and SHA-256 digests](https://api.github.com/repos/bitwarden/clients/releases/tags/desktop-v2026.11.0),
[matching upstream dependency versions](https://github.com/bitwarden/clients/blob/desktop-v2026.11.0/package.json),
and [Niri's automatic XWayland integration](https://niri-wm.github.io/niri/Xwayland.html).

## Final consolidation and synchronization

The full intended working tree was reviewed before committing, including new
hardware, gaming/NVIDIA profiles, Bitwarden packaging and session regression tests.
Only `aorus` and `xana-dell` are exported; the preflight fixture is not a host.
The existing lockfile and both hosts' hardware/stateVersions are preserved.
The previous main is an ancestor, so consolidation uses `git merge --ff-only`
and a normal `git push origin main`, without rebasing, force-pushing or deleting
branches. The existing stash and untracked Dell backup remain intact; the backup
has an exact ignore rule to prevent accidental staging.

New committed source was checked for credentials, personal conversations, runtime
logs, bytecode, caches, backup files and generated build artifacts. The obsolete,
unreferenced `dotfiles/niri/backupconfig.kdl` is removed after inspecting callers;
its original remains in Git history and a temporary audit copy. Historical private
chat was already present in pre-existing history and was removed from the current
btop file at Stage 1. Preserving history retains those old blobs; this consolidation
does not introduce their text into new committed files or rewrite old commits.

Current read-only flake evaluation, host/session/AI invariants, formatting/lint,
shortcut tests and source/privacy/preservation checks accompany consolidation.
Earlier full system builds and the owner-deployed login fix remain clearly
identified above; no new system generation is activated on either machine.

[SYNCHRONIZATION.md](SYNCHRONIZATION.md) records the verified root-owned AORUS
snapshot, safe user-owned Git replacement, the Dell collection's 496 non-Git files
(469 images, 351,930,681 bytes), read-only rsync preview and the manually managed
asset comparison. The bulk collection stays outside the configuration repository.
