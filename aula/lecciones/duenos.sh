# Lección del Aula · dueños con root: chown, chgrp, -R, enlaces y huérfanos (desbloquea "duenos")
# Versión 2. Se hace ADENTRO del contenedor lab, como root (LECCION_LXD=1). Escenario: ana, bruno,
# el grupo web, una web en /srv/web (de root), /srv/compartida y archivos huérfanos en /srv/viejo.
LECCION_ID=duenos
LECCION_VERSION=2
LECCION_LXD=1
LECCION_TITULO="Dueños con root: chown, chgrp, -R, enlaces y archivos huérfanos"
LECCION_ATOMO=duenos
LECCION_MINUTOS=40
LECCION_COMANDOS="chown chgrp chmod find stat su"
LECCION_REQUIERE="lxc"
LECCION_INSTALAR="hacé primero la lección lxd (aula empezar lxd)"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: el dueño es un número en el inodo, y solo root lo regala"
teoria_1() {
    cat <<'EOF'
Cada archivo guarda en su inodo (lección de enlaces) dos números: el UID del DUEÑO y el GID
de su GRUPO. ls -l los traduce a nombres con /etc/passwd y /etc/group:

   -rw-r--r-- 1 ana web 1240 nov 27 10:00 index.html
                │   └── GID → 'web'
                └────── UID → 'ana'

Esos dos números deciden qué clase de permisos te toca (dueño, grupo u otros: lección de
permisos). Cambiarlos es cambiar QUIÉN puede qué.

Quién puede cambiar qué (y por qué):

                          el dueño             root
   chmod (los permisos)   sí, en lo suyo       sí, en todo
   chgrp (el grupo)       sí, pero solo a un   sí, a cualquier grupo
                          grupo en el que esté
   chown (el dueño)       NO                   sí

   ¿Por qué el dueño no puede regalar un archivo? Porque podría 'regalarle' a otra persona
   un archivo enorme (y llenarle la cuota), o hacer aparecer un programa con setuid de
   otro. Por eso chown a otro usuario es solo de root (en Linux: CAP_CHOWN).

En el Acto III viste chgrp como usuario común. Acá, adentro de lab, sos root: podés darle
cualquier archivo a cualquiera. Ese poder es justamente el que hay que usar con cuidado:
un chown -R mal tipeado en / deja el sistema sin arrancar.

Para entrar:   lxc exec lab -- bash        (y para ser ana:  su - ana)

Demo 1: ls -l, stat y los números de verdad (ls -n).
EOF
}

TEORIA_TIT[2]="chown y chgrp: la sintaxis completa"
teoria_2() {
    cat <<'EOF'
   chown ana archivo              el dueño
   chown ana:web archivo          dueño y grupo a la vez
   chown :web archivo             solo el grupo (= chgrp web archivo)
   chown ana: archivo             en GNU: dueño ana y, como grupo, el PRIMARIO de ana
   chgrp web archivo              solo el grupo
   chown 1001:2000 archivo        con números (sirve aunque la cuenta no exista)

   ⚠ Ubuntu 26.04 trae el chown de uutils (en Rust), y ahí 'chown ana:' NO cambia el grupo:
     deja el que tenía. El de GNU sí (está instalado como gnuchown). Para que funcione igual
     en cualquier sistema, escribí el grupo: chown ana:ana archivo. (Comprobá siempre con
     ls -l: es la diferencia entre lo que creés que hiciste y lo que hiciste.)

   -R          recursivo: la carpeta y TODO lo de adentro
   -v / -c     muestra qué cambió (-c: solo lo que cambió de verdad)
   --reference=OTRO   copiar el dueño y el grupo de OTRO archivo

   Comprobar:
      ls -l archivo · ls -ld carpeta      (-d: la carpeta misma, no lo de adentro)
      stat -c '%U:%G %a %n' archivo      dueño:grupo, permisos en octal y nombre

El combo de siempre para una carpeta de equipo (como en bits especiales, pero ahora el
dueño también lo elegís vos):

   chown -R ana:web /srv/web
   find /srv/web -type d -exec chmod 2775 {} +       carpetas: rwx para el grupo + setgid
   find /srv/web -type f -exec chmod 664 {} +        archivos: rw para el grupo

   ¿Por qué no chmod -R 2775 /srv/web? Porque les daría x (y setgid) también a los
   ARCHIVOS. Con find separás carpetas de archivos (o con chmod -R g+rwX, la X mayúscula).

Demos 2 y 3: chown en sus formas, y el combo de la carpeta de equipo.
EOF
}

