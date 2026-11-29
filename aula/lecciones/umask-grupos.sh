# Lección del Aula · dueños, grupos y umask (desbloquea "umask-grupos")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
LECCION_ID=umask-grupos
LECCION_VERSION=2
LECCION_TITULO="Dueños, grupos y umask: id, chgrp, chown y sg"
LECCION_ATOMO=umask-grupos
LECCION_MINUTOS=45
LECCION_COMANDOS="id umask chgrp chown sg stat"
LECCION_REQUIERE="sg"
LECCION_INSTALAR="sudo apt install util-linux-extra"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: tu identidad viaja con cada proceso"
teoria_1() {
    cat <<'EOF'
Para el kernel no sos un nombre: sos un NÚMERO. Tu usuario es un UID, y además
pertenecés a uno o más grupos, cada uno con su GID.

   $ id
   uid=1000(alumno) gid=1000(alumno) groups=1000(alumno),4(adm),27(sudo),100(users)
   └──── vos ────┘ └─ grupo PRIMARIO ┘ └──────── TODOS tus grupos ─────────────┘

   uid      tu usuario, como número (el nombre es para los humanos)
   gid      tu grupo PRIMARIO: el que reciben los archivos que creás
   groups   todos los grupos en los que estás: el primario y los secundarios

Dónde está escrito:

   /etc/passwd   una línea por usuario. El campo 3 es el UID y el 4 el GID del grupo
                 primario (lo viste en la lección de buscar ayuda:  man 5 passwd ).
   /etc/group    una línea por grupo:  nombre:x:GID:miembros
                 los miembros son los que lo tienen como grupo SECUNDARIO

   getent passwd alumno     getent group users     (leen esos archivos, y también
                                                     directorios de red si los hay)

La idea clave: cada PROCESO lleva tu identidad. Cuando abrís una terminal, el shell
corre con tu UID y tus grupos; todo lo que lanzás desde ahí los hereda. Cuando un
proceso quiere abrir un archivo, el kernel compara la identidad del PROCESO con el
dueño, el grupo y los permisos del archivo (lección anterior).

   Por eso, si te agregan a un grupo nuevo, no lo vas a ver en la terminal que ya
   tenías abierta: tu shell arrancó con la lista vieja. Hace falta volver a entrar
   (o usar newgrp / sg, parte 4).

Esta lección es todo lo que pasa con dueños y grupos SIN ser root: de quién son los
archivos que creás, qué permisos tienen al nacer (umask), y qué podés cambiar vos.
Crear usuarios y grupos (useradd, usermod) pide root: va en un acto propio.

Demo 1: id, y las líneas de /etc/passwd y /etc/group que lo explican.
EOF
}

TEORIA_TIT[2]="De quién es lo que creás, y quién puede cambiarlo"
teoria_2() {
    cat <<'EOF'
Cuando creás un archivo o una carpeta:

   DUEÑO   tu UID
   GRUPO   tu grupo PRIMARIO (salvo en una carpeta con setgid: lección siguiente)

   $ touch nuevo.txt; stat -c '%U %G' nuevo.txt
   alumno alumno

Para cambiarlos:

   chgrp GRUPO archivo        cambia el grupo
   chown USUARIO archivo      cambia el dueño
   chown USUARIO:GRUPO a      los dos a la vez
   chown :GRUPO archivo       solo el grupo (= chgrp)
   -R                         recursivo, como en chmod

Lo que podés hacer sin ser root, y por qué:

   chgrp   sí, si sos el DUEÑO del archivo y el grupo nuevo es UNO DE LOS TUYOS.
           Pasarle un archivo a tu equipo es razonable.
           chgrp root mi-archivo   →  "Operation not permitted": no estás en root

   chown   NO, nunca, salvo root. Ni siquiera a un archivo tuyo.
           ¿Por qué? Si pudieras regalarle archivos a otro usuario, podrías llenarle
           la cuota de disco, o hacerle aparecer archivos que no creó (y que tal vez
           lo comprometen). Solo el administrador decide quién es dueño de qué.

Lo que necesitás para usar el archivo después del chgrp:

   Cambiar el grupo no cambia los PERMISOS. Si querés que tu grupo pueda escribir,
   además del chgrp hace falta  chmod g+w . Grupo y permisos son dos cosas que se
   ajustan por separado.

      chgrp users informe.txt      el archivo pasa a ser "del grupo users"
      chmod g+rw informe.txt       y los de users lo pueden leer y escribir

Ver dueño y grupo:   ls -l   ·   stat -c '%U %G %n'   ·   con números:  ls -n

Demo 5: chgrp a un grupo tuyo, a uno ajeno, y chown.
EOF
}

