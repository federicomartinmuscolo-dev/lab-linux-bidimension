# Ejercicio del Gimnasio: cuentas por grupo con awk: contar (c[k]++) y sumar (t[k] += n) por clave,
# el ranking con sort, el promedio sin los datos que faltan y el máximo (total y por clave).
# De la lección awk-cuentas (42), donde se le mezclaron ++, = y +=, el orden k / t[k] y la coma por
# el punto y coma. Pedido el 2026-12-26. Spoiler: contiene la solución.

ATOMO_ID="awk-agrupar"
ATOMO_TITULO="awk 3/3: contar, sumar y promediar por grupo"
ATOMO_ACTO="gim"
ATOMO_COMANDOS="awk sort"
ATOMO_TIEMPO_BASE=540

_IPS=(10.0.0.5 10.0.0.8 192.168.1.20 172.16.0.4 203.0.113.8 198.51.100.7 45.13.22.9 185.220.101.4)

plan() {
    case $NIVEL in
        0) TAREAS=(contar sumar) ;;
        1) TAREAS=(ranking promedio) ;;
        2) TAREAS=(sumar maximo) ;;
        3) TAREAS=(ranking promedio maximo) ;;
        *) TAREAS=(ranking promedio maxpor) ;;
    esac
    NA=$(( NIVEL >= 1 ? 1 : 0 ))
    local -a ip; tomar _IPS 5 ip

    # bloqueos por origen, sin empates (el primero tiene 2 cifras: un sort sin -n lo deja abajo);
    # el quinto casi no tiene bloqueos, pero es el que MÁS conexiones hace
    local -a bl=() pe=(1 2 1 2 13) f=()
    rnd_entre 10 11; bl[0]=$R; rnd_entre 6 7; bl[1]=$R; rnd_entre 4 5; bl[2]=$R; rnd_entre 2 3; bl[3]=$R; bl[4]=1
    local i j b
    for i in 0 1 2 3 4; do
        for (( j = 0; j < bl[i]; j++ )); do rnd_entre 40 900; f+=("${ip[i]},bloqueado,$R"); done
        for (( j = 0; j < pe[i]; j++ )); do rnd_entre 1000 80000; f+=("${ip[i]},permitido,$R"); done
    done
    rnd_entre 81000 99000; elegir "${ip[@]}"; f+=("$E,permitido,$R")      # el máximo, único
    if (( NA )); then
        rnd_entre 2 4; b=$R
        for (( j = 0; j < b; j++ )); do elegir "${ip[@]}"; f+=("$E,permitido,N/A"); done
    fi
    barajar f

    TRAF="hora,origen,accion,bytes"$'\n'
    local -A cu=() su=() mx=() bq=()
    local h=0 hora o a tot=0 cnt=0 max=0 fila; MAXIMO=""
    for fila in "${f[@]}"; do
        IFS=, read -r o a b <<< "$fila"
        rnd_entre 5 25; h=$(( h + R )); printf -v hora '%02d:%02d' $(( h / 60 )) $(( h % 60 ))
        TRAF+="$hora,$o,$a,$b"$'\n'
        cu[$o]=$(( ${cu[$o]:-0} + 1 )); [ "$a" = bloqueado ] && bq[$o]=$(( ${bq[$o]:-0} + 1 ))
        [ "$b" = N/A ] && continue
        su[$o]=$(( ${su[$o]:-0} + b )); tot=$(( tot + b )); cnt=$(( cnt + 1 ))
        (( b > ${mx[$o]:-0} )) && mx[$o]=$b
        (( b > max )) && { max=$b; MAXIMO="$hora $o"; }
    done
    CONTAR=""; SUMAR=""; MAXPOR=""; RANKING=""
    for o in "${ip[@]}"; do CONTAR+="$o ${cu[$o]}"$'\n'; SUMAR+="$o ${su[$o]}"$'\n'; MAXPOR+="$o ${mx[$o]}"$'\n'; done
    for i in 0 1 2; do RANKING+="${bq[${ip[i]}]} ${ip[i]}"$'\n'; done
    PROM=$(awk -v s="$tot" -v n="$cnt" 'BEGIN { printf "%.2f", s / n }')

    MUTANTE_APLICA=1
    VARIANTE="tareas: ${TAREAS[*]} · ${#f[@]} conexiones · 5 orígenes · promedio $PROM$( (( NA )) && echo " · con N/A")"
}

