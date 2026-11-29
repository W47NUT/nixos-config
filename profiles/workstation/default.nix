# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (c) 2025 midischwarz12
# Copyright (c) 2025 W47NUT

{ ... }:
{
  # Shared baseline only. Hosts opt into Caelestia, Zen and future GPU/gaming profiles.
  imports = [
    ../base
    ../development
    ../desktop
    ../desktop/niri
  ];
}
