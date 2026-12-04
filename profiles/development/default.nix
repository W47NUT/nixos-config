# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (c) 2025 midischwarz12
# Copyright (c) 2025 W47NUT

{
  pkgs,
  inputs,
  config,
  self,
  ...
}:
let
  desktopPackages = import inputs.nixpkgs-equibop { inherit (pkgs.stdenv.hostPlatform) system; };
  # Use the tested desktop build with the owner's independently installed Codex.
  t3code = desktopPackages.t3code.override { enableCodex = false; };
in
{
  virtualisation.docker.enable = true;
  environment.sessionVariables = {
    EDITOR = "vi";
    PAGER = "vi +Man!";
    MANPAGER = "vi +Man!";
  };
  environment = {
    shellAliases = {
      cat = "${pkgs.bat}/bin/bat --style=plain --theme=ansi --pager=never";
      g = "${pkgs.git}/bin/git";

      tree = "${pkgs.eza}/bin/eza --color always --icons --hyperlink --group-directories-first --tree";
      l = "${pkgs.eza}/bin/eza --color always --icons --hyperlink";
      l1 = "${pkgs.eza}/bin/eza --color always --icons --hyperlink --group-directories-first --tree --level=1";
      l2 = "${pkgs.eza}/bin/eza --color always --icons --hyperlink --group-directories-first --tree --level=2";
      l3 = "${pkgs.eza}/bin/eza --color always --icons --hyperlink --group-directories-first --tree --level=3";
      ll = "${pkgs.eza}/bin/eza --color always --icons --hyperlink --group-directories-first --tree --level=1 --long --header --inode --links";
      la = "${pkgs.eza}/bin/eza --color always --icons --hyperlink --group-directories-first --tree --level=1 --long --header --inode --links --all";

      # Select this host explicitly; build-vm must never activate the host system.
      rebuild = ''
        (rev=$(git -C /etc/nixos-config rev-parse --verify HEAD) &&
          sudo nixos-rebuild switch --flake "git+file:///etc/nixos-config?rev=$rev#${config.networking.hostName}" --no-write-lock-file)
      '';
      repl = "${pkgs.nh}/bin/nh os repl --hostname ${config.networking.hostName} git+file:///etc/nixos-config";
      build-vm = "nixos-rebuild build-vm --flake git+file:///etc/nixos-config#${config.networking.hostName} --no-write-lock-file";
      clean = "${pkgs.nh}/bin/nh clean all";
      dry-build = "nixos-rebuild dry-build --flake git+file:///etc/nixos-config#${config.networking.hostName} --no-write-lock-file";
    };
    systemPackages = with pkgs; [
      git
      gh
      (inputs.atomic-vim.lib.${pkgs.stdenv.hostPlatform.system}.mkAtomicVim ./atomicVim.nix)
      nh
      starship
      jj
      ripgrep
      python3
      t3code
    ];
  };
  users.users.w47nut = {
    shell = pkgs.zsh;
    extraGroups = [ "docker" ];
    packages = with pkgs; [
      fastfetch
      sshx
    ];
  };
  programs = {
    neovim.enable = true;
    starship.enable = true;
    direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableBashIntegration = true;
      enableZshIntegration = true;
    };

    zsh = {
      enable = true;
      enableCompletion = true;
      enableBashCompletion = true;
      autosuggestions.enable = true;
      syntaxHighlighting.enable = true;
      histSize = 10000;
      promptInit = "";
      # NixOS owns completion and Starship initialization; do not source a
      # second managed .zshrc or replace the owner's existing startup files.
      interactiveShellInit = ''
        setopt autocd extendedglob notify
        bindkey -v
        export LS_COLORS="$(${pkgs.vivid}/bin/vivid generate molokai)"
      '';
      shellAliases.ls = "lsd";
    };
  };
  systemd.user.tmpfiles.users.w47nut.rules = [
    "L+ %h/.config/starship.toml - - - - ${self + "/dotfiles/starship.toml"}"
    "d %h/.config/btop 0700 - - -"
    "C %h/.config/btop/btop.conf 0600 - - - ${self + "/dotfiles/btop/btop.conf"}"
    "L+ %h/.config/btop/themes - - - - ${self + "/dotfiles/btop/themes"}"
    "L+ %h/.gitconfig - - - - ${self + "/dotfiles/.gitconfig"}"
  ];
}