generar() { printf '%s' "$TRAF" > trafico.csv; }

consigna() {
    echo "trafico.csv es el registro de un firewall, con cabecera: hora,origen,accion,bytes."
    (( NA )) && echo "Algunas conexiones no se midieron: en bytes dicen N/A. Eso no es un cero: es un dato que falta."
    echo
    local t k=1
    for t in "${TAREAS[@]}"; do
        case $t in
            contar)   echo "$k. Guardá en conexiones.txt cuántas conexiones hizo cada origen, una por línea: origen cantidad" ;;
            sumar)    echo "$k. Guardá en trafico.txt cuántos bytes movió en total cada origen, una por línea: origen total" ;;
            ranking)  echo "$k. Guardá en top.txt los 3 orígenes con más conexiones BLOQUEADAS, del que más tiene al que menos:"
                      echo "   cantidad origen" ;;
            promedio) echo "$k. Escribí en promedio.txt solo el promedio de bytes por conexión, con 2 decimales (ej.: 1234.50)."
                      echo "   Las que no se midieron no cuentan." ;;
            maximo)   echo "$k. Escribí en mayor.txt la hora y el origen de la conexión que movió más bytes: hora origen" ;;
            maxpor)   echo "$k. Guardá en maximos.txt la conexión más grande de CADA origen, una por línea: origen bytes" ;;
        esac
        k=$(( k + 1 ))
    done
    { tiene contar || tiene sumar || tiene maxpor; } && { echo; echo "Las listas 'por origen' pueden ir en cualquier orden."; }
    return 0
}

_esp() { sed -E 's/^[[:space:]]+//; s/[[:space:]]+/ /g; s/ $//' "$1" 2>/dev/null; }
_check_grupo() {   # descripción archivo esperado
    if [ ! -f "$2" ]; then fail "$1" "existe el archivo $2" "no existe"; return; fi
    check_conjunto_txt "$1" "$(_esp "$2")" "$3"
}

verificar() {
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            contar)   inciso "conexiones.txt"; _check_grupo "conexiones.txt tiene la cantidad de cada origen" conexiones.txt "$CONTAR" ;;
            sumar)    inciso "trafico.txt"; _check_grupo "trafico.txt tiene el total de bytes de cada origen" trafico.txt "$SUMAR" ;;
            maxpor)   inciso "maximos.txt"; _check_grupo "maximos.txt tiene la más grande de cada origen" maximos.txt "$MAXPOR" ;;
            promedio) inciso "promedio.txt"; check_numero "promedio.txt tiene el promedio con 2 decimales" promedio.txt "$PROM" ;;
            maximo)   inciso "mayor.txt"; check_contenido "mayor.txt tiene la hora y el origen de la más grande" mayor.txt "$MAXIMO"$'\n' ;;
            ranking)  inciso "top.txt"
                      if [ ! -f top.txt ]; then fail "top.txt tiene los 3 con más bloqueos, en orden" "existe el archivo top.txt" "no existe"; continue; fi
                      if [ "$(_esp top.txt)" = "${RANKING%$'\n'}" ]; then pass "top.txt tiene los 3 con más bloqueos, en orden"
                      else fail "top.txt tiene los 3 con más bloqueos, en orden" "3 líneas: cantidad origen, de mayor a menor" \
                                "$(grep -c '' top.txt) línea(s); la primera: $(_esp top.txt | head -n 1)"; fi ;;
        esac
    done
}

