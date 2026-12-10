# Ejercicio del Gimnasio: cuáles archivos son idénticos a uno de referencia, comparando huellas
# (sha256sum con varios archivos + grep + cut). Pedido el 2026-12-09. Spoiler: contiene la solución.

ATOMO_ID="sha-iguales"
ATOMO_TITULO="sha256sum: cuáles son idénticos y cuáles no"
ATOMO_ACTO="gim"
ATOMO_COMANDOS="sha256sum grep cut"
ATOMO_TIEMPO_BASE=360

_CLAVES=(puerto usuario carpeta reintentos tiempo_max nivel_log copias destino modo idioma)
_VALORES=(8080 9090 443 25 3 7 15 120 /srv/datos /var/backups operador auditor info debug es en)

plan() {
    case $NIVEL in
        0) TAREAS=(huella iguales) ;;
        1|2) TAREAS=(iguales distintos) ;;
        *) TAREAS=(huella iguales distintos) ;;
    esac

    # base.conf: líneas "clave = valor"; la primera siempre con números (para el cambio de un dígito)
    local -a claves=("${_CLAVES[@]}"); barajar claves
    local nl i; rnd_entre 5 8; nl=$R
    rnd_entre 1000 8999
    BASE="${claves[0]} = $R"$'\n'
    for (( i = 1; i < nl; i++ )); do elegir "${_VALORES[@]}"; BASE+="${claves[i]} = $E"$'\n'; done
    local ultimo=${claves[nl]}

    # los tipos de versión: copia idéntica, o distinta de alguna forma
    local -a tipos=(igual otra)
    (( NIVEL >= 1 )) && tipos+=(igual mismo espacio)    # mismo: un dígito cambiado, mismo tamaño
    (( NIVEL >= 2 )) && tipos+=(crlf sinsalto)
    local extra; rnd_entre 2 3; extra=$R
    for (( i = 0; i < extra; i++ )); do elegir igual otra; tipos+=("$E"); done
    barajar tipos

    # los nombres: v1…vN en una carpeta; desde el nivel 2, repartidos en versiones/2025 y versiones/2026
    # (con nombres repetidos entre las dos: ahí el nombre solo no alcanza, va la ruta)
    local -a nums=(); for (( i = 1; i <= ${#tipos[@]}; i++ )); do nums+=("$i"); done
    barajar nums
    V_RUTA=(); V_CONT=(); IGUALES=""; DISTINTOS=""
    local r c
    for i in "${!tipos[@]}"; do
        if (( NIVEL >= 2 )); then
            # 2025/v1, 2026/v1, 2025/v2, 2026/v2…: cada nombre está en las dos carpetas
            if (( i % 2 )); then r=2026; else r=2025; fi
            r="$r/v$(( i / 2 + 1 )).conf"
        else
            r="v${nums[i]}.conf"
        fi
        case ${tipos[i]} in
            igual)    c=$BASE ;;
            otra)     elegir "${_VALORES[@]}"; c="$BASE$ultimo = $E"$'\n' ;;
            mismo)    local d=${BASE:${#claves[0]}+3:1}; c="${claves[0]} = $(( (d + 1) % 10 ))${BASE:${#claves[0]}+4}" ;;
            espacio)  c="${BASE%$'\n'} "$'\n' ;;
            crlf)     c=${BASE//$'\n'/$'\r\n'} ;;
            sinsalto) c=${BASE%$'\n'} ;;
        esac
        V_RUTA[i]=$r; V_CONT[i]=$c
        if [ "${tipos[i]}" = igual ]; then IGUALES+="$r"$'\n'; else DISTINTOS+="$r"$'\n'; fi
    done
    V_TIPOS=("${tipos[@]}")
    MUTANTE_APLICA=1
    VARIANTE="tareas: ${TAREAS[*]} · ${#tipos[@]} versiones: ${tipos[*]}$( (( NIVEL >= 2 )) && echo ' · en 2025/ y 2026/')"
}

