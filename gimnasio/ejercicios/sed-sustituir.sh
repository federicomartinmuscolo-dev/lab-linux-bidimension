# Ejercicio del Gimnasio: sed s/// sin -i: la primera o todas (g), otro separador para rutas,
# anclar (^PORT=), la trampa del "adentro de" (httpss, viejos), y grupos con -E (\1 \2) para
# invertir nombres, pasar fechas a ISO y enmascarar IPs. De la lección sed (37).
# Pedido el 2026-12-12. Spoiler: contiene la solución.

ATOMO_ID="sed-sustituir"
ATOMO_TITULO="sed s///: sustituir sin romper lo que no toca"
ATOMO_ACTO="gim"
ATOMO_COMANDOS="sed"
ATOMO_TIEMPO_BASE=420

_DOMINIOS=(tienda.com.ar api.local cdn.ejemplo.net blog.sur.org pagos.ejemplo.com)
_PERSONAS=("Pérez|Ana" "Gómez|Beto" "de la Fuente|Luis" "Ruiz|Carla María" "Díaz|Juan Pablo" "Sosa|Inés" "López Vidal|Marta")
_IPS=(10.0.0.5 192.168.1.20 172.16.0.4 10.20.30.40 192.168.4.9 203.0.113.8)

# _par ARCHIVO ORIGINAL ESPERADO → suma una línea al archivo y a lo que tiene que salir
_par() { local -n _o=O_$1 _k=K_$1; _o+=("$2"); _k+=("$3"); }
# _cuerpo NOMBRE → arma los textos (con \n final) desde los arrays, en el orden de IDX_NOMBRE
_cuerpo() {
    local -n _o=O_$1 _k=K_$1 _i=IDX_$1
    local i; printf -v "TXT_$1" '%s' ""; printf -v "OK_$1" '%s' ""
    local t="" k=""
    for i in "${_i[@]}"; do t+="${_o[i]}"$'\n'; k+="${_k[i]}"$'\n'; done
    printf -v "TXT_$1" '%s' "$t"; printf -v "OK_$1" '%s' "$k"
}
# _mezclar NOMBRE FIJAS → orden de las líneas: las primeras FIJAS quedan arriba, el resto al azar
_mezclar() {
    local -n _o=O_$1; local -a idx=() resto=(); local i
    for (( i = 0; i < ${#_o[@]}; i++ )); do if (( i < $2 )); then idx+=("$i"); else resto+=("$i"); fi; done
    barajar resto; printf -v _tmp '%s ' "${idx[@]}" "${resto[@]}"
    read -r -a "IDX_$1" <<< "$_tmp"
}

plan() {
    case $NIVEL in
        0) TAREAS=(protocolo) ;;
        1) TAREAS=(protocolo puerto) ;;
        2) TAREAS=(rutas invertir) ;;
        *) TAREAS=(puerto fechas ips) ;;
    esac
    local -a d; tomar _DOMINIOS 4 d
    local p n i

    # sitio.conf: http:// → https://, con https que ya estaban (la trampa del httpss) y dos en una línea (g)
    O_sitio=(); K_sitio=()
    _par sitio "# enlaces del sitio (http es el protocolo viejo)" "# enlaces del sitio (http es el protocolo viejo)"
    _par sitio "inicio=http://${d[0]}/" "inicio=https://${d[0]}/"
    _par sitio "api=https://${d[1]}/v2" "api=https://${d[1]}/v2"
    _par sitio "espejo=http://${d[2]}/a y http://${d[3]}/b" "espejo=https://${d[2]}/a y https://${d[3]}/b"
    _par sitio "seguro=https://${d[3]}/login" "seguro=https://${d[3]}/login"
    _par sitio "descarga=http://${d[1]}/archivo.tar.gz" "descarga=https://${d[1]}/archivo.tar.gz"
    _mezclar sitio 1; _cuerpo sitio

    # app.env: solo la variable PORT; ADMIN_PORT, OTHER_PORT, EXPORT=PORT= y el comentario no
    rnd_entre 8000 8099; p=$R; rnd_entre 9000 9999; NUEVO=$R
    O_env=(); K_env=()
    _par env "# PORT=$p es el valor de fábrica" "# PORT=$p es el valor de fábrica"
    _par env "HOST=0.0.0.0" "HOST=0.0.0.0"
    _par env "PORT=$p" "PORT=$NUEVO"
    _par env "ADMIN_PORT=$(( p + 1 ))" "ADMIN_PORT=$(( p + 1 ))"
    _par env "OTHER_PORT=$p" "OTHER_PORT=$p"
    _par env "EXPORT=PORT=$p" "EXPORT=PORT=$p"
    _mezclar env 1; _cuerpo env

    # rutas.conf: /var/www/viejo → /srv/sitio; /var/www/viejos y /var/log/viejo son otra cosa
    O_rutas=(); K_rutas=()
    _par rutas "DocumentRoot /var/www/viejo/public" "DocumentRoot /srv/sitio/public"
    _par rutas "Alias /img /var/www/viejo/img y /css /var/www/viejo/css" "Alias /img /srv/sitio/img y /css /srv/sitio/css"
    _par rutas "# respaldo viejo en /var/www/viejos/2025" "# respaldo viejo en /var/www/viejos/2025"
    _par rutas "ErrorLog /var/log/viejo/error.log" "ErrorLog /var/log/viejo/error.log"
    _par rutas "Include /var/www/viejo/conf.d/*.conf" "Include /srv/sitio/conf.d/*.conf"
    _mezclar rutas 0; _cuerpo rutas

    # personas.txt: "Apellido, Nombre" → "Nombre Apellido" (nombres y apellidos de dos palabras)
    local -a otras=() per=("de la Fuente|Luis" "Ruiz|Carla María")   # siempre: apellido y nombre de dos palabras
    for i in "${_PERSONAS[@]}"; do [[ $i == "de la Fuente|Luis" || $i == "Ruiz|Carla María" ]] || otras+=("$i"); done
    tomar otras 3 otras; per+=("${otras[@]}")
    O_per=(); K_per=()
    for i in "${per[@]}"; do _par per "${i%%|*}, ${i#*|}" "${i#*|} ${i%%|*}"; done
    _mezclar per 0; _cuerpo per

    # eventos.log: dd/mm/aaaa → aaaa-mm-dd, a veces dos en la línea; 3/4 no es una fecha
    O_ev=(); K_ev=()
    local -a f=() iso=() dd mm aa
    for i in 0 1 2 3 4; do
        rnd_entre 1 28; dd=$(printf %02d "$R"); rnd_entre 1 12; mm=$(printf %02d "$R"); elegir 2025 2026 2027; aa=$E
        f+=("$dd/$mm/$aa"); iso+=("$aa-$mm-$dd")
    done
    _par ev "${f[0]} respaldo terminado (3/4 discos)" "${iso[0]} respaldo terminado (3/4 discos)"
    _par ev "${f[1]} alta de usuario, vence el ${f[2]}" "${iso[1]} alta de usuario, vence el ${iso[2]}"
    _par ev "${f[3]} reinicio del servidor" "${iso[3]} reinicio del servidor"
    _par ev "aviso: el certificado vence el ${f[4]}" "aviso: el certificado vence el ${iso[4]}"
    _mezclar ev 0; _cuerpo ev

    # accesos.txt: enmascarar el último número de cada IP (10.0.0.5 → 10.0.0.x); v2.4.1 y 1.500.000 no son IPs
    local -a ip; tomar _IPS 5 ip
    _m() { M=${1%.*}.x; }
    O_ip=(); K_ip=(); local a b c
    _m "${ip[0]}"; a=$M; _par ip "${ip[0]} pidió /login" "$a pidió /login"
    _m "${ip[1]}"; a=$M; _m "${ip[2]}"; b=$M
    _par ip "monitor ${ip[1]} reenviado por ${ip[2]}" "monitor $a reenviado por $b"
    _m "${ip[3]}"; a=$M; _par ip "app-movil v2.4.1 desde ${ip[3]}" "app-movil v2.4.1 desde $a"
    _par ip "transferidos 1.500.000 bytes" "transferidos 1.500.000 bytes"
    _m "${ip[4]}"; c=$M; _par ip "bloqueado: ${ip[4]}" "bloqueado: $c"
    _mezclar ip 0; _cuerpo ip

    MUTANTE_APLICA=1
    VARIANTE="tareas: ${TAREAS[*]} · puerto nuevo $NUEVO"
}

