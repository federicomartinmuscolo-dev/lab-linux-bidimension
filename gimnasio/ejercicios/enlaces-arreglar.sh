# Ejercicio del Gimnasio: enlaces en la vida real: adónde apunta, crearlo desde otra carpeta sin
# que nazca roto, listar los rotos, reparar uno, contar los nombres de un archivo y cambiar la
# versión activa (un enlace a una carpeta). El Desafío enlaces crea y borra; acá se arregla.
# De las lecciones enlaces y enlaces-simbolicos (14 y 15). Pedido el 2026-12-28. Spoiler: contiene la solución.

ATOMO_ID="enlaces-arreglar"
ATOMO_TITULO="enlaces: seguirlos, repararlos y cambiarlos"
ATOMO_ACTO="gim"
ATOMO_COMANDOS="ln readlink find stat"
ATOMO_TIEMPO_BASE=480

_NOMBRES=(informe legajo balance contrato poliza padron acta tarifas)

plan() {
    case $NIVEL in
        0) TAREAS=(adonde subcarpeta) ;;
        1) TAREAS=(rotos reparar) ;;
        2) TAREAS=(nombres version) ;;
        3) TAREAS=(subcarpeta rotos version) ;;
        *) local -a pozo=(adonde subcarpeta rotos reparar nombres version)
           tomar pozo 3 TAREAS
           ordenar_tareas adonde subcarpeta rotos reparar nombres version ;;
    esac
    local -a n; tomar _NOMBRES 8 n
    rnd_entre 10 99; ID=$R
    CONF="config-$ID.ini"
    DOC="${n[0]}-$ID.txt"
    elegir accesos favoritos atajos; CARP=$E
    # proyecto/: enlaces sanos y rotos
    ROTOS=("proyecto/${n[1]}" "proyecto/docs/.${n[2]}"); SANOS=("proyecto/${n[3]}" "proyecto/docs/${n[4]}")
    (( NIVEL >= 2 )) && ROTOS+=("proyecto/docs/viejos/${n[5]} 2025")
    # biblioteca/manual → docs/MAN.txt, que se mudó
    MAN="${n[6]}-$ID.txt"; elegir archivo historico deposito; MUDADO="docs/$E/$MAN"
    # legajo con varios nombres: enlaces duros, copias y un simbólico que no cuentan
    LEG="${n[7]}.txt"; rnd_entre 2 4; NDUROS=$R
    rnd_entre 2 6; V=$R; elegir portal api tienda; APP=$E
    MUTANTE_APLICA=1
    VARIANTE="tareas: ${TAREAS[*]} · $CONF · $DOC en $CARP/ · ${#ROTOS[@]} rotos · $(( NDUROS + 1 )) nombres · $APP v$V → v$(( V + 1 ))"
}

generar() {
    local t r i
    for t in "${TAREAS[@]}"; do
        case $t in
            adonde)     mkdir -p servicio etc/app; echo "puerto=8080" > "etc/app/$CONF"
                        ln -s "../etc/app/$CONF" servicio/config ;;
            subcarpeta) mkdir -p datos "$CARP"; echo "documento $ID" > "datos/$DOC" ;;
            rotos)      mkdir -p proyecto/docs/viejos; echo hola > proyecto/LEEME.txt; echo hola > proyecto/docs/guia.txt
                        for r in "${ROTOS[@]}"; do ln -s "/no/existe/mas-$ID" "$r"; done
                        ln -s LEEME.txt "${SANOS[0]}"; ln -s guia.txt "${SANOS[1]}" ;;
            reparar)    mkdir -p "$(dirname "$MUDADO")" biblioteca; echo "manual $ID" > "$MUDADO"
                        ln -s "../docs/$MAN" biblioteca/manual ;;
            nombres)    mkdir -p archivo/a archivo/b/.oculto; echo "legajo $ID" > "archivo/$LEG"
                        for (( i = 0; i < NDUROS; i++ )); do
                            case $i in 0) r=archivo/a/x$ID.txt ;; 1) r=archivo/b/.oculto/dup.txt ;; 2) r=archivo/b/otro.dat ;; 3) r=archivo/a/ultimo.txt ;; esac
                            ln "archivo/$LEG" "$r"
                        done
                        cp "archivo/$LEG" archivo/a/copia.txt; ln -s "$LEG" archivo/atajo.txt ;;
            version)    mkdir -p "$APP/versiones/v$V" "$APP/versiones/v$(( V + 1 ))"
                        echo "$APP $V" > "$APP/versiones/v$V/version.txt"; echo "$APP $(( V + 1 ))" > "$APP/versiones/v$(( V + 1 ))/version.txt"
                        ln -s "versiones/v$V" "$APP/actual" ;;
        esac
    done
    return 0
}

