# Lección del Aula · scripts de bash II: for, while, case, funciones y set -euo pipefail
# (desbloquea "bucles"). Versión 2. Como en la lección de scripts, el Aula corre tus scripts con
# varios casos y mira la salida y el código de salida.
LECCION_ID=bucles
LECCION_VERSION=2
LECCION_TITULO="Scripts de bash II: for, while read, case, funciones y set -euo pipefail"
LECCION_ATOMO=bucles
LECCION_MINUTOS=55
LECCION_COMANDOS="bash for while read case"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="Repetir: for"
teoria_1() {
    cat <<'EOF'
for repite un bloque una vez por cada palabra de una lista:

   for nombre in ana bruno carla; do
       echo "hola, $nombre"
   done

   La lista puede ser:
      ana bruno carla        palabras escritas
      "$@"                   los argumentos del script, cada uno entero (¡con comillas!)
      *.txt                  los archivos que coinciden (lección de comodines)
      $(seq 1 5) · {1..5}    números (seq o llaves)
      $(cat lista.txt)       ⚠ las PALABRAS de un archivo, no sus líneas (parte 2)

   El patrón de siempre para procesar archivos:

   for f in fotos/*.jpeg; do
       [ -e "$f" ] || continue           si no había ninguno, *.jpeg queda literal: saltear
       mv "$f" "${f%.jpeg}.jpg"          ${f%.jpeg}: el nombre sin la extensión
   done

   ${f%.jpeg}  saca '.jpeg' del FINAL       ${f#fotos/}  saca 'fotos/' del PRINCIPIO
   ${f%.*}     sin la última extensión      ${f##*/}     solo el nombre (como basename)

   El for 'de C', para contar:
   for (( i = 1; i <= 5; i++ )); do echo "$i"; done

   break sale del bucle; continue pasa a la siguiente vuelta.

   ⚠ for f in $(ls) parte los nombres con espacios en pedazos. Usá el comodín (*), que
     respeta cada nombre entero.

Demo 1: for con argumentos, con un comodín y con números.
EOF
}

TEORIA_TIT[2]="Repetir mientras: while, y leer un archivo línea por línea"
teoria_2() {
    cat <<'EOF'
while repite MIENTRAS un comando salga bien (código 0); until, mientras salga mal:

   n=3
   while [ "$n" -gt 0 ]; do
       echo "$n"
       n=$(( n - 1 ))
   done

El uso más importante: leer un archivo LÍNEA POR LÍNEA.

   while IFS= read -r linea; do
       echo "leí: $linea"
   done < archivo.txt

   read -r linea     lee una línea (-r: no interpretar las barras \)
   IFS=              no recortar los espacios del principio y del final
   done < archivo    el archivo entra por la entrada del while (lección de redirecciones)

   Y partirla en campos, todo de una:

   while IFS=: read -r usuario _ uid _ _ home shell; do
       [ "$shell" = /bin/bash ] && echo "$usuario"
   done < /etc/passwd
      IFS=:   el separador es ':'      _   un campo que no te interesa (una variable 'basura')
      la última variable se queda con el resto de la línea

   ⚠ comando | while read …  funciona, pero el while corre en una shell HIJA (es parte del
     pipe): las variables que cambies adentro no existen después del done. Si necesitás un
     contador afuera, usá done < archivo, o done < <(comando).

Demo 2: while read con IFS=:, y la trampa del pipe con un contador.
EOF
}

TEORIA_TIT[3]="Elegir entre casos (case) y ordenar el código (funciones)"
teoria_3() {
    cat <<'EOF'
case compara un valor con varios PATRONES (comodines, no regex):

   case "$1" in
       start)        echo "arrancando" ;;
       stop|halt)    echo "parando" ;;          | separa alternativas
       *.txt)        echo "es un texto" ;;
       *)            echo "uso: $0 start|stop" >&2; exit 2 ;;     * es 'cualquier otro'
   esac

   Cada caso termina con ;; . Es lo que usan los scripts de servicios clásicos.

