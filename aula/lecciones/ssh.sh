# Lección del Aula · ssh con claves (desbloquea "ssh")
# Versión 2. Desde tu VM (el sandbox) contra el contenedor lab, que hace de servidor: sshd corre
# adentro, el usuario ubuntu no tiene contraseña y solo se entra con clave. Las claves, el config
# y el known_hosts de la práctica viven en el sandbox: tu ~/.ssh no se toca.
LECCION_ID=ssh
LECCION_VERSION=2
LECCION_NECESITA_LAB=1
LECCION_TITULO="ssh con claves: ssh-keygen, authorized_keys, config, scp y known_hosts"
LECCION_ATOMO=ssh
LECCION_MINUTOS=50
LECCION_COMANDOS="ssh ssh-keygen scp ssh-copy-id"
LECCION_REQUIERE="ssh ssh-keygen scp"
LECCION_INSTALAR="sudo apt install openssh-client (y hacé primero la lección lxd)"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: una clave con dos mitades"
teoria_1() {
    cat <<'EOF'
ssh abre una terminal en OTRA máquina, por la red y cifrado. Es como entrás a tu VM desde
Windows, y como se administra cualquier servidor.

Hay dos formas de demostrar quién sos:

   CONTRASEÑA   la tipeás cada vez; viaja (cifrada) al servidor; se puede adivinar o robar
   CLAVE        un PAR de archivos que generás vos, y que funcionan juntos:

      clave privada   (id_ed25519)      queda en TU máquina. NUNCA se copia ni se comparte
      clave pública   (id_ed25519.pub)  se copia a cada servidor donde querés entrar

   El servidor guarda tu clave pública en ~/.ssh/authorized_keys (del usuario con el que
   entrás). Al conectarte, te manda un desafío que solo puede contestar quien tenga la
   privada que corresponde: la privada nunca viaja.

   tu VM                                         servidor (lab)
   ~/.ssh/id_ed25519      ──── ssh ────▶        /home/ubuntu/.ssh/authorized_keys
   (privada, 600)         ◀── desafío ──        (las públicas que pueden entrar)

La primera vez que te conectás a un servidor, ssh te muestra su HUELLA (fingerprint) y te
pregunta si confiás. Si decís que sí, la guarda en ~/.ssh/known_hosts. Las próximas veces
compara: si la huella cambió, te avisa en grande (puede ser un servidor reinstalado… o
alguien en el medio).

En lab, sshd ya corre y el usuario ubuntu NO tiene contraseña (PasswordAuthentication no):
la única forma de entrar es con una clave. Por eso no vas a poder usar ssh-copy-id, que pide
la contraseña una vez: la vas a instalar a mano, que es lo que hace ssh-copy-id por dentro.

Demo 1: el servidor por dentro: sshd corriendo en lab y su configuración.
EOF
}

TEORIA_TIT[2]="Generar el par e instalar la pública"
teoria_2() {
    cat <<'EOF'
   ssh-keygen -t ed25519 -C "feeder@vm"           genera el par en ~/.ssh/id_ed25519 (y .pub)
   ssh-keygen -t ed25519 -f ./clave -N ""         en otro archivo, sin frase (-N "")
      -t ed25519   el tipo de clave (moderno y corto; rsa -b 4096 es el viejo confiable)
      -C texto     un comentario, para reconocerla (queda al final de la .pub)
      -N frase     una frase que la protege: si te roban la privada, sin la frase no sirve
                   (para entrar a mano, conviene ponerle; para un script, -N "")

   Lo que hay en una .pub: una sola línea, 'ssh-ed25519 AAAAC3Nza… comentario'.

Instalarla en el servidor (lo que hace ssh-copy-id usuario@servidor):

   1. en el servidor, la carpeta ~/.ssh con permisos 700 (solo el dueño)
   2. agregar la línea de la .pub al FINAL de ~/.ssh/authorized_keys (sin borrar las que había)
   3. authorized_keys con permisos 600

   Si los permisos son más abiertos (que el grupo u otros puedan escribir), sshd IGNORA el
   archivo, por seguridad: alguien podría agregar su clave. Es el error más común.

   ssh-copy-id -i ./clave.pub ubuntu@IP     hace los tres pasos, pidiendo la contraseña una vez
   (en lab no hay contraseña: lo hacés con lxc exec, como root del contenedor)

Del lado tuyo, la privada también tiene que ser 600: si no, ssh se niega a usarla
('UNPROTECTED PRIVATE KEY FILE').

Demo 2: un par de claves por dentro: qué hay en cada archivo y sus permisos.
EOF
}

