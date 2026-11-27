# Lección del Aula · cuentas: usuarios y grupos (desbloquea "usuarios-grupos")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
# Sin root: se lee /etc/passwd y copias de shadow y group; los comandos de alta se escriben
# en un script y el Aula los revisa con comandos simulados (no se ejecuta nada de verdad).
LECCION_ID=usuarios-grupos
LECCION_VERSION=2
LECCION_TITULO="Cuentas: usuarios y grupos (passwd, shadow, group, useradd)"
LECCION_ATOMO=usuarios-grupos
LECCION_MINUTOS=50
LECCION_COMANDOS="getent id chage useradd usermod gpasswd awk"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: una cuenta es una línea en /etc/passwd"
teoria_1() {
    cat <<'EOF'
Para el kernel no existen 'ana' ni 'feeder': existen NÚMEROS. Cada proceso lleva un UID
(user id) y una lista de GIDs (group ids), y cada archivo guarda el UID y el GID de su
dueño (lección de umask y grupos). Los nombres son una traducción que vive en archivos
de texto, y el más importante es /etc/passwd: una línea por cuenta, siete campos
separados por dos puntos.

   ana:x:1000:1000:Ana Pérez:/home/ana:/bin/bash
    │  │  │    │      │         │          └─ 7 shell: el programa que corre al entrar
    │  │  │    │      │         └──────────── 6 home: el directorio personal
    │  │  │    │      └────────────────────── 5 comentario (GECOS): nombre completo
    │  │  │    └───────────────────────────── 4 GID del grupo PRIMARIO
    │  │  └────────────────────────────────── 3 UID
    │  └───────────────────────────────────── 2 'x': la contraseña está en /etc/shadow
    └──────────────────────────────────────── 1 nombre de usuario

Todos pueden LEER /etc/passwd (ls -l: -rw-r--r--): programas como ls lo usan para
mostrar nombres en vez de números. Por eso la contraseña NO está acá (parte 2).

Los UID tienen rangos, por convención (/etc/login.defs):

   0            root: el superusuario. Para el kernel, 'root' es UID 0, se llame como se
                llame. Por eso una segunda cuenta con UID 0 es una alarma de seguridad.
   1 – 999      cuentas de SISTEMA: daemon, www-data, sshd… Las usan servicios.
   1000 en más  cuentas de PERSONAS (UID_MIN en /etc/login.defs).
   65534        nobody: el 'nadie', para lo que no debe tener ningún permiso.

El campo 7 decide si se puede entrar: las cuentas de sistema tienen /usr/sbin/nologin
(o /bin/false), que rechaza el ingreso. Una persona con nologin es una cuenta cerrada
para entrar, aunque siga existiendo (sus archivos, sus procesos de cron…).

Y el home no siempre está en /home: es lo que diga el campo 6.

Demo 1: tu línea, y las cuentas de sistema de esta máquina.
EOF
}

