# Ejercicio del Gimnasio: las condiciones de awk: un texto exacto en UNA columna ("…" y ==), números
# con la trampa del texto (la cabecera y N/A), && y !=, una regex sobre un campo (~) y -v para traer
# un valor de afuera. De la lección awk-filtros (41), donde le costó separar la condición de la
# acción ({ print $4 > umbral }) y olvidó -F, al sumar -v. Pedido el 2026-12-26.
# Spoiler: contiene la solución.

ATOMO_ID="awk-condiciones"
ATOMO_TITULO="awk 2/3: filtrar con condiciones"
ATOMO_ACTO="gim"
ATOMO_COMANDOS="awk"
ATOMO_TIEMPO_BASE=420

_FUERA=(203.0.113.8 198.51.100.7 45.13.22.9 185.220.101.4)
_DENTRO=(10.0.0.5 10.0.3.17 10.20.1.9)
_CASI=(110.20.3.4 100.64.0.7 192.168.10.5)      # parecen 10.*, y no

plan() {
    case $NIVEL in
        0) TAREAS=(texto numero) ;;
        1) TAREAS=(dos numero) ;;
        2) TAREAS=(regex umbral) ;;
        *) TAREAS=(raro umbral dos) ;;
    esac
    NA=$(( NIVEL >= 1 ? 1 : 0 ))
    rnd_entre 3 8; U=$(( R * 1000 )); rnd_entre 11 19; LIM=$(( R * 1000 ))

    # cada fila: origen|puerto|accion|bytes|detalle. Las fijas son las trampas; después, relleno al azar
    local -a f=() todos=("${_FUERA[@]}" "${_DENTRO[@]}" "${_CASI[@]}")
    local b1 b2 b3; rnd_entre 21000 90000; b1=$R; rnd_entre 21000 90000; b2=$R; rnd_entre 200 990; b3=$R
    elegir "${_FUERA[@]}"; f+=("$E|22|bloqueado|$b3|intento repetido")
    elegir "${_FUERA[@]}"; f+=("$E|22|bloqueado|0|clave incorrecta")
    elegir "${_FUERA[@]}"; f+=("$E|2222|bloqueado|$b1|puerto alternativo")
    elegir "${_DENTRO[@]}"; f+=("$E|22|permitido|$U|administracion")
    elegir "${_CASI[@]}"; f+=("$E|443|permitido|$LIM|estaba bloqueado hasta ayer")
    f+=("${_CASI[0]}|80|permitido|900|web" "${_CASI[1]}|443|permitido|$b2|copia" "${_CASI[2]}|80|bloqueado|$(( LIM - 1 ))|web")
    elegir 4444 8443 6667; f+=("${_DENTRO[1]}|$E|permitido|$(( LIM + 1 ))|sin descripcion")
    elegir 8080 9001; f+=("${_DENTRO[2]}|$E|bloqueado|$(( U + 1 ))|prueba")
    (( NA )) && { elegir "${todos[@]}"; f+=("$E|443|permitido|N/A|sin medir"); elegir "${todos[@]}"; f+=("$E|22|bloqueado|N/A|cortada"); }
    local i n; rnd_entre 2 4; n=$R
    for (( i = 0; i < n; i++ )); do
        local o p a b; elegir "${todos[@]}"; o=$E; elegir 80 443; p=$E; elegir permitido permitido bloqueado; a=$E
        rnd_entre 100 40000; b=$R; f+=("$o|$p|$a|$b|web")
    done
    barajar f

    TRAF="hora,origen,puerto,accion,bytes,detalle"$'\n'
    TEXTO=""; NUMERO=""; DOS=""; REGEX=""; UMBRAL=""; RARO=""
    local h=0 hora linea fila
    for fila in "${f[@]}"; do
        IFS='|' read -r o p a b d <<< "$fila"
        rnd_entre 4 35; h=$(( h + R )); printf -v hora '%02d:%02d' $(( h / 60 )) $(( h % 60 ))
        linea="$hora,$o,$p,$a,$b,$d"; TRAF+="$linea"$'\n'
        [ "$a" = bloqueado ] && TEXTO+="$linea"$'\n'
        [ "$a" = bloqueado ] && [ "$p" = 22 ] && DOS+="$hora $o"$'\n'
        [[ $o == 10.* ]] && REGEX+="$linea"$'\n'
        [ "$a" = permitido ] && [ "$p" != 80 ] && [ "$p" != 443 ] && RARO+="$p $o"$'\n'
        [ "$b" = N/A ] && continue
        (( b > U )) && NUMERO+="$o $b"$'\n'
        (( b >= LIM )) && UMBRAL+="$hora $o"$'\n'
    done
    MUTANTE_APLICA=1
    VARIANTE="tareas: ${TAREAS[*]} · más de $U · al menos $LIM · ${#f[@]} conexiones$( (( NA )) && echo " · con N/A")"
}

