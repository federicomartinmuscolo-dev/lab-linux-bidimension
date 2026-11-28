# Lección del Aula · buscar ayuda: --help, man, whatis y apropos (desbloquea "buscar-ayuda")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
LECCION_ID=buscar-ayuda
LECCION_VERSION=2
LECCION_TITULO="Buscar ayuda: --help, man, whatis y apropos"
LECCION_ATOMO=buscar-ayuda
LECCION_MINUTOS=50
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
no está hecha para leerse de arriba abajo. Es una REFERENCIA, como un diccionario.
Nadie lee un diccionario entero: buscás la palabra, leés ese párrafo y lo cerrás.

La habilidad que se entrena acá no es "leer man": es saber DÓNDE buscar y QUÉ
palabra escribir para llegar al párrafo justo en un minuto.

Linux tiene la ayuda en capas, de la más corta a la más larga:

   cmd --help          el resumen: las opciones en una pantalla  segundos
   man cmd             la referencia completa de UN comando      minutos
   info cmd            el manual entero, como un libro (GNU)     lección de más ayuda
   /usr/share/doc/     README, ejemplos, novedades del paquete   lección de más ayuda

   y para cuando no sabés ni el NOMBRE del comando:
   apropos palabra     busca comandos por su descripción
   whatis cmd          la descripción de una línea de cmd

Qué usar según lo que te falta:

   ¿Sabés el nombre del comando?
      NO  →  apropos palabra       ("¿qué comando numera líneas?")
      SÍ  →  ¿buscás una opción?
                SÍ  →  cmd --help | grep palabra      (lo más rápido)
                       o  man cmd  y adentro  /palabra
                NO, quiero entender cómo funciona  →  man cmd (DESCRIPTION),
                       después info cmd
             ¿querés un ejemplo?  →  man cmd y  /^EXAMPLES , o /usr/share/doc

Un detalle de tu VM que vas a ver todo el tiempo: Ubuntu 26.04 trae coreutils en
Rust (uutils), y su --help te habla en ESPAÑOL, mientras que man, whatis y apropos
están en INGLÉS. Así que buscás "tamaño" en uno y "size" en el otro. Si querés todo
en inglés:  LANG=C ls --help .

En el examen LFCS no hay internet ni Claude: hay man, --help e info. Esta lección y
la siguiente son, en serio, de las más útiles de todo el lab.
EOF
}

TEORIA_TIT[2]="--help: la ayuda corta, y cómo no leerla entera"
teoria_2() {
    cat <<'EOF'
Casi todo comando acepta --help: imprime el uso y la lista de opciones, y termina.

   $ ls --help | wc -l
   170                         ← 170 líneas: no se lee, se filtra

La salida de --help va a stdout (lección de redirecciones): se puede pasar a un pipe.
El patrón de todos los días es buscar con grep la palabra de lo que querés hacer:

   ls --help | grep -i tamaño          ¿cómo ordeno por tamaño?
   ls --help | grep -i size            lo mismo, en inglés
   tar --help | grep -- -C             ¿qué hace -C?

   -i    sin distinguir mayúsculas
   --    "acá terminan las opciones de grep": sin eso, grep creería que -C es una
         opción SUYA. Siempre que el patrón empieza con guion: grep -- -patrón
   -A2   muestra también las 2 líneas de abajo (muchas opciones siguen en la línea
         siguiente)

   $ ls --help | grep -i -A1 tamaño
   ...
          Ordenar por tamaño de archivo, el más grande primero.

   La línea de la opción suele estar ARRIBA de la descripción: con -B1 ves la de
   arriba. O pasala por less y buscá adentro:  ls --help | less  y  /tamaño

Algunos programas imprimen --help en stderr en vez de stdout. Si el grep no filtra
nada y todo sale igual en pantalla, es eso:   cmd --help 2>&1 | grep palabra

Leer una línea de --help:

   -S                    Ordenar por tamaño de archivo, el más grande primero.
   -t                    Ordenar por tiempo de modificación…
   -c, --bytes <[-]NUM>  mostrar los primeros NÚM bytes de cada archivo
   └ corta ┘ └ larga ┘ └ lo que va después, si lleva un valor ┘

   La forma corta (-c) y la larga (--bytes) son la misma opción. La larga es más
   fácil de recordar y de leer en un script.

Demo 1: --help filtrado, en los dos idiomas.
EOF
}