TEORIA_TIT[3]="Conectarse, ~/.ssh/config y scp"
teoria_3() {
    cat <<'EOF'
   ssh usuario@servidor                    una terminal en el servidor
   ssh -i ./clave ubuntu@10.83.3.24        con una clave que no es la de siempre
   ssh -p 2222 usuario@servidor            otro puerto (el 22 es el de siempre)
   ssh ubuntu@IP 'df -h /'                 correr UN comando y volver (la salida llega acá)

~/.ssh/config: un apodo para no escribir todo cada vez.

   Host lab
       HostName 10.83.3.24
       User ubuntu
       IdentityFile ~/.ssh/id_ed25519
       Port 22

   Después:  ssh lab   (y scp, rsync y git también entienden el apodo)
   ssh -F ./otro_config lab     usar otro archivo de configuración (lo que hacés en la práctica)

Copiar archivos por ssh:

   scp informe.txt lab:/tmp/              de acá al servidor
   scp lab:/var/log/syslog .              del servidor a acá
   scp -r carpeta lab:~/                  una carpeta entera
   rsync -av carpeta/ lab:~/carpeta/      mejor para mucho: copia solo lo que cambió
                                          (lección de crear y copiar)

known_hosts, la huella del servidor:

   ssh-keyscan IP >> ~/.ssh/known_hosts    agregarla sin conectarse (para scripts)
   ssh-keygen -R IP                        borrar la de un servidor (cuando lo reinstalaste)
   -o StrictHostKeyChecking=accept-new     aceptar las nuevas, rechazar las que cambiaron

Demos 3 y 4: ssh con -F y un config propio, y un comando remoto.
EOF
}

TEORIA_TIT[4]="El servidor: sshd_config y lo mínimo de seguridad"
teoria_4() {
    cat <<'EOF'
El servidor es el servicio sshd, configurado en /etc/ssh/sshd_config (y en archivos de
/etc/ssh/sshd_config.d/, que van primero). Lo que se cambia casi siempre, con root:

   PasswordAuthentication no        solo claves (como en lab): adiós a los ataques que prueban
                                    contraseñas
   PermitRootLogin no               nadie entra directo como root (se entra como persona y sudo)
   PubkeyAuthentication yes         las claves habilitadas (ya viene así)
   Port 2222                        otro puerto (reduce el ruido de los robots, no es seguridad)
   AllowUsers ana bruno             solo esas cuentas

   Después de cambiarlo:
      sudo sshd -t                  revisar la configuración (como visudo -c)
      sudo systemctl reload ssh     aplicarla sin cortar las sesiones abiertas

   ⚠ antes de cerrar la sesión con la que cambiaste la configuración, abrí OTRA y probá que
     podés entrar. Si te equivocaste, la primera sigue abierta para arreglarlo.

Los intentos de entrada quedan en el registro: journalctl -u ssh, o /var/log/auth.log
('Accepted publickey for …', 'Failed password for …'). Mirarlo en un servidor con ssh
abierto a internet es la primera lección práctica de ciberseguridad.

Demo 5: el registro de sshd en lab, después de tus conexiones.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ Permission denied (publickey)
    El servidor no acepta tu clave: no está en authorized_keys, los permisos de ~/.ssh o de
    authorized_keys son flojos, o estás usando otra clave.   → ssh -v (te dice qué intenta)

  ✘ UNPROTECTED PRIVATE KEY FILE   y ssh se niega
    Tu clave privada se puede leer por otros.   → chmod 600 clave

  ✘ WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED!
    La huella del servidor no es la que guardaste.   → si sabés que se reinstaló:
    ssh-keygen -R IP; si no, NO sigas (puede ser un ataque)

  ✘ copiaste la clave PRIVADA al servidor
    La privada no se comparte nunca.   → solo la .pub; y generá un par nuevo

  ✘ authorized_keys > en vez de >>
    Borraste las claves que ya había (incluso la tuya de antes).   → >> para agregar

  ✘ Connection refused · Connection timed out
    No hay sshd en ese puerto, o un firewall en el medio.   → ss -tln en el servidor (lección
    de red), y el puerto

Machete:

  ssh-keygen -t ed25519 [-f archivo] [-N frase] [-C comentario] · ssh-keygen -R IP
  ssh-copy-id -i clave.pub usuario@servidor · authorized_keys: 600, ~/.ssh: 700, privada: 600
  ssh [-i clave] [-p puerto] [-F config] usuario@servidor ['comando'] · ssh -v (diagnóstico)
  ~/.ssh/config: Host / HostName / User / IdentityFile / Port
  scp [-r] origen destino · rsync -av · ssh-keyscan · known_hosts
  sshd: /etc/ssh/sshd_config · sshd -t · systemctl reload ssh · journalctl -u ssh

Dónde leerlo:

  man ssh · man ssh-keygen · man scp
  man ssh_config    →  /IdentityFile   /HostName   (las opciones del config del cliente)
  man sshd_config   →  /PasswordAuthentication   /PermitRootLogin
  man sshd          →  /AUTHORIZED_KEYS FILE FORMAT

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    lab_restaurar || return 1
    printf 'informe que viaja por ssh\n' > informe.txt
}

