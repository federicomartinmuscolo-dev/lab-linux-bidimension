# Ejercicio del Gimnasio: los finales de línea de Windows (\r\n): encontrarlos (file, cat -A, od -c),
# sacarlos (tr -d '\r'), no vaciar el archivo al corregirlo y la trampa del \r escondido en la última
# columna de un CSV. De la lección finales-linea (36). Pedido el 2026-12-11. Spoiler: contiene la solución.

ATOMO_ID="finales-linea"
ATOMO_TITULO="finales de línea de Windows: encontrarlos y sacarlos"
ATOMO_ACTO="gim"
ATOMO_COMANDOS="file tr od grep cut"
ATOMO_TIEMPO_BASE=360

_PALABRAS=(respaldo servidor usuario clave registro informe puerto acceso contrato cliente)
_USUARIOS=(ana beto carla dani elena fabio gina hugo ines luis marta pedro)

# _lineas N → N renglones de texto, sin \r (usa el azar: solo desde plan)
_lineas() {
    local i out="" a b
    for (( i = 0; i < $1; i++ )); do
        elegir "${_PALABRAS[@]}"; a=$E; elegir "${_PALABRAS[@]}"; b=$E; rnd_entre 1 99
        out+="$a $R: revisar $b"$'\n'
    done
    L=$out
}
_crlf() { local t=$1; printf '%s' "${t//$'\n'/$'\r\n'}"; }

plan() {
    case $NIVEL in
        0) TAREAS=(convertir cuales) ;;
        1) TAREAS=(script cuales) ;;
        2) TAREAS=(contar lugar) ;;
        *) TAREAS=(csv contar lugar) ;;
    esac
    local i n

    # windows.txt
    rnd_entre 4 6; _lineas "$R"; UNIX_TXT=$L

    # docs/: unos con finales de Windows (algunos mezclados), otros no; desde el nivel 1, un señuelo:
    # un archivo sin \r cuyo NOMBRE dice CRLF
    local -a nom=(acta informe minuta nota pedido respuesta contrato anexo) tipo=(crlf crlf lf lf)
    barajar nom
    (( NIVEL >= 1 )) && tipo+=(mezcla lf)
    elegir crlf lf mezcla; tipo+=("$E")
    barajar tipo
    DOC_NOM=(); DOC_TXT=(); CRLF_LISTA=""
    for i in "${!tipo[@]}"; do
        rnd_entre 2 5; _lineas "$R"
        DOC_NOM[i]="${nom[i]}.txt"
        case ${tipo[i]} in
            crlf)   DOC_TXT[i]=$(_crlf "$L"; printf x) ;;
            lf)     DOC_TXT[i]="${L}x" ;;
            mezcla) DOC_TXT[i]="${L%%$'\n'*}"$'\r\n'"${L#*$'\n'}x" ;;   # solo la primera línea con \r
        esac
        DOC_TXT[i]=${DOC_TXT[i]%x}
        [ "${tipo[i]}" != lf ] && CRLF_LISTA+="${DOC_NOM[i]}"$'\n'
    done
    if (( NIVEL >= 1 )); then
        _lineas 2; DOC_NOM+=("guia-CRLF.txt"); DOC_TXT+=("$L")
    fi

    # roto.sh: un script escrito en Windows
    elegir "${_USUARIOS[@]}"; local u=$E
    SCRIPT=$'#!/bin/bash\n'"# saluda y cuenta"$'\n'"echo \"hola, $u\""$'\n'"echo \"listo\""$'\n'

    # mezcla.txt: algunas líneas con \r y otras no
    rnd_entre 7 10; n=$R; _lineas "$n"
    local -a ml; mapfile -t ml <<< "${L%$'\n'}"
    MEZCLA=""; N_CR=0
    for i in "${!ml[@]}"; do
        rnd 2
        if (( R == 1 || i == 0 )); then MEZCLA+="${ml[i]}"$'\r\n'; N_CR=$(( N_CR + 1 )); else MEZCLA+="${ml[i]}"$'\n'; fi
    done
    (( N_CR == n )) && { MEZCLA=${MEZCLA%$'\r\n'}$'\n'; N_CR=$(( N_CR - 1 )); }

    # config.ini: a corregir en el mismo archivo
    elegir 8080 8443 9090; local p=$E
    CONFIG=$'[servidor]\n'"puerto=$p"$'\n'"usuario=${u}"$'\n'$'registro=/var/log/app.log\n'

    # cuentas.csv de Windows: el estado es la ÚLTIMA columna, y ahí se esconde el \r
    local -a us=("${_USUARIOS[@]}"); barajar us
    CSV="usuario,area,estado"$'\n'; N_ACT=0
    for i in 0 1 2 3 4 5 6 7; do
        local ar es; elegir ventas sistemas legales; ar=$E
        elegir activo activo inactivo baja suspendido; es=$E; [ $i = 0 ] && es=activo; [ $i = 1 ] && es=inactivo
        [ "$es" = activo ] && N_ACT=$(( N_ACT + 1 ))
        local ar; elegir ventas sistemas legales; ar=$E
        CSV+="${us[i]},$ar,$es"$'\n'
    done
    CSV_WIN=$(_crlf "$CSV"; printf x); CSV_WIN=${CSV_WIN%x}

    MUTANTE_APLICA=1
    VARIANTE="tareas: ${TAREAS[*]} · ${#DOC_NOM[@]} documentos, $(printf '%s' "$CRLF_LISTA" | grep -c .) con \\r$( (( NIVEL >= 1 )) && echo ' · señuelo guia-CRLF.txt')"
}