TEORIA_TIT[3]="umask: los permisos con los que nace todo"
teoria_3() {
    cat <<'EOF'
¿Por qué un archivo nuevo nace con 664 o 644, y no con 777? Hay dos piezas:

   1. el PROGRAMA pide unos permisos al crear:
      archivos → 666 (rw-rw-rw-)     carpetas → 777 (rwxrwxrwx)
      (los programas nunca piden x para un archivo de datos: por eso un archivo
      nuevo nunca nace ejecutable)
   2. el kernel le SACA los bits que estén en tu umask, y eso queda.

   La umask es una máscara de "lo que NO querés dar". No es una resta: es un
   "apagá estos bits".

      pedido       666  rw-rw-rw-          777  rwxrwxrwx
      umask        022  ----w--w-          022  ----w--w-
      resultado    644  rw-r--r--          755  rwxr-xr-x

   Los valores típicos:

      umask    archivos   carpetas   para qué
      022      644        755        cada uno lo suyo, todos leen
      002      664        775        el grupo también escribe (Ubuntu con grupo
                                     privado por usuario: tu VM)
      027      640        750        el grupo lee, otros nada
      077      600        700        todo privado

   Como es un "apagar" y no una resta: con umask 000 un archivo nace 666 (no 777),
   porque nadie pidió la x. Y con umask 111, una CARPETA nace 666: sin x, ¡no se
   puede entrar! (demo 3)

Ver y cambiar:

   umask              la actual, en octal (0002: el 0 de adelante es el de los bits
                      especiales)
   umask -S           la misma, en letras: lo que SÍ se da (u=rwx,g=rwx,o=rx)
   umask 027          la cambia, para este shell y todo lo que lances desde él

   ⚠ La umask es del PROCESO (parte 1): si la cambiás en tu terminal, queda así hasta
   que la cierres. Para crear UNA cosa con otra umask sin cambiar tu shell, usá una
   subshell entre paréntesis:

      ( umask 077; mkdir secreto )      →  secreto nace 700, y tu shell sigue igual

   Para que sea permanente, va en ~/.bashrc (o en /etc/login.defs, para todos).

La umask actúa solo al CREAR. No cambia archivos que ya existen, y touch sobre un
archivo existente no toca sus permisos. cp crea un archivo nuevo: los permisos del
original, pasados por tu umask (salvo cp -p, que los conserva).

Demos 2, 3, 4 y 7: la umask en acción, el "apagar", la herencia y cp.
EOF
}

