# Átomo: la FHS (dónde va cada cosa, encontrar archivos reales del sistema, enlaces de usrmerge,
# qué carpetas no están en el disco). Spoiler: contiene la solución.

ATOMO_ID="fhs"
ATOMO_TITULO="La FHS: para qué sirve cada carpeta"
ATOMO_ACTO="0"
ATOMO_COMANDOS="man ls readlink findmnt find"
ATOMO_TIEMPO_BASE=360
ATOMO_REQUIERE="findmnt readlink"
ATOMO_INSTALAR="sudo apt install util-linux coreutils"

# caso|carpetas aceptadas (la respuesta puede ser una de ellas o algo adentro)|error típico (para el mutante)
_DONDE=("la configuración de un servicio nuevo|/etc|/usr/share"
        "los logs que escribe un servicio|/var/log|/etc"
        "un script tuyo para que lo usen todos los usuarios|/usr/local/bin|/usr/bin"
        "los datos de una base de datos|/var/lib|/var/cache"
        "los archivos de la página web que sirve la máquina|/srv /var/www|/home"
        "un temporal que puede desaparecer al reiniciar|/tmp|/var/tmp"
        "un temporal que tiene que sobrevivir a un reinicio|/var/tmp|/tmp"
        "un programa de un tercero que viene con todo adentro de su carpeta|/opt|/usr/bin"
        "el kernel con el que arranca la máquina|/boot|/proc"
        "los .deb que apt bajó y puede volver a bajar|/var/cache|/var/lib"
        "la carpeta personal del usuario root|/root|/"
        "la carpeta personal de un usuario común, ana|/home/ana|/root"
        "los manuales (las páginas de man) de los paquetes|/usr/share/man|/etc"
        "un disco que montás a mano, por un rato|/mnt|/media"
        "los dispositivos, como /dev/sda|/dev|/sys"
        "los correos que esperan ser enviados (la cola)|/var/spool|/var/log")
# pregunta|archivo esperado (se compara con readlink -f)
_ENCONTRAR=("el archivo de configuración del CLIENTE de ssh|/etc/ssh/ssh_config"
            "el archivo que dice el nombre de esta máquina|/etc/hostname"
            "el archivo que dice qué se monta al arrancar|/etc/fstab"
            "el log de dpkg (qué paquetes se instalaron y cuándo)|/var/log/dpkg.log"
            "el registro de dpkg con el estado de cada paquete instalado|/var/lib/dpkg/status"
            "el archivo del kernel con la información del procesador|/proc/cpuinfo"
            "el archivo con la lista de shells que se pueden usar para entrar|/etc/shells"
            "el archivo que traduce nombres a direcciones a mano, antes que el DNS|/etc/hosts"
            "el archivo que dice qué distribución y versión es esta|/etc/os-release")
_TIPOS=(/proc /sys /dev /run /tmp / /home /usr)

_campo() { local IFS='|'; local -a p; read -r -a p <<< "$1"; printf '%s' "${p[$2]}"; }

plan() {
    local -a pool=() d
    case $NIVEL in
        0) TAREAS=(donde); T_N=3 ;;
        1) TAREAS=(donde encontrar); T_N=4 ;;
        2) TAREAS=(encontrar enlaces virtuales); T_N=4 ;;
        *) pool=(donde encontrar enlaces virtuales tipo); tomar pool 3 TAREAS; T_N=6 ;;
    esac
    ordenar_tareas donde encontrar enlaces virtuales tipo
    # desde el nivel 1 entran los casos con trampa (los de /tmp contra /var/tmp, /mnt contra /media…)
    if (( NIVEL == 0 )); then d=("${_DONDE[@]:0:6}"); else d=("${_DONDE[@]}"); fi
    tomar d "$T_N" T_CASOS
    elegir "${_ENCONTRAR[@]}"; T_BUSCAR=$E
    elegir "${_TIPOS[@]}"; T_TIPO=$E
    MUTANTE_APLICA=1
    VARIANTE="tareas: ${TAREAS[*]} · casos: $(for x in "${T_CASOS[@]}"; do printf '%s; ' "$(_campo "$x" 1)"; done)buscar $(_campo "$T_BUSCAR" 1) · tipo de $T_TIPO"
}

