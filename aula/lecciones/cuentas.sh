# Lección del Aula · cuentas con root: crear, cambiar y borrar usuarios y grupos (desbloquea "cuentas")
# Versión 2. Se hace ADENTRO del contenedor lab, como root (LECCION_LXD=1): cada vez que la
# empezás, lab vuelve a su snapshot limpio y se arma el escenario (bruno, carla, dario, viejo).
LECCION_ID=cuentas
LECCION_VERSION=2
LECCION_LXD=1
LECCION_TITULO="Cuentas con root: useradd, usermod, passwd, chage, groupadd, userdel"
LECCION_ATOMO=cuentas
LECCION_MINUTOS=50
LECCION_COMANDOS="useradd usermod passwd chpasswd chage groupadd gpasswd userdel id getent"
LECCION_REQUIERE="lxc"
LECCION_INSTALAR="hacé primero la lección lxd (aula empezar lxd)"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: los comandos escriben en cuatro archivos (y en /home)"
teoria_1() {
    cat <<'EOF'
En la lección de cuentas (Acto III) LEÍSTE los archivos de las cuentas. Ahora los vas a
CAMBIAR, como root, adentro del contenedor lab. Para entrar:

   lxc exec lab -- bash          una shell de root adentro (el prompt dice root@lab)

Todo lo de esta lección es, en el fondo, escribir en cuatro archivos:

   /etc/passwd    una línea por cuenta: nombre, UID, GID primario, home, shell
   /etc/shadow    el hash de la contraseña y su vencimiento (solo root lo lee)
   /etc/group     una línea por grupo, con sus miembros secundarios
   /etc/gshadow   lo mismo que shadow, para grupos (casi nunca se toca)

   + la carpeta /home/USUARIO, que se crea copiando /etc/skel (los .bashrc y .profile
     iniciales: lo que pongas en /etc/skel lo reciben todas las cuentas nuevas)

Los comandos existen para no editar esos archivos a mano: los escriben bien, los bloquean
mientras tanto (si dos procesos los tocaran a la vez, se corrompen) y hacen lo de alrededor
(crear el home, el grupo, copiar skel).

   useradd · usermod · userdel      cuentas            (shadow-utils: los del examen)
   groupadd · groupmod · groupdel   grupos
   passwd · chpasswd · chage        contraseñas y vencimientos
   gpasswd                          miembros de un grupo
   adduser · deluser                las versiones 'amables' de Debian (preguntan todo)

   Si alguna vez hay que editar a mano: vipw (passwd) y vigr (group), que bloquean el
   archivo y revisan el formato. Nunca nano /etc/passwd.

Los valores por defecto (UID desde 1000, home sí o no, shell) salen de /etc/login.defs y de
/etc/default/useradd (useradd -D los muestra).

Demo 1: los cuatro archivos y los valores por defecto, dentro de lab.
EOF
}

TEORIA_TIT[2]="Crear y cambiar cuentas: useradd y usermod"
teoria_2() {
    cat <<'EOF'
   useradd -m -s /bin/bash -c "Ana Pérez" ana
      -m            crea /home/ana (copiando /etc/skel). SIN -m no hay home
      -s SHELL      la shell (sin -s, la de /etc/default/useradd)
      -c "texto"    el comentario (el nombre completo)
      -G a,b        grupos secundarios (deben existir)
      -g GRUPO      el grupo primario (sin -g: se crea uno con su nombre, USERGROUPS_ENAB)
      -u UID        un UID elegido     -d HOME   otro home    -e FECHA   la cuenta vence
      -r            cuenta de SISTEMA: UID < 1000, sin home (salvo -m), para un servicio

   usermod: lo mismo sobre una cuenta que ya existe
      usermod -aG devs bruno      SUMAR a un grupo (sin -a: REEMPLAZA todos los secundarios)
      usermod -G soporte carla    dejarla SOLO en soporte (a veces es lo que querés)
      usermod -s /usr/sbin/nologin dario     que no pueda entrar (la cuenta sigue)
      usermod -L bruno · -U bruno            bloquear / desbloquear la contraseña (el !)
      usermod -l nuevo viejo                 renombrar (el home no cambia solo: -d -m)
      usermod -e 2027-01-31 ana              que la cuenta venza ese día

   Comprobar SIEMPRE después:
      id bruno                  uid, gid y grupos
      getent passwd bruno       su línea
      grep bruno /etc/group     en qué grupos figura

   ⚠ Los grupos nuevos valen en la PRÓXIMA sesión de esa persona: si bruno ya estaba
     conectado, su shell sigue con los grupos de antes (newgrp, o volver a entrar).

Demo 2: useradd con y sin -m, y lo que copia /etc/skel.
EOF
}

