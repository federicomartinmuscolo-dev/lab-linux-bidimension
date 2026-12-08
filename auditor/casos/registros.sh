# Encargo del Despacho: registros de acceso de un estudio contable (ISO 27001: 8.15, 8.16, 5.15–5.18,
# 5.25, 6.5, 8.2, 8.5). El servidor srv-contable tiene dos semanas de /var/log/auth.log (con rotación y
# gzip) y la planilla de bajas de RR. HH. Spoiler: este archivo contiene las fallas y las respuestas.

CASO_ID=registros
CASO_TITULO="Registros de un estudio contable: ¿quién entró, cuándo y desde dónde?"
CASO_CLIENTE="Estudio Contable Arrayán & Asociados (ficticio)"
CASO_CONTROLES="8.15 registro · 8.16 monitoreo · 5.15–5.18 accesos · 5.25 eventos · 6.5 bajas · 8.2 privilegios · 8.5 autenticación"
CASO_MINUTOS=75
# lo que usa: zcat -f, grep, cut -c, awk ($7 $9 substr), sort, uniq -c, cat
CASO_REQUIERE="grep sort uniq cut awk-cuentas"
CASO_PROMPT='auditor@srv-contable:\w\$ '

R_NADA="ninguno|ninguna|nadie|no|nada|0|-|no hay"
NDIAS=14