Las FUNCIONES (lección de entorno) ordenan un script: cada tarea con su nombre.

   es_numero() {
       [[ $1 =~ ^-?[0-9]+$ ]]            el código de la función es el del último comando
   }
   saludar() {
       local nombre=$1                   local: la variable vive solo adentro de la función
       echo "hola, $nombre"
       return 0                          return: el código de salida de la FUNCIÓN (exit
   }                                     terminaría todo el script)

   if es_numero "$x"; then …             una función se usa como cualquier comando
   saludar Ana

   Adentro de una función, $1 $2 $# son SUS argumentos (no los del script).

Demo 3: case con alternativas y comodines, y una función que devuelve verdadero o falso.
EOF
}

TEORIA_TIT[4]="Scripts robustos: set -euo pipefail, here-docs y trap"
teoria_4() {
    cat <<'EOF'
Por defecto, bash SIGUE aunque un comando falle. En un script de respaldo, eso es peligroso:

   cd /no-existe                 falla…
   rm -rf *                      …y borra todo en la carpeta en la que ESTABAS

Las tres opciones que se ponen al principio de casi todo script serio:

   set -e            terminar apenas un comando falle (salvo en if, &&, ||)
   set -u            error si usás una variable que no existe (atrapa los errores de tipeo:
                     rm -rf "$DIR_TEMPORAL/" con la variable mal escrita sería rm -rf /)
   set -o pipefail   un pipe falla si falla CUALQUIERA de sus partes (no solo la última)

   #!/bin/bash
   set -euo pipefail

Here-docs: escribir un bloque de texto (un archivo de configuración, un mensaje) sin un
echo por línea:

   cat > config.ini <<EOF
   [servidor]
   nombre=$1
   puerto=${2:-8080}
   EOF
      las variables SE EXPANDEN; con <<'EOF' (entre comillas), quedan literales

trap: hacer algo al salir, pase lo que pase (limpiar temporales):

   tmp=$(mktemp -d)
   trap 'rm -rf "$tmp"' EXIT          al terminar (bien, mal o con Ctrl+C), se borra

Para encontrar errores antes de que pasen: bash -n script.sh (solo revisa la sintaxis),
bash -x script.sh (muestra cada línea al correr) y shellcheck (si lo instalás: señala
comillas que faltan y trampas clásicas).

Demo 4: el mismo script con y sin set -euo pipefail.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ for f in $(ls)   y los nombres con espacios se parten
    → for f in *   (y "$f" adentro)

  ✘ for linea in $(cat archivo)   y recorre PALABRAS, no líneas
    → while IFS= read -r linea; do …; done < archivo

  ✘ un contador adentro de  cmd | while read …  vale 0 después del done
    El while corrió en un hijo (es parte del pipe).   → done < <(cmd)

  ✘ case "$1" in start) … ;;   sin el *) del final   y con un error de tipeo no hace nada
    → siempre un *) con el uso y exit 2

  ✘ exit adentro de una función   y se cierra todo el script
    → return, para salir de la función

  ✘ un script de limpieza sigue después de un cd que falló
    → set -e, o cd "$d" || exit 1

  ✘ set -u   y 'unbound variable' con $1 cuando no hay argumentos
    → "${1:-}" (vacío si no está) o revisá $# antes