TEORIA_TIT[3]="Contraseñas y vencimientos: passwd, chpasswd, chage"
teoria_3() {
    cat <<'EOF'
   passwd ana                  ponerle (o cambiarle) la contraseña: la pide dos veces
   passwd                      sin nombre, la tuya
   echo 'ana:S3cret0!' | chpasswd     sin preguntar: para scripts (¡queda en el historial!)
   passwd -l ana · passwd -u ana      bloquear / desbloquear (lo mismo que usermod -L/-U)
   passwd -S ana               el estado: P (tiene), L (bloqueada), NP (sin contraseña)
   passwd -e ana               vencerla YA: la tiene que cambiar al próximo ingreso

   Lo que pasa en /etc/shadow, campo 2:
      sin contraseña      !    (o *)
      con contraseña      $y$j9T$…    (yescrypt; $6$ si es SHA-512)
      bloqueada           !$y$j9T$…   (el mismo hash con un ! adelante: no coincide nunca)

chage cambia los campos 3 a 8 de shadow (la 'edad' de la contraseña):

   chage -M 90 ana         máximo 90 días (campo 5)          -m 1   mínimo entre cambios
   chage -W 7 ana          avisar 7 días antes (campo 6)     -I 10  días de gracia
   chage -E 2027-06-30 ana la CUENTA vence ese día (campo 8)
   chage -d 0 ana          forzar el cambio en el próximo ingreso
   chage -l ana            verlos (sin root, solo los tuyos)

   Bloquear la contraseña NO impide entrar con una clave de ssh. Para cortar del todo:
   usermod -s /usr/sbin/nologin, o chage -E 1 (la cuenta venció en 1970).

Demo 3: el campo 2 de shadow antes, con contraseña y bloqueada.
EOF
}

