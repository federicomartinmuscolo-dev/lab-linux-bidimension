# Lección del Aula · la FHS de todos los días: dónde va cada cosa (desbloquea "fhs")
# Versión 3: la lección corta (~30 min). Solo las carpetas de todos los días; /proc, /sys, /dev,
# /boot, /opt, /var/lib y los montajes están en la lección del mapa del sistema (fhs-sistema).
LECCION_ID=fhs
LECCION_VERSION=3
LECCION_TITULO="La FHS de todos los días: dónde va cada cosa"
LECCION_ATOMO=fhs
LECCION_MINUTOS=30
LECCION_COMANDOS="man ls cat grep type"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: una norma que dice qué va en cada carpeta"
teoria_1() {
    cat <<'EOF'
Ya sabés moverte por el árbol (lección de primeros pasos). Ahora: ¿qué HAY en cada rama?
La FHS (Filesystem Hierarchy Standard) es la norma que lo dice, y todas las distribuciones
la siguen. Si la sabés, en cualquier servidor sabés dónde buscar el log de un servicio,
su configuración o un programa.

En esta lección, las carpetas de todos los días:

   /
   ├── etc/        la CONFIGURACIÓN de la máquina, en archivos de texto
   ├── usr/
   │   ├── bin/    los PROGRAMAS que instalan los paquetes (ls, grep, ssh)
   │   └── local/  lo que instalás VOS a mano (apt no lo toca)
   ├── var/
   │   └── log/    lo que los programas ESCRIBEN mientras andan: los logs
   ├── tmp/        temporales: se BORRAN al reiniciar
   ├── home/       una carpeta por persona: /home/alumno (tu ~)
   └── root/       la carpeta personal de root (no es /)

Casi todo sale de preguntarse sobre un archivo:

   ¿es CONFIGURACIÓN que alguien edita?        → /etc
   ¿es un PROGRAMA?  ¿de un paquete o tuyo?    → /usr/bin  o  /usr/local/bin
   ¿lo ESCRIBE un programa mientras anda?      → /var (los logs, en /var/log)
   ¿es de una PERSONA?                         → /home/USUARIO

El resto de las carpetas de / (proc, sys, dev, boot, opt, srv, mnt…) es el mapa del
sistema: lo ves en el Acto IV, cuando ya sepas cómo mirarlas.

Demo 1: la raíz de esta máquina, y la página de la norma.
EOF
}

TEORIA_TIT[2]="Programas y configuración: /usr y /etc"
teoria_2() {
    cat <<'EOF'
/usr — los programas y todo lo que traen. Lo escribe apt al instalar; nadie más.

   /usr/bin         los comandos de todos: ls, grep, tar, ssh
   /usr/sbin        los de administración: useradd, sshd (los usa root)
   /usr/share/man   las páginas de man · /usr/share/doc: la documentación (lección de
                    más ayuda)
   /usr/local/bin   los programas y scripts que instalás VOS a mano, para todos los
                    usuarios. apt nunca escribe ahí: no te pisa nada en un upgrade

   type -P ls       te dice en qué archivo está un programa: /usr/bin/ls (lección de
                    más ayuda: type)

/etc — la CONFIGURACIÓN de esta máquina. Solo archivos de texto: se leen con cat o less.

   /etc/hostname         el nombre de la máquina
   /etc/hosts            nombres de máquinas escritos a mano
   /etc/passwd           las cuentas de usuario (man 5 passwd: lección de buscar ayuda)
   /etc/ssh/             la de ssh: ssh_config (el cliente) y sshd_config (el servidor)
   /etc/apt/             la de apt (los repositorios)
   /etc/NOMBRE.d/        carpetas de 'agregados': en vez de editar el archivo grande,
                         cada programa deja uno chico ahí (sudoers.d, apt.conf.d…)

   En /etc no hay programas: solo texto. Respaldar /etc es respaldar 'cómo está armada'
   la máquina.

Demos 2 y 3: /etc es texto, y /usr/bin contra /usr/local/bin.
EOF
}

