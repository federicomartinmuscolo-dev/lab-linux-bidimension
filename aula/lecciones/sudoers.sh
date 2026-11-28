# Lección del Aula · sudo y sudoers con visudo (desbloquea "sudoers")
# Versión 2. Se hace ADENTRO del contenedor lab, como root (LECCION_LXD=1). Escenario: ana y bruno
# (con contraseña) y el grupo soporte, con bruno adentro. Romper sudo acá no rompe tu VM.
LECCION_ID=sudoers
LECCION_VERSION=2
LECCION_LXD=1
LECCION_TITULO="sudo y sudoers: visudo, sudoers.d, reglas por comando y NOPASSWD"
LECCION_ATOMO=sudoers
LECCION_MINUTOS=50
LECCION_COMANDOS="sudo visudo su"
LECCION_REQUIERE="lxc"
LECCION_INSTALAR="hacé primero la lección lxd (aula empezar lxd)"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: sudo es un portero con una lista"
teoria_1() {
    cat <<'EOF'
sudo es un programa con setuid de root (lección de bits especiales): cuando lo corrés,
arranca como root, mira una LISTA de quién puede qué, y si estás, corre tu comando como
root (o como otro usuario). Si no estás, te rechaza y deja constancia en el log.

   ana$ sudo systemctl restart ssh
        │      └── el comando que ana quiere correr como root
        └── sudo: ¿ana puede correr ESTE comando, en ESTA máquina, como root?
             · lee /etc/sudoers y los archivos de /etc/sudoers.d/
             · si hay una regla que lo permite, pide la contraseña DE ANA (no la de root)
             · corre el comando como root y anota en el log quién, cuándo y qué

¿Por qué sudo y no entrar como root?

   · cada persona usa SU contraseña: no hay una clave de root compartida
   · se puede dar un permiso CHICO (solo reiniciar ssh, solo leer logs), no todo
   · queda registrado quién hizo qué (en /var/log/auth.log y en el journal)

   su   en cambio, te convierte en otro usuario (root, si no decís cuál) pidiendo la
        contraseña DE ESE usuario. sudo -i o sudo su - te dan una shell de root usando
        sudo (con tu contraseña).

Mirar qué podés:

   sudo -l               qué te permite sudo a vos (te pide tu contraseña)
   sudo -l -U ana        qué le permite a ana (solo root)
   sudo -v               renovar el 'recordatorio' de tu contraseña (por defecto, 15 min)
   sudo -k               olvidarlo ya

En lab sos root, así que podés armar las reglas y probarlas con sudo -l -U, o entrando como
la persona: su - bruno, y ahí sudo.

Ubuntu 26.04 trae como sudo a sudo-rs (una versión nueva, en Rust). El sudo clásico, el de
casi todos los demás sistemas, está instalado como sudo.ws. Las reglas y visudo son los
mismos; cambian detalles (por ejemplo, sudo-rs no muestra los Defaults en sudo -l).

Demo 1: sudo -l -U de ubuntu y de alguien sin permisos, y el archivo que se lo da a ubuntu.
EOF
}

TEORIA_TIT[2]="La regla: quién, dónde, como quién, qué"
teoria_2() {
    cat <<'EOF'
Cada línea de sudoers es una regla con cuatro partes:

   QUIÉN   DÓNDE = (COMO_QUIÉN)   QUÉ
   ana     ALL   = (ALL:ALL)      ALL
   │       │        │   │         └ los comandos (ALL: todos)
   │       │        │   └ como qué grupo (opcional)
   │       │        └ como qué usuario (ALL: cualquiera; root si se omite)
   │       └ en qué máquinas (casi siempre ALL: sirve para un sudoers compartido)
   └ un usuario, o %grupo para un grupo entero

Ejemplos de todos los días:

   %sudo   ALL=(ALL:ALL) ALL                el grupo sudo puede todo (así viene Ubuntu)
   %soporte ALL=(root) /usr/bin/systemctl restart ssh, /usr/bin/journalctl
                                            solo esos dos comandos, como root
   bruno   ALL=(root) NOPASSWD: /usr/bin/journalctl
                                            sin pedirle contraseña (solo eso)
   ana     ALL=(www-data) /usr/bin/php      ana puede correr php como www-data:
                                            sudo -u www-data php …

   Los comandos van con RUTA COMPLETA (/usr/bin/systemctl, no systemctl): si no, cualquiera
   podría poner su propio 'systemctl' antes en el PATH. which systemctl te la da.
   Con argumentos, la regla permite SOLO esos argumentos; sin argumentos, cualquiera.

Alias, para no repetir (en mayúsculas):

   Cmnd_Alias REDES = /usr/sbin/ip, /usr/bin/ping
   User_Alias ADMINS = ana, bruno
   ADMINS ALL=(root) REDES

⚠ Cuidado con lo que regalás: 'sudo vim' o 'sudo less' dan una shell de root (desde vim,
  :!bash). Lo mismo con find -exec, tar, awk, python… Dar sudo a un editor o a un intérprete
  es dar sudo a todo. (Es un clásico de las auditorías: GTFOBins.)

Demo 2: una regla por comando, y qué ve sudo -l.
EOF
}

