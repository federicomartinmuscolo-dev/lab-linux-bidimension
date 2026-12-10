# Ejercicio del Gimnasio: el ranking (cut | sort | uniq -c | sort -rn | head) y sus vecinos:
# uniq -d, uniq -u y contar distintos. De las lecciones sort, uniq y cut.
# Pedido el 2026-12-10 ("sumar las nuevas aulas al gim"). Spoiler: contiene la solución.

ATOMO_ID="ranking"
ATOMO_TITULO="el ranking: quién aparece más (sort, uniq -c, sort -rn)"
ATOMO_ACTO="gim"
ATOMO_COMANDOS="cut sort uniq head tail"
ATOMO_TIEMPO_BASE=420

# ninguno es el primero del abecedario: ese lugar es de _U_PRIMERO, que siempre es el que MENOS aparece.
# Así, un ranking sin el segundo sort (que queda en orden alfabético) nunca sale bien por casualidad.
_U_PRIMERO=(adrian agustina alma)
_USUARIOS=(beto carla dani elena fabio gina hugo ines marta pedro sofia)
_IP_PRIMERA=10.0.0.2
_IPS=(172.16.0.4 172.16.3.21 192.168.1.50 192.168.1.77 192.168.4.9 203.0.113.8 203.0.113.45 198.51.100.23 198.51.100.6)

plan() {
    case $NIVEL in
        0) TAREAS=(top) ;;
        1) TAREAS=(top unicas) ;;
        2) TAREAS=(fallos repetidas) ;;
        *) TAREAS=(fallos unicas cuantos) ;;
    esac

    # IP y resultado: tres IPs con muchos fallos (sin empates), una con muchos ok y pocos fallos
    # (la trampa de no filtrar), la primera del abecedario con uno, y tres que aparecen una sola vez
    local -a ips=("${_IPS[@]}") pares=() us=()
    barajar ips
    local i a b c
    rnd_entre 7 9; a=$R; rnd_entre 5 6; b=$R; rnd_entre 3 4; c=$R
    for (( i = 0; i < a; i++ )); do pares+=("${ips[0]},fallo"); done
    for (( i = 0; i < b; i++ )); do pares+=("${ips[1]},fallo"); done
    for (( i = 0; i < c; i++ )); do pares+=("${ips[2]},fallo"); done
    for (( i = 0; i < 10; i++ )); do pares+=("${ips[3]},ok"); done
    pares+=("${ips[3]},fallo" "${ips[3]},fallo" "$_IP_PRIMERA,fallo" "$_IP_PRIMERA,ok")
    pares+=("${ips[4]},ok" "${ips[5]},ok" "${ips[6]},fallo")
    barajar pares
    local n=${#pares[@]}

    # usuarios: 6, con cantidades distintas entre sí
    local -a nom=("${_USUARIOS[@]}"); barajar nom
    elegir "${_U_PRIMERO[@]}"; local ultimo=$E
    (( NIVEL >= 3 )) && nom[1]=qa-fallos      # señuelo: su nombre contiene "fallo"
    local -a cant=($(( n - 19 )) 8 5 3 2)
    for i in 0 1 2 3 4; do for (( a = 0; a < cant[i]; a++ )); do us+=("${nom[i]}"); done; done
    us+=("$ultimo")
    barajar us
    # y qa-fallos se lleva al menos 5 ingresos ok de la IP más activa: sin anclar la búsqueda, esa IP entra al podio
    if (( NIVEL >= 3 )); then
        local j=0 k=0 par="${ips[3]},ok"
        for (( i = 0; i < n && k < 5; i++ )); do
            [ "${pares[i]}" = "$par" ] || continue
            k=$(( k + 1 )); [ "${us[i]}" = qa-fallos ] && continue
            for (( j = 0; j < n; j++ )); do [ "${us[j]}" = qa-fallos ] && [ "${pares[j]}" != "$par" ] && break; done
            (( j < n )) && { us[j]=${us[i]}; us[i]=qa-fallos; }
        done
    fi

    CAB="fecha,usuario,ip,resultado"
    ACCESOS="$CAB"$'\n'
    local min=0 hh mm
    for (( i = 0; i < n; i++ )); do
        rnd_entre 3 24; min=$(( min + R ))
        printf -v hh %02d $(( 7 + min / 60 )); printf -v mm %02d $(( min % 60 ))
        ACCESOS+="2026-12-09 $hh:$mm,${us[i]},${pares[i]}"$'\n'
    done

    TOP="${cant[0]} ${nom[0]}|${cant[1]} ${nom[1]}|${cant[2]} ${nom[2]}"
    FALLOS=$(_filas | grep ',fallo$' | cut -d, -f3 | LC_ALL=C sort | uniq -c | LC_ALL=C sort -k1,1nr | head -n 3 | _una_linea)
    UNICAS=$(_filas | cut -d, -f3 | LC_ALL=C sort | uniq -u)
    REPETIDAS=$(_filas | cut -d, -f3 | LC_ALL=C sort | uniq -d)
    CUANTOS=$(_filas | cut -d, -f2 | LC_ALL=C sort -u | grep -c .)
    MUTANTE_APLICA=1
    VARIANTE="tareas: ${TAREAS[*]} · $n accesos, $CUANTOS usuarios$( (( NIVEL >= 3 )) && echo ' · con el usuario señuelo qa-fallos')"
}
_filas() { printf '%s' "$ACCESOS" | tail -n +2; }
# "   9 ana" por línea → "9 ana|…" (acepta los espacios que deja uniq -c)
_una_linea() { sed -E 's/^[[:space:]]+//; s/[[:space:]]+/ /g; s/ $//' | grep -v '^$' | paste -sd'|'; }

