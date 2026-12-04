# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (c) 2025 midischwarz12
# Copyright (c) 2025 W47NUT

{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Keep the tested Equibop and T3 Code builds independent of the other package sets.
    nixpkgs-equibop = {
      url = "github:NixOS/nixpkgs/c555305170f8bdcc9d420912c04cdf3d6d61d08c";
      flake = false;
    };

    # Lutris and WowUp-CF use this tested package set and its FHS libraries.
    nixpkgs-lutris = {
      url = "github:NixOS/nixpkgs/e713fda5ec9fad59317d86214b1ee646a11896ea";
      flake = false;
    };

    dms = {
      url = "github:AvengeMedia/DankMaterialShell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dank-greeter = {
      url = "github:AvengeMedia/dank-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Keep the shell's tested Qt/Quickshell dependency graph. Do not force it
    # onto stable nixpkgs: the QML plugin and Quickshell must share a Qt ABI.
    caelestia-shell.url = "github:caelestia-dots/shell";
    caelestia-dots = {
      url = "github:caelestia-dots/caelestia";
      flake = false;
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    flake-parts.url = "github:hercules-ci/flake-parts";

    atomic-vim = {
      type = "git";
      url = "https://codeberg.org/midischwarz12/atomic-vim";
    };

    dix = {
      url = "github:bloxx12/dix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
  };

  outputs =
    inputs@{
      self,
      flake-parts,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];
      perSystem =
        { pkgs, inputs', ... }:
        {
          packages = {
            default = pkgs.callPackage ./packages/default { };
            vuln = pkgs.callPackage ./packages/vuln { };
            bitwarden-desktop = pkgs.callPackage ./packages/bitwarden-desktop { };
          };
          devShells.default = pkgs.callPackage ./shell.nix { inherit inputs'; };
          # Formatting never applies semantic statix/deadnix rewrites.
          formatter = pkgs.nixfmt;
          checks = {
            aorus-preflight =
              (import ./tests/aorus-preflight.nix { inherit inputs self; }).config.system.build.toplevel;
            workstation-invariants =
              assert (import ./tests/workstation-invariants.nix { flake = self; });
              pkgs.runCommand "workstation-invariants" { } "touch $out";
          };
        };
      flake.nixosConfigurations = import ./hosts { inherit inputs self; };
    };
}
