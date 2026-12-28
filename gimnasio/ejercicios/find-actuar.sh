# Ejercicio del Gimnasio: que find haga algo con lo que encuentra: mover, copiar, borrar (con la
# lista probada antes), carpetas vacías, xargs con espacios en los nombres, y "esto o aquello".
# De la lección find-acciones (17). Pedido el 2026-12-28 ("todas las temáticas aprendidas en aula").
# Spoiler: contiene la solución.

ATOMO_ID="find-actuar"
ATOMO_TITULO="find: mover, copiar y borrar lo que encuentra"
ATOMO_ACTO="gim"
ATOMO_COMANDOS="find mv cp xargs wc"
ATOMO_TIEMPO_BASE=540

_CARPETAS=(norte sur centro oeste litoral cuyo)
_BASES=(factura legajo remito acta balance pedido recibo contrato minuta planilla informe nomina)

# _sumar LISTA ruta bytes días QUEDA(si|no) → agrega el archivo al escenario de esa tarea
_sumar() { local -n _l=$1; _l+=("$2|$3|$4|$5"); }

plan() {
    case $NIVEL in
        0) TAREAS=(mover vacias) ;;
        1) TAREAS=(copiar borrar) ;;
        2) TAREAS=(lineas dos) ;;
        3) TAREAS=(copiar borrar dos) ;;
        *) local -a pozo=(mover vacias copiar borrar lineas dos)
           tomar pozo 3 TAREAS
           ordenar_tareas mover vacias copiar borrar lineas dos ;;
    esac
    local -a c b; tomar _CARPETAS 3 c; tomar _BASES 12 b
    rnd_entre 2000 5000; N=$R; (( N % 1024 == 0 )) && N=$(( N + 1 ))
    local i

    MOV=()
    _sumar MOV "${c[0]}/${b[0]}.tmp" 50 1 no
    _sumar MOV "${c[1]}/viejos/${b[1]} final.tmp" 60 1 no           # un espacio en el nombre
    _sumar MOV "${c[2]}/.${b[2]}.tmp" 70 1 no                       # oculto
    _sumar MOV "${c[0]}/${b[3]}.txt" 80 1 si
    _sumar MOV "${c[1]}/${b[4]}.tmp.txt" 90 1 si
    _sumar MOV "${c[2]}/${b[5]}.csv" 40 1 si

    COP=()
    _sumar COP "${c[0]}/${b[0]}.dat" $(( N + 1 )) 1 no
    _sumar COP "${c[1]}/2025/${b[1]} anual.dat" $(( N + 1800 )) 1 no
    _sumar COP "${c[2]}/${b[2]}.csv" $(( N + 700 )) 1 no
    _sumar COP "${c[0]}/${b[3]}.dat" "$N" 1 si                      # el borde exacto
    _sumar COP "${c[1]}/${b[4]}.dat" $(( N - 900 )) 1 si
    _sumar COP "${c[2]}/2025/${b[5]}.csv" 300 1 si

    BOR=()
    _sumar BOR "${c[0]}/${b[0]}.bak" 100 45 no
    _sumar BOR "${c[1]}/semanal/${b[1]} v2.bak" 120 90 no
    _sumar BOR "${c[2]}/.${b[2]}.bak" 130 200 no
    _sumar BOR "${c[0]}/${b[3]}.bak" 140 5 si                       # .bak, pero nuevo
    _sumar BOR "${c[1]}/${b[4]}.sql" 150 120 si                     # viejo, pero no es .bak
    _sumar BOR "${c[2]}/semanal/${b[5]}.bak.sql" 160 80 si

    DOS=()
    _sumar DOS "${c[0]}/.${b[0]}.swp" 20 1 no
    _sumar DOS "${c[1]}/${b[1]}.swp" 20 1 no
    _sumar DOS "${c[2]}/src/${b[2]}.tmp" 20 1 no
    _sumar DOS "${c[0]}/${b[3]} 1.tmp" 20 1 no
    _sumar DOS "${c[1]}/${b[4]}.c" 20 1 si
    _sumar DOS "${c[2]}/${b[5]}.h" 20 1 si
    _sumar DOS "${c[2]}/src/${b[6]}.tmpl" 20 1 si

    VAC=("${c[0]}/enero" "${c[1]}/.papelera" "${c[2]}/bajas 2024")
    VAC_NO=("${c[0]}/febrero/.guardar" "${c[1]}/marzo/${b[7]}.txt" "${c[2]}/vacio.txt")   # esto se queda

    LIN=(); TOTAL=0
    for i in 0 1 2 3; do
        rnd_entre 3 25; TOTAL=$(( TOTAL + R ))
        case $i in
            0) LIN+=("${c[0]}/${b[8]}.log|$R") ;;
            1) LIN+=("${c[1]}/viejos/${b[9]} noche.log|$R") ;;
            2) LIN+=("${c[2]}/${b[10]}.log|$R") ;;
            3) LIN+=("${c[2]}/viejos/.${b[11]}.log|$R") ;;
        esac
    done
    rnd_entre 4 9; LIN+=("${c[0]}/notas.txt|$R")                     # no es .log
    MUTANTE_APLICA=1
    VARIANTE="tareas: ${TAREAS[*]} · más de $N bytes · $TOTAL líneas de log"
}