generar() {
    printf '%s' "$TRAF" > trafico.csv
    tiene umbral && echo "$LIM" > limite.txt
    return 0
}

consigna() {
    echo "trafico.csv es el registro de un firewall, con cabecera: hora,origen,puerto,accion,bytes,detalle."
    (( NA )) && echo "Algunas conexiones no se midieron: en bytes dicen N/A, y eso no es una cantidad."
    echo
    local t k=1
    for t in "${TAREAS[@]}"; do
        case $t in
            texto)  echo "$k. Guardá en bloqueos.csv las líneas enteras cuya ACCIÓN es bloqueado (sin la cabecera). Ojo: la"
                    echo "   palabra puede aparecer también en otra columna." ;;
            numero) echo "$k. Guardá en grandes.txt las conexiones de MÁS de $U bytes, como: origen bytes" ;;
            dos)    echo "$k. Guardá en ssh.txt las conexiones bloqueadas al puerto 22, como: hora origen" ;;
            regex)  echo "$k. Guardá en internas.csv las líneas enteras cuyo ORIGEN es de la red interna: las direcciones que"
                    echo "   empiezan con 10. (10.0.0.5 sí; 110.20.3.4 y 100.64.0.7 no)." ;;
            umbral) echo "$k. limite.txt tiene un número. Guardá en alertas.txt las conexiones de AL MENOS esa cantidad de"
                    echo "   bytes, como: hora origen" ;;
            raro)   echo "$k. Guardá en raros.txt las conexiones PERMITIDAS a un puerto que no es ni el 80 ni el 443, como:"
                    echo "   puerto origen" ;;
        esac
        k=$(( k + 1 ))
    done
    echo
    echo "Todo en el orden del archivo. Los datos, separados por un espacio."
}

verificar() {
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            texto)  inciso "bloqueos.csv"; check_contenido "bloqueos.csv tiene las conexiones bloqueadas" bloqueos.csv "$TEXTO" ;;
            numero) inciso "grandes.txt"; check_contenido "grandes.txt tiene las de más de $U bytes" grandes.txt "$NUMERO" ;;
            dos)    inciso "ssh.txt"; check_contenido "ssh.txt tiene las bloqueadas al puerto 22" ssh.txt "$DOS" ;;
            regex)  inciso "internas.csv"; check_contenido "internas.csv tiene las que vienen de la red interna" internas.csv "$REGEX" ;;
            umbral) inciso "alertas.txt"; check_contenido "alertas.txt tiene las que llegan al límite" alertas.txt "$UMBRAL" ;;
            raro)   inciso "raros.txt"; check_contenido "raros.txt tiene las permitidas a puertos poco comunes" raros.txt "$RARO" ;;
        esac
    done
}