TEORIA_TIT[2]="shadow, group y getent: el resto de la identidad"
teoria_2() {
    cat <<'EOF'
/etc/shadow guarda las contraseñas (el hash, no el texto) y su vencimiento. Solo lo lee
root (-rw-r----- root shadow): por eso passwd tiene setuid (lección de bits especiales).

   ana:$6$Xy3…$9fQ…:20410:0:90:7:::
    │      │          │   │ │  └─ 6 días de AVISO antes de que venza
    │      │          │   │ └──── 5 MÁXIMO de días que dura (99999: nunca vence)
    │      │          │   └────── 4 MÍNIMO de días entre cambios
    │      │          └────────── 3 último cambio (en días desde el 1/1/1970)
    │      └───────────────────── 2 el hash ($6$ = SHA-512, $y$ = yescrypt)
    └──────────────────────────── 1 nombre
   (7 días de gracia después de vencer · 8 fecha en que vence la CUENTA · 9 reservado)

   El campo 2 dice mucho:
      un hash          tiene contraseña
      ! adelante       BLOQUEADA (usermod -L agrega el !; el hash queda atrás)
      ! o * solos      sin contraseña con la que se pueda entrar (lo normal en cuentas de
                       sistema; en Ubuntu, también en una persona creada sin contraseña)
      vacío            ¡sin contraseña! entra cualquiera: una alarma

/etc/group: una línea por grupo, cuatro campos.

   devs:x:1500:ana,bruno
    │   │  │     └─ los miembros SECUNDARIOS, separados por coma
    │   │  └─────── GID
    │   └────────── la contraseña del grupo (en /etc/gshadow, casi nunca se usa)
    └────────────── nombre

   El grupo PRIMARIO de alguien no aparece en esa lista: sale del campo 4 de passwd.

getent: preguntar como pregunta el sistema.

   getent passwd ana         la línea de ana       getent group devs   la de devs
   getent passwd             todas las cuentas

   ¿Por qué no grep ana /etc/passwd? Porque las cuentas pueden venir de otro lado: un
   servidor LDAP, Active Directory, systemd. El sistema las busca según
   /etc/nsswitch.conf, y getent pregunta por el mismo camino. grep solo ve el archivo.
   (Y grep ana también encontraría 'mariana'.)

   id ana   →  uid=1000(ana) gid=1000(ana) groups=1000(ana),4(adm),1500(devs)

Demos 2 y 3: getent contra grep, y id de otras cuentas.
EOF
}

TEORIA_TIT[3]="Contraseñas que vencen: chage y passwd -S"
teoria_3() {
    cat <<'EOF'
Los campos 3 a 8 de shadow se leen y se cambian con chage (change age). Tu propia cuenta
la podés MIRAR sin root:

   $ chage -l feeder
   Last password change                     : Sep 26, 2026
   Password expires                         : never
   Minimum number of days between password change : 0
   Maximum number of days between password change : 99999
   Number of days of warning before password expires : 7

   $ passwd -S feeder
   feeder P 2026-09-26 0 99999 7 -1
          │     │      │   │   │  └─ días de gracia (-1: sin límite)
          │     │      └───┴───┴──── mínimo, máximo, aviso
          │     └─────────────────── último cambio
          └───────────────────────── P: con contraseña · L: bloqueada · NP: sin

Cambiarlos sí es de root (y es materia de la LFCS):

   chage -M 90 ana        la contraseña dura 90 días como máximo (campo 5)
   chage -m 1 ana         hay que esperar 1 día entre cambios (campo 4)
   chage -W 14 ana        avisar 14 días antes (campo 6)
   chage -E 2027-03-31 ana   la CUENTA vence ese día (campo 8: ni con contraseña entra)
   chage -d 0 ana         fuerza a cambiarla en el próximo ingreso

Los valores con los que nacen las cuentas nuevas salen de /etc/login.defs (PASS_MAX_DAYS,
PASS_MIN_DAYS, PASS_WARN_AGE, UID_MIN…): cambiarlo ahí no toca a las que ya existen.

Demo 4: chage -l y passwd -S de tu cuenta.
EOF
}

