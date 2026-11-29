# Lección del Aula · más allá de man: type, help, info y /usr/share/doc (desbloquea "mas-ayuda")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
LECCION_ID=mas-ayuda
LECCION_VERSION=2
LECCION_TITULO="Más allá de man: type, help, info y /usr/share/doc"
LECCION_ATOMO=mas-ayuda
LECCION_MINUTOS=50
LECCION_COMANDOS="type help info zcat zgrep dpkg"
# se usan con su explicación en el lugar: bash -c (demo 2) y readlink -f (parte 4 y demo 6)
LECCION_ADELANTA="bash readlink"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: no todo lo que tipeás es un programa"
teoria_1() {
    cat <<'EOF'
Probá  man cd : "No manual entry for cd". ¿Cómo puede ser, si cd es lo que más usás?

Porque cd no es un programa. Cuando escribís una palabra en la terminal, bash decide
QUÉ ES antes de ejecutarla, y hay cinco posibilidades:

   alias       un atajo que definiste vos (como tu rmission)
   keyword     una palabra del lenguaje de bash: if, then, for, while, [[, time
   function    una función definida en tu shell
   builtin     un comando que vive ADENTRO de bash: cd, echo, read, type, export
   file        un programa que está en el disco, en alguna carpeta del PATH: tar,
               find, grep (/usr/bin/tar…)

   bash prueba en ese orden y usa el primero que encuentra.

¿Por qué existen los builtins? Porque hay cosas que un programa aparte NO puede
hacer. cd tiene que cambiar la carpeta de TU shell. Un programa aparte es otro
proceso: si cambiara de carpeta, cambiaría la SUYA, y al terminar tu shell seguiría
donde estaba (demo 2). Lo mismo con export (variables de tu shell) o con read (que
guarda en una variable de tu shell).

   El comando que te dice qué es cada cosa:  type

   $ type cd tar if
   cd is a shell builtin
   tar is /usr/bin/tar
   if is a shell keyword

Y cada tipo tiene su ayuda en un lugar distinto:

   file        man cmd · cmd --help · info cmd
   builtin     help cmd      (y en man bash, la sección SHELL BUILTIN COMMANDS)
   keyword     help if, help for…  (también en man bash)
   alias       type te muestra a qué equivale: alias rmission='rogue tarea'

Por eso, cuando man no encuentra algo, la primera pregunta es "¿qué es esto?": type.

En esta lección: type y help (partes 1 y 2), info, el manual largo de GNU (parte 3),
y /usr/share/doc con los paquetes (parte 4).
EOF
}

TEORIA_TIT[2]="type y help: la ayuda de lo que vive adentro de bash"
teoria_2() {
    cat <<'EOF'
type, a fondo:

   type cmd          qué es, en una frase
   type -t cmd       una sola palabra: alias, keyword, function, builtin o file
                     (ideal para un script:  [ "$(type -t x)" = file ] )
   type -a cmd       TODOS los lugares donde hay algo con ese nombre, en orden

   $ type -a echo
   echo is a shell builtin          ← el que usa bash
   echo is /usr/bin/echo            ← también hay un programa, que no se usa

   which cmd busca SOLO programas en el PATH: no ve builtins, keywords ni alias.
   type ve todo, porque es bash mismo el que responde.

help: el --help de los builtins

   help              la lista de todos los builtins y keywords
   help cd           la ayuda completa de cd
   help -d cd read   la descripción de una línea de cada uno (como whatis)
   help -s read      solo la sinopsis
   help 'c*'         los que empiezan con c

   Se lee igual que --help: la sinopsis arriba y las opciones abajo. Y se filtra
   igual:   help read | grep -- -s

   $ help read | grep -- -t
      -t timeout   time out and return failure if a complete line of input is not
                   read within TIMEOUT seconds…

   help está en inglés (es de bash, no de uutils).

man bash: el manual de bash entero (miles de líneas, en inglés)

   Adentro están todos los builtins con más detalle, y todo lo de bash: comodines,
   redirecciones, comillas, variables. Lo citamos un montón en las lecciones:

   man bash   →  /^SHELL BUILTIN COMMANDS     los builtins
              →  /^REDIRECTION                 lecciones de redirecciones y de tee
              →  /Pathname Expansion           lección de comodines

Demos 1, 2, 3 y 9: type, por qué cd es un builtin, help, y which contra type.
EOF
}

TEORIA_TIT[3]="info: el manual largo de GNU, y cómo moverte"
teoria_3() {
    cat <<'EOF'
Muchas páginas de man de GNU terminan con algo así: "The full documentation is
maintained as a Texinfo manual… info coreutils". man es la referencia; info es el
LIBRO: explicaciones largas, ejemplos y casos especiales.

En tu VM vale doble: los comandos de uutils tienen páginas de man cortas, pero el
manual de GNU (info coreutils) explica cada comando a fondo. Las opciones casi siempre
coinciden.

info está armado en NODOS (como páginas de un libro) unidos entre sí. Arriba de cada
nodo, una línea te dice dónde estás y adónde podés ir:

   File: coreutils.info,  Node: tac invocation,  Next: nl invocation,
         Prev: cat invocation,  Up: Output of entire files

   Next     el nodo siguiente, del mismo nivel      →  tecla n
   Prev     el anterior                             →  tecla p
   Up       el nodo de arriba (el capítulo)         →  tecla u

Las teclas que necesitás:

   espacio · Backspace    bajar · subir (y al final del nodo, pasa al siguiente)
   n · p · u              siguiente · anterior · arriba
   Enter                  seguir el enlace o el ítem de menú donde está el cursor
                          (los ítems de menú empiezan con *; Tab salta al próximo)
   l                      volver al nodo de antes (como "atrás" en un navegador)
   t                      al principio del manual (el nodo Top)
   s  o  /                buscar en TODO el manual (después, otra vez s o / y Enter
                          para la siguiente)
   q                      salir                     h   el tutorial de info

Ir directo al nodo de un comando, sin navegar:

   info coreutils 'tac invocation'     el nodo de tac en el manual de coreutils
   info coreutils 'ls invocation'      (casi todos se llaman "X invocation")
   info tac                            muchas veces info lo encuentra solo

Leerlo como texto plano, para pasarlo por grep:

   info coreutils 'tac invocation' | grep -A2 -- --before

Demos 4 y 5: la cabecera de un nodo, y buscar en info sin abrirlo.
EOF
}

TEORIA_TIT[4]="/usr/share/doc y los paquetes: README, ejemplos y novedades"
teoria_4() {
    cat <<'EOF'
Cada programa llega a tu sistema dentro de un PAQUETE (el de Debian/Ubuntu: .deb).
Y cada paquete puede traer su propia documentación en /usr/share/doc/PAQUETE/:

   README          qué es y cómo empezar
   NEWS            qué cambió en cada versión (para saber si una opción es nueva)
   changelog       el historial detallado
   copyright       la licencia
   examples/       ejemplos listos: configuraciones, scripts

   Los archivos largos vienen comprimidos (.gz) para ocupar menos. No hace falta
   descomprimirlos: hay versiones de las herramientas que leen .gz directo:

   zless NEWS.gz      como less          zcat NEWS.gz     como cat
   zgrep palabra NEWS.gz                  como grep

¿Y cómo sé de qué paquete viene un comando? Con dpkg, el gestor de paquetes de bajo
nivel:

   dpkg -S /usr/bin/tar           ¿de qué paquete es este archivo?   →  tar
   dpkg -S /usr/bin/find          →  findutils  (¡no siempre se llama igual!)
   dpkg -L findutils              todos los archivos que instaló ese paquete
   dpkg -L findutils | grep doc   solo su documentación

   Si el comando es un enlace (como ls en tu VM, que apunta a uutils), seguilo
   primero con readlink -f (te da el archivo de verdad; lección de enlaces):
              dpkg -S "$(readlink -f /usr/bin/ls)"   →  rust-coreutils

El camino completo para un comando que no conocés:

   type cmd              ¿qué es?
   whatis cmd            ¿qué hace, en una línea?
   cmd --help | grep …   la opción, rápido
   man cmd               la referencia, buscando con /
   info cmd              el manual largo, si es de GNU
   dpkg -S $(command -v cmd)   el paquete → /usr/share/doc/PAQUETE/ (ejemplos)

¿Y buscar una palabra en TODAS las páginas de man a la vez? man -K palabra lo hace
(busca en el texto completo, no solo en la descripción como apropos). Es lento, y
te va preguntando página por página: sirve como último recurso.

Demos 6, 7 y 8: /usr/share/doc, los paquetes, y zgrep.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ man cd   y "No manual entry for cd"
    cd es un builtin: vive adentro de bash, no tiene página propia.
    → help cd   (o man bash → /^SHELL BUILTIN COMMANDS)

  ✘ which cd   y no sale nada
    which solo busca programas en el PATH.   → type cd

  ✘ creer que ls es /usr/bin/ls
    En tu shell interactiva puede ser un alias (ls --color=auto).   → type ls

  ✘ perderte en info y no saber cómo salir
    → q sale; l vuelve al nodo anterior; t te lleva al principio

  ✘ abrir un NEWS.gz con cat y ver basura
    Está comprimido.   → zless, zcat o zgrep

  ✘ buscar /usr/share/doc/find   y no existir
    El paquete de find se llama findutils.   → dpkg -S /usr/bin/find

  ✘ una página de man de uutils sin el detalle que necesitás
    → info coreutils 'X invocation', o man gnuX

Machete:

  type cmd · type -t cmd · type -a cmd     qué es · una palabra · todos los lugares
  help · help cmd · help -d cmd            ayuda de builtins y keywords
  man bash → /^SHELL BUILTIN COMMANDS      todos los builtins en detalle
  info coreutils 'X invocation'            el nodo de X en el manual de GNU
  en info:  espacio  n  p  u  Enter  l  t  s  q  h
  info … | grep -A2 -- --opción            buscar en info sin abrirlo
  ls /usr/share/doc/PAQUETE/               README, NEWS, examples/
  zless · zcat · zgrep  archivo.gz         leer y buscar en comprimidos
  dpkg -S /ruta/al/programa                de qué paquete es
  dpkg -L paquete                          qué archivos instaló
  man -K palabra                           buscar en el texto de TODAS (lento)

Dónde leerlo:

  help help · help type        (sí: help tiene su propio help)
  info info                    el tutorial de info (o la tecla h adentro)
  man dpkg   →  /-S   /-L
  man zgrep

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() { : ; }

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="type: ¿qué es cada cosa?"
DEMO_CMD[1]='type cd tar if
type -t cd tar if "[["
type -a echo'
DEMO_TXT[1]="cd es un builtin, tar un archivo en /usr/bin, if una keyword. Con -t, una palabra
por cada uno. Con -a, todo lo que hay con ese nombre: echo existe como builtin Y como
programa (/usr/bin/echo), y bash usa el builtin porque lo encuentra primero."

DEMO_TIT[2]="por dentro: por qué cd tiene que ser un builtin"
DEMO_CMD[2]='pwd
bash -c "cd /tmp; pwd"
pwd
cd /tmp; pwd'
DEMO_TXT[2]="El bash -c es OTRO proceso: hizo cd a /tmp y mostró /tmp… pero al terminar, la
carpeta de este shell seguía igual (el segundo pwd). Un programa aparte solo puede
cambiar su propia carpeta. Por eso cd tiene que correr adentro del shell: el último
renglón, en el mismo shell, sí cambia."

DEMO_TIT[3]="help: la ayuda de los builtins"
DEMO_CMD[3]='man cd
help -d cd read type
help read | grep -- " -t"'
DEMO_TXT[3]="man cd no existe. help -d da la descripción de una línea de cada builtin (como
whatis). Y help se filtra igual que --help: con grep -- buscás una opción que empieza
con guion."

DEMO_TIT[4]="info: la cabecera de un nodo"
DEMO_CMD[4]='info coreutils "tac invocation" | head -n 14'
DEMO_TXT[4]="La primera línea te ubica: estás en el nodo 'tac invocation'; Next (tecla n) es el
de nl, Prev (tecla p) el de cat, y Up (tecla u) el capítulo 'Output of entire files'.
Después viene el texto, mucho más explicado que en man."

DEMO_TIT[5]="buscar en info sin abrirlo"
DEMO_CMD[5]='info coreutils "tac invocation" | grep -A3 -- "--before"
info coreutils "seq invocation" | grep -A2 -- "--equal-width"'
DEMO_TXT[5]="info, cuando su salida va a un pipe, imprime el nodo como texto plano: se puede
pasar por grep como cualquier otra cosa. Así respondés '¿qué hace -b de tac?' en un
segundo."

DEMO_TIT[6]="/usr/share/doc: lo que trae cada paquete"
DEMO_CMD[6]='ls /usr/share/doc/tar
zcat /usr/share/doc/tar/NEWS.gz | head -n 8
ls /usr/share/doc/cron/examples'
DEMO_TXT[6]="tar trae README, NEWS (comprimido) y la licencia. zcat lo leyó sin descomprimirlo
en el disco: arriba de todo, las novedades de la última versión. cron trae una
carpeta examples/ con scripts de ejemplo."

DEMO_TIT[7]="de qué paquete viene cada programa"
DEMO_CMD[7]='dpkg -S /usr/bin/tar
dpkg -S /usr/bin/find
dpkg -S "$(readlink -f /usr/bin/ls)"
dpkg -L findutils | grep doc'
DEMO_TXT[7]="tar viene del paquete tar, pero find viene de findutils: el nombre no siempre
coincide. ls es un enlace: siguiéndolo con readlink -f, aparece rust-coreutils (uutils).
dpkg -L lista todo lo que instaló un paquete; con grep doc, su documentación."

DEMO_TIT[8]="zgrep: buscar adentro de un .gz"
DEMO_CMD[8]='zgrep -c -i regex /usr/share/doc/grep/NEWS.gz
zgrep -i -m 3 "new option" /usr/share/doc/grep/NEWS.gz'
DEMO_TXT[8]="zgrep es grep para archivos comprimidos: -c cuenta las líneas que mencionan regex en
las novedades de grep, y el segundo muestra las primeras 3 que hablan de opciones
nuevas. Así averiguás desde qué versión existe algo."

DEMO_TIT[9]="which contra type"
DEMO_CMD[9]='which tar
which cd; echo "código de which: $?"
type cd'
DEMO_TXT[9]="which encontró tar (es un programa en el PATH), pero para cd no dijo nada y terminó
con error: no sabe de builtins. type, que es bash respondiendo, sabe de todo."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=respuesta
PASO_TXT[1]="Preguntale a bash qué es cd, con type. ¿Qué tipo de cosa es? (una palabra)"
PASO_RESP[1]='builtin|shell builtin|cd is a shell builtin|un builtin|interno|orden interna|comando interno|cd es una orden interna del shell'
PASO_AYUDA[1]="type cd te responde con una frase. La palabra clave es la última."
PASO_AYUDA2[1]="bash clasifica cada palabra que tipeás en cinco tipos: alias, keyword, function,
builtin o file. type te dice cuál es, porque es bash mismo el que responde. Para cd,
pensá: ¿es un programa en /usr/bin, o vive adentro de bash?"
PASO_SOL[1]='type -t cd'
PASO_OK[1]="builtin: cd vive adentro de bash. No es un programa aparte.
Tiene que ser así: un programa aparte es otro proceso, y solo podría cambiar SU carpeta,
no la de tu shell (demo 2).
Por eso man cd no encuentra nada. La ayuda de los builtins está en otro lado: el paso
siguiente."

PASO_TIPO[2]=uso
PASO_TXT[2]="Mirá la ayuda de cd con el comando que sirve para los builtins."
PASO_USO[2]='help +(-[a-z] +)?cd'
PASO_AYUDA[2]="El comando se llama justo así: ayuda, en inglés."
PASO_AYUDA2[2]="Los builtins no tienen página de man porque no son programas: son parte de bash.
bash trae su propio comando de ayuda para ellos, que funciona como un --help.
La forma:  ____ cd"
PASO_SOL[2]='help cd > /dev/null'
PASO_OK[2]="help cd: la sinopsis, la explicación y las opciones de cd. Fijate -P y -L: dicen
qué hacer con los enlaces simbólicos (lección de enlaces).
help sin nada lista todos los builtins y keywords. help -d te da la línea de
descripción de cada uno, como whatis.
help está en inglés: es de bash, no de uutils."

PASO_TXT[3]="read es el builtin que lee lo que el usuario tipea. Con help, encontrá la opción
de read que NO muestra en pantalla lo que se tipea (para pedir una contraseña) y
escribila en opcion.txt (por ejemplo: -x)."
PASO_AYUDA[3]="help read, y filtrá con grep. La palabra en inglés es echo: 'do not echo input'."
PASO_AYUDA2[3]="'Hacer eco' es mostrar en pantalla lo que se tipea. help read | grep -i echo te
deja la línea de la opción: la letra está a la izquierda. Y el grep no necesita --
porque echo no empieza con guion."
PASO_SOL[3]='echo -s > opcion.txt'
PASO_OK[3]="-s: 'do not echo input coming from a terminal'. Así se pide una contraseña en un
script:  read -s -p 'Clave: ' clave
-p muestra un mensaje antes de esperar, y -t pone un límite de segundos.
Lo encontraste con la misma técnica que --help: filtrar con grep por la palabra de lo
que querés."
verificar_3() {
    [ -f opcion.txt ] || { fail "existe opcion.txt" "un archivo" "no existe"; return; }
    check_eq "opcion.txt tiene la opción de read que no muestra lo tipeado" "-s" "$(tr -d ' \t\r\n' < opcion.txt)"
}

PASO_TIPO[4]=respuesta
PASO_TXT[4]="¿Y qué es if para bash? (una palabra, con type)"
PASO_RESP[4]='keyword|shell keyword|if is a shell keyword|palabra clave|palabra reservada|reservada'
PASO_AYUDA[4]="type if."
PASO_AYUDA2[4]="if no es un comando que se ejecuta: es parte de la gramática del lenguaje de bash,
como then, fi, for o while. type le pone un nombre a ese tipo."
PASO_SOL[4]='type -t if'
PASO_OK[4]="keyword: una palabra del lenguaje de bash, como then, fi, for, while o [[.
Las keywords tampoco tienen página de man propia, pero sí help:  help if  o  help for.
Y todo el lenguaje está explicado en man bash, en la sección SHELL GRAMMAR."

PASO_TIPO[5]=respuesta
PASO_TXT[5]="Ahora con type -t (la respuesta de UNA palabra): ¿qué es tar?"
PASO_RESP[5]='file|archivo|programa'
PASO_AYUDA[5]="type -t tar."
PASO_AYUDA2[5]="Con -t, type responde con una sola palabra en inglés, ideal para usar en un
script. tar es un programa que está en el disco, en una carpeta del PATH."
PASO_SOL[5]='type -t tar'
PASO_OK[5]="file: tar es un programa en el disco (/usr/bin/tar). Para los file, la ayuda es la
de siempre: man, --help e info.
type -t sirve en scripts:  [ \"\$(type -t docker)\" = file ] || echo 'no está instalado'
Y type -a te muestra todo lo que hay con un nombre, en el orden en que bash lo busca."

PASO_TIPO[6]=uso
PASO_RC_LIBRE[6]=1
PASO_TXT[6]="Abrí el nodo de tac en el manual de coreutils: info coreutils 'tac invocation'.
Adentro, probá: espacio (bajar), n (nodo siguiente), p (anterior), u (arriba), l
(volver) y q (salir)."
PASO_USO[6]='info .*tac'
PASO_AYUDA[6]="info, el nombre del manual (coreutils) y el nombre del nodo entre comillas."
PASO_AYUDA2[6]="info coreutils abre el manual entero de coreutils. Si le agregás el nombre de un
nodo entre comillas, entra directo a ese nodo. Casi todos los comandos tienen uno
llamado 'X invocation'. Arriba vas a ver la línea con Next, Prev y Up."
PASO_SOL[6]="info coreutils 'tac invocation' > /dev/null"
PASO_OK[6]="Estabas en el nodo 'tac invocation'. Con n fuiste al de nl (Next), con p al de cat
(Prev), con u al capítulo (Up), y l te devolvió adonde estabas.
Esa línea de arriba es tu mapa: si te perdés en info, mirala.
El nodo de tac explica cosas que su página de man de uutils no dice."

PASO_TXT[7]="En ese nodo de info: ¿qué opción de tac hace que el separador vaya ANTES de cada
registro, en vez de después? Escribila en info-opcion.txt (la corta o la larga)."
PASO_AYUDA[7]="Leé las opciones del nodo 'tac invocation', o filtralo con grep: la palabra en
inglés es before."
PASO_AYUDA2[7]="Cuando la salida de info va a un pipe, sale como texto plano:
info coreutils 'tac invocation' | grep -B2 -A3 -i before
Las opciones aparecen como '-b' y '--before', una debajo de la otra, con su
explicación abajo."
PASO_SOL[7]='echo --before > info-opcion.txt'
PASO_OK[7]="-b o --before: 'attach the separator to the beginning of the record'.
Lo encontraste en el manual de GNU, que es el que tiene la explicación larga. La opción
es la misma en la versión de uutils (probá tac --help).
info … | grep es la forma rápida de responder '¿qué opción hace X?' sin navegar."
verificar_7() {
    [ -f info-opcion.txt ] || { fail "existe info-opcion.txt" "un archivo" "no existe"; return; }
    local r; r=$(tr -d ' \t\r\n' < info-opcion.txt)
    case $r in
        -b|--before) pass "info-opcion.txt tiene la opción de tac" ;;
        *) fail "info-opcion.txt tiene la opción de tac" "la opción que pone el separador antes" "${r:-vacío}" ;;
    esac
}

PASO_TIPO[8]=respuesta
PASO_TXT[8]="El paquete cron trae ejemplos en /usr/share/doc/cron/examples. ¿Cuántos archivos hay
ahí? (un número)"
PASO_RESP[8]='@set -- /usr/share/doc/cron/examples/*; echo $#'
PASO_AYUDA[8]="ls de esa carpeta, y contá (o ls | wc -l)."
PASO_AYUDA2[8]="/usr/share/doc tiene una carpeta por paquete, con lo que el paquete trae de
documentación. examples/ es una subcarpeta con ejemplos. Listala y contá los
archivos."
PASO_SOL[8]='ls /usr/share/doc/cron/examples | wc -l'
PASO_OK[8]="Esos son los ejemplos que trae cron: scripts para revisar y explicar tus tareas
programadas.
Muchos paquetes traen examples/: configuraciones de muestra, scripts. Cuando man no
tiene ejemplos, es el siguiente lugar donde mirar.
ls -d /usr/share/doc/*/examples te lista todos los paquetes que traen ejemplos."

PASO_TXT[9]="El README de bash viene comprimido: /usr/share/doc/bash/README.gz. Guardá su
contenido, descomprimido, en leeme.txt (sin tocar el original)."
PASO_AYUDA[9]="Hay una versión de cat que lee archivos .gz directamente."
PASO_AYUDA2[9]="Los archivos .gz están comprimidos con gzip: cat te mostraría bytes ilegibles.
zcat los descomprime al vuelo y los escribe en stdout, sin crear ningún archivo ni
tocar el original. Lo demás es la redirección de siempre: > leeme.txt"
PASO_SOL[9]='zcat /usr/share/doc/bash/README.gz > leeme.txt'
PASO_OK[9]="leeme.txt tiene el README de bash, legible, y el .gz quedó como estaba.
zcat, zless y zgrep son cat, less y grep para archivos .gz: leen el comprimido sin que
tengas que descomprimirlo en el disco.
Con gunzip lo descomprimías en el lugar, pero necesitabas permiso de escritura en
/usr/share/doc (que no tenés)."
verificar_9() {
    [ -f leeme.txt ] || { fail "existe leeme.txt" "un archivo" "no existe"; return; }
    if cmp -s leeme.txt <(zcat /usr/share/doc/bash/README.gz 2>/dev/null); then
        pass "leeme.txt tiene el README descomprimido"
    elif gzip -t leeme.txt 2>/dev/null; then
        fail "leeme.txt tiene el README descomprimido" "texto legible" "sigue comprimido (es un .gz copiado)"
    else
        fail "leeme.txt tiene el README descomprimido" "el contenido de README.gz descomprimido" "otra cosa"
    fi
}

PASO_TIPO[10]=respuesta
PASO_TXT[10]="¿De qué PAQUETE viene el programa find? (el nombre del paquete)"
PASO_RESP[10]='@set -- $(dpkg -S "$(readlink -f "$(command -v find)")" 2>/dev/null); echo ${1%:}|@dpkg -S /usr/bin/find 2>/dev/null'
PASO_AYUDA[10]="dpkg -S con la ruta del programa. La ruta te la da type -P find (o command -v find)."
PASO_AYUDA2[10]="Cada archivo del sistema lo instaló algún paquete, y dpkg lleva la cuenta.
dpkg -S RUTA te dice cuál. La ruta de find la sacás con  type -P find , y después:
dpkg -S /usr/bin/find . Contesta 'paquete: ruta': el nombre del paquete va antes de
los dos puntos."
PASO_SOL[10]='dpkg -S /usr/bin/find'
PASO_OK[10]="findutils: el paquete no se llama igual que el comando. Por eso la documentación de
find está en /usr/share/doc/findutils, no en /usr/share/doc/find.
Con dpkg -L findutils ves todo lo que instaló: find, xargs, locate y sus páginas.
Esto también te dice qué paquete instalar en otra máquina: apt install findutils."

PASO_TIPO[11]=respuesta
PASO_TXT[11]="Sin descomprimirlo: ¿cuántas líneas de /usr/share/doc/grep/NEWS.gz mencionan la
palabra regex (sin importar mayúsculas)? (un número)"
PASO_RESP[11]='@zgrep -c -i regex /usr/share/doc/grep/NEWS.gz'
PASO_AYUDA[11]="zgrep es grep para .gz, y acepta las mismas opciones: -c cuenta, -i ignora
mayúsculas."
PASO_AYUDA2[11]="zgrep descomprime al vuelo y busca, como zcat | grep pero en un solo comando.
Las opciones son las de grep (lección de grep): -c cuenta las LÍNEAS que coinciden
y -i no distingue mayúsculas."
PASO_SOL[11]='zgrep -c -i regex /usr/share/doc/grep/NEWS.gz'
PASO_OK[11]="Esas son las líneas de las novedades de grep que hablan de regex, contadas sin
descomprimir nada.
El NEWS de un paquete sirve para saber desde qué versión existe una opción o por qué
algo cambió de comportamiento.
zgrep, zcat y zless: con eso, todo /usr/share/doc es tuyo."

cierre() {
    cat <<'EOF'
  1. ¿Por qué cd no tiene página de man? ¿Dónde está su ayuda?
  2. ¿Qué te dice type, y por qué conviene preguntarlo antes de buscar ayuda? ¿En qué
     se diferencia de which?
  3. ¿Cómo te movés en info: qué es un nodo, y qué hacen n, p, u, l y q?
  4. ¿Qué hay en /usr/share/doc/PAQUETE, y cómo leés un archivo .gz sin
     descomprimirlo?
  5. ¿Cómo averiguás de qué paquete viene un programa, y para qué te sirve saberlo?
EOF
}