Machete:

  for x in a b c; do …; done · for f in *.txt · for (( i=1; i<=n; i++ )) · break · continue
  while CMD; do …; done · until CMD · while IFS= read -r l; do …; done < archivo
  while IFS=: read -r a b resto; do …; done < archivo · done < <(comando)
  case "$x" in pat1|pat2) …;; *.txt) …;; *) …;; esac
  f() { local v=$1; …; return N; } · ${f%.ext} ${f#pref} ${f##*/} ${f%.*}
  set -euo pipefail · trap 'CMD' EXIT · cat > archivo <<EOF … EOF · bash -n / -x

Dónde leerlo:

  man bash  →  /^ +for name   /^ +while list   /^ +case word   (en Compound Commands)
               /^FUNCTIONS   /^ +Here Documents   /^ +Parameter Expansion
  help for · help while · help read · help case · help set · help trap

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    mkdir -p fotos
    for f in playa montaña "cumple de ana" ciudad; do echo "foto $f" > "fotos/$f.jpeg"; done
    echo "no es foto" > fotos/notas.txt
    cat > usuarios.txt <<'EOF'
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
ana:x:1000:1000:Ana:/home/ana:/bin/bash
bruno:x:1001:1001:Bruno:/home/bruno:/bin/zsh
carla:x:1002:1002:Carla:/home/carla:/bin/bash
www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin
EOF
    cat > fragil.sh <<'EOF'
#!/bin/bash
# un script frágil: si el cd falla, igual sigue
cd /carpeta/que/no/existe
echo "este paso no tendría que correr" > paso-peligroso.txt
EOF
    chmod +x fragil.sh
}