TEORIA_TIT[3]="Enlaces simbólicos y chown: ¿al enlace o al destino?"
teoria_3() {
    cat <<'EOF'
Un enlace simbólico es un archivo chiquito con una RUTA adentro (lección de enlaces). Tiene
su propio dueño, pero casi nunca importa: los permisos que valen son los del destino.

   chown bruno actual            cambia el dueño del DESTINO (sigue el enlace)
   chown -h bruno actual         cambia el dueño del ENLACE mismo (no lo sigue)

   Con -R, por defecto chown NO entra a las carpetas a las que apuntan los enlaces que
   encuentra (es -P). Con -L sí las sigue: ⚠ un enlace a / y -R -L te cambia todo el
   sistema. Por eso -R solo, sin -L.

   ¿Cuándo importa el dueño del enlace? En carpetas con sticky bit (como /tmp): ahí el
   kernel no deja seguir un enlace si su dueño no es el mismo que el de la carpeta o el de
   quien lo sigue (fs.protected_symlinks). Es una protección contra ataques.

Demo 4: chown con y sin -h sobre un enlace.
EOF
}

TEORIA_TIT[4]="Archivos huérfanos: cuando el dueño ya no existe"
teoria_4() {
    cat <<'EOF'
Si borrás una cuenta con userdel (sin -r), o sus archivos estaban fuera de su home, esos
archivos siguen ahí con el UID de una cuenta que ya no existe: ls -l muestra el NÚMERO.

   -rw-r--r-- 1 1005 1005  300 nov 20 informe.txt      ← nadie con UID 1005

   El peligro: si mañana creás una cuenta nueva y recibe el UID 1005, HEREDA todos esos
   archivos. Por eso en una auditoría se buscan:

   find / -xdev -nouser               archivos sin dueño existente
   find / -xdev -nogroup              sin grupo existente
   find / -xdev \( -nouser -o -nogroup \) -ls     las dos cosas, con detalle

   -xdev: no cruzar a otros sistemas de archivos (lección de la FHS: /proc, /sys…).
   Sin -xdev, find entra también a /proc y a los discos montados: tarda mucho más y muestra
   cosas que no te interesan.

   Qué hacer con ellos: dárselos a alguien (chown bruno …), archivarlos, o borrarlos. Y
   para que no vuelva a pasar: antes de userdel, find / -xdev -user CUENTA.

   Y al revés: find / -xdev -user ana     todo lo de ana, en cualquier lado.

Demo 5: crear un huérfano a propósito y encontrarlo.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ chown bruno archivo   como usuario común   →  Operation not permitted
    Regalar archivos es solo de root.

  ✘ chown -R ana:web /srv/web   y no cambió lo de adentro de /srv/web/actual
    actual es un enlace a otra carpeta: -R no lo sigue (está bien así).

  ✘ chmod -R 2775 /srv/web   y los archivos quedaron ejecutables
    -R no distingue.   → find -type d / -type f, o chmod -R g+rwX

  ✘ chown ana:web /srv/web   y lo de adentro sigue siendo de root
    Sin -R, solo la carpeta.

  ✘ chown -R www-data / srv/web      (un espacio de más)
    Le cambiaste el dueño a TODO el sistema. No hay deshacer: snapshot o reinstalar.
    → leé dos veces cualquier -R antes del Enter

  ✘ ls -l muestra un número en vez de un nombre
    Archivo huérfano.   → find -nouser, y chown

  ✘ chown -R bruno: carpeta   y el grupo quedó como estaba (o UNKNOWN)
    El chown de uutils ignora el grupo vacío.   → chown -R bruno:bruno carpeta

  ✘ chgrp web archivo   como usuario común   →  Operation not permitted
    Solo podés pasarlo a un grupo en el que ESTÉS.   → id (¿estás en web?)

Machete:

  chown USR ARCH · chown USR:GRP ARCH · chown :GRP ARCH · chown USR: ARCH · chgrp GRP ARCH
  chown -R … · -h (el enlace) · -c (qué cambió) · --reference=OTRO
  stat -c '%U:%G %a %n' X · ls -ln (números)
  find D -type d -exec chmod 2775 {} + · find D -type f -exec chmod 664 {} + · chmod -R g+rwX
  find / -xdev -nouser · -nogroup · -user USR · -group GRP

Dónde leerlo:

  man chown  →  /-h, --no-dereference   /-R, --recursive   (y la sección de -H -L -P)
  man chgrp · man find → /-nouser   /-xdev
  man 7 capabilities → /CAP_CHOWN   (por qué solo root)

Con esto ya podés ir a los pasos: aula paso   (y entrá a lab: lxc exec lab -- bash)
EOF
}

