# Ejercicio del Gimnasio: comodines y llaves: generar nombres, mayúsculas y minúsculas, ocultos, dos
# terminaciones de una, rangos que cruzan de 09 a 10, y un nombre con corchetes de verdad.
# El Desafío comodines practica *, ? y [ ] simples. De las lecciones comodines y comodines-reglas (10 y 11).
# Pedido el 2026-12-28 ("todas las temáticas aprendidas en aula"). Spoiler: contiene la solución.

ATOMO_ID="patrones"
ATOMO_TITULO="comodines y llaves: elegir y generar nombres"
ATOMO_ACTO="gim"
ATOMO_COMANDOS="touch mv rm ls wc mkdir"
ATOMO_TIEMPO_BASE=420

_MESES=(enero febrero marzo abril mayo junio)
_ZONAS=(norte sur este oeste)
_COSAS=(playa boda obra planta fachada reunion taller equipo ruta puente)

plan() {
    case $NIVEL in
        0) TAREAS=(llaves mayus) ;;
        1) TAREAS=(ocultos dos) ;;
        2) TAREAS=(rango literal) ;;
        3) TAREAS=(mayus rango literal) ;;
        *) local -a pozo=(llaves mayus ocultos dos rango literal)
           tomar pozo 3 TAREAS
           ordenar_tareas llaves mayus ocultos dos rango literal ;;
    esac
    local i; local -a c; tomar _COSAS 10 c
    tomar _MESES 3 MES; tomar _ZONAS 3 ZON
    # fotos/: PNG con mayúsculas mezcladas y .jpg, algunos ocultos
    PNG=("${c[0]}.png" "${c[1]}.PNG" "${c[2]}.Png")
    (( NIVEL >= 2 )) && PNG+=("${c[3]} 2.pNG")
    NOPNG=("${c[4]}.gif" "png-${c[5]}.txt")
    JPG=("${c[6]}.jpg" "${c[7]}.jpg" "${c[8]}.jpg"); rnd_entre 1 3
    for (( i = 1; i <= R; i++ )); do JPG+=("${c[9]}-$i.jpg"); done
    rnd_entre 1 3; NOC=$R; for (( i = 1; i <= NOC; i++ )); do JPG+=(".${c[5]}-$i.jpg"); done
    # bajadas/: .log y .tmp
    SACAR=("${c[0]}.log" "${c[1]}.tmp" "${c[2]}.log" "${c[3]}.tmp")
    DEJAR=("${c[4]}.log.gz" "tmp.txt" "${c[6]}.csv" "log")
    # lotes 01 a 14: mover de A a B, cruzando la decena desde el nivel 2
    if (( NIVEL >= 2 )); then rnd_entre 6 8; LA=$R; rnd_entre 11 13; LB=$R; else LA=3; LB=7; fi
    # un archivo que se llama, de verdad, dia[1-3].txt
    elegir dia turno hoja; PRE=$E; LIT="$PRE[1-3].txt"
    MUTANTE_APLICA=1
    VARIANTE="tareas: ${TAREAS[*]} · ${MES[*]} × ${ZON[*]} · ${#PNG[@]} png · ${#JPG[@]} jpg ($NOC ocultos) · lotes $LA a $LB · $LIT"
}

_nombres_llaves() { local m z; for m in "${MES[@]}"; do for z in "${ZON[@]}"; do echo "$m-$z.txt"; done; done; }
_lote() { printf 'lote-%02d.csv\n' "$1"; }

generar() {
    local t f i
    for t in "${TAREAS[@]}"; do
        case $t in
            llaves)  mkdir -p informes ;;
            mayus)   mkdir -p fotos; for f in "${PNG[@]}" "${NOPNG[@]}"; do echo "$f" > "fotos/$f"; done ;;
            ocultos) mkdir -p album; for f in "${JPG[@]}"; do echo "$f" > "album/$f"; done; echo x > album/lista.txt; echo x > album/.nota.txt ;;
            dos)     mkdir -p bajadas; for f in "${SACAR[@]}" "${DEJAR[@]}"; do echo "$f" > "bajadas/$f"; done ;;
            rango)   mkdir -p lotes; for (( i = 1; i <= 14; i++ )); do echo "lote $i" > "lotes/$(_lote "$i")"; done ;;
            literal) mkdir -p agenda; for i in 1 2 3; do echo "$PRE $i" > "agenda/$PRE$i.txt"; done; : > "agenda/$LIT" ;;
        esac
    done
    return 0
}