TEORIA_TIT[4]="Trabajar con un grupo: sg y newgrp"
teoria_4() {
    cat <<'EOF'
Los archivos que creás reciben tu grupo PRIMARIO. ¿Y si querés crearlos para un grupo
secundario, sin hacer chgrp después de cada uno?

   sg GRUPO -c 'comando'     ejecuta UN comando con ese grupo como primario
   sg users -c 'touch equipo.txt'      →  equipo.txt nace con el grupo users

   newgrp GRUPO              abre un shell NUEVO con ese grupo como primario
                             (exit para volver al anterior)

   Las dos funcionan sin contraseña si ya sos miembro del grupo. Son la forma de
   "ponerte la camiseta" de un grupo por un rato.

Por qué existen (y la trampa de los grupos nuevos):

   Tu lista de grupos se arma cuando iniciás sesión. Si el administrador te agrega a
   un grupo (usermod -aG equipo vos), tu terminal abierta no se entera:

      $ id                  ← sin el grupo nuevo
      $ newgrp equipo       ← un shell que sí lo tiene
      (o cerrar la sesión y volver a entrar)

   Es el "me agregaron al grupo docker y sigue diciendo permiso denegado" de siempre.

La forma prolija de compartir una carpeta con un grupo no es sg cada vez, sino una
carpeta con el bit setgid: todo lo que se crea adentro hereda el grupo de la carpeta.
Es la lección siguiente.

Resumen de las tres herramientas de grupo:

   chgrp    cambia el grupo de algo que YA existe
   sg       crea cosas con otro grupo, un comando a la vez
   setgid   hace que una carpeta "contagie" su grupo (lección siguiente)

Demo 6: sg, y lo que pasa con el grupo de lo que creás.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ chown otro-usuario archivo   y "Operation not permitted"
    Solo root puede cambiar el dueño.   → pedile a root, o copialo y que el otro lo
    copie de vuelta (la copia es de quien la hace)

  ✘ chgrp root archivo   y "Operation not permitted"
    Solo podés pasar archivos a grupos en los que estás.   → id -Gn para ver cuáles

  ✘ chgrp equipo informe.txt   y el grupo sigue sin poder escribir
    El grupo cambió, los permisos no.   → chmod g+w informe.txt

  ✘ umask 077   en la terminal, y una hora después nada se puede compartir
    La umask quedó cambiada para todo ese shell.   → ( umask 077; comando )

  ✘ "pongo umask 000 y los archivos no salen ejecutables"
    La umask solo apaga bits; los programas no piden x para archivos.   → chmod +x

  ✘ me agregaron a un grupo y sigo sin acceso
    Tu shell arrancó con la lista vieja.   → newgrp GRUPO, o salir y volver a entrar

  ✘ calcular la umask "restando" con dígitos que no se pueden restar
    Es apagar bits: 666 con umask 027 da 640 (no 639).

Machete:

  id · id -un · id -gn · id -Gn         todo · usuario · grupo primario · grupos
  groups                                tus grupos (= id -Gn)
  getent passwd USR · getent group GRP  las líneas de /etc/passwd y /etc/group
  stat -c '%U %G %n' f · ls -n f        dueño y grupo · con números
  chgrp GRUPO f · chown :GRUPO f        cambiar el grupo (a uno tuyo)
  chown USR[:GRP] f                     cambiar el dueño (solo root)
  umask · umask -S · umask 027          ver · ver en letras · cambiar
  ( umask 077; mkdir d )                una umask solo para un comando
  sg GRUPO -c 'cmd' · newgrp GRUPO      un comando · un shell, con otro grupo

Dónde leerlo:

  help umask           (umask es un builtin: lección de más ayuda)
  man id · man chgrp · man chown        (o las gnu: man gnuchown, más completa)
  man sg · man newgrp
  man 5 group          el formato de /etc/group

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    printf 'informe del proyecto\n' > proyecto.txt; chmod 644 proyecto.txt
}

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="id, y de dónde sale"
DEMO_CMD[1]='id
getent passwd "$(id -un)"
getent group users
id -gn; id -Gn'
DEMO_TXT[1]="id te muestra tu UID, tu grupo primario (gid) y todos tus grupos. La línea de
/etc/passwd tiene tu UID en el campo 3 y el GID del primario en el 4. La de
/etc/group de users termina con sus miembros: ahí estás vos, como secundario."

DEMO_TIT[2]="la umask en acción"
DEMO_CMD[2]='( umask 022; touch a022; mkdir d022 )
( umask 027; touch a027; mkdir d027 )
( umask 077; touch a077; mkdir d077 )
stat -c "%a %A %n" a022 d022 a027 d027 a077 d077'
DEMO_TXT[2]="Los mismos touch y mkdir, con tres umasks: los archivos nacen 644, 640 y 600; las
carpetas 755, 750 y 700. Cada comando fue en una subshell (entre paréntesis), así que la
umask de este shell no cambió."

DEMO_TIT[3]="por dentro: la umask apaga, no resta"
DEMO_CMD[3]='( umask 000; touch f000 ); stat -c "%a %n" f000
( umask 111; mkdir d111 ); stat -c "%a %A %n" d111
cd d111'
DEMO_TXT[3]="Con umask 000 el archivo nace 666, no 777: touch pidió 666 y la umask no apagó nada.
Nadie pidió la x. Con umask 111 (apagar todas las x), la carpeta nace 666: sin x, y no
se puede entrar. La umask es 'apagar estos bits', no una resta."

DEMO_TIT[4]="por dentro: la umask es del proceso, y se hereda"
DEMO_CMD[4]='umask
( umask 077; echo "adentro de la subshell: $(umask)" )
umask
bash -c "umask 027; bash -c umask"'
DEMO_TXT[4]="La subshell cambió SU umask; al terminar, la de este shell seguía igual. El último:
un bash puso 027, y el bash que lanzó adentro la heredó. Por eso cambiar la umask en tu
terminal afecta a todo lo que corras desde ahí."