preparar() {
    lab_restaurar || return 1
    en_lab "groupadd web && useradd -m -s /bin/bash -G web ana && useradd -m -s /bin/bash bruno
        mkdir -p /srv/web/css /srv/web/img /srv/compartida /srv/viejo
        echo '<h1>hola</h1>' > /srv/web/index.html; echo 'body{}' > /srv/web/css/estilo.css; echo png > /srv/web/img/logo.png
        ln -s index.html /srv/web/actual
        echo 'informe de ana' > /home/ana/informe.txt && chown ana:ana /home/ana/informe.txt
        useradd -u 4321 -M -s /usr/sbin/nologin temporal
        echo uno > /srv/viejo/a.txt; echo dos > /srv/viejo/b.txt; mkdir /srv/viejo/sub; echo tres > /srv/viejo/sub/c.txt
        chown -R temporal:temporal /srv/viejo && userdel temporal" >/dev/null 2>&1
}

_due() { en_lab "stat -c '%U:%G' $1" 2>/dev/null; }
_huerfanos() { en_lab "find / -xdev \\( -nouser -o -nogroup \\) 2>/dev/null | sort" 2>/dev/null; }

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="ls -l, stat y los números de verdad"
DEMO_CMD[1]='lxc exec $LAB -- ls -l /etc/passwd /home
lxc exec $LAB -- ls -ln /home
lxc exec $LAB -- stat -c "%U(%u):%G(%g) %a %n" /etc/shadow /home/ubuntu'
DEMO_TXT[1]="ls -l traduce los números a nombres; ls -n muestra los números que de verdad guarda el
inodo. stat da los dos (%U el nombre, %u el número), y los permisos en octal."

DEMO_TIT[2]="chown en sus formas"
DEMO_CMD[2]='lxc exec $LAB -- bash -c "touch /tmp/d1 /tmp/d2 /tmp/d3; chown ana /tmp/d1; chown ana:web /tmp/d2; chown :web /tmp/d3; ls -l /tmp/d1 /tmp/d2 /tmp/d3"
lxc exec $LAB -- bash -c "chown -c bruno: /tmp/d1 /tmp/d2; rm -f /tmp/d1 /tmp/d2 /tmp/d3"'
DEMO_TXT[2]="Solo el dueño, dueño y grupo, solo el grupo. Con bruno: (dos puntos y nada después), el
chown de uutils de Ubuntu 26.04 cambió el dueño pero NO el grupo (el de GNU le habría puesto
el primario de bruno). -c avisa qué cambió: mirá qué dice de verdad."

DEMO_TIT[3]="por dentro: el combo de la carpeta de equipo"
DEMO_UNO[3]=1
DEMO_CMD[3]='lxc exec $LAB -- bash -c "cp -r /srv/web /tmp/web-demo; chmod -R 2775 /tmp/web-demo; ls -l /tmp/web-demo/index.html; rm -rf /tmp/web-demo"
lxc exec $LAB -- bash -c "cp -r /srv/web /tmp/web-demo; find /tmp/web-demo -type d -exec chmod 2775 {} +; find /tmp/web-demo -type f -exec chmod 664 {} +; ls -l /tmp/web-demo/index.html; ls -ld /tmp/web-demo/css; rm -rf /tmp/web-demo"'
DEMO_TXT[3]="Con chmod -R 2775, el ARCHIVO index.html quedó -rwxrwsr-x: ejecutable y con setgid, que no
tiene sentido. Con find separando carpetas (2775) de archivos (664), cada uno quedó como
corresponde."