TEORIA_TIT[3]="Anatomía de una página de man (y la SYNOPSIS)"
teoria_3() {
    cat <<'EOF'
Todas las páginas de man tienen las mismas secciones, en el mismo orden. Saber eso
te deja saltar directo a la que necesitás:

   NAME          el nombre y la descripción de una línea (lo que muestra whatis)
   SYNOPSIS      cómo se escribe el comando: qué va y en qué orden
   DESCRIPTION   qué hace, explicado
   OPTIONS       cada opción con su párrafo (a veces adentro de DESCRIPTION)
   EXAMPLES      ejemplos listos para copiar (¡no todas la tienen!)
   EXIT STATUS   qué significa cada código de salida (lección de diff)
   FILES         archivos que usa (configuraciones, por ejemplo)
   SEE ALSO      páginas relacionadas: el siguiente lugar donde buscar

El orden para leer, cuando no sabés nada del comando:
   NAME → SYNOPSIS → buscar la opción → EXAMPLES → SEE ALSO. DESCRIPTION, si hace falta.

La SYNOPSIS tiene una notación propia. En las páginas GNU (las clásicas):

   cp [OPTION]... SOURCE... DIRECTORY

   [ ]          lo que está entre corchetes es OPCIONAL
   ...          se puede REPETIR: SOURCE... = uno o varios orígenes
   MAYÚSCULAS   (o subrayado) es algo que REEMPLAZÁS vos: SOURCE es "un archivo
                tuyo", no la palabra SOURCE
   a|b          una cosa O la otra
   lo demás     se escribe tal cual

   Las páginas de uutils escriben distinto la misma idea:

   mkdir [-m|--mode] [-p|--parents] [-v|--verbose] … <dirs>
         └ corta|larga, opcional ┘                    └ <...> = lo que reemplazás

Varias líneas de SYNOPSIS son varias FORMAS de usar el comando:
   cp [OPTION]... [-T] SOURCE DEST            copiar UNO con otro nombre
   cp [OPTION]... SOURCE... DIRECTORY         copiar varios ADENTRO de una carpeta
   cp [OPTION]... -t DIRECTORY SOURCE...      lo mismo, con el destino primero (-t)

   ¿Te suena? La regla del destino (lección de crear y copiar), en la SYNOPSIS.

Las páginas de uutils son más cortas y no traen EXAMPLES. Las de GNU (find, grep,
tar, sed) son largas y completas. Y las versiones GNU de coreutils también están
instaladas, con el prefijo gnu: man gnucp, man gnuls (demo 8).

Demo 3: dos SYNOPSIS, GNU y uutils.
EOF
}

TEORIA_TIT[4]="Moverte adentro de man sin leerlo: buscar con /"
teoria_4() {
    cat <<'EOF'
man te muestra la página con el programa less. Todo lo que sirve para moverte es de
less, y con estas teclas alcanza:

   /palabra   Enter    busca HACIA ABAJO (es una regex, como en grep)
   n                   la siguiente coincidencia        N    la anterior
   espacio · b         una pantalla abajo · arriba
   g · G               al principio · al final
   q                   salir
   h                   la ayuda de less (todas las teclas)

La búsqueda es el 90 % del trabajo. Las búsquedas que más rinden:

   /tamaño /size      la PALABRA de lo que querés hacer (en inglés, en man)
   /^ *-S             la OPCIÓN -S al principio de una línea: así se escribe la línea
                      donde se define, y no las mil veces que se la menciona
                      (^ principio de línea, ' *' espacios, después -S)
   /-newer            una opción larga o rara: casi siempre la encontrás de una
   /^EXAMPLES         saltar a los ejemplos (^ para que sea el título)
   /^SEE ALSO         las páginas relacionadas

   La primera coincidencia muchas veces no es la definición: apretá n hasta que
   aparezca la línea que EMPIEZA con la opción y tiene su párrafo abajo.

   Por defecto la búsqueda distingue mayúsculas. Si querés que no, escribí -i dentro
   de less (y Enter): cambia el modo. O abrí man con  man -P 'less -i' cmd .

Buscar SIN abrir man, desde la terminal:

   man find | grep -n -- -newer           en qué líneas aparece (y cuántas veces)
   man -P cat find | less                 lo mismo, pero como texto plano

   Útil para responder rápido "¿existe esta opción?". Para entenderla, mejor abrir
   la página y leer el párrafo entero.

Una sesión típica, en 30 segundos:
   man find   →   /-newer   →   n, n…   →   leés el párrafo   →   q

Demos 7 y 9: buscar una opción sin abrir la página, y la sección EXAMPLES.
EOF
}