TEORIA_TIT[3]="visudo y /etc/sudoers.d: editar sin quedarse afuera"
teoria_3() {
    cat <<'EOF'
¿Qué pasa con un error de sintaxis en sudoers? Depende de la versión:

   · sudo clásico desde 1.9.4, y sudo-rs: avisan (syntax error…) y SALTEAN la línea rota.
     La regla que querías no existe, y si era la que te daba sudo, te quedaste sin.
   · sudo más viejo, o con Defaults !error_recovery: sudo se NIEGA A CORRER para todos.
     Si no tenés la contraseña de root (en Ubuntu, root no tiene), no hay cómo arreglarlo.

Por eso NUNCA se edita con nano: se edita con visudo, que no deja guardar un error.

   visudo                       edita /etc/sudoers con tu editor (EDITOR o el que diga)
   visudo -f /etc/sudoers.d/X   edita (o crea) un archivo de sudoers.d
   visudo -c                    revisa TODO (sudoers y sudoers.d) sin abrir nada
   visudo -cf ARCHIVO           revisa solo ese archivo

   Al guardar, visudo revisa la sintaxis. Si hay un error, NO lo guarda: te pregunta
   What now? → e (volver a editar), x (salir sin guardar), Q (guardar igual: no).

No toques /etc/sudoers: tus reglas van en archivos aparte, en /etc/sudoers.d/, que sudoers
incluye al final (línea @includedir /etc/sudoers.d). Ventajas: una regla por archivo, se
sacan borrando el archivo, y una actualización de sudo no pisa lo tuyo.

   Reglas de /etc/sudoers.d/ (si no, sudo los IGNORA o se queja):
      · el nombre no puede tener punto ni terminar en ~ (soporte sí; soporte.conf no)
      · permisos 0440, dueño root (visudo -f ya los deja así)
      · se leen en orden alfabético: ante dos reglas que chocan, gana la ÚLTIMA

Si igual rompiste sudo en una máquina de verdad: entrar como root (si tenés su), o
pkexec visudo, o arrancar en modo recuperación. En lab: lxc exec lab -- bash y listo.

Demos 3 y 4: visudo -c con un archivo roto, y por qué el nombre con punto se ignora.
EOF
}