DEMO_TIT[4]="chown con y sin -h sobre un enlace"
DEMO_CMD[4]='lxc exec $LAB -- bash -c "cd /tmp; echo x > dest; ln -sf dest enl; chown bruno enl; ls -l dest enl"
lxc exec $LAB -- bash -c "cd /tmp; chown root dest; chown -h bruno enl; ls -l dest enl; rm -f dest enl"'
DEMO_TXT[4]="Sin -h, chown siguió el enlace y le cambió el dueño al DESTINO (dest pasó a bruno; enl,
no). Con -h cambió el ENLACE mismo, y dest quedó como estaba."

DEMO_TIT[5]="crear un huérfano a propósito y encontrarlo"
DEMO_CMD[5]='lxc exec $LAB -- bash -c "useradd -M fantasma; touch /tmp/del-fantasma; chown fantasma /tmp/del-fantasma; userdel fantasma; ls -l /tmp/del-fantasma"
lxc exec $LAB -- bash -c "find / -xdev -nouser 2>/dev/null | head; rm -f /tmp/del-fantasma"'
DEMO_TXT[5]="Después del userdel, el archivo muestra un número en vez de un nombre: es huérfano.
find -nouser lo encuentra (y también lo de /srv/viejo, del escenario de esta lección)."

# ── pasos (adentro de lab, como root) ───────────────────────────────────────
PASO_TIPO[1]=respuesta
PASO_TXT[1]="Adentro de lab: ¿de quién es /srv/web/index.html? (el dueño)"
PASO_RESP[1]='root'
PASO_AYUDA[1]="ls -l o stat te lo dicen."
PASO_AYUDA2[1]="ls -l /srv/web/index.html: la tercera columna es el dueño, la cuarta el grupo. stat -c %U
da solo el dueño."
PASO_SOL[1]="stat -c %U /srv/web/index.html"
PASO_OK[1]="root: lo creó el escenario, que corre como root. Todo lo que crea root es de root.
Si la web la va a mantener ana, así no puede ni editarla: hay que dársela (paso 2).
stat -c '%U:%G' da dueño y grupo juntos, cómodo para comparar."

PASO_TXT[2]="Hacé que /srv/web/index.html sea de ana (solo el dueño)."
PASO_AYUDA[2]="chown con el nombre del nuevo dueño."
PASO_AYUDA2[2]="chown USUARIO ARCHIVO cambia el dueño (el grupo queda como estaba). Solo root puede hacerlo.
chown ana /srv/web/index.html"
PASO_SOL[2]='chown ana /srv/web/index.html'
PASO_OK[2]="index.html es de ana (el grupo sigue siendo root). Ahora ana puede editarlo y cambiarle
los permisos.
Como ana (su - ana), un chown bruno sobre ese archivo daría Operation not permitted: lo
vas a comprobar en el paso 7."
verificar_2() { check_eq "/srv/web/index.html es de ana" ana "$(en_lab 'stat -c %U /srv/web/index.html')"; }

PASO_TXT[3]="Ahora toda la web: que /srv/web y TODO lo de adentro sea de ana y del grupo web."
PASO_AYUDA[3]="chown con dueño:grupo, y recursivo."
PASO_AYUDA2[3]="chown USUARIO:GRUPO cambia los dos; -R lo aplica a la carpeta y a todo lo de adentro.
chown -R ana:web /srv/web"
PASO_SOL[3]='chown -R ana:web /srv/web'
PASO_OK[3]="Todo /srv/web es ana:web: la carpeta, las subcarpetas y los archivos. El enlace actual
también (chown -R cambia el enlace mismo, sin seguirlo).
Sin -R, solo /srv/web habría cambiado: lo de adentro seguía siendo de root."
verificar_3() {
    local n; n=$(en_lab "find /srv/web ! -user ana -o ! -group web | wc -l" 2>/dev/null)
    check_eq "todo /srv/web es ana:web" 0 "$n"
}