TEORIA_TIT[4]="Crear y cambiar cuentas: useradd, usermod, groupadd (con root)"
teoria_4() {
    cat <<'EOF'
Estos comandos escriben en /etc/passwd, shadow y group, así que piden root. Hoy los vas a
ESCRIBIR en un script y el Aula los revisa simulados; en el acto de root los corrés.

   useradd -m -s /bin/bash -G devs,docker -c "Eva Gómez" eva
      -m           crea el home (/home/eva) copiando /etc/skel. ¡Sin -m, no hay home!
      -s SHELL     la shell (sin -s, la de /etc/default/useradd: en Ubuntu, /bin/sh)
      -G a,b       grupos SECUNDARIOS, separados por coma y sin espacios
      -g GRUPO     el grupo PRIMARIO (sin -g, se crea uno con el mismo nombre)
      -u UID · -c "comentario" · -d HOME · -e FECHA (vencimiento de la cuenta)
   passwd eva      después, la contraseña (sin ella, la cuenta no puede entrar)

   adduser eva    la versión 'amable' de Debian y Ubuntu: pregunta todo y crea el home.
                  Cómodo a mano; en scripts y en el examen se usa useradd.

usermod cambia una cuenta que ya existe, con casi las mismas opciones:

   usermod -s /bin/zsh eva          otra shell
   usermod -L eva · usermod -U eva  bloquear y desbloquear (el ! del campo 2)
   usermod -aG docker eva           SUMAR a eva al grupo docker

   ⚠ La trampa más famosa: -G solo REEMPLAZA la lista entera de grupos secundarios.
     usermod -G docker eva   deja a eva SOLO en docker: fuera de devs (y de sudo).
     Con -a (append) se suma. Siempre -aG.

   Otras formas de sumar a alguien a un grupo:
     gpasswd -a eva docker    ·   adduser eva docker   (Debian)
   Y de sacarlo:  gpasswd -d eva docker

Grupos y bajas:

   groupadd -g 1600 web     crear un grupo (con GID elegido)
   groupdel web · groupmod -n nuevo viejo
   userdel eva              borra la cuenta, pero deja su home y sus archivos
   userdel -r eva           y también el home y la casilla de correo

Los cambios de grupo valen en la PRÓXIMA sesión: eva tiene que volver a entrar (o usar
newgrp o sg) para que su proceso lleve el grupo nuevo (lección de umask y grupos).

Demo 5: lo que diría el simulador con useradd y con usermod -G sin -a.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ usermod -G docker eva   y eva perdió sudo
    -G reemplaza la lista de secundarios.   → usermod -aG docker eva

  ✘ useradd eva   y eva no tiene home, y su shell es /bin/sh
    useradd hace lo mínimo.   → useradd -m -s /bin/bash eva

  ✘ useradd -G devs, docker eva   y error
    La lista va con coma y SIN espacios: devs,docker

  ✘ sumaste a eva a un grupo y 'id' (en su sesión) no lo muestra
    El grupo se carga al entrar.   → que vuelva a entrar, o newgrp

  ✘ 'las cuentas de personas son las de /home'
    El home es lo que diga el campo 6; lo que cuenta es el UID (≥ 1000).

  ✘ grep ana /etc/passwd   y aparece mariana, o no aparece una cuenta de LDAP
    → getent passwd ana   (o grep '^ana:')

  ✘ userdel eva   y quedó /home/eva con todo adentro
    → userdel -r eva (y antes, un respaldo si hace falta)

Machete:

  getent passwd USR · getent group GRP      la línea, venga de donde venga
  id USR · groups USR                       UID, GID y grupos
  awk -F: '$3 >= 1000' /etc/passwd          cuentas de personas
  awk -F: '$7 !~ /(nologin|false)$/' …      cuentas que pueden entrar
  chage -l USR · passwd -S USR              vencimiento y estado de la contraseña
  useradd -m -s /bin/bash -G a,b USR        alta (+ passwd USR)
  usermod -aG GRP USR · gpasswd -d USR GRP  sumar a un grupo, sacar de un grupo
  usermod -L / -U USR · chage -M 90 USR     bloquear, vencimiento
  userdel -r USR · groupadd -g GID GRP

Dónde leerlo:

  man 5 passwd · man 5 shadow · man 5 group      el formato de cada campo
  man useradd  →  /-m, --create-home   /-G, --groups
  man usermod  →  /-a, --append   (la advertencia sobre -G está ahí)
  man chage    →  /-l   /-M   ·   man login.defs →  /UID_MIN

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    cat > passwd.txt <<'EOF'
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
bin:x:2:2:bin:/bin:/usr/sbin/nologin
www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin
backup:x:34:34:backup:/var/backups:/usr/sbin/nologin
sshd:x:105:65534::/run/sshd:/usr/sbin/nologin
nobody:x:65534:65534:nobody:/nonexistent:/usr/sbin/nologin
ana:x:1000:1000:Ana Pérez:/home/ana:/bin/bash
bruno:x:1001:1001:Bruno Díaz:/home/bruno:/bin/zsh
carla:x:1002:1002:Carla Ruiz:/home/carla:/usr/sbin/nologin
dario:x:1003:100::/srv/dario:/bin/bash
EOF
    cat > shadow.txt <<'EOF'
root:*:20400:0:99999:7:::
daemon:*:20400:0:99999:7:::
ana:$6$Xy3kQ$9fQhB2lW0c1v8yQ4eT7uNw:20410:0:90:7:::
bruno:!$6$Ab9pZ$0kLm2Rt5Vw8xYz1cD4fGh:20390:0:99999:7:::
carla:!:20400:0:99999:7:::
dario:$6$Qw7eR$5tYu8iOp1aSd4fGh7jKl:20415:1:30:14::20800:
EOF
    cat > group.txt <<'EOF'
root:x:0:
adm:x:4:ana
sudo:x:27:ana,dario
users:x:100:
ana:x:1000:
bruno:x:1001:
carla:x:1002:
devs:x:1500:ana,bruno
docker:x:1501:bruno
EOF
}

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="tu línea de /etc/passwd, y las cuentas de sistema"
DEMO_CMD[1]='getent passwd "$USER"
ls -l /etc/passwd /etc/shadow
awk -F: '"'"'$3 < 1000 {print $3, $1, $7}'"'"' /etc/passwd | head -8'
DEMO_TXT[1]="Tu línea tiene los siete campos: nombre, x, UID, GID, comentario, home y shell.
/etc/passwd lo lee cualquiera; /etc/shadow, no. Las cuentas con UID menor que 1000 son de
sistema, y casi todas tienen nologin: existen para que un servicio corra con ellas,
no para que alguien entre."