_ARCH() {
    case $1 in protocolo) echo "sitio.conf sitio-ok.conf sitio" ;; puerto) echo "app.env app-ok.env env" ;;
               rutas) echo "rutas.conf rutas-ok.conf rutas" ;; invertir) echo "personas.txt nombres.txt per" ;;
               fechas) echo "eventos.log eventos-iso.log ev" ;; ips) echo "accesos.txt anonimo.txt ip" ;; esac
}

generar() {
    local t a b v x
    for t in "${TAREAS[@]}"; do read -r a b v <<< "$(_ARCH "$t")"; x=TXT_$v; printf '%s' "${!x}" > "$a"; done
    return 0
}

consigna() {
    echo "Hoy se edita texto sin abrir un editor. Cada tarea lee un archivo y guarda el resultado en OTRO;"
    echo "los originales no se modifican."
    echo
    local t k=1
    for t in "${TAREAS[@]}"; do
        case $t in
            protocolo) echo "$k. Guardá en sitio-ok.conf el contenido de sitio.conf con TODAS las direcciones http:// pasadas a"
                       echo "   https://. Lo demás, igual (las que ya eran https:// no se tocan)." ;;
            puerto)    echo "$k. Guardá en app-ok.env el contenido de app.env con la variable PORT en $NUEVO. Solo PORT: las otras"
                       echo "   variables y el comentario quedan como están." ;;
            rutas)     echo "$k. Guardá en rutas-ok.conf el contenido de rutas.conf con la carpeta /var/www/viejo cambiada por"
                       echo "   /srv/sitio en todas partes. Ojo: /var/www/viejos y /var/log/viejo son OTRAS carpetas." ;;
            invertir)  echo "$k. personas.txt tiene una persona por línea, como Apellido, Nombre. Guardá en nombres.txt cada"
                       echo "   una como Nombre Apellido (sin la coma). Hay nombres y apellidos de más de una palabra." ;;
            fechas)    echo "$k. Guardá en eventos-iso.log el contenido de eventos.log con cada fecha dd/mm/aaaa escrita como"
                       echo "   aaaa-mm-dd (15/03/2026 → 2026-03-15). Lo demás, igual." ;;
            ips)       echo "$k. Guardá en anonimo.txt el contenido de accesos.txt con el ÚLTIMO número de cada IP cambiado por"
                       echo "   una x (10.0.0.5 → 10.0.0.x). Lo que no es una IP, igual." ;;
        esac
        k=$(( k + 1 ))
    done
}