TEORIA_TIT[5]="Secciones, whatis y apropos"
teoria_5() {
    cat <<'EOF'
El manual está dividido en SECCIONES numeradas. La misma palabra puede tener una
página en varias:

   1   comandos del usuario             ls, tar, passwd (el comando)
   5   formatos de archivo              passwd (el archivo /etc/passwd), fstab, crontab
   8   comandos de administración       useradd, mount, shutdown (suelen pedir root)
   7   conceptos y convenciones         glob (comodines), regex, signal
   2 y 3   para programadores            llamadas al sistema y funciones de C

   man passwd        abre la PRIMERA que encuentra: la 1, el comando
   man 5 passwd      la de la sección 5: el FORMATO del archivo /etc/passwd
   man -a passwd     todas, una detrás de otra (q pasa a la siguiente)
   man -w 5 passwd   no la abre: te dice en qué archivo está

   Cuando una página nombra otra como passwd(5), el número es la sección.

whatis: ¿qué es esto?

   $ whatis passwd                         (es lo mismo que  man -f passwd)
   passwd (1)    - change user password
   passwd (1ssl) - OpenSSL application commands
   passwd (5)    - the password file

apropos: ¿qué comando hace esto?    (es lo mismo que  man -k)

   $ apropos reverse
   rev (1)       - reverse lines characterwise
   tac (1)       - Write each file to standard output, last line first.
   …

   ⚠ apropos NO busca en el texto de las páginas: busca solo en NAME, la descripción
     de una línea (está en una base de datos, que arma mandb). Por eso:
     · las palabras van en INGLÉS: reverse, number, compress, user, disk…
     · si no encuentra nada ("nada apropiado"), probá sinónimos o una palabra más
       corta: "compression" → "compress"
     · "newer than" no aparece en ninguna descripción, aunque find tiene -newer

   Para afinar:
   apropos -s 8 user          solo la sección 8
   apropos -a number line     las que tienen las DOS palabras
   apropos '^tac'             es una regex: las que empiezan con tac

Demos 4, 5 y 6: las secciones, apropos, y lo que apropos no ve.
EOF
}

TEORIA_TIT[6]="Errores típicos, machete y dónde leerlo"
teoria_6() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ abrir man y leer de arriba abajo hasta cansarte
    Es una referencia: se busca.
    → /palabra, n, leés el párrafo, q

  ✘ man passwd   para ver los campos de /etc/passwd
    Abre la sección 1 (el comando).   → man 5 passwd

  ✘ apropos "cómo comprimir"   y "nada apropiado"
    apropos busca en las descripciones de una línea, en inglés.
    → apropos compress

  ✘ ls --help | grep size   en tu VM, y no aparece lo que buscás
    El --help de uutils está en español.
    → grep -i tamaño, o LANG=C ls --help | grep -i size

  ✘ tar --help | grep -C   y grep se queja
    grep toma -C como una opción suya.   → grep -- -C

  ✘ /-S   en man, y caés en una mención cualquiera
    La opción aparece muchas veces.   → /^ *-S   (la línea donde se define), o n

  ✘ man cd   y "No manual entry"
    cd no es un programa: es parte de bash.   → help cd  (lección de más ayuda)

  ✘ una página de uutils sin ejemplos
    → man gnuCMD (la versión GNU), info coreutils (lección de más ayuda), o el --help

