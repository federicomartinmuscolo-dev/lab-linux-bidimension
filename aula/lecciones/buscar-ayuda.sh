# Lección del Aula · buscar ayuda: --help, man, whatis y apropos (desbloquea "buscar-ayuda")
# Versión 3: la lección corta (~30 min). Teoría por partes, demos "por dentro", pista en dos niveles.
LECCION_ID=buscar-ayuda
LECCION_VERSION=3
LECCION_TITULO="Buscar ayuda: --help, man, whatis y apropos"
LECCION_ATOMO=buscar-ayuda
LECCION_MINUTOS=30
LECCION_COMANDOS="man apropos whatis less grep"

POEMA='Caminante, son tus huellas
el camino y nada más;
caminante, no hay camino,
se hace camino al andar.'

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: la documentación no se lee, se BUSCA"
teoria_1() {
    cat <<'EOF'
Si alguna vez abriste man y te agotaste leyendo, no es tu culpa: una página de man
no está hecha para leerse de arriba abajo. Es una REFERENCIA, como un diccionario:
buscás la palabra, leés ese párrafo y lo cerrás.

La ayuda viene en capas, de la más corta a la más larga:

   cmd --help          el resumen: las opciones en una pantalla  segundos
   man cmd             la referencia completa de UN comando      minutos
   info cmd · /usr/share/doc/   el manual largo y los README    lección de más ayuda

   y para cuando no sabés ni el NOMBRE del comando:
   apropos palabra     busca comandos por su descripción
   whatis cmd          la descripción de una línea de cmd

Qué usar:
   ¿no sabés el nombre?      →  apropos palabra       ("¿qué comando numera líneas?")
   ¿buscás una opción?       →  cmd --help | grep palabra,  o  man cmd  y  /palabra
   ¿querés un ejemplo?       →  man cmd  y  /^EXAMPLES

Un detalle de tu VM: Ubuntu 26.04 trae coreutils en Rust (uutils), y su --help te
habla en ESPAÑOL, mientras que man, whatis y apropos están en INGLÉS. Buscás "tamaño"
en uno y "size" en el otro (LANG=C ls --help: todo en inglés).

En el examen LFCS no hay internet: hay man, --help e info.
EOF
}

TEORIA_TIT[2]="--help: la ayuda corta, y cómo no leerla entera"
teoria_2() {
    cat <<'EOF'
Casi todo comando acepta --help: imprime el uso y la lista de opciones, y termina.

   $ ls --help | wc -l
   170                         ← 170 líneas: no se lee, se filtra

El patrón de todos los días: pasarlo por grep (lección de ver archivos: la tubería)
con la palabra de lo que querés hacer:

   ls --help | grep -i tamaño          ¿cómo ordeno por tamaño?
   ls --help | grep -- -C              ¿qué hace -C?

   -i    sin distinguir mayúsculas
   --    "acá terminan las opciones de grep": sin eso, grep creería que -C es suya
   -B1   muestra también la línea de ARRIBA: la opción suele estar una línea antes
         que su descripción  (-A1: la de abajo)

   O la ayuda entera en less, para buscar adentro:  ls --help | less  y  /tamaño

Leer una línea de --help:

   -S                    Ordenar por tamaño de archivo, el más grande primero.
   -c, --bytes <[-]NUM>  mostrar los primeros NÚM bytes de cada archivo
   └ corta ┘ └ larga ┘ └ lo que va después, si lleva un valor ┘

   La corta (-c) y la larga (--bytes) son la misma opción.

Demo 1: --help filtrado, en los dos idiomas.
EOF
}

