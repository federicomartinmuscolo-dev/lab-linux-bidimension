#!/usr/bin/env bash
# auditor.sh — control de calidad del Despacho (no lo necesitás para auditar). Corre en la VM, con LXD,
# sobre servidores aud-qa-* (nunca los tuyos) y un progreso temporal. Para cada encargo y semilla:
#   1) el servidor se levanta, y la carta, la guía, la bienvenida y el cierre corren sin errores
#   2) cada prueba de respuesta: PRUEBA_CALC (otro camino, en el servidor, como auditor) da una de las
#      respuestas aceptadas; PRUEBA_SOL corre sin errores; una respuesta mala falla y la buena pasa
#   3) la prueba de papeles: vacía falla; el mutante (una falla sin reportar + un falso positivo) falla;
#      los papeles perfectos pasan; cerrar arma el informe
#   4) el modo de campo: con el mutante no se aprueba; con los papeles perfectos, sí
#   5) sin adelantos: los comandos de las soluciones ya se enseñaron en el Aula antes del candado
# Uso: bash pruebas/auditor.sh [encargo] [semillas]      (en la VM: tarda unos 20 s por partida)
set -uo pipefail

RAIZ=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
TMP=$(mktemp -d /tmp/auditor-qa.XXXXXX)
export ROGUE_DATA=$TMP/datos ROGUE_HOME=$TMP/home AUDITOR_DIR=$TMP/auditoria AUDITOR_CT=aud-qa AUDITOR_LIBRE=1
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$ROGUE_DATA" "$ROGUE_HOME"
source "$RAIZ/bin/auditor"
estado_init
AUD="bash $RAIZ/bin/auditor"

SOLO=${1:-}; N=${2:-3}
mal=0; ok=0
reportar() { echo "  ✘ $*"; mal=$(( mal + 1 )); }

# dónde se enseña cada comando (la primera lección del Aula que lo tiene en LECCION_COMANDOS)
declare -A ENSENA
n=0
while read -r lid; do
    n=$(( n + 1 )); f=$RAIZ/aula/lecciones/$lid.sh; [ -f "$f" ] || continue
    for c in $(sed -n 's/^LECCION_COMANDOS="\(.*\)"/\1/p' "$f"); do [ -z "${ENSENA[$c]:-}" ] && ENSENA[$c]=$n; done
done < <(grep -v -E '^\s*(#|$)' "$RAIZ/aula/orden.txt")
pos_leccion() { grep -v -E '^\s*(#|$)' "$RAIZ/aula/orden.txt" | grep -n -x "$1" | cut -d: -f1; }
# los que no necesitan lección: los de shell y los de lectura que se explican en la guía del encargo
LIBRES=" cd seq date basename nano exit "
comandos_de() {
    sed -E "s/'[^']*'//g; s/\\\$\(/\n/g; s/[|;&()\`]+/\n/g" | awk '{
        for (i = 1; i <= NF; i++) { w = $i
            if (w ~ /^(do|then|else|elif|for|in|done|while|if|fi|!|\{|\})$/) continue
            if (w ~ /^[A-Za-z_]+=/) continue
            print w; break } }' | grep -E '^[a-z][a-z0-9._-]*$' | sort -u
}

papeles_desde() {   # resolver | mutante → unos papeles armados con las fallas de la partida
    local i=0 clave ctrls ries pr desc
    echo "# papeles de prueba"
    while IFS=$'\t' read -r clave ctrls ries pr desc; do
        [ -n "$clave" ] || continue
        i=$(( i + 1 ))
        [ "$1" = mutante ] && [ "$i" = 1 ] && continue
        printf '## H%d\nControl: %s\nObjeto: %s\nCondición: %s\nCriterio: la política del cliente\nEvidencia: el comando de la prueba %s\nRiesgo: %s\nRecomendación: corregirlo\n\n' \
            "$i" "${ctrls%% *}" "${clave%%|*}" "$desc" "$pr" "$ries"
    done <<< "$(en_caso fallas)"
    if [ "$1" = mutante ]; then
        printf '## H99\nControl: 8.13\nObjeto: /srv/nada-que-ver\nCondición: x\nCriterio: x\nEvidencia: x\nRiesgo: bajo\nRecomendación: x\n'
    fi
}
escribir_papeles() { papeles_desde "$1" | lxc exec "$(ct_de "$(act caso)")" -- su - "$CUENTA" -c "cat > $PAPELES"; }
en_servidor() { lxc exec "$(ct_de "$(act caso)")" -- su - "$CUENTA" -c "$1" </dev/null; }
_n() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//'; }

