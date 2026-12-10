# Ejercicio del Gimnasio: cut y tr juntos: elegir campos, apretar espacios, borrar lo que sobra
# y pasar una lista con comas a un elemento por renglón. De las lecciones cut y tr.
# Pedido el 2026-12-10 ("sumar las nuevas aulas al gim"). Spoiler: contiene la solución.

ATOMO_ID="cortar-limpiar"
ATOMO_TITULO="cut y tr: elegir columnas y limpiar texto"
ATOMO_ACTO="gim"
ATOMO_COMANDOS="cut tr grep"
ATOMO_TIEMPO_BASE=420

_USUARIOS=(ana beto carla dani elena fabio gina hugo ines luis marta pedro)
_SERVICIOS=(sshd cron nginx rsyslogd mysqld smbd)
_IPS=(192.168.1.50 192.168.1.7 10.0.0.12 172.16.0.4 203.0.113.8 198.51.100.23)

plan() {
    case $NIVEL in
        0) TAREAS=(pares mayus) ;;
        1) TAREAS=(miembros servicios) ;;
        2) TAREAS=(telefonos nombres sinclave) ;;
        *) TAREAS=(miembros nombres telefonos dias) ;;
    esac
    local -a us; tomar _USUARIOS 8 us
    local i u sh

    # cuentas.txt: formato passwd
    CUENTAS=""; PARES=""; MAYUS=""; SINCLAVE=""
    for i in 0 1 2 3 4 5; do
        u=${us[i]}; elegir /bin/bash /bin/zsh /bin/sh /usr/sbin/nologin; sh=$E
        CUENTAS+="$u:x:$(( 1000 + i )):$(( 1000 + i )):$u de prueba:/home/$u:$sh"$'\n'
        PARES+="$u:$sh"$'\n'; MAYUS+="${u^^}"$'\n'
        SINCLAVE+="$u:$(( 1000 + i )):$(( 1000 + i )):$u de prueba:/home/$u:$sh"$'\n'
    done

    # grupos.txt: formato group; el grupo pedido, y otro que contiene su nombre
    local -a m=("${us[@]}"); barajar m
    elegir sudo adm docker; GRUPO=$E
    local nm; rnd_entre 3 5; nm=$R
    MIEMBROS=$(printf '%s\n' "${m[@]:0:nm}")$'\n'
    local lista; printf -v lista '%s,' "${m[@]:0:nm}"
    local -a gr=("$GRUPO:x:27:${lista%,}" "$GRUPO-viejo:x:127:${m[6]},${m[7]}" "contaduria:x:1100:${m[5]},${m[0]}"
                 "www-data:x:33:" "legales:x:1101:${m[6]}")
    barajar gr
    GRUPOS=$(printf '%s\n' "${gr[@]}")$'\n'

    # conexiones.txt: usuario, IP y servicio, con una cantidad variable de espacios (y alguna con uno solo)
    CONEXIONES=""; SERVICIOS=""
    local s1 s2 ip sv
    for i in 0 1 2 3 4 5; do
        elegir "${_IPS[@]}"; ip=$E; elegir "${_SERVICIOS[@]}"; sv=$E
        rnd_entre 1 7; (( i == 0 )) && R=1; (( i == 1 )) && R=5; printf -v s1 '%*s' "$R" ''
        rnd_entre 1 5; (( i == 0 )) && R=3; printf -v s2 '%*s' "$R" ''
        CONEXIONES+="${us[i]}$s1$ip$s2$sv"$'\n'
        SERVICIOS+="${us[i]} $sv"$'\n'
    done

    # ranking.txt: la salida guardada de un uniq -c, con sus espacios adelante
    RANKING=""; NOMBRES=""
    local c=0; rnd_entre 100 180; c=$R
    local l
    for i in 7 6 5 4 3; do
        printf -v l '%7d %s' "$c" "${us[i]}"
        RANKING+="$l"$'\n'; NOMBRES+="${us[i]}"$'\n'
        c=$(( c / 3 + 1 ))
    done

    # telefonos.txt: cada uno con su formato
    TELEFONOS=""; LIMPIOS=""
    local a b f
    for i in 0 1 2 3 4; do
        rnd_entre 4000 6999; a=$R; rnd_entre 1000 9999; b=$R
        case $i in
            0) f="(011) $a-$b"; LIMPIOS+="011$a$b"$'\n' ;;
            1) f="+54 9 341 $a $b"; LIMPIOS+="549341$a$b"$'\n' ;;
            2) f="$a.$b"; LIMPIOS+="$a$b"$'\n' ;;
            3) f="[351] $a/$b"; LIMPIOS+="351$a$b"$'\n' ;;
            4) f="$a-$b (guardia)"; LIMPIOS+="$a$b"$'\n' ;;
        esac
        TELEFONOS+="${us[i]}: $f"$'\n'
    done

    # registro.log: fecha y hora en una posición fija, sin un separador único
    REGISTRO=""; DIAS=""
    local dia=1 ev
    for i in 0 1 2 3 4 5 6; do
        rnd_entre 1 3; dia=$(( dia + R )); rnd_entre 10 23; a=$R; rnd_entre 10 59; b=$R
        elegir "ingreso de ${us[i]}" "respaldo terminado" "reinicio del servicio" "clave cambiada: ${us[i]}"; ev=$E
        printf -v l '2026-12-%02d' "$dia"
        DIAS+="$l"$'\n'; REGISTRO+="${l}T$a:$b:00 $ev"$'\n'
    done

    MUTANTE_APLICA=1
    VARIANTE="tareas: ${TAREAS[*]} · grupo $GRUPO con $nm miembros"
}

