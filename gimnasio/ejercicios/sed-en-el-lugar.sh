# Ejercicio del Gimnasio: editar en el lugar con sed -i: anclar antes de tocar, -i.bak (y la
# trampa de correrlo dos veces: ## y el respaldo pisado), borrar líneas en el lugar, varios
# archivos de una, una sección con un rango, y el enlace duro que -i separa.
# De la lección sed-en-el-lugar (39). Pedido el 2026-12-12. Spoiler: contiene la solución.

ATOMO_ID="sed-en-el-lugar"
ATOMO_TITULO="sed -i: editar el archivo sin romper nada"
ATOMO_ACTO="gim"
ATOMO_COMANDOS="sed ln"
ATOMO_TIEMPO_BASE=480

_DIRECTIVAS=(PermitRootLogin PasswordAuthentication X11Forwarding PermitEmptyPasswords)
_VARS=(DEBUG TRACE MODO_PRUEBA)
_ROLES=(web db cache correo dns backup proxy)

plan() {
    case $NIVEL in
        0) TAREAS=(editar respaldo) ;;
        1) TAREAS=(borrar respaldo) ;;
        2) TAREAS=(varios bloque) ;;
        *) TAREAS=(enlace varios bloque) ;;
    esac
    local i l

    # sshd.conf: una directiva de yes a no; el comentario #Directiva yes (como en el sshd_config de fábrica) no se toca
    elegir "${_DIRECTIVAS[@]}"; DIR=$E
    rnd_entre 2200 2299; local pt=$R
    SSH="# servidor ssh: valores de la política de la empresa"$'\n'
    SSH+="Port $pt"$'\n'
    SSH+="#$DIR yes"$'\n'
    SSH+="# $DIR yes solo se permite en el laboratorio"$'\n'
    SSH+="$DIR yes"$'\n'
    SSH+="MaxAuthTries 3"$'\n'
    SSH_OK=${SSH/$'\n'"$DIR yes"$'\n'/$'\n'"$DIR no"$'\n'}

    # app.env: comentar VAR=1 dejando app.env.bak; LOG_VAR=no y el comentario no se tocan
    elegir "${_VARS[@]}"; VAR=$E
    ENVT="# $VAR=1 activa el modo de pruebas"$'\n'"HOST=0.0.0.0"$'\n'"$VAR=1"$'\n'"LOG_$VAR=no"$'\n'"PORT=8080"$'\n'
    ENV_OK=${ENVT/$'\n'"$VAR=1"$'\n'/$'\n'"#$VAR=1"$'\n'}

    # permitidos.txt: borrar las líneas de srv-K (dos IP); srv-K0… y srv-K2 son otros
    rnd_entre 1 3; BAJA="srv-$R"
    local -a roles; tomar _ROLES 6 roles
    local -a lin=("$BAJA  10.0.$R.1  ${roles[0]}" "${BAJA}0  10.0.${R}0.1  ${roles[1]}" "srv-7  10.0.7.1  ${roles[2]}"
                  "$BAJA  10.0.$R.2  ${roles[0]}" "${BAJA}2  10.0.${R}2.1  ${roles[3]}" "srv-8  10.0.8.1  ${roles[4]}")
    barajar lin
    PERM="# servidor  ip  rol"$'\n'; PERM_OK=$PERM
    for l in "${lin[@]}"; do PERM+="$l"$'\n'; [[ $l == "$BAJA "* ]] || PERM_OK+="$l"$'\n'; done

    # sitios/*.conf: dominio viejo → nuevo en todos los .conf; notas.txt lo nombra y no se toca
    VIEJO=intranet.viejo.local; elegir portal.empresa.local intra.sur.local web.central.local; NUEVO_DOM=$E
    rnd_entre 3 4; NSIT=$R
    local -a nom=(clientes pagos legajos turnos); SIT_NOM=("${nom[@]:0:$NSIT}")
    SIT=(); SIT_OK=()
    for (( i = 0; i < NSIT; i++ )); do
        l="# sitio ${SIT_NOM[i]}"$'\n'
        l+="inicio=http://$VIEJO/${SIT_NOM[i]}"$'\n'
        (( i % 2 == 0 )) && l+="espejos=http://$VIEJO/a http://$VIEJO/b"$'\n'
        l+="ayuda=https://docs.ejemplo.com/${SIT_NOM[i]}"$'\n'
        SIT+=("$l"); SIT_OK+=("${l//$VIEJO/$NUEVO_DOM}")
    done
    NOTAS="Pendiente: migrar de $VIEJO a $NUEVO_DOM en todos los sitios."$'\n'

    # datos.ini: cambiar puerto solo en la sección OBJ; db, cache y smtp tienen puerto=
    local -a secs=(db cache smtp); barajar secs; OBJ=${secs[0]}
    rnd_entre 7000 7999; NPUERTO=$R
    local -a orden=(general "${secs[@]}" log)
    INI=""
    local s
    for s in "${orden[@]}"; do
        case $s in
            general) INI+="[general]"$'\n'"nombre=app"$'\n' ;;
            db)      INI+="[db]"$'\n'"host=db01"$'\n'"puerto=5432"$'\n' ;;
            cache)   INI+="[cache]"$'\n'"host=cache01"$'\n'"puerto=6379"$'\n' ;;
            smtp)    INI+="[smtp]"$'\n'"host=correo01"$'\n'"puerto=587"$'\n' ;;
            log)     INI+="[log]"$'\n'"nivel=info"$'\n' ;;
        esac
    done
    INI_OK=$(sed "/^\[$OBJ\]/,/^\[/ s/^puerto=.*/puerto=$NPUERTO/" <<< "$INI")$'\n'

    # config.ini + activo.ini (enlace duro): cambiar nivel y que sigan siendo el mismo archivo
    elegir debug warn error; NNIVEL=$E
    CFG="# lo lee el servicio por el nombre activo.ini"$'\n'"[log]"$'\n'"nivel=info"$'\n'"ruta=/var/log/app.log"$'\n'
    CFG_OK=${CFG/nivel=info/nivel=$NNIVEL}

    MUTANTE_APLICA=1
    VARIANTE="tareas: ${TAREAS[*]} · $DIR · $VAR · baja $BAJA · $NSIT sitios → $NUEVO_DOM · puerto de [$OBJ] · nivel=$NNIVEL"
}