_ip() { local r; r=$(lxc list "$LAB" -c 4 -f csv 2>/dev/null); echo "${r%% *}"; }
_ssh() { ssh -F /dev/null -i ./clave -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=./known_hosts ubuntu@"$(_ip)" "$@"; }

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="el servidor por dentro: sshd en lab"
DEMO_CMD[1]='lxc exec $LAB -- systemctl is-active ssh
lxc exec $LAB -- bash -c "cat /etc/ssh/sshd_config.d/*.conf"
lxc exec $LAB -- ls -la /home/ubuntu/.ssh'
DEMO_TXT[1]="sshd corre en lab, y su configuración dice PasswordAuthentication no: solo claves. El usuario
ubuntu tiene ~/.ssh (700) con un authorized_keys vacío (600): todavía nadie puede entrar."

DEMO_TIT[2]="por dentro: un par de claves"
DEMO_UNO[2]=1
DEMO_CMD[2]='ssh-keygen -q -t ed25519 -f demo_clave -N "" -C "demo"
ls -l demo_clave demo_clave.pub
head -c 70 demo_clave; echo " …"
cat demo_clave.pub
ssh-keygen -l -f demo_clave.pub'
DEMO_TXT[2]="La privada (600) es un bloque que empieza con BEGIN OPENSSH PRIVATE KEY: nunca sale de tu
máquina. La pública es UNA línea (tipo, la clave y el comentario): esa se copia. ssh-keygen -l
muestra su huella, la misma que ve el servidor."

DEMO_TIT[3]="ssh con -F y un config propio (si ya instalaste la clave)"
DEMO_UNO[3]=1
DEMO_CMD[3]='[ -f clave ] || { echo "(todavía no generaste la clave: es el paso 1)"; exit 0; }
ip=$(lxc list $LAB -c 4 -f csv | cut -d" " -f1)
printf "Host demo-lab\n    HostName %s\n    User ubuntu\n    IdentityFile %s/clave\n    UserKnownHostsFile %s/known_hosts\n    StrictHostKeyChecking accept-new\n" "$ip" "$PWD" "$PWD" > demo_config
cat demo_config
ssh -F demo_config -o BatchMode=yes demo-lab "echo conectado a \$(hostname) como \$(whoami)" 2>&1 | tail -1'
DEMO_TXT[3]="Con un config, ssh demo-lab reemplaza a ssh -i … ubuntu@10.x.x.x. Si la clave todavía no está
en authorized_keys, la conexión dice Permission denied (publickey): es lo esperado antes del
paso 3."