Machete:

  cmd --help | grep -i palabra       la opción, rápido   (-- si empieza con guion)
  cmd --help | less                  la ayuda entera, para buscar con /
  LANG=C cmd --help                  la ayuda en inglés
  man cmd · man 5 archivo            la página · de otra sección
  whatis cmd                         qué es, en una línea   (= man -f)
  apropos palabra                    qué comando hace eso   (= man -k)
  apropos -s 8 palabra · -a p1 p2    solo una sección · las dos palabras
  man -a cmd · man -w cmd            todas las secciones · dónde está el archivo
  en man:  /palabra  n  N  g  G  espacio  b  q  h

Dónde leerlo (sí, con lo que aprendiste hoy):

  man man      →  /^ *1 +Executable   la tabla de secciones
               →  /-k  /-f  /-a       apropos, whatis y "todas"
  man apropos  →  /-a  /-s
  man less     →  /^ *\/pattern       cómo buscar adentro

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
tar --help | grep -- " -C"'
DEMO_TXT[1]="Unas 170 líneas que nadie va a leer enteras. Con grep aparecen solo las que
hablan de tamaño; -B1 suma la línea de arriba, donde suele estar la opción. Con
LANG=C, la misma ayuda en inglés. Y para buscar una opción que empieza con guion,
grep -- (si no, grep cree que -C es suya)."

DEMO_TIT[2]="por dentro: man muestra un archivo comprimido"
DEMO_CMD[2]='man -w ls
zcat "$(man -w ls)" | head -n 6
man -P cat ls | head -n 8'
DEMO_TXT[2]="man -w dice dónde está la página: un archivo .gz en /usr/share/man/man1/ (la
carpeta de la sección 1). Adentro está escrita en un lenguaje de formato viejo
(roff: .TH, .SH NAME…). man la descomprime, la formatea y te la muestra con less.
Con -P cat, sin less: texto plano, que podés pasar por grep."

DEMO_TIT[3]="dos SYNOPSIS: GNU y uutils"
DEMO_CMD[3]='man -P cat gnucp | col -b | sed -n "/^SYNOPSIS/,/^DESCRIPTION/p"
man -P cat mkdir | col -b | sed -n "/^SYNOPSIS/,/^DESCRIPTION/p"'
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
tac --help | head -n 4
info coreutils "tac invocation" | head -n 12'
DEMO_TXT[8]="tac es la de uutils (la que corre por defecto) y gnutac la de GNU: las dos hacen lo
mismo. La de uutils tiene la ayuda en español. Y el manual largo de GNU está en info
coreutils: ahí, cada comando tiene su nodo 'X invocation' con todo explicado (la
lección de más ayuda te enseña a moverte en info)."

DEMO_TIT[9]="la sección EXAMPLES"
DEMO_CMD[9]='man -P cat find | col -b | sed -n "/^EXAMPLES/,/^[A-Z]/p" | head -n 18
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
PASO_TXT[3]="Con whatis, mirá qué páginas de manual se llaman passwd. ¿Cuántas encontró?"
PASO_RESP[3]='@mapfile -t a < <(whatis passwd 2>/dev/null); echo ${#a[@]}'
PASO_AYUDA[3]="whatis NOMBRE muestra una línea por cada página que se llama así, con su sección
entre paréntesis."
PASO_AYUDA2[3]="El manual tiene secciones (1 comandos, 5 formatos de archivo, 8 administración…)
y el mismo nombre puede tener una página en varias. whatis las lista todas, una por
línea, con la sección entre paréntesis y la descripción. Contá las líneas."
PASO_SOL[3]='whatis passwd 2>/dev/null | wc -l'
PASO_OK[3]="Tres páginas: passwd(1), el comando para cambiar la contraseña; passwd(1ssl), uno de
OpenSSL; y passwd(5), el formato del archivo /etc/passwd.
El mismo nombre, tres cosas distintas. Por eso cuando una página nombra otra como
passwd(5), el número entre paréntesis importa.
whatis es lo mismo que man -f."