plan() {
    elegir 10 20; UMBRAL=$E
    rnd 100000; SAL=$R
    USUARIOS=(mgomez lfernandez rsosa pdiaz caguirre jmolina vbenitez nquiroga)
    IP_DE=(); local i; for i in "${!USUARIOS[@]}"; do IP_DE[i]="10.20.0.$(( 110 + i * 7 ))"; done
    RUIDO=(45.155.205.233 103.145.13.208 91.240.118.172 194.26.29.115 141.98.11.189 80.94.95.116 179.43.175.106 92.118.39.162)
    local -a ext=(185.220.101.143 162.243.135.211 37.221.113.246 156.96.151.132)
    barajar ext; IP_FB=${ext[0]}; IP_IN=${ext[1]}
    B1=ealvarez; B2=nquiroga
    fecha() { date -d "$FECHA_AUD -$1 day" +%F; }
    dow() { date -d "$FECHA_AUD -$1 day" +%u; }

    # días hábiles del período (k = días antes de la fecha de corte), sin el primero ni el último
    local -a habiles=(); for (( i = 2; i < NDIAS; i++ )); do (( $(dow "$i") <= 5 )) && habiles+=("$i"); done
    barajar habiles
    K_HUECO=${habiles[0]}; K_IN=${habiles[1]}; K_ROOT=${habiles[2]}; K_COMP=${habiles[3]}
    K_NOCHE1=${habiles[4]}; K_NOCHE2=${habiles[5]}
    rnd_entre 2 "$(( NDIAS - 1 ))"; K_FB=$R; (( K_FB == K_HUECO )) && K_FB=$(( K_HUECO == 2 ? 3 : K_HUECO - 1 ))
    rnd_entre 7 10; K_BAJA=$R
    rnd_entre 150 300; N_FB=$R
    rnd_entre 40 80; N_IN=$R
    rnd_entre 1 3; N_ROOT=$R
    local -a cand=(mgomez lfernandez rsosa pdiaz caguirre jmolina vbenitez)
    barajar cand
    U_NOCHE=${cand[0]}; U_COMP=${cand[1]}; U_ATACADO=${cand[2]}

    local -a pool=(fuerza_bruta ingreso fuera_horario compartida baja_activa root_directo hueco_log)
    rnd_entre 3 5
    tomar pool "$R" FALLAS
    tiene_falla() { [[ " ${FALLAS[*]} " == *" $1 "* ]]; }
    D_HUECO=$(fecha "$K_HUECO"); D_BAJA=$(fecha "$K_BAJA"); D_DESDE=$(fecha "$NDIAS"); D_HASTA=$(fecha 1)
    VARIANTE="umbral $UMBRAL · fallas: ${FALLAS[*]}"

    local sobre=0; tiene_falla fuerza_bruta && sobre=$(( sobre + 1 )); tiene_falla ingreso && sobre=$(( sobre + 1 ))
    PRUEBA_RESP[1]="$UMBRAL"
    if tiene_falla hueco_log; then PRUEBA_RESP[2]="$D_HUECO"; else PRUEBA_RESP[2]=$R_NADA; fi
    PRUEBA_RESP[3]="$sobre"; [ "$sobre" = 0 ] && PRUEBA_RESP[3]="0|ninguna|ninguno"
    if tiene_falla ingreso; then PRUEBA_RESP[4]="$IP_IN"; else PRUEBA_RESP[4]=$R_NADA; fi
    if tiene_falla fuera_horario; then PRUEBA_RESP[5]="$U_NOCHE"; else PRUEBA_RESP[5]=$R_NADA; fi
    if tiene_falla compartida; then PRUEBA_RESP[6]="$U_COMP"; else PRUEBA_RESP[6]=$R_NADA; fi
    if tiene_falla baja_activa; then PRUEBA_RESP[7]="$B2"; else PRUEBA_RESP[7]=$R_NADA; fi
    if tiene_falla root_directo; then PRUEBA_RESP[8]="$N_ROOT"; else PRUEBA_RESP[8]=$R_NADA; fi

    # PRUEBA_CALC: la respuesta, calculada en el servidor por otro camino (solo para pruebas/auditor.sh)
    local Z="zcat -f /var/log/auth.log*"
    PRUEBA_CALC[1]="sed -n 's/.*falla \([0-9]*\) veces.*/\1/p' /srv/politicas/accesos.txt"
    PRUEBA_CALC[2]="for k in \$(seq 1 $NDIAS); do d=\$(date -d '$FECHA_AUD -'\$k' day' +%F); $Z | grep -q \"^\$d\" || echo \$d; done"
    PRUEBA_CALC[3]="$Z | grep 'Failed password' | awk '{print substr(\$1,1,10), \$(NF-3)}' | sort | uniq -c | awk '\$1 >= $UMBRAL {print \$3}' | sort -u | wc -l"
    PRUEBA_CALC[4]="$Z | grep Accepted | grep -v ' from 10\.20\.' | awk '{print \$9}' | sort -u"
    PRUEBA_CALC[5]="$Z | grep Accepted | awk '{h = substr(\$1,12,2) + 0; if (h < 8 || h >= 20) print \$7}' | sort -u"
    PRUEBA_CALC[6]="$Z | grep Accepted | awk '{print substr(\$1,1,10), \$7, \$9}' | sort -u | awk '{print \$1, \$2}' | uniq -c | awk '\$1 >= 3 {print \$3}' | sort -u"
    PRUEBA_CALC[7]="tail -n +2 /srv/rrhh/bajas.csv | while IFS=, read -r l u n f; do $Z | grep \"Accepted .* for \$u \" | cut -c1-10 | awk -v d=\"\$f\" -v u=\"\$u\" '\$1 > d {print u; exit}'; done"
    PRUEBA_CALC[8]="$Z | grep -c 'Accepted .* for root '"

    PRUEBA_SOL[7]="cat /srv/rrhh/bajas.csv
zcat -f /var/log/auth.log* | grep 'Accepted .* for $B2 '"
    PRUEBA_TXT[2]="La política pide registros sin interrupciones. Los de acceso van del $D_DESDE al $D_HASTA,
repartidos en /var/log/auth.log y sus rotaciones (algunas comprimidas). ¿Qué día no tiene NINGUNA
línea? (AAAA-MM-DD, o: ninguno.)"
}

fallas() {
    local f
    for f in "${FALLAS[@]}"; do
        case $f in
            fuerza_bruta)  printf '%s\t%s\t%s\t%s\t%s\n' "$IP_FB" "8.16 5.25" medio 3 "fuerza bruta desde $IP_FB ($N_FB fallos el $(fecha "$K_FB")), sin bloqueo ni investigación" ;;
            ingreso)       printf '%s\t%s\t%s\t%s\t%s\n' "$IP_IN" "5.25 5.26 8.16 8.5" alto 4 "$IP_IN falló $N_IN veces y después ENTRÓ como $U_ATACADO el $(fecha "$K_IN"): cuenta comprometida" ;;
            fuera_horario) printf '%s\t%s\t%s\t%s\t%s\n' "$U_NOCHE" "8.16 5.15" medio 5 "$U_NOCHE entró de madrugada el $(fecha "$K_NOCHE1") y el $(fecha "$K_NOCHE2")" ;;
            compartida)    printf '%s\t%s\t%s\t%s\t%s\n' "$U_COMP" "5.16 5.17 8.5" medio 6 "la cuenta $U_COMP entró desde 3 IP distintas el $(fecha "$K_COMP"): cuenta compartida" ;;
            baja_activa)   printf '%s\t%s\t%s\t%s\t%s\n' "$B2" "5.18 6.5" alto 7 "$B2 fue dado de baja el $D_BAJA y siguió entrando" ;;
            root_directo)  printf '%s\t%s\t%s\t%s\t%s\n' "root" "8.2 8.5" alto 8 "se entró directo como root $N_ROOT veces el $(fecha "$K_ROOT")" ;;
            hueco_log)     printf '%s\t%s\t%s\t%s\t%s\n' "$D_HUECO" "8.15" medio 2 "el $D_HUECO no hay ningún registro de acceso" ;;
        esac
    done
}