TEORIA_TIT[3]="Una página de man por dentro, y moverte sin leerla: buscar con /"
teoria_3() {
    cat <<'EOF'
Todas las páginas de man tienen las mismas secciones, en el mismo orden:

   NAME          el nombre y la descripción de una línea (lo que muestra whatis)
   SYNOPSIS      cómo se escribe: [ ] opcional · ... se repite · MAYÚSCULAS lo
                 reemplazás vos (cp [OPTION]... SOURCE... DIRECTORY)
   DESCRIPTION   qué hace, y casi siempre las opciones, cada una con su párrafo
   EXAMPLES      ejemplos listos para copiar (¡no todas la tienen!)
   SEE ALSO      páginas relacionadas: el siguiente lugar donde buscar

man te la muestra con less, así que se mueve con sus teclas (lección de ver archivos):
   /palabra Enter  buscar · n / N  siguiente / anterior · espacio / b · g / G · q

Las búsquedas que más rinden:
   /tamaño /size      la PALABRA de lo que querés hacer (en inglés, en man)
   /^ *-S             la línea donde se DEFINE -S (al principio, con espacios antes),
                      no las mil veces que se la menciona
   /-newer            una opción larga o rara: casi siempre la encontrás de una
   /^EXAMPLES         saltar a los ejemplos (^ para que sea el título)

   La primera coincidencia muchas veces no es la definición: n hasta que aparezca la
   línea que EMPIEZA con la opción y tiene su párrafo abajo.

Sin abrir la página:  man find | grep -n -- -newer   (en qué líneas aparece)

Las páginas de uutils son cortas y no traen EXAMPLES; las GNU (find, grep, tar, sed)
sí. Las versiones GNU de coreutils están instaladas como gnu…: man gnucp (demo 8).

Demos 3, 7 y 9: dos SYNOPSIS, buscar sin abrir la página, y EXAMPLES.
EOF
}

TEORIA_TIT[4]="Secciones, whatis y apropos"
teoria_4() {
    cat <<'EOF'
El manual está dividido en SECCIONES numeradas. La misma palabra puede tener una
página en varias:

   1   comandos del usuario             ls, tar, passwd (el comando)
   5   formatos de archivo              passwd (el archivo /etc/passwd), fstab, crontab
   8   comandos de administración       useradd, mount (suelen pedir root)
   7   conceptos                        glob (comodines), regex, signal

   man passwd        abre la PRIMERA que encuentra: la 1, el comando
   man 5 passwd      la de la sección 5: el FORMATO del archivo /etc/passwd
   passwd(5)         así nombran las páginas a otra: el número es la sección

whatis cmd: ¿qué es esto?   (= man -f)
   $ whatis passwd
   passwd (1)    - change user password
   passwd (5)    - the password file

apropos palabra: ¿qué comando hace esto?   (= man -k)
   $ apropos reverse
   rev (1)       - reverse lines characterwise
   tac (1)       - Write each file to standard output, last line first.

   ⚠ apropos NO busca en el texto de las páginas: solo en la descripción de una línea.
     · las palabras van en INGLÉS: reverse, number, compress, user, disk…
     · si no encuentra nada, probá sinónimos o una palabra más corta
   apropos -s 1 palabra   solo la sección 1 · apropos -a number line  las dos palabras

Demos 4, 5 y 6: las secciones, apropos, y lo que apropos no ve.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
  ✘ abrir man y leer de arriba abajo            → /palabra, n, leés el párrafo, q
  ✘ man passwd   para los campos de /etc/passwd: abre la 1   → man 5 passwd
  ✘ apropos "cómo comprimir"   y "nada apropiado": va en inglés  → apropos compress
  ✘ ls --help | grep size   en tu VM: el --help está en español  → grep -i tamaño
  ✘ ls --help | grep -C   y grep se queja        → grep -- -C
  ✘ man cd   y "No manual entry": cd es parte de bash   → help cd (lección de más ayuda)

Machete:
  cmd --help | grep -i palabra · cmd --help | less · LANG=C cmd --help
  man cmd · man 5 archivo · whatis cmd · apropos palabra (-s 8 · -a p1 p2)
  en man:  /palabra  n  N  g  G  espacio  b  q

Dónde leerlo (sí, con lo que aprendiste hoy):

  man man      →  /^ *1 +Executable   la tabla de secciones   ·   /-k  /-f
  man apropos  →  /-a  /-s            ·   man less  →  /^ *\/pattern

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    printf '%s\n' "$POEMA" > poema.txt
}

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="--help filtrado, en los dos idiomas"
DEMO_CMD[1]='ls --help | wc -l
ls --help | grep -iE -B1 "tamaño|by file size"
LANG=C ls --help | grep -i -B1 "by file size"
ls --help | grep -- " -C"'
DEMO_TXT[1]="Unas 170 líneas que nadie va a leer enteras. Con grep aparecen solo las que
hablan de tamaño; -B1 suma la línea de arriba, donde suele estar la opción. Con
LANG=C, la misma ayuda en inglés. Y para buscar una opción que empieza con guion,
grep -- (si no, grep cree que -C es suya)."

