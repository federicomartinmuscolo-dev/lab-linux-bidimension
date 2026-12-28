# Ejercicio del Gimnasio: hacerle preguntas a find: nombre, mayúsculas, fecha, tamaño, vacías,
# todo menos algo, y dos preguntas juntas. El Desafío find-tamano solo practica el tamaño.
# De la lección find-tamano (16). Pedido el 2026-12-28 ("todas las temáticas aprendidas en aula").
# Spoiler: contiene la solución.

ATOMO_ID="find-preguntas"
ATOMO_TITULO="find: preguntar por nombre, fecha, tamaño y tipo"
ATOMO_ACTO="gim"
ATOMO_COMANDOS="find"
ATOMO_TIEMPO_BASE=420

_CARPETAS=(web correo base ventas rrhh compras stock turnos)
_BASES=(acceso errores pagos auditoria sesion backup carga envios cron ftp kernel mail panel proxy red usuarios)

plan() {
    case $NIVEL in
        0) TAREAS=(nombre viejos) ;;
        1) TAREAS=(grandes vacias) ;;
        2) TAREAS=(mayus combo) ;;
        3) TAREAS=(vacias excepto combo) ;;
        *) local -a pozo=(nombre viejos recientes grandes mayus vacias excepto combo)
           tomar pozo 3 TAREAS
           ordenar_tareas nombre viejos recientes grandes mayus vacias excepto combo ;;
    esac
    local -a c b; tomar _CARPETAS 4 c; tomar _BASES 16 b
    rnd_entre 2000 6000; N=$R
    CARP=("${c[@]}")
    # ruta|bytes|días de antigüedad (lejos de los bordes de 7 y 30 para que la hora no importe)
    ARCH=("${c[0]}/historico/${b[0]}.log|$(( N + 900 ))|90"       # .log, viejo y grande
          "${c[1]}/.${b[1]}.log|$(( N - 700 ))|60"                # oculto
          "${c[1]}/${b[2]}.log|$(( N + 1500 ))|3"                 # grande pero nuevo
          "${c[2]}/${b[3]}.log|$(( N - 400 ))|120"                # viejo pero chico
          "${c[2]}/historico/${b[4]}.csv|$(( N + 2000 ))|200"     # viejo y grande, pero .csv
          "${c[3]}/${b[5]}.log.1|$(( N + 300 ))|45"               # no termina en .log
          "${c[0]}/${b[6]}.log|$N|75"                             # el borde exacto
          "${c[3]}/${b[7]} copia.log|$(( N + 1 ))|50"             # un byte más, y un espacio en el nombre
          "${c[3]}/${b[8]}.jpg|800|2"
          "${c[0]}/${b[9]}.JPG|900|14"
          "${c[1]}/historico/${b[10]} 2.Jpg|1000|40"
          "${c[2]}/${b[11]}.conf|300|1"
          "${c[0]}/${b[12]}.conf|400|20")
    local i e
    for i in 13 14 15; do
        elegir log csv conf; e=$E; rnd_entre 200 9000; local tam=$R; elegir 2 4 11 23 38 80 150
        ARCH+=("${c[$(( i % 4 ))]}/${b[i]}.$e|$tam|$E")
    done
    barajar ARCH
    CARPLOG="${c[1]}/viejos.log"                                  # una CARPETA que termina en .log
    VACIAS=("${c[2]}/pendientes" "${c[3]}/.borrador" "${c[0]}/historico/2019")
    CASI="${c[1]}/en uso"                                         # solo tiene un oculto: no está vacía

    declare -gA ESP=()
    local l r t d
    for l in "${ARCH[@]}" "$CARPLOG/leeme.txt|120|5" "$CASI/.guardar|10|5" "${c[3]}/marca.txt|0|5"; do
        IFS='|' read -r r t d <<< "$l"
        [[ $r == *.log ]] && ESP[nombre]+="$r"$'\n' || ESP[excepto]+="$r"$'\n'
        (( d > 30 )) && ESP[viejos]+="$r"$'\n'
        (( d < 7 )) && ESP[recientes]+="$r"$'\n'
        (( t > N )) && ESP[grandes]+="$r"$'\n'
        [[ ${r,,} == *.jpg ]] && ESP[mayus]+="$r"$'\n'
        [[ $r == *.log ]] && (( d > 30 && t > N )) && ESP[combo]+="$r"$'\n'
    done
    ESP[vacias]=$(printf '%s\n' "${VACIAS[@]}")
    declare -gA SAL=([nombre]=logs.txt [viejos]=viejos.txt [recientes]=recientes.txt [grandes]=grandes.txt
                     [mayus]=fotos.txt [vacias]=vacias.txt [excepto]=resto.txt [combo]=candidatos.txt)
    MUTANTE_APLICA=1
    VARIANTE="tareas: ${TAREAS[*]} · más de $N bytes"
}