TEORIA_TIT[3]="Lo que cambia y lo de las personas: /var/log, /tmp, /home y /root"
teoria_3() {
    cat <<'EOF'
/var/log — los LOGS: lo que los programas anotan mientras andan. Lo primero que se mira
   cuando algo falla.

   /var/log/syslog           lo general del sistema
   /var/log/auth.log         quién entró y quién usó sudo
   /var/log/apt/history.log  qué se instaló o quitó con apt, y cuándo
   /var/log/dpkg.log         lo mismo, paquete por paquete

   Se leen con tail (lo último es lo nuevo) o con grep (lección de buscar ayuda).

/tmp — temporales que se BORRAN al reiniciar. Cualquiera puede escribir ahí.
/var/tmp — temporales que SOBREVIVEN a un reinicio. Si lo vas a necesitar mañana, acá.

/home — una carpeta por persona: /home/alumno, /home/ana. La tuya es ~. Es lo único que
   un usuario común puede tocar sin root.
/root — la carpeta personal de root. NO es /: a / se le dice 'la raíz' del árbol, y a
   root 'el superusuario'; su casa está aparte, fuera de /home.

Demo 4: /var/log por dentro.
EOF
}

TEORIA_TIT[4]="Errores típicos, machete y dónde leerlo"
teoria_4() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ buscar el log de un servicio en /etc
    /etc es lo que se configura; lo que el programa ESCRIBE va en /var.  → /var/log
  ✘ copiar un script tuyo a /usr/bin
    Es territorio de apt: un upgrade puede pisarlo.                      → /usr/local/bin
  ✘ guardar algo importante en /tmp
    Se borra al reiniciar.                                         → /var/tmp, o tu ~
  ✘ 'la raíz' = /root
    / es el principio del árbol; /root es la carpeta de root.
  ✘ confundir ssh_config con sshd_config
    El de la d (daemon) es el del SERVIDOR; el otro, del comando ssh.

Machete:

   /etc  configuración (texto)            /var/log  logs
   /usr/bin  programas de paquetes        /usr/local/bin  los tuyos
   /usr/share/man · /usr/share/doc  manuales y documentación
   /home/USUARIO (~) · /root  las carpetas personales
   /tmp se borra · /var/tmp sobrevive

Dónde leerlo:

   man hier             →  carpeta por carpeta:  /\/etc   /\/var\/log   /\/usr\/local
   man file-hierarchy   →  la versión de systemd, más moderna

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    cat > casos.txt <<'EOF'
1 la configuración de un servicio nuevo, nginx
2 los logs que escribe nginx
3 un script que escribiste vos, para que lo usen todos los usuarios
4 un temporal que puede desaparecer al reiniciar
5 un temporal que tiene que seguir ahí mañana, después de reiniciar
6 la carpeta personal de la usuaria ana
EOF
}