DEMO_TIT[2]="por dentro: man muestra un archivo comprimido"
DEMO_CMD[2]='man -w ls
man -P cat ls | head -n 8'
DEMO_TXT[2]="man -w dice dónde está la página: un archivo .gz en /usr/share/man/man1/ (la
carpeta de la sección 1), escrito en un lenguaje de formato viejo (roff). man lo
descomprime, lo formatea y te lo muestra con less (el .gz por dentro: lección de más ayuda).
Con -P cat, sin less: texto plano, que podés pasar por grep."

DEMO_TIT[3]="dos SYNOPSIS: GNU y uutils"
DEMO_CMD[3]='man gnucp | grep -A4 "^SYNOPSIS"
man mkdir | grep -A3 "^SYNOPSIS"'
DEMO_TXT[3]="La de cp (GNU) tiene tres líneas: tres formas de usarlo. [OPTION]... son opciones
opcionales y repetibles; SOURCE... uno o varios orígenes. La de mkdir (uutils) dice
lo mismo de otra forma: [-p|--parents] es una opción opcional, con su forma corta y
la larga, y <dirs> es lo que reemplazás."

DEMO_TIT[4]="las secciones: el mismo nombre, varias páginas"
DEMO_CMD[4]='whatis passwd
man -w passwd
man -w 5 passwd
whatis crontab glob'
DEMO_TXT[4]="passwd tiene página en la sección 1 (el comando), en la 1ssl (de OpenSSL) y en la 5
(el formato del archivo). man sin número elige la primera; man 5 passwd, la del
archivo. crontab también tiene comando (1) y formato (5); glob está en la 7, la de
los conceptos."

DEMO_TIT[5]="apropos: buscar el comando por lo que hace"
DEMO_CMD[5]='apropos reverse
apropos -s 1 reverse
apropos -a number line
apropos "^tac"'
DEMO_TXT[5]="apropos reverse trae todo lo que tenga 'reverse' en la descripción, de todas las
secciones (las de la 3 son para programadores). -s 1 deja solo los comandos. -a pide
que estén las DOS palabras. Y como es una regex, ^tac son las que empiezan con tac:
ahí aparece también gnutac, la versión GNU."

DEMO_TIT[6]="por dentro: apropos solo ve la descripción de una línea"
DEMO_CMD[6]='apropos "last line first"
apropos "newer than"
man -P cat find | grep -c -- "-newer"'
DEMO_TXT[6]="'last line first' está en la descripción de tac: la encuentra. 'newer than' no está
en NINGUNA descripción, aunque la página de find la nombra muchas veces (el grep lo
cuenta). apropos busca en una base con las líneas de NAME, no adentro de las
páginas. Por eso, palabras cortas y en inglés."

DEMO_TIT[7]="buscar una opción sin abrir la página"
DEMO_CMD[7]='man -P cat find | grep -n -- "-newer "
man -P cat find | grep -A3 -- "^ *-newer reference"'
DEMO_TXT[7]="El primero dice en qué líneas aparece -newer: varias menciones, y una sola donde
empieza la línea con la opción (la definición). El segundo busca justo esa línea
con ^ y espacios, y muestra su párrafo. Es lo mismo que hacés adentro de man con
/^ *-newer."

DEMO_TIT[8]="uutils y GNU: dos versiones del mismo comando"
DEMO_CMD[8]='whatis tac gnutac
tac --help | head -n 4'
DEMO_TXT[8]="tac es la de uutils (la que corre por defecto) y gnutac la de GNU: las dos hacen lo
mismo. La de uutils tiene la ayuda en español. Y el manual largo de GNU está en info
coreutils: ahí, cada comando tiene su nodo 'X invocation' con todo explicado (la
lección de más ayuda te enseña a moverte en info)."

