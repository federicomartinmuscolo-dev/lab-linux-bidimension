# Lección del Aula · el mapa del sistema: lo que falta de la FHS y los montajes (desbloquea "fhs-sistema")
# Versión 3: la lección corta (~30 min). Sigue a la lección de fhs (las carpetas de todos los días).
LECCION_ID=fhs-sistema
LECCION_VERSION=3
LECCION_TITULO="El mapa del sistema: /proc, /dev, /boot, /var/lib y los montajes"
LECCION_ATOMO=fhs-sistema
LECCION_MINUTOS=30
LECCION_COMANDOS="findmnt uname"
LECCION_REQUIERE="findmnt readlink"
LECCION_INSTALAR="sudo apt install util-linux coreutils"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: dos preguntas ordenan todo el árbol"
teoria_1() {
    cat <<'EOF'
En la lección de fhs viste las carpetas de todos los días: /etc, /usr/bin, /usr/local,
/var/log, /tmp, /home y /root. Ahora el resto del mapa, y la lógica que hay detrás.
Casi toda la norma sale de dos preguntas sobre un archivo:

   1. ¿CAMBIA mientras la máquina anda?
         no → estático (programas, bibliotecas, el kernel)    → /usr, /boot
         sí → variable (logs, bases de datos, colas, caché)   → /var
   2. ¿Es de ESTA máquina, o se podría compartir entre varias?
         de esta → configuración, datos locales                → /etc, /var/lib
         compartible → los programas mismos                    → /usr, /opt

                      │ compartible        │ de esta máquina
             ─────────┼────────────────────┼─────────────────────
             estático │ /usr  /opt         │ /etc  /boot
             variable │ /var/mail          │ /var/log  /var/lib  /var/cache

Por eso /usr se puede montar de SOLO LECTURA (nadie escribe ahí salvo al instalar), y por
eso /var a veces va en un disco aparte: si un log se descontrola y llena /var, el sistema
sigue arrancando.

Y hay una tercera clase: carpetas que NO están en ningún disco. El kernel las arma en
memoria: /proc, /sys, /dev y /run (parte 3).

Demo 1: usrmerge, /bin es otro nombre de /usr/bin.
EOF
}

TEORIA_TIT[2]="Lo que faltaba: /var/lib, /var/cache, /opt, /srv, /boot, /mnt y /media"
teoria_2() {
    cat <<'EOF'
   /var/lib     los DATOS de los servicios: bases de datos (/var/lib/mysql), el registro
                de dpkg (/var/lib/dpkg/status). Borrar esto es perder datos
   /var/cache   lo que se puede volver a generar o bajar: /var/cache/apt/archives (.deb)
   /var/spool   colas de trabajo: correo que espera salir, impresión, cron
   /var/www     la web de Apache o nginx en Debian/Ubuntu (por tradición)
   /srv         lo que la máquina SIRVE a otros, según la norma: web, FTP, repositorios
   /opt         programas de terceros 'en un paquete cerrado', con todo adentro de su
                carpeta: /opt/google/chrome
   /boot        el kernel (vmlinuz-…), su disco de arranque inicial (initrd.img-…) y el
                cargador (grub). Sin esto no arranca: no se toca a mano
   /mnt         para montar un disco A MANO y por un rato
   /media       donde se montan SOLOS los USB que enchufás (/media/alumno/PENDRIVE)
   /usr/lib     las bibliotecas (.so) de los programas

¿Y /bin, /sbin, /lib? Antes eran carpetas aparte, con lo mínimo para arrancar. Hoy, en
Ubuntu y casi todas las distros, son ENLACES a /usr/bin, /usr/sbin y /usr/lib: se llama
'usrmerge'. readlink /bin lo muestra (lección de enlaces).

Demo 2: /var/lib y /var/cache.
EOF
}