TEORIA_TIT[4]="Defaults y el registro"
teoria_4() {
    cat <<'EOF'
Las líneas Defaults cambian cómo se comporta sudo, para todos o para alguien:

   Defaults timestamp_timeout=5        recordar la contraseña 5 minutos (0: pedirla siempre)
   Defaults:ana timestamp_timeout=0    solo para ana
   Defaults env_reset                  limpiar el entorno (no pasar tus variables)
   Defaults secure_path="/usr/sbin:/usr/bin:/sbin:/bin"   el PATH que usa sudo
   Defaults logfile=/var/log/sudo.log  además del journal, un log propio
   Defaults insults                    (sí, existe: insulta cuando errás la contraseña)

   sudo -l -U ana muestra arriba los Defaults que le tocan ('Matching Defaults entries').

El registro: cada uso de sudo (permitido o rechazado) queda anotado.

   journalctl _COMM=sudo                  los mensajes de sudo
   grep sudo /var/log/auth.log            en Ubuntu, también ahí
      ana : TTY=pts/0 ; PWD=/home/ana ; USER=root ; COMMAND=/usr/bin/systemctl restart ssh
      bruno : user NOT in sudoers ; …     ← un intento rechazado (para mirar en seguridad)

Sacarle sudo a alguien:

   gpasswd -d ana sudo                   si lo tenía por el grupo sudo
   rm /etc/sudoers.d/ARCHIVO             si lo tenía por una regla propia
   y comprobar:  sudo -l -U ana   →   'User ana is not allowed to run sudo'

Demo 5: Defaults para una persona, y lo que queda en el registro.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ echo 'ana ALL=(ALL) ALL' >> /etc/sudoers   con un error
    La regla se ignora (sudo moderno) o sudo se rompe para todos (sudo viejo).
    → siempre visudo (o visudo -f), y visudo -c después de cualquier cambio

  ✘ la regla dice systemctl (sin ruta)   y visudo protesta
    Tiene que ser la ruta completa.   → /usr/bin/systemctl (which systemctl)

  ✘ el archivo /etc/sudoers.d/soporte.conf   y la regla no hace nada
    Los nombres con punto se ignoran.   → soporte

  ✘ creaste el archivo con nano: sudo se queja de los permisos (o lo ignora)
    → chmod 0440, chown root:root (o crealo con visudo -f)

  ✘ le diste a alguien sudo sobre vim, less, find o python
    Desde ahí se abre una shell de root.   → solo comandos que no 'escapen'

  ✘ agregaste a ana al grupo sudo y 'sudo dice que no'
    El grupo vale en la PRÓXIMA sesión.   → que vuelva a entrar (o sudo -l -U ana)

  ✘ NOPASSWD: ALL   'para no escribir la contraseña'
    Cualquier programa que corra como vos puede ser root sin preguntar.

Machete:

  sudo CMD · sudo -u USR CMD · sudo -i (shell de root) · sudo -l · sudo -l -U USR · sudo -k
  visudo · visudo -f /etc/sudoers.d/X · visudo -c · visudo -cf X
  QUIÉN DÓNDE=(COMO) [NOPASSWD:] /ruta/cmd [args], … · %grupo · Cmnd_Alias · User_Alias
  Defaults[:usr] timestamp_timeout=N · secure_path · logfile
  /etc/sudoers.d/: sin punto en el nombre, 0440 root:root
  usermod -aG sudo USR · gpasswd -d USR sudo · journalctl _COMM=sudo · /var/log/auth.log

Dónde leerlo:

  man sudoers  →  /User specification   /NOPASSWD   /Defaults   /includedir
  man visudo   →  /-c, --check   /-f, --file
  man sudo     →  /-l, --list   /-U, --other-user

Con esto ya podés ir a los pasos: aula paso   (y entrá a lab: lxc exec lab -- bash)
EOF
}

preparar() {
    lab_restaurar || return 1
    en_lab "groupadd soporte && useradd -m -s /bin/bash ana && useradd -m -s /bin/bash -G soporte bruno
        echo 'ana:Ana123!' | chpasswd; echo 'bruno:Bruno123!' | chpasswd" >/dev/null 2>&1
}

_sudo_l() { en_lab "sudo -l -U $1 2>&1" 2>/dev/null; }

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="sudo -l -U de ubuntu y de alguien sin permisos"
DEMO_CMD[1]='lxc exec $LAB -- sudo -l -U ubuntu
lxc exec $LAB -- sudo -l -U ana
lxc exec $LAB -- bash -c "ls -l /etc/sudoers.d; grep -v ^# /etc/sudoers.d/90-cloud-init-users"'
DEMO_TXT[1]="ubuntu puede todo, sin contraseña (NOPASSWD: ALL), por un archivo que dejó cloud-init en
/etc/sudoers.d. ana, ninguna regla: 'not allowed'. sudo -l -U es la forma de mirar sin tener
que entrar como cada persona."