PASO_TIPO[4]=respuesta
PASO_TXT[4]="¿En qué sección está la página que describe el FORMATO del archivo /etc/passwd?
(un número)"
PASO_RESP[4]='5|cinco'
PASO_AYUDA[4]="Mirá la salida de whatis del paso anterior: ¿cuál dice 'the password file'?"
PASO_AYUDA2[4]="Cada sección del manual tiene un tema: la 1 son los comandos del usuario, la 5
los formatos de archivo, la 8 la administración. Un archivo como /etc/passwd tiene
su formato descrito en la sección de los formatos."
PASO_SOL[4]='echo 5'
PASO_OK[4]="Sección 5: los formatos de archivo. Ahí también están fstab(5), crontab(5),
hosts(5) y shadow(5).
man passwd, sin número, abre la PRIMERA sección que encuentra: la 1, el comando. Por
eso, para el archivo, hay que pedir la 5.
La tabla de secciones completa está en  man man  →  /^ *1 +Executable"

PASO_TIPO[5]=uso
PASO_TXT[5]="Abrí la página de la sección 5 de passwd. Adentro, probá: espacio (bajar), b
(subir), /fields y Enter (buscar), n (siguiente), q (salir)."
PASO_USO[5]='man( .*)? (-s *)?5 +passwd|man .*passwd\.5|man .*passwd\(5\)'
PASO_AYUDA[5]="man SECCIÓN NOMBRE. La sección va ANTES del nombre."
PASO_AYUDA2[5]="Sin número, man abre la primera página que encuentra con ese nombre (la del
comando). Con el número delante, abre la de esa sección. Adentro estás en less: las
teclas de movimiento y búsqueda son las de la parte 4 de la teoría. La forma:
man _ passwd"
PASO_SOL[5]='man -P cat 5 passwd > /dev/null'
PASO_OK[5]="Ahí estaba el formato de /etc/passwd: qué es cada campo, separado por dos puntos.
Si buscaste /fields, caíste directo en la frase que dice cuántos son. Eso es buscar:
no hace falta leer lo de arriba.
q sale; si te perdiste, h te muestra todas las teclas de less."

PASO_TIPO[6]=respuesta
PASO_TXT[6]="Según man 5 passwd, ¿cuántos campos separados por ':' tiene cada línea de
/etc/passwd? (un número)"
PASO_RESP[6]='7|siete'
PASO_AYUDA[6]="Buscá adentro de la página: /fields  (o /colon). La frase lo dice con palabras,
en inglés."
PASO_AYUDA2[6]="No leas desde arriba: abrí man 5 passwd, escribí /fields y Enter. La primera
coincidencia está en la frase que describe el archivo: 'one line for each user
account, with … fields delimited by colons'. El número está escrito en letras, en
inglés."
PASO_SOL[6]='echo 7'
PASO_OK[6]="Siete: 'with seven fields delimited by colons'. Abajo de esa frase, la página
describe cada uno: usuario, contraseña (x), UID, GID, descripción, home y shell.
Es el mismo /etc/passwd que cortaste con cut -d: en la lección de cut y tr: ahí lo
usaste, acá está la fuente.
Lo encontraste con una búsqueda de una palabra, sin leer la página."

PASO_TXT[7]="Hay un comando que escribe las líneas de un archivo AL REVÉS: la última primero.
Encontralo con apropos (no vale adivinar: las palabras van en inglés, como reverse
o last) y escribí su nombre en comando.txt"
PASO_AYUDA[7]="apropos PALABRA busca comandos por su descripción de una línea. Probá con
reverse, o con 'last line'."
PASO_AYUDA2[7]="apropos no busca adentro de las páginas: busca en la descripción corta de cada
una, en inglés. 'reverse' trae varias cosas (también de la sección 3, para
programadores): -s 1 deja solo los comandos. La descripción que buscás habla de
escribir cada archivo con la última línea primero."
PASO_SOL[7]='apropos -s 1 reverse > /dev/null 2>&1; echo tac > comando.txt'
PASO_OK[7]="tac: 'cat' al revés. Su descripción dice 'last line first'.
apropos lo encontró por una palabra de su descripción, aunque no sabías cómo se
llamaba. Esa es la forma de descubrir comandos que nunca viste.
Si apropos dice 'nada apropiado', probá un sinónimo o una palabra más corta, siempre
en inglés."
verificar_7() {
    [ -f comando.txt ] || { fail "existe comando.txt" "un archivo" "no existe"; return; }
    local r; r=$(tr -d ' \t\r\n' < comando.txt)
    case $r in
        tac|gnutac|rust-tac) pass "comando.txt tiene el comando que escribe al revés" ;;
        *) fail "comando.txt tiene el comando que escribe al revés" "el nombre de un comando" "${r:-vacío}" ;;
    esac
    if usado 'apropos|man +-k|whatis'; then pass "lo buscaste con apropos (o man -k)"; else fail "lo buscaste con apropos (o man -k)" "un apropos en tu historial" "no lo veo"; fi
}

