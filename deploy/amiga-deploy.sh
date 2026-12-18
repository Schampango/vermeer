#!/bin/sh
# Holt die aktuelle Fassung von GitHub und legt jedes Spiel in seinen eigenen Webroot:
#   spielen/vermeer/ → /var/www/vermeer.worstit.de/
#   spielen/hanse/   → /var/www/hanse.worstit.de/
#
# Einrichtung siehe deploy/README.md. Anpassbar über Umgebungsvariablen:
#   REPO    Ort des geklonten Repositories     (Standard: /opt/amiga-spiele)
#   WWW     Ordner mit den Webroots            (Standard: /var/www)
#   DOMAIN  Domain hinter dem Spielnamen       (Standard: worstit.de)
set -e

REPO=${REPO:-/opt/amiga-spiele}
WWW=${WWW:-/var/www}
DOMAIN=${DOMAIN:-worstit.de}

cd "$REPO"
git pull --ff-only

for spiel in vermeer hanse; do
    ziel="$WWW/$spiel.$DOMAIN"
    mkdir -p "$ziel"
    cp -R "spielen/$spiel/." "$ziel/"
    find "$ziel" -type f -exec chmod 644 {} +
    echo "$spiel → $ziel"
done