PASO_TXT[4]="Dale la carpeta /srv/compartida al grupo web, sin cambiar su dueño."
PASO_AYUDA[4]="Solo el grupo: chgrp, o chown con los dos puntos adelante."
PASO_AYUDA2[4]="chgrp GRUPO CARPETA cambia solo el grupo. chown :GRUPO CARPETA hace lo mismo (sin nada antes
de los dos puntos, el dueño no cambia)."
PASO_SOL[4]='chgrp web /srv/compartida'
PASO_OK[4]="/srv/compartida es root:web. Es lo de siempre para una carpeta de equipo: el dueño puede
seguir siendo root, y el grupo da el acceso.
chown :web /srv/compartida era lo mismo."
verificar_4() { check_eq "/srv/compartida es de root y del grupo web" root:web "$(_due /srv/compartida)"; }

PASO_TXT[5]="Dejá los permisos de /srv/web como en una carpeta de equipo: todas las carpetas en 2775 y
todos los archivos en 664 (sin tocar el enlace)."
PASO_AYUDA[5]="Hay que distinguir carpetas de archivos: chmod -R no lo hace."
PASO_AYUDA2[5]="find /srv/web -type d -exec chmod 2775 {} +  para las carpetas, y lo mismo con -type f y 664
para los archivos. (-type f no incluye enlaces: el enlace no se toca.)"
PASO_SOL[5]='find /srv/web -type d -exec chmod 2775 {} + ; find /srv/web -type f -exec chmod 664 {} +'
PASO_OK[5]="Carpetas drwxrwsr-x (2775: el setgid hace que lo nuevo nazca del grupo web) y archivos
-rw-rw-r-- (664).
Con chmod -R 2775 los archivos habrían quedado ejecutables y con setgid (la demo 3)."
verificar_5() {
    check_eq "todas las carpetas en 2775" 0 "$(en_lab "find /srv/web -type d ! -perm 2775 | wc -l" 2>/dev/null)"
    check_eq "todos los archivos en 664" 0 "$(en_lab "find /srv/web -type f ! -perm 664 | wc -l" 2>/dev/null)"
}

PASO_TXT[6]="El enlace /srv/web/actual apunta a index.html. Hacé que el ENLACE sea de bruno, sin cambiar
el dueño de index.html."
PASO_AYUDA[6]="chown sigue los enlaces, salvo que le digas que no."
PASO_AYUDA2[6]="chown bruno /srv/web/actual cambiaría el dueño de index.html (el destino). Con -h
(no-dereference) cambia el enlace mismo: chown -h bruno /srv/web/actual"
PASO_SOL[6]='chown -h bruno /srv/web/actual'
PASO_OK[6]="ls -l /srv/web muestra actual de bruno, e index.html sigue siendo de ana.
Sin -h, le habrías regalado index.html a bruno sin querer.
El dueño de un enlace casi nunca importa, salvo en carpetas con sticky bit como /tmp."
verificar_6() {
    check_eq "el enlace actual es de bruno" bruno "$(en_lab 'stat -c %U /srv/web/actual')"
    check_eq "index.html sigue siendo de ana" ana "$(en_lab 'stat -L -c %U /srv/web/actual')"
}

PASO_TIPO[7]=respuesta
PASO_TXT[7]="Entrá como ana (su - ana) e intentá chown bruno /home/ana/informe.txt. ¿Pudo? (si o no)"
PASO_RESP[7]='no'
PASO_AYUDA[7]="El archivo es de ana. ¿Alcanza con ser el dueño para regalarlo?"
PASO_AYUDA2[7]="su - ana te da una shell de ana. chown a otro usuario necesita la capacidad CAP_CHOWN, que
tiene root y nadie más. exit para volver a root."
PASO_SOL[7]="su - ana -c 'chown bruno /home/ana/informe.txt' >/dev/null 2>&1 && echo si || echo no"
PASO_OK[7]="No: Operation not permitted, aunque el archivo es de ana. Regalar archivos es de root.
Lo que ana SÍ puede: chmod sobre lo suyo, y chgrp a un grupo en el que esté (chgrp web
informe.txt, porque ana está en web)."