TEORIA_TIT[4]="Grupos, cuentas de sistema y borrar"
teoria_4() {
    cat <<'EOF'
   groupadd devs                 un grupo (GID siguiente libre)
   groupadd -g 2000 devs         con GID elegido      groupadd -r svc   de sistema
   groupmod -n nuevo viejo       renombrar            groupdel devs     borrar (si no es
                                                      el primario de nadie)
   gpasswd -a bruno devs         sumar a bruno        gpasswd -d bruno devs   sacarlo
   gpasswd -M ana,bruno devs     la lista ENTERA de miembros (reemplaza)

   Sumar a alguien: usermod -aG devs bruno  =  gpasswd -a bruno devs  (los dos sirven).
   Sacarlo de UNO solo: gpasswd -d (con usermod habría que reescribir la lista).

Cuentas de SISTEMA, para servicios (no para personas):

   useradd -r -s /usr/sbin/nologin -d /var/lib/backup -M svc-backup
      -r        UID < 1000 (SYS_UID_MIN..SYS_UID_MAX de login.defs)
      -s nologin  nadie entra con ella      -M  no crear home   (-d: dónde 'vive' igual)

   Así corren www-data, sshd o postgres: con su propia identidad y sin poder entrar.

Borrar:

   userdel bruno         saca la cuenta, DEJA /home/bruno y sus archivos (que quedan con
                         un UID sin nombre: 'huérfanos', lección de dueños)
   userdel -r bruno      saca también el home y su casilla de correo
   ⚠ antes, fijate qué procesos tiene (pgrep -u bruno) y qué archivos fuera de su home
     (find / -xdev -user bruno): userdel -r no los busca.

Demo 4: gpasswd, y una cuenta de sistema.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ useradd ana   y ana no tiene home, y su shell es /bin/sh
    useradd hace lo mínimo.   → useradd -m -s /bin/bash ana

  ✘ usermod -G devs bruno   y bruno salió de todos sus otros grupos
    -G reemplaza.   → usermod -aG devs bruno  (o gpasswd -a bruno devs)

  ✘ useradd -G devs ana   y 'group devs does not exist'
    Primero el grupo.   → groupadd devs

  ✘ 'user ana is currently used by process 1234'   al borrar o renombrar
    Tiene algo corriendo.   → pkill -u ana (o esperar), y después userdel

  ✘ nano /etc/passwd   y un : de menos deja una cuenta rota (o a todos sin entrar)
    → los comandos, o vipw

  ✘ echo 'ana:clave' | chpasswd   en un servidor compartido
    Queda en tu historial.   → passwd ana (la pide sin mostrarla)

  ✘ passwd -l ana   y ana igual entra por ssh
    Bloquea la CONTRASEÑA, no la cuenta.   → usermod -s /usr/sbin/nologin o chage -E 1

Machete:

  useradd -m -s /bin/bash [-c TXT] [-G a,b] [-u UID] USR · useradd -r -s /usr/sbin/nologin -M SVC
  usermod -aG GRP USR · -G GRP (reemplaza) · -s SHELL · -L / -U · -l NUEVO · -e FECHA
  passwd USR · chpasswd · passwd -S / -l / -u / -e · chage -M -m -W -E -d · chage -l
  groupadd [-g GID] [-r] GRP · groupmod -n · groupdel · gpasswd -a / -d / -M
  userdel [-r] USR · id · getent passwd/group · useradd -D · /etc/skel · /etc/login.defs

Dónde leerlo:

  man useradd  →  /-m, --create-home   /-r, --system   /-G, --groups
  man usermod  →  /-a, --append   /-L, --lock
  man chage · man passwd → /-S · man gpasswd · man userdel → /-r
  man 5 shadow · man login.defs → /SYS_UID_MIN

Con esto ya podés ir a los pasos: aula paso   (y entrá a lab: lxc exec lab -- bash)
EOF
}

preparar() {
    lab_restaurar || return 1
    en_lab "groupadd ventas && groupadd soporte \
        && useradd -m -s /bin/bash -G ventas bruno && echo 'bruno:Bruno123!' | chpasswd \
        && useradd -m -s /bin/bash -G ventas,soporte carla \
        && useradd -m -s /bin/bash dario \
        && useradd -m -s /bin/bash viejo && echo 'cosas de viejo' > /home/viejo/notas.txt" >/dev/null 2>&1
}

_shadow() { en_lab "getent shadow '$1' | cut -d: -f$2" 2>/dev/null; }
_secundarios() { en_lab "id -nG '$1' 2>/dev/null | tr ' ' '\n' | grep -vx '$1' | sort | tr '\n' ' '" 2>/dev/null; }

# ── demos (corren adentro de lab, desde tu VM) ──────────────────────────────
DEMO_TIT[1]="los cuatro archivos y los valores por defecto"
DEMO_CMD[1]='lxc exec $LAB -- ls -l /etc/passwd /etc/shadow /etc/group /etc/gshadow
lxc exec $LAB -- useradd -D
lxc exec $LAB -- grep -E "^(UID_MIN|UID_MAX|SYS_UID_MAX|USERGROUPS_ENAB|PASS_MAX_DAYS)" /etc/login.defs'
DEMO_TXT[1]="passwd y group los lee cualquiera; shadow y gshadow, solo root (y el grupo shadow).
useradd -D muestra lo que usa si no le decís nada (la shell, el /etc/skel). login.defs, los
rangos de UID y si crea un grupo por persona."