verificar() {
    local t a b v x ok=si
    for t in "${TAREAS[@]}"; do
        read -r a b v <<< "$(_ARCH "$t")"; x=OK_$v
        inciso "$b"; check_contenido "$b tiene el texto con los cambios pedidos, y nada más" "$b" "${!x}"
    done
    inciso "originales"
    for t in "${TAREAS[@]}"; do
        read -r a b v <<< "$(_ARCH "$t")"; x=TXT_$v
        [ "$(cat "$a" 2>/dev/null; printf x)" = "${!x}x" ] || ok=no
    done
    check_eq "los originales siguen intactos" si "$ok"
}

_resolver_impl() {
    local roto=$1 t
    for t in "${TAREAS[@]}"; do
        if [ "$t" = "$roto" ]; then
            case $t.$(( SEMILLA % 2 )) in      # los errores típicos; la semilla elige cuál
                protocolo.0) sed 's/http/https/g' sitio.conf > sitio-ok.conf ;;                 # httpss
                protocolo.1) sed 's#http://#https://#' sitio.conf > sitio-ok.conf ;;            # sin g
                puerto.0)    sed "s/PORT=.*/PORT=$NUEVO/" app.env > app-ok.env ;;               # sin anclar
                puerto.1)    sed "s/^PORT=/PORT=$NUEVO/" app.env > app-ok.env ;;                # se olvida del valor viejo
                rutas.*)     sed 's#/var/www/viejo#/srv/sitio#g' rutas.conf > rutas-ok.conf ;;  # también viejos
                invertir.*)  sed -E 's/^([^,]+), ([^ ]+)$/\2 \1/' personas.txt > nombres.txt ;;  # nombres de una palabra
                fechas.*)    sed -E 's#([0-9]{2})/([0-9]{2})/([0-9]{4})#\3-\2-\1#' eventos.log > eventos-iso.log ;;   # sin g
                ips.*)       sed -E 's/(([0-9]{1,3}\.){3})[0-9]{1,3}/\1x/' accesos.txt > anonimo.txt ;;      # sin g
            esac
            continue
        fi
        case $t in
            protocolo) sed 's#http://#https://#g' sitio.conf > sitio-ok.conf ;;
            puerto)    sed "s/^PORT=.*/PORT=$NUEVO/" app.env > app-ok.env ;;
            rutas)     sed 's#/var/www/viejo/#/srv/sitio/#g' rutas.conf > rutas-ok.conf ;;
            invertir)  sed -E 's/^([^,]+), (.+)$/\2 \1/' personas.txt > nombres.txt ;;
            fechas)    sed -E 's#([0-9]{2})/([0-9]{2})/([0-9]{4})#\3-\2-\1#g' eventos.log > eventos-iso.log ;;
            ips)       sed -E 's/(([0-9]{1,3}\.){3})[0-9]{1,3}/\1x/g' accesos.txt > anonimo.txt ;;
        esac
    done
    return 0
}
resolver() { _resolver_impl ""; }
mutante() { _resolver_impl "${TAREAS[0]}"; }