DEMO_TIT[2]="por dentro: una regla por comando, y qué ve sudo -l"
DEMO_CMD[2]='lxc exec $LAB -- bash -c "echo \"ana ALL=(root) /usr/bin/journalctl\" > /etc/sudoers.d/demo; chmod 0440 /etc/sudoers.d/demo; sudo -l -U ana | tail -2"
lxc exec $LAB -- su - ana -c "sudo -n journalctl -n 1 >/dev/null 2>&1 && echo journalctl: sí; sudo -n ls /root >/dev/null 2>&1 || echo ls: no"
lxc exec $LAB -- rm /etc/sudoers.d/demo'
DEMO_TXT[2]="La regla deja a ana correr journalctl como root, y nada más. (-n: no preguntar la
contraseña; en la demo falla por eso, pero sudo -l muestra la regla.) Fuera de la lista, sudo
la rechaza y lo anota."

DEMO_TIT[3]="visudo -c con un archivo roto"
DEMO_CMD[3]='lxc exec $LAB -- bash -c "echo \"ana ALL=(ALL) ALL,\" > /etc/sudoers.d/roto; chmod 0440 /etc/sudoers.d/roto; visudo -c; sudo -n true"
lxc exec $LAB -- bash -c "rm /etc/sudoers.d/roto; visudo -c"'
DEMO_ERROR_OK[3]=1
DEMO_TXT[3]="Una coma de más: visudo -c señala el archivo, la línea y la columna. sudo (sudo-rs, en
Ubuntu 26.04) avisa del error, saltea esa línea y sigue: la regla de ana no existe. Un sudo
viejo directamente no habría corrido. Con visudo -f, ese archivo nunca se habría guardado."

DEMO_TIT[4]="por qué un nombre con punto se ignora"
DEMO_CMD[4]='lxc exec $LAB -- bash -c "echo \"ana ALL=(ALL) ALL\" > /etc/sudoers.d/ana.conf; chmod 0440 /etc/sudoers.d/ana.conf; sudo -l -U ana | tail -1; rm /etc/sudoers.d/ana.conf"
lxc exec $LAB -- grep includedir /etc/sudoers'
DEMO_TXT[4]="ana.conf tiene una regla correcta, pero sudo no la lee: @includedir saltea los nombres con
punto o terminados en ~ (para no leer respaldos de editores). El mismo texto en un archivo
llamado ana habría funcionado."

DEMO_TIT[5]="Defaults para una persona, y el registro"
DEMO_CMD[5]='lxc exec $LAB -- bash -c "printf \"Defaults:ana timestamp_timeout=0\nana ALL=(root) /usr/bin/journalctl\n\" > /etc/sudoers.d/demo-def; chmod 0440 /etc/sudoers.d/demo-def; sudo.ws -l -U ana | head -8; rm /etc/sudoers.d/demo-def"
lxc exec $LAB -- bash -c "journalctl _COMM=sudo --no-pager -n 3 -o cat 2>/dev/null || tail -n 3 /var/log/auth.log"'
DEMO_TXT[5]="El sudo clásico (sudo.ws) muestra, arriba, los Defaults que le tocan a ana, entre ellos
timestamp_timeout=0 (sudo-rs no los muestra). El registro de sudo tiene cada uso: quién,
desde dónde, como quién y qué comando."

# ── pasos (adentro de lab, como root) ───────────────────────────────────────
PASO_TIPO[1]=respuesta
PASO_TXT[1]="Adentro de lab: ¿qué archivo le da sudo al usuario ubuntu? (la ruta completa)"
PASO_RESP[1]='/etc/sudoers.d/90-cloud-init-users'
PASO_AYUDA[1]="No está en /etc/sudoers: buscá en la carpeta de agregados."
PASO_AYUDA2[1]="Las reglas extra van en /etc/sudoers.d/. grep -r ubuntu /etc/sudoers.d te dice en qué
archivo aparece ubuntu."
PASO_SOL[1]='grep -rl ubuntu /etc/sudoers.d'
PASO_OK[1]="/etc/sudoers.d/90-cloud-init-users: lo dejó cloud-init al crear la máquina, con
'ubuntu ALL=(ALL) NOPASSWD:ALL'.
Es el patrón de siempre: /etc/sudoers casi no se toca, y cada regla va en su archivo."