consigna() {
    local t k=1
    for t in "${TAREAS[@]}"; do
        case $t in
            adonde)     echo "$k. servicio/config es un enlace simbólico. Escribí en adonde.txt la ruta que guarda, tal cual"
                        echo "   está escrita adentro del enlace." ;;
            subcarpeta) echo "$k. Creá adentro de $CARP/ un enlace simbólico llamado $DOC que lleve a datos/$DOC."
                        echo "   Con ruta relativa, y que funcione: probalo con cat." ;;
            rotos)      echo "$k. En proyecto/ y sus subcarpetas hay enlaces simbólicos que no llevan a ningún lado. Guardá en"
                        echo "   rotos.txt la ruta de cada uno (como proyecto/…), una por línea. No borres nada." ;;
            reparar)    echo "$k. biblioteca/manual dejó de funcionar: el archivo al que apuntaba se mudó a otra subcarpeta de"
                        echo "   docs/. Hacé que biblioteca/manual vuelva a funcionar, y que siga siendo un enlace"
                        echo "   simbólico. El archivo se queda donde está ahora." ;;
            nombres)    echo "$k. ¿Cuántos nombres tiene el archivo archivo/$LEG, contando ese? (los que son EL MISMO archivo,"
                        echo "   no los que tienen el mismo texto). Escribí el número en nombres.txt" ;;
            version)    echo "$k. $APP/actual es un enlace simbólico a la versión en uso, $APP/versiones/v$V. Hacé que ahora"
                        echo "   lleve a la v$(( V + 1 )). Las carpetas de las versiones quedan como están." ;;
        esac
        k=$(( k + 1 ))
    done
}

_enlace() { [ -L "$1" ] && echo si || echo no; }
_final() { readlink -f "$1" 2>/dev/null || echo "ningún lado"; }
_corta() { local r; r=$(_final "$1"); echo "${r#"$PWD"/}"; }

verificar() {
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            adonde)     inciso "adonde.txt"; check_contenido "adonde.txt tiene la ruta que guarda el enlace" adonde.txt "../etc/app/$CONF"$'\n' ;;
            subcarpeta) inciso "$CARP/$DOC"
                        check_eq "es un enlace simbólico" si "$(_enlace "$CARP/$DOC")"
                        check_eq "el documento se lee a través del enlace" "documento $ID" "$(cat "$CARP/$DOC" 2>/dev/null)"
                        check_eq "guarda una ruta relativa" si "$([[ "$(readlink "$CARP/$DOC" 2>/dev/null)" == [!/]* ]] && echo si || echo no)" ;;
            rotos)      inciso "rotos.txt"
                        if [ -f rotos.txt ]; then
                            check_conjunto_txt "rotos.txt tiene los enlaces rotos, y nada más" "$(sed -E "s#^$PWD/##" rotos.txt)" "$(printf '%s\n' "${ROTOS[@]}")"
                        else fail "rotos.txt tiene los enlaces rotos" "existe el archivo rotos.txt" "no existe"; fi
                        local r n=0; for r in "${ROTOS[@]}" "${SANOS[@]}"; do [ -L "$r" ] && n=$(( n + 1 )); done
                        check_eq "los enlaces de proyecto/ siguen todos" "$(( ${#ROTOS[@]} + ${#SANOS[@]} ))" "$n" ;;
            reparar)    inciso "biblioteca/manual"
                        check_eq "sigue siendo un enlace simbólico" si "$(_enlace biblioteca/manual)"
                        check_eq "el manual se lee a través del enlace" "manual $ID" "$(cat biblioteca/manual 2>/dev/null)"
                        check_eq "el archivo sigue en su lugar nuevo" si "$([ -f "$MUDADO" ] && [ ! -L "$MUDADO" ] && [ ! -e "docs/$MAN" ] && echo si || echo no)" ;;
            nombres)    inciso "nombres.txt"; check_numero "nombres.txt tiene la cantidad de nombres" nombres.txt "$(( NDUROS + 1 ))" ;;
            version)    inciso "$APP/actual"
                        check_eq "sigue siendo un enlace simbólico" si "$(_enlace "$APP/actual")"
                        check_eq "lleva a la versión nueva" "$APP/versiones/v$(( V + 1 ))" "$(_corta "$APP/actual")"
                        check_eq "las carpetas de las versiones tienen lo mismo que antes" 2 \
                            "$(find "$APP/versiones" -mindepth 2 | grep -c '')" ;;
        esac
    done
}

