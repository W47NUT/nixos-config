# Project context

The supported machines are `xana-dell` and `aorus`; see [ARCHITECTURE.md](ARCHITECTURE.md)
for composition and ownership. Both machines are installed. AORUS is the primary
desktop, and the owner has confirmed graphical login, synchronization with main
and transfer of the complete community wallpaper collection. See
[AORUS_DISPLAYS.md](AORUS_DISPLAYS.md) for its Hyprland display setup.
`main` is authoritative; see [SYNCHRONIZATION.md](SYNCHRONIZATION.md) for the safe
editable-clone replacement and manually managed wallpaper transfer.

Preserve Dell hardware/stateVersion and its external Creature Lab/Ollama environment.
Codex is independently installed; AORUS has no repository-managed dedicated AI tools.
Keep DMS/Wallust scoped to Niri and Caelestia scoped to Hyprland, with writable runtime
state. Never run upstream Arch installation/update commands or theme browser policies
with sudo. Both hosts use Zen; Brave and existing personal data remain intact.

Stage 1 (`dace9e4`) and Stage 2 (`0f189fa`) are local checkpoints on
`maintenance/stage1-foundation`. Their reports describe those historical stages.
[IMPLEMENTATION.md](IMPLEMENTATION.md) records the subsequent fixes and current
validation; historical Bitwarden-excluded builds are not evidence for current success.
The completed implementation is committed and consolidated into `main` with
history preserved. Existing feature/implementation branches, stash and the
untracked Dell backup remain. Do not delete them, rewrite history, activate
systems or operate on disks without the applicable authorization. Normal source
synchronization uses `git pull --ff-only` and does not change the running system.

[AORUS_INSTALL.md](AORUS_INSTALL.md) gives the final source-transfer, mount-verification and install
procedure. [RECOVERY.md](RECOVERY.md) covers existing-generation recovery and the
bounded btop ownership migration before Dell deployment. No live desktop/home/data
migration is performed by repository evaluation or builds.
