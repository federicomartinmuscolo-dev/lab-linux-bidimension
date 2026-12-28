#!/usr/bin/env bash
# gimnasio.sh — control de calidad del Gimnasio (no lo necesitás para practicar).
#   1) autojuego sobre gimnasio/ejercicios: cada ejercicio, niveles 0–5, varias semillas
#      (la sala nueva falla, la referencia pasa, el mutante falla, las pistas traen el manual)
#   2) el motor bin/gim de punta a punta, en carpetas temporales: empezar, check, pista,
#      solución, siguiente, dm, historial, lista y los errores de uso
# Uso: bash pruebas/gimnasio.sh [ejercicio] [semillas]
set -uo pipefail
RAIZ=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
mal=0
reportar() { echo "  ✘ $*"; mal=$(( mal + 1 )); }

echo "════ 1. Los ejercicios"
ROGUE_ATOMOS=$RAIZ/gimnasio/ejercicios bash "$RAIZ/pruebas/autojuego.sh" "${1:-}" "${2:-4}" || mal=$(( mal + 1 ))

echo
echo "════ 2. El motor (bin/gim)"
TMP=$(mktemp -d /tmp/gim-qa.XXXXXX)
trap 'chmod -R u+rwX "$TMP" 2>/dev/null; rm -rf "$TMP"' EXIT
export GIM_SALA=$TMP/sala ROGUE_DATA=$TMP/datos ROGUE_HOME=$TMP/home
G() { bash "$RAIZ/bin/gim" "$@" 2>&1; }
J() { jq -r "$1" "$ROGUE_DATA/gimnasio.json"; }
# resolver la sala actual con la referencia del ejercicio (solo en pruebas)
resolver_sala() {
    ( source "$RAIZ/bin/gim"
      en_atomo "$(sala_campo ej)" "$(sala_campo nivel)" "$(sala_campo semilla)" resolver ) >/dev/null 2>&1
}

out=$(G empezar); [[ $out == *"decime qué ejercicios"* ]] || reportar "empezar sin ejercicios no pide cuáles"
out=$(G empezar noexiste); [[ $out == *"no existe el ejercicio"* ]] || reportar "empezar con un ejercicio inexistente no avisa"
out=$(G empezar grep-lista -r 0); [[ $out == *"de 1 a 10"* ]] || reportar "rondas inválidas no avisan"
out=$(G check); [[ $out == *"no hay un ejercicio abierto"* ]] || reportar "check sin rutina no avisa"

out=$(G empezar grep-lista sha-iguales -r 2)
[[ $out == *"= 4 salas"* ]] || reportar "la rutina no tiene 4 salas: $(head -n 1 <<< "$out")"
[ "$(J '[.rutina.cola[].nivel] | join(",")')" = "0,0,1,1" ] || reportar "los niveles por ronda no son 0,0,1,1"
[ -e "$ROGUE_HOME/gim-activo" ] || reportar "no marcó la rutina activa para el registro de comandos"
[ -n "$(ls -A "$GIM_SALA")" ] || reportar "la sala quedó vacía"
[[ $out == *"Cuando termines: gim check"* ]] || reportar "no mostró la consigna"

G check >/dev/null; [ $? -eq 1 ] || reportar "check de una sala recién generada no falla"
out=$(G siguiente); [[ $out == *"sigue abierto"* ]] || reportar "siguiente con la sala abierta no avisa"
out=$(G dm); [[ $out == *"DESPUÉS"* ]] || reportar "dm con la sala abierta no se niega"
out=$(G pista 2); [[ $out == *"Pista 2/3"* ]] || reportar "pista 2 no responde"
huella() { ( cd "$GIM_SALA" && find . -type f -exec sha256sum {} + | sort ); }
antes=$(huella)
find "$GIM_SALA" -mindepth 1 -maxdepth 1 -print -quit | xargs -r rm -rf; : > "$GIM_SALA/basura.txt"
[ "$(huella)" != "$antes" ] || reportar "la prueba no llegó a romper la sala"
out=$(G reiniciar); [[ $out == *"Sala reiniciada"* ]] || reportar "reiniciar no responde: $out"
[ "$(huella)" = "$antes" ] || reportar "reiniciar no dejó la sala igual que al empezar"
[ "$(J '.rutina.sala.reinicios')" = 1 ] || reportar "reiniciar no quedó anotado en la sala"
[ "$(J '.rutina.sala.pista')" = 2 ] || reportar "reiniciar borró la pista pedida"
resolver_sala
out=$(G check); [ $? -eq 0 ] || reportar "check después de resolver no pasa: $out"
[ "$(J '.salas[-1].resultado')" = pista2 ] || reportar "no anotó la pista 2 (anotó $(J '.salas[-1].resultado'))"
[ "$(J '.salas[-1].reinicios')" = 1 ] || reportar "el historial no guardó el reinicio"
out=$(G dm); [[ $out == *"Preguntas"* ]] || reportar "dm no da el después"

G siguiente >/dev/null
resolver_sala
G check >/dev/null || reportar "segunda sala: check no pasa"
[ "$(J '.salas[-1].resultado')" = limpio ] || reportar "segunda sala: no quedó limpia"

G siguiente >/dev/null
out=$(G solucion); [[ $out == *"Una solución"* ]] || reportar "solucion no muestra la solución"
[ "$(J '.salas[-1].resultado')" = solucion ] || reportar "solucion no quedó anotada"