_resolver_impl() {
    local roto=$1 t
    for t in "${TAREAS[@]}"; do
        if [ "$t" = "$roto" ]; then
            case $t.$(( SEMILLA % 2 )) in
                adonde.0)     readlink -f servicio/config > adonde.txt ;;              # la ruta final, no lo que guarda
                adonde.1)     cat servicio/config > adonde.txt ;;                      # el contenido del archivo
                subcarpeta.0) ln -s "datos/$DOC" "$CARP/$DOC" ;;                       # nace roto
                subcarpeta.1) cp "datos/$DOC" "$CARP/$DOC" ;;                          # una copia
                rotos.0)      find proyecto -type l > rotos.txt ;;                     # todos los enlaces
                rotos.1)      find proyecto -xtype l -delete; : > rotos.txt ;;
                reparar.0)    rm biblioteca/manual; cp "$MUDADO" biblioteca/manual ;;  # una copia
                reparar.1)    ln -sf "$MUDADO" biblioteca/manual ;;                    # sigue roto: falta ../
                nombres.0)    grep -rl "legajo $ID" archivo | wc -l > nombres.txt ;;   # cuenta la copia
                nombres.1)    echo 1 > nombres.txt ;;
                version.0)    ln -sf "versiones/v$(( V + 1 ))" "$APP/actual" ;;        # lo crea ADENTRO de la v vieja
                version.1)    rm "$APP/actual"; cp -r "$APP/versiones/v$(( V + 1 ))" "$APP/actual" ;;
            esac
            continue
        fi
        case $t in
            adonde)     readlink servicio/config > adonde.txt ;;
            subcarpeta) ln -s "../datos/$DOC" "$CARP/$DOC" ;;
            rotos)      find proyecto -xtype l > rotos.txt ;;
            reparar)    ln -sf "../$MUDADO" biblioteca/manual ;;
            nombres)    stat -c %h "archivo/$LEG" > nombres.txt ;;
            version)    rm "$APP/actual"; ln -s "versiones/v$(( V + 1 ))" "$APP/actual" ;;
        esac
    done
    return 0
}
resolver() { _resolver_impl ""; }
mutante() { _resolver_impl "${TAREAS[0]}"; }

pista1() {
    { tiene subcarpeta || tiene reparar || tiene version; } && echo "Un enlace simbólico guarda un texto. ¿Desde qué carpeta se lee ese texto: donde estás vos o donde está el enlace?"
    tiene adonde && echo "¿Querés lo que el enlace tiene escrito, o el lugar final adonde lleva? No es lo mismo."
    tiene rotos && echo "¿Cómo separás los enlaces que llevan a algo de los que no? ¿Hay alguna pregunta de find para eso?"
    tiene reparar && echo "Primero encontrá adónde se mudó. Después: ¿cómo se reemplaza un enlace que ya existe?"
    tiene nombres && echo "El sistema ya lleva la cuenta de los nombres de cada archivo. ¿Dónde se ve?"
    tiene version && echo "El enlace lleva a una CARPETA. Si creás otro con el mismo nombre, ¿reemplaza al enlace o entra en la carpeta? Mirá con ls -l qué quedó."
    return 0
}