generar() {
    local t i
    for t in "${TAREAS[@]}"; do
        case $t in
            editar)   printf '%s' "$SSH" > sshd.conf ;;
            respaldo) printf '%s' "$ENVT" > app.env ;;
            borrar)   printf '%s' "$PERM" > permitidos.txt ;;
            varios)   mkdir -p sitios
                      for (( i = 0; i < NSIT; i++ )); do printf '%s' "${SIT[i]}" > "sitios/${SIT_NOM[i]}.conf"; done
                      printf '%s' "$NOTAS" > sitios/notas.txt ;;
            bloque)   printf '%s' "$INI" > datos.ini ;;
            enlace)   printf '%s' "$CFG" > config.ini; ln config.ini activo.ini ;;
        esac
    done
    return 0
}

consigna() {
    echo "Hoy se edita EN EL LUGAR: los archivos tienen que quedar cambiados (no hay que crear otros)."
    echo "Antes de cada -i, probá la misma línea sin -i: un -i mal hecho no avisa."
    echo
    local t k=1
    for t in "${TAREAS[@]}"; do
        case $t in
            editar)   echo "$k. En sshd.conf, pasá la directiva $DIR de yes a no. Solo la directiva activa: las líneas"
                      echo "   de comentario quedan como están." ;;
            respaldo) echo "$k. En app.env, comentá la línea $VAR=1 (un # al principio), dejando app.env.bak con el"
                      echo "   archivo exactamente como está ahora. Las otras líneas no se tocan." ;;
            borrar)   echo "$k. El servidor $BAJA se dio de baja: sacá de permitidos.txt todas sus líneas. Los demás"
                      echo "   servidores se quedan (ojo con los nombres parecidos)." ;;
            varios)   echo "$k. En todos los .conf de la carpeta sitios/, cambiá el dominio $VIEJO por"
                      echo "   $NUEVO_DOM, todas las veces que aparezca. sitios/notas.txt no es una configuración:"
                      echo "   no se toca." ;;
            bloque)   echo "$k. En datos.ini, cambiá el puerto de la sección [$OBJ] a $NPUERTO. Los puerto= de las otras"
                      echo "   secciones quedan como están." ;;
            enlace)   echo "$k. En config.ini, cambiá nivel=info por nivel=$NNIVEL. activo.ini es un enlace duro a config.ini"
                      echo "   (el servicio lee ese nombre): al terminar, los dos nombres tienen que seguir siendo el MISMO"
                      echo "   archivo y mostrar el cambio." ;;
        esac
        k=$(( k + 1 ))
    done
}

