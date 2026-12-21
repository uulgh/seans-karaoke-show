#!/usr/bin/env bash
# Haalt Sean's Karaoke Show weer weg van Linux.
# Open een terminal in deze map en typ:  bash verwijder-linux.sh
# Je gewone Firefox blijft zoals hij is.

exec bash "$(cd "$(dirname "$0")" && pwd)/unix/verwijder.sh" "$@"