probar_partida() {   # CASO SEMILLA
    local id=$1 sem=$2 out rc p tot tipo calc acept a hit sol
    jqw '.actual = null'
    out=$(AUDITOR_SEMILLA=$sem $AUD encargo "$id" 2>&1) || { reportar "$id/$sem: encargo: $(tail -n 2 <<< "$out")"; return; }
    for fn in encargo bienvenida cierre; do en_caso "$fn" >/dev/null 2>&1 || reportar "$id/$sem: $fn falla"; done
    $AUD guia todo >/dev/null 2>&1 || reportar "$id/$sem: guia todo falla"
    tot=$(act total)
    for (( p = 1; p <= tot; p++ )); do
        [ "$(act prueba)" = "$p" ] || { reportar "$id/$sem: esperaba la prueba $p y el motor está en $(act prueba)"; return; }
        tipo=$(en_caso "printf '%s' \"\${PRUEBA_TIPO[$p]:-respuesta}\"")
        for campo in PRUEBA_TXT PRUEBA_AYUDA PRUEBA_AYUDA2 PRUEBA_SOL PRUEBA_OK; do
            [ "$campo" = PRUEBA_OK ] && [ "$tipo" != respuesta ] && continue
            [ -n "$(en_caso "printf '%s' \"\${$campo[$p]:-}\"")" ] || reportar "$id prueba $p: falta $campo"
        done
        if [ "$tipo" = respuesta ]; then
            # la solución de referencia corre en el servidor sin errores de comando o de ruta
            sol=$(en_caso "printf '%s' \"\${PRUEBA_SOL[$p]}\"")
            out=$(en_servidor "$sol" 2>&1)
            grep -qiE 'command not found|no such file|syntax error|orden no encontrada|no existe el archivo' <<< "$out" \
                && reportar "$id/$sem prueba $p: la solución da error: $(grep -iE 'not found|no such|syntax|no encontrada|no existe' <<< "$out" | head -n1)"
            # la respuesta calculada por otro camino es una de las aceptadas
            calc=$(en_servidor "$(en_caso "printf '%s' \"\${PRUEBA_CALC[$p]}\"")" 2>/dev/null | paste -sd' ')
            [ -n "$calc" ] || calc=ninguno
            acept=$(en_caso "printf '%s' \"\${PRUEBA_RESP[$p]}\""); hit=0
            IFS='|' read -r -a alts <<< "$acept"
            for a in "${alts[@]}"; do [ "$(_n "$calc")" = "$(_n "$a")" ] && hit=1; done
            [ "$hit" = 1 ] || reportar "$id/$sem prueba $p: el servidor dice '$calc' y se acepta '$acept' ($(en_caso 'printf "%s" "$VARIANTE"'))"
            $AUD responder "zzz-respuesta-mala" >/dev/null 2>&1 && reportar "$id/$sem prueba $p: aceptó una respuesta mala"
            $AUD responder "${alts[0]}" >/dev/null 2>&1 || { reportar "$id/$sem prueba $p: no aceptó '${alts[0]}'"; return; }
        else
            $AUD check >/dev/null 2>&1 && reportar "$id/$sem prueba $p: pasó con los papeles vacíos"
            escribir_papeles mutante
            $AUD check >/dev/null 2>&1 && reportar "$id/$sem prueba $p: pasó con el mutante (una falla sin reportar y un falso positivo)"
            escribir_papeles resolver
            $AUD check >/dev/null 2>&1 || { reportar "$id/$sem prueba $p: no pasó con los papeles perfectos: $($AUD check 2>&1 | grep FAIL | head -n 3)"; return; }
        fi
    done
    out=$($AUD cerrar 2>&1) || { reportar "$id/$sem: cerrar: $(tail -n 2 <<< "$out")"; return; }
    [ "$(jqr --arg id "$id" '.casos[$id].guiado.estado')" = aprobado ] || reportar "$id/$sem: cerrar no aprobó el guiado"
    ls "$AUDITOR_DIR/$id"/*-guiado/informe.md >/dev/null 2>&1 || reportar "$id/$sem: no quedó el informe del guiado"

    # el modo de campo: con el mutante no se aprueba, con los papeles perfectos sí
    local antes; antes=$(jqr --arg id "$id" '.casos[$id].campo.aprobadas // 0')
    out=$(AUDITOR_SEMILLA=$(( sem + 1 )) $AUD encargo "$id" --campo 2>&1) || { reportar "$id/$sem: no abre el modo de campo: $(tail -n 2 <<< "$out")"; return; }
    $AUD prueba >/dev/null 2>&1 && reportar "$id/$sem: el modo de campo muestra pruebas guiadas"
    escribir_papeles mutante
    out=$($AUD informe 2>&1) || reportar "$id/$sem: el informe del mutante falló: $(tail -n 2 <<< "$out")"
    [ "$(jqr --arg id "$id" '.casos[$id].campo.aprobadas // 0')" = "$antes" ] || reportar "$id/$sem: el campo aprobó con el mutante"
    out=$(AUDITOR_SEMILLA=$(( sem + 2 )) $AUD encargo "$id" --campo 2>&1) || { reportar "$id/$sem: no abre el campo otra vez: $(tail -n 2 <<< "$out")"; return; }
    escribir_papeles resolver
    out=$($AUD informe 2>&1)
    [ "$(jqr --arg id "$id" '.casos[$id].campo.aprobadas // 0')" = "$(( antes + 1 ))" ] || reportar "$id/$sem: el campo no aprobó los papeles perfectos: $(grep FAIL <<< "$out" | head -n 2)"
    ok=$(( ok + 1 ))
}

while read -r id <&3; do
    [ -n "$SOLO" ] && [ "$id" != "$SOLO" ] && continue
    [ -f "$CASOS/$id.sh" ] || { echo "· $id: en preparación"; continue; }
    echo "== $id"
    # sin adelantos: cada comando de las soluciones se enseña antes de la última lección del candado
    tope=0
    for l in $(caso_meta "$id" CASO_REQUIERE); do q=$(pos_leccion "$l"); [ -n "$q" ] || reportar "$id: CASO_REQUIERE nombra '$l', que no está en aula/orden.txt"; (( ${q:-0} > tope )) && tope=$q; done
    sols=$( ( source "$CASOS/$id.sh"; RANDOM=1; FECHA_AUD=2026-01-15; plan; for k in "${!PRUEBA_SOL[@]}"; do printf '%s\n' "${PRUEBA_SOL[k]}"; done ) )
    for c in $(comandos_de <<< "$sols"); do
        [[ "$LIBRES" == *" $c "* ]] && continue
        [ -n "${ENSENA[$c]:-}" ] || { reportar "$id: '$c' no se enseña en ninguna lección"; continue; }
        (( ENSENA[$c] <= tope )) || reportar "$id: '$c' se enseña en la lección ${ENSENA[$c]}, después del candado ($tope)"
    done
    for (( s = 1; s <= N; s++ )); do probar_partida "$id" $(( s * 1009 )) </dev/null; done
    lxc stop "$(ct_de "$id")" >/dev/null 2>&1
done 3< <(casos_orden)

echo
echo "Partidas completas: $ok · problemas: $mal"
[ "$mal" = 0 ]