_ino() { stat -c %i "$1" 2>/dev/null || echo "no-$1"; }

verificar() {
    local t i ok
    for t in "${TAREAS[@]}"; do
        case $t in
            editar)   inciso "sshd.conf"; check_contenido "sshd.conf tiene la directiva en no y los comentarios igual" sshd.conf "$SSH_OK" ;;
            respaldo) inciso "app.env"
                      check_contenido "app.env tiene la línea comentada (una vez) y el resto igual" app.env "$ENV_OK"
                      check_contenido "app.env.bak tiene el archivo como estaba al principio" app.env.bak "$ENVT" ;;
            borrar)   inciso "permitidos.txt"; check_contenido "permitidos.txt tiene los servidores que siguen, y nada más" permitidos.txt "$PERM_OK" ;;
            varios)   inciso "sitios/"
                      ok=0
                      for (( i = 0; i < NSIT; i++ )); do
                          [ "$(cat "sitios/${SIT_NOM[i]}.conf" 2>/dev/null; printf x)" = "${SIT_OK[i]}x" ] && ok=$(( ok + 1 ))
                      done
                      check_eq ".conf con todas las direcciones cambiadas y el resto igual" "$NSIT" "$ok"
                      check_contenido "sitios/notas.txt quedó como estaba" sitios/notas.txt "$NOTAS" ;;
            bloque)   inciso "datos.ini"; check_contenido "datos.ini tiene el puerto nuevo solo en su sección" datos.ini "$INI_OK" ;;
            enlace)   inciso "config.ini y activo.ini"
                      check_contenido "config.ini tiene el nivel nuevo y el resto igual" config.ini "$CFG_OK"
                      check_contenido "activo.ini muestra el cambio" activo.ini "$CFG_OK"
                      local a b; a=$(_ino config.ini); b=$(_ino activo.ini)
                      check_eq "config.ini y activo.ini son el mismo archivo (mismo inodo)" si "$([ "$a" = "$b" ] && echo si || echo no)" ;;
        esac
    done
}

