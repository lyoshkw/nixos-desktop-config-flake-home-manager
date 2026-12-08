#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Print the Waypaper wallpaper associated with the KATUGEN monitor."""

import configparser
import os
import sys

config = configparser.ConfigParser(interpolation=None)
config.read(sys.argv[1])

monitors = [
    item.strip()
    for item in config.get("Settings", "monitors", fallback="").splitlines()
    if item.strip()
]
wallpapers = [
    os.path.expanduser(item.strip())
    for item in config.get("Settings", "wallpaper", fallback="").splitlines()
    if item.strip()
]

monitor_file = os.path.join(
    os.environ.get("XDG_CONFIG_HOME", os.path.expanduser("~/.config")),
    "katugen",
    "monitor",
)
try:
    with open(monitor_file, encoding="utf-8") as handle:
        target = handle.read().strip()
except OSError:
    target = "DP-2"

for monitor, wallpaper in zip(monitors, wallpapers):
    if monitor == target and os.path.isfile(wallpaper):
        print(wallpaper)
        break
else:
    print(f"Aucun fond valide associé à {target} dans Waypaper", file=sys.stderr)
    sys.exit(1)
