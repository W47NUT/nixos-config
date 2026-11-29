# Repository architecture

The intended computers are the active `xana-dell` laptop and planned `aorus`
desktop. The exported `xana` Lenovo target is retired but temporarily retained;
its removal must be coordinated with tests and AORUS implementation. There is no
active server, VPS or WSL system. Consolidation into production `main` is pending.

## Composition and ownership

The existing flake-parts and directory discovery in `hosts/default.nix` remain.
`modules/` contains flake-parts extensions, not ordinary NixOS profiles. No Home
Manager or deployment framework is introduced.

```text
hosts/x86_64-linux/xana-dell/default.nix
  hardware-configuration.nix       Dell storage, devices and firmware
  niri-outputs.kdl                 Existing Dell output declaration
  profiles/workstation             Shared composition
    profiles/base                  Account, locale, Nix, network, SSH/Tailscale, audit
    profiles/development           Shell, editor/tooling, Docker, maintenance aliases
    profiles/desktop               Audio, Bluetooth, applications, portals, customization
      fonts.nix                    Existing fonts and fontconfig policy
    profiles/desktop/niri          Niri, Dank Greeter, DMS and Wallust lifecycle
      dms/                         Existing battery patch and visual settings
  profiles/caelestia                Optional Hyprland/Caelestia capability
  profiles/desktop/zen.nix          Optional Zen package and browser policy
```

Hosts own hostname, hardware, boot settings, `stateVersion`, monitor data and
default session. Dell still selects Niri, with Hyprland available in Dank Greeter.
Its hardware file, including NPU settings and filesystem UUIDs, is unchanged.
The existing Dell-only Ripgrep declaration remains host-local in this stage.

`profiles/workstation` assembles the baseline, leaving optional capabilities to
hosts. AORUS will compose it with Caelestia, Zen and future `profiles/nvidia` and
`profiles/gaming` modules. Those GPU/gaming modules and the AORUS host are not yet
implemented. Neither laptop hardware nor a forced Niri default is inherited.

`profiles/xana` is a compatibility import for the retained retired Lenovo. Its
monitor declaration was moved without retuning it. Xana styling, icons,
wallpapers and service names remain shared personal customization.

## Rendered configuration and state

`dotfiles/niri/config.kdl` is now a template: `@HOST_OUTPUTS@` is filled from the
host's `workstation.niri.outputConfig`; its browser follows the browser policy.
For example, Dell supplies its unchanged `eDP-1` block while shared keyboard
shortcuts stay in the template. Do not install the raw template as a standalone
Niri config. Generated text is available through
`config.system.build.workstation-niri-config.text` without building it.

Niri owns DMS integration. When Hyprland is enabled, DMS and Wallust retain the
existing Niri-only conditions and service relationships. The Niri-only Lenovo
preserves its original behavior. Caelestia still starts through its Hyprland
hook; no second shell service is added.

Caelestia Lua, keybindings, templates, rotation and writable state ownership are
unchanged. The manually populated `community` wallpaper directory is not
provisioned here. Kitty control, Zsh ownership and graphics/toolkit environment
workarounds are deliberately unchanged.

Cross-scope package declarations are retained where they expose a program through
both system and user profiles: removing one can change its path. This structural
stage preserves package inventories and priorities rather than removing software.
Repeated service attribute prefixes are grouped, and the redundant Dell Tailscale
enable declaration is removed; shared base configuration still enables Tailscale.

## Dependencies and external state

`flake.lock`, Caelestia's Qt/Quickshell graph and AtomicVim language choices are
preserved. Docker remains enabled with the same account group membership. No
daemon data, containers, volumes or personal configuration are migrated.

Codex stays manually installed through OpenAI's official installer. No shared AI
service, AORUS inference framework, Hermes service or global CUDA setting is
added. The Dell's external Creature Lab/Ollama environment is outside this scope.

The Bitwarden/Electron exception is unchanged. Full system-derivation evaluation
is still limited by fontconfig reading a `fetchurl` output during evaluation.
Moving that code does not resolve either issue.

## Validation without deployment

The comparison helper archives an explicit local baseline and copies working
sources into temporary directories, including new profile/test/document and host
output files while excluding ignored files and the existing backup. This allows
evaluation without staging: ordinary Git flake references omit untracked files.

```sh
python3 -B tests/compare-workstation.py --baseline dace9e4 --host xana-dell
```

It uses offline evaluation with lockfile writes and import-from-derivation builds
disabled. It compares selected options, duplicate-preserving package inventories
and priorities, editor-provider order and rendered Niri text. Store hashes and
unordered inventories are normalized. It does not certify identical complete
derivations, all package collision outcomes or live desktop behavior. New modules
must be included in the reviewed Git change before ordinary flake deployment.

See [CONSOLIDATION_STAGE2.md](CONSOLIDATION_STAGE2.md) for results and next steps.
