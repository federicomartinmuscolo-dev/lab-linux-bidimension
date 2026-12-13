# Ejercicio del Gimnasio: grupos en las regex extendidas: ( )+ en los dominios de un email,
# ( ){3} en una IP y (a|b) para elegir entre alternativas. Con grep -oE y grep -E.
# Pedido el 2026-12-09 (en la kata no le salían los emails .com.ar). Spoiler: contiene la solución.

ATOMO_ID="regex-grupos"
ATOMO_TITULO="regex con grupos: ( )+, ( ){3} y (a|b)"
ATOMO_ACTO="gim"
ATOMO_COMANDOS="grep"
ATOMO_TIEMPO_BASE=420

_USUARIOS=(ana luis sofi marta rrhh caja pedro lucia)
# siempre hay un usuario con cada signo que nombra la consigna: si no, una regex que se lo olvida
# (o que pone el guion en el medio, [.-_], que es un rango) aprobaba por suerte
_USR_GUION=(ventas-2 mesa-1 guardia-3)
_USR_BAJO=(soporte_tecnico alta_medica juan_p)
_USR_PUNTO=(juan.perez mesa.entradas ana.diaz)
_DOMINIOS=(empresa.com empresa.com.ar estudio.gob.ar correo.org mail.empresa.com.ar clinica.net unlp.edu.ar)
_DOMINIOS_3=(empresa-2.com.ar mail.estudio3.com sede-norte.org.ar)
_INVALIDOS=("ana@" "@soporte.com" "luis@intranet" "x@y.c" "marta@@empresa.com")
_IPS=(10.0.0.5 10.0.0.17 10.0.1.9 192.168.1.20 192.168.1.33 172.16.0.4 10.20.30.40 8.8.8.8)