generar() {
    local l r t d
    for l in "${ARCH[@]}" "$CARPLOG/leeme.txt|120|5" "$CASI/.guardar|10|5" "${CARP[3]}/marca.txt|0|5"; do
        IFS='|' read -r r t d <<< "$l"
        mkdir -p "servidor/$(dirname "$r")"
        head -c "$t" /dev/zero | tr '\0' 'x' > "servidor/$r"
        touch -d "$d days ago" "servidor/$r"
    done
    for r in "${VACIAS[@]}"; do mkdir -p "servidor/$r"; done
    : > suelto.log      # en la sala, no en servidor/: si el patrón va sin comillas, bash lo usa
}

consigna() {
    echo "En servidor/ hay carpetas adentro de carpetas, y también cosas ocultas: todo cuenta."
    echo "Cada lista lleva una ruta por línea, como servidor/carpeta/archivo."
    echo
    local t k=1
    for t in "${TAREAS[@]}"; do
        case $t in
            nombre)    echo "$k. Guardá en ${SAL[$t]} todos los archivos cuyo nombre termina en .log." ;;
            viejos)    echo "$k. Guardá en ${SAL[$t]} los archivos que se modificaron por última vez hace más de 30 días." ;;
            recientes) echo "$k. Guardá en ${SAL[$t]} los archivos (no las carpetas) modificados en los últimos 7 días." ;;
            grandes)   echo "$k. Guardá en ${SAL[$t]} los archivos que pesan más de $N bytes." ;;
            mayus)     echo "$k. Guardá en ${SAL[$t]} todas las fotos: la terminación es jpg, escrita con mayúsculas o"
                       echo "   minúsculas, como haya salido." ;;
            vacias)    echo "$k. Guardá en ${SAL[$t]} las CARPETAS que no tienen nada adentro." ;;
            excepto)   echo "$k. Guardá en ${SAL[$t]} todos los archivos que NO terminan en .log." ;;
            combo)     echo "$k. Hay que liberar espacio. Guardá en ${SAL[$t]} los archivos que cumplen las tres cosas:"
                       echo "   terminan en .log, pesan más de $N bytes y no se modifican hace más de 30 días." ;;
        esac
        k=$(( k + 1 ))
    done
}

# acepta servidor/x, ./servidor/x, la ruta absoluta o x a secas (si entraste a servidor/)
_rutas() { sed -E "s#^$PWD/##; s#^\./##; s#^servidor/##; s#^\./##" "$1"; }

verificar() {
    local t f
    for t in "${TAREAS[@]}"; do
        f=${SAL[$t]}; inciso "$f"
        if [ ! -f "$f" ]; then fail "$f tiene la lista pedida" "existe el archivo $f" "no existe"; continue; fi
        check_conjunto_txt "$f tiene la lista pedida, y nada más" "$(_rutas "$f")" "${ESP[$t]}"
    done
}

_resolver_impl() {
    local roto=$1 t f
    for t in "${TAREAS[@]}"; do
        f=${SAL[$t]}
        if [ "$t" = "$roto" ]; then
            case $t.$(( SEMILLA % 2 )) in
                nombre.0)    find servidor -type f -name *.log > "$f" ;;          # sin comillas
                nombre.1)    find servidor -name '*.log' > "$f" ;;                # entra la carpeta viejos.log
                viejos.0)    find servidor -type f -mtime 30 > "$f" ;;            # sin +
                viejos.1)    find servidor -type f -mtime -30 > "$f" ;;           # al revés
                recientes.0) find servidor -mtime -7 > "$f" ;;                    # entran las carpetas
                recientes.1) find servidor -type f -mtime +7 > "$f" ;;
                grandes.0)   find servidor -type f -size "${N}c" > "$f" ;;        # exactamente
                grandes.1)   find servidor -type f -size "+$N" > "$f" ;;          # sin c: bloques de 512
                mayus.0)     find servidor -type f -name '*.jpg' > "$f" ;;
                mayus.1)     find servidor -type f -name '*.JPG' > "$f" ;;
                vacias.0)    find servidor -empty > "$f" ;;                       # también archivos de 0 bytes
                vacias.1)    find servidor -type f -empty > "$f" ;;
                excepto.0)   find servidor ! -name '*.log' > "$f" ;;              # entran las carpetas
                excepto.1)   find servidor -type f ! -name '*log*' > "$f" ;;
                combo.0)     find servidor -type f -name '*.log' -size "+${N}c" > "$f" ;;
                combo.1)     find servidor -type f -name '*.log' -o -size "+${N}c" -o -mtime +30 > "$f" ;;
            esac
            continue
        fi
        case $t in
            nombre)    find servidor -type f -name '*.log' > "$f" ;;
            viejos)    find servidor -type f -mtime +30 > "$f" ;;
            recientes) find servidor -type f -mtime -7 > "$f" ;;
            grandes)   find servidor -type f -size "+${N}c" > "$f" ;;
            mayus)     find servidor -type f -iname '*.jpg' > "$f" ;;
            vacias)    find servidor -type d -empty > "$f" ;;
            excepto)   find servidor -type f ! -name '*.log' > "$f" ;;
            combo)     find servidor -type f -name '*.log' -size "+${N}c" -mtime +30 > "$f" ;;
        esac
    done
    return 0
}
resolver() { _resolver_impl ""; }
mutante() { _resolver_impl "${TAREAS[0]}"; }