generar() {
    printf '%s' "$BASE" > base.conf
    local i
    for i in "${!V_RUTA[@]}"; do
        mkdir -p "versiones/$(dirname "${V_RUTA[i]}")"
        printf '%s' "${V_CONT[i]}" > "versiones/${V_RUTA[i]}"
    done
    return 0
}

consigna() {
    echo "En la sala hay un base.conf (la configuración aprobada) y una carpeta versiones/ con copias que"
    echo "circularon. No modifiques nada de eso."
    (( NIVEL >= 2 )) && echo "Las copias están repartidas en versiones/2025/ y versiones/2026/, y hay nombres repetidos."
    echo
    local t k=1 como="solo el nombre, como v3.conf"
    (( NIVEL >= 2 )) && como="la ruta, como versiones/2025/v1.conf"
    for t in "${TAREAS[@]}"; do
        case $t in
            huella)    echo "$k. Escribí en huella.txt la huella SHA-256 de base.conf: solo la huella, sin el nombre." ;;
            iguales)   echo "$k. Guardá en iguales.txt las copias IDÉNTICAS a base.conf ($como; una por línea)." ;;
            distintos) echo "$k. Guardá en distintos.txt las copias que NO son idénticas a base.conf (igual que arriba)." ;;
        esac
        k=$(( k + 1 ))
    done
}

# se aceptan con o sin "versiones/" adelante (por si trabajaste parado adentro)
_rutas() { sed -e 's#^\./##' -e 's#^versiones/##' "$@"; }
_check_rutas() {
    if [ ! -f "$2" ]; then fail "$1" "existe el archivo $2" "no existe"; return; fi
    check_conjunto_txt "$1" "$(_rutas "$2")" "$(printf '%s' "$3" | _rutas)"
}
_huella_base() { printf '%s' "$BASE" | sha256sum | cut -d' ' -f1; }

verificar() {
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            huella)    inciso "huella.txt"
                       if [ -f huella.txt ]; then
                           check_eq "huella.txt tiene solo la huella de base.conf" "$(_huella_base)" "$(tr -d ' \t\r\n' < huella.txt)"
                       else fail "huella.txt tiene solo la huella de base.conf" "existe huella.txt" "no existe"; fi ;;
            iguales)   inciso "iguales.txt"; _check_rutas "iguales.txt tiene las copias idénticas" iguales.txt "$IGUALES" ;;
            distintos) inciso "distintos.txt"; _check_rutas "distintos.txt tiene las copias distintas" distintos.txt "$DISTINTOS" ;;
        esac
    done
    inciso "originales"
    local i ok=si
    [ "$(cat base.conf 2>/dev/null; printf x)" = "${BASE}x" ] || ok=no
    for i in "${!V_RUTA[@]}"; do
        [ "$(cat "versiones/${V_RUTA[i]}" 2>/dev/null; printf x)" = "${V_CONT[i]}x" ] || ok=no
    done
    check_eq "base.conf y versiones/ siguen intactos" si "$ok"
}

_resolver_impl() {
    local roto=$1 t h glob=versiones/*
    (( NIVEL >= 2 )) && glob=versiones/*/*
    h=$(sha256sum base.conf | cut -d' ' -f1)
    for t in "${TAREAS[@]}"; do
        case $t in
            huella)
                if [ "$roto" = huella ]; then sha256sum base.conf > huella.txt
                else sha256sum base.conf | cut -d' ' -f1 > huella.txt; fi ;;
            iguales|distintos)
                local f=$t.txt op=""; [ "$t" = distintos ] && op=-v
                if [ "$roto" = "$t" ]; then
                    # el error típico: comparar por tamaño (el de un dígito cambiado pesa lo mismo)
                    local tam x; tam=$(wc -c < base.conf); : > "$f"
                    for x in $glob; do
                        if [ "$t" = iguales ]; then [ "$(wc -c < "$x")" = "$tam" ] && echo "$x" >> "$f"
                        else [ "$(wc -c < "$x")" = "$tam" ] || echo "$x" >> "$f"; fi
                    done
                else
                    # shellcheck disable=SC2086
                    sha256sum $glob | grep $op "$h" | cut -d' ' -f3 > "$f"
                fi ;;
        esac
    done
    return 0
}
resolver() { _resolver_impl ""; }
mutante() { _resolver_impl "${TAREAS[0]}"; }

