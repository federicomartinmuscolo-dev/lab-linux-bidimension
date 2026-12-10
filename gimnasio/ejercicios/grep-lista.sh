# Ejercicio del Gimnasio: en qué archivos está un texto (grep -r con -l, -L, -i; contar archivos).
# Pedido el 2026-12-09 ("practicar el -Rl de grep"). Spoiler: contiene la solución.

ATOMO_ID="grep-lista"
ATOMO_TITULO="grep -r y -l: en qué archivos está un texto"
ATOMO_ACTO="gim"
ATOMO_COMANDOS="grep wc"
ATOMO_TIEMPO_BASE=300

_DIRS=(web db correo backup vpn dns)
_NOMBRES=(app base nodo central viejo prueba principal respaldo)
_TOKENS=("PermitRootLogin yes" "X11Forwarding yes" "PasswordAuthentication yes" "AllowTcpForwarding yes" "UseDNS yes")
_RELLENO=("Port 22" "UsePAM yes" "LogLevel INFO" "MaxAuthTries 3" "ClientAliveInterval 300" "Banner none" "PrintMotd no" "MaxSessions 4")

plan() {
    elegir "${_TOKENS[@]}"; T=$E
    T_CLAVE=${T% *}                       # "PermitRootLogin": para el casi-igual ("… no")
    T_MAYUS=${T^^}

    case $NIVEL in
        0) TAREAS=(lista) ;;
        1) TAREAS=(lista cuantos) ;;
        2) TAREAS=(lista sin) ;;
        *) local -a pool=(lista cuantos sin mayus); tomar pool 3 TAREAS ;;
    esac
    ordenar_tareas lista cuantos sin mayus

    # las rutas: casi todas en subcarpetas; desde el nivel 2, más hondo y un archivo oculto
    local -a rutas=(); local d n r
    for n in "${_NOMBRES[@]}"; do rutas+=("$n.conf"); done
    for d in "${_DIRS[@]}"; do for n in "${_NOMBRES[@]}"; do rutas+=("$d/$n.conf"); done; done
    if (( NIVEL >= 2 )); then
        for n in "${_NOMBRES[@]}"; do rutas+=("backup/viejos/$n.conf" "web/sitios/$n.conf"); done
    fi
    barajar rutas
    local cant; rnd_entre $(( 6 + NIVEL )) $(( 9 + NIVEL )); cant=$R
    # 0: con el texto, en una subcarpeta (sin -r no aparece) · 1: con el texto, arriba de todo
    # 2: sin el texto · 3: el casi-igual ("… no") · desde el nivel 2, 4: oculto con el texto
    F_RUTA=("${_DIRS[0]}/sub/${_NOMBRES[0]}.conf" "principal.conf")
    for r in "${rutas[@]}"; do
        (( ${#F_RUTA[@]} >= cant )) && break
        [[ " ${F_RUTA[*]} " == *" $r "* ]] || F_RUTA+=("$r")
    done
    (( NIVEL >= 2 )) && F_RUTA[4]="${_DIRS[2]}/.oculto.conf"

    # el contenido de cada archivo
    F_CONT=(); CON=""; SIN=""; MAY=""; NCON=0
    local i k nl tiene_t tiene_m linea
    for i in "${!F_RUTA[@]}"; do
        local cont="# configs/${F_RUTA[i]}"$'\n'
        rnd_entre 2 4; nl=$R
        tiene_t=0; tiene_m=0
        if (( i == 0 || i == 1 || i == 4 )); then tiene_t=1
        elif (( i == 2 || i == 3 )); then tiene_t=0
        else rnd 2; tiene_t=$R
        fi
        for (( k = 0; k < nl; k++ )); do elegir "${_RELLENO[@]}"; cont+="$E"$'\n'; done
        (( tiene_t )) && cont+="$T"$'\n'
        (( i == 3 )) && cont+="$T_CLAVE no"$'\n'
        # contar archivos, no líneas: un archivo con el texto dos veces
        if (( i == 1 )) && tiene cuantos; then cont+="# repetido más abajo:"$'\n'"$T"$'\n'; fi
        # desde el nivel 3: uno que solo lo tiene en mayúsculas
        if (( i == 2 && NIVEL >= 3 )); then cont+="$T_MAYUS"$'\n'; tiene_m=1; fi
        F_CONT[i]=$cont
        if (( tiene_t )); then CON+="configs/${F_RUTA[i]}"$'\n'; NCON=$(( NCON + 1 )); else SIN+="configs/${F_RUTA[i]}"$'\n'; fi
        (( tiene_t || tiene_m )) && MAY+="configs/${F_RUTA[i]}"$'\n'
    done
    MUTANTE_APLICA=1
    VARIANTE="tareas: ${TAREAS[*]} · ${#F_RUTA[@]} archivos, $NCON con '$T'$( (( NIVEL >= 2 )) && echo ' · con oculto y subcarpetas hondas')$( (( NIVEL >= 3 )) && echo ' · uno solo en mayúsculas')"
}

generar() {
    local i
    for i in "${!F_RUTA[@]}"; do
        mkdir -p "configs/$(dirname "${F_RUTA[i]}")"
        printf '%s' "${F_CONT[i]}" > "configs/${F_RUTA[i]}"
    done
    return 0
}

consigna() {
    echo "En configs/ hay archivos de configuración repartidos en subcarpetas. No modifiques nada de configs/."
    echo "El texto a buscar es:  $T"
    echo
    local t k=1
    for t in "${TAREAS[@]}"; do
        case $t in
            lista)   echo "$k. Guardá en archivos.txt la ruta de cada archivo de configs/ (subcarpetas incluidas) que"
                     echo "   contiene ese texto, una por línea, como configs/web/app.conf." ;;
            cuantos) echo "$k. Escribí en cuantos.txt cuántos ARCHIVOS contienen ese texto (solo el número)." ;;
            sin)     echo "$k. Guardá en sin.txt las rutas de los archivos de configs/ que NO contienen ese texto." ;;
            mayus)   echo "$k. Guardá en mayus.txt las rutas de los archivos que contienen ese texto escrito de cualquier"
                     echo "   forma: con mayúsculas, minúsculas o mezcladas." ;;
        esac
        k=$(( k + 1 ))
    done
}

