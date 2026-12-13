# Ejercicio del Gimnasio: elegir líneas con sed: -n y p, d, direcciones por número (N,M), por
# patrón (anclado y con los corchetes escapados), rangos entre dos patrones, un patrón hasta el
# final ($) y una sustitución solo dentro de un bloque. De la lección sed-direcciones (38).
# Pedido el 2026-12-12. Spoiler: contiene la solución.

ATOMO_ID="sed-direcciones"
ATOMO_TITULO="sed: elegir líneas con direcciones y rangos"
ATOMO_ACTO="gim"
ATOMO_COMANDOS="sed"
ATOMO_TIEMPO_BASE=420

_HOSTS=(alfa beta gama delta sigma omega norte sur)
_ROLES=(web db cache correo dns backup proxy monitor vpn ldap ci archivo)

plan() {
    case $NIVEL in
        0) TAREAS=(lineas comentarios) ;;
        1) TAREAS=(nivel lineas) ;;
        2) TAREAS=(bloque nivel) ;;
        *) TAREAS=(enbloque bloque cola) ;;
    esac
    local i l

    # inventario.txt: 10 a 12 líneas; se piden de la A a la B
    rnd_entre 10 12; local n=$R
    local -a roles; tomar _ROLES 12 roles
    INV=""
    for (( i = 1; i <= n; i++ )); do
        printf -v l 'srv-%02d  %-8s %s' "$i" "${roles[i-1]}" "$(( 10 + i )).0.0.$(( i * 7 % 250 ))"
        INV+="$l"$'\n'
    done
    rnd_entre 2 5; DESDE=$R; rnd_entre 2 4; HASTA=$(( DESDE + R ))
    INV_OK=$(sed -n "${DESDE},${HASTA}p" <<< "$INV")$'\n'

    # servicio.conf: sacar los comentarios (empiezan con #); color_fondo=#… y url#ancla se quedan
    local -a svc; elegir turnos agenda pagos legajos; local s=$E
    rnd_entre 8000 8999; local pu=$R; rnd_entre 2 8; local w=$R
    elegir 1e1e1e fafafa 003366 2b2b2b; local col=$E
    svc=("# servicio de $s" "nombre=$s" "# puerto donde escucha" "puerto=$pu" "color_fondo=#$col"
         "# manual de instalación" "ayuda=https://docs.ejemplo.com/$s#instalar" "#modo_viejo=si" "workers=$w")
    CONF=$(printf '%s\n' "${svc[@]}")$'\n'
    CONF_OK=$(printf '%s\n' "${svc[@]}" | grep -v '^#')$'\n'

    # app.log: un nivel elegido; hay una línea INFO que nombra ese nivel en el mensaje
    elegir DEBUG WARN ERROR; NIV=$E
    if (( NIVEL >= 2 )); then elegir borrar dejar; MODO=$E; else MODO=borrar; fi
    local senuelo
    case $NIV in
        DEBUG) senuelo="modo DEBUG desactivado" ;;
        WARN)  senuelo="se archivó un WARN de ayer" ;;
        ERROR) senuelo="la página de ERROR quedó traducida" ;;
    esac
    local -a lv=(INFO DEBUG INFO WARN ERROR DEBUG INFO WARN INFO ERROR INFO)
    local -a msg=("arranque" "cargando módulos" "$senuelo" "disco al 85 %" "falló la conexión"
                  "reintento 1" "conectado" "certificado vence en 20 días" "usuario admin entró"
                  "tiempo de espera agotado" "cierre ordenado")
    LOG=""
    for (( i = 0; i < ${#lv[@]}; i++ )); do
        printf -v l '2026-12-%02d 10:%02d:%02d [%s] %s' "$(( SEMILLA % 27 + 1 ))" "$(( i * 3 ))" "$(( i * 7 % 60 ))" "${lv[i]}" "${msg[i]}"
        LOG+="$l"$'\n'
    done
    if [ "$MODO" = borrar ]; then LOG_OK=$(grep -v "\[$NIV\]" <<< "$LOG")$'\n'
    else LOG_OK=$(grep "\[$NIV\]" <<< "$LOG")$'\n'; fi

    # datos.ini: secciones al azar; se elige una con host=. Un comentario que nombra [OBJ] vive en
    # otra sección con host= (abre el rango si el patrón no está anclado), y [general] tiene
    # debug= y hay claves que empiezan con h o p (atrapan /^[db]/, /^[cache]/, /^[smtp]/)
    local -a secs=(db cache smtp); barajar secs
    OBJ=${secs[0]}; local otra=${secs[1]}
    elegir 01 02 03 07; NUEVO_HOST="$OBJ-n$E"
    barajar secs                                  # el orden en el archivo, aparte de cuál se pide
    local -a orden=(general "${secs[@]}" log)     # general primero, log último: OBJ nunca es la última
    _sec() {
        case $1 in
            general) printf '%s\n' "[general]" "debug=false" "nombre=app" ;;
            db)      printf '%s\n' "[db]" "host=db01" "puerto=5432" ;;
            cache)   printf '%s\n' "[cache]" "host=cache01" "ttl=60" ;;
            smtp)    printf '%s\n' "[smtp]" "host=correo01" "puerto=587" "remitente=avisos@ejemplo.com" ;;
            log)     printf '%s\n' "[log]" "nivel=info" "ruta=/var/log/app.log" ;;
        esac
    }
    local sname txt=""
    for sname in "${orden[@]}"; do
        local cuerpo; cuerpo=$(_sec "$sname")
        if [ "$sname" = "$otra" ]; then      # el comentario va entre el encabezado y el host
            cuerpo=$(sed "1a # copia de lectura: la clave de [$OBJ] se replica acá" <<< "$cuerpo")
        fi
        txt+="$cuerpo"$'\n'
    done
    INI=$txt
    local sig=""
    for (( i = 0; i < ${#orden[@]}; i++ )); do [ "${orden[i]}" = "$OBJ" ] && sig=${orden[i+1]}; done
    SIG=$sig
    INI_BLOQUE=$(sed -n "/^\[$OBJ\]/,/^\[/p" <<< "$INI")$'\n'
    INI_OK=$(sed "/^\[$OBJ\]/,/^\[/ s/^host=.*/host=$NUEVO_HOST/" <<< "$INI")$'\n'

    # respaldo.log: 4 corridas; se pide desde el inicio de una del medio hasta el final
    local -a dias=(); for i in 0 1 2 3; do dias+=("$(printf '2026-12-%02d' $(( i * 2 + 2 + SEMILLA % 3 )))"); done
    rnd_entre 1 2; DIA=${dias[R]}
    local -a res=(ok "con errores" ok ok)
    RESP="aviso: el respaldo del $DIA se reprogramó por mantenimiento"$'\n'
    for i in 0 1 2 3; do
        RESP+="=== inicio ${dias[i]} ==="$'\n'"copiando /srv/datos"$'\n'
        [ "${res[i]}" = ok ] || RESP+="error: disco lleno"$'\n'
        RESP+="fin: ${res[i]}"$'\n'
    done
    RESP_OK=$(sed -n "/^=== inicio $DIA ===/,\$p" <<< "$RESP")$'\n'

    MUTANTE_APLICA=1
    VARIANTE="tareas: ${TAREAS[*]} · líneas $DESDE-$HASTA · $MODO [$NIV] · sección [$OBJ] (sigue [$SIG]) · desde $DIA"
}

_ARCH() {
    case $1 in lineas) echo "inventario.txt tramo.txt INV" ;; comentarios) echo "servicio.conf limpio.conf CONF" ;;
               nivel) echo "app.log filtrado.log LOG" ;; bloque) echo "datos.ini seccion.txt INI" ;;
               enbloque) echo "datos.ini datos-nuevo.ini INI" ;; cola) echo "respaldo.log desde.log RESP" ;; esac
}
_ESPERADO() {
    case $1 in lineas) echo INV_OK ;; comentarios) echo CONF_OK ;; nivel) echo LOG_OK ;;
               bloque) echo INI_BLOQUE ;; enbloque) echo INI_OK ;; cola) echo RESP_OK ;; esac
}