# ── el escenario ────────────────────────────────────────────────────────────
# _h A B C → un número "al azar" pero fijo para esos datos (el azar de verdad va solo en plan)
_h() { echo $(( ( ($1 * 7919 + $2 * 104729 + ${3:-0} * 1299709 + SAL) % 1000003 ) * 48271 % 2147483647 )); }
# _l HORA:MIN:SEG CLAVE MENSAJE → una línea de auth.log con el formato de rsyslog en Ubuntu
_l() {
    local h; h=$(_h "$2" "${#3}" 7)
    printf '%sT%s.%06d-03:00 srv-contable sshd[%d]: %s\n' "$DIA" "$1" "$(( h % 1000000 ))" "$(( 1200 + h % 60000 ))" "$3"
}
_hora() { printf '%02d:%02d:%02d' "$1" "$2" "$3"; }
_puerto() { echo $(( 32768 + $(_h "$1" "$2" 3) % 28000 )); }

_dia() {   # K → las líneas de ese día (sin ordenar)
    local k=$1 i u ip n hh mm ss j s
    DIA=$(fecha "$k")
    local habil=0; (( $(dow "$k") <= 5 )) && habil=1
    # el ruido de internet: tres IP por día, una o dos veces cada una, con usuarios que no existen
    local -a falsos=(admin test oracle ubuntu git postgres user)
    for j in 0 1 2; do
        ip=${RUIDO[(k * 3 + j) % 8]}
        for (( s = 0; s < 1 + (k + j) % 2; s++ )); do
            n=$(_h "$k" "$j" "$s")
            _l "$(_hora $(( n % 24 )) $(( n / 24 % 60 )) $(( n / 1440 % 60 )))" "$n" "Failed password for invalid user ${falsos[n % 7]} from $ip port $(_puerto "$k" "$n") ssh2"
        done
    done
    # el personal, en horario y desde su PC
    if (( habil )); then
        for i in "${!USUARIOS[@]}"; do
            u=${USUARIOS[i]}; ip=${IP_DE[i]}
            [ "$u" = "$B2" ] && [[ "$DIA" > "$D_BAJA" || "$DIA" == "$D_BAJA" ]] && { tiene_falla baja_activa && (( k % 2 == 0 )) || continue; }
            n=$(_h "$k" "$i" 11)
            hh=$(( 8 + n % 3 )); mm=$(( 5 + n / 3 % 50 )); ss=$(( n / 150 % 60 ))
            if (( n % 6 == 0 )); then _l "$(_hora "$hh" "$mm" "$ss")" "$n" "Failed password for $u from $ip port $(_puerto "$k" "$i") ssh2"; mm=$(( mm + 1 )); fi
            _l "$(_hora "$hh" "$mm" $(( (ss + 9) % 60 )))" "$n" "Accepted password for $u from $ip port $(_puerto "$k" "$i") ssh2"
            if (( n % 3 == 0 )); then
                hh=$(( 14 + n % 5 )); mm=$(( n / 7 % 59 ))
                _l "$(_hora "$hh" "$mm" "$ss")" "$(( n + 1 ))" "Accepted password for $u from $ip port $(_puerto "$k" "$(( i + 50 ))") ssh2"
            fi
        done
    fi
    # las fallas de esta partida
    if tiene_falla fuerza_bruta && (( k == K_FB )); then
        local -a prob=(root admin mgomez test support backup contador)
        for (( j = 0; j < N_FB; j++ )); do
            n=$(_h "$k" "$j" 21); u=${prob[j % 7]}
            local inv=""; [[ " ${USUARIOS[*]} root " == *" $u "* ]] || inv="invalid user "
            _l "$(_hora $(( 1 + j * 2 / N_FB )) $(( j * 120 / N_FB % 60 )) $(( n % 60 )))" "$n" "Failed password for $inv$u from $IP_FB port $(_puerto "$k" "$j") ssh2"
        done
    fi
    if tiene_falla ingreso && (( k == K_IN )); then
        for (( j = 0; j < N_IN; j++ )); do
            n=$(_h "$k" "$j" 31)
            _l "$(_hora 13 $(( j * 59 / N_IN )) $(( n % 60 )))" "$n" "Failed password for $U_ATACADO from $IP_IN port $(_puerto "$k" "$j") ssh2"
        done
        _l "$(_hora 14 02 17)" 99 "Accepted password for $U_ATACADO from $IP_IN port $(_puerto "$k" 999) ssh2"
    fi
    if tiene_falla fuera_horario && { (( k == K_NOCHE1 )) || (( k == K_NOCHE2 )); }; then
        for i in "${!USUARIOS[@]}"; do [ "${USUARIOS[i]}" = "$U_NOCHE" ] && ip=${IP_DE[i]}; done
        _l "$(_hora $(( 2 + k % 2 )) $(( 10 + k % 40 )) 44)" "$k" "Accepted password for $U_NOCHE from $ip port $(_puerto "$k" 77) ssh2"
    fi
    if tiene_falla compartida && (( k == K_COMP )); then
        _l "$(_hora 11 21 5)" 1 "Accepted password for $U_COMP from 10.20.0.201 port $(_puerto "$k" 81) ssh2"
        _l "$(_hora 16 48 33)" 2 "Accepted password for $U_COMP from 10.20.0.214 port $(_puerto "$k" 82) ssh2"
    fi
    if tiene_falla root_directo && (( k == K_ROOT )); then
        for (( j = 0; j < N_ROOT; j++ )); do
            _l "$(_hora $(( 10 + j * 2 )) $(( 7 + j * 13 )) 51)" "$j" "Accepted publickey for root from ${IP_DE[3]} port $(_puerto "$k" "$(( 90 + j ))") ssh2: ED25519 SHA256:q3Vb0Xk$(( 1000 + SAL % 9000 ))"
        done
    fi
}

