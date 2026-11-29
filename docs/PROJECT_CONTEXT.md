# Project context

## Machines and boundaries

- Flake-parts dynamically discovers hosts via `hosts/default.nix`; this is not a
  conventional single-file `nixosConfigurations` setup and has no Home Manager.
- `profiles/workstation` composes base, development, common desktop and Niri/DMS.
  `profiles/xana` is a temporary compatibility import for the retired Lenovo.
  See [ARCHITECTURE.md](ARCHITECTURE.md) for ownership and extension boundaries.
- `xana-dell` is the primary Dell machine, user `w47nut`, NixOS stateVersion 26.05.
- `aorus` is the planned AORUS NixOS gaming/development workstation. Its host and
  hardware configuration have not been implemented.
- There is no active VPS, server, WSL host or other machine. `xana` is a retired
  Lenovo Yoga definition (stateVersion 25.05), retained temporarily until its
  dependent tests can be updated coherently. Shared Xana styling is not retired.
- `main` is the intended production branch but predates the current Caelestia/Zen
  history. Stage 1 maintenance starts at `9003c23` on
  `maintenance/stage1-foundation`; main consolidation and host retirement wait.
- Stage 1 is checkpointed at `dace9e4`. Stage 2 structural extraction remains
  uncommitted; [CONSOLIDATION_STAGE2.md](CONSOLIDATION_STAGE2.md) records comparisons
  against that checkpoint and the inherited validation blockers.
- Desktop experiments belong on feature branches. Implementation and validation
  are repository work; activation and real desktop tests are owner-operated.
- Codex CLI is manually installed through OpenAI's official installer. Do not
  introduce shared AI services or AORUS inference/CUDA AI packages. Preserve the
  Dell's external Creature Lab/Ollama environment, Docker data and credentials.

See [CONSOLIDATION_STAGE1.md](CONSOLIDATION_STAGE1.md) for the Git/stash/backup and
deployed-generation baseline, sensitive-content findings and Stage 1 validation.

## Caelestia feature

The feature history adds `profiles/caelestia` only to xana-dell. It consumes
pinned official shell+CLI and the full Lua dotfile source, using stable Hyprland's
native scrolling layout. Niri remains the host's explicit default login choice.
The Niri profile scopes DMS and its Wallust timer to niri.service on this host;
Caelestia is launched only
by the upstream Hyprland start hook. Avoid adding a second shell service.

Preserve writable `hypr/scheme` and Caelestia runtime state. Do not run upstream
Arch install/update commands. Keep browser-policy sudo modifications disabled.
`docs/CAELESTIA.md` documents activation, state ownership, expected differences,
and hardware/session tests. `tests/caelestia-eval.nix` checks host/fallback
invariants; `tests/verify-caelestia.py` builds and exercises configuration in an
isolated temporary HOME without activation.

Historical validation caveat: the full target failed while building inherited
Bitwarden Desktop 2026.5.0 (same derivation as baseline main). A temporary
Bitwarden-excluded diagnostic system build passed, but no application was removed
from the repository. Stages 1 and 2 do not retry a full build or change dependencies.
Resolve that dependency before activation; see
`docs/CAELESTIA.md` for exact results and untested desktop behaviors.