DEMO_TIT[2]="por dentro: useradd con y sin -m, y lo que copia /etc/skel"
DEMO_CMD[2]='lxc exec $LAB -- bash -c "useradd demo1; useradd -m demo2; ls -d /home/demo*; ls -A /etc/skel; ls -A /home/demo2"
lxc exec $LAB -- bash -c "getent passwd demo1 demo2; userdel demo1; userdel -r demo2"'
DEMO_TXT[2]="demo1 no tiene home (ni carpeta, ni .bashrc); demo2 sí, con una copia de /etc/skel.
Las dos tienen /bin/sh de shell: es lo que dice useradd -D. Por eso, para personas, siempre
-m y -s /bin/bash."

DEMO_TIT[3]="el campo 2 de shadow: sin contraseña, con contraseña y bloqueada"
DEMO_CMD[3]='lxc exec $LAB -- bash -c "useradd -m demo3; getent shadow demo3 | cut -d: -f1,2"
lxc exec $LAB -- bash -c "echo demo3:Prueba123! | chpasswd; getent shadow demo3 | cut -c1-30"
lxc exec $LAB -- bash -c "passwd -l demo3 >/dev/null; getent shadow demo3 | cut -c1-30; passwd -S demo3; userdel -r demo3"'
DEMO_TXT[3]="Sin contraseña: '!'. Con contraseña: el hash (\$y\$ es yescrypt). Bloqueada: el MISMO hash
con un ! adelante, por eso desbloquear (passwd -u) devuelve la contraseña de antes.
passwd -S lo resume: P, L o NP."

DEMO_TIT[4]="gpasswd, y una cuenta de sistema"
DEMO_CMD[4]='lxc exec $LAB -- bash -c "groupadd demo-g; gpasswd -a dario demo-g; getent group demo-g; gpasswd -d dario demo-g; getent group demo-g; groupdel demo-g"
lxc exec $LAB -- bash -c "useradd -r -s /usr/sbin/nologin -M svc-demo; getent passwd svc-demo; ls -d /home/svc-demo 2>&1; userdel svc-demo"'
DEMO_TXT[4]="gpasswd -a y -d suman y sacan a una persona de un grupo, sin tocar los demás. La cuenta de
sistema recibió un UID menor que 1000, nologin, y no tiene home: así corren los servicios."

# ── pasos (adentro de lab, como root) ───────────────────────────────────────
PASO_TXT[1]="Adentro de lab: creá la cuenta ana, CON su carpeta personal y con /bin/bash como shell."
PASO_AYUDA[1]="useradd, con una opción para el home y otra para la shell."
PASO_AYUDA2[1]="useradd sin opciones no crea el home y usa /bin/sh. -m crea /home/ana copiando /etc/skel;
-s elige la shell. La forma: useradd -m -s /bin/bash ana"
PASO_SOL[1]='useradd -m -s /bin/bash ana'
PASO_OK[1]="ana existe: una línea en /etc/passwd, otra en /etc/shadow (todavía con '!': sin contraseña),
un grupo ana en /etc/group y /home/ana con los archivos de /etc/skel.
Sin -m, la cuenta existiría igual, pero al entrar no tendría dónde estar."
verificar_1() {
    check_eq "ana tiene /bin/bash" /bin/bash "$(en_lab 'getent passwd ana | cut -d: -f7' 2>/dev/null)"
    if en_lab 'test -d /home/ana && test -e /home/ana/.bashrc' 2>/dev/null; then pass "ana tiene su carpeta personal (con lo de /etc/skel)"
    else fail "ana tiene su carpeta personal (con lo de /etc/skel)" "/home/ana con .bashrc" "no está"; fi
}

