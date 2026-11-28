# Lección del Aula · scripts de bash I: argumentos, comillas, $?, if y test (desbloquea "scripts")
# Versión 2. Cada paso es un script tuyo en el sandbox: el Aula lo corre con varias entradas
# (como lo haría otra persona) y mira lo que imprime y el código con que termina.
LECCION_ID=scripts
LECCION_VERSION=2
LECCION_TITULO="Scripts de bash I: shebang, argumentos, comillas, \$?, if y test"
LECCION_ATOMO=scripts
LECCION_MINUTOS=55
LECCION_COMANDOS="bash chmod test echo exit"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: un script es una lista de comandos con un intérprete"
teoria_1() {
    cat <<'EOF'
Un script es un archivo de texto con los comandos que tipearías, uno por línea. Nada más:
todo lo que aprendiste (pipes, redirecciones, find, grep, awk) se usa igual adentro.

   #!/bin/bash                 ← el SHEBANG: con qué programa se corre este archivo
   # respaldo.sh: copia la carpeta del día
   destino=/tmp/respaldo-$(date +%F)
   mkdir -p "$destino"
   cp -a ~/documentos "$destino"/
   echo "listo: $destino"

Para correrlo:

   bash respaldo.sh            bash lo lee (no hace falta ni el shebang ni el permiso x)
   chmod +x respaldo.sh        darle permiso de ejecución (lección de permisos)
   ./respaldo.sh               el kernel lee el shebang y lanza /bin/bash respaldo.sh
                               (con ./, porque la carpeta actual no está en PATH)

   El shebang tiene que ser la PRIMERA línea, empezando con #!, sin espacios antes.
   #!/bin/bash para bash; #!/bin/sh para sh (más chico, sin las cosas de bash: [[ ]],
   arrays…); #!/usr/bin/env python3 para buscar python3 en el PATH.

Un script corre en una shell HIJA (lección de entorno): sus variables, su cd y sus export
mueren cuando termina. Si querés que cambie tu shell, se carga con source.

Y todo comando, al terminar, devuelve un CÓDIGO DE SALIDA (un número de 0 a 255):

   0          salió bien
   otro       algo falló (1 genérico, 2 mal uso, 126 sin permiso x, 127 no existe…)
   $?         el código del ÚLTIMO comando:   ls /no-existe; echo $?   → 2

   Los scripts también terminan con un código: el del último comando, o el que elijas con
   exit N. Así se enteran los demás (un cron, otro script, systemd) de si anduvo.

Demo 1: el mismo script con bash y con ./, con y sin permiso x, y los códigos de salida.
EOF
}

TEORIA_TIT[2]="Argumentos y comillas"
teoria_2() {
    cat <<'EOF'
Lo que le pasás al script en la línea de comandos llega en variables especiales:

   ./saludo.sh Ana "María José" 30
   $0   el nombre del script (./saludo.sh)
   $1   el primer argumento (Ana)        $2  el segundo (María José)   $3 …
   $#   cuántos argumentos hay (3)
   "$@" todos, cada uno como palabra separada (respetando los espacios de cada uno)

LAS COMILLAS (la lección de comillas, ahora en serio). Sin comillas, bash parte el valor de
una variable en palabras por los espacios, y expande los comodines:

   archivo="mi informe.txt"
   wc -l $archivo         → wc recibe DOS argumentos: 'mi' y 'informe.txt'  ✘
   wc -l "$archivo"       → uno solo: 'mi informe.txt'                       ✔

   La regla de oro: SIEMPRE "$variable" y "$@", con comillas dobles. Las simples no
   sirven acá: '$archivo' es el texto literal $archivo.

   ${var}        lo mismo que $var, cuando sigue una letra: "${nombre}s"
   ${var:-x}     el valor, o x si está vacía (un valor por defecto)

Asignar el resultado de un comando a una variable:

   hoy=$(date +%F)              la salida del comando (sustitución de comandos)
   lineas=$(wc -l < "$1")       (con < , wc no imprime el nombre del archivo)

Cuentas con números enteros (bash no sabe de decimales):

   total=$(( $1 + $2 ))         $(( )) hace la cuenta     $(( 7 / 2 )) → 3
   (( i++ ))                    sumar 1                   $(( 7 % 2 )) → 1 (el resto)

Demos 2 y 3: los argumentos, y por qué las comillas importan.
EOF
}