pista1() {
    echo "s cambia la PRIMERA coincidencia de cada línea. ¿Hay líneas con dos cosas para cambiar?"
    echo "Antes de reemplazar, mirá qué agarra tu patrón: reemplazalo por [&] y fijate qué queda entre corchetes."
    tiene protocolo && echo "¿'http' aparece también ADENTRO de algo que no hay que tocar? ¿Qué podés sumarle para que sea más específico?"
    tiene puerto && echo "¿Cuántas líneas contienen PORT=? ¿Qué tiene de distinto la que querés cambiar? ¿Dónde EMPIEZA?"
    tiene rutas && echo "Con tantas / en el patrón, ¿no conviene otro separador? ¿Y qué viene justo después de viejo en la carpeta buena?"
    { tiene invertir || tiene fechas || tiene ips; } && echo "Lo que querés mover de lugar va entre ( ), y en el reemplazo lo traés con \\1, \\2… ¿Qué opción hace falta para escribir los ( ) sin barras?"
    tiene ips && echo "Una IP es 'número y punto' tres veces y un número más. ¿Qué parte tenés que guardar en un grupo?"
    return 0
}

pista2() {
    echo "Dónde leer:"
    echo "  man sed   →  /-E"
    echo "  info sed  →  el capítulo \"The s Command\" (ahí están g, el número, & y \\1)"
    echo "  y en man grep, la sección REGULAR EXPRESSIONS: el patrón de s es una regex como la de grep."
    return 0
}

pista3() {
    echo "Del manual:"
    echo
    man_opcion sed -E 4
    man_extracto sed '^ *s/regexp/replacement/' '^ *[a-z]( |$)' 8
    echo
    echo "  s/VIEJO/NUEVO/   la primera de cada línea · /g todas · /2 la segunda · el separador puede ser # o |"
    echo "  En NUEVO: & es todo lo que coincidió; \\1 \\2… lo que capturó cada ( ) del patrón (con -E)."
    return 0
}

solucion() {
    echo "Una solución (hay otras):"
    echo
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            protocolo) echo "  sed 's#http://#https://#g' sitio.conf > sitio-ok.conf"
                       echo "      # con s/http/https/ las https:// quedan httpss://; sin la g, la segunda de la línea no cambia" ;;
            puerto)    echo "  sed 's/^PORT=.*/PORT=$NUEVO/' app.env > app-ok.env"
                       echo "      # ^ = la línea EMPIEZA con PORT=; .* = el valor viejo, sea cual sea" ;;
            rutas)     echo "  sed 's#/var/www/viejo/#/srv/sitio/#g' rutas.conf > rutas-ok.conf"
                       echo "      # la / final deja afuera a /var/www/viejos; # como separador evita escapar cada /" ;;
            invertir)  echo "  sed -E 's/^([^,]+), (.+)\$/\\2 \\1/' personas.txt > nombres.txt"
                       echo "      # ([^,]+) todo hasta la coma: el apellido · (.+) el resto: el nombre, aunque tenga espacios" ;;
            fechas)    echo "  sed -E 's#([0-9]{2})/([0-9]{2})/([0-9]{4})#\\3-\\2-\\1#g' eventos.log > eventos-iso.log"
                       echo "      # tres grupos: día, mes y año, y se escriben al revés; 3/4 no tiene esa forma" ;;
            ips)       echo "  sed -E 's/(([0-9]{1,3}\\.){3})[0-9]{1,3}/\\1x/g' accesos.txt > anonimo.txt"
                       echo "      # el grupo de afuera guarda los tres primeros 'número y punto'; el cuarto número se cambia por x" ;;
        esac
    done
}

despues() {
    cat <<EOF
- s cambia la primera coincidencia de cada línea; /g todas. Si una línea puede tener dos, poné g.
- El patrón es una regex, y casi siempre agarra más de lo que creés: probá con s/…/[&]/ antes de reemplazar.
- La trampa del "adentro de": http está en https, viejo está en viejos, PORT= está en ADMIN_PORT=.
  Se arregla siendo más específico (http://, viejo/) o anclando (^PORT=).
- Con rutas, otro separador: s#/a/b#/c/d# se lee mucho mejor que s/\/a\/b/\/c\/d/.
- Con -E, ( ) captura y \1 \2 lo reusan: invertir, reordenar (fechas a ISO) o conservar una parte (las IPs).
- En auditoría: anonimizar un log antes de mandarlo (las IPs con x) es minimización de datos personales.
Para explorar: info sed → "The s Command": la bandera I (sin importar mayúsculas) y \U (mayúsculas en el reemplazo).
Variante: $VARIANTE
EOF
}

preguntas() {
    cat <<'EOF'
¿Por qué sed 's/http/https/' convierte https:// en httpss://?
¿Qué cambia entre 's/PORT=.*/…/' y 's/^PORT=.*/…/'?
¿Por qué ([^,]+) y no (.+) para el apellido? ¿Qué pasaría con un nombre que tiene una coma?
En (([0-9]{1,3}\.){3})[0-9]{1,3}, ¿qué guarda \1 y por qué hacen falta los dos pares de paréntesis?
EOF
}