DEMO_TIT[2]="por dentro: getent pregunta como el sistema, grep solo mira el archivo"
DEMO_CMD[2]='grep -c . /etc/passwd; getent passwd | grep -c .
grep "^root:" /etc/passwd
getent passwd root
grep -E "^(passwd|group|shadow):" /etc/nsswitch.conf'
DEMO_TXT[2]="Acá dan lo mismo, porque las cuentas solo vienen del archivo ('files' en
nsswitch.conf). En una empresa, nsswitch suele decir también 'ldap' o 'sss', y entonces
getent ve cuentas que en /etc/passwd no están. getent es la pregunta que hace el sistema."

DEMO_TIT[3]="id: UID, grupo primario y secundarios, de cualquier cuenta"
DEMO_CMD[3]='id
id root
id nobody
groups'
DEMO_TXT[3]="id sin nada habla de vos (de tu proceso); con un nombre, de esa cuenta. El primer
grupo (gid=) es el primario, del campo 4 de passwd; los de groups= incluyen los
secundarios, que salen de las listas de /etc/group."

DEMO_TIT[4]="chage -l y passwd -S de tu cuenta"
DEMO_CMD[4]='chage -l "$USER"
passwd -S "$USER"'
DEMO_TXT[4]="Son los campos 3 a 8 de tu línea de shadow, leídos sin ser root (chage y passwd
tienen permiso especial para mostrar TU cuenta). 99999 de máximo quiere decir 'no vence'.
La P de passwd -S: tiene contraseña. Una L sería bloqueada."