armar() {
    local k f
    mkdir -p var/log srv/politicas srv/rrhh
    _politica > srv/politicas/accesos.txt
    {
        echo "legajo,usuario,nombre,fecha_baja"
        echo "112,$B1,E. Álvarez,$(fecha $(( NDIAS + 26 )))"
        echo "131,$B2,N. Quiroga,$D_BAJA"
    } > srv/rrhh/bajas.csv
    local -a archivo=()
    for (( k = NDIAS; k >= 1; k-- )); do
        if (( k <= 4 )); then f=auth.log; elif (( k <= 8 )); then f=auth.log.1; elif (( k <= 12 )); then f=auth.log.2; else f=auth.log.3; fi
        tiene_falla hueco_log && (( k == K_HUECO )) && continue
        _dia "$k" | sort >> "var/log/$f"
    done
    gzip -9 var/log/auth.log.2 var/log/auth.log.3
    touch -d "$(fecha 1) 23:59" var/log/auth.log
    touch -d "$(fecha 5) 00:00" var/log/auth.log.1
    touch -d "$(fecha 9) 00:00" var/log/auth.log.2.gz
    touch -d "$(fecha 13) 00:00" var/log/auth.log.3.gz
}

ajustes() {
    # el servidor quedó "congelado" a la fecha de corte: sin rsyslog ni logrotate que toquen los registros
    echo "systemctl disable --now rsyslog.service rsyslog.socket logrotate.timer >/dev/null 2>&1 || true"
    echo "chown root:adm /var/log/auth.log*; chmod 640 /var/log/auth.log*"
    echo "usermod -aG adm auditor"
    echo "chmod -R go-w /srv; chmod -R a+rX /srv"
}