DEMO_TIT[5]="chgrp sí (a un grupo tuyo), chown no"
DEMO_CMD[5]='touch mio.txt; stat -c "%U %G %n" mio.txt
chgrp users mio.txt; stat -c "%U %G %n" mio.txt
chgrp root mio.txt
chown root mio.txt'
DEMO_TXT[5]="chgrp users funcionó: el archivo es tuyo y users es uno de tus grupos. chgrp root
falló (no estás en root) y chown root también, aunque el archivo sea tuyo: cambiar el
dueño es solo para root."

DEMO_TIT[6]="sg: crear con otro grupo"
DEMO_CMD[6]='touch normal.txt
sg users -c "touch con-sg.txt"
stat -c "%G %n" normal.txt con-sg.txt'
DEMO_TXT[6]="normal.txt nació con tu grupo primario; con-sg.txt, con users: sg ejecutó el touch
con users como grupo primario. No pidió contraseña porque ya sos miembro de users."

DEMO_TIT[7]="cp, la umask y cp -p"
DEMO_CMD[7]='ls -l /etc/hostname
( umask 077; cp /etc/hostname copia1 )
cp -p /etc/hostname copia2
stat -c "%a %U %n" copia1 copia2'
DEMO_TXT[7]="/etc/hostname es 644 y de root. La copia con umask 077 nació 600 (los permisos del
original, pasados por la umask) y es TUYA: la copia es de quien la hace. Con -p se
conservaron los permisos (644), pero el dueño igual sos vos: cp -p no puede regalar
archivos (eso es chown, solo root)."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=respuesta
PASO_TXT[1]="¿Cuál es tu umask ahora? (como la muestra el comando)"
PASO_RESP[1]='@umask|@printf %03o $((8#$(umask)))|@printf %o $((8#$(umask)))'
PASO_AYUDA[1]="umask, sin nada, la muestra. Es un builtin: su ayuda está en help umask."
PASO_AYUDA2[1]="La umask es un número en octal que dice qué bits se APAGAN al crear archivos.
Cada proceso tiene la suya, y tu shell la muestra con el comando umask (sin
argumentos). El 0 de adelante es el de los bits especiales."
PASO_SOL[1]='umask'
PASO_OK[1]="Esa es tu umask. En tu VM suele ser 0002 (Ubuntu le da a cada usuario su propio grupo,
así que dejar escribir al grupo no expone nada); en otros sistemas, 0022.
umask -S te la muestra en letras, pero al revés: lo que SÍ se da.
Con 0002 tus archivos nacen 664 y tus carpetas 775."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="Pensalo: con umask 027, ¿con qué permisos nace un ARCHIVO nuevo creado con touch?
(octal)"
PASO_RESP[2]='640'
PASO_AYUDA[2]="touch pide 666. La umask 027 apaga: nada al dueño, w al grupo, todo a otros."
PASO_AYUDA2[2]="Hacelo por clase. Dueño: pide 6 (rw), umask 0 → queda 6. Grupo: pide 6 (rw),
umask 2 (apaga w) → queda 4 (r). Otros: pide 6 (rw), umask 7 (apaga todo) → queda 0.
Probalo en una subshell:  ( umask 027; touch prueba ); stat -c %a prueba"
PASO_SOL[2]='echo 640'
PASO_OK[2]="640: rw-r-----. touch pidió 666 y la umask 027 apagó la w del grupo y todo lo de otros.
Una carpeta con la misma umask nace 750 (mkdir pide 777).
027 es una umask típica de servidores: lo tuyo lo lee tu grupo y nadie más."

PASO_TXT[3]="Creá informe.txt de modo que NAZCA con permisos 640, usando umask (sin chmod) y SIN
cambiar la umask de tu terminal."
PASO_AYUDA[3]="Una subshell entre paréntesis: lo que cambies adentro no sale afuera."
PASO_AYUDA2[3]="La umask es del proceso: si la cambiás en tu terminal, queda cambiada. Entre
paréntesis, bash corre los comandos en una subshell, que tiene su propia umask y
desaparece al terminar. Adentro: la umask del paso 2 y el touch.
La forma:  ( umask ___; touch informe.txt )"
PASO_SOL[3]='( umask 027; touch informe.txt )'
PASO_OK[3]="informe.txt nació 640, sin chmod. Y tu terminal sigue con su umask de siempre:
fijate con umask.
Si hacías  umask 027  suelto, todo lo que crearas después en esa terminal nacía 640/750,
hasta cerrarla.
La subshell es el truco para 'un comando con otra configuración'."
verificar_3() {
    check_eq "informe.txt nació con 640" 640 "$(stat -c %a informe.txt 2>/dev/null)"
    if usado 'umask +0?27'; then pass "usaste umask para crearlo"; else fail "usaste umask para crearlo" "un umask 027 en tu historial" "no lo veo"; fi
}