generar() { printf '%s' "$ACCESOS" > accesos.csv; }

consigna() {
    echo "En la sala está accesos.csv: los ingresos de un día al servidor, uno por línea, con cabecera:"
    echo "$CAB. El resultado es ok o fallo. No lo modifiques."
    echo
    local t k=1
    for t in "${TAREAS[@]}"; do
        case $t in
            top)       echo "$k. Guardá en top.txt los 3 usuarios con MÁS ingresos, de mayor a menor: cada línea con la"
                       echo "   cantidad y el usuario (por ejemplo: 12 ana)." ;;
            fallos)    echo "$k. Guardá en fallos.txt las 3 IPs con MÁS ingresos FALLIDOS, de mayor a menor: cada línea con"
                       echo "   la cantidad de fallos y la IP (por ejemplo: 12 10.1.1.1)." ;;
            unicas)    echo "$k. Guardá en una-vez.txt las IPs que aparecen UNA SOLA vez en todo el archivo, una por línea." ;;
            repetidas) echo "$k. Guardá en repetidas.txt las IPs que aparecen MÁS DE UNA vez (cada una, una sola vez)." ;;
            cuantos)   echo "$k. Escribí en cuantos.txt cuántos usuarios DISTINTOS ingresaron: solo el número." ;;
        esac
        k=$(( k + 1 ))
    done
}

_check_rank() {
    if [ ! -f "$2" ]; then fail "$1" "existe el archivo $2" "no existe"; return; fi
    local enc; enc=$(_una_linea < "$2")
    if [ "$enc" = "$3" ]; then pass "$1"; return; fi
    # sin regalar el podio: la cantidad de líneas y la primera, como la dejó el operador
    fail "$1" "3 líneas, de mayor a menor (la primera con ${3%% *})" "$(grep -c . "$2") líneas: $(cut -c1-90 <<< "${enc//|/ · }")"
}
_check_lista() {
    check_conjunto "$1" "$2" "$3"
    [ -f "$2" ] && check_eq "$2 no repite" 0 "$(LC_ALL=C sort "$2" | uniq -d | grep -c .)"
    return 0
}

verificar() {
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            top)       inciso "top.txt"; _check_rank "top.txt tiene los 3 usuarios con más ingresos" top.txt "$TOP" ;;
            fallos)    inciso "fallos.txt"; _check_rank "fallos.txt tiene las 3 IPs con más fallos" fallos.txt "$FALLOS" ;;
            unicas)    inciso "una-vez.txt"; _check_lista "una-vez.txt tiene las IPs que aparecen una vez" una-vez.txt "$UNICAS" ;;
            repetidas) inciso "repetidas.txt"; _check_lista "repetidas.txt tiene las IPs repetidas" repetidas.txt "$REPETIDAS" ;;
            cuantos)   inciso "cuantos.txt"; check_numero "cuantos.txt tiene la cantidad de usuarios distintos" cuantos.txt "$CUANTOS" ;;
        esac
    done
    inciso "originales"
    check_eq "accesos.csv sigue intacto" si "$([ "$(cat accesos.csv 2>/dev/null; printf x)" = "${ACCESOS}x" ] && echo si || echo no)"
}

# el ranking de lo que llega por la entrada; con un argumento, uno de los errores típicos
_rank() {
    case ${1:-} in
        0) sort | uniq -c | head -n 3 ;;                  # sin el segundo sort: orden alfabético
        1) uniq -c | sort -rn | head -n 3 ;;              # sin el primero: cuenta rachas
        2) sort | uniq -c | sort -n | head -n 3 ;;        # de menor a mayor
        *) sort | uniq -c | sort -rn | head -n 3 ;;
    esac
}

