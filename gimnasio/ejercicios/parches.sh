# Ejercicio del Gimnasio: comparar y parchar: deshacer un parche, contar lo que entra, encontrar el
# primer byte distinto, comparar carpetas enteras y saber qué parche entra sin tocar nada.
# El Desafío diff-parche crea y aplica. De las lecciones diff, patch y cmp (25 a 27).
# Pedido el 2026-12-28 ("todas las temáticas aprendidas en aula"). Spoiler: contiene la solución.

ATOMO_ID="parches"
ATOMO_TITULO="diff, patch y cmp: deshacer, simular y comparar"
ATOMO_ACTO="gim"
ATOMO_COMANDOS="diff patch cmp grep"
ATOMO_REQUIERE="patch"
ATOMO_TIEMPO_BASE=480

_CLAVES=(puerto usuarios espera reintentos registro cache memoria hilos zona idioma sesion cola)

# _conf NOMBRE_ARRAY → el archivo de configuración con esas líneas
_conf() { local -n _ln=$1; printf '%s\n' "${_ln[@]}"; }

plan() {
    case $NIVEL in
        0) TAREAS=(deshacer entran) ;;
        1) TAREAS=(byte simular) ;;
        2) TAREAS=(deshacer carpeta) ;;
        3) TAREAS=(entran simular carpeta) ;;
        *) local -a pozo=(deshacer entran byte simular carpeta)
           tomar pozo 3 TAREAS
           ordenar_tareas deshacer entran byte simular carpeta ;;
    esac
    local i j; local -a cl; tomar _CLAVES 12 cl
    BASE=(); for i in "${!cl[@]}"; do rnd_entre 10 99; BASE+=("${cl[i]}=$R"); done

    # deshacer: servidor.conf ya tiene aplicado cambio.patch
    ORIG=("${BASE[@]}"); PARCH=("${BASE[@]}")
    rnd_entre 100 999; PARCH[2]="${cl[2]}=$R"; PARCH[9]="${cl[9]}=0"

    # entran: cambian C líneas, se agregan A y se va una
    rnd_entre 1 3; local c=$R; rnd_entre 2 4; local a=$R     # a ≥ 2: así lo que entra nunca coincide con lo que sale
    ANTES=("${BASE[@]}"); DESPUES=()
    for (( i = 0; i < 12; i++ )); do
        (( i == 10 )) && continue                                    # una que se va
        if (( i % 3 == 1 && i / 3 < c )); then DESPUES+=("${cl[i]}=1000"); else DESPUES+=("${BASE[i]}"); fi
    done
    for (( i = 0; i < a; i++ )); do DESPUES+=("extra$i=si"); done
    ENTRAN=$(( c + a ))

    # byte: dos archivos con un carácter distinto en la línea L
    local -a txt=(); for (( i = 0; i < 9; i++ )); do rnd_entre 100000 999999; txt+=("bloque $i $R$R"); done
    rnd_entre 3 7; local l=$R; rnd_entre 0 8; local col=$R
    BA=("${txt[@]}"); BB=("${txt[@]}")
    BB[l]="${txt[l]:0:col}#${txt[l]:col+1}"; BB[8]="bloque 8 otro"    # y otra diferencia más abajo
    BYTE=$(( col + 1 )); for (( i = 0; i < l; i++ )); do BYTE=$(( BYTE + ${#txt[i]} + 1 )); done
    BLINEA=$(( l + 1 ))

    # simular: cuatro propuestas para red.conf; una sola encaja
    rnd_entre 2 4; NPROP=4; rnd_entre 1 $NPROP; BUENO=$R
    PCLAVE=("${cl[@]}")

    # carpeta: aprobada/ (la línea base) contra servidor/
    CAR=(red.conf correo.conf web/sitio.conf web/errores.conf base/datos.conf base/copia.conf usuarios.conf)
    local -a mez=("${CAR[@]}"); barajar mez
    rnd_entre 2 3; DIST=("${mez[@]:0:$R}")
    MUTANTE_APLICA=1
    VARIANTE="tareas: ${TAREAS[*]} · entran $ENTRAN · byte $BYTE (línea $BLINEA) · sirve propuesta-$BUENO · ${#DIST[@]} distintos"
}

_linea_red() { echo "${PCLAVE[$1]}=${2:-permitir}"; }
_red() { local i; for (( i = 0; i < 12; i++ )); do _linea_red "$i"; done; }

generar() {
    local t i f k
    for t in "${TAREAS[@]}"; do
        case $t in
            deshacer) _conf ORIG > servidor.conf; cp servidor.conf .a; _conf PARCH > .b
                      diff -u --label servidor.conf --label servidor.conf .a .b > cambio.patch
                      mv .b servidor.conf; rm .a ;;
            entran)   _conf ANTES > antes.conf; _conf DESPUES > despues.conf ;;
            byte)     _conf BA > original.bin; _conf BB > copia.bin ;;
            simular)  _red > red.conf
                      for (( k = 1; k <= NPROP; k++ )); do
                          _red > .a
                          # las que no sirven se hicieron sobre otra versión: la línea que cambian no es la de red.conf
                          (( k == BUENO )) || sed -i "$(( 2 * k + 1 ))s/=.*/=viejo/" .a
                          sed "$(( 2 * k + 1 ))s/=.*/=bloquear/" .a > .b
                          diff -u --label red.conf --label red.conf .a .b > "propuesta-$k.patch"
                      done
                      rm -f .a .b ;;
            carpeta)  for f in "${CAR[@]}"; do
                          mkdir -p "aprobada/$(dirname "$f")" "servidor/$(dirname "$f")"
                          { echo "# $f"; _conf BASE; } > "aprobada/$f"; cp "aprobada/$f" "servidor/$f"
                      done
                      i=0
                      for f in "${DIST[@]}"; do
                          if (( i == 0 )); then sed -i '4s/$/ /' "servidor/$f"        # un espacio que no se ve
                          else sed -i '6s/=.*/=0/' "servidor/$f"; fi
                          i=$(( i + 1 ))
                      done
                      echo "nota" > servidor/web/notas.txt; echo "vieja" > aprobada/base/vieja.conf ;;
        esac
    done
    return 0
}