PASO_TXT[4]="Creá la carpeta secreta/ para que nazca 700 (solo vos), otra vez con una umask en
una subshell y sin chmod."
PASO_AYUDA[4]="mkdir pide 777. ¿Qué umask apaga todo lo del grupo y todo lo de otros?"
PASO_AYUDA2[4]="Para que de 777 quede 700, hay que apagar los 7 del grupo y los 7 de otros, y
nada del dueño: la umask es 077. Igual que el paso 3: entre paréntesis, la umask y el
mkdir."
PASO_SOL[4]='( umask 077; mkdir secreta )'
PASO_OK[4]="secreta/ nació 700: rwx------.
umask 077 es la de 'todo privado': archivos 600 y carpetas 700. Conviene en una
terminal donde vas a manejar claves.
Ojo: lo que copies ADENTRO con cp sigue su propia regla (los permisos del original,
pasados por tu umask del momento)."
verificar_4() { check_eq "secreta/ nació con 700" 700 "$(stat -c %a secreta 2>/dev/null)"; }

PASO_TIPO[5]=respuesta
PASO_TXT[5]="¿Cómo se llama tu grupo PRIMARIO? (el nombre)"
PASO_RESP[5]='@id -gn'
PASO_AYUDA[5]="id te lo muestra en la parte gid=…; id -gn te da solo el nombre."
PASO_AYUDA2[5]="En la salida de id hay tres partes: uid (vos), gid (tu grupo primario) y groups
(todos). El primario es el que reciben los archivos que creás. id tiene opciones para
cada parte: -g el grupo primario, y -n para el nombre en vez del número."
PASO_SOL[5]='id -gn'
PASO_OK[5]="Ese es tu grupo primario: el que reciben los archivos que creás (fijate con stat -c %G
informe.txt).
En Ubuntu cada usuario tiene un grupo propio con su mismo nombre: por eso la umask 002
no expone nada, ese grupo sos solo vos.
El primario sale del campo 4 de tu línea en /etc/passwd."

PASO_TIPO[6]=respuesta
PASO_TXT[6]="¿En cuántos grupos estás, en total (el primario y los secundarios)?"
PASO_RESP[6]='@set -- $(id -G); echo $#'
PASO_AYUDA[6]="id -G te da todos los números de grupo en una línea; contalos (o groups)."
PASO_AYUDA2[6]="id -G imprime los GID de todos tus grupos, separados por espacios: el primario
primero y después los secundarios. Contá cuántos son, a mano o con wc -w."
PASO_SOL[6]='id -G | wc -w'
PASO_OK[6]="Esos son todos tus grupos. Cada uno te da acceso a lo que ese grupo tenga permitido:
adm te deja leer los logs del sistema, sudo te deja usar sudo, users es un grupo común.
Tu shell recibió esta lista al iniciar sesión: si te agregan a otro, hasta que no
vuelvas a entrar (o uses newgrp) no aparece."

PASO_TXT[7]="Pasale proyecto.txt al grupo users (que el archivo sea del grupo users), y dale a ese
grupo permiso de escritura."
PASO_AYUDA[7]="Dos cosas distintas: cambiar el grupo (chgrp) y cambiar los permisos (chmod)."
PASO_AYUDA2[7]="chgrp cambia a quién 'pertenece' el archivo por el lado del grupo, pero no toca
los permisos: proyecto.txt es 644, así que el grupo solo podría leer. Después, chmod
g+w le da la escritura. Podés hacer chgrp porque el archivo es tuyo y users es uno de
tus grupos."
PASO_SOL[7]='chgrp users proyecto.txt
chmod g+w proyecto.txt'
PASO_OK[7]="proyecto.txt es ahora del grupo users y tiene 664: los de users lo pueden leer y
escribir.
Con el chgrp solo, el grupo cambiaba pero seguía con r-- (644): grupo y permisos se
ajustan por separado.
Con  chown :users proyecto.txt  también cambiabas el grupo: chown con dos puntos y sin
usuario es un chgrp."
verificar_7() {
    check_eq "proyecto.txt es del grupo users" users "$(stat -c %G proyecto.txt 2>/dev/null)"
    if [ "$(( 8#$(stat -c %a proyecto.txt 2>/dev/null || echo 0) & 8#020 ))" != 0 ]; then pass "el grupo tiene permiso de escritura"
    else fail "el grupo tiene permiso de escritura" "una w en el grupo" "$(stat -c %A proyecto.txt 2>/dev/null)"; fi
}

