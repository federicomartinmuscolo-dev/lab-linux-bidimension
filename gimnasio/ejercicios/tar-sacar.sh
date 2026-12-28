# Ejercicio del Gimnasio: sacar cosas de un tar sin romper nada: a una carpeta aparte, un solo
# archivo, contar, leer sin extraer, sacar la carpeta de adelante y recuperar sin pisar.
# El Desafío tar-empaquetar practica sobre todo crear. De la lección tar-extraer (22; y listar, de la 21).
# Pedido el 2026-12-28 ("todas las temáticas aprendidas en aula"). Spoiler: contiene la solución.

ATOMO_ID="tar-sacar"
ATOMO_TITULO="tar: mirar adentro y extraer con cuidado"
ATOMO_ACTO="gim"
ATOMO_COMANDOS="tar grep wc"
ATOMO_REQUIERE="xz"
ATOMO_TIEMPO_BASE=480

_PROY=(portal facturador agenda stock turnero)
_EXTRA=(etc/red.conf etc/correo.conf bin/limpiar.sh docs/guia/indice.txt docs/cambios.txt datos/zonas.csv)

plan() {
    case $NIVEL in
        0) TAREAS=(adentro uno) ;;
        1) TAREAS=(contar plano) ;;
        2) TAREAS=(leer conservar) ;;
        3) TAREAS=(uno plano conservar) ;;
        *) local -a pozo=(adentro uno contar leer plano conservar)
           tomar pozo 3 TAREAS
           ordenar_tareas adentro uno contar leer plano conservar ;;
    esac
    rnd_entre 10 99; ID=$R
    # la entrega de otro equipo: sin carpeta contenedora. Desde el nivel 2 puede venir en xz
    ENT="entrega-$ID.tar.gz"
    (( NIVEL >= 2 )) && { elegir gz xz; ENT="entrega-$ID.tar.$E"; }
    local -a x; rnd_entre 2 5; tomar _EXTRA "$R" x
    MIEMBROS=(LEEME.txt etc/app.conf etc/db.conf bin/instalar.sh docs/guia/inicio.txt "${x[@]}")
    elegir etc/app.conf etc/db.conf bin/instalar.sh docs/guia/inicio.txt; UNO=$E
    elegir etc/db.conf docs/guia/inicio.txt; LEER=$E
    # el código viene adentro de una carpeta con la versión
    local -a p; tomar _PROY 2 p
    rnd_entre 1 4; PV="${p[0]}-$R.$(( ID % 10 ))"
    CODIGO=(src/main.c src/util.c Makefile)
    # el respaldo de una carpeta en la que seguiste trabajando
    TRAB=${p[1]}; elegir proveedores.txt tarifas.txt feriados.txt; PERDIDO=$E
    MUTANTE_APLICA=1
    VARIANTE="tareas: ${TAREAS[*]} · $ENT (${#MIEMBROS[@]} archivos) · uno: $UNO · leer: $LEER · $PV · perdido: $TRAB/$PERDIDO"
}

_texto() { printf '# %s\nentrega %s\n' "$1" "$ID"; }

generar() {
    local m t
    if tiene adentro || tiene uno || tiene contar || tiene leer; then
        for m in "${MIEMBROS[@]}"; do mkdir -p ".armado/$(dirname "$m")"; _texto "$m" > ".armado/$m"; done
        ( cd .armado && tar -caf "../$ENT" * )
    fi
    if tiene plano; then
        for m in "${CODIGO[@]}"; do mkdir -p ".armado2/$PV/$(dirname "$m")"; _texto "$m" > ".armado2/$PV/$m"; done
        tar -czf codigo.tar.gz -C .armado2 "$PV"
    fi
    if tiene conservar; then
        mkdir -p "$TRAB"; _texto "clientes de antes" > "$TRAB/clientes.txt"; _texto "$PERDIDO" > "$TRAB/$PERDIDO"
        _texto "notas" > "$TRAB/notas.txt"
        tar -czf respaldo.tar.gz "$TRAB"
        rm "$TRAB/$PERDIDO"; echo "cliente nuevo, cargado hoy" >> "$TRAB/clientes.txt"
    fi
    rm -rf .armado .armado2
    return 0
}