# casos: número → carpetas aceptadas (la respuesta puede ser esa carpeta o una adentro)
_CASOS=([1]="/etc" [2]="/var/log" [3]="/usr/local/bin" [4]="/tmp" [5]="/var/tmp" [6]="/home/ana")
_acepta() {   # RESPUESTA LISTA → 0 si la respuesta es una de la lista o está adentro
    local r=${1%/} a
    for a in $2; do [ "$r" = "$a" ] || [[ $r == "$a"/* ]] && return 0; done
    return 1
}

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="la raíz de esta máquina, y la página de la norma"
DEMO_CMD[1]='ls /
whatis hier file-hierarchy
man hier 2>/dev/null | grep -A2 "^ */etc "'
DEMO_TXT[1]="ls / muestra las carpetas de primer nivel: casi todas son de la norma. whatis encontró
las dos páginas que la describen (sección 7). man hier tiene una entrada por carpeta: grep
-A2 muestra la línea de /etc y las 2 que siguen (A de after)."

DEMO_TIT[2]="/etc es texto: se lee con cat y head"
DEMO_CMD[2]='ls /etc/ssh
cat /etc/hostname
head -n 3 /etc/passwd'
DEMO_TXT[2]="Configuración de ssh: el cliente (ssh_config) y, si está instalado, el servidor
(sshd_config). El nombre de la máquina es una línea en /etc/hostname. Y las cuentas, una
por línea en /etc/passwd. Todo texto: nada de programas."

DEMO_TIT[3]="/usr/bin contra /usr/local/bin: lo de los paquetes y lo tuyo"
DEMO_CMD[3]='ls /usr/bin | wc -l
ls /usr/local/bin | wc -l
type -P ls grep'
DEMO_TXT[3]="/usr/bin tiene cientos de programas: los puso apt. /usr/local/bin está casi vacía:
es para lo que instales vos. type -P dice el archivo de cada programa."

DEMO_TIT[4]="/var/log por dentro"
DEMO_CMD[4]='ls /var/log | head -12
tail -n 3 /var/log/dpkg.log'
DEMO_TXT[4]="Un archivo o carpeta de log por cada parte del sistema. dpkg.log anota cada paquete que
se instaló, actualizó o quitó, con la hora: lo último está al final, por eso tail."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=uso
PASO_TXT[1]="Abrí la página del manual que describe la jerarquía de carpetas."
PASO_USO[1]='man +(7 +|-s *7 +)?(hier|file-hierarchy)'
PASO_AYUDA[1]="Está en la sección 7 del manual. Su nombre viene de 'hierarchy'."
PASO_AYUDA2[1]="apropos hierarchy la encuentra (lección de buscar ayuda). Hay dos: hier, la clásica,
y file-hierarchy, la de systemd. Las dos en la sección 7: man hier"
PASO_SOL[1]='man hier | head -5'
PASO_OK[1]="man hier tiene una entrada por carpeta, con qué va ahí: es la referencia.
Adentro, /\\/var\\/log te lleva directo a esa entrada (la \\ antes de / es porque / busca).
man file-hierarchy es la de systemd: suma /run y las carpetas de tu home (~/.config)."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="¿Cuál es la ruta completa del archivo de configuración del CLIENTE de ssh (el comando ssh)?"
PASO_RESP[2]='/etc/ssh/ssh_config'
PASO_AYUDA[2]="Configuración → /etc. Cada programa grande tiene su carpeta ahí."
PASO_AYUDA2[2]="ls /etc/ssh muestra dos archivos parecidos: uno es del cliente (el comando ssh) y otro
del servidor (el demonio sshd, con una d de 'daemon')."
PASO_SOL[2]='echo /etc/ssh/ssh_config'
PASO_OK[2]="/etc/ssh/ssh_config es del cliente; /etc/ssh/sshd_config, del servidor (si está instalado).
Confundirlos es un clásico: cambiás algo 'de ssh' y no pasa nada porque editaste el otro.
Y tu configuración personal del cliente va en ~/.ssh/config: la de tu home gana."

PASO_TIPO[3]=respuesta
PASO_TXT[3]="¿Cómo se llama esta máquina? Está escrito en un archivo de configuración."
PASO_RESP[3]='@cat /etc/hostname'
PASO_AYUDA[3]="Configuración → /etc. El archivo se llama como lo que guarda: el nombre del host."
PASO_AYUDA2[3]="cat /etc/hostname: una sola línea, con el nombre. Es el mismo que ves en el prompt,
después de la @."
PASO_SOL[3]='cat /etc/hostname'
PASO_OK[3]="Ese es el nombre de la máquina: el que aparece en el prompt después de tu usuario.
Cambiarlo es editar ese archivo (con root). Así es todo /etc: texto que se lee y se edita.
/etc/hosts, al lado, guarda nombres de OTRAS máquinas escritos a mano."

PASO_TXT[4]="Guardá en historial-apt.txt las líneas 'Commandline:' del log de apt (lo que se instaló o
quitó con apt en esta máquina)."
PASO_AYUDA[4]="Lo que un programa escribe mientras anda → /var/log. apt tiene su carpeta ahí."
PASO_AYUDA2[4]="/var/log/apt/history.log anota cada vez que se usó apt: la hora, el comando
(Commandline:) y qué paquetes cambiaron. grep se queda con las líneas que te interesan:
grep '^Commandline' /var/log/apt/history.log > historial-apt.txt"
PASO_SOL[4]="grep '^Commandline' /var/log/apt/history.log > historial-apt.txt"
PASO_OK[4]="Ese es el historial de apt de la máquina: qué se instaló, en orden.
Cuando 'algo dejó de andar desde ayer', este log y /var/log/dpkg.log son lo primero.
Los logs viejos rotan: history.log.1.gz y otros (zgrep los lee sin descomprimir)."
verificar_4() { check_conjunto "historial-apt.txt tiene las líneas Commandline del log de apt" historial-apt.txt "$(grep '^Commandline' /var/log/apt/history.log 2>/dev/null)"; }

PASO_TXT[5]="casos.txt tiene 6 cosas. Escribí en ubicacion.txt, para cada una, en qué carpeta va, una
por línea: el número y la carpeta (por ejemplo: 1 /alguna/carpeta)."
PASO_AYUDA[5]="Para cada una: ¿es configuración, un log, un programa tuyo, un temporal o de una persona?"
PASO_AYUDA2[5]="Una línea por caso, con > la primera y >> las demás (lección de ver archivos):
  echo '1 /alguna/carpeta' > ubicacion.txt
  echo '2 /otra' >> ubicacion.txt
Los dos temporales no van al mismo lugar: uno se borra al reiniciar y el otro no.
cat ubicacion.txt para mirarlo: el número, UN espacio y la carpeta."
PASO_SOL[5]="echo '1 /etc/nginx' > ubicacion.txt
echo '2 /var/log/nginx' >> ubicacion.txt
echo '3 /usr/local/bin' >> ubicacion.txt
echo '4 /tmp' >> ubicacion.txt
echo '5 /var/tmp' >> ubicacion.txt
echo '6 /home/ana' >> ubicacion.txt"
PASO_OK[5]="Esas son las respuestas de la norma, y de cualquier servidor que vayas a tocar.
Las trampas: el LOG de nginx no va con su configuración en /etc, tu script no va en
/usr/bin (apt podría pisarlo), y el temporal de mañana va en /var/tmp, no en /tmp."
verificar_5() {
    [ -f ubicacion.txt ] || { fail "existe ubicacion.txt" "un archivo" "no existe"; return; }
    local n d bien=0 mal=""
    for n in 1 2 3 4 5 6; do
        d=$(awk -v n="$n" '$1 == n {print $2; exit}' ubicacion.txt | tr -d '\r')
        if [ -n "$d" ] && _acepta "$d" "${_CASOS[n]}"; then bien=$(( bien + 1 )); else mal+="$n "; fi
    done
    if [ "$bien" = 6 ]; then pass "los 6 casos están en su carpeta"
    else fail "los 6 casos están en su carpeta" "6 de 6" "$bien de 6 (revisá: ${mal% })"; fi
}

PASO_TIPO[6]=respuesta
PASO_TXT[6]="Pensalo: ¿apt instala alguna vez archivos en /usr/local? (si o no)"
PASO_RESP[6]='no'
PASO_AYUDA[6]="¿Para quién está reservada /usr/local?"
PASO_AYUDA2[6]="La norma reserva /usr/local para lo que instala el administrador a mano. Los paquetes van
en /usr, /etc y /var; si apt escribiera en /usr/local, podría pisar lo tuyo."
PASO_SOL[6]='echo no'
PASO_OK[6]="No: /usr/local es tuyo. Por eso, si copiás un programa o un script a mano, va ahí, y un
apt upgrade no lo toca.
Y como /usr/local/bin está ANTES que /usr/bin en el PATH (lección de entorno), lo tuyo gana
sobre lo del paquete con el mismo nombre."

PASO_TIPO[7]=respuesta
PASO_TXT[7]="¿En qué archivo está el programa ls? (la ruta completa)"
PASO_RESP[7]='/usr/bin/ls|/bin/ls'
PASO_AYUDA[7]="Es un programa de un paquete. Y hay un builtin que te dice qué es cada nombre (lección de más ayuda)."
PASO_AYUDA2[7]="type ls te dice qué es ls (a veces, un alias). type -P ls te da solo la ruta del archivo
del programa."
PASO_SOL[7]='type -P ls'
PASO_OK[7]="/usr/bin/ls: un programa de un paquete, en la carpeta de los programas de paquetes.
Si alguna vez dice /usr/local/bin/ls, alguien instaló uno propio que le gana al del sistema.
(/bin/ls también vale: en Ubuntu /bin es otro nombre de /usr/bin, como vas a ver en el mapa
del sistema.)"

PASO_TIPO[8]=respuesta
PASO_TXT[8]="Para cerrar: ¿cuál es la carpeta personal del usuario root? (la ruta completa)"
PASO_RESP[8]='/root'
PASO_AYUDA[8]="No es /, aunque a las dos se les diga 'raíz'. Y no está en /home."
PASO_AYUDA2[8]="ls / la muestra: está en el primer nivel, al lado de /home. ls -d /root te confirma que
existe (adentro no podés mirar sin ser root)."
PASO_SOL[8]='ls -d /root'
PASO_OK[8]="/root. 'La raíz' (/) es el principio del árbol; /root es la casa de root.
Está fuera de /home a propósito: si /home está en otro disco y falla, root igual tiene
dónde entrar. Con eso tenés el mapa de todos los días: man hier cuando dudes."

cierre() {
    cat <<'EOF'
  1. ¿Por qué el log de un servicio no va con su configuración?
  2. ¿Qué diferencia hay entre /usr/bin y /usr/local/bin? ¿Y entre /tmp y /var/tmp?
  3. ¿Por qué /etc tiene solo archivos de texto? ¿Qué ganás con eso?
  4. ¿Qué diferencia hay entre / y /root?
EOF
}
