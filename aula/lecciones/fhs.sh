# Lección del Aula · la FHS: para qué sirve cada carpeta (desbloquea "fhs")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
LECCION_ID=fhs
LECCION_VERSION=2
LECCION_TITULO="La FHS: para qué sirve cada carpeta de /"
LECCION_ATOMO=fhs
LECCION_MINUTOS=40
LECCION_COMANDOS="man ls readlink findmnt du grep"
LECCION_REQUIERE="findmnt readlink"
LECCION_INSTALAR="sudo apt install util-linux coreutils"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: un solo árbol, y dos preguntas que lo ordenan"
teoria_1() {
    cat <<'EOF'
En Linux no hay C: ni D:. Hay UN árbol que empieza en / (la raíz), y todo lo demás cuelga
de ahí: tus archivos, los programas, la configuración, los discos que enchufás, y hasta
cosas que no están en ningún disco (los procesos, el hardware).

La FHS (Filesystem Hierarchy Standard) es la norma que dice qué va en cada carpeta. Todas
las distribuciones la siguen (con detalles propios), y por eso, si sabés FHS, en cualquier
servidor sabés dónde buscar: el log de un servicio, su configuración, sus datos.

Casi toda la norma sale de responder DOS preguntas sobre un archivo:

   1. ¿CAMBIA mientras la máquina anda?
         no → estático (programas, bibliotecas, manuales)    → /usr, /boot
         sí → variable (logs, bases de datos, colas, caché)  → /var
   2. ¿Es de ESTA máquina, o se podría compartir entre varias?
         de esta → configuración, datos locales               → /etc, /var/lib
         compartible → los programas mismos                   → /usr

                      │ compartible        │ de esta máquina
             ─────────┼────────────────────┼──────────────────
             estático │ /usr  /opt         │ /etc  /boot
             variable │ /var/mail          │ /var/log  /var/run → /run
                      │ (correo en red)    │ /var/lib  /var/cache

Por eso /usr se puede montar de SOLO LECTURA (nadie escribe ahí salvo al instalar), y por
eso /var a veces va en un disco aparte: si un log se descontrola y llena /var, el sistema
sigue arrancando.

Y una regla práctica que se desprende: si lo instaló un PAQUETE, va en /usr; si lo
instalaste VOS a mano, en /usr/local o /opt; si lo CONFIGURÁS vos, en /etc.

Con qué vas a mirar en esta lección (nada pide root):

   ls /                     las carpetas de primer nivel
   ls -ld CARPETA           la carpeta MISMA, no lo de adentro (-d): sus permisos, y si
                            es un enlace (la l adelante y la flecha →)
   readlink RUTA            solo a dónde apunta un enlace
   ls CARPETA               qué archivos hay adentro: ls /etc/ssh
   ls -d CARPETA/*.ext      las rutas completas de lo que coincide con el comodín
   grep 'texto' ARCHIVO     las líneas del archivo que tienen ese texto
   findmnt -T RUTA          qué sistema de archivos tiene esa carpeta (lo ves en la parte 4)

   En el paso 8 vas a encadenar dos filtros que tienen su propia lección más adelante:
   grep -E '^/[^/]+$'       deja las líneas con UNA sola barra y un nombre: /proc sí,
                            /run/user no (^ principio, [^/]+ sin barras, $ final)
   tr -d /                  borra las barras: /proc → proc

   which y whereis NO sirven acá: buscan COMANDOS (which ls → /usr/bin/ls), no carpetas
   ni archivos de configuración. Para una carpeta, ls; para un archivo que no sabés dónde
   está, primero pensá en qué carpeta de la FHS tendría que ir, y después ls ahí.

Demo 1: la raíz de esta máquina, y la página de la norma.
EOF
}

TEORIA_TIT[2]="Programas y configuración: /usr, /etc y /opt"
teoria_2() {
    cat <<'EOF'
/usr — los programas y todo lo que traen (solo lectura en la práctica: lo escribe apt)

   /usr/bin       los comandos de todos: ls, grep, tar, ssh
   /usr/sbin      los de administración: useradd, mkfs, sshd (los usa root)
   /usr/lib       las bibliotecas (.so) y archivos internos de los programas
   /usr/share     lo que no depende del procesador: man/, doc/, iconos, zonas horarias
   /usr/include   los encabezados .h, para compilar
   /usr/local/    una copia de la misma estructura (bin, lib, share…) para lo que instalás
                  VOS a mano. apt no lo toca nunca: un script tuyo para todos los
                  usuarios va en /usr/local/bin

   ¿Y /bin, /sbin, /lib? Antes eran carpetas aparte (lo mínimo para arrancar). Hoy, en
   Ubuntu y casi todas las distros, son ENLACES a /usr/bin, /usr/sbin y /usr/lib: se llama
   'usrmerge'. ls -ld /bin lo muestra (lección de enlaces).

/etc — la CONFIGURACIÓN de esta máquina, en archivos de texto

   /etc/passwd, /etc/group, /etc/shadow   las cuentas
   /etc/hostname · /etc/hosts · /etc/resolv.conf    el nombre y la red
   /etc/fstab        qué se monta al arrancar
   /etc/ssh/         la de ssh (ssh_config el cliente, sshd_config el servidor)
   /etc/apt/         la de apt (sources.list.d/: los repositorios)
   /etc/systemd/system/    las unidades de systemd que agregás vos
   /etc/NOMBRE.d/    carpetas de 'agregados': en vez de editar el archivo principal,
                     dejás un archivo chico ahí (sudoers.d, apt.conf.d, cron.d…)

   En /etc no hay programas: solo texto. Respaldar /etc es respaldar 'cómo está armada'
   la máquina.

/opt — programas de terceros que vienen 'en un paquete cerrado', con todo adentro de su
   carpeta: /opt/google/chrome. No siguen el reparto bin/lib/share.

Demos 2 y 3: usrmerge por dentro, y /usr/local contra /usr.
EOF
}

TEORIA_TIT[3]="Lo que cambia y lo de las personas: /var, /tmp, /home, /srv"
teoria_3() {
    cat <<'EOF'
/var — lo VARIABLE: lo que los programas escriben mientras andan

   /var/log       los logs: syslog, auth.log (quién entró), apt/history.log (qué se
                  instaló), dpkg.log. Lo primero que se mira cuando algo falla
   /var/lib       los DATOS de los servicios: bases de datos (/var/lib/mysql), el registro
                  de dpkg (/var/lib/dpkg/status). Borrar esto es perder datos
   /var/cache     lo que se puede volver a generar o bajar: /var/cache/apt/archives (.deb)
   /var/spool     colas de trabajo: correo saliente, impresión, cron
   /var/tmp       temporales que SOBREVIVEN a un reinicio
   /var/www       la web de Apache o nginx en Debian/Ubuntu (por tradición; la norma
                  dice /srv)

/tmp — temporales que se BORRAN al reiniciar. En Ubuntu está en memoria (tmpfs): lo
   que dejes ahí desaparece al apagar. Cualquiera puede escribir (tiene sticky bit, como
   viste en bits especiales: cada uno borra solo lo suyo).

/home — una carpeta por persona: /home/feeder. Tu ~. Lo único que deberías tocar sin root.
/root — la carpeta personal de root. NO es /, aunque los dos se llamen 'raíz'.

/srv — lo que la máquina SIRVE a otros: los archivos de una web, de un FTP, un repositorio.

Cuando un disco se llena, en este orden: /var/log (logs que crecen), /var/lib (datos), /home
y /tmp. du -sh /var/* | sort -h te dice cuál (lección de discos).

Demo 4: /var/log y /var/lib, y /tmp en memoria.
EOF
}

TEORIA_TIT[4]="Lo que no es disco, el arranque y los montajes"
teoria_4() {
    cat <<'EOF'
Algunas carpetas no están en ningún disco: el kernel las ARMA en el momento, en memoria.
Por eso 'pesan 0' y su contenido cambia solo.

   /proc     los PROCESOS (una carpeta por PID, lección de procesos) y datos del kernel:
             /proc/version, /proc/cpuinfo, /proc/meminfo, /proc/mounts
   /sys      el HARDWARE y los drivers, como árbol: /sys/class/net (las interfaces)
   /dev      los DISPOSITIVOS como archivos: /dev/sda (un disco), /dev/null (el agujero
             negro), /dev/zero, /dev/random, /dev/tty (tu terminal)
   /run      datos de lo que está corriendo AHORA, desde el último arranque: PIDs de
             servicios, sockets. (/var/run es un enlace a /run.) Se borra al apagar

   cat /proc/version no lee un archivo guardado: le pregunta al kernel.

Cómo saber qué es cada carpeta: findmnt (lista los MONTAJES: qué sistema de archivos
está "enchufado" en cada lugar del árbol)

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
          primera como origen y la segunda como destino de UN montaje, no encuentra ninguno
          y no muestra nada. Para varias: for d in /proc /sys; do findmnt -T $d; done

   El detalle de cada opción: man findmnt → /--target  /--types  /--output

/boot — el kernel (vmlinuz-…), su disco de arranque inicial (initrd.img-…) y el cargador
   (grub). Sin esto no arranca: no se toca a mano.

/mnt — para montar algo A MANO y por un rato (un disco para recuperar datos).
/media — donde se montan SOLOS los USB y discos que enchufás (/media/feeder/PENDRIVE).
/lost+found — en cada ext4: donde fsck deja los pedazos que recupera.
/snap — los paquetes snap de Ubuntu, montados como imágenes.

   (En WSL vas a ver además /mnt/c: tu disco C: de Windows, montado ahí.)

Demo 5: /proc, /sys y /dev, mirados con findmnt.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ buscar el log de un servicio en /etc
    /etc es configuración; lo que el programa ESCRIBE va en /var.   → /var/log

  ✘ copiar un script tuyo a /usr/bin
    apt puede pisarlo (es su territorio).   → /usr/local/bin

  ✘ guardar algo importante en /tmp
    Se borra al reiniciar (y en Ubuntu vive en memoria).   → /var/tmp, o tu ~

  ✘ 'la raíz' = /root
    / es la raíz del árbol; /root es la carpeta personal de root.

  ✘ borrar /var/lib/algo para liberar espacio
    Son DATOS (bases, el registro de dpkg).   → lo que se puede borrar está en
    /var/cache (y los logs viejos, en /var/log)

  ✘ du -sh /proc   y números rarísimos
    /proc no es disco.   → du -x (no cruzar a otros sistemas de archivos)

Machete:

   /etc   configuración (texto)          /var/log   logs          /var/lib   datos
   /usr/bin  comandos de paquetes        /usr/local/bin   los tuyos     /opt   terceros
   /usr/share/man · /usr/share/doc   manuales y documentación
   /home/USUARIO · /root             las carpetas personales
   /tmp (se borra) · /var/tmp (sobrevive)      /srv   lo que se sirve
   /boot   kernel y arranque         /mnt   montajes a mano      /media   USB
   /proc · /sys · /dev · /run   en memoria (findmnt -T CARPETA te dice el tipo)
   /bin → usr/bin  (usrmerge: ls -ld /bin, readlink /bin)

   findmnt -T RUTA (una ruta) · -t TIPO,TIPO (tipos) · -n sin títulos · -o COLUMNAS · -l lista

Dónde leerlo:

  man hier             →  la lista completa, carpeta por carpeta   (/var/lib  /srv)
  man file-hierarchy   →  la versión de systemd, más moderna       (/run  ~/.config)
  man 5 proc           →  qué hay en /proc

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    cat > casos.txt <<'EOF'
1 la configuración de un servicio nuevo, nginx
2 los logs que escribe nginx
3 un script que escribiste vos, para que lo usen todos los usuarios
4 los datos de una base de datos (MySQL)
5 los archivos de la página web que sirve esta máquina
6 un temporal que puede desaparecer al reiniciar
7 un programa de un tercero que viene con todo adentro de su carpeta
8 el kernel con el que arranca la máquina
EOF
}

# casos: número → carpetas aceptadas (la respuesta puede ser esa carpeta o una adentro)
_CASOS=([1]="/etc" [2]="/var/log" [3]="/usr/local/bin" [4]="/var/lib" [5]="/srv /var/www"
        [6]="/tmp" [7]="/opt" [8]="/boot")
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
DEMO_TIT[1]="la raíz de esta máquina, y la página de la norma"
DEMO_CMD[1]='ls /
whatis hier file-hierarchy
man hier 2>/dev/null | grep -A3 "^ *\/etc$" | head -4'
DEMO_TXT[1]="ls / muestra las carpetas de primer nivel: casi todas son de la norma. whatis encontró
las dos páginas que la describen (sección 7: convenciones). man hier tiene una entrada por
carpeta: así se busca en ella."

DEMO_TIT[2]="por dentro: /bin es un enlace a /usr/bin (usrmerge)"
DEMO_CMD[2]='ls -ld /bin /sbin /lib
readlink -f /bin/ls
ls -i /bin/ls /usr/bin/ls'
DEMO_TXT[2]="/bin, /sbin y /lib son enlaces simbólicos (la l adelante y la flecha). /bin/ls y /usr/bin/ls
son el MISMO archivo: el mismo inodo, porque /bin es /usr/bin con otro nombre. Por eso un
script con #!/bin/bash sigue andando."

DEMO_TIT[3]="/usr/local contra /usr: lo tuyo y lo de los paquetes"
DEMO_CMD[3]='ls /usr/local
ls /usr/local/bin | head -5
dpkg -S /usr/bin/ls
dpkg -S /usr/local/bin 2>&1 | head -2'
DEMO_TXT[3]="/usr/local tiene la misma estructura que /usr (bin, lib, share…), casi vacía. dpkg sabe de
quién es /usr/bin/ls; de lo que hay en /usr/local/bin, no (o solo de la carpeta): lo puso
alguien a mano. Así se separa lo de apt de lo tuyo."

DEMO_TIT[4]="/var/log y /var/lib, y /tmp en memoria"
DEMO_CMD[4]='ls /var/log | head -12
tail -n 3 /var/log/dpkg.log
ls /var/lib | head -10
findmnt -n -o TARGET,FSTYPE,SIZE -T /tmp'
DEMO_TXT[4]="/var/log tiene los logs de cada parte del sistema (dpkg.log: qué paquetes se tocaron y
cuándo). /var/lib, una carpeta de datos por servicio. /tmp es tmpfs: vive en la memoria,
y por eso se vacía al apagar."

DEMO_TIT[5]="por dentro: /proc, /sys y /dev no están en el disco"
DEMO_CMD[5]='for d in /proc /sys /dev /run /; do findmnt -n -o TARGET,FSTYPE -T $d; done
findmnt -l -n -o TARGET,FSTYPE -t sysfs,proc
cat /proc/version
ls -l /dev/null /dev/zero'
DEMO_TXT[5]="El bucle le pregunta a findmnt -T por cada carpeta, de a una: /proc, /sys, /dev y /run son
sistemas de archivos 'de mentira' (proc, sysfs, devtmpfs, tmpfs) que arma el kernel; / es
ext4, el disco de verdad. findmnt -t hace lo inverso: le das TIPOS y te dice dónde están
(-l: en lista). /dev/null y /dev/zero son dispositivos (la c adelante), no archivos."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=uso
PASO_TXT[1]="Abrí la página del manual que describe la jerarquía de carpetas."
PASO_USO[1]='man +(7 +|-s *7 +)?(hier|file-hierarchy)'
PASO_AYUDA[1]="Está en la sección 7 del manual. Su nombre viene de 'hierarchy'."
PASO_AYUDA2[1]="apropos hierarchy la encuentra (lección de buscar ayuda). Hay dos: hier, la clásica,
y file-hierarchy, la de systemd. Las dos en la sección 7: man hier"
PASO_SOL[1]='man hier | head -5'
PASO_OK[1]="man hier tiene una entrada por carpeta, con qué va ahí: es la referencia.
Adentro, /var/lib o /srv te llevan directo a esa carpeta (n para la siguiente coincidencia).
man file-hierarchy es la de systemd: suma /run y las carpetas de tu home (~/.config)."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="¿A dónde apunta /bin en esta máquina?"
PASO_RESP[2]='usr/bin|/usr/bin'
PASO_AYUDA[2]="Puede ser una carpeta o un enlace. ls -l te lo dice (y hay un comando para leer enlaces)."
PASO_AYUDA2[2]="ls -ld /bin muestra la entrada misma (no lo de adentro): si empieza con l, es un enlace,
y la flecha dice a dónde apunta. readlink /bin te da solo el destino."
PASO_SOL[2]='readlink /bin'
PASO_OK[2]="usr/bin: /bin es un enlace simbólico a /usr/bin (usrmerge). Lo mismo /sbin y /lib.
Antes eran carpetas aparte con 'lo mínimo para arrancar'; hoy todo está en /usr.
Es un enlace relativo (sin / adelante): funciona aunque el disco se monte en otro lado."

PASO_TIPO[3]=respuesta
PASO_TXT[3]="Leé /proc/version. ¿Qué versión de kernel dice? (el número que sigue a 'Linux version')"
PASO_RESP[3]='@uname -r'
PASO_AYUDA[3]="Es un archivo de texto: se lee como cualquier otro."
PASO_AYUDA2[3]="cat /proc/version muestra una línea: 'Linux version NÚMERO (quién lo compiló)…'. El número
es la versión del kernel que está corriendo AHORA. uname -r da solo ese número."
PASO_SOL[3]='uname -r'
PASO_OK[3]="Ese archivo no está guardado en ningún disco: al leerlo, el kernel te contesta.
Por eso ls -l /proc/version dice tamaño 0, y por eso cambia solo si actualizás el kernel
y reiniciás. Todo /proc es así (lección de procesos: /proc/PID)."

PASO_TIPO[4]=respuesta
PASO_TXT[4]="¿Cuál es la ruta completa del archivo de configuración del CLIENTE de ssh (el comando ssh)?"
PASO_RESP[4]='/etc/ssh/ssh_config'
PASO_AYUDA[4]="Configuración → /etc. Cada programa grande tiene su carpeta ahí."
PASO_AYUDA2[4]="ls /etc/ssh muestra dos archivos parecidos: uno es del cliente (el comando ssh) y otro
del servidor (el demonio sshd, con una d de 'daemon')."
PASO_SOL[4]='echo /etc/ssh/ssh_config'
PASO_OK[4]="/etc/ssh/ssh_config es del cliente; /etc/ssh/sshd_config, del servidor (si está instalado).
Confundirlos es un clásico: cambiás algo 'de ssh' y no pasa nada porque editaste el otro.
Y tu configuración personal del cliente va en ~/.ssh/config: la de tu home gana."

PASO_TXT[5]="Guardá en historial-apt.txt las líneas 'Commandline:' del log de apt (lo que se instaló o
quitó con apt en esta máquina)."
PASO_AYUDA[5]="Lo que un programa escribe mientras anda → /var/log. apt tiene su carpeta ahí."
PASO_AYUDA2[5]="/var/log/apt/history.log anota cada vez que se usó apt: la hora, el comando
(Commandline:) y qué paquetes cambiaron. grep se queda con las líneas que te interesan:
grep '^Commandline' /var/log/apt/history.log > historial-apt.txt"
PASO_SOL[5]="grep '^Commandline' /var/log/apt/history.log > historial-apt.txt"
PASO_OK[5]="Ese es el historial de apt de la máquina: quién instaló qué, en orden.
Cuando 'algo dejó de andar desde ayer', este log y /var/log/dpkg.log son lo primero.
Los logs viejos rotan: history.log.1.gz y otros (zgrep los lee sin descomprimir)."
verificar_5() { check_conjunto "historial-apt.txt tiene las líneas Commandline del log de apt" historial-apt.txt "$(grep '^Commandline' /var/log/apt/history.log 2>/dev/null)"; }

PASO_TXT[6]="casos.txt tiene 8 cosas. Escribí en ubicacion.txt, para cada una, en qué carpeta va, una
por línea: el número y la carpeta (por ejemplo: 1 /alguna/carpeta)."
PASO_AYUDA[6]="Para cada una, las dos preguntas: ¿cambia mientras la máquina anda? ¿es configuración,
datos, un programa, o algo tuyo?
Para escribir un archivo de varias líneas: nano ubicacion.txt, o cat con un here-document:
  cat > ubicacion.txt << 'EOF'
  1 /alguna/carpeta
  …
  EOF
(echo NO sirve con <<: echo no lee la entrada, solo imprime sus argumentos)."
PASO_AYUDA2[6]="Configuración → /etc. Lo que escribe un programa → /var (log para logs, lib para datos).
Programas de paquetes → /usr; tuyos → /usr/local; de terceros 'cerrados' → /opt. Lo que se
sirve → /srv. Temporal que se borra → /tmp. El arranque → /boot.
Cada línea: el número, UN espacio y la carpeta, sin nada más (cat ubicacion.txt para mirarlo)."
PASO_SOL[6]="printf '1 /etc/nginx\n2 /var/log/nginx\n3 /usr/local/bin\n4 /var/lib/mysql\n5 /srv\n6 /tmp\n7 /opt\n8 /boot\n' > ubicacion.txt"
PASO_OK[6]="Esas son las respuestas de la norma (y de cualquier servidor que vayas a tocar).
Las trampas: el LOG de nginx no va con su configuración en /etc, y tu script no va en
/usr/bin (apt podría pisarlo). La web en Debian suele estar en /var/www: también vale."
verificar_6() {
    [ -f ubicacion.txt ] || { fail "existe ubicacion.txt" "un archivo" "no existe"; return; }
    local n d bien=0 tot=8 mal=""
    for n in 1 2 3 4 5 6 7 8; do
        d=$(awk -v n="$n" '$1 == n {print $2; exit}' ubicacion.txt | tr -d '\r')
        if [ -n "$d" ] && _acepta "$d" "${_CASOS[n]}"; then bien=$(( bien + 1 )); else mal+="$n "; fi
    done
    if [ "$bien" = "$tot" ]; then pass "los 8 casos están en su carpeta"
    else fail "los 8 casos están en su carpeta" "8 de 8" "$bien de 8 (revisá: ${mal% })"; fi
}

PASO_TIPO[7]=respuesta
PASO_TXT[7]="¿Qué tipo de sistema de archivos tiene /tmp en esta máquina?"
PASO_RESP[7]='@findmnt -n -o FSTYPE -T /tmp'
PASO_AYUDA[7]="findmnt te dice qué está montado en una carpeta, y de qué tipo."
PASO_AYUDA2[7]="findmnt -T CARPETA muestra el sistema de archivos que contiene esa carpeta (aunque no sea
un punto de montaje propio). La columna FSTYPE es el tipo."
PASO_SOL[7]='findmnt -n -o FSTYPE -T /tmp'
PASO_OK[7]="tmpfs: /tmp vive en la MEMORIA. Es rápido, y se vacía al apagar: no dejes nada importante.
/var/tmp, en cambio, está en el disco y sobrevive al reinicio.
Mirá también findmnt -T / (ext4: el disco de verdad)."

PASO_TXT[8]="Guardá en virtuales.txt las carpetas de primer nivel de / (sin la barra, una por línea) que
NO están en el disco: las que arma el kernel en memoria (proc, sysfs, devtmpfs o tmpfs)."
PASO_AYUDA[8]="findmnt filtra por TIPO con -t (minúscula) y los tipos separados por coma; -T (mayúscula)
es para preguntar por una ruta. Con -l sale en lista, con -n sin títulos y con -o TARGET
solo la carpeta. Después te quedás con las de primer nivel (una sola /)."
PASO_AYUDA2[8]="findmnt -l -n -o TARGET -t proc,sysfs,devtmpfs,tmpfs lista todos los montajes de esos
tipos, también los de adentro (/run/user/1000, /dev/shm…). Quedate con los de un solo
nivel y sacales la barra: | grep -E '^/[^/]+\$' | tr -d / > virtuales.txt"
PASO_SOL[8]="findmnt -l -n -o TARGET -t proc,sysfs,devtmpfs,tmpfs | grep -E '^/[^/]+\$' | tr -d / | sort -u > virtuales.txt"
PASO_OK[8]="proc, sys, dev, run (y tmp, si está en memoria): ninguna ocupa disco.
Por eso un du -sh / da cosas raras si no le ponés -x (no cruzar a otros sistemas de
archivos), y por eso un respaldo de / no tiene que incluirlas: se regeneran solas."
verificar_8() { check_conjunto "virtuales.txt tiene las carpetas que el kernel arma en memoria" virtuales.txt "$(_virtuales)"; }

PASO_TIPO[9]=respuesta
PASO_TXT[9]="Pensalo: ¿apt instala alguna vez archivos en /usr/local? (si o no)"
PASO_RESP[9]='no'
PASO_AYUDA[9]="¿Para quién está reservada /usr/local?"
PASO_AYUDA2[9]="La norma reserva /usr/local para lo que instala el administrador a mano. Los paquetes van
en /usr, /etc y /var; si apt escribiera en /usr/local, podría pisar lo tuyo."
PASO_SOL[9]='echo no'
PASO_OK[9]="No: /usr/local es tuyo. Por eso, si compilás o copiás un programa a mano, va ahí, y un
apt upgrade no lo toca.
Y como /usr/local/bin está ANTES que /usr/bin en el PATH, lo tuyo gana sobre lo del paquete
con el mismo nombre: echo \$PATH lo muestra."

PASO_TXT[10]="Guardá en repos.txt las rutas completas de los archivos que definen los repositorios de apt
(los .sources), una por línea."
PASO_AYUDA[10]="Es configuración de apt: /etc/apt, en una carpeta de agregados (.d)."
PASO_AYUDA2[10]="Los repositorios están en /etc/apt/sources.list.d/, un archivo por repositorio, con
extensión .sources (los viejos usaban .list). Un comodín te da las rutas completas:
ls -d /etc/apt/sources.list.d/*.sources > repos.txt"
PASO_SOL[10]='ls -d /etc/apt/sources.list.d/*.sources > repos.txt'
PASO_OK[10]="Ahí está, como mínimo, ubuntu.sources: los repositorios oficiales.
Es el patrón NOMBRE.d de /etc: en vez de editar un archivo grande, cada repositorio (o cada
programa que agrega uno, como Chrome) deja el suyo. Sacar uno es borrar su archivo."
verificar_10() { check_conjunto "repos.txt tiene los .sources de apt" repos.txt "$(ls -d /etc/apt/sources.list.d/*.sources 2>/dev/null)"; }

PASO_TIPO[11]=respuesta
PASO_TXT[11]="Para cerrar: ¿cuál es la carpeta personal del usuario root? (la ruta completa)"
PASO_RESP[11]='/root'
PASO_AYUDA[11]="No es /, aunque a las dos se les diga 'raíz'."
PASO_AYUDA2[11]="Cada usuario tiene su home en el campo 6 de /etc/passwd (lección de cuentas). La de root
no está en /home: así, si /home está en otro disco y falla, root igual puede entrar."
PASO_SOL[11]="getent passwd root | cut -d: -f6"
PASO_OK[11]="/root. 'La raíz' (/) es el principio del árbol; /root es la casa de root.
Está fuera de /home a propósito: si /home no monta, root sigue teniendo dónde estar.
Con eso ya tenés el mapa completo: man hier cuando dudes."

cierre() {
    cat <<'EOF'
  1. ¿Cuáles son las dos preguntas que ordenan la FHS? Dá un ejemplo de cada combinación.
  2. ¿Qué diferencia hay entre /usr/bin y /usr/local/bin? ¿Y entre /tmp y /var/tmp?
  3. ¿Por qué el log de un servicio no va con su configuración?
  4. ¿Qué tienen de especial /proc, /sys, /dev y /run?
  5. ¿Por qué /bin apunta a /usr/bin en Ubuntu?
EOF
}