PASO_TIPO[2]=respuesta
PASO_TXT[2]="¿Qué UID recibió ana?"
PASO_RESP[2]='@en_lab "id -u ana"'
PASO_AYUDA[2]="id te lo dice."
PASO_AYUDA2[2]="id ana muestra uid=NÚMERO(ana) gid=… groups=…. useradd le dio el siguiente UID libre a
partir de UID_MIN (1000 en login.defs)."
PASO_SOL[2]='id -u ana'
PASO_OK[2]="El siguiente libre después de los que ya había (ubuntu tiene 1000, y el escenario creó a
bruno, carla, dario y viejo). Con -u 1500 lo elegías vos.
Es ese número, no el nombre, lo que queda guardado como dueño de cada archivo de ana."

PASO_TXT[3]="Ponele una contraseña a ana (la que quieras)."
PASO_AYUDA[3]="passwd la pide dos veces; chpasswd la toma de la entrada."
PASO_AYUDA2[3]="passwd ana te la pide sin mostrarla. Para un script: echo 'ana:LaClave123!' | chpasswd
(pero queda en el historial). Después, el campo 2 de getent shadow ana es un hash."
PASO_SOL[3]="echo 'ana:Prueba123!' | chpasswd"
PASO_OK[3]="El '!' de shadow se convirtió en un hash (\$y\$…: yescrypt). La contraseña en sí no está en
ningún lado: al entrar, se calcula el hash de lo que tipeás y se compara.
passwd -S ana ahora dice P (tiene contraseña)."
verificar_3() { local h; h=$(_shadow ana 2); if [[ $h == \$* ]]; then pass "ana tiene contraseña (un hash en shadow)"; else fail "ana tiene contraseña (un hash en shadow)" "un hash que empieza con \$" "${h:-nada}"; fi; }

PASO_TXT[4]="Creá el grupo devs con el GID 2000."
PASO_AYUDA[4]="groupadd, con la opción del número."
PASO_AYUDA2[4]="groupadd NOMBRE usa el siguiente GID libre; -g lo elige: groupadd -g 2000 devs. Sirve para que
un grupo tenga el MISMO número en varias máquinas (por ejemplo, con carpetas compartidas por red)."
PASO_SOL[4]='groupadd -g 2000 devs'
PASO_OK[4]="getent group devs → devs:x:2000: (todavía sin miembros).
Elegir el GID importa cuando hay archivos compartidos entre máquinas: lo que viaja es el
número, y en cada máquina tiene que significar el mismo grupo."
verificar_4() { check_eq "devs existe con el GID 2000" 2000 "$(en_lab 'getent group devs | cut -d: -f3' 2>/dev/null)"; }

PASO_TXT[5]="bruno está en el grupo ventas. Sumalo también a devs, sin sacarlo de ventas."
PASO_AYUDA[5]="usermod, con -G y la opción que suma (o gpasswd)."
PASO_AYUDA2[5]="usermod -G sola REEMPLAZA la lista de secundarios (bruno saldría de ventas). Con -a, suma:
usermod -aG devs bruno. O: gpasswd -a bruno devs."
PASO_SOL[5]='usermod -aG devs bruno'
PASO_OK[5]="id bruno: ventas y devs. Con usermod -G devs bruno (sin -a), habría quedado solo en devs.
Si bruno estuviera conectado, el grupo nuevo le valdría recién al volver a entrar (o con
newgrp devs)."
verificar_5() { check_eq "bruno está en devs y en ventas" "devs ventas " "$(_secundarios bruno)"; }

