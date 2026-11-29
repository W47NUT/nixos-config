# Stage 1 consolidation record

Historical record: this describes the accepted stage at its checkpoint. For the
current implementation and validation, see [IMPLEMENTATION.md](IMPLEMENTATION.md).

## Preserved starting point

Captured 2026-11-29 at 06:41 UTC, before repository edits. Local and live GitHub
branch tips agreed; no fetch, merge, rebase, commit or push was performed.

| Branch | Local tip and live `origin` tip |
| --- | --- |
| `main` | `e1ce8158cf82f057931651b550836379f6617acd` |
| `feat/caelestia-hyprland` | `9003c236623e65dac5df561b500f9e1c20206695` |
| `feat/wallust-kitty` | `fa19c45027e8bdf70b1c8bfb1190fc471521c4ef` |
| `refactor/home-manager-wsl` | `0a3fb59818ac527d371af111dbc5840de2a932e0` |

The starting branch was `feat/caelestia-hyprland`, at
`9003c236623e65dac5df561b500f9e1c20206695`. `origin/HEAD` pointed to `origin/main`.
GitHub comparisons and local ancestry both confirmed:

- Caelestia is seven commits ahead of main, with no commits behind main.
- Wallust is already incorporated into main, which is one commit ahead of it.
- The shared-profile refactor is incorporated into main, which is 16 commits
  ahead of it. No divergent merge or cherry-pick is required.

The authorized branch `maintenance/stage1-foundation` was created at the starting
commit. Existing branches remain unchanged; consolidation into main is deferred.

Preserved stash: `stash@{0}`, object
`347ce53360f7e0c963c5b9095400fddaaa1f9ef7`, titled
"Dell Caelestia wallpaper rotation and local settings". Its two changed files
already matched the feature tip at audit time; this does not authorize deletion.

Preserved untracked backup:
`/etc/nixos-config/hosts/x86_64-linux/xana-dell/default.nix.before-tailscale`.
Its SHA-256 before editing was
`a705b099d4c99dfabb7c2644ee8164d00659d82f842728639eebc8359c751d43`.
There were no tracked worktree/index changes at the starting point.

`flake.lock` SHA-256:
`99bfac65d098f857710b66d9e1e305be631caa56df48645708bffcc8be60bbb3`.

## Dell deployed generation

The hostname was `xana-dell`; `/nix/var/nix/profiles/system` selected
`system-32-link`. Both that profile and `/run/current-system` resolved to:

```text
/nix/store/pr3476rx5dzmw9v3r2cj6f5yz8zrrkqg-nixos-system-xana-dell-26.05.20260803.531670d
```

The selected profile timestamp was 2026-11-04 at 23:45 local time. The reported
NixOS version was `26.05.20260803.531670d`. These observations establish the active
generation and selected profile, not the exact Git commit used for its build.
No generation, boot configuration or running service was changed in Stage 1.

## Sensitive-content investigation

`dotfiles/btop/btop.conf` contained pasted private chat: account/display handles,
timestamps, social discussion, workplace/teaching context, technical conversation,
and attachment/UI remnants. This is unintended personal content; do not publish
the original text as an example or include it in future reports.

The file-specific inspection found no private-key blocks, common GitHub/OpenAI/
AWS credential patterns, credential-assignment lines, email addresses or IPv4
addresses. This is a bounded inspection, not proof that every possible credential
format is absent. The text remains in existing Git history; no history rewrite,
remote publication or credential change was performed.

The partial Btop block had 28 settings, all agreeing with the complete block's 76
settings. Cleanup retained all 76 settings and their values except the theme's
obsolete package-specific path, replaced by the equivalent bundled `dracula`
theme name. The installed Btop package contains that theme.

## Stage 1 changes and boundaries

- Added root `AGENTS.md`, including teaching with practical repository examples.
- Repaired Btop content, removed its tracked runtime log and two Ranger bytecode
  files, and added scoped ignore rules. Application ownership changes are deferred.
- Corrected recovery commands, Markdown fences, disk-identification assumptions,
  generation/profile distinctions and session-specific health expectations.