TEORIA_TIT[3]="Decidir: if, test y [[ ]]"
teoria_3() {
    cat <<'EOF'
if corre un comando y mira su CÓDIGO DE SALIDA: 0 es 'verdadero', cualquier otro es 'falso'.

   if grep -q root /etc/passwd; then
       echo "hay root"
   else
       echo "no hay root"
   fi

Para comparar cosas se usa test, que se escribe [ … ] (con espacios: [ es un comando):

   [ -e "$f" ]   existe        [ -f "$f" ]  es un archivo     [ -d "$d" ]  es una carpeta
   [ -r "$f" ]   se puede leer [ -x "$f" ]  ejecutable        [ -s "$f" ]  no está vacío
   [ -z "$s" ]   texto vacío   [ -n "$s" ]  texto no vacío
   [ "$a" = "$b" ]    textos iguales        [ "$a" != "$b" ]  distintos
   [ "$n" -eq 3 ]     números: -eq -ne -lt -le -gt -ge   (= es para TEXTO, -eq para números)
   [ ! -e "$f" ]      negar        [ -f a ] && [ -f b ]   y       [ … ] || [ … ]   o

   [[ … ]] es la versión de bash (no de sh): más cómoda y sin trampas de comillas:
   [[ $nombre == a* ]]   comodín      [[ $ip =~ ^[0-9.]+$ ]]   regex (lección de grep)

   elif para más casos:   if …; then …; elif …; then …; else …; fi

Atajos de una línea, con && y ||:

   mkdir "$d" && echo "creada"          solo si el primero salió bien
   cd "$d" || exit 1                    si falló, salir (¡clásico!)

Avisar y salir bien: los mensajes de error van a stderr, y el código dice qué pasó.

   if [ $# -ne 1 ]; then
       echo "uso: $0 ARCHIVO" >&2       >&2: a stderr (lección de redirecciones)
       exit 2                           2: 'me usaste mal'
   fi

Demo 4: if con un comando, con [ ] y con [[ ]], y por qué -eq no es =.
EOF
}

TEORIA_TIT[4]="Errores típicos, machete y dónde leerlo"
teoria_4() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ ./script.sh   →  Permission denied
    Falta el permiso de ejecución.   → chmod +x script.sh  (o bash script.sh)

  ✘ script.sh   →  command not found
    La carpeta actual no está en PATH.   → ./script.sh

  ✘ [$1 = hola]   →  [Ana: command not found
    [ es un comando: necesita espacios.   → [ "$1" = hola ]

  ✘ [ $nombre = Ana ]  con nombre vacío   →  unary operator expected
    Sin comillas, la variable vacía desaparece: queda [ = Ana ].   → [ "$nombre" = Ana ]

  ✘ wc -l $1   con un archivo con espacios
    Se partió en dos argumentos.   → wc -l "$1"

  ✘ [ "$n" > 5 ]
    > es una REDIRECCIÓN: creaste un archivo llamado 5.   → [ "$n" -gt 5 ]

  ✘ el script 'anda', pero cron dice que falló
    Termina con el código del último comando.   → exit 0 al final si corresponde, o
    revisá qué comando falla

  ✘ ^M: bad interpreter
    El archivo tiene finales de línea de Windows (CRLF).   → sed -i 's/\r$//' script.sh

Machete:

  #!/bin/bash · chmod +x s.sh · ./s.sh · bash -x s.sh (ver cada línea al correr)
  $0 $1 $2 … $# "$@" · $? · exit N · >&2
  "$var" · "${var}s" · ${var:-defecto} · $(comando) · $(( a + b ))
  if CMD; then …; elif …; else …; fi · [ -e -f -d -r -x -s -z -n ] · = != · -eq -ne -lt -gt
  [[ $s == patrón* ]] · [[ $s =~ regex ]] · CMD && OK || MAL · cd "$d" || exit 1

Dónde leerlo:

  man bash  →  /^ +Special Parameters   ($# $@ $?)
               /^CONDITIONAL EXPRESSIONS   (todas las pruebas de [[ ]] y test)
               /^ +Compound Commands   (if, [[ ]], (( )))
  help test · help if · help exit      (son builtins)

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    printf 'una\ndos\ntres\n' > 'mi archivo.txt'
    printf 'uno\ndos\n' > corto.txt
    mkdir -p existe-ya
}

# corre un script del sandbox con argumentos; imprime "salida|código"
_correr() { local s=$1; shift; local out rc; out=$(bash "$s" "$@" 2>/dev/null); rc=$?; printf '%s|%s' "$out" "$rc"; }
_err() { local s=$1; shift; bash "$s" "$@" 2>&1 >/dev/null; }
_shebang() { [ -f "$1" ] && head -n1 "$1" | grep -qE '^#! ?(/usr)?/bin/(env +)?bash'; }

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="con bash y con ./, con y sin x, y los códigos de salida"
DEMO_UNO[1]=1
DEMO_CMD[1]='printf "#!/bin/bash\necho hola desde el script\n" > d.sh
bash d.sh
./d.sh; echo "código: $?"
chmod +x d.sh; ./d.sh; echo "código: $?"
ls /no-existe 2>/dev/null; echo "ls de algo que no existe: $?"
noexiste 2>/dev/null; echo "un comando que no existe: $?"'
DEMO_TXT[1]="bash d.sh anda aunque no tenga permiso x (bash lo LEE). ./d.sh sin x da Permission denied
(código 126); con x, anda (0). ls de algo que no existe: 2. Un comando que no existe: 127.
Cada número le dice al que llamó qué pasó."

DEMO_TIT[2]="los argumentos: \$0, \$1, \$# y \"\$@\""
DEMO_UNO[2]=1
DEMO_CMD[2]='printf "#!/bin/bash\necho \"script: \$0  primero: \$1  cuántos: \$#\"\nfor a in \"\$@\"; do echo \"  [\$a]\"; done\n" > args.sh
bash args.sh Ana "María José" 30'
DEMO_TXT[2]="\$0 es el script, \$1 el primero, \$# cuántos. \"\$@\" los recorre respetando que 'María José'
es UN argumento (venía entre comillas)."

DEMO_TIT[3]="por dentro: por qué las comillas importan"
DEMO_UNO[3]=1
DEMO_CMD[3]='archivo="mi archivo.txt"
wc -l $archivo
wc -l "$archivo"
vacio=""; [ $vacio = x ] && echo igual; [ "$vacio" = x ] || echo "con comillas: distinto"'
DEMO_TXT[3]="Sin comillas, wc recibió 'mi' y 'archivo.txt' (y se quejó de los dos). Con comillas, un solo
archivo. Y con una variable vacía sin comillas, [ ] queda mal armado ('unary operator
expected'); con comillas, compara bien."

DEMO_TIT[4]="if con un comando, con [ ] y con [[ ]], y -eq contra ="
DEMO_UNO[4]=1
DEMO_CMD[4]='if grep -q "^root:" /etc/passwd; then echo "grep dio 0: hay root"; fi
n=10; [ "$n" -gt 9 ] && echo "10 -gt 9: verdadero"
[ "10" \< "9" ] && echo "como TEXTO, 10 va antes que 9"
nombre=ana; [[ $nombre == a* ]] && echo "[[ ]] con comodín: empieza con a"'
DEMO_TXT[4]="if mira el código de salida de grep. -gt compara NÚMEROS; < compara TEXTO (alfabético):
como texto, '10' va antes que '9'. [[ ]] entiende comodines (y regex con =~)."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TXT[1]="Creá hola.sh: con el shebang de bash, ejecutable, y que imprima: hola, mundo"
PASO_AYUDA[1]="Dos líneas (el #! y el echo) y después darle permiso de ejecución."
PASO_AYUDA2[1]="La primera línea es #!/bin/bash; la segunda, echo \"hola, mundo\". Después chmod +x hola.sh.
Probalo con ./hola.sh. (printf '#!/bin/bash\\necho \"hola, mundo\"\\n' > hola.sh, o con un editor.)"
PASO_SOL[1]="printf '#!/bin/bash\necho \"hola, mundo\"\n' > hola.sh; chmod +x hola.sh"
PASO_OK[1]="./hola.sh imprime hola, mundo. El kernel leyó el #! y lanzó /bin/bash hola.sh.
Sin el permiso x, ./hola.sh daba Permission denied (pero bash hola.sh andaba igual).
Sin el shebang, ./hola.sh lo correría sh (o tu shell): para scripts de bash, siempre #!/bin/bash."
verificar_1() {
    _shebang hola.sh && pass "hola.sh tiene el shebang de bash" || fail "hola.sh tiene el shebang de bash" "#!/bin/bash en la primera línea" "$(head -n1 hola.sh 2>/dev/null)"
    [ -x hola.sh ] && pass "hola.sh es ejecutable" || fail "hola.sh es ejecutable" "permiso x" "sin x"
    check_eq "./hola.sh imprime lo pedido" "hola, mundo" "$(./hola.sh 2>/dev/null)"
}

PASO_TIPO[2]=respuesta
PASO_TXT[2]="Corré ls /no-existe y después echo \$?. ¿Qué código de salida dio?"
PASO_RESP[2]='@ls /no-existe >/dev/null 2>&1; echo $?'
PASO_AYUDA[2]="\$? guarda el código del último comando."
PASO_AYUDA2[2]="Tiene que ser justo después: cualquier comando en el medio (aunque sea un echo) cambia \$?.
ls /no-existe; echo \$?"
PASO_SOL[2]='ls /no-existe >/dev/null 2>&1; echo $?'
PASO_OK[2]="Distinto de 0: falló. (GNU ls usa 2 para 'no existe'; cada programa documenta los suyos
en man, al final, en EXIT STATUS.)
if, && y || miran justamente ese número: 0 es verdadero, todo lo demás es falso."

PASO_TXT[3]="Creá saludo.sh: que reciba un nombre como primer argumento e imprima: hola, NOMBRE
(probalo con ./saludo.sh Ana, y con un nombre con espacios: ./saludo.sh \"Ana María\")."
PASO_AYUDA[3]="El primer argumento es \$1. Y las comillas, para que los espacios no lo rompan."
PASO_AYUDA2[3]="echo \"hola, \$1\" (con comillas dobles: el \$1 se expande y los espacios se respetan).
Con shebang y chmod +x, como en el paso 1."
PASO_SOL[3]="printf '#!/bin/bash\necho \"hola, \$1\"\n' > saludo.sh; chmod +x saludo.sh"
PASO_OK[3]="./saludo.sh \"Ana María\" imprime hola, Ana María. Las comillas al LLAMAR hacen que 'Ana María'
llegue como UN argumento; las de adentro, que se use entero.
\$# te diría cuántos argumentos recibió (1)."
verificar_3() {
    check_eq "./saludo.sh Ana" "hola, Ana" "$(bash saludo.sh Ana 2>/dev/null)"
    check_eq "./saludo.sh 'Ana María'" "hola, Ana María" "$(bash saludo.sh 'Ana María' 2>/dev/null)"
}

PASO_TXT[4]="Creá lineas.sh: que reciba un archivo e imprima SOLO cuántas líneas tiene (el número).
Tiene que andar con 'mi archivo.txt' (que tiene un espacio en el nombre)."
PASO_AYUDA[4]="wc -l, con el argumento entre comillas. Y para que no imprima el nombre, la entrada con <."
PASO_AYUDA2[4]="wc -l archivo imprime 'N archivo'; wc -l < archivo, solo N (wc no sabe el nombre: lee de la
entrada). Con comillas: wc -l < \"\$1\""
PASO_SOL[4]="printf '#!/bin/bash\nwc -l < \"\$1\"\n' > lineas.sh; chmod +x lineas.sh"
PASO_OK[4]="./lineas.sh 'mi archivo.txt' → 3. Sin las comillas en \"\$1\", bash le pasaba a wc dos nombres
('mi' y 'archivo.txt') y fallaba.
Es el error más común de los scripts: SIEMPRE \"\$variable\"."
verificar_4() {
    check_eq "con 'mi archivo.txt'" "3|0" "$(_correr lineas.sh 'mi archivo.txt' | tr -d ' ')"
    check_eq "con corto.txt" "2|0" "$(_correr lineas.sh corto.txt | tr -d ' ')"
}

PASO_TXT[5]="Mejorá lineas.sh: si no le pasan exactamente UN argumento, que muestre en stderr
'uso: lineas.sh ARCHIVO' y termine con código 2 (sin intentar contar nada)."
PASO_AYUDA[5]="Un if con \$# al principio, un echo a stderr y exit 2."
PASO_AYUDA2[5]="if [ \$# -ne 1 ]; then echo \"uso: lineas.sh ARCHIVO\" >&2; exit 2; fi  antes del wc.
-ne compara números; >&2 manda el mensaje a stderr."
PASO_SOL[5]="printf '#!/bin/bash\nif [ \$# -ne 1 ]; then\n    echo \"uso: lineas.sh ARCHIVO\" >&2\n    exit 2\nfi\nwc -l < \"\$1\"\n' > lineas.sh"
PASO_OK[5]="Sin argumentos (o con dos), ahora avisa cómo se usa y termina con 2. Con uno, cuenta igual.
El mensaje a stderr: si alguien hace ./lineas.sh > cuenta.txt, el error no se mezcla con los
datos. Y el 2 le avisa al que llamó (otro script, cron) que lo usó mal."
verificar_5() {
    check_eq "sin argumentos termina con 2" 2 "$(_correr lineas.sh | cut -d'|' -f2)"
    check_eq "con dos argumentos termina con 2" 2 "$(_correr lineas.sh corto.txt corto.txt | cut -d'|' -f2)"
    local e; e=$(_err lineas.sh)
    if [[ $e == *'uso: lineas.sh'* ]]; then pass "avisa el uso en stderr"; else fail "avisa el uso en stderr" "uso: lineas.sh ARCHIVO, en stderr" "${e%%$'\n'*}"; fi
    check_eq "con uno, sigue contando" "2|0" "$(_correr lineas.sh corto.txt | tr -d ' ')"
}

PASO_TXT[6]="Creá existe.sh: que reciba una ruta e imprima 'es un archivo', 'es una carpeta' o 'no existe',
y termine con 0 si existe y con 1 si no."
PASO_AYUDA[6]="if / elif / else con [ -f ] y [ -d ]."
PASO_AYUDA2[6]="if [ -f \"\$1\" ]; then echo \"es un archivo\"; elif [ -d \"\$1\" ]; then echo \"es una carpeta\";
else echo \"no existe\"; exit 1; fi. Si no hay exit al final, termina con el código del último
comando (el echo: 0)."
PASO_SOL[6]="printf '#!/bin/bash\nif [ -f \"\$1\" ]; then\n    echo \"es un archivo\"\nelif [ -d \"\$1\" ]; then\n    echo \"es una carpeta\"\nelse\n    echo \"no existe\"\n    exit 1\nfi\n' > existe.sh; chmod +x existe.sh"
PASO_OK[6]="Tres casos, tres respuestas, y el código dice si existe. Así otro script puede hacer:
if ./existe.sh \"\$x\" >/dev/null; then … (sin leer el texto).
-e sería 'existe, sea lo que sea'; -f y -d distinguen."
verificar_6() {
    check_eq "con un archivo" "es un archivo|0" "$(_correr existe.sh corto.txt)"
    check_eq "con una carpeta" "es una carpeta|0" "$(_correr existe.sh existe-ya)"
    check_eq "con algo que no existe" "no existe|1" "$(_correr existe.sh nada-por-aca)"
}

PASO_TIPO[7]=respuesta
PASO_TXT[7]="¿Qué variable tiene la CANTIDAD de argumentos que recibió un script?"
PASO_RESP[7]='$#|#'
PASO_AYUDA[7]="La usaste en el paso 5."
PASO_AYUDA2[7]="man bash, en Special Parameters: \$0, \$1…, \$#, \$@, \$?, \$\$."
PASO_SOL[7]="echo '\$#'"
PASO_OK[7]="\$#. Y \"\$@\" son todos los argumentos (cada uno entero), \$0 el nombre del script,
\$\$ su PID (lección de procesos), \$? el código del último comando.
shift corre los argumentos uno a la izquierda (el \$2 pasa a ser \$1)."

PASO_TXT[8]="Creá suma.sh: que reciba dos números enteros e imprima su suma."
PASO_AYUDA[8]="Las cuentas van entre \$(( ))."
PASO_AYUDA2[8]="echo \$(( \$1 + \$2 )). Adentro de \$(( )) los nombres de variables ni siquiera necesitan \$, pero
con \$1 y \$2 sí (son parámetros)."
PASO_SOL[8]="printf '#!/bin/bash\necho \$(( \$1 + \$2 ))\n' > suma.sh; chmod +x suma.sh"
PASO_OK[8]="./suma.sh 20 22 → 42. bash solo hace cuentas con enteros: \$(( 7 / 2 )) da 3. Para decimales,
bc o awk ('awk \"BEGIN {print 7/2}\"').
Con echo \$1 + \$2 (sin los paréntesis), imprimía el texto '20 + 22'."
verificar_8() {
    check_eq "./suma.sh 20 22" 42 "$(bash suma.sh 20 22 2>/dev/null)"
    check_eq "./suma.sh -5 3" -2 "$(bash suma.sh -5 3 2>/dev/null)"
}

PASO_TXT[9]="Creá carpeta.sh: que reciba un nombre, cree esa carpeta e imprima 'creada'; si no se pudo
(por ejemplo, porque ya existe), que imprima 'no se pudo' y termine con 1. En UNA línea, con && y ||."
PASO_AYUDA[9]="COMANDO && SI_ANDUVO || SI_FALLÓ"
PASO_AYUDA2[9]="mkdir \"\$1\" 2>/dev/null && echo creada || { echo \"no se pudo\"; exit 1; }
Las llaves agrupan dos comandos para el caso del fallo; el 2>/dev/null oculta el error de mkdir."
PASO_SOL[9]="printf '#!/bin/bash\nmkdir \"\$1\" 2>/dev/null && echo creada || { echo \"no se pudo\"; exit 1; }\n' > carpeta.sh; chmod +x carpeta.sh"
PASO_OK[9]="Con una carpeta nueva: creada (0). Con existe-ya: no se pudo (1).
&& y || miran el código del comando anterior, como if. Ojo con A && B || C: C también corre si
B falla (no solo si A falla); para cosas importantes, mejor un if."
verificar_9() {
    rm -rf /tmp/aula-carpeta-prueba
    check_eq "con una carpeta nueva" "creada|0" "$(_correr carpeta.sh /tmp/aula-carpeta-prueba)"
    check_eq "con una que ya existe" "no se pudo|1" "$(_correr carpeta.sh existe-ya)"
    rm -rf /tmp/aula-carpeta-prueba
}

PASO_TIPO[10]=respuesta
PASO_TXT[10]="Para cerrar: ¿cómo se llama la primera línea #!/bin/bash de un script?"
PASO_RESP[10]='shebang|el shebang|hashbang|sha-bang'
PASO_AYUDA[10]="Viene de los nombres en inglés de # (hash, sharp) y de ! (bang)."
PASO_AYUDA2[10]="Es la línea que lee el KERNEL al hacer ./script: le dice qué programa usar para interpretarlo."
PASO_SOL[10]='echo shebang'
PASO_OK[10]="Shebang. Por eso un script de Python empieza con #!/usr/bin/env python3: el mecanismo es el
mismo, cambia el intérprete.
Para ver un script línea por línea mientras corre: bash -x script.sh."

cierre() {
    cat <<'EOF'
  1. ¿Qué hace el shebang? ¿Por qué bash script.sh anda sin permiso x y ./script.sh no?
  2. ¿Qué es el código de salida? ¿Cómo lo ves, y quién lo usa?
  3. ¿Por qué siempre "$1" con comillas? Dá un ejemplo de lo que se rompe sin ellas.
  4. ¿Qué diferencia hay entre [ "$a" = "$b" ] y [ "$a" -eq "$b" ]?
  5. ¿Por qué los mensajes de error van a stderr y con un exit distinto de 0?
EOF
}