PASO_TXT[8]="Guardá en /root/huerfanos.txt (adentro de lab) la lista de archivos y carpetas que no tienen
dueño o grupo existente, buscando en todo el sistema de archivos de / (sin cruzar a otros)."
PASO_AYUDA[8]="find tiene condiciones para 'sin dueño' y 'sin grupo', y una para no cruzar de sistema de
archivos."
PASO_AYUDA2[8]="find / -xdev -nouser encuentra lo que tiene un UID sin cuenta; -nogroup, un GID sin grupo.
Juntas con -o, entre paréntesis escapados: find / -xdev \\( -nouser -o -nogroup \\) 2>/dev/null
y la salida a /root/huerfanos.txt."
PASO_SOL[8]="find / -xdev \\( -nouser -o -nogroup \\) 2>/dev/null | sort > /root/huerfanos.txt"
PASO_OK[8]="Ahí está /srv/viejo con todo lo de adentro: eran de 'temporal', una cuenta que se borró sin
-r y sin buscar sus archivos.
Si mañana creás una cuenta que recibe ese UID, hereda todo eso. Por eso se buscan."
verificar_8() {
    local esp enc; esp=$(_huerfanos); enc=$(en_lab "sort /root/huerfanos.txt" 2>/dev/null)
    check_conjunto_txt "/root/huerfanos.txt tiene los archivos sin dueño o sin grupo" "$enc" "$esp"
}

PASO_TXT[9]="Dale todo /srv/viejo a bruno (dueño y grupo bruno), para que no quede nada huérfano."
PASO_AYUDA[9]="Como en el paso 3."
PASO_AYUDA2[9]="chown -R bruno:bruno /srv/viejo. Ojo con chown -R bruno: (sin el grupo): en Ubuntu 26.04
(uutils) no cambia el grupo, y el grupo de esos archivos también es huérfano."
PASO_SOL[9]='chown -R bruno:bruno /srv/viejo'
PASO_OK[9]="find / -xdev \\( -nouser -o -nogroup \\) ya no encuentra nada: /srv/viejo es bruno:bruno.
Si probaste con 'bruno:', viste que el grupo quedó UNKNOWN: el chown de uutils no completa
el grupo vacío (el de GNU, gnuchown, sí). Por eso conviene escribirlo siempre.
En una empresa, lo normal es dárselo al jefe del que se fue, o archivarlo y borrarlo."
verificar_9() {
    check_eq "no queda nada huérfano" "" "$(_huerfanos)"
    check_eq "/srv/viejo es de bruno" bruno:bruno "$(_due /srv/viejo/sub/c.txt)"
}

PASO_TIPO[10]=respuesta
PASO_TXT[10]="Para cerrar: ¿qué opción de chown hace que cambie el enlace y no su destino?"
PASO_RESP[10]='-h|--no-dereference|h'
PASO_AYUDA[10]="La usaste en el paso 6."
PASO_AYUDA2[10]="man chown, buscá /dereference: la opción que NO sigue los enlaces."
PASO_SOL[10]='echo -h'
PASO_OK[10]="-h (--no-dereference). Y con -R, chown no sigue los enlaces a carpetas (-P, por defecto):
nunca le agregues -L a un chown -R si no sabés a dónde apuntan.
Todo esto quedó en lab: la próxima vez que empieces la lección, vuelve a 'limpio'."

cierre() {
    cat <<'EOF'
  1. ¿Por qué un usuario común no puede regalarle un archivo propio a otro?
  2. ¿Qué diferencia hay entre chown ana:web, chown :web y chown ana:?
  3. ¿Por qué no se usa chmod -R 2775 para una carpeta de equipo? ¿Qué se hace en cambio?
  4. ¿Qué cambia chown sobre un enlace con y sin -h?
  5. ¿Qué es un archivo huérfano, por qué es peligroso y cómo se encuentra?
EOF
}