PASO_TIPO[8]=respuesta
PASO_TXT[8]="El error típico. Probá regalarle proyecto.txt a root:  chown root proyecto.txt
¿Pudiste? (si o no)"
PASO_RESP[8]='no'
PASO_AYUDA[8]="Corrélo y leé el mensaje. ¿Quién puede cambiar el dueño de un archivo?"
PASO_AYUDA2[8]="El archivo es tuyo, pero cambiar el DUEÑO no es como cambiar los permisos o el
grupo: el kernel lo permite solo a root (técnicamente, a un proceso con la capacidad
CAP_CHOWN). La razón es de seguridad: pensá qué podrías hacerle a otro usuario si
pudieras regalarle archivos."
PASO_SOL[8]='chown root proyecto.txt > /dev/null 2>&1 && echo si || echo no'
PASO_OK[8]="No: 'Operation not permitted', aunque el archivo es tuyo. chown es solo para root.
Si los usuarios pudieran regalar archivos, podrían llenarle la cuota de disco a otro, o
hacerle aparecer archivos comprometedores que no creó.
Lo mismo te pasa con chgrp a un grupo en el que no estás (chgrp root proyecto.txt)."

PASO_TXT[9]="Creá equipo.txt de modo que NAZCA con el grupo users, sin usar chgrp ni chown
después."
PASO_AYUDA[9]="Hay un comando que ejecuta otro comando con un grupo distinto como primario."
PASO_AYUDA2[9]="Los archivos nacen con el grupo primario del proceso que los crea. sg GRUPO -c
'comando' corre ese comando con GRUPO como primario (si sos miembro, no pide
contraseña). El comando va entre comillas, como un solo argumento.
La forma:  sg ___ -c 'touch equipo.txt'"
PASO_SOL[9]="sg users -c 'touch equipo.txt'"
PASO_OK[9]="equipo.txt nació con el grupo users: sg corrió el touch con users como grupo primario.
Con newgrp users abrías un shell entero con ese grupo (y exit para volver).
Para una carpeta de equipo, lo prolijo no es sg cada vez: es el bit setgid, que hace que
todo lo de adentro herede el grupo. La lección siguiente."
verificar_9() {
    check_eq "equipo.txt nació con el grupo users" users "$(stat -c %G equipo.txt 2>/dev/null)"
    if usado '(^| )(sg|newgrp) '; then pass "usaste sg (o newgrp)"; else fail "usaste sg (o newgrp)" "un sg o newgrp en tu historial" "no lo veo (¿chgrp?)"; fi
}

PASO_TIPO[10]=respuesta
PASO_TXT[10]="Pensalo: con umask 000, ¿con qué permisos nace un archivo creado con touch? (octal)"
PASO_RESP[10]='666'
PASO_AYUDA[10]="La umask no apaga nada. ¿Qué permisos PIDE touch al crear un archivo?"
PASO_AYUDA2[10]="El resultado es lo que pide el programa menos lo que apague la umask. Con umask
000 no se apaga nada, así que queda exactamente lo que pidió touch. Los programas,
para un archivo de datos, piden lectura y escritura para todos, pero nunca ejecución."
PASO_SOL[10]='echo 666'
PASO_OK[10]="666: rw-rw-rw-. Sin x, aunque la umask no apague nada: touch nunca pidió x.
La umask solo APAGA bits; no puede dar lo que el programa no pidió. Por eso un archivo
nuevo nunca nace ejecutable: hay que hacer chmod +x.
Y por eso umask 000 es una mala idea: todo lo que crees, cualquiera lo puede escribir."

cierre() {
    cat <<'EOF'
  1. ¿Qué grupo recibe un archivo que creás? ¿Dónde está escrito cuál es?
  2. ¿Por qué podés hacer chgrp pero no chown, aunque el archivo sea tuyo?
  3. ¿Cómo funciona la umask? ¿Por qué con umask 000 un archivo no nace ejecutable?
  4. ¿Por qué conviene  ( umask 077; comando )  en vez de  umask 077  suelto?
  5. Te agregaron a un grupo y seguís sin acceso. ¿Por qué, y qué hacés?
EOF
}