DEMO_TIT[9]="la sección EXAMPLES"
DEMO_CMD[9]='man find | grep -A16 "^EXAMPLES"
man -P cat tac | grep -c "^EXAMPLES"'
DEMO_TXT[9]="find trae ejemplos explicados, cada uno con su comando listo ($ find …). La de tac
(uutils) no tiene sección EXAMPLES: el grep cuenta 0. Cuando no hay ejemplos en man,
los buscás en info o en /usr/share/doc (lección de más ayuda)."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=uso
PASO_TXT[1]="Buscá en la ayuda corta de ls cómo ordenar por tamaño, SIN leerla entera:
pasá ls --help por grep. (En tu VM está en español: buscá tamaño. En inglés sería
size.)"
PASO_USO[1]='ls +--help.*\|.*grep'
PASO_AYUDA[1]="ls --help imprime la ayuda en stdout, así que la podés filtrar con un pipe. grep
-i busca la palabra sin importar mayúsculas."
PASO_AYUDA2[1]="La salida de ls --help son 170 líneas. El pipe se las pasa a grep, que deja
solo las que tienen la palabra. Como la opción suele estar en la línea de arriba de
su descripción, -B1 te muestra también esa. La forma:  ls --help | grep -i -B1 ___"
PASO_SOL[1]='ls --help | grep -i -B1 tamaño'
PASO_OK[1]="Ahí está: entre las líneas que hablan de tamaño aparece la opción que ordena por
tamaño (fijate cuál es la letra, en la línea de arriba de la descripción).
De 170 líneas pasaste a leer 4. Así se usa --help: se filtra, no se lee.
En inglés, en otra máquina:  LANG=C ls --help | grep -i size"

PASO_TXT[2]="Escribí en opcion.txt la opción de ls que ordena por tamaño, el más grande primero
(solo la opción, por ejemplo -x)."
PASO_AYUDA[2]="Es la que encontraste en el paso 1. Ojo con las mayúsculas: en las opciones, -s
y -S son DISTINTAS."
PASO_AYUDA2[2]="En la salida del paso 1, la línea 'Ordenar por tamaño de archivo, el más grande
primero' es la descripción; la opción está en la línea de arriba, a la izquierda. Una
sola letra, en mayúscula. Escribila con echo:  echo ___ > opcion.txt"
PASO_SOL[2]='echo -S > opcion.txt'
PASO_OK[2]="-S, en mayúscula. ls -lS te lista los archivos del más grande al más chico.
La mayúscula importa: -s (minúscula) es otra opción, que muestra el tamaño en bloques.
Las opciones distinguen mayúsculas siempre.
La forma larga equivalente es --sort=size: más larga, pero imposible de confundir."
verificar_2() {
    [ -f opcion.txt ] || { fail "existe opcion.txt" "un archivo" "no existe"; return; }
    local r; r=$(tr -d ' \t\r\n' < opcion.txt)
    case $r in
        -S|--sort=size) pass "opcion.txt tiene la opción que ordena por tamaño" ;;
        -s) fail "opcion.txt tiene la opción que ordena por tamaño" "la opción de ordenar" "-s, que es OTRA opción (ojo con la mayúscula)" ;;
        *)  fail "opcion.txt tiene la opción que ordena por tamaño" "la opción de ordenar por tamaño" "${r:-vacío}" ;;
    esac
}

PASO_TIPO[3]=respuesta
PASO_TXT[3]="¿En qué sección está la página que describe el FORMATO del archivo /etc/passwd?
(un número)"
PASO_RESP[3]='5|cinco'
PASO_AYUDA[3]="Mirá la salida de whatis del paso anterior: ¿cuál dice 'the password file'?"
PASO_AYUDA2[3]="Cada sección del manual tiene un tema: la 1 son los comandos del usuario, la 5
los formatos de archivo, la 8 la administración. Un archivo como /etc/passwd tiene
su formato descrito en la sección de los formatos."
PASO_SOL[3]='echo 5'
PASO_OK[3]="Sección 5: los formatos de archivo. Ahí también están fstab(5), crontab(5),
hosts(5) y shadow(5).
man passwd, sin número, abre la PRIMERA sección que encuentra: la 1, el comando. Por
eso, para el archivo, hay que pedir la 5.
La tabla de secciones completa está en  man man  →  /^ *1 +Executable"

PASO_TIPO[4]=uso
PASO_TXT[4]="Abrí la página de la sección 5 de passwd. Adentro, probá: espacio (bajar), b
(subir), /fields y Enter (buscar), n (siguiente), q (salir)."
PASO_USO[4]='man( .*)? (-s *)?5 +passwd|man .*passwd\.5|man .*passwd\(5\)'
PASO_AYUDA[4]="man SECCIÓN NOMBRE. La sección va ANTES del nombre."
PASO_AYUDA2[4]="Sin número, man abre la primera página que encuentra con ese nombre (la del
comando). Con el número delante, abre la de esa sección. Adentro estás en less: las
teclas de movimiento y búsqueda son las de la parte 4 de la teoría. La forma:
man _ passwd"
PASO_SOL[4]='man -P cat 5 passwd > /dev/null'
PASO_OK[4]="Ahí estaba el formato de /etc/passwd: qué es cada campo, separado por dos puntos.
Si buscaste /fields, caíste directo en la frase que dice cuántos son. Eso es buscar:
no hace falta leer lo de arriba.
q sale; si te perdiste, h te muestra todas las teclas de less."