_politica() {
    cat <<EOF
ESTUDIO CONTABLE ARRAYÁN & ASOCIADOS · Política de accesos (versión 2, aprobada por los socios)

1. Horario laboral: de lunes a viernes, de 08:00 a 20:00. Fuera de ese horario no se entra a los
   servidores (no hay autorizaciones vigentes).
2. Cada cuenta es personal e intransferible: se usa desde el puesto de su titular.
3. Cuando alguien deja el estudio, RR. HH. lo anota en /srv/rrhh/bajas.csv y su cuenta se
   deshabilita ESE MISMO DÍA.
4. Si una IP falla $UMBRAL veces o más en un mismo día, se bloquea y se investiga.
5. Nadie entra directo como root: se entra con la cuenta personal y se usa sudo.
6. Los registros de acceso (/var/log/auth.log y sus rotaciones) se conservan 90 días, sin
   interrupciones.
EOF
}

bienvenida() {
    cat <<'EOF'

  srv-contable · Estudio Contable Arrayán & Asociados (ficticio)
  Entraste como auditor (solo lectura, con el grupo adm para leer los registros).
  Tus papeles: ~/papeles/hallazgos.md · la política: /srv/politicas/ · para salir: exit

EOF
}

encargo() {
    cat <<EOF
CLIENTE      $CASO_CLIENTE: 9 personas, liquidaciones de sueldos e impuestos de
             unas 300 empresas. Sus registros prueban quién tocó qué: son evidencia.
CONTEXTO     Un cliente del estudio recibió un correo con datos que solo el estudio tenía. Los socios
             piden revisar los accesos de las últimas dos semanas, antes de llamar a un perito.
ALCANCE      Los accesos por SSH a srv-contable del $D_DESDE al $D_HASTA (/var/log/auth.log y sus
             rotaciones) y la planilla de bajas de RR. HH. Fecha de corte: $FECHA_AUD.
OBJETIVOS    1) ¿Los registros están completos? 2) ¿Hubo ataques, y alguno entró? 3) ¿Se cumplen las
             reglas de horario, cuentas personales, bajas y root?
CRITERIOS    La política de accesos (/srv/politicas/accesos.txt) · ISO/IEC 27001:2022, Anexo A: 8.15,
             8.16, 5.15–5.18, 5.25, 6.5, 8.2, 8.5.
ACCESO       Cuenta auditor (solo lectura, en el grupo adm): auditor conectar.
ENTREGABLE   Tus hallazgos en ~/papeles/hallazgos.md (adentro del servidor) y el informe final.
EOF
}

GUIA_TIT[1]="El registro como evidencia (8.15, 5.28)"
guia_1() {
    cat <<'EOF'
Un registro (log) es la memoria del sistema: quién entró, desde dónde, cuándo, y quién falló.
Para un auditor, y para un juez, vale como evidencia si está COMPLETO y no fue alterado.

Una línea de /var/log/auth.log en Ubuntu (rsyslog):

   2026-12-01T09:14:22.512341-03:00 srv-contable sshd[2314]: Accepted password
       for mgomez from 10.20.0.110 port 51234 ssh2     (es UNA línea: acá va partida para que entre)

   $1 fecha y hora · $2 el servidor · $3 el programa · $4 Accepted · $5 password · $6 for
   $7 la CUENTA · $8 from · $9 la IP · $10 port · $11 el puerto · $12 ssh2

   Accepted ...  entró         Failed password ...  falló la contraseña
   Failed password for invalid user admin ...   un usuario que no existe (los campos se corren)

LA ROTACIÓN. El sistema no deja crecer el log para siempre: lo rota.

   auth.log        lo más nuevo (se está escribiendo)
   auth.log.1      la rotación anterior, en texto
   auth.log.2.gz   las más viejas, comprimidas: cat no las lee, zcat sí

   zcat -f /var/log/auth.log*      todo junto: -f deja pasar tal cual lo que no está comprimido

Ojo con el orden: auth.log* sale como auth.log, auth.log.1, auth.log.2.gz… (de lo nuevo a lo
viejo), pero adentro de cada archivo las líneas van de lo viejo a lo nuevo.

LA COMPLETITUD. Un día sin una sola línea no es "un día tranquilo": siempre hay ruido de
internet (robots probando contraseñas). Un día vacío es un hueco: el servicio de registro paró,
o alguien borró. Las dos cosas son un hallazgo de 8.15.

   zcat -f /var/log/auth.log* | cut -c1-10 | uniq -c      cuántas líneas tiene cada día
       cut -c1-10 se queda con la fecha (lección de cut) · uniq -c cuenta las iguales SEGUIDAS
EOF
}

