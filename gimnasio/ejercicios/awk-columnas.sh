# Ejercicio del Gimnasio: awk por columnas: el separador (-F, · -F: · los espacios por defecto),
# saltear la cabecera, reordenar, $NF frente a NF, detectar líneas rotas y sumar una columna.
# De la lección awk (40). Pedido el 2026-12-26. Spoiler: contiene la solución.

ATOMO_ID="awk-columnas"
ATOMO_TITULO="awk 1/3: elegir y reordenar columnas"
ATOMO_ACTO="gim"
ATOMO_COMANDOS="awk"
ATOMO_TIEMPO_BASE=360

_IPS=(10.0.0.5 10.0.0.8 192.168.1.20 192.168.1.33 172.16.0.4 203.0.113.8 198.51.100.7)
_GENTE=(ana beto carla dario elena fede gina)
_SHELLS=(/bin/bash /bin/sh /usr/sbin/nologin /bin/bash)
_PROGS=(sshd nginx cron python3 postgres rsyslogd bash)

plan() {
    case $NIVEL in
        0) TAREAS=(columna procesos) ;;
        1) TAREAS=(cuentas total) ;;
        2) TAREAS=(ultimo rotas) ;;
        *) TAREAS=(cuentas ultimo rotas) ;;
    esac
    local i n l ip p pid b h=0 c

    # trafico.csv: hora,origen,puerto,accion,bytes (la usan columna y total)
    TRAF="hora,origen,puerto,accion,bytes"$'\n'; ORIG=""; TOTAL=0
    rnd_entre 7 10; n=$R
    for (( i = 0; i < n; i++ )); do
        rnd_entre 3 40; h=$(( h + R )); elegir "${_IPS[@]}"; ip=$E
        elegir 22 80 443 8080; p=$E; elegir permitido bloqueado; c=$E; rnd_entre 120 90000; b=$R
        printf -v l '%02d:%02d,%s,%s,%s,%s' $(( h / 60 )) $(( h % 60 )) "$ip" "$p" "$c" "$b"
        TRAF+="$l"$'\n'; ORIG+="$ip"$'\n'; TOTAL=$(( TOTAL + b ))
    done

    # procesos.txt: columnas alineadas con espacios (con espacios también al principio)
    local -a g; tomar _GENTE 5 g; local -a pr; tomar _PROGS 5 pr
    printf -v PROC '%7s  %-9s %5s  %s\n' PID USUARIO CPU PROGRAMA; PROC_OK=""
    for i in 0 1 2 3 4; do
        rnd_entre 300 40000; pid=$R; rnd 90; b=$R
        printf -v l '%7d  %-9s %5s  %s' "$pid" "${g[i]}" "$(( b / 10 )).$(( b % 10 ))" "${pr[i]}"
        PROC+="$l"$'\n'; PROC_OK+="${g[i]} ${pr[i]}"$'\n'
    done

    # usuarios.passwd: sin cabecera, separado por ":"
    PASS=""; PASS_OK=""
    for i in 0 1 2 3 4; do
        elegir "${_SHELLS[@]}"
        PASS+="${g[i]}:x:$(( 1001 + i )):$(( 1001 + i )):${g[i]^}:/home/${g[i]}:$E"$'\n'
        PASS_OK+="$E ${g[i]}"$'\n'
    done

    # pedidos.log: la cantidad de palabras cambia de línea en línea; el tamaño es siempre la última
    PED=""; PED_OK=""
    local -a medio=("GET /inicio 200" "GET /panel usuario ${g[0]} 200" "POST /api/alta 201" "GET /viejo redirigido a /nuevo 301"
                    "GET /secreto acceso denegado 403" "GET /inicio 200")
    barajar medio
    for i in 0 1 2 3 4 5; do
        elegir "${_IPS[@]}"; ip=$E; rnd_entre 90 60000; b=$R
        PED+="$ip ${medio[i]} $b"$'\n'; PED_OK+="$ip $b"$'\n'
    done

    # importado.csv: 4 campos; dos líneas rotas (una con 3 y otra con 5) y una con un campo VACÍO, que está bien
    local -a imp=() tipo=(bien bien bien vacio falta sobra bien)
    barajar tipo
    IMP="id,usuario,ip,fecha"$'\n'; IMP_OK=""
    for i in "${!tipo[@]}"; do
        elegir "${_IPS[@]}"; ip=$E; elegir "${_GENTE[@]}"; p=$E; printf -v c '2026-12-%02d' $(( i + 1 ))
        case ${tipo[i]} in
            bien)  l="$(( i + 1 )),$p,$ip,$c" ;;
            vacio) l="$(( i + 1 )),$p,,$c" ;;
            falta) l="$(( i + 1 )),$p,$ip" ;;
            sobra) l="$(( i + 1 )),$p,$ip,$c,$p" ;;
        esac
        IMP+="$l"$'\n'; case ${tipo[i]} in falta|sobra) IMP_OK+="$l"$'\n' ;; esac
    done

    MUTANTE_APLICA=1
    VARIANTE="tareas: ${TAREAS[*]} · $n conexiones · total $TOTAL"
}