# qué archivos usa cada tarea (para crear y describir solo esos)
_usa() {
    case $1 in
        cuentas.txt)    tiene pares || tiene mayus || tiene sinclave ;;
        grupos.txt)     tiene miembros ;;
        conexiones.txt) tiene servicios ;;
        ranking.txt)    tiene nombres ;;
        telefonos.txt)  tiene telefonos ;;
        registro.log)   tiene dias ;;
    esac
}
_ARCHIVOS=(cuentas.txt grupos.txt conexiones.txt ranking.txt telefonos.txt registro.log)
_texto() {
    case $1 in
        cuentas.txt) printf '%s' "$CUENTAS" ;; grupos.txt) printf '%s' "$GRUPOS" ;; conexiones.txt) printf '%s' "$CONEXIONES" ;;
        ranking.txt) printf '%s' "$RANKING" ;; telefonos.txt) printf '%s' "$TELEFONOS" ;; registro.log) printf '%s' "$REGISTRO" ;;
    esac
}

generar() { local f; for f in "${_ARCHIVOS[@]}"; do _usa "$f" && _texto "$f" > "$f"; done; return 0; }

consigna() {
    echo "En la sala hay (no los modifiques):"
    _usa cuentas.txt    && echo "  cuentas.txt      formato /etc/passwd → usuario:x:UID:GID:nombre:home:shell"
    _usa grupos.txt     && echo "  grupos.txt       formato /etc/group  → grupo:x:GID:miembro,miembro,…"
    _usa conexiones.txt && echo "  conexiones.txt   usuario, IP y servicio, separados por una cantidad VARIABLE de espacios"
    _usa ranking.txt    && echo "  ranking.txt      un conteo que alguien guardó: cantidad y usuario"
    _usa telefonos.txt  && echo "  telefonos.txt    nombre y teléfono, cada uno escrito a su manera"
    _usa registro.log   && echo "  registro.log     eventos; cada línea empieza con la fecha y la hora"
    echo
    local t k=1
    for t in "${TAREAS[@]}"; do
        case $t in
            pares)     echo "$k. Guardá en shells.txt el usuario y la shell de cada cuenta (ejemplo: alumno:/bin/bash)." ;;
            mayus)     echo "$k. Guardá en mayus.txt los nombres de usuario de cuentas.txt (solo eso), en MAYÚSCULAS." ;;
            sinclave)  echo "$k. Guardá en sin-clave.txt las cuentas SIN el segundo campo (la x); los otros seis, igual." ;;
            miembros)  echo "$k. Guardá en miembros.txt los miembros del grupo $GRUPO, uno por renglón y en el orden del archivo." ;;
            servicios) echo "$k. Guardá en servicios.txt el usuario y el servicio de cada conexión, separados por UN espacio"
                       echo "   (ejemplo: alumno sshd)." ;;
            nombres)   echo "$k. Guardá en nombres.txt solo los usuarios de ranking.txt, sin la cantidad ni espacios." ;;
            telefonos) echo "$k. Guardá en limpios.txt los teléfonos de telefonos.txt: solo los dígitos, uno por línea"
                       echo "   (ejemplo: 01145551234)." ;;
            dias)      echo "$k. Guardá en dias.txt la fecha de cada evento de registro.log, sin la hora (ejemplo: 2026-12-04)." ;;
        esac
        k=$(( k + 1 ))
    done
}