DEMO_TIT[4]="un comando remoto, y la salida que vuelve"
DEMO_UNO[4]=1
DEMO_CMD[4]='[ -f clave ] || { echo "(todavía no generaste la clave: es el paso 1)"; exit 0; }
ip=$(lxc list $LAB -c 4 -f csv | cut -d" " -f1)
ssh -F /dev/null -i ./clave -o BatchMode=yes -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=./known_hosts ubuntu@$ip "df -h / | tail -1; uptime" 2>&1 | tail -2'
DEMO_TXT[4]="El comando corrió en lab y su salida llegó acá: así se revisa un servidor desde un script (o
desde cron) sin abrir una sesión."

DEMO_TIT[5]="el registro de sshd en lab"
DEMO_CMD[5]='lxc exec $LAB -- journalctl -u ssh --no-pager -n 8 -o cat'
DEMO_TXT[5]="Cada intento queda anotado: 'Accepted publickey for ubuntu' cuando entraste con la clave, y
'Connection closed … [preauth]' o 'Failed' cuando no. En un servidor abierto a internet vas a ver
cientos de intentos de robots."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TXT[1]="En el sandbox, generá un par de claves ed25519 en el archivo clave (y clave.pub), sin frase."
PASO_AYUDA[1]="ssh-keygen, con el tipo, el archivo y la frase vacía."
PASO_AYUDA2[1]="ssh-keygen -t ed25519 -f ./clave -N \"\". Sin -f, la guardaría en ~/.ssh/id_ed25519 (tu clave de
siempre: no la toques acá)."
PASO_SOL[1]="ssh-keygen -q -t ed25519 -f ./clave -N '' -C aula-ssh"
PASO_OK[1]="clave (la privada, 600) y clave.pub (la pública, 644). La privada no sale nunca del sandbox.
Sin -N '', ssh-keygen te pedía una frase: para entrar a mano conviene; para scripts, no.
cat clave.pub: una sola línea, 'ssh-ed25519 AAAA… aula-ssh'."
verificar_1() {
    check_existe "existe clave (la privada)" clave f
    check_existe "existe clave.pub (la pública)" clave.pub f
    check_eq "la privada tiene permisos 600" 600 "$(stat -c %a clave 2>/dev/null)"
    if grep -q '^ssh-ed25519 ' clave.pub 2>/dev/null; then pass "es de tipo ed25519"; else fail "es de tipo ed25519" "ssh-ed25519 …" "$(cut -d' ' -f1 clave.pub 2>/dev/null)"; fi
}

PASO_TIPO[2]=respuesta
PASO_TXT[2]="¿Cuál de los dos archivos se copia al servidor? (el nombre)"
PASO_RESP[2]='clave.pub|.pub|la pub|la publica|la pública'
PASO_AYUDA[2]="Una se comparte, la otra no sale nunca de tu máquina."
PASO_AYUDA2[2]="El servidor guarda las PÚBLICAS de quienes pueden entrar. La privada es la que prueba que
sos vos: si alguien la tiene, ES vos."
PASO_SOL[2]='echo clave.pub'
PASO_OK[2]="clave.pub. La privada (clave) no se copia a ningún lado: si la perdés o te la roban,
generás un par nuevo y sacás la pública vieja de los authorized_keys.
Podés poner la misma pública en todos los servidores que quieras."

PASO_TXT[3]="Instalá clave.pub para el usuario ubuntu de lab: agregala al final de /home/ubuntu/.ssh/
authorized_keys (sin borrar lo que haya), con los permisos correctos y de dueño ubuntu."
PASO_AYUDA[3]="Como no hay contraseña (no sirve ssh-copy-id), entrás como root de lab con lxc exec y hacés
lo que haría ssh-copy-id."
PASO_AYUDA2[3]="La pública entra por la entrada estándar de un comando adentro, como ubuntu:
cat clave.pub | lxc exec lab -- su - ubuntu -c 'mkdir -p ~/.ssh && chmod 700 ~/.ssh &&
cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys'   (>> para agregar)"
PASO_SOL[3]="cat clave.pub | lxc exec \$LAB -- su - ubuntu -c 'mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys'"
PASO_OK[3]="authorized_keys de ubuntu tiene tu clave, con ~/.ssh en 700 y el archivo en 600, de ubuntu.
Es exactamente lo que hace ssh-copy-id (entrando con la contraseña una vez).
Con > en vez de >>, habrías borrado las claves que ya había. Con permisos flojos, sshd la ignora."
verificar_3() {
    if en_lab "grep -qF '$(cut -d' ' -f2 clave.pub 2>/dev/null)' /home/ubuntu/.ssh/authorized_keys" 2>/dev/null && [ -s clave.pub ]; then pass "tu clave está en authorized_keys de ubuntu"
    else fail "tu clave está en authorized_keys de ubuntu" "la línea de clave.pub" "no está"; fi
    check_eq "~/.ssh de ubuntu en 700" "700 ubuntu" "$(en_lab 'stat -c "%a %U" /home/ubuntu/.ssh' 2>/dev/null)"
    check_eq "authorized_keys en 600, de ubuntu" "600 ubuntu" "$(en_lab 'stat -c "%a %U" /home/ubuntu/.ssh/authorized_keys' 2>/dev/null)"
}