_armar() {   # _armar CARPETA NOMBRE_LISTA
    local -n _la=$2; local l r t d q
    for l in "${_la[@]}"; do
        IFS='|' read -r r t d q <<< "$l"
        mkdir -p "$1/$(dirname "$r")"
        head -c "$t" /dev/zero | tr '\0' 'x' > "$1/$r"
        touch -d "$d days ago" "$1/$r"
    done
}
# _lista NOMBRE_LISTA si|no|todo [base] → las rutas (o solo los nombres) de esa parte del escenario
_lista() {
    local -n _la=$1; local l r t d q
    for l in "${_la[@]}"; do
        IFS='|' read -r r t d q <<< "$l"
        [ "$2" = todo ] || [ "$q" = "$2" ] || continue
        if [ "${3:-}" = base ]; then echo "${r##*/}"; else echo "$r"; fi
    done
}

generar() {
    local t l r n i
    for t in "${TAREAS[@]}"; do
        case $t in
            mover)  _armar recepcion MOV ;;
            copiar) _armar proyectos COP ;;
            borrar) _armar respaldos BOR ;;
            dos)    _armar codigo DOS ;;
            vacias) for r in "${VAC[@]}"; do mkdir -p "usuarios/$r"; done
                    for r in "${VAC_NO[@]}"; do mkdir -p "usuarios/$(dirname "$r")"; : > "usuarios/$r"; done ;;
            lineas) for l in "${LIN[@]}"; do
                        r=${l%|*}; n=${l#*|}; mkdir -p "registros/$(dirname "$r")"
                        for (( i = 1; i <= n; i++ )); do echo "evento $i"; done > "registros/$r"
                    done ;;
        esac
    done
    return 0
}

consigna() {
    echo "Las carpetas tienen subcarpetas, y lo oculto también cuenta. Antes de mover o borrar, mirá la lista."
    echo
    local t k=1
    for t in "${TAREAS[@]}"; do
        case $t in
            mover)  echo "$k. Mové a cuarentena/ (creala) todos los archivos de recepcion/ que terminan en .tmp, estén en"
                    echo "   la subcarpeta que estén. Van sueltos, sin subcarpetas. El resto no se toca." ;;
            copiar) echo "$k. COPIÁ a grandes/ (creala) los archivos de proyectos/ que pesan más de $N bytes, sueltos."
                    echo "   Los originales se quedan donde están." ;;
            borrar) echo "$k. Borrá de respaldos/ los archivos .bak que no se modifican hace más de 30 días. Los .bak"
                    echo "   nuevos y los otros archivos se quedan." ;;
            vacias) echo "$k. Borrá las CARPETAS vacías que hay dentro de usuarios/. Los archivos no se tocan, aunque"
                    echo "   pesen 0 bytes." ;;
            lineas) echo "$k. ¿Cuántas líneas suman en total todos los .log de registros/? Escribí solo el número en"
                    echo "   lineas.txt" ;;
            dos)    echo "$k. Borrá de codigo/ los archivos que terminan en .swp o en .tmp. El resto se queda." ;;
        esac
        k=$(( k + 1 ))
    done
}

_hay() { [ -d "$1" ] && ( cd "$1" && find . -type f ); }