_resolver_impl() {
    local roto=$1 t
    for t in "${TAREAS[@]}"; do
        if [ "$t" = "$roto" ]; then
            case $t.$(( SEMILLA % 2 )) in      # los errores típicos; la semilla elige cuál
                contar.0)   awk -F, '{ c[$2]++ } END { for (k in c) print k, c[k] }' trafico.csv > conexiones.txt ;;             # con la cabecera
                contar.1)   awk -F, 'NR > 1 { c[$2]++ } END { for (k in c) print c[k], k }' trafico.csv > conexiones.txt ;;      # al revés
                sumar.0)    awk -F, 'NR > 1 { t[$2]++ } END { for (k in t) print k, t[k] }' trafico.csv > trafico.txt ;;         # contó
                sumar.1)    awk -F, 'NR > 1 { t[$2] = $4 } END { for (k in t) print k, t[k] }' trafico.csv > trafico.txt ;;      # el último
                ranking.0)  awk -F, 'NR > 1 { c[$2]++ } END { for (k in c) print c[k], k }' trafico.csv | sort -rn | head -n 3 > top.txt ;;   # todas
                ranking.1)  awk -F, '$3 == "bloqueado" { c[$2]++ } END { for (k in c) print c[k], k }' trafico.csv | sort -r | head -n 3 > top.txt ;;  # sin -n
                promedio.*) awk -F, 'NR > 1 { s += $4; n++ } END { printf "%.2f\n", s / n }' trafico.csv > promedio.txt ;;       # contó los N/A
                *)          : ;;
            esac
            continue
        fi
        case $t in
            contar)   awk -F, 'NR > 1 { c[$2]++ } END { for (k in c) print k, c[k] }' trafico.csv > conexiones.txt ;;
            sumar)    awk -F, 'NR > 1 { t[$2] += $4 } END { for (k in t) print k, t[k] }' trafico.csv > trafico.txt ;;
            ranking)  awk -F, '$3 == "bloqueado" { c[$2]++ } END { for (k in c) print c[k], k }' trafico.csv | sort -rn | head -n 3 > top.txt ;;
            promedio) awk -F, 'NR > 1 && $4 != "N/A" { s += $4; n++ } END { printf "%.2f\n", s / n }' trafico.csv > promedio.txt ;;
            maximo)   awk -F, 'NR > 1 && $4+0 > max { max = $4+0; d = $1 " " $2 } END { print d }' trafico.csv > mayor.txt ;;
            maxpor)   awk -F, 'NR > 1 && $4+0 > m[$2] { m[$2] = $4+0 } END { for (k in m) print k, m[k] }' trafico.csv > maximos.txt ;;
        esac
    done
    return 0
}
resolver() { _resolver_impl ""; }
mutante() { _resolver_impl "${TAREAS[0]}"; }

pista1() {
    echo "Son siempre dos momentos: en CADA línea anotás algo en una cajita; al FINAL mostrás las cajitas."
    { tiene contar || tiene sumar || tiene ranking || tiene maxpor; } && echo "¿Cuál es el NOMBRE de la cajita? (por qué columna querés agrupar)"
    { tiene contar || tiene sumar; } && echo "¿Querés que la cajita sume 1 por línea, o que sume lo que dice una columna? Son dos operaciones distintas."
    tiene ranking && echo "¿Todas las líneas cuentan? ¿Y qué tiene que ir primero en cada renglón para que el orden sea por cantidad?"
    tiene promedio && echo "Un promedio necesita dos cajitas: ¿cuáles? ¿En qué líneas tienen que moverse, y en cuáles no?"
    tiene maximo && echo "'El mejor hasta ahora': si esta línea supera al que tenías guardado, ¿qué DOS cosas guardás?"
    tiene maxpor && echo "Es el 'mejor hasta ahora', pero con una cajita por origen en lugar de una sola."
    return 0
}

pista2() {
    echo "Dónde leer, en 'man awk':"
    echo "  /^ *Arrays       las cajitas con nombre (el índice puede ser un texto)"
    echo "  /for (var in     recorrerlas al final"
    tiene promedio && echo "  /printf          el formato (%.2f)"
    tiene ranking && echo "  man sort  →  /-n  y  /-r"
    echo "  y la parte 3 de la serie: aula empezar awk-cuentas (el machete está en la teoría 4)."
    return 0
}