consigna() {
    echo "Acá se extrae con cuidado: nada tiene que quedar suelto en la sala ni pisar lo que ya está."
    echo "Los .tar que te dieron no se modifican ni se borran."
    echo
    local t k=1
    for t in "${TAREAS[@]}"; do
        case $t in
            adentro)   echo "$k. Extraé todo $ENT adentro de una carpeta nueva, recibido/." ;;
            uno)       echo "$k. De $ENT, extraé SOLO $UNO adentro de una carpeta nueva, solo/."
                       echo "   Tiene que quedar en solo/$UNO." ;;
            contar)    echo "$k. Sin extraer nada: ¿cuántos ARCHIVOS hay en $ENT? Las carpetas no cuentan. Escribí el"
                       echo "   número en contar.txt" ;;
            leer)      echo "$k. Guardá en leer.txt lo que dice $LEER, que está adentro de $ENT, sin dejar el"
                       echo "   archivo extraído en ningún lado." ;;
            plano)     echo "$k. codigo.tar.gz trae todo adentro de una carpeta, $PV/. Extraelo en una carpeta nueva,"
                       echo "   plano/, sin esa carpeta: tiene que quedar plano/Makefile, no plano/$PV/Makefile." ;;
            conservar) echo "$k. De la carpeta $TRAB/ se borró por error $PERDIDO. Está en respaldo.tar.gz: recuperalo en su"
                       echo "   lugar. Ojo: hoy cargaste algo en $TRAB/clientes.txt, y ese cambio NO está en el respaldo." ;;
        esac
        k=$(( k + 1 ))
    done
}

_hay() { [ -d "$1" ] && ( cd "$1" && find . -type f ); }

verificar() {
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            adentro)   inciso "recibido/"; check_conjunto_txt "recibido/ tiene la entrega completa" "$(_hay recibido)" "$(printf '%s\n' "${MIEMBROS[@]}")" ;;
            uno)       inciso "solo/"; check_conjunto_txt "solo/ tiene ese archivo, con su ruta, y nada más" "$(_hay solo)" "$UNO" ;;
            contar)    inciso "contar.txt"; check_numero "contar.txt tiene la cantidad de archivos" contar.txt "${#MIEMBROS[@]}" ;;
            leer)      inciso "leer.txt"; check_contenido "leer.txt tiene el contenido del archivo" leer.txt "$(_texto "$LEER")"$'\n' ;;
            plano)     inciso "plano/"; check_conjunto_txt "plano/ tiene el código, sin la carpeta $PV/" "$(_hay plano)" "$(printf '%s\n' "${CODIGO[@]}")" ;;
            conservar) inciso "$TRAB/"
                       check_contenido "$PERDIDO volvió a su lugar" "$TRAB/$PERDIDO" "$(_texto "$PERDIDO")"$'\n'
                       check_eq "lo que cargaste hoy en clientes.txt sigue ahí" 1 "$(grep -c '^cliente nuevo, cargado hoy$' "$TRAB/clientes.txt" 2>/dev/null)" ;;
        esac
    done
    local s n=0
    for s in etc bin docs datos LEEME.txt src Makefile "$PV" "$PERDIDO" app.conf db.conf instalar.sh inicio.txt; do [ -e "$s" ] && n=$(( n + 1 )); done
    inciso "la sala"
    check_eq "cosas del tar que quedaron sueltas en la sala" 0 "$n"
}

_resolver_impl() {
    local roto=$1 t
    for t in "${TAREAS[@]}"; do
        if [ "$t" = "$roto" ]; then
            case $t.$(( SEMILLA % 2 )) in
                adentro.0)   tar -xf "$ENT" ;;                                         # todo suelto
                adentro.1)   tar -xf "$ENT" -C recibido 2>/dev/null ;;                 # la carpeta no existe
                uno.0)       mkdir -p solo; tar -xf "$ENT" -C solo ;;                  # todo
                uno.1)       mkdir -p solo; tar -xf "$ENT" -C solo "${UNO##*/}" 2>/dev/null ;;   # sin la ruta interna
                contar.0)    tar -tf "$ENT" | wc -l > contar.txt ;;                    # cuenta las carpetas
                contar.1)    tar -tf "$ENT" | grep -c '/$' > contar.txt; echo 1 >> contar.txt ;;
                leer.0)      tar -xf "$ENT" "$LEER"; cat "$LEER" > leer.txt ;;         # quedó extraído
                leer.1)      tar -tf "$ENT" "$LEER" > leer.txt ;;                      # el nombre, no el contenido
                plano.0)     mkdir -p plano; tar -xf codigo.tar.gz -C plano ;;
                plano.1)     mkdir -p plano; tar -xf codigo.tar.gz -C plano --strip-components=2 ;;   # saca de más
                conservar.0) tar -xf respaldo.tar.gz ;;                                # pisa clientes.txt
                conservar.1) mkdir -p tmp; tar -xf respaldo.tar.gz -C tmp; rm -r "$TRAB"; mv "tmp/$TRAB" . ;;
            esac
            continue
        fi
        case $t in
            adentro)   mkdir -p recibido; tar -xf "$ENT" -C recibido ;;
            uno)       mkdir -p solo; tar -xf "$ENT" -C solo "$UNO" ;;
            contar)    tar -tf "$ENT" | grep -c -v '/$' > contar.txt ;;
            leer)      tar -xf "$ENT" -O "$LEER" > leer.txt ;;
            plano)     mkdir -p plano; tar -xf codigo.tar.gz -C plano --strip-components=1 ;;
            conservar) tar -xf respaldo.tar.gz "$TRAB/$PERDIDO" ;;
        esac
    done
    return 0
}
resolver() { _resolver_impl ""; }
mutante() { _resolver_impl "${TAREAS[0]}"; }