PASO_TXT[8]="Con apropos, encontrá el comando que NUMERA las líneas de un archivo, y usalo
para guardar en numerado.txt el contenido de poema.txt con sus líneas numeradas."
PASO_AYUDA[8]="apropos con una palabra en inglés: number. Y después, el comando que encuentres
con poema.txt y > numerado.txt."
PASO_AYUDA2[8]="apropos number trae muchísimo (number es una palabra común). Afiná: -s 1 para
solo comandos, o -a number line para que estén las dos palabras. Va a aparecer uno de
dos letras cuya descripción es 'Number lines of files'. Usalo como cualquier
filtro: COMANDO poema.txt > numerado.txt"
PASO_SOL[8]='nl poema.txt > numerado.txt'
PASO_OK[8]="nl ('number lines') numeró las cuatro líneas del poema.
apropos -a number line te lo daba entre muy pocos resultados: dos palabras afinan
mucho más que una.
cat -n hace algo parecido, pero nl tiene opciones propias (por ejemplo, qué líneas
numerar): man nl, y buscá /-b."
verificar_8() {
    check_contenido "numerado.txt tiene el poema con las líneas numeradas" numerado.txt "$(nl <<< "$POEMA")"$'\n'
}

PASO_TIPO[9]=respuesta
PASO_TXT[9]="Esta es la SYNOPSIS de mkdir en su página GNU:
    mkdir [OPTION]... DIRECTORY...
Los tres puntos después de DIRECTORY, ¿qué dicen: que podés poner UN solo directorio,
o VARIOS? (uno o varios)"
PASO_RESP[9]='varios|varios directorios|mas de uno|más de uno|muchos'
PASO_AYUDA[9]="Leé la parte 3 de la teoría: qué significan [ ] y los tres puntos en una SYNOPSIS."
PASO_AYUDA2[9]="En la notación de la SYNOPSIS, los corchetes dicen 'opcional' y los tres puntos
dicen 'se puede repetir'. DIRECTORY está en mayúsculas porque lo reemplazás por tu
nombre de carpeta. ¿Cuántas veces se puede repetir?"
PASO_SOL[9]='echo varios'
PASO_OK[9]="Varios: los tres puntos dicen 'se puede repetir'. mkdir a b c crea las tres de
una (como hiciste con las llaves en la lección de crear y copiar).
Y [OPTION]... dice dos cosas a la vez: las opciones son opcionales (los corchetes) y
podés poner varias (los puntos).
DIRECTORY no tiene corchetes: es obligatorio. Sin al menos un nombre, mkdir se queja."

PASO_TXT[10]="En man find, buscá con / la opción que encuentra archivos modificados MÁS
RECIENTEMENTE que otro archivo que le das de referencia. Escribila en opcion-find.txt
(por ejemplo: -algo)."
PASO_AYUDA[10]="La palabra en inglés es newer. Adentro de man find:  /newer  y n hasta que
aparezca la línea que EMPIEZA con la opción."
PASO_AYUDA2[10]="man find es largo: no lo leas. /newer y Enter salta a la primera mención; con n
vas a las siguientes. La definición es la línea que empieza con la opción (con
espacios adelante) y tiene su párrafo abajo: si buscás /^ *-newer vas casi directo.
La opción tiene un guion y una palabra."
PASO_SOL[10]='echo -newer > opcion-find.txt'
PASO_OK[10]="-newer ARCHIVO: la última modificación del archivo es más reciente que la
del archivo de referencia.
Lo encontraste en una página de más de mil líneas buscando una palabra. Con n
pasaste por las menciones hasta la definición.
Cerca vas a ver parientes: -anewer, -cnewer, -newerXY. Así se descubren opciones:
la que buscás te muestra las vecinas."
verificar_10() {
    [ -f opcion-find.txt ] || { fail "existe opcion-find.txt" "un archivo" "no existe"; return; }
    check_eq "opcion-find.txt tiene la opción de find" "-newer" "$(tr -d ' \t\r\n' < opcion-find.txt)"
}