pista1() {
    echo "Decilo en voz alta: buscá EN tal carpeta, cosas de TAL tipo, que cumplan TAL cosa. Cada parte es una pieza."
    { tiene nombre || tiene combo || tiene excepto; } && echo "¿Quién tiene que recibir el asterisco: bash o el comando? Hay un .log en tu carpeta."
    { tiene viejos || tiene recientes || tiene combo; } && echo "¿Más de, menos de, o exactamente? Son tres cosas distintas, y las separa un solo carácter."
    { tiene grandes || tiene combo; } && echo "El tamaño lleva una unidad. ¿Cuál es la de los bytes sueltos?"
    tiene mayus && echo "¿Hay una versión de la pregunta por el nombre que ignore las mayúsculas?"
    tiene vacias && echo "¿Un archivo de 0 bytes y una carpeta sin nada son lo mismo? ¿Cuál te piden?"
    tiene excepto && echo "¿Cómo se da vuelta una pregunta? ¿Las carpetas también 'no terminan en .log'?"
    return 0
}

pista2() {
    echo "Dónde leer:"
    echo "  man find  →  /-type"
    { tiene nombre || tiene excepto || tiene combo; } && echo "  man find  →  /-name      · para negar: /! expr"
    tiene mayus && echo "  man find  →  /-iname"
    { tiene viejos || tiene recientes || tiene combo; } && echo "  man find  →  /-mtime     · y /+n (más de), -n (menos de), n (exacto)"
    { tiene grandes || tiene combo; } && echo "  man find  →  /-size"
    tiene vacias && echo "  man find  →  /-empty"
    return 0
}

pista3() {
    echo "Del manual:"
    echo
    { tiene nombre || tiene excepto || tiene combo; } && man_opcion find -name 5
    tiene mayus && man_opcion find -iname 5
    { tiene viejos || tiene recientes || tiene combo; } && man_opcion find -mtime 6
    { tiene grandes || tiene combo; } && man_extracto find '^ +-size n' '^ +-true' 12
    tiene vacias && man_opcion find -empty 4
    echo "La forma:  find DÓNDE -type f PREGUNTA… > lista.txt     (los patrones, entre comillas)"
    return 0
}

solucion() {
    echo "Una solución (hay otras):"
    echo
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            nombre)    echo "  find servidor -type f -name '*.log' > ${SAL[$t]}"
                       echo "      # sin comillas, bash cambia *.log por suelto.log; sin -type f entra la carpeta viejos.log" ;;
            viejos)    echo "  find servidor -type f -mtime +30 > ${SAL[$t]}"
                       echo "      # +30 = más de 30 días; 30 a secas = exactamente 30" ;;
            recientes) echo "  find servidor -type f -mtime -7 > ${SAL[$t]}"
                       echo "      # -7 = menos de 7 días; sin -type f entran las carpetas" ;;
            grandes)   echo "  find servidor -type f -size +${N}c > ${SAL[$t]}"
                       echo "      # + = más de, c = bytes; sin la c, el número son bloques de 512 bytes" ;;
            mayus)     echo "  find servidor -type f -iname '*.jpg' > ${SAL[$t]}"
                       echo "      # -iname = -name sin distinguir mayúsculas" ;;
            vacias)    echo "  find servidor -type d -empty > ${SAL[$t]}"
                       echo "      # -empty solo también trae los archivos de 0 bytes" ;;
            excepto)   echo "  find servidor -type f ! -name '*.log' > ${SAL[$t]}"
                       echo "      # ! da vuelta la pregunta que sigue, y solo esa" ;;
            combo)     echo "  find servidor -type f -name '*.log' -size +${N}c -mtime +30 > ${SAL[$t]}"
                       echo "      # las preguntas una al lado de la otra son un Y: tienen que dar sí todas" ;;
        esac
    done
}

despues() {
    cat <<EOF
- find recorre todo el árbol, lo oculto incluido. Cada pregunta deja pasar o frena; juntas son un Y.
- El patrón va entre comillas: lo tiene que recibir find, no bash. El error no avisa: da una lista vacía o corta.
- El signo decide: +30 más de, -30 menos de, 30 exactamente. Vale para -mtime y para -size.
- Las unidades de -size: c bytes, k, M y G (redondean para arriba); sin letra, bloques de 512 bytes.
- -type f primero es una buena costumbre: evita que las carpetas se cuelen.
- En un SOC: "qué archivos cambiaron en las últimas 24 horas" es find / -type f -mtime -1.
Para explorar: man find → /-newer (más nuevo que otro archivo), /-maxdepth, /-printf.
Variante: $VARIANTE
EOF
}

preguntas() {
    cat <<'EOF'
¿Qué recibe find si escribís -name *.log y en tu carpeta hay un suelto.log?
¿Qué diferencia hay entre -mtime 30, -mtime +30 y -mtime -30?
¿Por qué -size +3000 no quiere decir "más de 3000 bytes"?
¿Por qué ! -name '*.log' también trae carpetas?
EOF
}