PASO_TIPO[5]=respuesta
PASO_TXT[5]="Según man 5 passwd, ¿cuántos campos separados por ':' tiene cada línea de
/etc/passwd? (un número)"
PASO_RESP[5]='7|siete'
PASO_AYUDA[5]="Buscá adentro de la página: /fields  (o /colon). La frase lo dice con palabras,
en inglés."
PASO_AYUDA2[5]="No leas desde arriba: abrí man 5 passwd, escribí /fields y Enter. La primera
coincidencia está en la frase que describe el archivo: 'one line for each user
account, with … fields delimited by colons'. El número está escrito en letras, en
inglés."
PASO_SOL[5]='echo 7'
PASO_OK[5]="Siete: 'with seven fields delimited by colons'. Abajo de esa frase, la página
describe cada uno: usuario, contraseña (x), UID, GID, descripción, home y shell.
Es el mismo /etc/passwd que cortaste con cut -d: en la lección de cut y tr: ahí lo
usaste, acá está la fuente.
Lo encontraste con una búsqueda de una palabra, sin leer la página."

PASO_TXT[6]="Hay un comando que escribe las líneas de un archivo AL REVÉS: la última primero.
Encontralo con apropos (no vale adivinar: las palabras van en inglés, como reverse
o last) y escribí su nombre en comando.txt"
PASO_AYUDA[6]="apropos PALABRA busca comandos por su descripción de una línea. Probá con
reverse, o con 'last line'."
PASO_AYUDA2[6]="apropos no busca adentro de las páginas: busca en la descripción corta de cada
una, en inglés. 'reverse' trae varias cosas (también de la sección 3, para
programadores): -s 1 deja solo los comandos. La descripción que buscás habla de
escribir cada archivo con la última línea primero."
PASO_SOL[6]='apropos -s 1 reverse > /dev/null 2>&1; echo tac > comando.txt'
PASO_OK[6]="tac: 'cat' al revés. Su descripción dice 'last line first'.
apropos lo encontró por una palabra de su descripción, aunque no sabías cómo se
llamaba. Esa es la forma de descubrir comandos que nunca viste.
Si apropos dice 'nada apropiado', probá un sinónimo o una palabra más corta, siempre
en inglés."
verificar_6() {
    [ -f comando.txt ] || { fail "existe comando.txt" "un archivo" "no existe"; return; }
    local r; r=$(tr -d ' \t\r\n' < comando.txt)
    case $r in
        tac|gnutac|rust-tac) pass "comando.txt tiene el comando que escribe al revés" ;;
        *) fail "comando.txt tiene el comando que escribe al revés" "el nombre de un comando" "${r:-vacío}" ;;
    esac
    if usado 'apropos|man +-k|whatis'; then pass "lo buscaste con apropos (o man -k)"; else fail "lo buscaste con apropos (o man -k)" "un apropos en tu historial" "no lo veo"; fi
}

PASO_TXT[7]="Con apropos, encontrá el comando que NUMERA las líneas de un archivo, y usalo
para guardar en numerado.txt el contenido de poema.txt con sus líneas numeradas."
PASO_AYUDA[7]="apropos con una palabra en inglés: number. Y después, el comando que encuentres
con poema.txt y > numerado.txt."
PASO_AYUDA2[7]="apropos number trae muchísimo (number es una palabra común). Afiná: -s 1 para
solo comandos, o -a number line para que estén las dos palabras. Va a aparecer uno de
dos letras cuya descripción es 'Number lines of files'. Usalo como cualquier
filtro: COMANDO poema.txt > numerado.txt"
PASO_SOL[7]='nl poema.txt > numerado.txt'
PASO_OK[7]="nl ('number lines') numeró las cuatro líneas del poema.
apropos -a number line te lo daba entre muy pocos resultados: dos palabras afinan
mucho más que una.
cat -n hace algo parecido, pero nl tiene opciones propias (por ejemplo, qué líneas
numerar): man nl, y buscá /-b."
verificar_7() {
    check_contenido "numerado.txt tiene el poema con las líneas numeradas" numerado.txt "$(nl <<< "$POEMA")"$'\n'
}