PASO_TXT[11]="La página de find tiene una sección EXAMPLES. Buscala (/^EXAMPLES) y copiá en
ejemplo.txt el PRIMER comando de ejemplo: la primera línea que empieza con \$ find
(sin el \$ del principio)."
PASO_AYUDA[11]="Adentro de man find:  /^EXAMPLES . El primer ejemplo tiene una explicación y,
abajo, el comando. Podés copiarlo con el mouse, o sacarlo con man -P cat y grep."
PASO_AYUDA2[11]="/^EXAMPLES salta al título (el ^ evita caer en las menciones de la palabra).
Debajo hay un subtítulo, una explicación y una línea que empieza con \$ find: ese es
el comando. Lo más simple: copiarlo con el mouse y pegarlo en ejemplo.txt (con nano).
Si querés hacerlo con comandos:  man -P cat find | col -b | grep -m1 '\$ find'
(-P cat: man no abre el paginador; col -b: limpia las negritas del formato de man;
grep -m1: solo la PRIMERA línea que coincide). Le falta sacar el \$ y los espacios del
principio: eso es sed, que tiene su lección; acá podés borrarlos a mano en nano."
PASO_SOL[11]="man -P cat find | col -b | grep -m1 '\\\$ find' | sed 's/^[[:space:]]*\\\$ //' > ejemplo.txt"
PASO_OK[11]="Ese es el primer ejemplo: buscar los archivos core en /tmp y borrarlos con xargs.
El segundo ejemplo es el mismo con -print0 y xargs -0, la versión segura que viste en
la lección de find: la documentación ya te lo explicaba.
Las secciones EXAMPLES son lo más útil de man cuando existen. /^EXAMPLES es una de
las búsquedas que más vas a usar."
verificar_11() {
    [ -f ejemplo.txt ] || { fail "existe ejemplo.txt" "un archivo" "no existe"; return; }
    local esp tiene
    esp=$(man -P cat find 2>/dev/null | col -b | grep -m1 '\$ find' | sed 's/^[[:space:]]*\$ //' | tr -s ' \t' ' ' | sed 's/ *$//')
    tiene=$(head -n 1 ejemplo.txt | sed 's/^[[:space:]]*\$*[[:space:]]*//' | tr -s ' \t' ' ' | sed 's/ *$//')
    check_eq "ejemplo.txt tiene el primer comando de EXAMPLES" "$esp" "$tiene"
}

PASO_TIPO[12]=respuesta
PASO_TXT[12]="La página de tac (uutils) es corta. En tu VM también está instalada la versión
GNU de tac, con otro nombre. ¿Cómo se llama? (apropos te la muestra)"
PASO_RESP[12]='gnutac'
PASO_AYUDA[12]="apropos con una regex que empiece con ^ para los que empiezan con tac no
alcanza: la versión GNU tiene un prefijo. Probá apropos tac."
PASO_AYUDA2[12]="Ubuntu 26.04 trae por defecto los coreutils de uutils (en Rust), pero también
instala los de GNU, con un prefijo de tres letras delante del nombre. apropos tac
lista todo lo que tenga 'tac' en el nombre o la descripción: buscá el que dice
'concatenate and print files in reverse'."
PASO_SOL[12]='echo gnutac'
PASO_OK[12]="gnutac. Todos los coreutils de GNU están con el prefijo gnu: gnuls, gnucp, gnusort…
Sus páginas de man son las clásicas, con la notación [OPTION]... y más detalle.
Cuando una página de uutils te quede corta: man gnuCOMANDO, o el manual entero en
info coreutils (lección siguiente)."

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