GUIA_TIT[2]="Ataques: fuerza bruta e ingreso (8.16, 5.25)"
guia_2() {
    cat <<'EOF'
FUERZA BRUTA: una IP que prueba contraseñas a ritmo de máquina. El ruido normal de internet es
de unas pocas por IP y por día; un ataque son decenas o cientos. La política fija el umbral.

El ranking de quién falló más, por día e IP (lección de uniq: el ranking):

   zcat -f /var/log/auth.log* | grep 'Failed password' \
       | awk '{print substr($1,1,10), $(NF-3)}' | sort | uniq -c | sort -rn | head

   $(NF-3): la IP es el cuarto campo contando desde el final (… from IP port N ssh2), así sirve
   aunque la línea diga "invalid user" y los campos del principio se corran.

LA PREGUNTA QUE IMPORTA: ¿alguna de esas IP ENTRÓ? Un ataque que no entró es un hallazgo de
monitoreo (nadie lo bloqueó, como pide la política). Uno que entró es un INCIDENTE (5.25):
esa cuenta está comprometida, y todo lo que hizo después es sospechoso.

   zcat -f /var/log/auth.log* | grep Accepted | grep -v ' from 10\.20\.'

   grep -v saca los ingresos desde la red de la oficina (10.20.x.x): lo que queda vino de afuera.
EOF
}

GUIA_TIT[3]="Las reglas de acceso: horario, cuentas, bajas y root"
guia_3() {
    cat <<'EOF'
Con los ingresos (Accepted) separados, cada regla de la política es una pregunta:

HORARIO (punto 1, control 8.16). La hora son los caracteres 12 y 13 del primer campo:

   zcat -f /var/log/auth.log* | grep Accepted | awk '{print substr($1,12,2), $7}' | sort | uniq -c

   Todo lo que no esté entre 08 y 19 es fuera de horario. (¿Y los sábados? Mirá el día también.)

CUENTAS PERSONALES (punto 2, 5.16): una persona, un puesto. La misma cuenta desde varias IP el
mismo día dice que la usa más de una persona:

   zcat -f /var/log/auth.log* | grep Accepted | awk '{print substr($1,1,10), $7, $9}' | sort -u \
       | awk '{print $1, $2}' | uniq -c | sort -rn | head
   sort -u deja una línea por día+cuenta+IP; después se cuentan las IP de cada día+cuenta.

BAJAS (punto 3, 5.18 y 6.5): cruzar dos fuentes. La planilla de RR. HH. dice quién se fue y
cuándo; el log dice quién entró. Si alguien entró DESPUÉS de su fecha de baja, la cuenta no se
deshabilitó. Es el hallazgo clásico de los incidentes con ex empleados.

   cat /srv/rrhh/bajas.csv
   zcat -f /var/log/auth.log* | grep 'Accepted .* for USUARIO '      (para cada cuenta de baja)
   Compará FECHAS: entrar antes de la baja es normal.

ROOT (punto 5, 8.2): con root no queda registrado QUIÉN fue. Entrar con la cuenta personal y usar
sudo deja el nombre.

   zcat -f /var/log/auth.log* | grep -c 'Accepted .* for root '
EOF
}

GUIA_TIT[4]="Riesgo, redacción y la cadena de custodia"
guia_4() {
    cat <<'EOF'
EL RIESGO en este encargo:

   alto    alguien de afuera o sin derecho ENTRÓ (cuenta comprometida, ex empleado, root directo)
   medio   la regla se rompió pero no hay acceso indebido probado (fuera de horario, cuenta
           compartida, un ataque que no entró, un hueco en los registros)
   bajo    un desvío formal

LA EVIDENCIA, pensando en un perito. Si esto termina en un juicio, el registro va a ser prueba.
Por eso: nombrá el ARCHIVO de donde salió (auth.log.2.gz), copiá la línea exacta (con su fecha y
hora), y no modifiques nada en el servidor. ISO 5.28 (recolección de evidencia) pide justamente
eso: identificar, recolectar y preservar.

UN HALLAZGO, BIEN ESCRITO:

   Control:   5.18
   Objeto:    la cuenta jrios
   Condición: la cuenta entró 3 veces después de su fecha de baja.
   Criterio:  Política de accesos, punto 3: la cuenta se deshabilita el mismo día de la baja.
   Evidencia: bajas.csv: "140,jrios,J. Ríos,2026-01-30" · auth.log.1:
              "2026-02-02T09:41:07… Accepted password for jrios from 10.20.0.180…"
   Riesgo:    alto: un ex empleado con acceso a datos de 300 empresas.
   Recomendación: deshabilitar la cuenta hoy, revisar qué hizo después del 30/01, y que RR. HH.
              avise a Sistemas con cada baja (y Sistemas confirme).

Un hallazgo por cosa: el Objeto nombra la IP, la cuenta o la fecha exacta.

Dónde leerlo:  man zcat → /-f · man awk → /substr · man uniq → /-c · man grep → /-v
               la norma: ISO/IEC 27002:2022, controles 8.15 y 8.16
EOF
}