_resolver_impl() {
    local roto=$1 t
    for t in "${TAREAS[@]}"; do
        if [ "$t" = "$roto" ]; then
            case $t.$(( SEMILLA % 2 )) in      # los errores típicos; la semilla elige cuál
                texto.0)  grep bloqueado trafico.csv > bloqueos.csv ;;                                    # en cualquier columna
                texto.1)  awk -F, '$4 == bloqueado' trafico.csv > bloqueos.csv ;;                         # sin comillas: una variable vacía
                numero.*) awk -F, -v u="$U" '$5 > u { print $2, $5 }' trafico.csv > grandes.txt ;;        # se cuelan la cabecera y N/A
                dos.0)    awk -F, '$4 == "bloqueado" || $3 == 22 { print $1, $2 }' trafico.csv > ssh.txt ;;   # || en vez de &&
                dos.1)    grep bloqueado trafico.csv | grep 22 | cut -d, -f1,2 | tr , ' ' > ssh.txt ;;    # 22 en cualquier lado
                regex.0)  awk -F, '$2 ~ /10\./' trafico.csv > internas.csv ;;                             # sin ^
                regex.1)  awk -F, '$2 ~ /^10./' trafico.csv > internas.csv ;;                             # el punto sin escapar
                umbral.*) awk -F, -v u="$LIM" 'NR > 1 && $5+0 > u { print $1, $2 }' trafico.csv > alertas.txt ;;   # "al menos" es >=
                raro.0)   awk -F, '$4 == "permitido" && ($3 != 80 || $3 != 443) { print $3, $2 }' trafico.csv > raros.txt ;;  # siempre es verdad
                raro.1)   awk -F, 'NR > 1 && $3 != 80 && $3 != 443 { print $3, $2 }' trafico.csv > raros.txt ;;   # sin mirar la acción
            esac
            continue
        fi
        case $t in
            texto)  awk -F, '$4 == "bloqueado"' trafico.csv > bloqueos.csv ;;
            numero) awk -F, -v u="$U" 'NR > 1 && $5+0 > u { print $2, $5 }' trafico.csv > grandes.txt ;;
            dos)    awk -F, '$4 == "bloqueado" && $3 == 22 { print $1, $2 }' trafico.csv > ssh.txt ;;
            regex)  awk -F, '$2 ~ /^10\./' trafico.csv > internas.csv ;;
            umbral) awk -F, -v u="$(cat limite.txt)" 'NR > 1 && $5+0 >= u { print $1, $2 }' trafico.csv > alertas.txt ;;
            raro)   awk -F, '$4 == "permitido" && $3 != 80 && $3 != 443 { print $3, $2 }' trafico.csv > raros.txt ;;
        esac
    done
    return 0
}
resolver() { _resolver_impl ""; }
mutante() { _resolver_impl "${TAREAS[0]}"; }

pista1() {
    echo "Separá las dos partes antes de escribir: ¿QUÉ líneas? (eso va ANTES de las llaves) y ¿QUÉ imprimo de cada una?"
    echo "(eso va ADENTRO). Una comparación adentro de las llaves no filtra nada."
    { tiene texto || tiene dos || tiene raro; } && echo "¿Contra qué texto comparás la columna? ¿Cómo sabe awk que es un texto y no el nombre de una variable?"
    { tiene numero || tiene umbral; } && echo "Mirá la salida antes de guardarla: ¿se coló alguna línea que no tiene una cantidad? ¿Con qué la está comparando?"
    tiene dos && echo "¿Se tienen que cumplir las dos cosas, o alcanza con una?"
    tiene regex && echo "¿Cómo se dice 'empieza con'? Y en una regex, ¿qué significa un punto suelto?"
    tiene umbral && echo "¿'Al menos' incluye al número justo? ¿Cómo le pasás a awk un valor que está afuera del programa?"
    tiene raro && echo "'Ni 80 ni 443': probá en voz alta con el puerto 80. ¿Tu condición da falso para él?"
    return 0
}

pista2() {
    echo "Dónde leer, en 'man awk':"
    echo "  /-v var     pasar un valor desde afuera"
    echo "  /^ *Operators     < > <= >= != ==   ·   ~ y !~   ·   && y ||"
    echo "  y la parte 2 de la serie: aula empezar awk-filtros (la teoría 2 es la trampa de texto contra número)."
    return 0
}