pista1() {
    echo "Antes de extraer, listá: ¿qué rutas hay adentro? ¿Hay una carpeta que contenga todo, o vienen sueltas?"
    { tiene adentro || tiene uno || tiene plano; } && echo "¿Quién crea la carpeta de destino: vos o tar? ¿Cómo le decís que trabaje parado en otro lugar?"
    { tiene uno || tiene conservar; } && echo "Para pedirle un solo archivo hay que nombrarlo como está ADENTRO, con toda su ruta."
    tiene contar && echo "En la lista, ¿en qué se distinguen las carpetas de los archivos? Mirá cómo termina cada línea."
    tiene leer && echo "¿Se puede mandar el contenido a la salida normal en lugar de escribirlo en el disco?"
    tiene plano && echo "La ruta de adentro tiene un nivel de más adelante. ¿Se le puede pedir que lo saque?"
    tiene conservar && echo "Si extraés todo, ¿qué pasa con los archivos que ya existen? ¿Necesitás todo?"
    return 0
}

pista2() {
    echo "Dónde leer:"
    echo "  man tar  →  /--list   /--extract"
    { tiene adentro || tiene uno || tiene plano; } && echo "  man tar  →  /--directory"
    tiene leer && echo "  man tar  →  /--to-stdout"
    tiene plano && echo "  man tar  →  /--strip-components"
    tiene conservar && echo "  man tar  →  /--keep-old-files   (o pedí solo el que falta)"
    tiene contar && echo "  man grep →  /--invert-match   y   /--count"
    return 0
}

pista3() {
    echo "Del manual:"
    echo
    man_opcion tar -t 6
    { tiene adentro || tiene uno || tiene plano; } && man_opcion tar -C 5
    tiene leer && man_opcion tar -O 4
    tiene plano && man_opcion tar --strip-components 4
    tiene conservar && man_opcion tar -k 4
    echo "  tar -tf X.tar.gz                       listar        · f = el archivo que sigue"
    echo "  tar -xf X.tar.gz -C CARPETA RUTA       extraer solo RUTA, parado en CARPETA (que ya tiene que existir)"
    echo "  para extraer no hace falta decir z ni J: tar se da cuenta solo"
    return 0
}

solucion() {
    echo "Una solución (hay otras):"
    echo
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            adentro)   echo "  mkdir recibido && tar -xf $ENT -C recibido"
                       echo "      # sin -C, la entrega se desparrama en tu carpeta" ;;
            uno)       echo "  mkdir solo && tar -xf $ENT -C solo $UNO"
                       echo "      # la ruta va como sale en tar -tf; con el nombre solo dice 'Not found in archive'" ;;
            contar)    echo "  tar -tf $ENT | grep -c -v '/\$' > contar.txt"
                       echo "      # las carpetas terminan en /; -v las saca y -c cuenta el resto" ;;
            leer)      echo "  tar -xf $ENT -O $LEER > leer.txt"
                       echo "      # -O (o mayúscula) manda el contenido a la salida, no al disco" ;;
            plano)     echo "  mkdir plano && tar -xf codigo.tar.gz -C plano --strip-components=1"
                       echo "      # le saca 1 nivel al principio de cada ruta: $PV/" ;;
            conservar) echo "  tar -xf respaldo.tar.gz $TRAB/$PERDIDO"
                       echo "      # solo el que falta. También: tar -xkf respaldo.tar.gz  (-k = no pisar lo que existe)"
                       echo "      # tar -xf respaldo.tar.gz a secas pisa clientes.txt sin preguntar" ;;
        esac
    done
}

despues() {
    cat <<EOF
- La costumbre: tar -tf X | head antes de extraer. ¿Trae carpeta contenedora? Si no, mkdir y -C.
- tar pisa sin preguntar. Para recuperar algo: pedí solo ese archivo, extraé aparte, o usá -k.
- Para extraer alcanza con -xf: reconoce gz y xz. Para crear sí hay que decirlo (-z, -J).
- --strip-components=N saca N niveles; con uno de más, los archivos de arriba desaparecen sin aviso.
- En auditoría (ISO 27001, control 8.13): un respaldo que nunca se probó restaurar no es evidencia de nada.
  Restaurar un archivo aparte y compararlo es la prueba.
Para explorar: man tar → /--wildcards, /--exclude, /--diff (compara el tar contra el disco).
Variante: $VARIANTE
EOF
}

preguntas() {
    cat <<'EOF'
¿Por qué conviene listar un tar ajeno antes de extraerlo?
¿Qué pasa con un archivo que modificaste si extraés el respaldo completo encima?
¿Por qué tar -xf x.tar.gz db.conf falla si adentro está etc/db.conf?
¿Qué hace --strip-components=2 con un archivo que está a un solo nivel?
EOF
}