consigna() {
    echo "Cada punto se puede hacer con UN comando (sin contar crear la carpeta). Probá primero el patrón con"
    echo "echo, que no toca nada."
    echo
    local t k=1
    for t in "${TAREAS[@]}"; do
        case $t in
            llaves)  echo "$k. Creá en informes/ un archivo vacío por cada mes y cada zona, con el nombre MES-ZONA.txt."
                     echo "   Meses: ${MES[*]}. Zonas: ${ZON[*]}. Son 9 archivos, y nada más." ;;
            mayus)   echo "$k. Mové a fotos/png/ (creala) todos los PNG de fotos/. Las cámaras escriben la terminación"
                     echo "   como quieren: mayúsculas, minúsculas o mezcladas. El resto se queda." ;;
            ocultos) echo "$k. ¿Cuántos archivos .jpg hay en album/, contando los ocultos? Escribí el número en jpg.txt" ;;
            dos)     echo "$k. Mové a descarte/ (creala) los archivos de bajadas/ que terminan en .log y los que terminan en"
                     echo "   .tmp. El resto se queda." ;;
            rango)   echo "$k. En lotes/ están lote-01.csv a lote-14.csv. Mové a turno/ (creala) los lotes $(printf %02d "$LA") a $(printf %02d "$LB"),"
                     echo "   los dos incluidos." ;;
            literal) echo "$k. Alguien se equivocó y en agenda/ quedó un archivo que se llama, tal cual, $LIT (con los"
                     echo "   corchetes). Borrá ese, y solo ese." ;;
        esac
        k=$(( k + 1 ))
    done
}

_hay() { [ -d "$1" ] && ( cd "$1" && find . -maxdepth 1 -type f ); }

verificar() {
    local t i a b
    for t in "${TAREAS[@]}"; do
        case $t in
            llaves)  inciso "informes/"; check_conjunto_txt "informes/ tiene los 9 archivos, y nada más" "$(_hay informes)" "$(_nombres_llaves)" ;;
            mayus)   inciso "fotos/"
                     check_conjunto_txt "fotos/png/ tiene todos los PNG, y nada más" "$(_hay fotos/png)" "$(printf '%s\n' "${PNG[@]}")"
                     check_conjunto_txt "en fotos/ queda el resto" "$(_hay fotos)" "$(printf '%s\n' "${NOPNG[@]}")" ;;
            ocultos) inciso "jpg.txt"; check_numero "jpg.txt tiene la cantidad" jpg.txt "${#JPG[@]}" ;;
            dos)     inciso "bajadas/ y descarte/"
                     check_conjunto_txt "descarte/ tiene los .log y los .tmp, y nada más" "$(_hay descarte)" "$(printf '%s\n' "${SACAR[@]}")"
                     check_conjunto_txt "en bajadas/ queda el resto" "$(_hay bajadas)" "$(printf '%s\n' "${DEJAR[@]}")" ;;
            rango)   inciso "lotes/ y turno/"
                     a=""; b=""
                     for (( i = 1; i <= 14; i++ )); do
                         if (( i >= LA && i <= LB )); then a+="$(_lote "$i")"$'\n'; else b+="$(_lote "$i")"$'\n'; fi
                     done
                     check_conjunto_txt "turno/ tiene los lotes pedidos, y nada más" "$(_hay turno)" "$a"
                     check_conjunto_txt "en lotes/ queda el resto" "$(_hay lotes)" "$b" ;;
            literal) inciso "agenda/"
                     check_falta "ya no está el archivo de los corchetes" "agenda/$LIT"
                     check_conjunto_txt "los otros tres siguen" "$(_hay agenda | grep -vF "$LIT")" "$(printf "$PRE%s.txt\n" 1 2 3)" ;;
        esac
    done
}

