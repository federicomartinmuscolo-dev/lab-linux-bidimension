# Ejercicio del Gimnasio: ordenar por columnas: -t, -kN,N, -n, -r, dos claves y ordenar en el
# mismo archivo. De las lecciones sort y sort-columnas.
# Pedido el 2026-12-10 ("sumar las nuevas aulas al gim"). Spoiler: contiene la solución.

ATOMO_ID="sort-claves"
ATOMO_TITULO="sort por columnas: -t, -k2,2, número contra texto y dos claves"
ATOMO_ACTO="gim"
ATOMO_COMANDOS="sort tail head cut"
ATOMO_TIEMPO_BASE=420

_AREAS=(compras finanzas legales rrhh sistemas ventas)
_RIESGOS=(clave-debil copia-vencida equipo-perdido fuga-datos permiso-de-mas phishing proveedor-sin-contrato virus)

plan() {
    case $NIVEL in
        0) TAREAS=(numero) ;;
        1) TAREAS=(dos primeros) ;;
        2) TAREAS=(dos fecha mismo) ;;
        *) TAREAS=(dos primeros uid mismo) ;;
    esac

    # puntajes sin empates y de 1, 2 y 3 cifras: como texto, 9 le gana a 100
    local -a p1=(2 3 4 5 6 7 8 9) p2=(12 18 25 31 44 57 63 76 85 91) p3=(104 118 125 150 162 180 205 240)
    barajar p1; barajar p2; barajar p3
    local -a areas; tomar _AREAS 3 areas
    local -a rs=("${_RIESGOS[@]}"); barajar rs
    local -a dias=(); local d; for (( d = 1; d <= 28; d++ )); do dias+=("$d"); done; barajar dias
    local -a filas=() ids=(); local i area riesgo pts mes
    for (( i = 1; i <= 30; i++ )); do ids+=("$i"); done; barajar ids
    for (( i = 0; i < 12; i++ )); do
        area=${areas[i % 3]}; riesgo=${rs[i % ${#rs[@]}]}
        case $(( i % 4 )) in 0) pts=${p1[i / 4]} ;; 1|3) pts=${p2[i / 2]} ;; 2) pts=${p3[i / 4]} ;; esac
        # la trampa de -k2 (sin ,2): en la primera área, el riesgo va de la a a la z con puntaje creciente
        (( i == 0 )) && riesgo=acceso-viejo
        (( i == 6 )) && { area=${areas[0]}; riesgo=zona-sin-llave; }
        rnd_entre 1 11; printf -v mes %02d "$R"
        printf -v d %02d "${dias[i]}"
        filas+=("R$(printf %02d "${ids[i]}"),$area,$riesgo,$pts,2026-$mes-$d")
    done
    barajar filas
    CAB="id,area,riesgo,puntaje,revision"
    RIESGOS="$CAB"$'\n'"$(printf '%s\n' "${filas[@]}")"$'\n'

    # cuentas en formato passwd, con UID de distinta cantidad de cifras
    local -a us=(root:0 daemon:1 www-data:33 sshd:104 nobody:65534 ana:1000 beto:1001 carla:1012)
    barajar us
    [ "${us[0]}" = root:0 ] && { us[0]=${us[7]}; us[7]=root:0; }
    CUENTAS=""; local u
    for u in "${us[@]}"; do CUENTAS+="${u%:*}:x:${u#*:}:${u#*:}::/home/${u%:*}:/bin/bash"$'\n'; done

    # plazos: desordenados, con 1, 2 y 3 cifras
    local -a pl=(7 30 90 15 180 365 60 5); barajar pl
    (( pl[0] < pl[7] )) && { d=${pl[0]}; pl[0]=${pl[7]}; pl[7]=$d; }
    PLAZOS=$(printf '%s\n' "${pl[@]}")$'\n'

    MUTANTE_APLICA=1
    VARIANTE="tareas: ${TAREAS[*]} · ${#filas[@]} riesgos en ${areas[*]}"
}
_filas() { printf '%s' "$RIESGOS" | tail -n +2; }

generar() {
    printf '%s' "$RIESGOS" > riesgos.csv
    tiene uid && printf '%s' "$CUENTAS" > cuentas.txt
    tiene mismo && printf '%s' "$PLAZOS" > plazos.txt
    return 0
}