PASO_TXT[6]="carla está en ventas y en soporte. Pasó a soporte de tiempo completo: dejala SOLO en soporte."
PASO_AYUDA[6]="Acá sí sirve que -G reemplace. O sacarla de un grupo solo."
PASO_AYUDA2[6]="usermod -G soporte carla reemplaza la lista por 'soporte' (lo que querés ahora). Otra forma,
más precisa: gpasswd -d carla ventas (la saca de ventas y no toca nada más)."
PASO_SOL[6]='gpasswd -d carla ventas >/dev/null'
PASO_OK[6]="id carla: solo soporte (más su grupo primario, carla).
Las dos formas sirven: usermod -G reemplaza todo de una; gpasswd -d saca de un grupo solo
y es más seguro cuando la persona está en muchos."
verificar_6() { check_eq "carla está solo en soporte" "soporte " "$(_secundarios carla)"; }

PASO_TXT[7]="Hacé que la contraseña de ana venza cada 90 días, y que le avise 7 días antes."
PASO_AYUDA[7]="chage, con el máximo de días y el aviso."
PASO_AYUDA2[7]="chage -M DÍAS es el máximo (campo 5 de shadow); -W DÍAS, el aviso (campo 6). Se pueden juntar:
chage -M 90 -W 7 ana. chage -l ana los muestra."
PASO_SOL[7]='chage -M 90 -W 7 ana'
PASO_OK[7]="chage -l ana: Maximum 90, warning 7. Desde el último cambio, a los 83 días empieza a
avisar, y a los 90 la obliga a cambiarla al entrar.
Para todas las cuentas NUEVAS: PASS_MAX_DAYS y PASS_WARN_AGE en /etc/login.defs."
verificar_7() { check_eq "máximo 90 días, aviso 7" "90 7" "$(_shadow ana 5) $(_shadow ana 6)"; }

PASO_TXT[8]="Bloqueá la contraseña de bruno (que no pueda entrar con ella, pero sin borrarla)."
PASO_AYUDA[8]="usermod o passwd tienen una opción de bloqueo."
PASO_AYUDA2[8]="usermod -L bruno (o passwd -l bruno) le agrega un ! adelante al hash: ninguna contraseña
coincide. usermod -U lo saca y vuelve la de antes."
PASO_SOL[8]='usermod -L bruno'
PASO_OK[8]="El hash de bruno ahora empieza con '!'. passwd -S bruno dice L.
Ojo: bloquea solo la CONTRASEÑA. Si bruno tuviera una clave de ssh, igual entraría: para
eso, nologin (el paso que sigue) o chage -E 1."
verificar_8() { local h; h=$(_shadow bruno 2); if [[ $h == '!$'* ]]; then pass "la contraseña de bruno está bloqueada (! adelante del hash)"; else fail "la contraseña de bruno está bloqueada (! adelante del hash)" "!\$…" "${h:0:6}…"; fi; }

PASO_TXT[9]="dario ya no tiene que poder entrar al sistema, pero su cuenta tiene que seguir existiendo."
PASO_AYUDA[9]="Cambiale la shell por la que rechaza el ingreso."
PASO_AYUDA2[9]="La shell (campo 7) es lo que corre al entrar. /usr/sbin/nologin muestra un mensaje y corta.
usermod -s /usr/sbin/nologin dario"
PASO_SOL[9]='usermod -s /usr/sbin/nologin dario'
PASO_OK[9]="dario sigue existiendo (sus archivos, sus tareas de cron), pero no puede abrir una sesión: ni
con contraseña ni con ssh.
Es lo que se hace cuando alguien se va de la empresa y todavía hay que revisar sus cosas."
verificar_9() { check_eq "dario tiene nologin" /usr/sbin/nologin "$(en_lab 'getent passwd dario | cut -d: -f7' 2>/dev/null)"; }