verificar() {
    local t f
    for t in "${TAREAS[@]}"; do
        case $t in
            pares)     inciso "shells.txt"; check_contenido "shells.txt tiene usuario:shell" shells.txt "$PARES" ;;
            mayus)     inciso "mayus.txt"; check_contenido "mayus.txt tiene los usuarios en mayúsculas" mayus.txt "$MAYUS" ;;
            sinclave)  inciso "sin-clave.txt"; check_contenido "sin-clave.txt tiene los otros seis campos" sin-clave.txt "$SINCLAVE" ;;
            miembros)  inciso "miembros.txt"; check_contenido "miembros.txt tiene un miembro de $GRUPO por renglón" miembros.txt "$MIEMBROS" ;;
            servicios) inciso "servicios.txt"; check_contenido "servicios.txt tiene usuario y servicio" servicios.txt "$SERVICIOS" ;;
            nombres)   inciso "nombres.txt"; check_contenido "nombres.txt tiene solo los usuarios" nombres.txt "$NOMBRES" ;;
            telefonos) inciso "limpios.txt"; check_contenido "limpios.txt tiene solo los dígitos, un teléfono por línea" limpios.txt "$LIMPIOS" ;;
            dias)      inciso "dias.txt"; check_contenido "dias.txt tiene las fechas sin la hora" dias.txt "$DIAS" ;;
        esac
    done
    inciso "originales"
    local ok=si
    for f in "${_ARCHIVOS[@]}"; do
        _usa "$f" || continue
        [ "$(cat "$f" 2>/dev/null; printf x)" = "$(_texto "$f"; printf x)" ] || ok=no
    done
    check_eq "los archivos originales siguen intactos" si "$ok"
}

_resolver_impl() {
    local roto=$1 t
    for t in "${TAREAS[@]}"; do
        if [ "$t" = "$roto" ]; then
            case $t in      # el error típico de cada tarea
                pares)     cut -f1,7 cuentas.txt > shells.txt ;;                            # sin -d: la línea entera
                miembros)  grep "$GRUPO" grupos.txt | cut -d: -f4 | tr ',' '\n' > miembros.txt ;;   # sin anclar
                telefonos) tr -cd '0-9' < telefonos.txt > limpios.txt ;;                    # sin el salto de línea
            esac
            continue
        fi
        case $t in
            pares)     cut -d: -f1,7 cuentas.txt > shells.txt ;;
            mayus)     cut -d: -f1 cuentas.txt | tr 'a-z' 'A-Z' > mayus.txt ;;
            sinclave)  cut -d: -f2 --complement cuentas.txt > sin-clave.txt ;;
            miembros)  grep "^$GRUPO:" grupos.txt | cut -d: -f4 | tr ',' '\n' > miembros.txt ;;
            servicios) tr -s ' ' < conexiones.txt | cut -d' ' -f1,3 > servicios.txt ;;
            nombres)   tr -s ' ' < ranking.txt | cut -d' ' -f3 > nombres.txt ;;
            telefonos) tr -cd '0-9\n' < telefonos.txt > limpios.txt ;;
            dias)      cut -c1-10 registro.log > dias.txt ;;
        esac
    done
    return 0
}
resolver() { _resolver_impl ""; }
mutante() { _resolver_impl "${TAREAS[0]}"; }

pista1() {
    echo "Para cada archivo, preguntate: ¿qué carácter separa una columna de la otra? ¿Siempre hay UNO solo?"
    { tiene servicios || tiene nombres; } && echo "Dos separadores seguidos encierran un campo vacío. ¿Cómo dejás uno solo en cada lugar antes de cortar?"
    tiene nombres && echo "En ranking.txt la línea EMPIEZA con espacios. Después de apretarlos, ¿qué hay en el campo 1?"
    tiene miembros && echo "¿Cómo te quedás con la línea de ese grupo y no con la de otro que contiene su nombre? ¿Y cómo una coma pasa a ser un salto de línea?"
    tiene telefonos && echo "Hay muchos signos distintos para borrar. ¿No será más corto decir qué querés CONSERVAR? (Ojo con el fin de cada línea.)"
    tiene dias && echo "¿La fecha ocupa siempre los mismos caracteres?"
    tiene mayus && echo "El que traduce caracteres no acepta nombres de archivo: ¿por dónde le llega el texto?"
    return 0
}