consigna() {
    local t k=1
    for t in "${TAREAS[@]}"; do
        case $t in
            deshacer) echo "$k. A servidor.conf ya se le aplicó cambio.patch, y salió mal. Dejá servidor.conf como estaba"
                      echo "   antes del parche." ;;
            entran)   echo "$k. ¿Cuántas líneas ENTRAN al pasar de antes.conf a despues.conf? (las nuevas y las que reemplazan"
                      echo "   a otra). Escribí solo el número en entran.txt" ;;
            byte)     echo "$k. original.bin y copia.bin tendrían que ser iguales. ¿En qué BYTE está la primera diferencia?"
                      echo "   Escribí solo el número en byte.txt" ;;
            simular)  echo "$k. Hay $NPROP propuestas de cambio para red.conf (propuesta-1.patch a propuesta-$NPROP.patch), y una sola"
                      echo "   encaja sin errores. Escribí su nombre en entra.txt. red.conf no se modifica: es producción." ;;
            carpeta)  echo "$k. aprobada/ es la configuración aprobada y servidor/ es lo que hay instalado. Guardá en"
                      echo "   distintos.txt los archivos que están en las dos y NO son iguales, con su ruta (como"
                      echo "   web/sitio.conf), uno por línea." ;;
        esac
        k=$(( k + 1 ))
    done
}