PASO_TXT[10]="Borrá la cuenta viejo JUNTO con su carpeta personal."
PASO_AYUDA[10]="userdel, con la opción que también saca el home."
PASO_AYUDA2[10]="userdel viejo saca la cuenta pero deja /home/viejo (con dueño 'huérfano'). userdel -r viejo
saca también el home."
PASO_SOL[10]='userdel -r viejo 2>/dev/null'
PASO_OK[10]="viejo ya no está en passwd, shadow ni group, y /home/viejo desapareció.
Sin -r, /home/viejo habría quedado con dueño 'un número sin nombre': cualquier cuenta nueva
que recibiera ese UID heredaría sus archivos. Antes de borrar, find / -xdev -user viejo."
verificar_10() {
    check_eq "viejo ya no existe" "" "$(en_lab 'getent passwd viejo' 2>/dev/null)"
    if en_lab 'test -e /home/viejo' 2>/dev/null; then fail "/home/viejo ya no está" "borrado" "sigue ahí"; else pass "/home/viejo ya no está"; fi
}

PASO_TXT[11]="Creá la cuenta de sistema svc-backup para un servicio: UID de sistema, sin poder entrar y
SIN carpeta en /home."
PASO_AYUDA[11]="useradd tiene una opción de 'cuenta de sistema'; y otra para no crear el home."
PASO_AYUDA2[11]="useradd -r da un UID menor que 1000. -s /usr/sbin/nologin para que nadie entre. -M para
no crear home. La forma: useradd -r -s /usr/sbin/nologin -M svc-backup"
PASO_SOL[11]='useradd -r -s /usr/sbin/nologin -M svc-backup'
PASO_OK[11]="svc-backup tiene un UID de sistema (menor que 1000), nologin y no tiene /home.
El servicio de respaldo correría con esa identidad: si alguien lo explota, no es root y no
puede entrar como persona. Así están www-data, sshd o postgres."
verificar_11() {
    local u; u=$(en_lab 'id -u svc-backup' 2>/dev/null)
    if [ -n "$u" ] && (( u < 1000 )); then pass "svc-backup tiene UID de sistema ($u)"; else fail "svc-backup tiene UID de sistema" "menor que 1000" "${u:-no existe}"; fi
    check_eq "svc-backup no puede entrar" /usr/sbin/nologin "$(en_lab 'getent passwd svc-backup | cut -d: -f7' 2>/dev/null)"
    if en_lab 'test -e /home/svc-backup' 2>/dev/null; then fail "svc-backup no tiene carpeta en /home" "sin /home/svc-backup" "existe"; else pass "svc-backup no tiene carpeta en /home"; fi
}

PASO_TIPO[12]=respuesta
PASO_TXT[12]="Para cerrar: ¿cómo se llama el grupo PRIMARIO que recibió ana al crearla?"
PASO_RESP[12]='@en_lab "id -gn ana"'
PASO_AYUDA[12]="id -gn te lo dice; o el campo 4 de su línea de passwd y el grupo con ese GID."
PASO_AYUDA2[12]="Con USERGROUPS_ENAB yes (login.defs), useradd crea un grupo con el mismo nombre de la
persona y lo hace su primario. id -gn ana muestra su nombre."
PASO_SOL[12]='id -gn ana'
PASO_OK[12]="ana: un grupo propio, con ella sola. Es el esquema de Debian/Ubuntu: cada persona tiene
su grupo, y los equipos son grupos secundarios (devs, ventas).
Con useradd -g devs ana, su primario habría sido devs. Lo que hiciste quedó solo en lab: la
próxima vez que empieces esta lección, vuelve a 'limpio'."

cierre() {
    cat <<'EOF'
  1. ¿En qué cuatro archivos escriben useradd, usermod y passwd? ¿Por qué no se editan a mano?
  2. ¿Qué diferencia hay entre usermod -G y usermod -aG? ¿Cuándo querés cada uno?
  3. ¿Qué cambia en /etc/shadow al ponerle contraseña a alguien y al bloquearla?
  4. ¿Qué diferencia hay entre bloquear la contraseña, poner nologin y vencer la cuenta?
  5. ¿Qué pasa con los archivos de alguien si hacés userdel sin -r?
EOF
}