_resolver_impl() {
    local roto=$1 t i m z
    for t in "${TAREAS[@]}"; do
        if [ "$t" = "$roto" ]; then
            case $t.$(( SEMILLA % 2 )) in
                llaves.0)  for m in "${MES[@]}"; do touch "informes/$m-[a-z]*.txt"; done ;;     # corchetes: no generan
                llaves.1)  for m in "${MES[@]}"; do touch "informes/$m.txt"; done
                           for z in "${ZON[@]}"; do touch "informes/$z.txt"; done ;;            # listas sueltas, sin combinar
                mayus.0)   mkdir -p fotos/png; mv fotos/*.png fotos/png/ ;;
                mayus.1)   mkdir -p fotos/png; mv fotos/*.{png,PNG} fotos/png/ ;;               # falta la mezclada
                ocultos.0) ls album/*.jpg | wc -l > jpg.txt ;;                                  # sin ocultos
                ocultos.1) ls -A album | wc -l > jpg.txt ;;                                     # todo
                dos.0)     mkdir -p descarte; mv bajadas/*.log descarte/ ;;
                dos.1)     mkdir -p descarte; mv bajadas/*log* bajadas/*tmp* descarte/ ;;       # de más
                rango.0)   mkdir -p turno; mv lotes/lote-*["$(( LA % 10 ))"-9].csv turno/ ;;
                rango.1)   mkdir -p turno; mv lotes/lote-0[$LA-9].csv turno/ ;;
                literal.0) rm agenda/$PRE[1-3].txt ;;                                           # sin comillas: borra los otros
                literal.1) rm agenda/$PRE* ;;
            esac
            continue
        fi
        case $t in
            llaves)  for m in "${MES[@]}"; do for z in "${ZON[@]}"; do touch "informes/$m-$z.txt"; done; done ;;
            mayus)   mkdir -p fotos/png; mv fotos/*.[pP][nN][gG] fotos/png/ ;;
            ocultos) ls -d album/*.jpg album/.*.jpg | wc -l > jpg.txt ;;
            dos)     mkdir -p descarte; mv bajadas/*.{log,tmp} descarte/ ;;
            rango)   mkdir -p turno; for (( i = LA; i <= LB; i++ )); do mv "lotes/$(_lote "$i")" turno/; done ;;
            literal) rm "agenda/$LIT" ;;
        esac
    done
    return 0
}
resolver() { _resolver_impl ""; }
mutante() { _resolver_impl "${TAREAS[0]}"; }

pista1() {
    echo "¿Los nombres que necesitás ya existen (hay que ELEGIRLOS) o todavía no (hay que GENERARLOS)? No es la misma herramienta."
    tiene llaves && echo "Tenés dos listas y querés todas las combinaciones. ¿Qué pasa si ponés dos llaves en el mismo nombre?"
    tiene mayus && echo "Un corchete acepta un carácter de los que pongas. ¿Cuántas formas tiene cada una de las tres letras?"
    tiene ocultos && echo "El asterisco no ve los que empiezan con punto. ¿Cómo se lo decís aparte?"
    tiene dos && echo "Lo único que cambia entre los dos patrones es la terminación. ¿Podés escribir el resto una sola vez?"
    tiene rango && echo "Un corchete es UN carácter. ¿Te alcanza para un rango que pasa de una cifra a dos? ¿Qué cuenta con ceros adelante?"
    tiene literal && echo "Probá con echo: ¿qué ve rm si escribís el nombre así nomás? ¿Cómo le decís a bash que no interprete?"
    return 0
}

pista2() {
    echo "Dónde leer:"
    { tiene llaves || tiene dos || tiene rango; } && echo "  man bash   →  /Brace Expansion"
    { tiene mayus || tiene ocultos || tiene rango; } && echo "  man bash   →  /Pattern Matching"
    tiene ocultos && echo "  man ls     →  /--directory"
    tiene literal && echo "  man bash   →  /^QUOTING"
    return 0
}

pista3() {
    echo "Del manual:"
    echo
    if tiene llaves || tiene dos || tiene rango; then man_extracto bash '^ *Brace Expansion$' '^ *Tilde Expansion$' 14
    elif tiene literal; then man_extracto bash '^QUOTING' '^PARAMETERS' 12
    else man_extracto bash '^ *Pattern Matching$' '^ *Quote Removal$' 16; fi
    echo
    echo "  {a,b}-{1,2}     genera a-1 a-2 b-1 b-2, exista algo o no      · {08..12} cuenta con ceros"
    echo "  [aA]            UN carácter: a o A, y solo elige lo que existe"
    echo "  .*.jpg          los ocultos: el punto va escrito              · 'entre comillas', bash no toca nada"
    return 0
}

solucion() {
    echo "Una solución (hay otras):"
    echo
    local t m z
    for t in "${TAREAS[@]}"; do
        case $t in
            llaves)  m=$(IFS=,; echo "${MES[*]}"); z=$(IFS=,; echo "${ZON[*]}")
                     echo "  touch informes/{$m}-{$z}.txt"
                     echo "      # cada llave multiplica a la otra: 3 × 3 = 9 nombres" ;;
            mayus)   echo "  mkdir fotos/png && mv fotos/*.[pP][nN][gG] fotos/png/"
                     echo "      # un corchete por letra: p o P, n o N, g o G" ;;
            ocultos) echo "  ls -d album/*.jpg album/.*.jpg | wc -l > jpg.txt"
                     echo "      # el punto de los ocultos se escribe; -d = no entrar en carpetas" ;;
            dos)     echo "  mkdir descarte && mv bajadas/*.{log,tmp} descarte/"
                     echo "      # bash lo abre en bajadas/*.log bajadas/*.tmp, y después elige" ;;
            rango)   echo "  mkdir turno && mv lotes/lote-{$(printf %02d "$LA")..$(printf %02d "$LB")}.csv turno/"
                     (( LB > 9 )) && echo "      # con corchetes harían falta dos: lote-0[$LA-9].csv lote-1[0-$(( LB - 10 ))].csv"
                     (( LB > 9 )) || echo "      # también con corchetes: lote-0[$LA-$LB].csv" ;;
            literal) echo "  rm 'agenda/$LIT'"
                     echo "      # sin comillas, bash lo lee como patrón y borra ${PRE}1, ${PRE}2 y ${PRE}3" ;;
        esac
    done
}

despues() {
    cat <<EOF
- Comodines ELIGEN entre lo que existe; llaves GENERAN texto. Por eso touch d[1-3] crea un solo archivo raro.
- echo PATRÓN antes de mv o rm: muestra exactamente qué va a recibir el comando.
- [ ] es un solo carácter: [10-12] no es "de 10 a 12". Para números de dos cifras, {08..12}.
- * no ve los ocultos: es a propósito, para que rm * no se lleve la configuración.
- Los nombres raros van entre comillas simples: 'dia[1-3].txt', 'a b.txt', y con un guion adelante, ./-x.
- El truco del respaldo rápido: cp app.conf{,.bak} es cp app.conf app.conf.bak.
Para explorar: man bash → /nocaseglob, /dotglob, /globstar (se prenden con shopt -s).
Variante: $VARIANTE
EOF
}

preguntas() {
    cat <<'EOF'
¿Qué diferencia hay entre touch dia{1..3}.txt y touch dia[1-3].txt en una carpeta vacía?
¿Por qué lote-[08-12].csv no elige los lotes 08 a 12?
¿Por qué rm dia[1-3].txt no borra el archivo que se llama dia[1-3].txt?
¿Quién expande el *: bash o el comando? ¿Cómo lo comprobás?
EOF
}
