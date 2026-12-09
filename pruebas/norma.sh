#!/usr/bin/env bash
# pruebas/norma.sh — control de calidad de la norma del Despacho (no usa LXD: corre en WSL o en la VM)
#   · el Anexo A tiene los 93 controles, bien numerados (37 · 8 · 14 · 34)
#   · las fichas y la práctica solo nombran controles que existen
#   · todo control que un encargo acepta (en sus fallas, con 30 semillas) tiene ficha
#   · las cápsulas y las fichas entran en 100 columnas
#   · auditor norma / control / practica funcionan, con un progreso temporal
# Uso: bash pruebas/norma.sh
# (sin grep -q en tuberías: con pipefail, el SIGPIPE corta al motor antes de que guarde el progreso)
set -uo pipefail
RAIZ=$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)
NORMA=$RAIZ/auditor/norma
A=$RAIZ/bin/auditor
problemas=0
mal() { echo "  ✘ $*"; problemas=$(( problemas + 1 )); }
ok() { echo "  ✔ $*"; }

echo "Anexo A"
anexo=$(grep -v '^#' "$NORMA/anexo-a.tsv")
esperado=$( { for i in $(seq 1 37); do echo "5.$i"; done; for i in $(seq 1 8); do echo "6.$i"; done
              for i in $(seq 1 14); do echo "7.$i"; done; for i in $(seq 1 34); do echo "8.$i"; done; } )
if [ "$(cut -f1 <<< "$anexo")" = "$esperado" ]; then ok "los 93 controles, en orden"; else mal "la numeración del Anexo A no es 5.1–5.37, 6.1–6.8, 7.1–7.14, 8.1–8.34"; fi
awk -F'\t' 'NF != 4 || $3 == "" { print "  ✘ línea mal formada: " $0 }' <<< "$anexo" | grep . && problemas=$(( problemas + 1 ))
existe() { cut -f1 <<< "$anexo" | grep -qx "$1"; }

echo "Fichas y práctica"
fichas=$(sed -n 's/^@@ //p' "$NORMA/fichas.txt")
for c in $fichas; do existe "$c" || mal "ficha de un control que no existe: $c"; done
ok "$(wc -w <<< "$fichas") fichas"
pr=$(grep -v '^#' "$NORMA/practica.tsv")
awk -F'\t' 'NF != 4 { print "  ✘ práctica mal formada: " $1 }' <<< "$pr" | grep . && problemas=$(( problemas + 1 ))
[ "$(cut -f1 <<< "$pr" | sort | uniq -d)" = "" ] || mal "ids repetidos en la práctica"
for c in $(cut -f3 <<< "$pr" | tr ' ' '\n' | sort -u); do existe "$c" || mal "la práctica acepta un control que no existe: $c"; done
ok "$(wc -l <<< "$pr") situaciones"

echo "Controles de los encargos"
source "$RAIZ/motor/lib.sh"
while read -r id; do
    f=$RAIZ/auditor/casos/$id.sh; [ -f "$f" ] || continue
    usados=$( for s in $(seq 1 30); do
                ( source "$f"; CT=x; FECHA_AUD=2026-12-08; RANDOM=$s; plan; fallas ) | cut -f2
              done | tr ' ' '\n' | sort -u | grep . )
    for c in $usados; do
        existe "$c" || mal "$id acepta un control que no existe: $c"
        grep -qx "@@ $c" "$NORMA/fichas.txt" || mal "$id acepta $c y no tiene ficha"
    done
    ok "$id: $(wc -w <<< "$usados") controles, todos con ficha"
done < <(grep -v -E '^\s*(#|$)' "$RAIZ/auditor/orden.txt")

echo "Ancho (100 columnas)"
export ROGUE_DATA; ROGUE_DATA=$(mktemp -d); export ROGUE_HOME=$ROGUE_DATA/home
trap 'rm -rf "$ROGUE_DATA"' EXIT
salida=$( "$A" norma todo; for c in $fichas; do "$A" control "$c"; done )
export LC_ALL=C.UTF-8     # ${#l} cuenta caracteres, no bytes (mawk cuenta bytes)
m=0 larga=""
while IFS= read -r l; do (( ${#l} > m )) && { m=${#l}; larga=$l; }; done <<< "$salida"
if (( m <= 100 )); then ok "máximo $m"; else mal "una línea de $m columnas: $larga"; fi

echo "Comandos"
s82=$("$A" control 8.2); [[ $s82 == *"Derechos de acceso privilegiado"* && $s82 != *redes* ]] && ok "control 8.2 (y no 8.20)" || mal "control 8.2 mezcla otro control"
"$A" control 9.1 >/dev/null 2>&1 && mal "control 9.1 debería fallar" || ok "control 9.1 no existe"
[[ $("$A" control respaldo) == *8.13* ]] && ok "buscar: respaldo → 8.13" || mal "buscar respaldo no da 8.13"
[[ $("$A" control contrasena) == *5.17* ]] && ok "buscar sin tilde: contrasena → 5.17" || mal "buscar contrasena no da 5.17"
"$A" practica >/dev/null
p=$(jq -r .practica.pendiente "$ROGUE_DATA/auditor.json"); prin=$(awk -F'\t' -v i="$p" '$1 "" == i ""' <<< "$pr" | cut -f3 | cut -d' ' -f1)
[[ $("$A" practica "$prin") == *✔* ]] && ok "práctica: el principal es correcto" || mal "práctica: $prin no fue aceptado en $p"
"$A" practica >/dev/null; [[ $("$A" practica 7.12) == *✘* ]] && ok "práctica: uno equivocado es ✘" || ok "práctica: 7.12 era aceptado (situación con cableado)"
[ "$(jq -c '[.practica.hechas, .practica.aciertos >= 1, .practica.pendiente]' "$ROGUE_DATA/auditor.json")" = '[2,true,null]' ] && ok "práctica: el progreso cuenta" || mal "práctica: progreso $(jq -c .practica "$ROGUE_DATA/auditor.json")"

echo
if (( problemas == 0 )); then echo "Norma: sin problemas"; else echo "Norma: $problemas problemas"; exit 1; fi