TEORIA_TIT[3]="Lo que no es disco: /proc, /sys, /dev y /run"
teoria_3() {
    cat <<'EOF'
Estas carpetas no están en ningún disco: el kernel las ARMA en el momento, en memoria.
Por eso 'pesan 0' y su contenido cambia solo.

   /proc     los PROCESOS (una carpeta por PID: lección de procesos) y datos del kernel:
             /proc/version, /proc/cpuinfo, /proc/meminfo, /proc/mounts
   /sys      el HARDWARE y los drivers, como árbol: /sys/class/net (las interfaces)
   /dev      los DISPOSITIVOS como archivos: /dev/sda (un disco), /dev/null (el agujero
             negro), /dev/zero, /dev/tty (tu terminal). En ls -l empiezan con c o b
             (de carácter o de bloque), no con -
   /run      lo que está corriendo AHORA, desde el último arranque: PIDs de servicios,
             sockets. /var/run es un enlace a /run. Se vacía al apagar

   cat /proc/version no lee un archivo guardado: le pregunta al kernel. uname -r te da
   solo el número de versión del kernel que está corriendo.

¿Y /tmp? En Ubuntu también está en memoria (tmpfs): por eso se vacía al apagar.

Demo 3: /proc, /sys y /dev, mirados de cerca.
EOF
}

TEORIA_TIT[4]="Los montajes y findmnt: qué hay enchufado en cada carpeta"
teoria_4() {
    cat <<'EOF'
Un MONTAJE es un sistema de archivos "enchufado" en una carpeta del árbol: el disco en /,
el kernel en /proc, la memoria en /tmp. findmnt los lista:

   findmnt                  todos, en árbol. Columnas: TARGET (dónde está montado),
                            SOURCE (de dónde sale: un disco, o el kernel), FSTYPE (el
                            tipo: ext4, tmpfs, proc…) y OPTIONS (rw, ro…)
   findmnt -T RUTA          ¿en qué montaje vive esta RUTA? Sirve con cualquier carpeta o
                            archivo, aunque no sea un punto de montaje   (T de Target)
   findmnt -t TIPO,TIPO     solo los montajes de esos TIPOS, separados por coma y sin
                            espacios: -t proc,sysfs,tmpfs                 (t de type)
   -n                       sin la línea de títulos (no headings)
   -o COL,COL               solo esas columnas: -o TARGET,FSTYPE
   -l                       en lista, sin las ramitas ├─ del árbol (mejor para grep)

   Se combinan: findmnt -n -o FSTYPE -T /tmp   →  tmpfs

   Ojo 1: -T y -t son opciones DISTINTAS. Mayúscula: le das UNA ruta. Minúscula: le das
          TIPOS. findmnt -t /proc no encuentra nada (no hay un tipo llamado "/proc").
   Ojo 2: findmnt mira una ruta por vez. findmnt /proc /sys NO lista dos carpetas: toma la
          primera como origen y la segunda como destino de UN montaje, y no muestra nada.
          Para varias, un bucle: for d in /proc /sys; do findmnt -T $d; done

Demo 4: findmnt -T y findmnt -t.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
  ✘ borrar /var/lib/algo para liberar espacio
    Son DATOS (bases, el registro de dpkg).   → lo que se puede borrar está en /var/cache
  ✘ du -sh / y números rarísimos
    du también entra a /proc, que no es disco.  → du -x: no cruzar a otro sistema de
    archivos (lección de discos)
  ✘ findmnt -t /tmp   (minúscula con una ruta)  → -T /tmp
  ✘ editar algo en /boot a mano                 → no: lo arma apt al instalar un kernel

Machete:

   /var/lib datos · /var/cache se regenera · /var/spool colas · /srv o /var/www la web
   /opt terceros · /boot kernel y arranque · /mnt a mano · /media USB
   /usr/lib bibliotecas
   /proc · /sys · /dev · /run · /tmp  en memoria          /bin → usr/bin (usrmerge)
   findmnt -T RUTA (una ruta) · -t TIPO,TIPO · -n sin títulos · -o COLUMNAS · -l lista

Dónde leerlo:

   man hier       →  /\/var\/lib   /\/srv   /\/proc
   man 5 proc     →  qué hay en /proc
   man findmnt    →  /--target   /--types   /--output

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    cat > casos.txt <<'EOF'
1 los datos de una base de datos (MySQL)
2 los .deb que apt bajó y puede volver a bajar
3 los archivos de la página web que sirve esta máquina
4 un programa de un tercero que viene con todo adentro de su carpeta
5 el kernel con el que arranca la máquina
6 un disco que montás a mano, por un rato
EOF
}