_resolver_impl() {
    local roto=$1 t e
    for t in "${TAREAS[@]}"; do
        e=""; [ "$roto" = "$t" ] && e=$(( SEMILLA % 3 ))
        case $t in
            top)       tail -n +2 accesos.csv | cut -d, -f2 | _rank "$e" > top.txt ;;
            fallos)    grep ',fallo$' accesos.csv | cut -d, -f3 | _rank "$e" > fallos.txt ;;
            unicas)    tail -n +2 accesos.csv | cut -d, -f3 | sort | uniq -u > una-vez.txt ;;
            repetidas) tail -n +2 accesos.csv | cut -d, -f3 | sort | uniq -d > repetidas.txt ;;
            cuantos)   tail -n +2 accesos.csv | cut -d, -f2 | sort -u | wc -l > cuantos.txt ;;
        esac
    done
    return 0
}
resolver() { _resolver_impl ""; }
mutante() { _resolver_impl "${TAREAS[0]}"; }

pista1() {
    echo "Armalo de a una estación, mirando la salida antes de agregar la siguiente."
    echo "¿Con qué columna te querés quedar? ¿La cabecera molesta?"
    echo "uniq solo compara con la línea de ARRIBA: ¿qué tiene que pasar antes para que cuente bien?"
    { tiene top || tiene fallos; } && echo "Y después de contar, ¿en qué orden quedaron las líneas: por cantidad o por nombre?"
    tiene fallos && echo "Para los fallos: ¿en qué momento conviene descartar las líneas que no son un fallo? ¿Cómo te asegurás de que 'fallo' sea el RESULTADO?"
    tiene unicas && echo "'Las que aparecen una vez' no es lo mismo que 'cada una, una vez'."
    return 0
}

pista2() {
    echo "Dónde leer:"
    echo "  man uniq  →  /-c   /-d   /-u"
    echo "  man sort  →  /-n   /-r   /-u"
    echo "  man cut   →  /-d   /-f        man tail  →  /-n   (+N = desde la línea N)"
    tiene fallos && echo "  man grep  →  la sección Anchoring (el principio y el final de la línea)"
    return 0
}

pista3() {
    echo "Del manual:"
    echo
    echo "── man uniq (compara líneas ADYACENTES: una al lado de la otra)"
    man_opcion uniq -c 3; man_opcion uniq -d 3; man_opcion uniq -u 3
    echo "── man sort"
    man_opcion sort -n 3; man_opcion sort -r 3
    return 0
}

solucion() {
    echo "Una solución (hay otras):"
    echo
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            top)       echo "  tail -n +2 accesos.csv | cut -d, -f2 | sort | uniq -c | sort -rn | head -n 3 > top.txt" ;;
            fallos)    echo "  grep ',fallo\$' accesos.csv | cut -d, -f3 | sort | uniq -c | sort -rn | head -n 3 > fallos.txt"
                       echo "      # ',fallo\$' = la última columna; la cabecera ya no pasa" ;;
            unicas)    echo "  tail -n +2 accesos.csv | cut -d, -f3 | sort | uniq -u > una-vez.txt" ;;
            repetidas) echo "  tail -n +2 accesos.csv | cut -d, -f3 | sort | uniq -d > repetidas.txt" ;;
            cuantos)   echo "  tail -n +2 accesos.csv | cut -d, -f2 | sort -u | wc -l > cuantos.txt" ;;
        esac
    done
    echo
    echo "La trampa: son DOS sort con trabajos distintos. El primero junta los iguales para que uniq -c"
    echo "cuente bien; el segundo (-rn) ordena por la cantidad. Sin el segundo quedan por nombre, y head -n 3"
    echo "te da los tres primeros del abecedario, sin ningún error."
}

despues() {
    cat <<EOF
- El ranking: columna | sort | uniq -c | sort -rn | head -n N. Cambiás la columna y cambia la pregunta.
- Primer sort: junta los iguales (uniq solo ve a la línea de arriba). Segundo sort: ordena por la cantidad.
- -r da vuelta el orden y -n compara como número. En el PRIMER sort no hacen falta: ahí solo importa juntar.
- uniq (una copia de cada una) · -c cuenta · -d las repetidas · -u las que aparecen una sola vez.
- Filtrar va ANTES de contar: grep ',fallo\$' | … En auditoría, muchos fallos desde una IP es fuerza bruta.
- grep ',fallo\$' ancla a la última columna; 'fallo' a secas levanta también a un usuario como qa-fallos.
Para explorar: man uniq → /-i (ignorar mayúsculas) y /-D (todas las copias, no una sola).
Variante: $VARIANTE
EOF
}

preguntas() {
    cat <<'EOF'
¿Qué trabajo hace cada uno de los dos sort del ranking? ¿Qué sale mal si sacás el segundo?
¿Qué cuenta uniq -c si la entrada no está ordenada?
¿Qué diferencia hay entre 'uniq -u' y 'sort -u'?
¿Por qué el grep de los fallos va antes del uniq -c y no después?
EOF
}