generar() {
    _crlf "$UNIX_TXT" > windows.txt
    if tiene cuales; then
        mkdir docs; local i
        for i in "${!DOC_NOM[@]}"; do printf '%s' "${DOC_TXT[i]}" > "docs/${DOC_NOM[i]}"; done
    fi
    tiene script && _crlf "$SCRIPT" > roto.sh
    tiene contar && printf '%s' "$MEZCLA" > mezcla.txt
    tiene lugar && _crlf "$CONFIG" > config.ini
    tiene csv && printf '%s' "$CSV_WIN" > cuentas.csv
    return 0
}

consigna() {
    echo "Llegaron archivos escritos en Windows: ahí cada línea termina en \\r\\n, y en Linux solo en \\n."
    echo
    local t k=1
    for t in "${TAREAS[@]}"; do
        case $t in
            convertir) echo "$k. Guardá en unix.txt el contenido de windows.txt con finales de línea de Unix." ;;
            cuales)    echo "$k. Guardá en crlf.txt los archivos de docs/ que tienen finales de línea de Windows (aunque sea"
                       echo "   en una sola línea): solo el nombre, como acta.txt, uno por línea." ;;
            script)    echo "$k. roto.sh es un script escrito en Windows. Dejá en arreglado.sh el mismo script con finales de"
                       echo "   Unix, y que ./arreglado.sh se pueda ejecutar." ;;
            contar)    echo "$k. mezcla.txt tiene algunas líneas con final de Windows y otras no. Escribí en conteo.txt cuántas"
                       echo "   terminan en \\r\\n: solo el número." ;;
            lugar)     echo "$k. Corregí config.ini: que quede con finales de Unix, en el MISMO config.ini y con todo su contenido." ;;
            csv)       echo "$k. cuentas.csv (usuario,area,estado) viene de Windows. Escribí en activas.txt cuántas cuentas"
                       echo "   tienen el estado activo: solo el número. Ojo: el estado es la ÚLTIMA columna." ;;
        esac
        k=$(( k + 1 ))
    done
    echo
    echo "Los originales no se modifican (salvo config.ini, si te toca corregirlo)."
}

_igual() { [ "$(cat "$1" 2>/dev/null; printf x)" = "${2}x" ]; }
# _igual_win ARCHIVO TEXTO → ¿el archivo es TEXTO con finales de Windows? (sin $( ), que se come el \n final)
_igual_win() { [ "$(cat "$1" 2>/dev/null; printf x)" = "$(_crlf "$2"; printf x)" ]; }