generar() {
    { tiene columna || tiene total; } && printf '%s' "$TRAF" > trafico.csv
    tiene procesos && printf '%s' "$PROC" > procesos.txt
    tiene cuentas && printf '%s' "$PASS" > usuarios.passwd
    tiene ultimo && printf '%s' "$PED" > pedidos.log
    tiene rotas && printf '%s' "$IMP" > importado.csv
    return 0
}

consigna() {
    echo "Hoy, columnas. Antes de cada tarea mirá el archivo: ¿qué separa las columnas? ¿Tiene cabecera?"
    echo
    local t k=1
    for t in "${TAREAS[@]}"; do
        case $t in
            columna)  echo "$k. Guardá en origenes.txt la columna origen de trafico.csv, una por línea y en orden, sin la"
                      echo "   cabecera." ;;
            procesos) echo "$k. procesos.txt tiene columnas alineadas con espacios. Guardá en quien.txt el usuario y el"
                      echo "   programa de cada proceso (usuario programa, separados por un espacio), sin la cabecera." ;;
            cuentas)  echo "$k. usuarios.passwd tiene el formato de /etc/passwd (no tiene cabecera). Guardá en shells.txt, por"
                      echo "   cada cuenta, su shell y después su nombre: shell nombre. El shell es el último dato." ;;
            total)    echo "$k. Escribí en total.txt solo la suma de la columna bytes de trafico.csv." ;;
            ultimo)   echo "$k. En pedidos.log cada línea empieza con la IP y termina con el tamaño; en el medio hay una"
                      echo "   cantidad de palabras que cambia. Guardá en tamanos.txt la IP y el tamaño: ip tamaño." ;;
            rotas)    echo "$k. Cada línea de importado.csv tendría que tener 4 columnas. Guardá en rotas.txt, enteras y en"
                      echo "   orden, las que NO tienen 4. (Una columna vacía entre dos comas cuenta como columna.)" ;;
        esac
        k=$(( k + 1 ))
    done
}

verificar() {
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            columna)  inciso "origenes.txt"; check_contenido "origenes.txt tiene la columna origen, sin cabecera" origenes.txt "$ORIG" ;;
            procesos) inciso "quien.txt"; check_contenido "quien.txt tiene usuario y programa de cada proceso" quien.txt "$PROC_OK" ;;
            cuentas)  inciso "shells.txt"; check_contenido "shells.txt tiene el shell y el nombre de cada cuenta" shells.txt "$PASS_OK" ;;
            total)    inciso "total.txt"; check_numero "total.txt tiene la suma de los bytes" total.txt "$TOTAL" ;;
            ultimo)   inciso "tamanos.txt"; check_contenido "tamanos.txt tiene la IP y el tamaño de cada pedido" tamanos.txt "$PED_OK" ;;
            rotas)    inciso "rotas.txt"; check_contenido "rotas.txt tiene las líneas rotas, y nada más" rotas.txt "$IMP_OK" ;;
        esac
    done
}

_resolver_impl() {
    local roto=$1 t
    for t in "${TAREAS[@]}"; do
        if [ "$t" = "$roto" ]; then
            case $t.$(( SEMILLA % 2 )) in      # los errores típicos; la semilla elige cuál
                columna.0)  awk -F, '{ print $2 }' trafico.csv > origenes.txt ;;                 # con la cabecera
                columna.1)  awk 'NR > 1 { print $2 }' trafico.csv > origenes.txt ;;              # sin -F,
                procesos.*) awk 'NR > 1 { print $2 $4 }' procesos.txt > quien.txt ;;             # sin la coma: pegados
                cuentas.0)  awk -F: '{ print $1, $7 }' usuarios.passwd > shells.txt ;;           # al revés
                cuentas.1)  awk -F: 'NR > 1 { print $7, $1 }' usuarios.passwd > shells.txt ;;    # se comió la primera
                total.*)    awk -F, '{ s = $5 } END { print s }' trafico.csv > total.txt ;;      # = en vez de +=
                ultimo.0)   awk '{ print $1, NF }' pedidos.log > tamanos.txt ;;                  # NF en vez de $NF
                ultimo.1)   awk '{ print $1, $5 }' pedidos.log > tamanos.txt ;;                  # una posición fija
                rotas.0)    awk -F, 'NF < 4' importado.csv > rotas.txt ;;                        # se olvida de las que sobran
                rotas.1)    awk 'NF != 4' importado.csv > rotas.txt ;;                           # sin -F,
            esac
            continue
        fi
        case $t in
            columna)  awk -F, 'NR > 1 { print $2 }' trafico.csv > origenes.txt ;;
            procesos) awk 'NR > 1 { print $2, $4 }' procesos.txt > quien.txt ;;
            cuentas)  awk -F: '{ print $7, $1 }' usuarios.passwd > shells.txt ;;
            total)    awk -F, 'NR > 1 { s += $5 } END { print s }' trafico.csv > total.txt ;;
            ultimo)   awk '{ print $1, $NF }' pedidos.log > tamanos.txt ;;
            rotas)    awk -F, 'NF != 4' importado.csv > rotas.txt ;;
        esac
    done
    return 0
}
resolver() { _resolver_impl ""; }
mutante() { _resolver_impl "${TAREAS[0]}"; }

