#!/usr/bin/env bash
# Installeert Sean's Karaoke Show op Linux.
# Open een terminal in deze map en typ:  bash installeer-linux.sh
# Het eigenlijke werk doet unix/installeer.sh.

exec bash "$(cd "$(dirname "$0")" && pwd)/unix/installeer.sh" "$@"