_c() { local s=$1; shift; local o r; o=$(bash "$s" "$@" 2>/dev/null); r=$?; printf '%s|%s' "$o" "$r"; }

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="for con argumentos, con un comodín y con números"
DEMO_UNO[1]=1
DEMO_CMD[1]='set -- uno "dos tres" cuatro
for a in "$@"; do echo "arg: [$a]"; done
for f in fotos/*.jpeg; do echo "archivo: $f → ${f%.jpeg}.jpg"; done
for (( i = 3; i >= 1; i-- )); do printf "%s " "$i"; done; echo'
DEMO_TXT[1]="\"\$@\" respetó que 'dos tres' era un solo argumento. El comodín trajo cada archivo entero (también
'cumple de ana.jpeg', con espacios), y \${f%.jpeg} sacó la extensión del final. El for de C
cuenta hacia atrás."

DEMO_TIT[2]="por dentro: while read con IFS=:, y la trampa del pipe"
DEMO_UNO[2]=1
DEMO_CMD[2]='while IFS=: read -r u _ uid _ _ _ shell; do echo "$u ($uid) usa $shell"; done < usuarios.txt
n=0; cat usuarios.txt | while read -r l; do n=$((n+1)); done; echo "con pipe, n quedó en: $n"
n=0; while read -r l; do n=$((n+1)); done < usuarios.txt; echo "con done < archivo, n quedó en: $n"'
DEMO_TXT[2]="IFS=: partió cada línea en sus campos, y _ se tragó los que no interesaban. Con cat | while, el
contador quedó en 0: el while corrió en un hijo, y su n murió con él. Con done < archivo, el
while corre en tu shell: n vale 6."

DEMO_TIT[3]="case con alternativas y comodines, y una función verdadero/falso"
DEMO_UNO[3]=1
DEMO_CMD[3]='tipo() { case "$1" in *.jpeg|*.jpg) echo foto ;; *.txt) echo texto ;; *) echo otra ;; esac; }
for f in a.jpg b.txt c.mp3; do echo "$f: $(tipo "$f")"; done
es_numero() { [[ $1 =~ ^-?[0-9]+$ ]]; }
for x in 42 -7 hola; do es_numero "$x" && echo "$x: número" || echo "$x: no"; done'
DEMO_TXT[3]="case usa COMODINES (*.jpg), no regex, y | separa alternativas. es_numero no imprime nada: su
'respuesta' es su código de salida (el del [[ ]]), por eso se usa con && y ||, o con if."

DEMO_TIT[4]="el mismo script, con y sin set -euo pipefail"
DEMO_UNO[4]=1
DEMO_CMD[4]='printf "cd /no-existe 2>/dev/null\necho \"sigo, en: \$(pwd)\"\n" > sin.sh
printf "set -euo pipefail\ncd /no-existe 2>/dev/null\necho \"sigo, en: \$(pwd)\"\n" > con.sh
bash sin.sh; echo "código: $?"
bash con.sh; echo "código: $?"
bash -c "set -u; echo \$NO_EXISTE" 2>&1 | head -1'
DEMO_TXT[4]="Sin set -e, el script siguió después del cd fallido (y en la carpeta equivocada). Con set -e,
se cortó ahí, con un código de error. set -u convierte una variable inexistente en un error
en vez de un texto vacío."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TXT[1]="Creá lista.sh: que imprima cada argumento que recibe en su propia línea, con un guion
adelante (- ARG). Un argumento con espacios va entero en una línea."
PASO_AYUDA[1]="for sobre \"\$@\", con comillas."
PASO_AYUDA2[1]="for a in \"\$@\"; do echo \"- \$a\"; done. \"\$@\" son todos los argumentos, cada uno entero; sin
comillas (\$@ o \$*), 'Ana María' se partiría en dos vueltas."
PASO_SOL[1]="printf '#!/bin/bash\nfor a in \"\$@\"; do\n    echo \"- \$a\"\ndone\n' > lista.sh; chmod +x lista.sh"
PASO_OK[1]="./lista.sh uno 'dos tres' imprime '- uno' y '- dos tres': dos vueltas, una por argumento.
Con for a in \$@ (sin comillas), habrían sido tres vueltas: el espacio partía 'dos tres'.
\"\$@\" es la forma correcta de pasar los argumentos a otro comando, también: otro \"\$@\"."
verificar_1() { check_eq "lista los argumentos (respetando espacios)" "$(printf -- '- uno\n- dos tres\n- 3')|0" "$(_c lista.sh uno 'dos tres' 3)"; }

PASO_TXT[2]="Creá renombrar.sh: que reciba una carpeta y le cambie la extensión .jpeg por .jpg a cada
archivo .jpeg que tenga adentro (sin tocar los demás). Probalo con fotos/."
PASO_AYUDA[2]="for sobre CARPETA/*.jpeg, y \${f%.jpeg} para sacar la extensión vieja."
PASO_AYUDA2[2]="for f in \"\$1\"/*.jpeg; do mv \"\$f\" \"\${f%.jpeg}.jpg\"; done. Las comillas en \"\$f\" importan:
hay una foto con espacios ('cumple de ana'). Un [ -e \"\$f\" ] || continue evita el caso de que no
haya ninguna."
PASO_SOL[2]="printf '#!/bin/bash\nfor f in \"\$1\"/*.jpeg; do\n    [ -e \"\$f\" ] || continue\n    mv \"\$f\" \"\${f%%.jpeg}.jpg\"\ndone\n' > renombrar.sh; chmod +x renombrar.sh; ./renombrar.sh fotos"
PASO_OK[2]="fotos/ tiene playa.jpg, montaña.jpg, 'cumple de ana.jpg' y ciudad.jpg; notas.txt quedó igual.
Sin comillas en el mv, 'cumple de ana.jpeg' se partía en tres palabras y mv fallaba.
Es el patrón de cualquier tarea en lote: for sobre un comodín + \${…} para armar el nombre nuevo."
verificar_2() {
    local d; d=$(mktemp -d); mkdir -p "$d/f"; for x in a "b c" d; do echo "$x" > "$d/f/$x.jpeg"; done; echo t > "$d/f/t.txt"
    bash renombrar.sh "$d/f" >/dev/null 2>&1
    check_eq "renombra los .jpeg (también con espacios) y no toca lo demás" "a.jpg|b c.jpg|d.jpg|t.txt" "$(ls "$d/f" | sort | paste -sd'|')"
    rm -rf "$d"
}

PASO_TXT[3]="Creá con-bash.sh: que lea usuarios.txt (formato de /etc/passwd) línea por línea e imprima el
nombre de los usuarios cuya shell es /bin/bash."
PASO_AYUDA[3]="while IFS=: read -r … ; do …; done < usuarios.txt, con una variable por campo."
PASO_AYUDA2[3]="while IFS=: read -r usuario _ _ _ _ _ shell; do [ \"\$shell\" = /bin/bash ] && echo \"\$usuario\"; done
< usuarios.txt. Los _ son campos que no te interesan (son 7 en total)."
PASO_SOL[3]="printf '#!/bin/bash\nwhile IFS=: read -r usuario _ _ _ _ _ shell; do\n    [ \"\$shell\" = /bin/bash ] && echo \"\$usuario\"\ndone < usuarios.txt\nexit 0\n' > con-bash.sh; chmod +x con-bash.sh"
PASO_OK[3]="root, ana y carla. Cada vuelta del while leyó UNA línea y la partió por ':' en las variables.
Con awk -F: '\$7 == \"/bin/bash\"' era lo mismo (lección de awk); el while sirve cuando por cada
línea tenés que hacer algo más que imprimir (crear una carpeta, mandar un mail…)."
verificar_3() { check_eq "imprime los que usan /bin/bash" "$(printf 'root\nana\ncarla')" "$(bash con-bash.sh 2>/dev/null)"; }

PASO_TXT[4]="Creá servicio.sh con case: start → arrancando, stop → parando, status → corriendo. Cualquier otra
cosa (o nada): 'uso: servicio.sh start|stop|status' a stderr y código 2."
PASO_AYUDA[4]="case \"\$1\" in start) …;; stop) …;; status) …;; *) …;; esac"
PASO_AYUDA2[4]="El *) del final atrapa todo lo demás (también el argumento vacío): ahí va el echo … >&2 y
el exit 2. Con \"\${1:-}\" en vez de \"\$1\", anda también con set -u."
PASO_SOL[4]="printf '#!/bin/bash\ncase \"\${1:-}\" in\n    start)  echo arrancando ;;\n    stop)   echo parando ;;\n    status) echo corriendo ;;\n    *)      echo \"uso: servicio.sh start|stop|status\" >&2; exit 2 ;;\nesac\n' > servicio.sh; chmod +x servicio.sh"
PASO_OK[4]="Tres casos y un 'todo lo demás'. Así eran los scripts de /etc/init.d antes de systemd.
Sin el *), ./servicio.sh strat (mal tipeado) no hacía nada y salía con 0: nadie se enteraba.
case usa comodines: start|begin) acepta las dos palabras."
verificar_4() {
    check_eq "start" "arrancando|0" "$(_c servicio.sh start)"
    check_eq "stop" "parando|0" "$(_c servicio.sh stop)"
    check_eq "status" "corriendo|0" "$(_c servicio.sh status)"
    check_eq "otra cosa termina con 2" "|2" "$(_c servicio.sh reiniciame)"
    check_eq "sin argumento termina con 2" "|2" "$(_c servicio.sh)"
}

PASO_TXT[5]="Creá numeros.sh: con una función es_numero (que diga, con su código de salida, si su argumento
es un entero), imprimí para cada argumento del script: 'X: número' o 'X: no'."
PASO_AYUDA[5]="La función puede ser solo un [[ \$1 =~ regex ]]: su código es el del [[ ]]."
PASO_AYUDA2[5]="es_numero() { [[ \$1 =~ ^-?[0-9]+\$ ]]; }   y después:
for x in \"\$@\"; do if es_numero \"\$x\"; then echo \"\$x: número\"; else echo \"\$x: no\"; fi; done"
PASO_SOL[5]="printf '#!/bin/bash\nes_numero() { [[ \$1 =~ ^-?[0-9]+\$ ]]; }\nfor x in \"\$@\"; do\n    if es_numero \"\$x\"; then echo \"\$x: número\"; else echo \"\$x: no\"; fi\ndone\n' > numeros.sh; chmod +x numeros.sh"
PASO_OK[5]="./numeros.sh 42 -7 hola 3.5 → 42 y -7 son números; hola y 3.5, no (3.5 no es entero).
Una función que 'responde' con su código de salida se usa en if como cualquier comando.
Adentro de es_numero, \$1 es SU argumento, no el del script."
verificar_5() { check_eq "dice cuáles son enteros" "$(printf '42: número\n-7: número\nhola: no\n3.5: no')|0" "$(_c numeros.sh 42 -7 hola 3.5)"; }

PASO_TXT[6]="Creá regresiva.sh: que reciba un número N y cuente para atrás de N a 1, uno por línea, y al
final imprima ¡ya! (con un while)."
PASO_AYUDA[6]="while [ \"\$n\" -gt 0 ]; do …; n=\$(( n - 1 )); done"
PASO_AYUDA2[6]="n=\$1; while [ \"\$n\" -gt 0 ]; do echo \"\$n\"; n=\$(( n - 1 )); done; echo '¡ya!'
Ojo con olvidarte de restar: el while no termina nunca (Ctrl+C)."
PASO_SOL[6]="printf '#!/bin/bash\nn=\$1\nwhile [ \"\$n\" -gt 0 ]; do\n    echo \"\$n\"\n    n=\$(( n - 1 ))\ndone\necho \"¡ya!\"\n' > regresiva.sh; chmod +x regresiva.sh"
PASO_OK[6]="./regresiva.sh 3 → 3, 2, 1, ¡ya!. El while repite mientras [ \"\$n\" -gt 0 ] salga bien.
Con for (( i = \$1; i >= 1; i-- )) era lo mismo; while sirve mejor cuando no sabés cuántas
vueltas van a ser (esperar a que aparezca un archivo, reintentar una conexión)."
verificar_6() {
    check_eq "regresiva.sh 3" "$(printf '3\n2\n1\n¡ya!')|0" "$(_c regresiva.sh 3)"
    check_eq "regresiva.sh 1" "$(printf '1\n¡ya!')|0" "$(_c regresiva.sh 1)"
}

PASO_TXT[7]="fragil.sh hace un cd a una carpeta que no existe, y SIGUE: crea paso-peligroso.txt donde esté.
Arreglalo sin cambiar sus comandos: que se corte apenas algo falle (y que tampoco acepte variables
que no existen ni pipes a medias)."
PASO_AYUDA[7]="Una línea al principio, después del shebang."
PASO_AYUDA2[7]="set -euo pipefail en la segunda línea. -e corta al primer error; -u, con variables
inexistentes; -o pipefail, si falla cualquier parte de un pipe."
PASO_SOL[7]="sed -i '1a set -euo pipefail' fragil.sh; rm -f paso-peligroso.txt"
PASO_OK[7]="Ahora fragil.sh termina con error en el cd, y paso-peligroso.txt nunca se crea.
Sin set -e, un script de limpieza con cd fallido sigue borrando… en la carpeta equivocada.
La regla: todo script que toca cosas importantes empieza con set -euo pipefail."
verificar_7() {
    grep -q 'set -euo pipefail\|set -eu -o pipefail\|set -e -u -o pipefail' fragil.sh && pass "fragil.sh tiene set -euo pipefail" || fail "fragil.sh tiene set -euo pipefail" "la línea set" "no está"
    local d; d=$(mktemp -d); cp fragil.sh "$d/"; ( cd "$d" && bash fragil.sh >/dev/null 2>&1 ); local rc=$?
    [ "$rc" != 0 ] && pass "termina con error" || fail "termina con error" "un código distinto de 0" "0"
    [ -e "$d/paso-peligroso.txt" ] && fail "ya no crea paso-peligroso.txt" "que se corte antes" "lo creó" || pass "ya no crea paso-peligroso.txt"
    rm -rf "$d"
}

PASO_TXT[8]="Creá config.sh: que reciba un NOMBRE y un PUERTO (si no te pasan el puerto, 8080) y escriba
config.ini con un here-doc, exactamente así:
[servidor]
nombre=NOMBRE
puerto=PUERTO"
PASO_AYUDA[8]="cat > config.ini <<EOF … EOF, y \${2:-8080} para el valor por defecto."
PASO_AYUDA2[8]="Adentro de un here-doc sin comillas (<<EOF), las variables se expanden: nombre=\$1 y
puerto=\${2:-8080}. El EOF de cierre va solo en su línea, al principio."
PASO_SOL[8]="printf '#!/bin/bash\ncat > config.ini <<EOF\n[servidor]\nnombre=\$1\npuerto=\${2:-8080}\nEOF\n' > config.sh; chmod +x config.sh"
PASO_OK[8]="./config.sh web 9000 → config.ini con nombre=web y puerto=9000; sin el puerto, 8080.
Con <<'EOF' (entre comillas), habría escrito literalmente \$1 y \${2:-8080}.
Así se generan configuraciones desde un script (para nginx, para systemd, para lo que sea)."
verificar_8() {
    local d; d=$(mktemp -d); cp config.sh "$d/"
    ( cd "$d" && bash config.sh web 9000 >/dev/null 2>&1 )
    check_eq "config.sh web 9000" "$(printf '[servidor]\nnombre=web\npuerto=9000')" "$(cat "$d/config.ini" 2>/dev/null)"
    ( cd "$d" && bash config.sh api >/dev/null 2>&1 )
    check_eq "config.sh api (puerto por defecto)" "$(printf '[servidor]\nnombre=api\npuerto=8080')" "$(cat "$d/config.ini" 2>/dev/null)"
    rm -rf "$d"
}

PASO_TIPO[9]=respuesta
PASO_TXT[9]="Pensalo: ¿qué imprime  for x in \"a b\" c; do echo \"[\$x]\"; done ?  (las dos líneas, en una,
separadas por un espacio)"
PASO_RESP[9]='[a b] [c]'
PASO_AYUDA[9]="¿Cuántas palabras tiene la lista, contando que una está entre comillas?"
PASO_AYUDA2[9]="Las comillas hacen que \"a b\" sea UNA palabra de la lista. Son dos vueltas: una con 'a b' y
otra con 'c'."
PASO_SOL[9]="for x in \"a b\" c; do echo \"[\$x]\"; done | paste -sd' '"
PASO_OK[9]="[a b] y [c]: dos vueltas. Sin las comillas (for x in a b c), serían tres: [a] [b] [c].
Es la misma regla de \"\$@\" y de \"\$f\": las comillas deciden qué es UNA palabra.
Cuando dudes, bash -x script.sh te muestra cada vuelta con sus valores."

PASO_TIPO[10]=respuesta
PASO_TXT[10]="Para cerrar: en una función, ¿qué palabra la termina con un código de salida, SIN cerrar
todo el script?"
PASO_RESP[10]='return'
PASO_AYUDA[10]="exit cierra el script entero."
PASO_AYUDA2[10]="help return: sale de la función con el código que le digas (o el del último comando)."
PASO_SOL[10]='echo return'
PASO_OK[10]="return. exit adentro de una función termina TODO el script, que casi nunca es lo que querés.
Y local para las variables de adentro: si no, una función pisa las variables del resto.
Con esto tenés las piezas para automatizar casi cualquier tarea."

cierre() {
    cat <<'EOF'
  1. ¿Por qué for f in * y no for f in $(ls)? ¿Por qué "$@" con comillas?
  2. ¿Cómo leés un archivo línea por línea, y por qué no con for x in $(cat archivo)?
  3. ¿Por qué un contador adentro de cmd | while read vale 0 después?
  4. ¿Para qué sirve el *) en un case?
  5. ¿Qué hace cada parte de set -euo pipefail, y por qué va en todo script importante?
EOF
}