_CASOS=([1]="/var/lib" [2]="/var/cache" [3]="/srv /var/www" [4]="/opt" [5]="/boot" [6]="/mnt")
_acepta() {   # RESPUESTA LISTA → 0 si la respuesta es una de la lista o está adentro
    local r=${1%/} a
    for a in $2; do [ "$r" = "$a" ] || [[ $r == "$a"/* ]] && return 0; done
    return 1
}
_virtuales() {   # las carpetas de primer nivel de / que el kernel arma en memoria
    local d t
    for d in /*/; do
        d=${d%/}; [ -L "$d" ] && continue
        t=$(findmnt -n -o FSTYPE "$d" 2>/dev/null | head -n1)
        case $t in proc|sysfs|devtmpfs|tmpfs) echo "${d#/}" ;; esac
    done
    return 0
}

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="por dentro: /bin es un enlace a /usr/bin (usrmerge)"
DEMO_CMD[1]='ls -ld /bin /sbin /lib
readlink -f /bin/ls
ls -i /bin/ls /usr/bin/ls'
DEMO_TXT[1]="/bin, /sbin y /lib son enlaces simbólicos (la l adelante y la flecha). /bin/ls y /usr/bin/ls
son el MISMO archivo: el mismo inodo (lección de enlaces). Por eso un script con
#!/bin/bash sigue andando."

DEMO_TIT[2]="/var/lib y /var/cache: datos y lo que se regenera"
DEMO_CMD[2]='ls /var/lib | head -10
ls /var/cache
ls /var/cache/apt'
DEMO_TXT[2]="/var/lib, una carpeta de datos por servicio (dpkg, apt, systemd…). /var/cache, lo que se
puede volver a bajar o calcular: apt clean vacía /var/cache/apt sin romper nada."

DEMO_TIT[3]="por dentro: /proc, /sys y /dev no son archivos guardados"
DEMO_CMD[3]='cat /proc/version
uname -r
ls -l /proc/version
ls -l /dev/null /dev/zero
ls /sys/class/net'
DEMO_TXT[3]="/proc/version 'pesa' 0 y sin embargo tiene texto: lo escribe el kernel cuando lo leés.
uname -r da el mismo número de versión. /dev/null y /dev/zero empiezan con c: son
dispositivos de carácter. /sys/class/net, una entrada por interfaz de red."

DEMO_TIT[4]="findmnt -T por carpeta, y findmnt -t por tipo"
DEMO_CMD[4]='for d in /proc /sys /dev /run /tmp /; do findmnt -n -o TARGET,FSTYPE -T $d; done
findmnt -l -n -o TARGET,FSTYPE -t sysfs,proc'
DEMO_TXT[4]="El bucle le pregunta a findmnt -T por cada carpeta, de a una: /proc, /sys, /dev y /run son
sistemas de archivos 'de mentira' (proc, sysfs, devtmpfs, tmpfs) que arma el kernel; / es
ext4, el disco de verdad. findmnt -t hace lo inverso: le das TIPOS y te dice dónde están."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=respuesta
PASO_TXT[1]="¿A dónde apunta /bin en esta máquina?"
PASO_RESP[1]='usr/bin|/usr/bin'
PASO_AYUDA[1]="Puede ser una carpeta o un enlace. Hay un comando para leer a dónde apunta un enlace."
PASO_AYUDA2[1]="ls -ld /bin muestra la entrada misma (no lo de adentro): si empieza con l, es un enlace,
y la flecha dice a dónde apunta. readlink /bin te da solo el destino (lección de enlaces)."
PASO_SOL[1]='readlink /bin'
PASO_OK[1]="usr/bin: /bin es un enlace simbólico a /usr/bin (usrmerge). Lo mismo /sbin y /lib.
Antes eran carpetas aparte con 'lo mínimo para arrancar'; hoy todo está en /usr.
Es un enlace relativo (sin / adelante): funciona aunque el disco se monte en otro lado."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="Leé /proc/version. ¿Qué versión de kernel dice? (el número que sigue a 'Linux version')"
PASO_RESP[2]='@uname -r'
PASO_AYUDA[2]="Es un archivo de texto: se lee como cualquier otro."
PASO_AYUDA2[2]="cat /proc/version muestra una línea: 'Linux version NÚMERO (quién lo compiló)…'. El número
es la versión del kernel que está corriendo AHORA. uname -r da solo ese número."
PASO_SOL[2]='uname -r'
PASO_OK[2]="Ese archivo no está guardado en ningún disco: al leerlo, el kernel te contesta.
Por eso ls -l /proc/version dice tamaño 0, y por eso cambia solo si actualizás el kernel
y reiniciás. Todo /proc es así (lección de procesos: /proc/PID)."

PASO_TXT[3]="casos.txt tiene 6 cosas. Escribí en ubicacion.txt, para cada una, en qué carpeta va, una
por línea: el número y la carpeta (por ejemplo: 1 /alguna/carpeta)."
PASO_AYUDA[3]="Las dos preguntas: ¿cambia mientras la máquina anda? ¿son datos, algo que se regenera,
un programa, el arranque o un montaje?"
PASO_AYUDA2[3]="Datos de un servicio → /var/lib; lo que se vuelve a bajar → /var/cache. Lo que se sirve →
/srv (o /var/www). Terceros 'cerrados' → /opt. El arranque → /boot. A mano → /mnt.
Para escribirlo de una: un here-document (lección de redirecciones):
  cat > ubicacion.txt << 'EOF' … EOF"
PASO_SOL[3]="cat > ubicacion.txt << 'EOF'
1 /var/lib/mysql
2 /var/cache/apt
3 /srv
4 /opt
5 /boot
6 /mnt
EOF"
PASO_OK[3]="Esas son las de la norma. Las trampas: los .deb bajados son caché (se vuelven a bajar),
pero los datos de la base NO: borrar /var/lib es perderlos. Y /mnt es para montar a mano;
/media, para lo que se monta solo al enchufarlo. La web en Debian suele estar en /var/www."
verificar_3() {
    [ -f ubicacion.txt ] || { fail "existe ubicacion.txt" "un archivo" "no existe"; return; }
    local n d bien=0 mal=""
    for n in 1 2 3 4 5 6; do
        d=$(awk -v n="$n" '$1 == n {print $2; exit}' ubicacion.txt | tr -d '\r')
        if [ -n "$d" ] && _acepta "$d" "${_CASOS[n]}"; then bien=$(( bien + 1 )); else mal+="$n "; fi
    done
    if [ "$bien" = 6 ]; then pass "los 6 casos están en su carpeta"
    else fail "los 6 casos están en su carpeta" "6 de 6" "$bien de 6 (revisá: ${mal% })"; fi
}

PASO_TIPO[4]=respuesta
PASO_TXT[4]="¿Qué tipo de archivo es /dev/null? Respondé con la primera letra que muestra ls -l."
PASO_RESP[4]='c'
PASO_AYUDA[4]="ls -l muestra el tipo en el primer carácter: - archivo, d carpeta, l enlace… y hay más."
PASO_AYUDA2[4]="ls -l /dev/null: la primera letra no es - ni d. Es la de los dispositivos de CARÁCTER (los
que se leen de a un byte, como una terminal). Los discos son b, de bloque."
PASO_SOL[4]='ls -l /dev/null | cut -c1'
PASO_OK[4]="c: un dispositivo de carácter. /dev/null no guarda nada: todo lo que le escribís
desaparece, y leerlo da 'fin de archivo' al toque. Por eso 2>/dev/null tira los errores.
ls -l /dev/sda (si hay) empieza con b: un disco, de bloque."