_acepta() {   # RESPUESTA "LISTA" → 0 si es una de la lista o está adentro de una
    local r=${1%/} a
    [ -z "$r" ] && r=/
    for a in $2; do
        [ "$r" = "$a" ] && return 0
        [ "$a" != / ] && [[ $r == "$a"/* ]] && return 0
    done
    return 1
}
_enlaces() { local d; for d in /*; do [ -L "$d" ] && echo "${d#/}"; done; return 0; }
_virtuales() {
    local d t
    for d in /*/; do
        d=${d%/}; [ -L "$d" ] && continue
        t=$(findmnt -n -o FSTYPE "$d" 2>/dev/null | head -n1)
        case $t in proc|sysfs|devtmpfs|tmpfs) echo "${d#/}" ;; esac
    done
    return 0
}
_tipo() { findmnt -n -o FSTYPE -T "$1" 2>/dev/null | head -n1; }

generar() {
    if tiene donde; then
        local i=1 c
        for c in "${T_CASOS[@]}"; do printf '%d %s\n' "$i" "$(_campo "$c" 0)"; i=$(( i + 1 )); done > casos.txt
    fi
    return 0
}

consigna() {
    local t k=1
    for t in "${TAREAS[@]}"; do
        case $t in
            donde)     echo "$k. casos.txt tiene $T_N cosas. Escribí en donde.txt en qué carpeta va cada una: una por línea,"
                       echo "   el número y la carpeta (por ejemplo: 1 /alguna/carpeta)." ;;
            encontrar) echo "$k. Escribí en ruta.txt la ruta completa de $(_campo "$T_BUSCAR" 0)." ;;
            enlaces)   echo "$k. Algunas carpetas de primer nivel de / son en realidad enlaces. Guardá en enlaces.txt sus"
                       echo "   nombres (sin la barra, uno por línea)." ;;
            virtuales) echo "$k. Guardá en virtuales.txt las carpetas de primer nivel de / que no están en el disco: las que"
                       echo "   arma el kernel en memoria (sin la barra, una por línea)." ;;
            tipo)      echo "$k. ¿Qué tipo de sistema de archivos contiene a $T_TIPO en esta máquina? Escribilo en tipo.txt." ;;
        esac
        k=$(( k + 1 ))
    done
}

_leer() { [ -f "$1" ] && head -n1 "$1" | tr -d '\r' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//'; }

verificar() {
    local t i d bien r
    for t in "${TAREAS[@]}"; do
        case $t in
            donde)     inciso "donde.txt"
                       [ -f donde.txt ] || { fail "cada caso está en su carpeta" "existe donde.txt" "no existe"; continue; }
                       bien=0
                       for i in "${!T_CASOS[@]}"; do
                           d=$(awk -v n=$(( i + 1 )) '$1 == n {print $2; exit}' donde.txt | tr -d '\r')
                           [ -n "$d" ] && _acepta "$d" "$(_campo "${T_CASOS[i]}" 1)" && bien=$(( bien + 1 ))
                       done
                       check_eq "cada caso está en su carpeta" "$T_N de $T_N" "$bien de $T_N" ;;
            encontrar) inciso "ruta.txt"
                       r=$(_leer ruta.txt)
                       check_eq "ruta.txt tiene el archivo pedido" "$(readlink -f "$(_campo "$T_BUSCAR" 1)")" "$( [ -n "$r" ] && readlink -f "$r")" ;;
            enlaces)   inciso "enlaces.txt"; check_conjunto "enlaces.txt tiene las carpetas que son enlaces" enlaces.txt "$(_enlaces)" ;;
            virtuales) inciso "virtuales.txt"; check_conjunto "virtuales.txt tiene las carpetas que están en memoria" virtuales.txt "$(_virtuales)" ;;
            tipo)      inciso "tipo.txt"; check_eq "tipo.txt tiene el tipo de sistema de archivos" "$(_tipo "$T_TIPO")" "$(_leer tipo.txt)" ;;
        esac
    done
}

_resolver_impl() {
    local roto=$1 t i c
    for t in "${TAREAS[@]}"; do
        case $t in
            donde)     for i in "${!T_CASOS[@]}"; do
                           c=${T_CASOS[i]}
                           if [ "$roto" = donde ] && [ "$i" = 0 ]; then echo "$(( i + 1 )) $(_campo "$c" 2)"
                           else r=$(_campo "$c" 1); echo "$(( i + 1 )) ${r%% *}"; fi
                       done > donde.txt ;;
            encontrar) if [ "$roto" = encontrar ]; then dirname "$(_campo "$T_BUSCAR" 1)" > ruta.txt; else _campo "$T_BUSCAR" 1 > ruta.txt; fi ;;
            enlaces)   if [ "$roto" = enlaces ]; then find / -maxdepth 1 -type l | sed 's|^/||' | head -n 1 > enlaces.txt
                       else find / -maxdepth 1 -type l | sed 's|^/||' > enlaces.txt; fi ;;
            virtuales) if [ "$roto" = virtuales ]; then findmnt -n -o TARGET -t proc,sysfs | grep -E '^/[^/]+$' | tr -d / > virtuales.txt
                       else findmnt -n -o TARGET -t proc,sysfs,devtmpfs,tmpfs | grep -E '^/[^/]+$' | tr -d / | sort -u > virtuales.txt; fi ;;
            tipo)      if [ "$roto" = tipo ]; then echo "$( [ "$(_tipo "$T_TIPO")" = ext4 ] && echo tmpfs || echo ext4)" > tipo.txt
                       else findmnt -n -o FSTYPE -T "$T_TIPO" > tipo.txt; fi ;;
        esac
    done
}
resolver() { _resolver_impl ""; }
mutante() { _resolver_impl "${TAREAS[0]}"; }