pista1() {
    echo "Dos archivos pueden verse iguales con cat y no serlo: un espacio al final, un dígito, un fin de línea."
    echo "¿Qué número resume TODO el contenido de un archivo, de modo que un solo byte distinto lo cambie?"
    tiene huella && echo "La salida de ese comando trae dos cosas en la misma línea. ¿Con qué te quedás solo con la primera?"
    { tiene iguales || tiene distintos; } && echo "Si calculás ese número para todas las copias de una vez, ¿cómo te quedás con las líneas que traen el de base.conf (o con las que no)?"
    return 0
}

pista2() {
    echo "Dónde leer:"
    echo "  man sha256sum    (el formato de cada línea de salida: huella, dos espacios, ruta)"
    echo "  man grep         /-v"
    echo "  man cut          /-d   /-f"
    echo "Y el comodín de bash: un * (o */*) le pasa todos los archivos de una carpeta a un comando."
    return 0
}

pista3() {
    echo "Del manual:"
    echo
    echo "── man sha256sum: con varios archivos, una línea por archivo: HUELLA, dos espacios y la RUTA."
    echo
    echo "── man grep"
    man_opcion grep -v 3
    echo "── man cut"
    man_opcion cut -d 3
    man_opcion cut -f 4
    echo "Ojo con cut -d' ': entre la huella y la ruta hay DOS espacios, así que la ruta es el campo 3."
    return 0
}

solucion() {
    local glob=versiones/*; (( NIVEL >= 2 )) && glob=versiones/*/*
    echo "Una solución (hay otras):"
    echo
    tiene huella && echo "  sha256sum base.conf | cut -d' ' -f1 > huella.txt"
    echo "  sha256sum base.conf                 # mirás (o copiás) la huella"
    tiene iguales && echo "  sha256sum $glob | grep 'HUELLA' | cut -d' ' -f3 > iguales.txt"
    tiene distintos && echo "  sha256sum $glob | grep -v 'HUELLA' | cut -d' ' -f3 > distintos.txt"
    echo
    echo "  Todo en uno, sin copiar la huella:"
    echo "  sha256sum $glob | grep \"\$(sha256sum base.conf | cut -d' ' -f1)\" | cut -d' ' -f3"
    echo
    echo "La trampa: ni cat ni el tamaño alcanzan (un dígito cambiado pesa lo mismo; un espacio o un \\r no se ven)."
}

despues() {
    cat <<EOF
- Una huella cambia si cambia UN byte: es la forma segura de decir "idénticos". cat engaña y el tamaño también.
- sha256sum acepta muchos archivos: el comodín (versiones/*) lo arma bash antes de que arranque el comando.
- La línea es "huella  ruta" (dos espacios): cut -d' ' -f1 da la huella y -f3 la ruta.
- \$( … ) corre un comando y pega su salida en ese lugar (va entre comillas dobles).
- Para dos archivos y una respuesta sí/no, cmp -s alcanza; para "cuáles de estos N", huellas.
Para explorar: man sha256sum → /--tag y /-c (comprobar una lista guardada).
Variante: $VARIANTE
EOF
}

preguntas() {
    cat <<'EOF'
¿Por qué dos archivos del mismo tamaño pueden tener huellas distintas?
¿Por qué 'cut -d" " -f2' no te da la ruta en la salida de sha256sum?
¿Quién expande el * de 'sha256sum versiones/*': sha256sum o bash? ¿Qué cambia eso?
Si tenés que comparar dos archivos y nada más, ¿qué usarías y por qué?
EOF
}