PRUEBA_TXT[1]="Entrá al servidor (auditor conectar) y leé la política de accesos, en /srv/politicas.
¿Desde cuántos fallos en un mismo día hay que bloquear una IP? (Un número.)"
PRUEBA_AYUDA[1]="El criterio primero. La política es texto: leela entera."
PRUEBA_AYUDA2[1]="cat /srv/politicas/accesos.txt   · el punto 4."
PRUEBA_SOL[1]="cat /srv/politicas/accesos.txt"
PRUEBA_OK[1]="Anotado. Cada prueba compara contra un punto de esta política: en el Criterio de cada hallazgo
va 'Política de accesos, punto N'."

PRUEBA_TXT[2]="(se arma en plan)"
PRUEBA_AYUDA[2]="Juntá todos los registros (los comprimidos también) y contá cuántas líneas tiene cada día.
El día que no aparece en la lista es el hueco. (La guía, parte 1.)"
PRUEBA_AYUDA2[2]="zcat -f /var/log/auth.log* | cut -c1-10 | uniq -c   · recorré las fechas y buscá el salto."
PRUEBA_SOL[2]="zcat -f /var/log/auth.log* | cut -c1-10 | uniq -c"
PRUEBA_OK[2]="Un día sin registros es un hallazgo de 8.15 (punto 6 de la política). No sabés qué pasó ese
día, y eso es justamente el riesgo: si hubo un ataque, no quedó rastro. Riesgo medio."

PRUEBA_TXT[3]="¿Cuántas IP superaron el umbral de la política en algún día? (Un número; 0 si ninguna.)"
PRUEBA_AYUDA[3]="Un ranking de fallos por día e IP: grep para quedarte con los fallos, awk para sacar la fecha
y la IP, y sort | uniq -c | sort -rn para contar y ordenar. (La guía, parte 2.)"
PRUEBA_AYUDA2[3]="zcat -f /var/log/auth.log* | grep 'Failed password' | awk '{print substr(\$1,1,10), \$(NF-3)}' | sort | uniq -c | sort -rn | head"
PRUEBA_SOL[3]="zcat -f /var/log/auth.log* | grep 'Failed password' | awk '{print substr(\$1,1,10), \$(NF-3)}' | sort | uniq -c | sort -rn | head"
PRUEBA_OK[3]="El ruido de internet queda muy abajo del umbral; un ataque, muy arriba. Una IP sobre el umbral que
nadie bloqueó es un hallazgo de monitoreo (8.16, punto 4 de la política). La pregunta siguiente
es la grave: ¿entró?"

PRUEBA_TXT[4]="¿Alguna IP de afuera (que no sea de la oficina, 10.20.x.x) logró ENTRAR? (La IP, o: ninguna.)"
PRUEBA_AYUDA[4]="Quedate con los ingresos (Accepted) y sacá los de la red de la oficina con grep -v."
PRUEBA_AYUDA2[4]="zcat -f /var/log/auth.log* | grep Accepted | grep -v ' from 10\\.20\\.'"
PRUEBA_SOL[4]="zcat -f /var/log/auth.log* | grep Accepted | grep -v ' from 10\\.20\\.'"
PRUEBA_OK[4]="Una IP que falló decenas de veces y después entró es un INCIDENTE (5.25): esa contraseña la
adivinaron. Riesgo alto. En la recomendación: cambiar la contraseña, revisar qué hizo esa sesión,
y bloquear el acceso por contraseña desde internet."

