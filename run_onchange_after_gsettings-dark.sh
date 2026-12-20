#!/bin/sh
# Tell portal-aware apps (Electron, Flatpak, libadwaita) that the desktop prefers dark.
# Without it the portal answers "no preference" and they pick the light theme variant,
# which gives white dialog buttons next to the dark Streetlight GTK theme.
# gtk-3.0/settings.ini already sets prefer-dark for plain GTK apps; this covers the rest.
command -v gsettings >/dev/null 2>&1 || exit 0
gsettings set org.gnome.desktop.interface color-scheme prefer-dark
