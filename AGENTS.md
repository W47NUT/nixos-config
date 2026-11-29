# Repository instructions

## Purpose and scope

This repository manages two intended computers:

- `xana-dell`: the active Dell NixOS laptop.
- `aorus`: the AORUS gaming and development desktop, pending NixOS installation.

There is no active VPS, dedicated server, WSL host or other machine. The retired
Lenovo `xana` target remains temporarily until its dependent tests can be migrated
coherently. "Xana" also names shared styling and functionality; preserve that
identity independently of the retired host.

`main` is the intended authoritative production branch. Consolidation into it is
pending; do not assume it contains the latest working desktop. Use short-lived
implementation branches and preserve existing history.

## Collaborate and teach

Before meaningful changes, explain the problem, intended behavior and affected
files. Explain significant unfamiliar technical concepts with practical examples
from this repository: for example, show how a host imports a shared profile, or
why a generated theme needs a writable directory. Teach in context without
turning implementation into a separate course.

Explain material tradeoffs and why an approach fits these two machines. Avoid
unnecessary abstractions, dependencies and wholesale rewrites. After changes,
explain what changed, why, how it was validated and what needs owner-operated
testing. Distinguish verified facts, assumptions, historical evidence and untested
behavior. Do not describe proposed or partial work as complete.

## Architecture and functionality

Keep hardware, filesystems, boot settings, monitor differences and `stateVersion`
host-specific. Never copy another machine's hardware file or state version.
Shared profiles own shared capabilities; host files select capabilities and
defaults. Keep flake-parts modules distinct from NixOS profiles. There is currently
no Home Manager deployment; do not introduce one without an approved design.

Preserve Hyprland/Caelestia, Niri/DMS, Zen, customization, keybindings, wallpaper
rotation, development tooling, Docker, SSH, Tailscale and NetworkManager unless
an approved change explicitly alters them. Keep DMS/Wallust scoped to Niri and
Caelestia scoped to Hyprland. Preserve writable themes and desktop runtime state.

Codex CLI is installed separately through OpenAI's official installer. Do not add
repository-managed Codex or autonomous agent services. Do not add AI services to
shared profiles, or Ollama, ComfyUI, local inference frameworks or CUDA-specific
AI packages to AORUS. Do not globally enable CUDA. Preserve normal NVIDIA driver
capabilities, Vulkan, OpenGL and hardware acceleration.

Do not change or clean the Dell's Creature Lab environment, Ollama installation,
containers, volumes, models, credentials or project dependencies.

## Changes and removals

Inspect callers, imports, generated files and runtime dependencies before removing
configuration. Unfamiliar does not mean unused. Separate structural extraction
from behavior changes where practical; preserve defaults unless changes are
approved. Do not modify `flake.lock` incidentally. Explain and obtain authorization
for dependency updates, preserving compatible package graphs.

Never put credentials, private keys, tokens, personal conversations, runtime logs,
bytecode or generated caches in Git or Nix expressions. Report sensitive findings
by category without unnecessarily reproducing their contents.

## Validation

Use checks appropriate to the change: read-only formatting, syntax and lint;
Nix evaluation and assertions; builds when authorized; real parsers and isolated
integration checks; and owner-operated desktop/hardware acceptance tests.

Use independent evidence: validate generated outputs and behavior, not only text
that mirrors implementation. Perform a separate review against requirements and
unintended effects. Do not claim evaluation proves a successful build, or a build
proves activation, authentication, gaming or suspend.

Migrate tests away from the retired host together with its eventual removal.
Verify the intended host inventory, session isolation and AORUS AI exclusions.
During audit-only work do not edit files, update dependencies, rebuild systems or
run mutating formatters. `nix fmt` currently also runs `statix fix` and
`deadnix -e`; use the tools' explicit check modes for read-only validation.
For evaluation-only work disable import-from-derivation builds and lockfile
writes; do not run build-producing integration scripts.

## Authorization and preservation

Preserve uncommitted changes, stashes and untracked backups. Do not automatically
stash, clean, reset or overwrite them. Require explicit authorization covering the
affected targets before destructive operations, branch deletion, history
rewriting, disk operations or removal of persistent data. An approved concrete
removal plan supplies that authorization; do not repeatedly ask for the same step.

System activation, installation and deployment require authorization separate from
repository implementation unless explicitly included. Never select installation
disks by guessed Linux device names. The SanDisk external SSD is never an
installation target. Retain recovery generations during migration and validation.

## Documentation

Update architecture, commands, ownership rules, recovery procedures and acceptance
checks alongside implementation. Document manually managed state and external
installations honestly. Keep historical validation clearly separated from current
infrastructure and current test results.