_resolver_impl() {
    local roto=$1 t
    for t in "${TAREAS[@]}"; do
        if [ "$t" = "$roto" ]; then
            case $t.$(( SEMILLA % 2 )) in      # los errores típicos; la semilla elige cuál
                editar.0)   sed -i "s/$DIR yes/$DIR no/" sshd.conf ;;                                  # sin anclar: el comentario también
                editar.1)   sed "s/^$DIR yes/$DIR no/" sshd.conf > sshd.conf ;;                       # > sobre sí mismo: vacío
                respaldo.0) sed -i "s/^$VAR=/#$VAR=/" app.env ;;                                       # sin respaldo
                respaldo.1) sed -i.bak "s/$VAR=1/#$VAR=1/" app.env; sed -i.bak "s/$VAR=1/#$VAR=1/" app.env ;;   # dos veces: ## y .bak pisado
                borrar.0)   sed -i "/$BAJA/d" permitidos.txt ;;                                         # srv-1 también borra srv-10 y srv-12
                borrar.1)   sed "/^$BAJA /d" permitidos.txt > /dev/null ;;                              # sin -i: solo lo mostró
                varios.0)   sed -i "s#$VIEJO#$NUEVO_DOM#g" sitios/* ;;                                  # también notas.txt
                varios.1)   sed -i "s#$VIEJO#$NUEVO_DOM#" sitios/*.conf ;;                              # sin g
                bloque.0)   sed -i "s/^puerto=.*/puerto=$NPUERTO/" datos.ini ;;                         # sin rango
                bloque.1)   sed -n -i "/^\[$OBJ\]/,/^\[/ s/^puerto=.*/puerto=$NPUERTO/p" datos.ini ;;   # -n con -i: queda una línea
                enlace.0)   sed -i "s/^nivel=info/nivel=$NNIVEL/" config.ini ;;                         # -i separa el enlace
                enlace.1)   sed "s/^nivel=info/nivel=$NNIVEL/" config.ini > config.tmp && mv config.tmp config.ini ;;   # mv también
            esac
            continue
        fi
        case $t in
            editar)   sed -i "s/^$DIR yes/$DIR no/" sshd.conf ;;
            respaldo) sed -i.bak "s/^$VAR=1/#$VAR=1/" app.env ;;
            borrar)   sed -i "/^$BAJA /d" permitidos.txt ;;
            varios)   sed -i "s#$VIEJO#$NUEVO_DOM#g" sitios/*.conf ;;
            bloque)   sed -i "/^\[$OBJ\]/,/^\[/ s/^puerto=.*/puerto=$NPUERTO/" datos.ini ;;
            enlace)   sed -i "s/^nivel=info/nivel=$NNIVEL/" config.ini && ln -f config.ini activo.ini ;;
        esac
    done
    return 0
}
resolver() { _resolver_impl ""; }
mutante() { _resolver_impl "${TAREAS[0]}"; }

pista1() {
    echo "Antes de cada -i: la misma línea SIN -i, y mirá qué cambiaría (con | diff archivo -). ¿Cambia solo lo que querés?"
    tiene editar && echo "¿Cuántas líneas contienen '$DIR yes'? ¿Cuál es la activa, y cómo EMPIEZA?"
    tiene respaldo && echo "¿Qué pasa con el respaldo si corrés el mismo -i.bak dos veces? ¿Y con el #?"
    tiene borrar && echo "¿'$BAJA' aparece adentro del nombre de otro servidor? ¿Qué viene justo después del nombre?"
    tiene varios && echo "-i acepta varios archivos de una. ¿Qué patrón de bash nombra solo los .conf? ¿Hay líneas con el dominio dos veces?"
    tiene bloque && echo "Un s// puede llevar una dirección adelante: ¿desde qué línea hasta cuál querés limitarlo?"
    tiene enlace && echo "¿Qué hace -i por dentro con el inodo? Si después de editar los nombres quedaron separados, ¿cómo volvés a hacer que activo.ini nombre al mismo inodo? (o: ¿hay forma de escribir ADENTRO del archivo que ya existe?)"
    return 0
}

pista2() {
    echo "Dónde leer:"
    echo "  man sed   →  /-i   (el SUFIJO va pegado: -i.bak)"
    echo "  info sed  →  \"Reporting Bugs\": por qué -i rompe los enlaces duros"
    tiene enlace && echo "  man ln    →  /-f   (reemplazar un nombre que ya existe)"
    echo "  y repasá la lección de sed-direcciones: /a/,/b/ s/x/y/"
    return 0
}