PASO_TXT[2]="Dale a ana sudo completo, de la forma estándar de Ubuntu (sin escribir ninguna regla)."
PASO_AYUDA[2]="Ubuntu ya trae una regla para un grupo. Sumá a ana a ese grupo."
PASO_AYUDA2[2]="/etc/sudoers tiene '%sudo ALL=(ALL:ALL) ALL': todos los del grupo sudo pueden todo. Sumá a
ana sin sacarla de sus grupos: usermod -aG sudo ana. Comprobá: sudo -l -U ana"
PASO_SOL[2]='usermod -aG sudo ana'
PASO_OK[2]="sudo -l -U ana: (ALL : ALL) ALL. Puede todo, pidiendo SU contraseña.
Es lo que hiciste con tu usuario en la VM (estás en el grupo sudo).
Si ana estaba conectada, le vale en la próxima sesión."
verificar_2() { if _sudo_l ana | grep -q '(ALL : ALL) ALL'; then pass "ana puede todo con sudo"; else fail "ana puede todo con sudo" "(ALL : ALL) ALL en sudo -l -U ana" "no lo tiene"; fi; }

PASO_TIPO[3]=respuesta
PASO_TXT[3]="¿Con qué comando revisás la sintaxis de TODO sudoers (y sudoers.d) sin abrir ningún archivo?"
PASO_RESP[3]='visudo -c|visudo --check|sudo visudo -c'
PASO_AYUDA[3]="visudo tiene un modo de solo revisar."
PASO_AYUDA2[3]="man visudo, buscá /check. Responde 'parsed OK' por cada archivo, o te dice archivo y
línea del error."
PASO_SOL[3]='echo visudo -c'
PASO_OK[3]="visudo -c. Corrélo después de CUALQUIER cambio en sudoers.d, aunque lo hayas hecho con
visudo -f: es la diferencia entre enterarte ahora o cuando necesites sudo y no ande.
visudo -cf ARCHIVO revisa uno solo."

PASO_TXT[4]="Creá con visudo -f el archivo /etc/sudoers.d/soporte para que el grupo soporte pueda
reiniciar ssh como root (y nada más): systemctl restart ssh."
PASO_AYUDA[4]="Una regla con %grupo, como root, y el comando con su ruta completa y su argumento."
PASO_AYUDA2[4]="visudo -f /etc/sudoers.d/soporte abre el archivo (vacío). La regla:
%soporte ALL=(root) /usr/bin/systemctl restart ssh
La ruta: which systemctl. Al guardar, visudo revisa y deja el archivo en 0440."
PASO_SOL[4]="echo '%soporte ALL=(root) /usr/bin/systemctl restart ssh' > /etc/sudoers.d/soporte && chmod 0440 /etc/sudoers.d/soporte"
PASO_OK[4]="sudo -l -U bruno muestra (root) /usr/bin/systemctl restart ssh: bruno (de soporte) puede
reiniciar ssh, pero no pararlo, ni otra cosa.
Con 'systemctl' sin ruta, visudo te habría rechazado la línea."
verificar_4() {
    if _sudo_l bruno | grep -q '/usr/bin/systemctl restart ssh'; then pass "soporte puede reiniciar ssh"; else fail "soporte puede reiniciar ssh" "la regla en sudo -l -U bruno" "no está"; fi
    if _sudo_l bruno | grep -qE '\(ALL( : ALL)?\) ALL|\(root\) ALL'; then fail "y nada más" "solo ese comando" "bruno puede todo"; else pass "y nada más"; fi
    check_eq "el archivo tiene permisos 440" 440 "$(en_lab 'stat -c %a /etc/sudoers.d/soporte' 2>/dev/null)"
}