- Updated infrastructure documentation: active Dell, planned AORUS, temporarily
  retained retired Lenovo target, and explicitly historical off-device validation.
- Corrected maintenance aliases to select `/etc/nixos-config` and the configured
  hostname. `build-vm` builds a VM rather than switching the running host;
  `dry-build` has no remote-sudo flag. `rebuild` still explicitly activates a
  system and is documented accordingly. No corrected alias was used to build or
  activate a system during Stage 1.
- Corrected the flake's default command to require an explicit host and action,
  declare its `nh` dependency and avoid an implicit switch on bare invocation.

Profile extraction, desktop behavior, Kitty control, Zsh ownership, Bitwarden/
Electron changes, AORUS implementation, host retirement, branch consolidation
and branch/stash deletion remain deferred. Creature Lab, Ollama, Docker data,
credentials and personal files outside the repository are outside this stage.

## Validation

No system build or activation was performed. Configuration evaluations used
`--offline --no-write-lock-file --option allow-import-from-derivation false`.
The existing `verify-caelestia.py` integration script builds components and is
therefore not used for Stage 1.

Completed checks:

- All 17 tracked Nix files passed `nix-instantiate --parse`.
- The generated default-command shell text passed `bash -n` and ShellCheck.
  Stubbed executables verified three rejected invocations, all six supported
  actions and all four changed aliases. No real build, REPL, VM or activation was
  invoked by those tests.
- The installed Btop 1.4.7 rendered and exited successfully with the repaired
  configuration in an isolated temporary HOME/XDG environment. No configuration
  or theme error was logged; no personal Btop files were accessed or changed.
- Documentation code fences balanced, shell examples passed `zsh -n`, local
  Markdown links resolved and `git diff --check` passed. Documented recovery
  commands were parsed, not executed.
- Ignore-rule checks matched the removed runtime log and bytecode directory.
- Read-only `nixfmt --check`, `statix check` and `deadnix --fail` passed for the
  changed package. The shared profile passed Deadnix; its pre-existing formatting
  failure and Statix repeated-`systemd`-key warning remain. Baseline comparison
  found no new lint warning. No autofix or broad reformatting was performed.

Before/after Dell evaluation compared host inventory, hostname, state version,
platform, session variables, package names/versions, user groups, fonts,
filesystems, swap, kernel/boot settings, selected services, desktop/portal/MIME
settings, shell service/timer definitions, tmpfiles and security exceptions.
After normalizing Nix store hashes, the only differences were the intended
`rebuild`, `repl`, `build-vm` and `dry-build` aliases. Store hashes can change when
the repository source changes; this comparison does not claim identical system
derivations. Btop's content changes were verified separately as described above.
No failed NixOS assertions were found. Exported hosts remain `xana` and
`xana-dell` until the approved later inventory migration.

The existing desktop assertions also passed when evaluated without their
build-dependent system-derivation fields:

```sh
nix eval --offline --no-write-lock-file \
  --option allow-import-from-derivation false --impure --json \
  --expr 'import /etc/nixos-config/tests/caelestia-eval.nix { flake = builtins.getFlake "/etc/nixos-config"; }' \
  --apply 'r: builtins.removeAttrs r [ "dell" "xana" ]'
```

The result reported Hyprland `0.55.4` and its portal `1.3.12`. Selecting those
fields still evaluates the test's preceding assertions.

Limitation: evaluating the complete system derivation paths was attempted but
refused because the existing `fonts.fontconfig.localConf` reads the output of
`pkgs.fetchurl` during evaluation. That font-file output would need a derivation
build, prohibited here by `allow-import-from-derivation = false`. The font code
is unchanged; no build was allowed and a complete system-derivation evaluation
is not claimed. The separate historical Bitwarden/Electron issue remains deferred.

Preservation checks confirmed original local/remote-tracking refs, HEAD, the
empty Git index, stash identity, backup hash, lockfile hash, active generation
and selected profile. Exactly 11 intended tracked paths changed; the two new
files are `AGENTS.md` and this record. No commits, pushes, branch/stash deletion,
personal-file changes or disk operations occurred.