consigna() {
    echo "En la sala está riesgos.csv (una matriz de riesgos, con cabecera: $CAB)."
    tiene uid && echo "También cuentas.txt, con el formato de /etc/passwd (usuario:x:UID:GID:nombre:home:shell)."
    tiene mismo && echo "Y plazos.txt, con un número de días por línea."
    if tiene mismo; then echo "El único que se modifica es plazos.txt."; else echo "No lo modifiques."; fi
    echo
    local t k=1
    for t in "${TAREAS[@]}"; do
        case $t in
            numero)   echo "$k. Guardá en por-puntaje.csv los riesgos SIN la cabecera, ordenados por puntaje (columna 4)"
                      echo "   de MAYOR a MENOR." ;;
            dos)      echo "$k. Guardá en por-area.csv los riesgos SIN la cabecera, ordenados por área (columna 2, de la a"
                      echo "   a la z) y, dentro de cada área, por puntaje (columna 4) de MAYOR a MENOR." ;;
            primeros) echo "$k. Guardá en urgentes.txt los id (columna 1) de los 3 riesgos con MAYOR puntaje, uno por línea"
                      echo "   y empezando por el más alto. Solo el id, como R07." ;;
            fecha)    echo "$k. Guardá en por-fecha.csv los riesgos SIN la cabecera, del que se revisó hace más tiempo al más"
                      echo "   reciente (columna 5)." ;;
            uid)      echo "$k. Guardá en por-uid.txt las líneas de cuentas.txt ordenadas por UID, de MENOR a MAYOR." ;;
            mismo)    echo "$k. Ordená plazos.txt de MENOR a MAYOR y dejá el resultado en el MISMO plazos.txt." ;;
        esac
        k=$(( k + 1 ))
    done
}

_esperado() {
    case $1 in
        numero)   _filas | LC_ALL=C sort -t, -k4,4nr ;;
        dos)      _filas | LC_ALL=C sort -t, -k2,2 -k4,4nr ;;
        primeros) _filas | LC_ALL=C sort -t, -k4,4nr | head -n 3 | cut -d, -f1 ;;
        fecha)    _filas | LC_ALL=C sort -t, -k5,5 ;;
        uid)      printf '%s' "$CUENTAS" | LC_ALL=C sort -t: -k3,3n ;;
        mismo)    printf '%s' "$PLAZOS" | LC_ALL=C sort -n ;;
    esac
}
_archivo() {
    case $1 in numero) echo por-puntaje.csv ;; dos) echo por-area.csv ;; primeros) echo urgentes.txt ;;
               fecha) echo por-fecha.csv ;; uid) echo por-uid.txt ;; mismo) echo plazos.txt ;; esac
}

verificar() {
    local t f d
    for t in "${TAREAS[@]}"; do
        f=$(_archivo "$t"); inciso "$f"
        case $t in
            numero)   d="$f: sin cabecera y por puntaje, de mayor a menor" ;;
            dos)      d="$f: sin cabecera, por área y, adentro, por puntaje de mayor a menor" ;;
            primeros) d="$f: los 3 id de mayor puntaje, en orden" ;;
            fecha)    d="$f: sin cabecera y de la revisión más vieja a la más nueva" ;;
            uid)      d="$f: las cuentas por UID, de menor a mayor" ;;
            mismo)    d="$f: los mismos plazos, de menor a mayor" ;;
        esac
        check_contenido "$d" "$f" "$(_esperado "$t")"$'\n'
    done
    inciso "originales"
    local ok=si
    [ "$(cat riesgos.csv 2>/dev/null; printf x)" = "${RIESGOS}x" ] || ok=no
    tiene uid && { [ "$(cat cuentas.txt 2>/dev/null; printf x)" = "${CUENTAS}x" ] || ok=no; }
    check_eq "riesgos.csv$(tiene uid && echo ' y cuentas.txt') sin cambios" si "$ok"
}

_resolver_impl() {
    local roto=$1 t
    for t in "${TAREAS[@]}"; do
        if [ "$t" = "$roto" ]; then _mal "$t"; continue; fi
        case $t in
            numero)   tail -n +2 riesgos.csv | sort -t, -k4,4nr > por-puntaje.csv ;;
            dos)      tail -n +2 riesgos.csv | sort -t, -k2,2 -k4,4nr > por-area.csv ;;
            primeros) tail -n +2 riesgos.csv | sort -t, -k4,4nr | head -n 3 | cut -d, -f1 > urgentes.txt ;;
            fecha)    tail -n +2 riesgos.csv | sort -t, -k5,5 > por-fecha.csv ;;
            uid)      sort -t: -k3,3n cuentas.txt > por-uid.txt ;;
            mismo)    sort -n -o plazos.txt plazos.txt ;;
        esac
    done
    return 0
}
# los errores típicos; la semilla elige cuál
_mal() {
    case $1.$(( SEMILLA % 3 )) in
        numero.0) tail -n +2 riesgos.csv | sort -t, -k4,4r > por-puntaje.csv ;;        # como texto
        numero.1) sort -t, -k4,4nr riesgos.csv > por-puntaje.csv ;;                    # con la cabecera
        numero.2) tail -n +2 riesgos.csv | sort -k4,4nr > por-puntaje.csv ;;           # sin -t
        dos.0)    tail -n +2 riesgos.csv | sort -t, -k2 -k4,4nr > por-area.csv ;;      # -k2 hasta el final
        dos.1)    tail -n +2 riesgos.csv | sort -t, -k2,2 -k4,4r > por-area.csv ;;     # puntaje como texto
        dos.2)    tail -n +2 riesgos.csv | sort -t, -k4,4nr -k2,2 > por-area.csv ;;    # las claves al revés
    esac
}
resolver() { _resolver_impl ""; }
mutante() { _resolver_impl "${TAREAS[0]}"; }