pista1() {
    echo "Dos preguntas ordenan casi todo: ¿esto cambia mientras la máquina anda? ¿es configuración, datos, un programa o algo tuyo?"
    tiene donde && echo "¿Lo que escribe un programa va con su configuración? ¿Lo que instalás vos va donde instala apt?"
    tiene encontrar && echo "¿Es configuración, un log, un dato o algo del kernel? Eso ya te dice la carpeta de arriba."
    tiene enlaces && echo "¿Cómo se ve un enlace en ls -l? ¿Hay alguna forma de pedirle a find solo los enlaces?"
    tiene virtuales && echo "¿Qué comando muestra qué está montado y de qué tipo?"
    tiene tipo && echo "¿Cómo le preguntás qué sistema de archivos contiene a una carpeta, aunque no sea un punto de montaje?"
    return 0
}

pista2() {
    echo "Dónde leer:"
    { tiene donde || tiene encontrar; } && echo "  man hier → /etc   /var/log   /var/lib   /usr/local   /opt   /srv"
    tiene enlaces && echo "  man find → /-type c   (la letra l)   ·   o ls -l /"
    { tiene virtuales || tiene tipo; } && echo "  man findmnt → /-t, --types   y   /-T, --target"
    return 0
}

pista3() {
    echo "Del manual (man hier):"
    echo
    man_extracto hier '^ +/var +This' '^ +/var/backups$' 8
    man_extracto hier '^ +/usr/local$' '^ +/usr/local/bin$' 6
    { tiene virtuales || tiene tipo; } && { man_opcion findmnt -t 6; man_opcion findmnt -T 8; }
    tiene enlaces && man_opcion find -type 12
    return 0
}

solucion() {
    echo "Una solución (hay otras):"
    echo
    local t i c
    for t in "${TAREAS[@]}"; do
        case $t in
            donde)     for i in "${!T_CASOS[@]}"; do c=${T_CASOS[i]}; echo "  $(( i + 1 )) $(_campo "$c" 1)      # $(_campo "$c" 0)"; done ;;
            encontrar) echo "  echo $(_campo "$T_BUSCAR" 1) > ruta.txt" ;;
            enlaces)   echo "  find / -maxdepth 1 -type l | sed 's|^/||' > enlaces.txt      # usrmerge: bin, sbin, lib…" ;;
            virtuales) echo "  findmnt -n -o TARGET -t proc,sysfs,devtmpfs,tmpfs | grep -E '^/[^/]+\$' | tr -d / > virtuales.txt" ;;
            tipo)      echo "  findmnt -n -o FSTYPE -T $T_TIPO > tipo.txt" ;;
        esac
    done
    echo
    echo "La trampa: el log no va con la configuración; lo tuyo va en /usr/local; /tmp se borra y /var/tmp no."
}

despues() {
    cat <<EOF
- Estático (/usr, /boot) contra variable (/var); de esta máquina (/etc, /var/lib) contra compartible (/usr).
- /etc configuración · /var/log logs · /var/lib datos · /var/cache se puede regenerar · /var/spool colas.
- /usr/bin de los paquetes · /usr/local lo tuyo (apt no lo toca) · /opt terceros · /srv lo que se sirve.
- /tmp se borra (en Ubuntu, tmpfs) · /var/tmp sobrevive · /root no es / · /mnt a mano, /media automático.
- /proc /sys /dev /run: en memoria. /bin → usr/bin (usrmerge).
Para explorar: man hier, man file-hierarchy, findmnt, du -x, echo \$PATH.
Variante: $VARIANTE
EOF
}

preguntas() {
    cat <<'EOF'
¿Por qué el log de un servicio no va en /etc, al lado de su configuración?
¿Por qué un script tuyo va en /usr/local/bin y no en /usr/bin?
¿Qué diferencia hay entre /tmp y /var/tmp?
¿Por qué /proc/version dice tamaño 0 si tiene texto adentro?
EOF
}