verificar() {
    local t i
    for t in "${TAREAS[@]}"; do
        case $t in
            convertir) inciso "unix.txt"
                       [ -f unix.txt ] && check_eq "unix.txt no tiene ningún \\r" 0 "$(tr -cd '\r' < unix.txt | wc -c)"
                       check_contenido "unix.txt tiene el mismo texto, línea por línea" unix.txt "$UNIX_TXT" ;;
            cuales)    inciso "crlf.txt"
                       if [ -f crlf.txt ]; then
                           check_conjunto_txt "crlf.txt tiene los archivos con finales de Windows" \
                               "$(sed -e 's#^\./##' -e 's#^docs/##' -e 's/:.*$//' crlf.txt)" "$CRLF_LISTA"
                       else fail "crlf.txt tiene los archivos con finales de Windows" "existe crlf.txt" "no existe"; fi ;;
            script)    inciso "arreglado.sh"
                       check_contenido "arreglado.sh es el script sin los \\r" arreglado.sh "$SCRIPT"
                       check_eq "arreglado.sh se puede ejecutar" si "$([ -x arreglado.sh ] && echo si || echo no)"
                       [ -x arreglado.sh ] && _igual arreglado.sh "$SCRIPT" && \
                           check_eq "./arreglado.sh corre y termina con 'listo'" listo "$(./arreglado.sh 2>&1 | tail -n 1)" ;;
            contar)    inciso "conteo.txt"; check_numero "conteo.txt tiene cuántas líneas terminan en \\r\\n" conteo.txt "$N_CR" ;;
            lugar)     inciso "config.ini"
                       if _igual config.ini "$CONFIG"; then pass "config.ini quedó con finales de Unix y todo su contenido"
                       elif [ ! -s config.ini ]; then fail "config.ini quedó con finales de Unix y todo su contenido" "$(printf '%s' "$CONFIG" | grep -c .) líneas" "vacío o no existe"
                       else fail "config.ini quedó con finales de Unix y todo su contenido" "0 \\r y $(printf '%s' "$CONFIG" | grep -c .) líneas" \
                                 "$(tr -cd '\r' < config.ini | wc -c) \\r y $(grep -c '' config.ini) líneas"; fi ;;
            csv)       inciso "activas.txt"; check_numero "activas.txt tiene cuántas cuentas están activas" activas.txt "$N_ACT" ;;
        esac
    done
    inciso "originales"
    local ok=si
    _igual_win windows.txt "$UNIX_TXT" || ok=no
    if tiene cuales; then for i in "${!DOC_NOM[@]}"; do _igual "docs/${DOC_NOM[i]}" "${DOC_TXT[i]}" || ok=no; done; fi
    tiene script && { _igual_win roto.sh "$SCRIPT" || ok=no; }
    tiene contar && { _igual mezcla.txt "$MEZCLA" || ok=no; }
    tiene csv && { _igual cuentas.csv "$CSV_WIN" || ok=no; }
    check_eq "los originales siguen intactos" si "$ok"
}

