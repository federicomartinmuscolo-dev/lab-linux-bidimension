#!/usr/bin/env bash
# Puente Windows → Linux: ejecuta un motor (rogue, aula, auditor o gim) en el destino de lab/destino.conf.
# Lo usa Claude (Git Bash). Uso, desde la raíz del repo:
#   bash lab/rogue.sh <comando> [args]          → bin/rogue (los Desafíos)
#   bash lab/aula.sh  <comando> [args]          → bin/aula  (el Aula)
#   bash lab/auditor.sh <comando> [args]        → bin/auditor (el Despacho)
#   bash lab/gim.sh <comando> [args]            → bin/gim (el Gimnasio)
set -uo pipefail
DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
MOTOR=rogue
if [ "${1:-}" = --motor ]; then MOTOR=$2; shift 2; fi
case $MOTOR in rogue|aula|auditor|gim) ;; *) echo "lab/rogue.sh: motor desconocido: $MOTOR" >&2; exit 2 ;; esac
# shellcheck disable=SC1090
source <(tr -d '\r' < "$DIR/destino.conf")

case "${DESTINO:-wsl}" in
    wsl)
        MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*' \
            wsl.exe -d "$WSL_DISTRO" --cd "~" --exec bash -lc 'exec bash "$0" "$@"' "$RUTA_REPO/bin/$MOTOR" "$@"
        ;;
    ssh)
        # RUTA_REPO puede empezar con ~ : el shell remoto lo expande. Los argumentos van citados con %q.
        args=""; (( $# )) && args=$(printf '%q ' "$@")
        ssh -o BatchMode=yes -o ConnectTimeout=8 -o ServerAliveInterval=15 ${SSH_OPCIONES:-} \
            "$SSH_HOST" "exec bash $RUTA_REPO/bin/$MOTOR $args"
        rc=$?
        [ $rc -eq 255 ] && echo "lab/rogue.sh: sin acceso SSH a $SSH_HOST (¿VM encendida? ¿IP? ¿clave copiada?)" >&2
        exit $rc
        ;;
    *)
        echo "lab/destino.conf: DESTINO desconocido ($DESTINO)" >&2; exit 2 ;;
esac