generar() {
    local t a b v
    for t in "${TAREAS[@]}"; do read -r a b v <<< "$(_ARCH "$t")"; printf '%s' "${!v}" > "$a"; done
    return 0
}

consigna() {
    echo "Hoy no se cambia texto: se ELIGEN líneas. Cada tarea guarda el resultado en un archivo nuevo;"
    echo "los originales no se modifican."
    echo
    local t k=1
    for t in "${TAREAS[@]}"; do
        case $t in
            lineas)      echo "$k. Guardá en tramo.txt las líneas $DESDE a $HASTA (incluidas) de inventario.txt, una vez cada una." ;;
            comentarios) echo "$k. Guardá en limpio.conf el contenido de servicio.conf sin las líneas de comentario (las que"
                         echo "   EMPIEZAN con #). Ojo: hay valores que llevan un # en el medio, y esos se quedan." ;;
            nivel)       if [ "$MODO" = borrar ]; then
                             echo "$k. Guardá en filtrado.log el contenido de app.log SIN las líneas de nivel [$NIV]."
                         else
                             echo "$k. Guardá en filtrado.log SOLO las líneas de nivel [$NIV] de app.log."
                         fi
                         echo "   El nivel es lo que va entre corchetes; algún mensaje nombra $NIV y no es de ese nivel." ;;
            bloque)      echo "$k. Guardá en seccion.txt la sección [$OBJ] de datos.ini: desde su encabezado hasta el"
                         echo "   encabezado de la sección que le sigue, los dos incluidos." ;;
            enbloque)    echo "$k. Guardá en datos-nuevo.ini el contenido de datos.ini con el host de la sección [$OBJ]"
                         echo "   cambiado a $NUEVO_HOST. Los host= de las otras secciones quedan como están." ;;
            cola)        echo "$k. Guardá en desde.log el contenido de respaldo.log desde la línea que marca el INICIO del"
                         echo "   respaldo del $DIA hasta el final del archivo." ;;
        esac
        k=$(( k + 1 ))
    done
}