# las rutas se aceptan con o sin "configs/" adelante (por si buscaste parado adentro)
_rutas() { sed -e 's#^\./##' -e 's#^configs/##' "$@"; }

verificar() {
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            lista)   inciso "archivos.txt"; _check_rutas "archivos.txt tiene los archivos con el texto" archivos.txt "$CON" ;;
            cuantos) inciso "cuantos.txt"; check_numero "cuantos.txt tiene la cantidad de archivos con el texto" cuantos.txt "$NCON" ;;
            sin)     inciso "sin.txt"; _check_rutas "sin.txt tiene los archivos SIN el texto" sin.txt "$SIN" ;;
            mayus)   inciso "mayus.txt"; _check_rutas "mayus.txt tiene los archivos con el texto en cualquier forma" mayus.txt "$MAY" ;;
        esac
    done
    inciso "configs/"
    local i ok=si
    for i in "${!F_RUTA[@]}"; do
        [ "$(cat "configs/${F_RUTA[i]}" 2>/dev/null; printf x)" = "${F_CONT[i]}x" ] || ok=no
    done
    check_eq "configs/ sigue intacto" si "$ok"
}
_check_rutas() {
    if [ ! -f "$2" ]; then fail "$1" "existe el archivo $2" "no existe"; return; fi
    check_conjunto_txt "$1" "$(_rutas "$2")" "$(printf '%s' "$3" | _rutas)"
}