PASO_TXT[4]="Conectate a lab como ubuntu con tu clave y guardá en quien.txt (acá, en el sandbox) lo que responde
hostname ALLÁ. (La IP de lab te la da lxc list; aceptá la huella la primera vez.)"
PASO_AYUDA[4]="ssh -i ./clave ubuntu@IP 'COMANDO' corre el comando allá y la salida vuelve acá."
PASO_AYUDA2[4]="ssh -i ./clave ubuntu@IP hostname > quien.txt. La primera vez pregunta si confiás en la huella:
yes. (Se guarda en ~/.ssh/known_hosts; con -o UserKnownHostsFile=./known_hosts queda en el sandbox.)"
PASO_SOL[4]='ssh -F /dev/null -i ./clave -o BatchMode=yes -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=./known_hosts ubuntu@$(lxc list $LAB -c 4 -f csv | cut -d" " -f1) hostname > quien.txt'
PASO_OK[4]="quien.txt dice el nombre de lab: el comando corrió ALLÁ y la salida volvió por ssh.
Sin 'hostname' al final, ssh te habría abierto una terminal en lab (exit para volver).
Si decía Permission denied (publickey): la clave no está en authorized_keys, o los permisos son flojos."
verificar_4() { check_eq "quien.txt tiene el hostname de lab" "$(en_lab hostname 2>/dev/null)" "$(head -n1 quien.txt 2>/dev/null | tr -d '\r')"; }

PASO_TXT[5]="Escribí en el sandbox un archivo ssh_config con el apodo lab-aula: la IP de lab, el usuario ubuntu
y tu clave (con su ruta completa), para que ssh -F ssh_config lab-aula entre sin nada más."
PASO_AYUDA[5]="Host, y abajo HostName, User e IdentityFile (con sangría)."
PASO_AYUDA2[5]="Host lab-aula / HostName LA_IP / User ubuntu / IdentityFile RUTA/clave. Para no pelearte con la
huella acá: UserKnownHostsFile RUTA/known_hosts. Probalo: ssh -F ssh_config lab-aula hostname"
PASO_SOL[5]='printf "Host lab-aula\n    HostName %s\n    User ubuntu\n    IdentityFile %s/clave\n    UserKnownHostsFile %s/known_hosts\n    StrictHostKeyChecking accept-new\n" "$(lxc list $LAB -c 4 -f csv | cut -d" " -f1)" "$PWD" "$PWD" > ssh_config'
PASO_OK[5]="ssh -F ssh_config lab-aula entra sin IP, sin usuario y sin -i. En tu ~/.ssh/config real, el
apodo valdría directo: ssh lab-aula (y scp, rsync y git lo entienden).
Es la forma de no acordarte de veinte IPs."
verificar_5() {
    [ -f ssh_config ] || { fail "existe ssh_config" "el archivo" "no existe"; return; }
    check_eq "ssh -F ssh_config lab-aula entra" ubuntu "$(ssh -F ./ssh_config -o BatchMode=yes -o ConnectTimeout=5 lab-aula whoami 2>/dev/null)"
}