verificar() {
    local t a b v x ok=si
    for t in "${TAREAS[@]}"; do
        read -r a b v <<< "$(_ARCH "$t")"; x=$(_ESPERADO "$t")
        inciso "$b"; check_contenido "$b tiene exactamente las líneas pedidas" "$b" "${!x}"
    done
    inciso "originales"
    for t in "${TAREAS[@]}"; do
        read -r a b v <<< "$(_ARCH "$t")"
        [ "$(cat "$a" 2>/dev/null; printf x)" = "${!v}x" ] || ok=no
    done
    check_eq "los originales siguen intactos" si "$ok"
}

_resolver_impl() {
    local roto=$1 t
    for t in "${TAREAS[@]}"; do
        if [ "$t" = "$roto" ]; then
            case $t.$(( SEMILLA % 2 )) in      # los errores típicos; la semilla elige cuál
                lineas.0)      sed "${DESDE},${HASTA}p" inventario.txt > tramo.txt ;;                    # sin -n
                lineas.1)      sed -n "$(( DESDE + 1 )),${HASTA}p" inventario.txt > tramo.txt ;;        # le erra por uno
                comentarios.*) sed '/#/d' servicio.conf > limpio.conf ;;                                 # sin anclar
                nivel.0)       if [ "$MODO" = borrar ]; then sed "/$NIV/d" app.log > filtrado.log        # sin corchetes
                               else sed -n "/$NIV/p" app.log > filtrado.log; fi ;;
                nivel.1)       if [ "$MODO" = borrar ]; then sed "/[$NIV]/d" app.log > filtrado.log      # corchetes sin escapar
                               else sed -n "/[$NIV]/p" app.log > filtrado.log; fi ;;
                bloque.0)      sed -n "/\[$OBJ\]/,/^\[/p" datos.ini > seccion.txt ;;                     # sin ^
                bloque.1)      sed -n "/^[$OBJ]/,/^\[/p" datos.ini > seccion.txt ;;                      # corchetes sin escapar
                enbloque.0)    sed "s/^host=.*/host=$NUEVO_HOST/" datos.ini > datos-nuevo.ini ;;         # sin rango
                enbloque.1)    sed "/\[$OBJ\]/,/^\[/ s/^host=.*/host=$NUEVO_HOST/" datos.ini > datos-nuevo.ini ;;   # sin ^
                cola.0)        sed -n "/$DIA/,\$p" respaldo.log > desde.log ;;                           # el aviso abre el rango
                cola.1)        sed -n "/^=== inicio $DIA/,/^=== inicio/p" respaldo.log > desde.log ;;   # corta en la próxima
            esac
            continue
        fi
        case $t in
            lineas)      sed -n "${DESDE},${HASTA}p" inventario.txt > tramo.txt ;;
            comentarios) sed '/^#/d' servicio.conf > limpio.conf ;;
            nivel)       if [ "$MODO" = borrar ]; then sed "/\[$NIV\]/d" app.log > filtrado.log
                         else sed -n "/\[$NIV\]/p" app.log > filtrado.log; fi ;;
            bloque)      sed -n "/^\[$OBJ\]/,/^\[$SIG\]/p" datos.ini > seccion.txt ;;
            enbloque)    sed "/^\[$OBJ\]/,/^\[/ s/^host=.*/host=$NUEVO_HOST/" datos.ini > datos-nuevo.ini ;;
            cola)        sed -n "/^=== inicio $DIA ===/,\$p" respaldo.log > desde.log ;;
        esac
    done
    return 0
}
resolver() { _resolver_impl ""; }
mutante() { _resolver_impl "${TAREAS[0]}"; }