PASO_TXT[5]="Que bruno pueda ver los logs con journalctl como root SIN que sudo le pida la contraseña
(solo eso sin contraseña). Agregalo en el mismo archivo soporte, o en uno nuevo."
PASO_AYUDA[5]="La etiqueta que va antes del comando para no pedir contraseña."
PASO_AYUDA2[5]="bruno ALL=(root) NOPASSWD: /usr/bin/journalctl. NOPASSWD: vale para los comandos que la
siguen en esa línea. Con visudo -f /etc/sudoers.d/soporte, agregá la línea abajo."
PASO_SOL[5]="echo 'bruno ALL=(root) NOPASSWD: /usr/bin/journalctl' >> /etc/sudoers.d/soporte"
PASO_OK[5]="sudo -l -U bruno: (root) NOPASSWD: /usr/bin/journalctl. Para leer logs no le pide nada;
para reiniciar ssh, sí (la otra regla no tiene NOPASSWD).
Así se arma lo que necesita un script o una persona de guardia, sin dar más."
verificar_5() {
    if _sudo_l bruno | grep -q 'NOPASSWD: /usr/bin/journalctl'; then pass "bruno puede journalctl sin contraseña"; else fail "bruno puede journalctl sin contraseña" "NOPASSWD: /usr/bin/journalctl" "no está"; fi
    if _sudo_l bruno | grep -q 'NOPASSWD: ALL'; then fail "solo eso sin contraseña" "NOPASSWD solo para journalctl" "NOPASSWD: ALL"; else pass "solo eso sin contraseña"; fi
}

PASO_TIPO[6]=respuesta
PASO_TXT[6]="Ahora el error clásico, a propósito: primero sacá a ana del grupo sudo (gpasswd -d ana sudo).
Después, SIN visudo, con echo, creá /etc/sudoers.d/roto con la línea 'ana ALL=(ALL) ALL,' (con
la coma de más), y mirá sudo -l -U ana. ¿Le dio sudo a ana esa línea? (si o no)"
PASO_RESP[6]='no'
PASO_AYUDA[6]="Una línea con un error de sintaxis, en cualquier archivo de sudoers.d. ¿Qué hace sudo con
una línea que no entiende?"
PASO_AYUDA2[6]="echo 'ana ALL=(ALL) ALL,' > /etc/sudoers.d/roto. Al correr cualquier sudo, lee TODOS los
archivos: el moderno avisa 'syntax error' y SALTEA la línea rota; uno viejo dejaría de
funcionar para todos."
PASO_SOL[6]="gpasswd -d ana sudo >/dev/null; echo 'ana ALL=(ALL) ALL,' > /etc/sudoers.d/roto; sudo -l -U ana 2>/dev/null | grep -q 'not allowed' && echo no || echo si"
PASO_OK[6]="No: sudo avisó del error (archivo, línea y columna) y salteó la línea. ana se quedó sin la
regla que 'le diste'. Si esa hubiera sido la regla de TU sudo, te quedabas afuera.
Y con un sudo viejo (o con Defaults !error_recovery), sudo no corría para nadie.
Con visudo -f, esa línea nunca se habría guardado."

PASO_TXT[7]="Arreglalo bien: corregí /etc/sudoers.d/roto con visudo -f (sacando la coma), para que ana SÍ
tenga su sudo y visudo -c no encuentre errores."
PASO_AYUDA[7]="visudo -f abre el archivo y no te deja guardar si sigue mal."
PASO_AYUDA2[7]="visudo -c te dice qué archivo, qué línea y qué columna. visudo -f /etc/sudoers.d/roto: sacá
la coma del final, guardá (visudo revisa), y después visudo -c y sudo -l -U ana."
PASO_SOL[7]="echo 'ana ALL=(ALL) ALL' > /etc/sudoers.d/roto"
PASO_OK[7]="visudo -c: todo 'parsed OK', y sudo -l -U ana muestra (ALL) ALL otra vez.
En una VM o servidor real, si rompiste sudo y no tenés root: pkexec visudo, o el modo
recuperación del arranque. Acá fue fácil porque lab te da root por fuera de sudo."
verificar_7() {
    if en_lab 'visudo -c >/dev/null 2>&1' 2>/dev/null; then pass "visudo -c no encuentra errores"; else fail "visudo -c no encuentra errores" "parsed OK" "sigue habiendo un error"; fi
    if _sudo_l ana | grep -qE '\(ALL\) ALL|\(ALL : ALL\) ALL'; then pass "ana tiene su sudo"; else fail "ana tiene su sudo" "la regla de roto, corregida" "ana no tiene sudo"; fi
}