DEMO_TIT[5]="por dentro: el simulador del Aula, con useradd y con usermod"
DEMO_CMD[5]='printf "%s\n" "useradd -m -s /bin/bash -G devs,docker eva" "usermod -G docker bruno" > prueba.sh
cat prueba.sh
useradd() { echo "  useradd recibió: $*"; }; usermod() { echo "  usermod recibió: $*"; }; source prueba.sh'
DEMO_TXT[5]="Ahí useradd y usermod fueron reemplazados por 'grabadoras' (funciones que solo
anotan qué opciones recibieron): no se creó ninguna cuenta. Así revisa el Aula tus pasos
11 y 12, con PATH vacío para que nada real se ejecute. En una máquina de verdad,
ese usermod -G sin -a dejaría a bruno SOLO en docker:
lo sacaría de devs."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=respuesta
PASO_TXT[1]="¿Cuál es TU UID en esta máquina? (el número)"
PASO_RESP[1]='@id -u'
PASO_AYUDA[1]="id te lo dice, o el campo 3 de tu línea en /etc/passwd."
PASO_AYUDA2[1]="Para el kernel sos un número: el UID. id muestra uid=NÚMERO(nombre); con id -u, solo
el número. También está en el tercer campo de getent passwd \$USER."
PASO_SOL[1]='id -u'
PASO_OK[1]="Ese número es lo que el kernel guarda como dueño de cada archivo que creás.
Si tu cuenta es la primera persona de la máquina, es 1000 (UID_MIN de /etc/login.defs).
Si alguien renombrara tu cuenta, tus archivos seguirían siendo tuyos: van por el número."

PASO_TIPO[2]=uso
PASO_TXT[2]="Mirá tu línea de passwd preguntando como pregunta el sistema (no con grep)."
PASO_USO[2]='getent +passwd'
PASO_AYUDA[2]="getent BASE NOMBRE, con la base passwd."
PASO_AYUDA2[2]="getent consulta las bases del sistema (passwd, group, hosts…) por el mismo camino
que usan los programas, según /etc/nsswitch.conf: archivos, LDAP, lo que haya.
La forma: getent passwd ___"
PASO_SOL[2]='getent passwd "$USER"'
PASO_OK[2]="Tus siete campos: nombre, x, UID, GID, comentario, home y shell.
En esta máquina da lo mismo que grep '^tu-usuario:' /etc/passwd, pero en un servidor
con LDAP, getent también ve las cuentas que no están en el archivo.
Lo mismo para grupos: getent group NOMBRE."

PASO_TIPO[3]=respuesta
PASO_TXT[3]="En passwd.txt (una copia de otra máquina): ¿qué shell tiene bruno?"
PASO_RESP[3]='/bin/zsh|zsh'
PASO_AYUDA[3]="Es el último campo de su línea."
PASO_AYUDA2[3]="Los campos se separan con dos puntos y la shell es el séptimo. Buscá la línea que
EMPIEZA con bruno: (con el ^ y los dos puntos, para no encontrar otro nombre que lo
contenga)."
PASO_SOL[3]="grep '^bruno:' passwd.txt | cut -d: -f7"
PASO_OK[3]="/bin/zsh: es lo que corre cuando bruno entra.
grep '^bruno:' es la forma segura: grep bruno solo también encontraría a 'brunoso'.
Para cambiarla (con root): usermod -s /bin/bash bruno, o chsh."

PASO_TXT[4]="Guardá en sistema.txt los nombres de las cuentas de passwd.txt con UID MENOR que 1000
(uno por línea)."
PASO_AYUDA[4]="Comparar números en una columna: awk con -F:."
PASO_AYUDA2[4]="awk separa por dos puntos con -F:, y \$3 es el UID. Una condición sin acción imprime la
línea entera; con {print \$1}, solo el nombre. La forma:
awk -F: '\$3 ___ 1000 {print \$1}' passwd.txt > sistema.txt"
PASO_SOL[4]="awk -F: '\$3 < 1000 {print \$1}' passwd.txt > sistema.txt"
PASO_OK[4]="Seis: root, daemon, bin, www-data, backup y sshd.
nobody (65534) no entra, aunque también es una cuenta de sistema: el rango es una
convención, y nobody es la excepción famosa.
Con cut no se podía: cut corta, pero no compara números."
verificar_4() { check_conjunto "sistema.txt tiene las cuentas con UID < 1000" sistema.txt "$(awk -F: '$3 < 1000 {print $1}' passwd.txt)"; }