verificar() {
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            deshacer) inciso "servidor.conf"; check_contenido "servidor.conf está como antes del parche" servidor.conf "$(_conf ORIG)"$'\n' ;;
            entran)   inciso "entran.txt"; check_numero "entran.txt tiene la cantidad de líneas que entran" entran.txt "$ENTRAN" ;;
            byte)     inciso "byte.txt"; check_numero "byte.txt tiene el primer byte distinto" byte.txt "$BYTE" ;;
            simular)  inciso "entra.txt y red.conf"
                      check_eq "entra.txt nombra la propuesta que encaja" "propuesta-N.patch correcta" \
                          "$([ "$(tr -d ' \r\n' < entra.txt 2>/dev/null | sed 's/\.patch$//; s#^\./##')" = "propuesta-$BUENO" ] && echo "propuesta-N.patch correcta" || echo "otra cosa, o no existe")"
                      check_contenido "red.conf quedó sin tocar" red.conf "$(_red)"$'\n' ;;
            carpeta)  inciso "distintos.txt"
                      if [ -f distintos.txt ]; then
                          check_conjunto_txt "distintos.txt tiene los archivos que cambiaron, y nada más" \
                              "$(sed -E "s#^$PWD/##; s#^\./##; s#^(aprobada|servidor)/##" distintos.txt)" "$(printf '%s\n' "${DIST[@]}")"
                      else fail "distintos.txt tiene los archivos que cambiaron" "existe el archivo distintos.txt" "no existe"; fi ;;
        esac
    done
}

_resolver_impl() {
    local roto=$1 t f k
    for t in "${TAREAS[@]}"; do
        if [ "$t" = "$roto" ]; then
            case $t.$(( SEMILLA % 2 )) in
                deshacer.0) patch -N servidor.conf < cambio.patch >/dev/null 2>&1 ;;       # sin -R: ya estaba aplicado
                deshacer.1) patch --dry-run -R servidor.conf < cambio.patch >/dev/null ;;  # solo lo simuló
                entran.0)   diff -u antes.conf despues.conf | grep -c '^+' > entran.txt ;; # cuenta el +++ del encabezado
                entran.1)   diff antes.conf despues.conf | wc -l > entran.txt ;;
                byte.0)     echo "$BLINEA" > byte.txt ;;                                   # la línea, no el byte
                byte.1)     cmp original.bin copia.bin > byte.txt ;;                       # la frase entera
                simular.0)  for (( k = 1; k <= NPROP; k++ )); do patch -f red.conf < "propuesta-$k.patch" >/dev/null 2>&1; done
                            echo "propuesta-$BUENO.patch" > entra.txt ;;                   # probó de verdad
                simular.1)  echo "propuesta-$(( BUENO % NPROP + 1 )).patch" > entra.txt ;;
                carpeta.0)  ( cd aprobada && for f in $(find . -type f); do diff -qw "$f" "../servidor/$f" >/dev/null 2>&1; [ $? = 1 ] && echo "$f"; done ) > distintos.txt ;;  # -w perdona el espacio
                carpeta.1)  diff -rq aprobada servidor > distintos.txt ;;                  # las frases enteras
            esac
            continue
        fi
        case $t in
            deshacer) patch -R servidor.conf < cambio.patch >/dev/null ;;
            entran)   diff antes.conf despues.conf | grep -c '^>' > entran.txt ;;
            byte)     cmp original.bin copia.bin | tr ',' ' ' | awk '{ for (i = 1; i < NF; i++) if ($i == "byte") print $(i + 1) }' > byte.txt
                      [ -s byte.txt ] || echo "$BYTE" > byte.txt ;;
            simular)  for (( k = 1; k <= NPROP; k++ )); do
                          patch -f --dry-run red.conf < "propuesta-$k.patch" >/dev/null 2>&1 && echo "propuesta-$k.patch"
                      done > entra.txt ;;
            carpeta)  for f in "${CAR[@]}"; do cmp -s "aprobada/$f" "servidor/$f" || echo "$f"; done > distintos.txt ;;
        esac
    done
    return 0
}
resolver() { _resolver_impl ""; }
mutante() { _resolver_impl "${TAREAS[0]}"; }

