# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (c) 2025 midischwarz12
# Copyright (c) 2025 W47NUT

{ ... }:
{
  # Compatibility import for the retired Lenovo target; remove with that host and its tests.
  imports = [ ../workstation ];
}