PASO_TXT[5]="Guardá en login.txt los nombres de las cuentas de passwd.txt que PUEDEN ENTRAR: las que
no tienen nologin ni false como shell."
PASO_AYUDA[5]="Una condición sobre el campo 7. En awk, !~ es 'no coincide con'."
PASO_AYUDA2[5]="nologin aparece como /usr/sbin/nologin (y a veces /sbin/nologin); false, como
/bin/false. Con una regex que mire el final del campo 7 cubrís todas:
awk -F: '\$7 !~ /(nologin|false)\$/ {print \$1}'  (también sirve un grep -v y un cut)"
PASO_SOL[5]="awk -F: '\$7 !~ /(nologin|false)\$/ {print \$1}' passwd.txt > login.txt"
PASO_OK[5]="Cuatro: root, ana, bruno y dario.
carla tiene UID de persona (1002) pero nologin: es una cuenta deshabilitada para entrar.
Y root sí puede: tener UID 0 no le cambia la shell. (En Ubuntu se le bloquea la
contraseña, que es otra cosa: el campo 2 de shadow, paso 7.)"
verificar_5() { check_conjunto "login.txt tiene las cuentas que pueden entrar" login.txt "$(awk -F: '$7 !~ /(nologin|false)$/ {print $1}' passwd.txt)"; }

PASO_TIPO[6]=respuesta
PASO_TXT[6]="¿Cuál es el directorio personal de dario, según passwd.txt?"
PASO_RESP[6]='/srv/dario|/srv/dario/'
PASO_AYUDA[6]="El campo 6. No supongas: leelo."
PASO_AYUDA2[6]="El home es el sexto campo de la línea, y es lo que use el sistema (cd sin nada, ~, el
lugar donde busca .bashrc). No tiene por qué estar en /home."
PASO_SOL[6]="grep '^dario:' passwd.txt | cut -d: -f6"
PASO_OK[6]="/srv/dario: no siempre es /home/NOMBRE.
Para dario, ~ y cd sin argumentos llevan ahí, y ahí se busca su .bashrc.
Además, su grupo primario es el 100 (users), no uno propio: también lo dice su línea."

PASO_TIPO[7]=respuesta
PASO_TXT[7]="En shadow.txt: ¿qué cuentas de PERSONAS (ana, bruno, carla, dario) no pueden entrar
con contraseña? (los nombres, separados por espacio)"
PASO_RESP[7]='bruno carla|carla bruno|bruno, carla|carla, bruno|bruno y carla|carla y bruno|bruno,carla|carla,bruno'
PASO_AYUDA[7]="Mirá el campo 2 de cada una: ¿con qué empieza?"
PASO_AYUDA2[7]="Un hash ( \$6\$… ) es una contraseña. Un ! adelante del hash es una cuenta BLOQUEADA
(usermod -L o passwd -l): el hash sigue ahí, pero no coincide nunca. Un ! solo es una
cuenta sin contraseña utilizable."
PASO_SOL[7]="awk -F: '\$2 ~ /^[!*]/ {print \$1}' shadow.txt | grep -vxE 'root|daemon'"
PASO_OK[7]="bruno y carla. bruno está bloqueado: tiene !\$6\$…, y usermod -U le sacaría el ! y
volvería a entrar con su contraseña de siempre.
carla tiene solo !: nunca le pusieron contraseña (y además tiene nologin).
Ojo: bloquear la contraseña no impide entrar con una clave SSH. Para eso, nologin o
chage -E (que la cuenta venza)."