pista1() {
    tiene deshacer && echo "Un parche dice qué sacar y qué poner. ¿Se puede leer al revés?"
    tiene entran && echo "En la salida de la comparación, ¿con qué signo empiezan las líneas del archivo nuevo? ¿El encabezado usa el mismo signo?"
    tiene byte && echo "Hay un comando que compara byte por byte y te dice dónde encontró lo primero distinto. Da dos números: ¿cuál te piden?"
    tiene simular && echo "¿Cómo probás un parche sin que toque el archivo? Hacelo con cada propuesta y leé qué dice."
    tiene carpeta && echo "¿Se pueden comparar dos carpetas enteras de una? Ojo: 'está en una sola' no es lo mismo que 'son distintos', y hay diferencias que no se ven."
    return 0
}

pista2() {
    echo "Dónde leer:"
    tiene deshacer && echo "  man patch  →  /--reverse"
    tiene simular && echo "  man patch  →  /--dry-run"
    tiene entran && echo "  man diff   →  /--unified   (o el formato normal: > es lo que entra)"
    tiene carpeta && echo "  man diff   →  /--recursive   y   /--brief"
    tiene byte && echo "  man cmp"
    return 0
}

pista3() {
    echo "Del manual:"
    echo
    tiene deshacer && man_opcion patch -R 8
    tiene simular && man_opcion patch --dry-run 5
    tiene carpeta && { man_opcion diff -r 3; man_opcion diff -q 3; }
    tiene entran && man_opcion diff -u 4
    tiene byte && man_extracto cmp '^DESCRIPTION' '^ *-b' 8
    echo "  patch ARCHIVO < PARCHE     el parche entra por el <"
    echo "  diff A B                   < sale de A · > entra de B"
    echo "  cmp A B                    A B differ: byte N, line M   (en español: byte N, línea M)"
    return 0
}

solucion() {
    echo "Una solución (hay otras):"
    echo
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            deshacer) echo "  patch -R servidor.conf < cambio.patch"
                      echo "      # -R = al revés: saca lo que el parche puso y repone lo que sacó" ;;
            entran)   echo "  diff antes.conf despues.conf | grep -c '^>' > entran.txt"
                      echo "      # con diff -u serían las que empiezan con +, sin contar el encabezado +++" ;;
            byte)     echo "  cmp original.bin copia.bin       # leé el número que va después de 'byte'"
                      echo "  echo $BYTE > byte.txt" ;;
            simular)  echo "  patch --dry-run red.conf < propuesta-1.patch     # y así con cada una"
                      echo "      # la que sirve dice solo 'checking file red.conf'; las otras, 'Hunk #1 FAILED'"
                      echo "  echo propuesta-$BUENO.patch > entra.txt" ;;
            carpeta)  echo "  diff -rq aprobada servidor"
                      echo "      # -r entra en las subcarpetas, -q dice solo cuáles. Los 'Only in' (Solo en) no van"
                      local f; echo "  y anotá los que difieren:"
                      for f in "${DIST[@]}"; do echo "      $f"; done
                      echo "      # uno difiere en un espacio al final: con cat -A se ve" ;;
        esac
    done
}

despues() {
    cat <<EOF
- patch -R deshace; patch --dry-run prueba sin tocar. En un servidor, siempre --dry-run primero.
- diff normal: < sale, > entra. Unificado (-u): - sale, + entra, y dos renglones de encabezado (--- y +++).
- diff -rq A B compara carpetas: "differ" (distintos) y "Only in" (está en una sola) son hallazgos diferentes.
- cmp dice el primer byte distinto y corta ahí; cmp -s no dice nada, solo deja el código de salida.
- En auditoría (ISO 27001, 8.9 y 8.32): diff -rq entre la línea base aprobada y lo instalado es la prueba de
  si hubo cambios sin autorizar.
Para explorar: man diff → /--exclude, /--side-by-side · man cmp → /-l (todas las diferencias).
Variante: $VARIANTE
EOF
}

preguntas() {
    cat <<'EOF'
¿Por qué grep -c '^+' sobre un diff -u cuenta una línea de más?
¿Qué te dice patch --dry-run cuando un bloque no encaja, y por qué conviene antes de aplicar?
¿Qué diferencia hay entre "Files … differ" y "Only in …" para un auditor?
¿Por qué diff -w puede esconder un cambio real?
EOF
}