pista2() {
    echo "Dónde leer:"
    { tiene subcarpeta || tiene reparar || tiene version; } && echo "  man ln        →  /--symbolic   /--force"
    tiene subcarpeta && echo "  man ln        →  /--relative   (que calcule la ruta por vos)"
    tiene version && echo "  man ln        →  /--no-dereference   (o borrá el enlace primero: man rm)"
    tiene adonde && echo "  man readlink"
    tiene rotos && echo "  man find      →  /-xtype"
    tiene reparar && echo "  man find      →  /-name   (para encontrar adónde se mudó)"
    tiene nombres && echo "  man stat      →  /hard links   (o la segunda columna de ls -l)"
    return 0
}

pista3() {
    echo "Del manual:"
    echo
    { tiene subcarpeta || tiene reparar || tiene version; } && { man_opcion ln -s 3; man_opcion ln -f 3; }
    tiene subcarpeta && man_opcion ln -r 3
    tiene version && man_opcion ln -n 3
    tiene rotos && man_opcion find -xtype 6
    tiene nombres && man_extracto stat 'hard links' 'inode' 2
    echo "  ln -s DESTINO ENLACE      el DESTINO se escribe como se ve desde la carpeta del ENLACE (../ sube un nivel)"
    echo "  readlink ENLACE           lo que guarda     · readlink -f ENLACE   adónde llega al final"
    echo "  stat -c %h ARCHIVO        cuántos nombres tiene (h de hard links)"
    return 0
}

solucion() {
    echo "Una solución (hay otras):"
    echo
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            adonde)     echo "  readlink servicio/config > adonde.txt"
                        echo "      # sin -f: el texto que guarda; con -f sale la ruta final completa" ;;
            subcarpeta) echo "  ln -s ../datos/$DOC $CARP/$DOC"
                        echo "      # o que la calcule ln:  ln -sr datos/$DOC $CARP/$DOC   (-r = relativa)"
                        echo "      # con datos/$DOC a secas nace roto: se busca en $CARP/datos/" ;;
            rotos)      echo "  find proyecto -xtype l > rotos.txt"
                        echo "      # -type l son todos los enlaces; -xtype l mira adónde llevan: si sigue siendo l, está roto" ;;
            reparar)    echo "  find docs -name '$MAN'                        # ¿adónde se mudó?"
                        echo "  ln -sf ../$MUDADO biblioteca/manual"
                        echo "      # -f pisa el enlace viejo; sin -f da 'File exists'" ;;
            nombres)    echo "  stat -c %h archivo/$LEG > nombres.txt"
                        echo "      # %h = cantidad de enlaces duros; la copia y el simbólico son otros archivos" ;;
            version)    echo "  rm $APP/actual && ln -s versiones/v$(( V + 1 )) $APP/actual"
                        echo "      # rm borra el enlace, no la carpeta (sin barra al final)"
                        echo "      # en un paso: ln -sfn versiones/v$(( V + 1 )) $APP/actual   (-n = tratar el enlace como enlace,"
                        echo "      # sin entrar en la carpeta). Con -sf a secas, el enlace nuevo queda ADENTRO de la v$V" ;;
        esac
    done
}

despues() {
    cat <<EOF
- Un simbólico guarda texto, y ese texto se lee desde la carpeta del enlace. ln no avisa si nace roto.
- readlink muestra lo que guarda; readlink -f, adónde llega; readlink -m, adónde llegaría aunque no exista.
- Pisar un enlace: ln -sf. Si el enlace lleva a una carpeta, ln -sfn (o rm y crearlo de nuevo).
- Duros: varios nombres del mismo inodo; stat -c %h los cuenta y find -samefile los encuentra.
- El patrón actual → versiones/vN se usa mucho para instalar versiones: volver atrás es cambiar un enlace.
- En auditoría: un enlace simbólico puede llevar un archivo de una carpeta controlada a otra que no lo está.
Para explorar: man find → /-samefile, /-lname · man ln → /-T.
Variante: $VARIANTE
EOF
}

preguntas() {
    cat <<'EOF'
¿Por qué ln -s datos/x atajos/x nace roto si datos/x existe?
¿Qué diferencia hay entre -type l y -xtype l en find?
¿Por qué ln -sf a una carpeta puede dejar el enlace nuevo adentro de la carpeta vieja?
¿Por qué una copia con el mismo texto no suma en stat -c %h?
EOF
}