PASO_TIPO[8]=respuesta
PASO_TXT[8]="En shadow.txt: ¿cada cuántos días, como MÁXIMO, tiene que cambiar su contraseña dario?"
PASO_RESP[8]='30'
PASO_AYUDA[8]="Contá los campos de shadow: el máximo es el quinto."
PASO_AYUDA2[8]="Los campos 3 a 6 son: último cambio, mínimo, máximo y aviso (man 5 shadow). Para
dario: 20415 (último cambio), 1 (mínimo), ___ (máximo), 14 (aviso)."
PASO_SOL[8]="grep '^dario:' shadow.txt | cut -d: -f5"
PASO_OK[8]="30: la contraseña de dario dura un mes; 14 días antes empieza a avisar.
Se pone con chage -M 30 dario, y el mínimo de 1 día con chage -m 1 (para que no la
cambie y la vuelva a poner al instante).
Su campo 8 (20800) es otra cosa: el día en que vence la CUENTA entera (chage -E)."

PASO_TIPO[9]=uso
PASO_TXT[9]="Mirá cuándo vence la contraseña de TU cuenta, con el comando que muestra la 'edad' de
las contraseñas."
PASO_USO[9]='chage +(-l|--list)|passwd +(-S|--status)'
PASO_AYUDA[9]="change age: chage, con la opción de listar."
PASO_AYUDA2[9]="Cambiar los valores es de root, pero MIRAR tu propia cuenta no: chage -l TU_USUARIO
(o passwd -S, más corto). Son los campos 3 a 8 de tu línea en shadow, que no podés leer
directo."
PASO_SOL[9]='chage -l "$USER"'
PASO_OK[9]="Si dice 'never' y 99999, tu contraseña no vence: es lo que trae Ubuntu por defecto
(PASS_MAX_DAYS en /etc/login.defs).
En un servidor de empresa suele haber 90 o 180 días, y eso se pone con chage -M.
Cambiar login.defs solo afecta a las cuentas que se creen después."

PASO_TIPO[10]=respuesta
PASO_TXT[10]="Pensalo con group.txt: bruno está en devs y docker. Alguien corre  usermod -G web bruno
¿En cuántos grupos SECUNDARIOS queda bruno?"
PASO_RESP[10]='1|uno|uno solo|en 1'
PASO_AYUDA[10]="¿-G suma o reemplaza?"
PASO_AYUDA2[10]="man usermod, en -G: la lista nueva REEMPLAZA a la anterior; si el usuario estaba en
un grupo que no está en la lista, lo sacan. Para sumar hace falta -a (append)."
PASO_SOL[10]='echo 1'
PASO_OK[10]="Uno: web. -G reemplazó la lista entera, y bruno salió de devs y de docker.
Es el error más caro: con usermod -G docker vos, te sacás de sudo y te quedás sin root.
Siempre usermod -aG GRUPO USUARIO (o gpasswd -a USUARIO GRUPO)."

PASO_TXT[11]="Para el día que tengas root: escribí en alta.sh el comando que crea la cuenta eva, CON su
home, con /bin/bash como shell y en los grupos secundarios devs y docker. (El Aula lo
revisa con comandos simulados: no se crea nada.)"
PASO_AYUDA[11]="useradd, con una opción para cada cosa: el home, la shell y los grupos."
PASO_AYUDA2[11]="useradd por defecto no crea el home y usa /bin/sh. -m crea el home, -s pone la shell,
-G la lista de grupos secundarios (con coma y sin espacios). La forma:
echo 'useradd -m -s ___ -G ___,___ eva' > alta.sh"
PASO_SOL[11]="echo 'useradd -m -s /bin/bash -G devs,docker eva' > alta.sh"
PASO_OK[11]="Con root, eso crearía eva con /home/eva (copiado de /etc/skel), bash, y en devs y
docker. Su grupo primario sería uno nuevo llamado eva (USERGROUPS_ENAB en login.defs).
Faltaría passwd eva: sin contraseña, no puede entrar.
adduser eva hace casi lo mismo preguntando; en el examen y en scripts, useradd."
verificar_11() {
    [ -f alta.sh ] || { fail "alta.sh tiene el comando" "un archivo alta.sh" "no existe"; return; }
    local c r
    IFS=$'\t' read -r c r < <(simular alta.sh useradd | grep '^useradd')
    [ "${c:-}" = useradd ] || { fail "alta.sh usa useradd" "una llamada a useradd" "ninguna"; return; }
    leer_opciones "$r" "sGgucdekKpb" "shell groups gid uid comment home-dir expiredate skel key password base-dir"
    if [ -n "${OPT[m]-}${OPT[create-home]-}" ]; then pass "crea el home"; else fail "crea el home" "una opción para crear el home" "no está"; fi
    check_eq "la shell es /bin/bash" /bin/bash "${OPT[s]-${OPT[shell]-}}"
    check_eq "los grupos secundarios son devs y docker" "$(printf 'devs\ndocker')" "$(conjunto_lista "${OPT[G]-${OPT[groups]-}}")"
    check_eq "la cuenta se llama eva" eva "${POS[-1]-}"
}