PASO_TIPO[5]=respuesta
PASO_TXT[5]="¿Qué tipo de sistema de archivos tiene /tmp en esta máquina?"
PASO_RESP[5]='@findmnt -n -o FSTYPE -T /tmp'
PASO_AYUDA[5]="findmnt te dice qué está montado en una carpeta, y de qué tipo."
PASO_AYUDA2[5]="findmnt -T CARPETA muestra el sistema de archivos que contiene esa carpeta (aunque no sea
un punto de montaje propio). La columna FSTYPE es el tipo; -n -o FSTYPE deja solo eso."
PASO_SOL[5]='findmnt -n -o FSTYPE -T /tmp'
PASO_OK[5]="tmpfs: /tmp vive en la MEMORIA. Es rápido, y se vacía al apagar: no dejes nada importante.
/var/tmp, en cambio, está en el disco y sobrevive al reinicio.
Mirá también findmnt -T / (ext4: el disco de verdad)."

PASO_TXT[6]="Guardá en virtuales.txt las carpetas de primer nivel de / (sin la barra, una por línea) que
NO están en el disco: las que arma el kernel en memoria (proc, sysfs, devtmpfs o tmpfs)."
PASO_AYUDA[6]="findmnt filtra por TIPO con -t (minúscula) y los tipos separados por coma; -T (mayúscula)
es para preguntar por una ruta. Con -l sale en lista, con -n sin títulos y con -o TARGET
solo la carpeta. Después te quedás con las de primer nivel (una sola /)."
PASO_AYUDA2[6]="findmnt -l -n -o TARGET -t proc,sysfs,devtmpfs,tmpfs lista todos los montajes de esos
tipos, también los de adentro (/run/user/1000, /dev/shm…). Quedate con los de un solo
nivel, con grep -E '^/[^/]+\$' (lección de grep), y sacales la barra con tr -d /
(lección de cut y tr). sort -u por si alguno se repite."
PASO_SOL[6]="findmnt -l -n -o TARGET -t proc,sysfs,devtmpfs,tmpfs | grep -E '^/[^/]+\$' | tr -d / | sort -u > virtuales.txt"
PASO_OK[6]="proc, sys, dev, run (y tmp, si está en memoria): ninguna ocupa disco.
Por eso un du -sh / da cosas raras si no le ponés -x (no cruzar a otros sistemas de
archivos), y por eso un respaldo de / no tiene que incluirlas: se regeneran solas."
verificar_6() { check_conjunto "virtuales.txt tiene las carpetas que el kernel arma en memoria" virtuales.txt "$(_virtuales)"; }