plan() {
    case $NIVEL in
        0) TAREAS=(emails) ;;
        1) TAREAS=(emails ips) ;;
        2) TAREAS=(ips metodo) ;;
        *) TAREAS=(emails ips metodo) ;;
    esac

    # ── contactos.txt: emails válidos (alguno siempre con dominio de varias partes) e inválidos
    local -a doms=("${_DOMINIOS[@]}") usrs=("${_USUARIOS[@]}") toks=() inval=()
    (( NIVEL >= 3 )) && doms+=("${_DOMINIOS_3[@]}")
    barajar doms; barajar usrs
    local ug ub up
    elegir "${_USR_GUION[@]}"; ug=$E; elegir "${_USR_BAJO[@]}"; ub=$E; elegir "${_USR_PUNTO[@]}"; up=$E
    usrs=("$ug" "$ub" "$up" "${usrs[@]}")
    local nv i; rnd_entre 4 6; nv=$R
    for (( i = 0; i < nv; i++ )); do toks+=("${usrs[i]}@${doms[i % ${#doms[@]}]}"); done
    toks[0]="${usrs[0]}@mail.empresa.com.ar"          # el que necesita el grupo repetido
    if (( NIVEL >= 3 )); then
        toks[1]="${usrs[1]}@${_DOMINIOS_3[0]}"     # la primera parte con guion y número
        toks[2]="${usrs[2]}@${_DOMINIOS_3[1]}"     # un número en una parte del medio
        toks[3]="${usrs[3]}@mail.${_DOMINIOS_3[2]}"     # un guion en una parte del medio (no en la primera)
    fi
    if (( NIVEL >= 1 )); then inval=("${_INVALIDOS[@]}"); barajar inval; toks+=("${inval[@]:0:3}"); fi
    # nivel 3+: terminaciones con números (no son emails: la última parte lleva solo letras)
    (( NIVEL >= 3 )) && toks+=("soporte@servidor.123" "pagos@banco.c0m")
    barajar toks
    local -a una=("Escribile a %s por el presupuesto." "Firma: %s (área de sistemas)" "Nota: el viejo era %s, ya no se usa."
                  "Pedidos a %s." "Responder a: %s")
    local -a dos=("Contacto: %s o %s, de 9 a 17." "Reenviado por %s; copia a %s.")
    CONTACTOS=""; EMAILS=""
    local k=0 linea t
    while (( k < ${#toks[@]} )); do
        rnd 4; (( R == 0 )) && CONTACTOS+="Sin correo: preguntar en recepción."$'\n'
        if (( ${#toks[@]} - k >= 2 )) && { rnd 3; (( R == 0 )); }; then
            elegir "${dos[@]}"; printf -v linea "$E" "${toks[k]}" "${toks[k + 1]}"
            for t in "${toks[k]}" "${toks[k + 1]}"; do _es_email "$t" && EMAILS+="$t"$'\n'; done
            k=$(( k + 2 ))
        else
            elegir "${una[@]}"; printf -v linea "$E" "${toks[k]}"
            _es_email "${toks[k]}" && EMAILS+="${toks[k]}"$'\n'
            k=$(( k + 1 ))
        fi
        CONTACTOS+="$linea"$'\n'
    done

    # ── acceso.log: IPs (a veces dos por línea) entre números con puntos que no son IPs
    elegir "GET DELETE" "POST PUT" "GET POST"; read -r M1 M2 <<< "$E"
    local otro; for otro in GET POST PUT DELETE; do [ "$otro" != "$M1" ] && [ "$otro" != "$M2" ] && break; done
    local -a pedidos=("$M1 /api/usuarios" "$M2 /api/pedidos/12" "$otro /api/stock" "$M1 /docs/api/" "$M2 /apiv2/estado"
                      "GET /home" "POST /login")
    local -a agentes=("Mozilla/5.0" "curl/7.81.0" "app-movil v2.4.1" "Mozilla/5.0")
    local n; rnd_entre 8 11; n=$R
    local -a L=()
    for (( i = 0; i < n; i++ )); do
        local ped ag ip ip2=""
        if (( i < ${#pedidos[@]} )); then ped=${pedidos[i]}; else elegir "${pedidos[@]}"; ped=$E; fi
        (( i == 2 )) && ped="$ped?total=1.500.000"
        elegir "${_IPS[@]}"; ip=$E
        if (( i == 1 )); then ag="curl/7.81.0"
        elif (( i == 3 )); then elegir "${_IPS[@]}"; ip2=$E; ag="monitor (reenviado-por $ip2)"
        else elegir "${agentes[@]}"; ag=$E
        fi
        rnd_entre 120 9800
        L+=("$ip - - [09/Dec/2026:1$(( i % 10 )):$(printf %02d $(( i * 7 % 60 ))):00 -0300] \"$ped HTTP/1.1\" 200 $R \"$ag\"")
    done
    barajar L
    LOG=""; IPS=""; API=""
    local l
    for l in "${L[@]}"; do
        LOG+="$l"$'\n'
        IPS+="${l%% *}"$'\n'
        [[ $l =~ reenviado-por\ ([0-9.]+) ]] && IPS+="${BASH_REMATCH[1]}"$'\n'
        [[ $l == *"\"$M1 /api/"* || $l == *"\"$M2 /api/"* ]] && API+="$l"$'\n'
    done
    MUTANTE_APLICA=1
    VARIANTE="tareas: ${TAREAS[*]} · $(printf '%s' "$EMAILS" | grep -c .) emails válidos · métodos $M1|$M2 · $n líneas de log"
}

# _es_email X → ¿es válido según la consigna? (lo usa plan; sin azar)
_es_email() { [[ $1 =~ ^[A-Za-z0-9._-]+@([A-Za-z0-9-]+\.)+[A-Za-z]{2,}$ ]]; }

generar() {
    printf '%s' "$CONTACTOS" > contactos.txt
    printf '%s' "$LOG" > acceso.log
    return 0
}

consigna() {
    echo "En la sala: contactos.txt (texto con direcciones de email adentro) y acceso.log (un pedido web por"
    echo "línea: IP, fecha, \"MÉTODO RUTA\", código, bytes y \"agente\"). No los modifiques."
    echo
    local t k=1
    for t in "${TAREAS[@]}"; do
        case $t in
            emails) echo "$k. Guardá en emails.txt cada email VÁLIDO de contactos.txt, uno por línea y en el orden"
                    echo "   en que aparecen."
                    echo "   Válido: usuario@dominio. El usuario lleva letras, números, punto, guion o guion bajo. El dominio"
                    echo "   tiene dos o más partes separadas por puntos (empresa.com, mail.empresa.com.ar); cada parte lleva"
                    echo "   letras, números o guiones, y la última (la terminación) tiene 2 o más letras." ;;
            ips)    echo "$k. Guardá en ips.txt cada dirección IP (cuatro números de 1 a 3 cifras separados por puntos) que"
                    echo "   aparece en acceso.log, una por línea y en orden. Si una línea tiene dos, van las dos." ;;
            metodo) echo "$k. Guardá en api.txt las líneas enteras de acceso.log cuyo pedido es $M1 o $M2 a una ruta que"
                    echo "   empieza con /api/ (en el mismo orden)." ;;
        esac
        k=$(( k + 1 ))
    done
}

verificar() {
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            emails) inciso "emails.txt"; check_contenido "emails.txt tiene los emails válidos, en orden" emails.txt "$EMAILS" ;;
            ips)    inciso "ips.txt"; check_contenido "ips.txt tiene las IPs, en orden" ips.txt "$IPS" ;;
            metodo) inciso "api.txt"; check_contenido "api.txt tiene los pedidos $M1/$M2 a /api/" api.txt "$API" ;;
        esac
    done
    inciso "originales"
    check_eq "contactos.txt y acceso.log siguen intactos" si \
        "$([ "$(cat contactos.txt; printf x)" = "${CONTACTOS}x" ] && [ "$(cat acceso.log; printf x)" = "${LOG}x" ] && echo si || echo no)"
}

# los errores típicos con los emails; la semilla elige cuál prueba el mutante
_emails_mal() {
    local m=$(( SEMILLA % 3 ))
    (( NIVEL >= 3 && SEMILLA % 2 == 0 )) && m=3
    case $m in
        0) grep -oE '[A-Za-z0-9._-]+@[A-Za-z0-9-]+\.[A-Za-z]{2,}' contactos.txt ;;          # sin el grupo
        1) grep -oE '[A-Za-z0-9.-_]+@([A-Za-z0-9-]+\.)+[A-Za-z]{2,}' contactos.txt ;;       # el guion en el medio
        2) grep -oE '[A-Za-z0-9.-]+@([A-Za-z0-9-]+\.)+[A-Za-z]{2,}' contactos.txt ;;        # sin el guion bajo
        3) grep -oE '[A-Za-z0-9._-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9]{2,})+' contactos.txt ;;     # el punto adelante y la misma regla para la terminación
    esac
}