PASO_TXT[8]="Hacé que a ana sudo le pida la contraseña SIEMPRE (que no la recuerde entre un comando y otro),
solo a ella. Ponelo en /etc/sudoers.d/ana."
PASO_AYUDA[8]="Una línea Defaults para una persona, con el tiempo que recuerda la contraseña."
PASO_AYUDA2[8]="Defaults:ana timestamp_timeout=0. Defaults:USUARIO aplica solo a ese usuario; 0 es 'no
recordar'. visudo -f /etc/sudoers.d/ana (sin punto en el nombre)."
PASO_SOL[8]="echo 'Defaults:ana timestamp_timeout=0' > /etc/sudoers.d/ana && chmod 0440 /etc/sudoers.d/ana"
PASO_OK[8]="sudo.ws -l -U ana (el sudo clásico) muestra arriba timestamp_timeout=0, entre sus Defaults
(sudo-rs no los muestra). A ana le pide la contraseña en cada sudo; a los demás, cada 15
minutos. Con el nombre ana.conf, sudo habría ignorado el archivo entero (demo 4)."
verificar_8() {
    if en_lab 'sudo.ws -l -U ana 2>/dev/null' 2>/dev/null | grep -q 'timestamp_timeout=0'; then pass "a ana le pide la contraseña siempre"; else fail "a ana le pide la contraseña siempre" "timestamp_timeout=0 en sus Defaults" "no está (¿el nombre del archivo tiene punto?)"; fi
}

PASO_TXT[9]="ana se cambió de área: que no le quede NINGÚN sudo (ni por grupo ni por archivo)."
PASO_AYUDA[9]="Fijate de dónde le viene: los grupos que dan sudo, y los archivos de sudoers.d que la nombran."
PASO_AYUDA2[9]="grep -r ana /etc/sudoers /etc/sudoers.d te muestra qué archivos la nombran (roto le da todo;
ana solo tiene un Defaults). Y id ana, si está en sudo. Sacá la regla: rm /etc/sudoers.d/roto
(y gpasswd -d ana sudo, si estuviera)."
PASO_SOL[9]='rm -f /etc/sudoers.d/roto; gpasswd -d ana sudo >/dev/null 2>&1; true'
PASO_OK[9]="sudo -l -U ana: 'not allowed to run sudo'. El archivo /etc/sudoers.d/ana sigue, pero
solo tiene un Defaults: no le da ningún permiso.
Para una baja completa: sacarla de los grupos, borrar sus archivos de sudoers.d, y revisar
con grep -r ana /etc/sudoers /etc/sudoers.d."
verificar_9() { if _sudo_l ana | grep -q 'not allowed'; then pass "ana ya no puede usar sudo"; else fail "ana ya no puede usar sudo" "not allowed to run sudo" "todavía tiene reglas"; fi; }

PASO_TIPO[10]=respuesta
PASO_TXT[10]="Para cerrar: ¿qué permisos, en octal, tiene que tener un archivo de /etc/sudoers.d?"
PASO_RESP[10]='440|0440'
PASO_AYUDA[10]="Solo lectura, para el dueño (root) y su grupo."
PASO_AYUDA2[10]="ls -l /etc/sudoers.d: -r--r----- es r-- r-- ---. Convertilo a octal (lección de permisos).
visudo -f lo deja así solo."
PASO_SOL[10]='echo 0440'
PASO_OK[10]="0440 (r--r-----), de root:root. Si alguien más pudiera escribirlo, podría darse sudo.
sudo revisa esto y se queja (o ignora el archivo) si los permisos son flojos.
Lo que hiciste quedó en lab: la próxima vez que empieces, vuelve a 'limpio'."

cierre() {
    cat <<'EOF'
  1. ¿Por qué sudo y no una contraseña de root compartida?
  2. ¿Cuáles son las cuatro partes de una regla? ¿Por qué el comando va con la ruta completa?
  3. ¿Por qué visudo y no nano? ¿Qué pasa si un archivo de sudoers.d tiene un error?
  4. ¿Qué reglas tiene que cumplir un archivo de /etc/sudoers.d para que sudo lo lea?
  5. ¿Por qué darle sudo sobre vim o find a alguien es darle sudo sobre todo?
EOF
}