PASO_TXT[7]="Guardá en repos.txt las rutas completas de los archivos que definen los repositorios de apt
(los .sources), una por línea."
PASO_AYUDA[7]="Es configuración de apt: /etc/apt, en una carpeta de agregados (.d)."
PASO_AYUDA2[7]="Los repositorios están en /etc/apt/sources.list.d/, un archivo por repositorio, con
extensión .sources (los viejos usaban .list). Un comodín te da las rutas completas
(lección de comodines): ls -d /etc/apt/sources.list.d/*.sources > repos.txt"
PASO_SOL[7]='ls -d /etc/apt/sources.list.d/*.sources > repos.txt'
PASO_OK[7]="Ahí está, como mínimo, ubuntu.sources: los repositorios oficiales.
Es el patrón NOMBRE.d de /etc: en vez de editar un archivo grande, cada repositorio (o cada
programa que agrega uno, como Chrome) deja el suyo. Sacar uno es borrar su archivo."
verificar_7() { check_conjunto "repos.txt tiene los .sources de apt" repos.txt "$(ls -d /etc/apt/sources.list.d/*.sources 2>/dev/null)"; }

PASO_TIPO[8]=respuesta
PASO_TXT[8]="Para cerrar: ¿a dónde apunta /var/run?"
PASO_RESP[8]='@readlink /var/run|/run'
PASO_AYUDA[8]="Es un enlace, como /bin. Y lo que corre AHORA tiene su carpeta en memoria."
PASO_AYUDA2[8]="readlink /var/run. Lo que antes se guardaba en /var/run (PIDs, sockets) hoy va en /run, que
está en memoria: no tiene sentido guardar en disco algo que vale solo hasta apagar."
PASO_SOL[8]='readlink /var/run'
PASO_OK[8]="/run (o ../run): /var/run quedó como enlace para los programas viejos que la buscan.
/run se arma en cada arranque, en memoria: los PIDs y sockets de lo que corre AHORA.
Con eso tenés el mapa completo: man hier cuando dudes."

cierre() {
    cat <<'EOF'
  1. ¿Cuáles son las dos preguntas que ordenan la FHS? Dá un ejemplo de cada combinación.
  2. ¿Qué diferencia hay entre /var/lib y /var/cache? ¿Cuál se puede borrar?
  3. ¿Qué tienen de especial /proc, /sys, /dev y /run?
  4. ¿Qué diferencia hay entre findmnt -T y findmnt -t?
EOF
}