_resolver_impl() {
    local roto=$1 t
    for t in "${TAREAS[@]}"; do
        case $t in
            emails) if [ "$roto" = emails ]; then _emails_mal > emails.txt
                    else grep -oE '[A-Za-z0-9._-]+@([A-Za-z0-9-]+\.)+[A-Za-z]{2,}' contactos.txt > emails.txt; fi ;;
            ips)    if [ "$roto" = ips ]; then grep -oE '[0-9]+(\.[0-9]+)+' acceso.log > ips.txt
                    else grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' acceso.log > ips.txt; fi ;;
            metodo) if [ "$roto" = metodo ]; then grep -E "$M1|$M2" acceso.log > api.txt
                    else grep -E "\"($M1|$M2) /api/" acceso.log > api.txt; fi ;;
        esac
    done
    return 0
}
resolver() { _resolver_impl ""; }
mutante() { _resolver_impl "${TAREAS[0]}"; }

pista1() {
    echo "Un grupo ( ) junta varias piezas para que un cuantificador (+, {3}) las repita JUNTAS."
    tiene emails && echo "En mail.empresa.com.ar, ¿qué pedazo se repite? ¿Cuántas veces puede aparecer?"
    tiene ips && echo "En 192.168.1.20, ¿qué pedazo aparece exactamente tres veces, y qué queda al final? ¿Por qué 7.81.0 no es una IP?"
    tiene metodo && echo "¿Cómo se dice \"esto O aquello\" en una regex extendida? ¿Y cómo te asegurás de que sea el MÉTODO y no otra parte de la línea?"
    tiene emails && echo "Antes de guardar, mirá lo que sale: ¿están enteros los dominios largos? ¿Se coló alguno inválido?"
    tiene emails && (( NIVEL >= 3 )) && echo "¿La terminación (com, ar) tiene la misma regla que las partes del medio? Si el punto va pegado a la parte de ANTES, la última queda sola y le podés poner su propia regla."
    return 0
}