verificar() {
    local t r mal
    for t in "${TAREAS[@]}"; do
        case $t in
            mover)  inciso "recepcion/ y cuarentena/"
                    check_conjunto_txt "cuarentena/ tiene los .tmp, sueltos, y nada más" "$(_hay cuarentena)" "$(_lista MOV no base)"
                    check_conjunto_txt "en recepcion/ queda el resto" "$(_hay recepcion)" "$(_lista MOV si)" ;;
            copiar) inciso "proyectos/ y grandes/"
                    check_conjunto_txt "grandes/ tiene los que pesan más de $N bytes, sueltos" "$(_hay grandes)" "$(_lista COP no base)"
                    check_conjunto_txt "proyectos/ sigue completo" "$(_hay proyectos)" "$(_lista COP todo)" ;;
            borrar) inciso "respaldos/"
                    check_conjunto_txt "respaldos/ tiene solo lo que tenía que quedar" "$(_hay respaldos)" "$(_lista BOR si)" ;;
            vacias) inciso "usuarios/"
                    mal=0; for r in "${VAC[@]}"; do [ -d "usuarios/$r" ] && mal=$(( mal + 1 )); done
                    check_eq "carpetas vacías que quedan" 0 "$mal"
                    check_conjunto_txt "los archivos siguen todos" "$(_hay usuarios)" "$(printf '%s\n' "${VAC_NO[@]}")" ;;
            lineas) inciso "lineas.txt"; check_numero "lineas.txt tiene el total" lineas.txt "$TOTAL" ;;
            dos)    inciso "codigo/"
                    check_conjunto_txt "codigo/ tiene solo lo que tenía que quedar" "$(_hay codigo)" "$(_lista DOS si)" ;;
        esac
    done
}

_resolver_impl() {
    local roto=$1 t
    for t in "${TAREAS[@]}"; do
        if [ "$t" = "$roto" ]; then
            case $t.$(( SEMILLA % 2 )) in
                mover.0)  mkdir -p cuarentena; find recepcion -name '*.tmp' | xargs mv -t cuarentena/ 2>/dev/null ;;  # se corta en el espacio
                mover.1)  find recepcion -name '*.tmp' -exec mv {} cuarentena \; ;;          # sin crearla: queda UN archivo
                copiar.0) mkdir -p grandes; find proyectos -type f -size "+${N}c" -exec mv -t grandes {} + ;;
                copiar.1) mkdir -p grandes; find proyectos -type f -size +$(( N / 1024 ))k -exec cp -t grandes {} + ;;   # k redondea
                borrar.0) find respaldos -name '*.bak' -delete ;;                             # también los nuevos
                borrar.1) find respaldos -type f -mtime +30 -delete ;;                        # también los .sql
                vacias.0) find usuarios -empty -delete ;;                                     # también archivos de 0 bytes
                vacias.1) rmdir usuarios/* 2>/dev/null ;;                                     # solo mira el primer nivel
                lineas.0) find registros -name '*.log' -print0 | xargs -0 wc -l > lineas.txt ;;   # quedó la tabla entera
                lineas.1) cat registros/*/*.log | wc -l > lineas.txt ;;                       # faltan las subcarpetas y lo oculto
                dos.0)    find codigo -name '*.swp' -o -name '*.tmp' -delete ;;               # el Y pesa más que el O
                dos.1)    find codigo -name '*.swp' -delete ;;
            esac
            continue
        fi
        case $t in
            mover)  mkdir -p cuarentena; find recepcion -type f -name '*.tmp' -exec mv {} cuarentena/ \; ;;
            copiar) mkdir -p grandes; find proyectos -type f -size "+${N}c" -exec cp {} grandes/ \; ;;
            borrar) find respaldos -type f -name '*.bak' -mtime +30 -delete ;;
            vacias) find usuarios -type d -empty -delete ;;
            lineas) find registros -type f -name '*.log' -print0 | xargs -0 cat | wc -l > lineas.txt ;;
            dos)    find codigo -type f \( -name '*.swp' -o -name '*.tmp' \) -delete ;;
        esac
    done
    return 0
}
resolver() { _resolver_impl ""; }
mutante() { _resolver_impl "${TAREAS[0]}"; }

pista1() {
    echo "Primero la lista, sin acción: ¿salen exactamente los que esperás? Recién ahí agregás qué hacer con ellos."
    { tiene mover || tiene copiar; } && echo "¿Cómo le decís al comando 'acá va cada archivo que encontraste'? ¿Y dónde termina ese comando? ¿Existe el destino?"
    tiene borrar && echo "Son dos condiciones a la vez. ¿Dónde va la acción de borrar: adelante o al final?"
    tiene vacias && echo "¿Qué tipo de cosa hay que borrar? ¿Un archivo de 0 bytes también está 'vacío'?"
    tiene lineas && echo "Hay un nombre con un espacio. ¿Qué le pasa a un comando que corta por espacios? Y te piden UN número."
    tiene dos && echo "Es un O. Si la acción queda pegada a la segunda pregunta, ¿a quién se le aplica? ¿Cómo agrupás en matemática?"
    return 0
}