pista1() {
    echo "Todo programa tiene la misma forma: CONDICIÓN { ACCIÓN }. Contestá las dos por separado:"
    echo "¿en QUÉ líneas querés que pase algo? ¿Y QUÉ tiene que pasar en cada una?"
    { tiene columna || tiene total || tiene rotas; } && echo "¿Qué carácter separa las columnas? Si no se lo decís, corta por espacios."
    tiene procesos && echo "Con varios espacios seguidos, ¿hace falta decirle el separador, o ya lo resuelve solo?"
    tiene cuentas && echo "Contá los campos de una línea: ¿qué número tiene el shell? ¿En qué orden tenés que escribirlos?"
    tiene total && echo "Para sumar hay dos momentos: algo que pasa en CADA línea, y algo que pasa una sola vez al FINAL."
    tiene ultimo && echo "Si la cantidad de palabras cambia, un número fijo no sirve. ¿Cómo se nombra 'el último campo', sea cual sea?"
    tiene rotas && echo "¿Qué variable dice CUÁNTOS campos tiene la línea? Una condición sin acción imprime la línea entera."
    return 0
}

pista2() {
    echo "Dónde leer, en 'man awk':"
    echo "  /-F fs           el separador"
    echo "  /^ *NF  y  /^ *NR     cuántos campos tiene la línea, y qué número de línea es"
    echo "  /BEGIN and END   lo que corre una sola vez, al principio y al final"
    echo "  y la parte 1 de la serie: aula empezar awk (el machete está en la teoría 3)."
    return 0
}

pista3() {
    echo "Del manual (man awk):"
    echo
    man_opcion awk -F 4
    man_extracto awk '^ {7}NF {2,}' '^ {7}[A-Z]{2,} ' 3
    man_extracto awk '^ {7}NR {2,}' '^ {7}[A-Z]{2,} ' 3
    echo
    echo "  La forma:  awk -F_ 'CONDICIÓN { print \$_, \$_ }' archivo > salida"
    echo "  NR > 1  todas menos la cabecera · \$NF  el último campo · NF  cuántos hay"
    tiene total && echo "  Acumular:  { s += \$_ } END { print s }"
    return 0
}

solucion() {
    echo "Una solución (hay otras):"
    echo
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            columna)  echo "  awk -F, 'NR > 1 { print \$2 }' trafico.csv > origenes.txt"
                      echo "      # NR > 1: en qué líneas · { print \$2 }: qué hacer en cada una" ;;
            procesos) echo "  awk 'NR > 1 { print \$2, \$4 }' procesos.txt > quien.txt"
                      echo "      # sin -F corta por rachas de espacios; la coma del print pone el espacio" ;;
            cuentas)  echo "  awk -F: '{ print \$7, \$1 }' usuarios.passwd > shells.txt       (o \$NF en vez de \$7)"
                      echo "      # no hay cabecera: con NR > 1 perdés la primera cuenta" ;;
            total)    echo "  awk -F, 'NR > 1 { s += \$5 } END { print s }' trafico.csv > total.txt"
                      echo "      # en cada línea suma; END corre una vez, al final, y muestra el resultado" ;;
            ultimo)   echo "  awk '{ print \$1, \$NF }' pedidos.log > tamanos.txt"
                      echo "      # NF es CUÁNTOS campos hay (un número); \$NF es el CONTENIDO del último" ;;
            rotas)    echo "  awk -F, 'NF != 4' importado.csv > rotas.txt"
                      echo "      # una condición sola imprime la línea entera; NF < 4 se pierde las que tienen de más" ;;
        esac
    done
}

despues() {
    cat <<EOF
- awk 'CONDICIÓN { ACCIÓN }': la condición elige las líneas, la acción dice qué hacer. Si falta la
  condición, corre en todas; si falta la acción, imprime la línea entera.
- El separador va SIEMPRE que no sean espacios: -F, para CSV, -F: para passwd. Es el olvido más común.
- print \$2, \$4 pone un espacio; print \$2 \$4 los pega.
- NF es un número (cuántos); \$NF es el contenido del último. NR es el número de línea.
- s += \$5 en cada línea, y END { print s } al final.
- En un SOC: ps, ss y casi todos los logs son columnas con espacios: awk sin -F los corta bien, cut no.
Para explorar: man awk → /OFS (lo que pone la coma del print: -v OFS=,) y \$(NF-1), el anteúltimo.
Variante: $VARIANTE
EOF
}

preguntas() {
    cat <<'EOF'
¿Qué pasa si te olvidás de -F, en un CSV y pedís $2?
¿Qué diferencia hay entre print NF y print $NF?
¿Por qué END { print s } y no { print s }? ¿Qué verías con la segunda?
¿Por qué awk 'NF != 4' imprime líneas si no tiene ninguna acción?
EOF
}