pista3() {
    echo "Del manual (man awk):"
    echo
    man_extracto awk '^ {3}Arrays$' '^ {7}If the expression' 8
    echo
    echo "  La forma:  awk -F, 'CONDICIÓN { caja[\$_] ___ } END { for (k in caja) print k, caja[k] }' archivo"
    echo "  caja[\$_]++   cuenta líneas · caja[\$_] += \$_   suma una columna · dos acciones se separan con ;"
    tiene ranking && echo "  Para ordenar por cantidad: la cantidad PRIMERO en el print, y después | sort con número y al revés."
    tiene promedio && echo "  printf \"%.2f\\n\", a / b      (la coma va después de las comillas; el \\n, adentro)"
    { tiene maximo || tiene maxpor; } && echo "  CONDICIÓN: \$_+0 > lo_guardado   ACCIÓN: { lo_guardado = \$_+0; … }"
    return 0
}

solucion() {
    echo "Una solución (hay otras):"
    echo
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            contar)   echo "  awk -F, 'NR > 1 { c[\$2]++ } END { for (k in c) print k, c[k] }' trafico.csv > conexiones.txt"
                      echo "      # c[\$2]++  suma 1 a la cajita de ese origen" ;;
            sumar)    echo "  awk -F, 'NR > 1 { t[\$2] += \$4 } END { for (k in t) print k, t[k] }' trafico.csv > trafico.txt"
                      echo "      # += acumula; con un solo = quedaría el último valor, y con ++ la cantidad de líneas" ;;
            ranking)  echo "  awk -F, '\$3 == \"bloqueado\" { c[\$2]++ } END { for (k in c) print c[k], k }' trafico.csv | sort -rn | head -n 3 > top.txt"
                      echo "      # la condición elige las bloqueadas; la cantidad primero, para que sort -rn ordene por ella" ;;
            promedio) echo "  awk -F, 'NR > 1 && \$4 != \"N/A\" { s += \$4; n++ } END { printf \"%.2f\\n\", s / n }' trafico.csv > promedio.txt"
                      echo "      # si contás los N/A (o dividís por NR), el promedio da más bajo, sin ningún error" ;;
            maximo)   echo "  awk -F, 'NR > 1 && \$4+0 > max { max = \$4+0; h = \$1; o = \$2 } END { print h, o }' trafico.csv > mayor.txt"
                      echo "      # guardás el mejor hasta ahora y sus datos; sin el +0, N/A gana como texto" ;;
            maxpor)   echo "  awk -F, 'NR > 1 && \$4+0 > m[\$2] { m[\$2] = \$4+0 } END { for (k in m) print k, m[k] }' trafico.csv > maximos.txt"
                      echo "      # el mismo 'mejor hasta ahora', con una cajita por origen" ;;
        esac
    done
}

despues() {
    cat <<EOF
- La receta: awk -F, 'CONDICIÓN { caja[\$CLAVE] … } END { for (k in caja) print k, caja[k] }'. Cambiá la
  clave, la operación o la condición, y cambia la pregunta. El resto queda igual.
- ++ cuenta líneas · += \$4 suma la columna · = pisa: te queda el último valor.
- Dos acciones en la misma línea van con ; (no con coma):  { s += \$4; n++ }
- k es el nombre de la cajita y c[k] lo que tiene adentro. Para un ranking, primero la cantidad.
- for (k in c) no garantiza el orden: si importa, | sort.
- Un dato que falta no es un cero: para sumar da igual, para promediar no.
- En un SOC es LA pregunta de todos los días: qué IP tiene más bloqueos, quién movió más bytes (¿exfiltración?).
Para explorar: man awk → /printf (columnas alineadas: printf "%-16s %8d\\n", k, t[k])
  y /length: length(c) es cuántas claves hay.
Variante: $VARIANTE
EOF
}

preguntas() {
    cat <<'EOF'
¿Qué queda en t[$2] si escribís t[$2] = $4 en vez de t[$2] += $4?
¿Por qué el ranking imprime c[k], k y no k, c[k]?
¿Por qué s / NR da un promedio más bajo que el real?
Una IP con pocos bloqueos y muchísimos bytes permitidos: ¿qué te haría pensar?
EOF
}