pista3() {
    echo "Del manual:"
    echo
    man_opcion sed -i 6
    tiene enlace && { echo; man_opcion ln -f 3; }
    echo
    echo "  sed -i 's/^X/Y/' f    en el lugar · -i.bak con respaldo · sed -i '/^X /d' f borra en el lugar"
    echo "  sed -i 's/a/b/g' dir/*.conf   varios archivos · sed -i '/^\\[s\\]/,/^\\[/ s/x/y/' f   solo en una sección"
    tiene enlace && echo "  -i deja el nombre apuntando a un inodo NUEVO; > escribe adentro del inodo que ya existe."
    return 0
}

solucion() {
    echo "Una solución (hay otras):"
    echo
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            editar)   echo "  sed -i 's/^$DIR yes/$DIR no/' sshd.conf"
                      echo "      # sin ^, el comentario #$DIR yes también cambia; con > sshd.conf, el archivo queda vacío" ;;
            respaldo) echo "  sed -i.bak 's/^$VAR=1/#$VAR=1/' app.env"
                      echo "      # una sola vez: la segunda deja ##$VAR=1 y PISA el .bak con la versión ya cambiada"
                      echo "      # (si te pasó: mv app.env.bak app.env no alcanza; volvé a armar el original y repetí)" ;;
            borrar)   echo "  sed -i '/^$BAJA /d' permitidos.txt"
                      echo "      # el espacio después del nombre deja afuera a ${BAJA}0 y ${BAJA}2" ;;
            varios)   echo "  sed -i 's#$VIEJO#$NUEVO_DOM#g' sitios/*.conf"
                      echo "      # el * lo expande bash antes: sed recibe la lista y edita cada uno; con sitios/* entra notas.txt" ;;
            bloque)   echo "  sed -i '/^\\[$OBJ\\]/,/^\\[/ s/^puerto=.*/puerto=$NPUERTO/' datos.ini"
                      echo "      # nunca -n con -i: el archivo queda solo con lo que imprimiste" ;;
            enlace)   echo "  sed -i 's/^nivel=info/nivel=$NNIVEL/' config.ini && ln -f config.ini activo.ini"
                      echo "      # o sin romperlo nunca: sed 's/…/…/' config.ini > /tmp/nuevo && cat /tmp/nuevo > config.ini"
                      echo "      # (> vacía y escribe ADENTRO del mismo inodo; -i y mv ponen un inodo nuevo)" ;;
        esac
    done
}

despues() {
    cat <<EOF
- -i no avisa: probá siempre antes, sin -i y con | diff archivo -.
- -i.bak guarda el original UNA vez. Si repetís el comando, el .bak pasa a ser la versión ya cambiada,
  y un s/X/#X/ sin ancla agrega otro # cada vez (##X). Anclar con ^ lo vuelve seguro de repetir
  solo si el patrón deja de coincidir después del cambio.
- -i con varios archivos: sed -i 's/a/b/g' *.conf edita cada uno por separado.
- Nunca -n con -i: lo que no imprimís desaparece del archivo.
- -i (igual que > tmp && mv) deja el nombre en un inodo NUEVO: los enlaces duros siguen con el viejo.
  Para conservar el inodo: cat nuevo > archivo (escribe adentro), o volver a enlazar con ln -f.
- En auditoría: cambiar sshd_config con -i.bak deja evidencia del antes; sin respaldo no hay cómo
  mostrar qué había (y la gestión de cambios pide poder volver atrás).
Para explorar: man sed → /--follow-symlinks (los simbólicos sí tienen arreglo; los duros no).
Variante: $VARIANTE
EOF
}

preguntas() {
    cat <<'EOF'
¿Por qué correr dos veces sed -i.bak 's/X=/#X=/' te deja sin el respaldo bueno?
¿Por qué sed -n -i borra casi todo el archivo?
Después de sed -i en un archivo con un enlace duro, ¿qué muestra cada nombre y por qué?
¿Por qué cat nuevo > archivo conserva el enlace y mv nuevo archivo no?
EOF
}