pista1() {
    echo "Para ordenar por una columna, sort necesita dos datos: con qué carácter se separan y cuál mirar."
    echo "¿Esa columna se compara como texto o como número? ¿Quién va primero en cada caso, el 9 o el 104?"
    tiene dos && echo "Con dos criterios, ¿cuándo entra en juego el segundo? ¿Y la primera clave, dónde TERMINA?"
    tiene fecha && echo "Una fecha escrita 2026-03-15 (año, mes, día), ¿hace falta tratarla como número?"
    tiene mismo && echo "Con una redirección, ¿en qué momento se vacía el archivo: antes o después de que sort lo lea?"
    return 0
}

pista2() {
    echo "Dónde leer:"
    echo "  man sort  →  /-t   /-k   /-n   /-r   y  /KEYDEF  (cómo se escribe una clave: -k2,2)"
    tiene mismo && echo "  man sort  →  /-o"
    echo "  man tail  →  /-n   (+N = desde la línea N)"
    return 0
}

pista3() {
    echo "Del manual (man sort):"
    echo
    man_opcion sort -t 3; man_opcion sort -k 3; man_opcion sort -n 3; man_opcion sort -r 3
    tiene mismo && man_opcion sort -o 3
    echo "  -k2,2 = la clave empieza Y termina en la columna 2. Las letras de una clave (n, r) van pegadas: -k4,4nr"
    return 0
}

solucion() {
    echo "Una solución (hay otras):"
    echo
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            numero)   echo "  tail -n +2 riesgos.csv | sort -t, -k4,4nr > por-puntaje.csv" ;;
            dos)      echo "  tail -n +2 riesgos.csv | sort -t, -k2,2 -k4,4nr > por-area.csv"
                      echo "      # -k2,2 ordena por área; -k4,4nr desempata por puntaje, como número y al revés" ;;
            primeros) echo "  tail -n +2 riesgos.csv | sort -t, -k4,4nr | head -n 3 | cut -d, -f1 > urgentes.txt" ;;
            fecha)    echo "  tail -n +2 riesgos.csv | sort -t, -k5,5 > por-fecha.csv        # año-mes-día: alcanza el texto" ;;
            uid)      echo "  sort -t: -k3,3n cuentas.txt > por-uid.txt                      # acá el separador es ':'" ;;
            mismo)    echo "  sort -n -o plazos.txt plazos.txt                               # con > quedaría vacío" ;;
        esac
    done
    echo
    echo "La trampa: sin la n compara como texto (9 > 104), y -k2 sin ',2' usa desde la columna 2 hasta el"
    echo "final de la línea, así que la segunda clave no llega a mirarse nunca."
}

despues() {
    cat <<EOF
- -t dice el separador y -kN,N la columna. Escribí siempre el par: -k2 a secas va hasta el final de la línea.
- Las letras van pegadas a su clave: -k2,2 -k4,4nr = área de la a a la z; puntaje como número, de mayor a menor.
- La segunda clave solo se mira cuando la primera empata.
- Las fechas año-mes-día se ordenan bien como texto; las día/mes/año, no. Por eso conviene el formato ISO.
- sort f > f lo deja VACÍO: bash lo trunca antes de que sort arranque. Para eso está -o.
- En auditoría: por-uid sirve para ver de un vistazo si hay otra cuenta con UID 0.
Para explorar: man sort → /-c (¿ya está ordenado?), /-h (tamaños como 2K y 1G), /-V (versiones).
Variante: $VARIANTE
EOF
}

preguntas() {
    cat <<'EOF'
¿Qué diferencia hay entre 'sort -t, -k2 -k4,4nr' y 'sort -t, -k2,2 -k4,4nr'?
¿Por qué 9 queda arriba de 104 si te olvidás la n con el orden invertido?
¿Por qué 'sort -n plazos.txt > plazos.txt' deja el archivo vacío?
¿Por qué 2026-03-15 se ordena bien como texto y 15/03/2026 no?
EOF
}