PASO_TIPO[6]=respuesta
PASO_TXT[6]="¿Qué permisos (en octal) tiene que tener tu clave privada para que ssh acepte usarla?"
PASO_RESP[6]='600|0600|400|0400'
PASO_AYUDA[6]="Solo vos tenés que poder leerla."
PASO_AYUDA2[6]="Si el grupo u otros pueden leerla, ssh dice UNPROTECTED PRIVATE KEY FILE y no la usa.
rw------- en octal (lección de permisos)."
PASO_SOL[6]='echo 600'
PASO_OK[6]="600 (rw-------), o 400 (solo lectura para vos). ssh-keygen ya la crea así.
Si la copiás a otro lado con cp, o la bajás de algún lugar, revisá con ls -l y chmod 600.
Del lado del servidor: ~/.ssh en 700 y authorized_keys en 600."

PASO_TXT[7]="Con scp (usando tu ssh_config), copiá informe.txt al home de ubuntu en lab."
PASO_AYUDA[7]="scp ORIGEN DESTINO, donde el destino es APODO:RUTA. scp también acepta -F."
PASO_AYUDA2[7]="scp -F ssh_config informe.txt lab-aula:~/   (o lab-aula:/home/ubuntu/). Al revés,
scp -F ssh_config lab-aula:~/algo . lo traería."
PASO_SOL[7]='scp -q -F ssh_config informe.txt lab-aula:/home/ubuntu/'
PASO_OK[7]="informe.txt está en /home/ubuntu de lab, de ubuntu (llegó por ssh, cifrado).
Para muchos archivos o para sincronizar, rsync -av -e 'ssh -F ssh_config' carpeta/ lab-aula:~/carpeta/
manda solo lo que cambió.
scp y rsync usan la misma clave y el mismo config que ssh."
verificar_7() { check_eq "informe.txt llegó a lab" "informe que viaja por ssh" "$(en_lab 'cat /home/ubuntu/informe.txt' 2>/dev/null)"; }

PASO_TIPO[8]=respuesta
PASO_TXT[8]="¿Qué archivo, en el SERVIDOR, lista las claves públicas que pueden entrar con un usuario? (la ruta,
desde el home de ese usuario)"
PASO_RESP[8]='~/.ssh/authorized_keys|.ssh/authorized_keys|authorized_keys|/home/ubuntu/.ssh/authorized_keys'
PASO_AYUDA[8]="Lo usaste en el paso 3."
PASO_AYUDA2[8]="Está en la carpeta .ssh del usuario con el que entrás; cada línea es una clave pública."
PASO_SOL[8]="echo '~/.ssh/authorized_keys'"
PASO_OK[8]="~/.ssh/authorized_keys: una clave pública por línea. Sacar a alguien es borrar su línea.
En una auditoría se revisan todos (find /home -name authorized_keys): una clave que nadie
reconoce es una puerta trasera.
Y del lado del cliente, ~/.ssh/known_hosts guarda las huellas de los servidores."

PASO_TIPO[9]=respuesta
PASO_TXT[9]="Para cerrar: ¿qué comando copia tu clave pública a un servidor, pidiéndote la contraseña una sola
vez (lo que hiciste a mano en el paso 3)?"
PASO_RESP[9]='ssh-copy-id'
PASO_AYUDA[9]="Su nombre dice lo que hace: copiar el id de ssh."
PASO_AYUDA2[9]="Hace los tres pasos del 3 (carpeta 700, agregar con >>, archivo 600) entrando con la
contraseña. Después, ya entrás con la clave."
PASO_SOL[9]='echo ssh-copy-id'
PASO_OK[9]="ssh-copy-id -i ~/.ssh/id_ed25519.pub usuario@servidor. En un servidor nuevo, es lo primero que
se hace; después, PasswordAuthentication no en sshd_config, y solo se entra con clave.
Así entrás a tu VM desde Windows, y así se administra cualquier servidor."

cierre() {
    cat <<'EOF'
  1. ¿Qué diferencia hay entre la clave privada y la pública? ¿Cuál se copia y adónde?
  2. ¿Qué pasa la primera vez que te conectás a un servidor, y qué guarda known_hosts?
  3. ¿Por qué sshd ignora un authorized_keys con permisos flojos?
  4. ¿Para qué sirve ~/.ssh/config?
  5. ¿Qué dos cambios de sshd_config se hacen casi siempre en un servidor nuevo, y por qué?
EOF
}