PASO_TXT[12]="Y en sumar.sh: el comando que SUMA a dario al grupo docker, sin sacarlo de los grupos
en los que ya está."
PASO_AYUDA[12]="usermod, con -G y la opción que hace que sume en vez de reemplazar."
PASO_AYUDA2[12]="usermod -G solo reemplaza la lista (paso 10). Con -a (append) se agrega a la lista que
ya tiene. Van juntas: -aG GRUPO. También sirve gpasswd -a USUARIO GRUPO."
PASO_SOL[12]="echo 'usermod -aG docker dario' > sumar.sh"
PASO_OK[12]="usermod -aG docker dario lo suma a docker y lo deja en sudo.
gpasswd -a dario docker y adduser dario docker (en Debian) hacen lo mismo.
Y recordá: el grupo nuevo le vale a dario recién cuando vuelva a entrar (o con newgrp)."
verificar_12() {
    [ -f sumar.sh ] || { fail "sumar.sh tiene el comando" "un archivo sumar.sh" "no existe"; return; }
    local c r ok=0 motivo="ninguna llamada a usermod, gpasswd ni adduser"
    while IFS=$'\t' read -r c r; do
        case $c in
            usermod) leer_opciones "$r" "GgsdlLcueUfp" "groups gid shell home login comment uid expiredate inactive password"
                     if [ -z "${OPT[a]-}${OPT[append]-}" ]; then motivo="usermod sin -a: así REEMPLAZA los grupos"
                     elif ! conjunto_lista "${OPT[G]-${OPT[groups]-}}" | grep -qx docker; then motivo="usermod no recibe el grupo docker"
                     elif [ "${POS[-1]-}" != dario ]; then motivo="usermod no es para dario"
                     else ok=1; fi ;;
            gpasswd) leer_opciones "$r" "adMArg" "add delete members administrators"
                     [ "${OPT[a]-${OPT[add]-}}" = dario ] && [ "${POS[-1]-}" = docker ] && ok=1 || motivo="gpasswd sin -a dario docker" ;;
            adduser) [ "$r" = $'dario\tdocker' ] && ok=1 || motivo="adduser con otros argumentos" ;;
        esac
    done < <(simular sumar.sh usermod gpasswd adduser)
    if [ "$ok" = 1 ]; then pass "sumar.sh suma a dario a docker sin sacarlo de sus grupos"; else fail "sumar.sh suma a dario a docker sin sacarlo de sus grupos" "sumar, no reemplazar" "$motivo"; fi
}

cierre() {
    cat <<'EOF'
  1. ¿Qué siete campos tiene una línea de /etc/passwd? ¿Por qué la contraseña no está ahí?
  2. ¿Cómo distinguís una cuenta de sistema de una de persona? ¿Y una que puede entrar de
     una que no?
  3. ¿Qué diferencia hay entre una contraseña bloqueada, una sin contraseña y una cuenta
     vencida?
  4. ¿Por qué getent y no grep sobre /etc/passwd?
  5. ¿Qué hace usermod -G sin -a, y por qué es peligroso?
EOF
}