G siguiente >/dev/null
resolver_sala; G check >/dev/null || reportar "cuarta sala: check no pasa"
out=$(G siguiente); [[ $out == *"Rutina completa"* ]] || reportar "no cerró la rutina"
[[ $out == *"Limpios: 2/4"* ]] || reportar "el resumen no da 2/4 limpios: $(grep Limpios <<< "$out")"
[ -e "$ROGUE_HOME/gim-activo" ] && reportar "la marca de rutina activa quedó puesta"
[ "$(J '.salas | length')" = 4 ] || reportar "no quedaron 4 salas en el historial"
out=$(G lista); [[ $out == *"grep-lista"*"2 salas"* ]] || reportar "lista no cuenta las salas"
out=$(G); [[ $out == *"gim empezar"* ]] || reportar "gim sin argumentos (sin rutina) no muestra la ayuda"
out=$(G salir); [[ $out == *"no hay una rutina"* ]] || reportar "salir sin rutina no avisa"
out=$(G reiniciar); [[ $out == *"no hay un ejercicio abierto"* ]] || reportar "reiniciar sin rutina no avisa"
[ -e "$TMP/datos/estado.json" ] && reportar "el gimnasio creó estado.json (el repaso de los Desafíos)"

# los temas de los Desafíos: cerrados sin la lección, abiertos con ella, y el repaso solo se lee
out=$(G empezar enlaces -r 1); [[ $out == *"todavía está cerrado"*"enlaces-simbolicos"* ]] || reportar "un tema sin lección aprobada no avisa: $out"
out=$(G lista); [[ $out == *"Temas del Aula"* ]] && reportar "lista muestra temas del Aula sin lecciones aprobadas"
printf '%s' '{"lecciones":{"enlaces-simbolicos":{"estado":"aprobada","desbloquea":"enlaces"},"cmp":{"estado":"aprobada","desbloquea":"diff-parche"},"diff":{"estado":"aprobada","desbloquea":""},"tar-extraer":{"estado":"abierta","desbloquea":"tar-empaquetar"}}}' > "$ROGUE_DATA/aula.json"
VIEJA=$(date -d '-20 days' +%F); HOY=$(TZ=America/Argentina/Buenos_Aires date +%F)
printf '{"atomos":{"enlaces":{"nivel":4,"ultimo":"%s"},"diff-parche":{"nivel":4,"ultimo":"%s"}}}' "$VIEJA" "$HOY" > "$ROGUE_DATA/estado.json"
kata_antes=$(sha256sum < "$ROGUE_DATA/estado.json")
out=$(G lista); [[ $out == *"Temas del Aula"*"enlaces "*"última vez: hace "*"diff-parche"* ]] || reportar "lista no muestra los temas aprobados con su última vez"
[[ $out == *tar-empaquetar* ]] && reportar "lista muestra un tema con la lección sin aprobar"
out=$(G empezar tar-empaquetar); [[ $out == *"todavía está cerrado"* ]] || reportar "se abrió un tema con la lección a medias"
out=$(G empezar enlaces -r 1); [[ $out == *"= 1 salas"* ]] || reportar "un tema aprobado no arranca: $out"
G check >/dev/null; [ $? -eq 1 ] || reportar "tema de los Desafíos: check de la sala nueva no falla"
resolver_sala; G check >/dev/null || reportar "tema de los Desafíos: check no pasa con la referencia"
[ "$(J '.salas[-1].ej')" = enlaces ] || reportar "la sala de un tema no quedó en el historial"
G siguiente >/dev/null
# repaso: lo nunca hecho y lo más viejo primero; diff-parche y enlaces (hechos hoy) quedan al final
out=$(G repaso 4); [[ $out == *"= 4 salas"* ]] || reportar "repaso 4 no arma 4 salas: $out"
[ "$(J '[.rutina.cola[].ej] | unique | length')" = 4 ] || reportar "repaso repite temas"
[ "$(J '[.rutina.cola[].nivel] | unique | join(",")')" = 2 ] || reportar "repaso no usa el nivel 2"
[ "$(J '[.rutina.cola[].ej | select(. == "enlaces" or . == "diff-parche" or . == "grep-lista")] | length')" = 0 ] || reportar "repaso eligió algo hecho hoy habiendo temas nunca hechos"
out=$(G repaso 1 -n 4); [ "$(J '.rutina.cola[0].nivel')" = 4 ] || reportar "repaso -n no cambia el nivel"
out=$(G repaso 0); [[ $out == *"uso: gim repaso"* ]] || reportar "repaso 0 no avisa"
out=$(G repaso hola); [[ $out == *"uso: gim repaso"* ]] || reportar "repaso con texto no avisa"
[ "$(sha256sum < "$ROGUE_DATA/estado.json")" = "$kata_antes" ] || reportar "el gimnasio modificó estado.json (el repaso de los Desafíos)"
G salir >/dev/null
# todo tema propio tiene un nombre distinto de los átomos (si no, taparía al del Desafío)
for f in "$RAIZ"/gimnasio/ejercicios/*.sh; do [ -e "$RAIZ/desafios/atomos/${f##*/}" ] && reportar "nombre repetido con un átomo: ${f##*/}"; done

echo
if [ "$mal" -eq 0 ]; then echo "Gimnasio: sin problemas"; else echo "Gimnasio: $mal problema(s)"; fi
[ "$mal" -eq 0 ]