PASO_TXT[8]="En man find, buscá con / la opción que encuentra archivos modificados MÁS
RECIENTEMENTE que otro archivo que le das de referencia. Escribila en opcion-find.txt
(por ejemplo: -algo)."
PASO_AYUDA[8]="La palabra en inglés es newer. Adentro de man find:  /newer  y n hasta que
aparezca la línea que EMPIEZA con la opción."
PASO_AYUDA2[8]="man find es largo: no lo leas. /newer y Enter salta a la primera mención; con n
vas a las siguientes. La definición es la línea que empieza con la opción (con
espacios adelante) y tiene su párrafo abajo: si buscás /^ *-newer vas casi directo.
La opción tiene un guion y una palabra."
PASO_SOL[8]='echo -newer > opcion-find.txt'
PASO_OK[8]="-newer ARCHIVO: la última modificación del archivo es más reciente que la
del archivo de referencia.
Lo encontraste en una página de más de mil líneas buscando una palabra. Con n
pasaste por las menciones hasta la definición.
Cerca vas a ver parientes: -anewer, -cnewer, -newerXY. Así se descubren opciones:
la que buscás te muestra las vecinas."
verificar_8() {
    [ -f opcion-find.txt ] || { fail "existe opcion-find.txt" "un archivo" "no existe"; return; }
    check_eq "opcion-find.txt tiene la opción de find" "-newer" "$(tr -d ' \t\r\n' < opcion-find.txt)"
}

PASO_TXT[9]="La página de find tiene una sección EXAMPLES. Buscala (/^EXAMPLES) y copiá en
ejemplo.txt el PRIMER comando de ejemplo: la primera línea que empieza con \$ find
(sin el \$ del principio)."
PASO_AYUDA[9]="Adentro de man find:  /^EXAMPLES . El primer ejemplo tiene una explicación y,
abajo, el comando. Podés copiarlo con el mouse, o sacarlo con grep."
PASO_AYUDA2[9]="/^EXAMPLES salta al título (el ^ evita caer en las menciones de la palabra).
Debajo hay un subtítulo, una explicación y una línea que empieza con \$ find: ese es
el comando. Lo más simple: copiarlo con el mouse y pegarlo en ejemplo.txt (con nano).
Con comandos:  man find | grep -m1 '\$ find' > ejemplo.txt   (cuando la salida de man va
a un pipe, sale como texto plano; grep -m1: solo la PRIMERA línea que coincide; \\\$
porque para grep un \$ solo es 'fin de línea'). El \$ y los espacios del principio
no importan: el paso los ignora."
PASO_SOL[9]="man find | grep -m1 '\\\$ find' > ejemplo.txt"
PASO_OK[9]="Ese es el primer ejemplo: buscar los archivos core en /tmp y borrarlos con xargs.
El segundo ejemplo es el mismo con -print0 y xargs -0, la versión segura que viste en
la lección de find: la documentación ya te lo explicaba.
Las secciones EXAMPLES son lo más útil de man cuando existen. /^EXAMPLES es una de
las búsquedas que más vas a usar."
verificar_9() {
    [ -f ejemplo.txt ] || { fail "existe ejemplo.txt" "un archivo" "no existe"; return; }
    local esp tiene
    esp=$(man -P cat find 2>/dev/null | col -b | grep -m1 '\$ find' | sed 's/^[[:space:]]*\$ //' | tr -s ' \t' ' ' | sed 's/ *$//')
    tiene=$(head -n 1 ejemplo.txt | sed 's/^[[:space:]]*\$*[[:space:]]*//' | tr -s ' \t' ' ' | sed 's/ *$//')
    check_eq "ejemplo.txt tiene el primer comando de EXAMPLES" "$esp" "$tiene"
}

cierre() {
    cat <<'EOF'
  1. ¿Qué hacés primero si no sabés el NOMBRE del comando? ¿Y si sabés el comando
     pero no la opción?
  2. ¿Por qué  apropos "newer than"  no encuentra nada, aunque find tiene -newer?
  3. ¿Qué significan [ ], los tres puntos y las MAYÚSCULAS en una SYNOPSIS?
  4. ¿Cómo encontrás una opción adentro de man sin leer la página entera? ¿Qué
     teclas usás?
  5. ¿Por qué  man passwd  no te muestra el formato de /etc/passwd? ¿Qué escribís?
EOF
}
