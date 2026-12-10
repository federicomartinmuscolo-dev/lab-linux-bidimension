#!/usr/bin/env bash
# Puente Windows → Linux para el Gimnasio. Uso: bash lab/gim.sh <comando> [args]
exec bash "$(dirname "${BASH_SOURCE[0]}")/rogue.sh" --motor gim "$@"