pista1() {
    echo "Mirá primero el archivo con cat -n: ¿qué líneas querés, y qué tienen que las demás no tengan?"
    echo "Probá el comando sin > y contá lo que sale. ¿Sale alguna línea dos veces? ¿Alguna de más?"
    tiene lineas && echo "Si te sale todo el archivo y encima repetido, ¿quién más está imprimiendo además de tu p?"
    { tiene comentarios || tiene nivel; } && echo "Tu patrón busca en TODA la línea, como grep. ¿Dónde está exactamente lo que te importa: al principio, entre corchetes?"
    { tiene bloque || tiene enbloque; } && echo "Un rango tiene dos puntas, cada una entre sus barras. ¿Alguna otra línea, además del encabezado, contiene el nombre de la sección? ¿Y qué significa [ ] en una regex?"
    tiene enbloque && echo "Una sustitución puede llevar una dirección adelante, como cualquier comando: ¿a qué líneas querés limitarla?"
    tiene cola && echo "Una punta del rango puede ser un patrón y la otra un número de línea. ¿Qué dirección significa 'la última'?"
    return 0
}

pista2() {
    echo "Dónde leer:"
    echo "  man sed   →  /-n   y la sección Addresses: /^ *Addresses"
    echo "  info sed  →  el capítulo \"Addresses\": por número, por regex, \$ y los rangos addr1,addr2"
    return 0
}

pista3() {
    echo "Del manual:"
    echo
    man_opcion sed -n 4
    man_extracto sed '^ *Addresses' '^ *After the address' 9
    echo
    echo "  N,Mp de la N a la M · \$ la última · /re/ las que coinciden · /a/,/b/ de a hasta la próxima b"
    echo "  Un comando con dirección: '/a/,/b/ s/x/y/' sustituye solo adentro del rango. p imprime, d borra."
    return 0
}

solucion() {
    echo "Una solución (hay otras):"
    echo
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            lineas)      echo "  sed -n '${DESDE},${HASTA}p' inventario.txt > tramo.txt"
                         echo "      # sin -n, sed imprime todo solo, y las del rango salen dos veces" ;;
            comentarios) echo "  sed '/^#/d' servicio.conf > limpio.conf"
                         echo "      # con /#/ también se van color_fondo=#… y la url con #ancla" ;;
            nivel)       if [ "$MODO" = borrar ]; then echo "  sed '/\\[$NIV\\]/d' app.log > filtrado.log"
                         else echo "  sed -n '/\\[$NIV\\]/p' app.log > filtrado.log"; fi
                         echo "      # sin corchetes agarra el mensaje que dice $NIV; con [$NIV] sin escapar es un CONJUNTO de letras" ;;
            bloque)      echo "  sed -n '/^\\[$OBJ\\]/,/^\\[$SIG\\]/p' datos.ini > seccion.txt     (o /^\\[/ para 'la próxima sección')"
                         echo "      # sin ^, el comentario que nombra [$OBJ] también abre el rango" ;;
            enbloque)    echo "  sed '/^\\[$OBJ\\]/,/^\\[/ s/^host=.*/host=$NUEVO_HOST/' datos.ini > datos-nuevo.ini"
                         echo "      # la dirección limita la s al bloque; sin ella cambian todos los host=" ;;
            cola)        echo "  sed -n '/^=== inicio $DIA ===/,\$p' respaldo.log > desde.log"
                         echo "      # \$ es la última línea; el aviso de arriba también tiene la fecha, por eso el patrón completo" ;;
        esac
    done
}

despues() {
    cat <<EOF
- Un comando de sed es DIRECCIÓN + COMANDO. Sin dirección, se aplica a todas las líneas.
- p imprime y sed imprime solo al final de cada ciclo: p sin -n = líneas repetidas.
- d tira la línea: '/^#/d' es grep -v '^#'. '-n /x/p' es grep x.
- Los patrones buscan en toda la línea: anclá (^) o usá la estructura ([DEBUG] con los corchetes escapados).
- Rango /a/,/b/: empieza en la primera a, termina en la PRÓXIMA b (que se busca desde la línea siguiente).
  Termina y puede volver a abrirse si aparece otra a más abajo: por eso un comentario que nombra la
  sección suma líneas.
- '/a/,\$' va hasta el final; '/a/,/b/ s/x/y/' cambia solo dentro del bloque (la base de editar un .ini).
- En auditoría: sacar la sección [db] de una configuración o el tramo de un log desde un incidente
  es juntar evidencia acotada, sin pegar el archivo entero en el informe.
Para explorar: info sed → "Addresses": addr1,+N (N líneas más) y el ! (todas MENOS las del rango).
Variante: $VARIANTE
EOF
}

preguntas() {
    cat <<'EOF'
¿Por qué sed '2,4p' (sin -n) muestra todo el archivo y encima repite tres líneas?
¿Qué diferencia hay entre /\[db\]/ y /[db]/? ¿Qué líneas agarra cada uno?
En /^\[db\]/,/^\[/p, ¿por qué el segundo patrón no corta en la misma línea [db] donde empezó?
¿Por qué un comentario que dice [db] en otra sección agrega líneas al rango, aunque el rango ya se cerró?
EOF
}
