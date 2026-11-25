#!/usr/bin/env bash
# aula.sh — control de calidad de las lecciones del Aula (no lo necesitás para estudiar).
# Para cada lección:
#   1) teoría, demos y cierre corren sin errores
#   2) cada paso tiene enunciado, explicación y solución
#   3) pasos de estado: el verificador FALLA antes de la solución y PASA después
#   4) pasos de uso: el registro sin el comando falla y con la solución pasa
#   5) pasos de respuesta: la salida de la solución es la respuesta y una respuesta mala falla
# Los pasos se aplican en orden sobre el mismo sandbox, como los haría el operador.
# Uso: bash pruebas/aula.sh [lección]
set -uo pipefail

RAIZ=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
TMP=$(mktemp -d /tmp/aula-qa.XXXXXX)
export ROGUE_DATA=$TMP/datos ROGUE_HOME=$TMP/home AULA_DIR=$TMP/aula
trap 'rm -rf "$TMP"' EXIT
source "$RAIZ/bin/aula"
mkdir -p "$ROGUE_HOME"
LOG=$ROGUE_HOME/historial.log

SOLO=${1:-}
ok=0; mal=0
reportar() { echo "  ✘ $*"; mal=$(( mal + 1 )); }
registrar_log() {   # simula el hook: cada línea de la solución como comando tipeado
    local l
    while IFS= read -r l; do
        [ -n "$l" ] && printf '%s\t0\t%s\t%s\n' 100 "$SANDBOX" "$l" >> "$LOG"
    done <<< "$1"
}

while read -r id; do
    [ -n "$SOLO" ] && [ "$id" != "$SOLO" ] && continue
    [ -f "$LECCIONES/$id.sh" ] || continue
    echo "══ $id"
    : > "$LOG"
    for v in LECCION_TITULO LECCION_ATOMO LECCION_MINUTOS LECCION_COMANDOS; do
        [ -n "$(leccion_meta "$id" "$v")" ] || reportar "falta $v"
    done
    a=$(leccion_meta "$id" LECCION_ATOMO)
    [ -f "$RAIZ/desafios/atomos/$a.sh" ] || reportar "LECCION_ATOMO=$a no es un átomo de desafios/atomos"

    preparar_dir "$SANDBOX" "$id" 2>"$TMP/err" || reportar "preparar falló: $(cat "$TMP/err")"
    for fn in teoria cierre; do
        err=$(en_leccion "$id" "$SANDBOX" "$fn" 2>&1 >/dev/null); rc=$?
        { [ $rc -ne 0 ] || [ -n "$err" ]; } && reportar "$fn terminó con rc=$rc ${err:+· $err}"
    done
    [ "$(en_leccion "$id" "$SANDBOX" teoria | grep -c .)" -ge 10 ] || reportar "la teoría es demasiado corta"

    # demos: cada uno en una copia fresca, sin "command not found"
    ndemos=$( (source "$LECCIONES/$id.sh"; echo "${#DEMO_CMD[@]}") )
    [ "$ndemos" -ge 2 ] || reportar "tiene $ndemos demos (mínimo 2)"
    for (( d = 1; d <= ndemos; d++ )); do
        preparar_dir "$DEMO" "$id"
        out=$( (source "$LECCIONES/$id.sh"; cd "$DEMO" || exit 99
               if [ "${DEMO_UNO[d]:-0}" = 1 ]; then bash -c "${DEMO_CMD[d]}" 2>&1
               else while IFS= read -r l; do [ -n "$l" ] && bash -c "$l" 2>&1; done <<< "${DEMO_CMD[d]}"; fi) )
        grep -qiE 'command not found|orden no encontrada|syntax error' <<< "$out" && reportar "demo $d: $(grep -m1 -iE 'not found|syntax' <<< "$out")"
        [ -n "$out" ] || reportar "demo $d no muestra nada"
        [ -n "$( (source "$LECCIONES/$id.sh"; printf '%s' "${DEMO_TIT[d]:-}${DEMO_TXT[d]:-}") )" ] || reportar "demo $d sin título o explicación"
    done

    total=$(total_pasos "$id")
    [ "$total" -ge 6 ] || reportar "tiene $total pasos (mínimo 6)"
    preparar_dir "$SANDBOX" "$id"
    for (( k = 1; k <= total; k++ )); do
        datos=$( (source "$LECCIONES/$id.sh"
                  printf '%s\x1f%s\x1f%s\x1f%s\x1f%s' "${PASO_TIPO[k]:-estado}" "${PASO_TXT[k]:-}" "${PASO_AYUDA[k]:-}" "${PASO_SOL[k]:-}" "${PASO_RC_LIBRE[k]:-0}") )
        IFS=$'\x1f' read -r -d '' tipo txt ayuda sol rclibre <<< "$datos"
        rclibre=${rclibre%$'\n'}
        tag="paso $k ($tipo)"
        { [ -n "$txt" ] && [ -n "$ayuda" ] && [ -n "$sol" ]; } || { reportar "$tag: falta enunciado, explicación o solución"; continue; }

        res=$( (source "$LECCIONES/$id.sh"; cd "$SANDBOX"; AULA_DESDE=0 RESPUESTA="respuesta-incorrecta-xyz"; _evaluar "$k") 2>&1 )
        f=$(fallas_de "$res")
        [ -n "$f" ] && [ "$f" -gt 0 ] || reportar "$tag: ANTES de la solución el verificador no falla (fail=${f:-?})"

        salida=$( (cd "$SANDBOX" && eval "$sol") 2>"$TMP/err" )
        if [ "$rclibre" != 1 ] && [ -s "$TMP/err" ]; then reportar "$tag: la solución escribió en stderr: $(head -2 "$TMP/err")"; fi
        registrar_log "$sol"
        resp=$(printf '%s' "$salida" | tr '\n' ' ')

        res=$( (source "$LECCIONES/$id.sh"; cd "$SANDBOX"; AULA_DESDE=0 RESPUESTA="$resp"; _evaluar "$k") 2>&1 )
        f=$(fallas_de "$res")
        if [ "$f" = 0 ] && grep -q '^\[PASS\]' <<< "$res"; then
            ok=$(( ok + 1 ))
        else
            reportar "$tag: DESPUÉS de la solución el verificador no pasa"
            grep -E '^\[FAIL\]|^ {7}' <<< "$res" | sed 's/^/      /'
        fi
    done
done < <(lecciones_orden)

echo
echo "Pasos verificados: $ok · problemas: $mal"
[ "$mal" -eq 0 ]