pista3() {
    echo "Del manual (man awk):"
    echo
    man_opcion awk -v 5
    man_extracto awk '^ *~ !~ ' '^ *in ' 8
    echo
    echo "  La forma:  awk -F, 'CONDICIÓN { print \$_, \$_ }' trafico.csv"
    echo "  \$4 == \"texto\"   con comillas dobles · NR > 1 && \$5+0 > 100   forzar número · \$2 ~ /^abc/   empieza con"
    tiene umbral && echo "  -v u=\"\$(cat archivo)\"  mete en u lo que dice el archivo; adentro se usa u, sin \$ (y el -F, sigue haciendo falta)"
    return 0
}

solucion() {
    echo "Una solución (hay otras):"
    echo
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            texto)  echo "  awk -F, '\$4 == \"bloqueado\"' trafico.csv > bloqueos.csv"
                    echo "      # sin comillas, bloqueado sería una variable vacía; grep lo encontraría en cualquier columna" ;;
            numero) echo "  awk -F, 'NR > 1 && \$5+0 > $U { print \$2, \$5 }' trafico.csv > grandes.txt"
                    echo "      # \$5+0 obliga a comparar como número: sin eso, la cabecera$( (( NA )) && echo " y N/A") se cuela$( (( NA )) && echo n) como texto" ;;
            dos)    echo "  awk -F, '\$4 == \"bloqueado\" && \$3 == 22 { print \$1, \$2 }' trafico.csv > ssh.txt"
                    echo "      # && = las dos cosas; con || entran todas las bloqueadas y todas las del 22" ;;
            regex)  echo "  awk -F, '\$2 ~ /^10\\./' trafico.csv > internas.csv"
                    echo "      # ^ empieza con · \\. un punto de verdad: sin la barra, 100.64.0.7 también entra" ;;
            umbral) echo "  awk -F, -v u=\"\$(cat limite.txt)\" 'NR > 1 && \$5+0 >= u { print \$1, \$2 }' trafico.csv > alertas.txt"
                    echo "      # al menos = >= · la comparación va ANTES de las llaves: { print \$5 > u } escribe en un archivo" ;;
            raro)   echo "  awk -F, '\$4 == \"permitido\" && \$3 != 80 && \$3 != 443 { print \$3, \$2 }' trafico.csv > raros.txt"
                    echo "      # con || siempre es verdad: ningún puerto es 80 y 443 a la vez" ;;
        esac
    done
}

despues() {
    cat <<EOF
- La condición va ANTES de las llaves y elige las líneas; la acción va ADENTRO.
- Ojo: { print \$5 > u } no compara. Adentro de las llaves, print … > algo ESCRIBE en un archivo con ese
  nombre (si u vale 10000, aparece un archivo llamado 10000).
- Los textos, entre comillas dobles: \$4 == "bloqueado". Sin comillas es una variable, que está vacía.
- == compara, = asigna. En -v va uno solo: -v u=10000.
- Lo que no parece número se compara como texto: por eso se cuelan la cabecera y N/A. NR > 1 && \$5+0 > …
- 'ni A ni B' es  != A && != B.  Con || la condición es siempre verdadera.
- En un SOC: bloqueadas al 22 = intentos de entrar por SSH; permitidas a puertos raros (4444, 6667) = para mirar.
Para explorar: man awk → /!~ (NO coincide) y los rangos: NR >= 2 && NR <= 4.
Variante: $VARIANTE
EOF
}

preguntas() {
    cat <<'EOF'
¿Por qué $4 == bloqueado (sin comillas) no encuentra nada, y tampoco da error?
¿Qué hace { print $5 > umbral }? ¿Dónde tendría que ir la comparación?
¿Por qué ($3 != 80 || $3 != 443) deja pasar todos los puertos?
¿Por qué N/A pasa el filtro $5 > 5000, y qué cambia con $5+0?
EOF
}
