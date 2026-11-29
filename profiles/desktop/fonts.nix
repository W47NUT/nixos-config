# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (c) 2025 midischwarz12
# Copyright (c) 2025 W47NUT

{ pkgs, lib, ... }:
{
  fonts = {
    enableDefaultPackages = true;
    packages =
      with pkgs;
      [
        liberation_ttf
        ubuntu-classic

        noto-fonts
        noto-fonts-cjk-serif
        noto-fonts-cjk-sans

        inter-nerdfont
      ]
      ++ builtins.filter lib.isDerivation (lib.attrValues pkgs.nerd-fonts);

    fontDir = {
      enable = true;
      decompressFonts = true;
    };

    fontconfig = {
      enable = true;

      # `fc-list | grep "<font-name>"`
      # `fc-match "<font-name>"`
      defaultFonts = {
        serif = [
          "NotoSerif Nerd Font"
          "Noto Serif"
          "Noto Serif CJK SC"
          "Noto Serif CJK JP"
          "Noto Serif CJK KR"
          "Noto Serif CJK TC"
          "Noto Serif CJK HK"
        ];
        sansSerif = [
          "Inter Nerd Font"
          "NotoSans Nerd Font"
          "Noto Sans"
          "Noto Sans CJK SC"
          "Noto Sans CJK JP"
          "Noto Sans CJK KR"
          "Noto Sans CJK TC"
          "Noto Sans CJK HK"
        ];
        monospace = [ "JetBrainsMono Nerd Font" ];
        emoji = [ "Noto Color Emoji" ];
      };

      hinting = {
        enable = true;
        style = "medium";
      };

      localConf =
        builtins.replaceStrings
          [ "</fontconfig>" ]
          [
            ''
                <alias>
                  <family>Inter</family>
                  <prefer><family>Inter Nerd Font</family></prefer>
                </alias>
              </fontconfig>
            ''
          ]
          (
            builtins.readFile (
              pkgs.fetchurl {
                url = "https://raw.githubusercontent.com/ryanoasis/nerd-fonts/v3.2.1/10-nerd-font-symbols.conf";
                hash = "sha256-ZgHkMcXEPYDfzjdRR7KX3ws2u01GWUj48heMHaiaznY=";
              }
            )
          );
    };
  };
}