_resolver_impl() {
    local roto=$1 t
    for t in "${TAREAS[@]}"; do
        if [ "$t" = "$roto" ]; then
            case $t in      # el error típico de cada tarea
                convertir) tr -d '\n' < windows.txt > unix.txt ;;                              # borra el \n en vez del \r
                script)    cp roto.sh arreglado.sh; chmod u+x arreglado.sh ;;                # se olvida de sacar el \r
                contar)    grep -c '' mezcla.txt > conteo.txt ;;                             # cuenta todas las líneas
                lugar)     tr -d '\r' < config.ini > config.ini ;;                            # lo vacía
                csv)       grep -c ',activo$' cuentas.csv > activas.txt ;;                    # el \r tapa el $: da 0
            esac
            continue
        fi
        case $t in
            convertir) tr -d '\r' < windows.txt > unix.txt ;;
            cuales)    file docs/* | grep 'CRLF.*line terminators' | cut -d: -f1 > crlf.txt ;;
            script)    tr -d '\r' < roto.sh > arreglado.sh; chmod u+x arreglado.sh ;;
            contar)    cat -A mezcla.txt | grep -c '\^M\$$' > conteo.txt ;;
            lugar)     tr -d '\r' < config.ini > config.tmp && mv config.tmp config.ini ;;
            csv)       tr -d '\r' < cuentas.csv | grep -c ',activo$' > activas.txt ;;
        esac
    done
    return 0
}
resolver() { _resolver_impl ""; }
mutante() { _resolver_impl "${TAREAS[0]}"; }

pista1() {
    echo "El \\r no se ve en pantalla: el archivo 'se ve bien' y anda mal. ¿Con qué lo hacés visible?"
    tiene cuales && echo "¿Hay un comando que te diga, para cada archivo, qué tipo de finales de línea tiene? ¿Qué palabra buscás en su salida, y cómo te asegurás de que esté en la descripción y no en el nombre?"
    { tiene convertir || tiene script || tiene lugar; } && echo "Sacar un carácter de todo un texto, ¿con qué lo hacías? ¿Ese comando acepta un nombre de archivo?"
    tiene lugar && echo "Si leés y escribís el MISMO archivo en un solo comando, ¿cuándo se vacía: antes o después de leerlo?"
    tiene contar && echo "Cuando lo hacés visible, ¿cómo se ve el final de una línea de Windows? ¿Podés contar las líneas que terminan así?"
    tiene csv && echo "Si el estado es lo último de la línea, ¿qué hay entre la palabra activo y el fin de línea en un archivo de Windows?"
    tiene script && echo "Para ejecutar un script con ./, además del contenido, ¿qué le hace falta al archivo?"
    return 0
}

pista2() {
    echo "Dónde leer:"
    echo "  man cat  →  /-A          man od  →  /-c          man file  (y probá file con uno de los archivos)"
    echo "  man tr   →  /-d   y la lista de secuencias: \\r es el retorno de carro"
    tiene script && echo "  man chmod →  /u+x"
    echo "  man ascii →  la tabla: CR es el 13 (\\r) y LF el 10 (\\n)"
    return 0
}

pista3() {
    echo "Del manual:"
    echo
    echo "── man cat"; man_opcion cat -A 3
    echo "── man od";  man_opcion od -c 3
    echo "── man tr";  man_opcion tr -d 3
    echo "  En cat -A, ^M es el \\r y \$ marca el fin de la línea: una línea de Windows termina en ^M\$."
    echo "  file dice 'with CRLF line terminators' (o 'CRLF, LF' si están mezclados)."
    return 0
}

solucion() {
    echo "Una solución (hay otras):"
    echo
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            convertir) echo "  tr -d '\\r' < windows.txt > unix.txt" ;;
            cuales)    echo "  file docs/* | grep 'CRLF.*line terminators' | cut -d: -f1 > crlf.txt"
                       echo "      # con grep CRLF a secas entra guia-CRLF.txt: el CRLF está en su NOMBRE, no en su contenido" ;;
            script)    echo "  tr -d '\\r' < roto.sh > arreglado.sh && chmod u+x arreglado.sh" ;;
            contar)    echo "  cat -A mezcla.txt | grep -c '\\^M\\\$\$'      # ^M\$ = \\r y fin de línea; \\^ y \\\$ son los caracteres"
                       echo "  (o: od -c mezcla.txt | grep -o '\\\\r' | wc -l)" ;;
            lugar)     echo "  tr -d '\\r' < config.ini > config.tmp && mv config.tmp config.ini"
                       echo "      # con > config.ini directo, bash lo vacía antes de que tr lo lea" ;;
            csv)       echo "  tr -d '\\r' < cuentas.csv | grep -c ',activo\$' > activas.txt"
                       echo "      # sin el tr, cada línea termina en activo\\r y ',activo\$' no encuentra ninguna" ;;
        esac
    done
}

despues() {
    cat <<EOF
- Windows termina las líneas con \\r\\n (CRLF) y Linux con \\n (LF). El \\r no se ve: cat -A lo muestra como ^M.
- Para encontrarlos: file (dice CRLF), cat -A (^M\$ al final) y od -c (los bytes, \\r \\n).
- Para sacarlos: tr -d '\\r' < viejo > nuevo. tr solo lee por < o por un pipe.
- Nunca leas y escribas el mismo archivo en un comando: > lo vacía antes. Usá uno temporal y mv.
- El \\r escondido rompe todo lo que mira el final de la línea: grep 'x\$', cut del último campo, comparar valores.
  Con un CSV de Windows, primero tr -d '\\r' y después el resto.
- En auditoría: un export de Excel o de un sistema Windows llega con CRLF; si un conteo te da 0, sospechá del \\r.
Para explorar: man file → /-b (sin el nombre); y dos2unix, que hace lo mismo que el tr (si está instalado).
Variante: $VARIANTE
EOF
}

preguntas() {
    cat <<'EOF'
¿Por qué un script escrito en Windows da "bad interpreter" aunque se vea bien con cat?
¿Por qué grep -c ',activo$' da 0 en un CSV de Windows?
¿Qué pasa con 'tr -d "\r" < config.ini > config.ini' y por qué?
¿Por qué 'file docs/* | grep CRLF' puede darte un archivo que no tiene ningún \r?
EOF
}
