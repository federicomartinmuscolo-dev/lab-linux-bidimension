#!/usr/bin/env bash
# Puente Windows → Linux para el motor del Aula. Uso: bash lab/aula.sh <comando> [args]
exec bash "$(dirname "${BASH_SOURCE[0]}")/rogue.sh" --motor aula "$@"
