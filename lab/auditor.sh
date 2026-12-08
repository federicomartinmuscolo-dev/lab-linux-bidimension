#!/usr/bin/env bash
# Puente Windows → Linux para el motor del Despacho. Uso: bash lab/auditor.sh <comando> [args]
exec bash "$(dirname "${BASH_SOURCE[0]}")/rogue.sh" --motor auditor "$@"