pista2() {
    echo "Dónde leer:"
    echo "  man cut  →  /-d   /-f$(tiene dias && echo '   /-c')$(tiene sinclave && echo '   /--complement')"
    echo "  man tr   →  /-s   /-d   /-c   y la lista de secuencias (\\n es el salto de línea)"
    tiene miembros && echo "  man grep →  la sección Anchoring (^ = el principio de la línea)"
    return 0
}

pista3() {
    echo "Del manual:"
    echo
    echo "── man cut"; man_opcion cut -d 3; man_opcion cut -f 4
    tiene dias && man_opcion cut -c 3
    tiene sinclave && man_opcion cut --complement 3
    echo "── man tr"; man_opcion tr -s 4; man_opcion tr -d 3; man_opcion tr -c 3
    echo "  tr 'abc' 'xyz' cambia cada carácter de la primera lista por el que está en el mismo lugar de la segunda."
    return 0
}

solucion() {
    echo "Una solución (hay otras):"
    echo
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            pares)     echo "  cut -d: -f1,7 cuentas.txt > shells.txt" ;;
            mayus)     echo "  cut -d: -f1 cuentas.txt | tr 'a-z' 'A-Z' > mayus.txt" ;;
            sinclave)  echo "  cut -d: -f2 --complement cuentas.txt > sin-clave.txt          # o: cut -d: -f1,3-" ;;
            miembros)  echo "  grep '^$GRUPO:' grupos.txt | cut -d: -f4 | tr ',' '\\n' > miembros.txt" ;;
            servicios) echo "  tr -s ' ' < conexiones.txt | cut -d' ' -f1,3 > servicios.txt" ;;
            nombres)   echo "  tr -s ' ' < ranking.txt | cut -d' ' -f3 > nombres.txt"
                       echo "      # la línea empieza con un espacio: el campo 1 está vacío, el 2 es la cantidad" ;;
            telefonos) echo "  tr -cd '0-9\\n' < telefonos.txt > limpios.txt"
                       echo "      # -d borra, -c da vuelta la lista: borra todo MENOS dígitos y saltos de línea" ;;
            dias)      echo "  cut -c1-10 registro.log > dias.txt" ;;
        esac
    done
    echo
    echo "La trampa: cut corta en CADA separador y, si no hay ninguno, devuelve la línea entera. No da error en"
    echo "ninguno de los dos casos: mirá siempre la salida antes de guardarla."
}

despues() {
    cat <<EOF
- cut -d: -f1,7 elige campos · -f3- del 3 al final · --complement todos menos esos · -c1-10 posiciones fijas.
- Con espacios variables: primero tr -s ' ' y después cut. Si la línea EMPIEZA con espacios (uniq -c, ps),
  el campo 1 queda vacío y todo se corre un lugar.
- tr no acepta archivos: le entra el texto por < o por un pipe. Cambia caracteres, nunca palabras.
- tr ',' '\n' pasa una lista a un elemento por renglón: de ahí en más sirven sort, uniq, grep y wc -l.
- tr -cd '0-9\n' = quedate solo con esto. Sin el \n, todo el archivo termina en una sola línea.
- En auditoría: grep '^sudo:' /etc/group | cut -d: -f4 | tr ',' '\n' es la lista de quiénes administran.
Para explorar: man cut → /-s y /--output-delimiter; man tr → /:alnum: (las clases).
Variante: $VARIANTE
EOF
}

preguntas() {
    cat <<'EOF'
¿Por qué 'cut -d" " -f3' no alcanza cuando hay espacios repetidos?
¿Qué devuelve 'cut -f1 cuentas.txt', sin -d, y por qué no avisa?
¿Por qué tr necesita < o un pipe y cut no?
¿Qué pasa con 'tr -cd 0-9' si te olvidás del \n en la lista?
EOF
}