pista2() {
    echo "Dónde leer:"
    { tiene mover || tiene copiar; } && echo "  man find   →  /-exec command ;"
    { tiene borrar || tiene vacias || tiene dos; } && echo "  man find   →  /-delete"
    tiene borrar && echo "  man find   →  /-mtime"
    tiene copiar && echo "  man find   →  /-size"
    tiene vacias && echo "  man find   →  /-empty"
    tiene lineas && echo "  man find   →  /-print0   ·   man xargs  →  /-0"
    tiene dos && echo "  man find   →  /^OPERATORS   (los paréntesis)"
    return 0
}

pista3() {
    echo "Del manual:"
    echo
    { tiene mover || tiene copiar; } && man_opcion find -exec 9
    { tiene borrar || tiene vacias || tiene dos; } && man_extracto find '^ +-delete' '^ +-exec' 7
    tiene lineas && man_opcion find -print0 6
    echo "Las formas:"
    echo "  find DÓNDE PREGUNTAS -exec COMANDO {} DESTINO/ \\;     ({} es cada archivo; \\; cierra el comando)"
    echo "  find DÓNDE PREGUNTAS -delete                         (siempre al final)"
    tiene lineas && echo "  find DÓNDE PREGUNTAS -print0 | xargs -0 COMANDO      (los nombres viajan separados por \\0, no por espacios)"
    tiene dos && echo "  find DÓNDE \\( PREGUNTA1 -o PREGUNTA2 \\) ACCIÓN        (con espacios alrededor de \\( y \\))"
    return 0
}

solucion() {
    echo "Una solución (hay otras):"
    echo
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            mover)  echo "  mkdir cuarentena"
                    echo "  find recepcion -type f -name '*.tmp' -exec mv {} cuarentena/ \\;"
                    echo "      # si cuarentena/ no existe, mv sin la barra final los pisa a todos en un archivo 'cuarentena'" ;;
            copiar) echo "  mkdir grandes"
                    echo "  find proyectos -type f -size +${N}c -exec cp {} grandes/ \\;"
                    echo "      # más rápido con muchos: -exec cp -t grandes {} +   (-t = el destino va primero)" ;;
            borrar) echo "  find respaldos -type f -name '*.bak' -mtime +30            # mirá la lista"
                    echo "  find respaldos -type f -name '*.bak' -mtime +30 -delete    # y recién ahí" ;;
            vacias) echo "  find usuarios -type d -empty -delete"
                    echo "      # sin -type d también borra los archivos de 0 bytes" ;;
            lineas) echo "  find registros -type f -name '*.log' -print0 | xargs -0 cat | wc -l > lineas.txt"
                    echo "      # -print0 y -0 van juntos; cat los une y wc cuenta una sola vez" ;;
            dos)    echo "  find codigo -type f \\( -name '*.swp' -o -name '*.tmp' \\) -delete"
                    echo "      # sin los paréntesis, -delete solo se aplica a los .tmp" ;;
        esac
    done
}

despues() {
    cat <<EOF
- La regla de oro: el mismo find sin acción, mirar la lista, y recién después -delete o -exec.
- -delete va AL FINAL: adelante borra todo lo que recorre antes de preguntar.
- -exec cmd {} \\; corre una vez por archivo; -exec cmd {} + junta todos en una sola corrida.
- find | xargs se rompe con espacios: -print0 | xargs -0 no. Con -exec no hay problema.
- El Y (preguntas juntas) pesa más que el O (-o): cuando hay un -o y una acción, paréntesis.
- En auditoría: borrar respaldos viejos con un find mal escrito es un incidente de pérdida de datos;
  la lista previa guardada en un archivo es la evidencia de qué se borró.
Para explorar: man find → /-ok (como -exec, pero pregunta), /-execdir · man xargs → /-t (muestra lo que corre).
Variante: $VARIANTE
EOF
}

preguntas() {
    cat <<'EOF'
¿Por qué conviene correr el find sin -delete primero?
¿Qué pasa si escribís -delete antes de -name?
¿Por qué find -name '*.swp' -o -name '*.tmp' -delete deja los .swp?
¿Qué diferencia hay entre terminar -exec con \; y con +?
EOF
}