PRUEBA_TXT[5]="¿Quién entró fuera del horario laboral? (La cuenta, o: nadie.)"
PRUEBA_AYUDA[5]="Separá la hora (caracteres 12 y 13 del primer campo) y la cuenta (\$7) de cada ingreso, y contá.
Lo que no esté entre 08 y 19, está fuera."
PRUEBA_AYUDA2[5]="zcat -f /var/log/auth.log* | grep Accepted | awk '{print substr(\$1,12,2), \$7}' | sort | uniq -c"
PRUEBA_SOL[5]="zcat -f /var/log/auth.log* | grep Accepted | awk '{print substr(\$1,12,2), \$7}' | sort | uniq -c"
PRUEBA_OK[5]="Entrar de madrugada no prueba nada malo por sí solo, pero rompe la regla y nadie lo vio: 8.16
(monitoreo), riesgo medio. En el informe se pide la explicación del titular, no se acusa."

PRUEBA_TXT[6]="¿Qué cuenta entró el mismo día desde 3 o más IP distintas? (La cuenta, o: ninguna.)"
PRUEBA_AYUDA[6]="Una línea por día+cuenta+IP (sort -u), y después contás cuántas hay por día+cuenta."
PRUEBA_AYUDA2[6]="zcat -f /var/log/auth.log* | grep Accepted | awk '{print substr(\$1,1,10), \$7, \$9}' | sort -u | awk '{print \$1, \$2}' | uniq -c | sort -rn | head -3"
PRUEBA_SOL[6]="zcat -f /var/log/auth.log* | grep Accepted | awk '{print substr(\$1,1,10), \$7, \$9}' | sort -u | awk '{print \$1, \$2}' | uniq -c | sort -rn | head -3"
PRUEBA_OK[6]="Una cuenta desde tres puestos el mismo día: la usan varias personas. Se pierde lo más valioso
del registro, saber QUIÉN fue. 5.16 (identidades), riesgo medio."

PRUEBA_TXT[7]="Cruzá la planilla de bajas de RR. HH. con los ingresos. ¿Alguien entró DESPUÉS de su fecha de
baja? (La cuenta, o: ninguno.)"
PRUEBA_AYUDA[7]="Primero mirá la planilla (/srv/rrhh). Después, para cada cuenta dada de baja, buscá sus
ingresos y compará las fechas con la de la baja. Entrar antes es normal."
PRUEBA_AYUDA2[7]="cat /srv/rrhh/bajas.csv   y   zcat -f /var/log/auth.log* | grep 'Accepted .* for CUENTA '"
PRUEBA_SOL[7]="(se arma en plan)"
PRUEBA_OK[7]="Un ex empleado que sigue entrando es de los hallazgos más graves y más comunes: 5.18 (derechos
de acceso) y 6.5 (responsabilidades al terminar la relación). Riesgo alto. Y para el caso que
originó la auditoría, es la primera hipótesis."

PRUEBA_TXT[8]="¿Cuántas veces se entró directo como root? (Un número; 0 si ninguna.)"
PRUEBA_AYUDA[8]="grep tiene una opción que cuenta en vez de mostrar. La línea dice 'Accepted … for root'."
PRUEBA_AYUDA2[8]="zcat -f /var/log/auth.log* | grep -c 'Accepted .* for root '"
PRUEBA_SOL[8]="zcat -f /var/log/auth.log* | grep -c 'Accepted .* for root '"
PRUEBA_OK[8]="Entrar como root borra el QUIÉN: el registro dice root, no la persona. 8.2 (accesos
privilegiados), riesgo alto, más en un caso donde hay que reconstruir quién hizo qué."

PRUEBA_TXT[9]="Pasá en limpio: en ~/papeles/hallazgos.md, un hallazgo por cada falla que encontraste en las
pruebas 2 a 8 (el Objeto con la IP, la cuenta o la fecha exacta). Después: auditor check."
PRUEBA_TIPO[9]=papeles
PRUEBA_AYUDA[9]="Un bloque ## H por falla, con los siete campos. La evidencia: el comando, el archivo y la línea."
PRUEBA_AYUDA2[9]="El check te dice qué falta y de qué prueba. Corregí con nano ~/papeles/hallazgos.md."
PRUEBA_SOL[9]="nano ~/papeles/hallazgos.md"

cierre() {
    cat <<'EOF'
  1. ¿Por qué un día sin ninguna línea en el registro es un hallazgo, y no "un día tranquilo"?
  2. ¿Qué diferencia hay, para el riesgo y para el informe, entre una fuerza bruta y una fuerza bruta que entró?
  3. ¿Por qué entrar directo como root y usar cuentas compartidas son problemas del MISMO tipo?
  4. Si esto termina en manos de un perito, ¿qué tiene que tener tu evidencia?
EOF
}