pista2() {
    echo "Dónde leer, en 'man grep':"
    echo "  /-o   /-E"
    echo "  y en la sección REGULAR EXPRESSIONS:  /Repetition   /Alternation"
    return 0
}

pista3() {
    echo "Del manual (man grep):"
    echo
    man_opcion grep -o 4
    man_opcion grep -E 3
    man_extracto grep '^ *Repetition' '^ *Concatenation' 14
    echo
    man_extracto grep '^ *Alternation' '^ *Precedence' 6
    echo
    echo "  Y un grupo: ( ) agrupa, y el cuantificador que va después afecta al grupo entero: (ab)+ → ab, abab."
    return 0
}

solucion() {
    echo "Una solución (hay otras):"
    echo
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            emails) echo "  grep -oE '[A-Za-z0-9._-]+@([A-Za-z0-9-]+\\.)+[A-Za-z]{2,}' contactos.txt > emails.txt"
                    echo "      # ([A-Za-z0-9-]+\\.)+  = \"una parte y un punto\", una o más veces; después, la terminación" ;;
            ips)    echo "  grep -oE '([0-9]{1,3}\\.){3}[0-9]{1,3}' acceso.log > ips.txt"
                    echo "      # ([0-9]{1,3}\\.){3} = \"número y punto\" tres veces exactas; el cuarto número va solo" ;;
            metodo) echo "  grep -E '\"($M1|$M2) /api/' acceso.log > api.txt"
                    echo "      # la comilla de adelante ancla al pedido; (a|b) elige el método; /api/ con la barra final" ;;
        esac
    done
    echo
    echo "La trampa: sin el grupo, el + o el {3} repiten solo lo último ([A-Za-z] o el punto), y con -o el"
    echo "dominio sale cortado (mail.empresa.com en vez de mail.empresa.com.ar) o entran números que no son IPs."
}

despues() {
    cat <<EOF
- ( ) agrupa: el cuantificador que sigue se aplica al grupo entero. (ab)+ es ab, abab, ababab.
- Un patrón repetido "pieza + separador" se escribe (pieza\.)+ o (pieza\.){3}, y el último pedazo va aparte.
  En un email: ([A-Za-z0-9-]+\.)+ son las partes del medio (letras, números, guion) y [A-Za-z]{2,} la
  terminación, con su propia regla. Con el punto adelante, (\.parte)+, la terminación queda con la regla
  de las demás: entran servidor.123 y banco.c0m, y si te olvidás el guion, mail.sede-norte se corta.
- (a|b) es "a o b" solo adentro del grupo; sin paréntesis, GET|DELETE /api/ es "GET" o "DELETE /api/".
- -o imprime cada coincidencia en su línea: dos IPs en una línea son dos líneas de salida.
- El guion adentro de [ ] va al final (o al principio): [A-Za-z0-9._-]. En el medio arma un rango: [0-9-_] da
  "Invalid range end", y [.-_] no avisa pero va del punto al guion bajo: incluye @ y deja afuera el guion.
- Anclá a la estructura (la comilla antes del método, la barra después de /api) para no levantar señuelos.
Para explorar: man grep → /-w (palabra entera) y /-c; y en REGULAR EXPRESSIONS → /Back-references.
Variante: $VARIANTE
EOF
}

preguntas() {
    cat <<'EOF'
¿Qué diferencia hay entre [A-Za-z]+(\.[A-Za-z]{2,})+ y [A-Za-z]+\.[A-Za-z]{2,}+?
¿Por qué ([0-9]{1,3}\.){3}[0-9]{1,3} no encuentra 7.81.0 ni 1.500.000?
¿Qué levanta 'grep -E "GET|DELETE /api/"' y por qué no es lo mismo que '"(GET|DELETE) /api/'?
¿Por qué hace falta -o para sacar los emails, y qué pasa con dos emails en la misma línea?
¿Por qué [A-Za-z0-9.-_] corta ventas-2@empresa.com en 2@empresa.com, y cómo se arregla?
EOF
}