_resolver_impl() {
    local roto=$1 t
    for t in "${TAREAS[@]}"; do
        case $t in
            lista)   if [ "$roto" = lista ]; then grep -l "$T" configs/* > archivos.txt 2>/dev/null; else grep -rl "$T" configs > archivos.txt; fi ;;
            cuantos) if [ "$roto" = cuantos ]; then grep -r "$T" configs | wc -l > cuantos.txt; else grep -rl "$T" configs | wc -l > cuantos.txt; fi ;;
            sin)     if [ "$roto" = sin ]; then grep -rl "$T" configs > sin.txt; else grep -rL "$T" configs > sin.txt; fi ;;
            mayus)   if [ "$roto" = mayus ]; then grep -rl "$T" configs > mayus.txt; else grep -ril "$T" configs > mayus.txt; fi ;;
        esac
    done
    return 0
}
resolver() { _resolver_impl ""; }
mutante() { _resolver_impl "${TAREAS[0]}"; }

pista1() {
    echo "Sin más opciones, grep te muestra cada LÍNEA que coincide. Acá te interesan los ARCHIVOS."
    tiene lista && echo "¿Cómo hacés que grep entre en las subcarpetas? ¿Y que de cada archivo te diga solo el nombre?"
    tiene cuantos && echo "Si un archivo tiene el texto dos veces, ¿cuántas líneas te da grep? ¿Y cuántos nombres?"
    tiene sin && echo "Si una opción da los archivos que coinciden, ¿habrá una que dé los que no?"
    tiene mayus && echo "¿grep puede ignorar la diferencia entre mayúsculas y minúsculas?"
    return 0
}

pista2() {
    echo "Dónde leer, en 'man grep':"
    echo "  /-r   /-l   /-L   /-i"
    tiene cuantos && echo "Y en 'man wc':  /-l"
    return 0
}

pista3() {
    echo "Del manual (man grep):"
    echo
    man_opcion grep -r 6
    man_opcion grep -l 4
    tiene sin && man_opcion grep -L 4
    tiene mayus && man_opcion grep -i 4
    tiene cuantos && { echo "── man wc"; man_opcion wc -l 3; }
    return 0
}

solucion() {
    echo "Una solución (hay otras):"
    echo
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            lista)   echo "  grep -rl '$T' configs > archivos.txt      # -r entra en subcarpetas, -l da solo los nombres" ;;
            cuantos) echo "  grep -rl '$T' configs | wc -l > cuantos.txt   # un nombre por archivo: cuenta archivos, no líneas" ;;
            sin)     echo "  grep -rL '$T' configs > sin.txt          # -L: los que NO coinciden" ;;
            mayus)   echo "  grep -ril '$T' configs > mayus.txt       # -i: sin importar mayúsculas" ;;
        esac
    done
    echo
    echo "La trampa: sin -r, grep no entra en carpetas ('configs/x: Es un directorio'); y 'grep -r | wc -l' cuenta líneas."
}

despues() {
    cat <<EOF
- grep -r recorre la carpeta y todo lo que tiene adentro, incluidos los archivos ocultos (el comodín * no los ve).
- -l lista los archivos que coinciden (una vez cada uno); -L, los que no. -c da la cuenta POR archivo (con ceros).
- Contar archivos: grep -rl … | wc -l. Contar líneas: grep -r … | wc -l. No es lo mismo.
- -R es como -r pero además sigue los enlaces simbólicos que encuentra adentro.
Para explorar: man grep → /--include (solo ciertos archivos), /-F (texto fijo), /-w (palabra entera).
Variante: $VARIANTE
EOF
}

preguntas() {
    cat <<'EOF'
¿Por qué 'grep -l texto configs/' da error y 'grep -rl texto configs/' no?
¿Qué diferencia hay entre 'grep -rl x configs | wc -l' y 'grep -r x configs | wc -l'?
¿Por qué grep -r encuentra el archivo oculto y 'grep -l x configs/*/*' no?
¿Qué diferencia hay entre -l y -L? ¿Y entre -r y -R?
EOF
}
