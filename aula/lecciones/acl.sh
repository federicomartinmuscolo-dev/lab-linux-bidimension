# Lección del Aula · ACL: permisos para alguien más (desbloquea "acl")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
LECCION_ID=acl
LECCION_VERSION=2
LECCION_TITULO="ACL: permisos para alguien más (getfacl, setfacl)"
LECCION_ATOMO=acl
LECCION_MINUTOS=45
LECCION_COMANDOS="getfacl setfacl chmod cp"
LECCION_REQUIERE="setfacl getfacl"
LECCION_INSTALAR="sudo apt install acl"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: los rwx no alcanzan, y la ACL es una lista de excepciones"
teoria_1() {
    cat <<'EOF'
Los permisos de siempre (lección de permisos) describen a TRES: el dueño, UN grupo y
todos los demás. En la vida real eso queda corto:

   · "el informe es mío y del grupo de ventas, pero ANA, que está en otro equipo,
     también tiene que poder leerlo"
   · "esta carpeta la escriben los de desarrollo Y los de soporte" (dos grupos)

Con rwx solo, tendrías que crear un grupo nuevo para cada combinación. La solución es
la ACL (Access Control List, lista de control de acceso): una lista de entradas
EXTRA, una por usuario o grupo, cada una con sus propios rwx.

   $ getfacl informe.txt
   # file: informe.txt
   # owner: feeder
   # group: feeder
   user::rw-              ← el dueño (los rwx de siempre)
   user:nobody:r--        ← una entrada para el USUARIO nobody
   group::r--             ← el grupo del archivo (los de siempre)
   group:users:rw-        ← una entrada para el GRUPO users
   mask::rw-              ← la máscara: el TOPE de las entradas extra (parte 3)
   other::---             ← otros (los de siempre)

   Las líneas con dos puntos seguidos (user::, group::, other::) son los permisos
   clásicos. Las que tienen un nombre en el medio son las extra.

Cuando un archivo tiene ACL, ls -l lo avisa con un + al final de los permisos:

   -rw-rw----+ 1 feeder feeder … informe.txt

El kernel las revisa así: si sos el dueño, valen los del dueño; si hay una entrada con
TU usuario, vale esa; si no, se juntan las de tus grupos (el del archivo y los que
tengan entrada); si nada coincide, valen los de otros. Igual que antes: una sola
categoría decide.

No hace falta ser root: el DUEÑO de un archivo puede ponerle ACL (como con chmod).
Lo que necesitás es el paquete acl (getfacl y setfacl) y un sistema de archivos que
las soporte (ext4, xfs y tmpfs, sí).

Demo 1: una ACL, mirada con getfacl y con ls -l.
EOF
}

TEORIA_TIT[2]="setfacl: agregar, sacar y borrar entradas"
teoria_2() {
    cat <<'EOF'
   setfacl -m ENTRADA archivo      modificar: agrega o cambia una entrada
   setfacl -x ENTRADA archivo      sacar una entrada (sin los permisos)
   setfacl -b archivo              borrar TODA la ACL (vuelve a los rwx de siempre)
   setfacl -R …                    recursivo, en una carpeta y todo lo de adentro

Cómo se escribe una entrada:

   u:USUARIO:PERMISOS      user:   un usuario       u:ana:rw    u:nobody:r
   g:GRUPO:PERMISOS        group:  un grupo         g:users:rwx
   m::PERMISOS             mask:   la máscara       m::rw
   o::PERMISOS             other:  otros            o::-

   Los permisos se escriben como en ls (rwx, r, rw) o con - para nada.
   Varias entradas a la vez, con coma:   setfacl -m u:ana:r,g:users:rw informe.txt

   Para -x no van los permisos:    setfacl -x u:ana informe.txt

Ejemplos de todos los días:

   setfacl -m u:ana:r informe.txt           ana puede leer, aunque no sea del grupo
   setfacl -m g:soporte:rwx proyecto/       un segundo grupo con todo en la carpeta
   setfacl -x u:ana informe.txt             ana ya no
   setfacl -b informe.txt                   sin ACL, como al principio

Ojo con las carpetas: para que alguien use algo de adentro, necesita x en la carpeta
(como siempre). Darle r a un archivo no sirve si no puede atravesar el camino.

   setfacl -m u:ana:x /home/feeder          ana puede ATRAVESAR tu home (no listarlo)
   setfacl -m u:ana:r /home/feeder/informe.txt   y leer ese archivo

Demos 2 y 3: setfacl -m, -x y -b, y una carpeta con dos grupos.
EOF
}

TEORIA_TIT[3]="La máscara: el tope de las entradas extra"
teoria_3() {
    cat <<'EOF'
Esta es la parte de las ACL que más confunde, y la que más se pregunta.

La MÁSCARA (mask::) es un TOPE. Los permisos de las entradas extra (usuarios con nombre,
grupos con nombre) y los del grupo del archivo nunca pueden ser más que la máscara:

   user:nobody:rw-     y    mask::r--     →    nobody, en la práctica, solo puede LEER
   getfacl te lo marca:   user:nobody:rw-     #effective:r--

   El dueño y otros NO pasan por la máscara: solo las entradas "del medio".

¿Por qué existe? Para que chmod siga funcionando en archivos con ACL. El truco:

   cuando un archivo tiene ACL, la columna del GRUPO en ls -l y en chmod ya no es el
   grupo del archivo: es la MÁSCARA.

   $ ls -l informe.txt
   -rw-rw----+  …        ← ese rw- del medio es la mask, no group::

   $ chmod g-w informe.txt       ← no le saca la w al grupo: baja la MÁSCARA a r--
   $ getfacl informe.txt
   user:nobody:rw-     #effective:r--
   group:users:rw-     #effective:r--      ← todos los "del medio" perdieron la w

   Así, un chmod 600 "de toda la vida" sigue cerrando el archivo para todos menos el
   dueño, aunque tenga ACL: la máscara queda en --- y apaga todas las entradas extra.

Cómo se maneja:

   · setfacl -m recalcula la máscara solo, para que entre la entrada que agregaste
     (salvo con -n)
   · si chmod la bajó, la subís con:   setfacl -m m::rw informe.txt
   · getfacl muestra #effective: cuando una entrada está recortada por la máscara

   La regla para recordar: si una entrada de la ACL "no funciona", mirá la máscara.

Demos 4 y 5: la máscara recortando, y chmod moviendo la máscara.
EOF
}

TEORIA_TIT[4]="ACL por defecto: que lo nuevo nazca con la ACL"
teoria_4() {
    cat <<'EOF'
Una ACL común se aplica a ESE archivo. Lo que creás después, adentro de una carpeta,
nace sin ella. Para una carpeta compartida eso no sirve: cada archivo nuevo habría que
arreglarlo a mano.

La ACL POR DEFECTO (default) es una ACL que tiene una CARPETA y que no se aplica a ella
misma: la heredan los archivos y carpetas que se CREAN adentro.

   setfacl -d -m g:users:rwx compartida/       la ACL por defecto
   setfacl    -m g:users:rwx compartida/       y la de la carpeta misma (para entrar)

   $ getfacl compartida
   …
   group:users:rwx                 ← la de la carpeta
   default:group:users:rwx         ← la que van a heredar los nuevos
   default:mask::rwx
   …

   $ touch compartida/nuevo.txt; getfacl compartida/nuevo.txt
   group:users:rwx       #effective:rw-     ← la heredó (recortada por su máscara)

   ¿Por qué rw- y no rwx? Porque touch pidió 666 (sin x, lección de umask): la máscara
   del archivo nuevo sale de lo que pidió el programa. Una carpeta nueva adentro sí
   tendría rwx, y además hereda la ACL por defecto para seguir pasándola.

Las dos cosas que siempre van juntas en una carpeta de equipo:

   1. setfacl -m … carpeta/       para que puedan entrar y usarla HOY
   2. setfacl -d -m … carpeta/    para que lo que se cree MAÑANA ya venga bien

   (La ACL por defecto no toca lo que ya está adentro: para eso, setfacl -R -m.)

Es el pariente del setgid en carpetas (lección anterior): setgid hace que lo nuevo
herede el GRUPO; la ACL por defecto, que herede PERMISOS para quien vos digas.

Demo 6: una carpeta con ACL por defecto, y lo que heredan sus hijos.
EOF
}

TEORIA_TIT[5]="Copias y respaldos: la ACL se pierde fácil"
teoria_5() {
    cat <<'EOF'
La ACL vive en el inodo del archivo (como los rwx). Eso tiene consecuencias:

   mv archivo otra/        se conserva: mismo inodo (lección de crear y copiar)
   cp archivo copia        ✘ se PIERDE: la copia es un archivo nuevo, sin ACL
   cp -p / cp -a           ✔ se conserva (cp -a: la opción de los respaldos)
   tar -cf x.tar …         ✘ por defecto no la guarda
   tar --acls -cf …        ✔ la guarda (y --acls también al extraer)

Respaldar y restaurar solo las ACL, sin tocar el contenido:

   getfacl -R carpeta > acl-respaldo.txt      todas las ACL del árbol, como texto
   setfacl --restore=acl-respaldo.txt         las vuelve a poner como estaban

   El archivo de respaldo es el mismo formato que muestra getfacl: se puede leer y
   editar. Y se restaura parado en el mismo lugar desde donde se hizo (las rutas son
   relativas, como en la lista de sha256: lección de sha256).

Ver qué archivos tienen ACL en un árbol:

   getfacl -R -s carpeta        -s (skip): solo los que tienen ACL extendida
   ls -l | grep '+ '            el + en ls -l

Demos 7 y 8: cp contra cp -a, y el respaldo de las ACL.
EOF
}

TEORIA_TIT[6]="Errores típicos, machete y dónde leerlo"
teoria_6() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ setfacl -m u:ana:rw f   y ana igual no puede escribir
    La máscara está más baja (chmod la bajó).   → getfacl f (mirá #effective)
    y  setfacl -m m::rw f

  ✘ chmod g-w f   y "el grupo sigue pudiendo escribir según getfacl"
    Con ACL, chmod g cambia la MÁSCARA, no group::. getfacl muestra group:: igual,
    pero con #effective recortado.

  ✘ le diste r a un archivo y el otro igual no puede leerlo
    Le falta x en alguna carpeta del camino.   → setfacl -m u:ana:x en cada carpeta

  ✘ la ACL por defecto no hace nada con lo que ya estaba
    Solo actúa al CREAR.   → setfacl -R -m … para lo existente

  ✘ la carpeta tiene ACL por defecto, pero no se puede entrar
    Falta la ACL de la carpeta misma (sin -d).   → setfacl -m g:X:rwx carpeta

  ✘ copiaste con cp y desapareció el +
    cp sin opciones no conserva la ACL.   → cp -a

  ✘ setfacl -x u:ana:r f   y error
    -x va sin los permisos.   → setfacl -x u:ana f

Machete:

  getfacl f                         ver la ACL     ls -l: un + al final
  setfacl -m u:USR:rw f             un usuario     g:GRP:rwx   un grupo
  setfacl -m u:a:r,g:b:rw f         varias entradas, con coma
  setfacl -x u:USR f                sacar una      setfacl -b f   borrar todas
  setfacl -m m::rw f                subir la máscara
  setfacl -d -m g:GRP:rwx d         ACL por defecto (la heredan los nuevos)
  setfacl -R -m g:GRP:rX d          recursivo (X: x solo a carpetas)
  cp -a · tar --acls                copiar o empaquetar CON la ACL
  getfacl -R d > r.txt · setfacl --restore=r.txt     respaldar y restaurar

Dónde leerlo:

  man setfacl  →  /-m  /-x  /-b  /-d  /--restore   y la sección ACL ENTRIES
  man getfacl  →  /-s  /-R
  man 5 acl    →  /ACCESS CHECK ALGORITHM   (cómo decide el kernel, y la máscara)

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    printf 'informe de ventas\n' > informe.txt; chmod 640 informe.txt
    mkdir -p compartida; chmod 770 compartida
}

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="una ACL, con getfacl y con ls -l"
DEMO_CMD[1]='cp informe.txt d1.txt
getfacl d1.txt
setfacl -m u:nobody:r d1.txt
getfacl d1.txt
ls -l d1.txt'
DEMO_TXT[1]="Sin ACL, getfacl muestra los tres de siempre (user::, group::, other::). Con setfacl
-m apareció user:nobody:r-- y una mask::. ls -l lo avisa con el + al final de los
permisos."

DEMO_TIT[2]="setfacl -m, -x y -b"
DEMO_CMD[2]='cp informe.txt d2.txt
setfacl -m u:nobody:r,g:users:rw d2.txt; getfacl --omit-header d2.txt
setfacl -x u:nobody d2.txt; getfacl --omit-header d2.txt
setfacl -b d2.txt; getfacl --omit-header d2.txt; ls -l d2.txt'
DEMO_TXT[2]="-m agregó dos entradas de una (con coma). -x sacó solo la de nobody (sin los
permisos: -x u:nobody). -b borró toda la ACL: quedaron los tres clásicos y se fue el +."

DEMO_TIT[3]="dos grupos en la misma carpeta"
DEMO_CMD[3]='mkdir dos; setfacl -m g:users:rwx,g:adm:rx dos
getfacl --omit-header dos
ls -ld dos'
DEMO_TXT[3]="La carpeta tiene su grupo de siempre y, además, users con todo y adm con lectura y
entrada. Con rwx solos, habría que crear un grupo nuevo con los dos equipos adentro."

DEMO_TIT[4]="por dentro: la máscara es el tope"
DEMO_CMD[4]='cp informe.txt d4.txt
setfacl -m u:nobody:rw d4.txt
setfacl -m m::r d4.txt
getfacl --omit-header d4.txt'
DEMO_TXT[4]="nobody tiene rw-, pero la máscara quedó en r--: getfacl marca user:nobody:rw-
#effective:r--. Lo que vale es lo recortado. El dueño y otros no pasan por la
máscara; las entradas del medio, sí."

DEMO_TIT[5]="por dentro: con ACL, chmod g mueve la máscara"
DEMO_CMD[5]='cp informe.txt d5.txt; setfacl -m u:nobody:rw,g:users:rw d5.txt
ls -l d5.txt
chmod g-w d5.txt
ls -l d5.txt
getfacl --omit-header d5.txt
chmod 600 d5.txt; getfacl --omit-header d5.txt'
DEMO_TXT[5]="Con ACL, la columna del grupo en ls -l es la MÁSCARA. chmod g-w la bajó a r--, y todas
las entradas del medio quedaron recortadas (#effective). chmod 600 la puso en ---: el
archivo quedó cerrado para todos menos el dueño, aunque la ACL siga escrita. Así chmod
sigue funcionando como siempre."

DEMO_TIT[6]="ACL por defecto: la heredan los nuevos"
DEMO_CMD[6]='mkdir equipo
setfacl -m g:users:rwx equipo; setfacl -d -m g:users:rwx equipo
getfacl --omit-header equipo
touch equipo/nuevo.txt; mkdir equipo/sub
getfacl --omit-header equipo/nuevo.txt
getfacl --omit-header equipo/sub | grep default'
DEMO_TXT[6]="La carpeta tiene la entrada de users para ella y una default: para sus hijos.
nuevo.txt heredó group:users, recortada a rw- por su máscara (touch no pidió x). sub/
heredó también las default: va a seguir pasándolas para abajo."

DEMO_TIT[7]="cp pierde la ACL, cp -a no"
DEMO_CMD[7]='cp informe.txt d7.txt; setfacl -m u:nobody:r d7.txt
cp d7.txt copia-cp.txt
cp -a d7.txt copia-a.txt
ls -l d7.txt copia-cp.txt copia-a.txt'
DEMO_TXT[7]="La copia con cp no tiene el +: es un archivo nuevo, y cp sin opciones no copia la ACL.
Con cp -a (o -p) se conservó. Lo mismo en un respaldo con tar: hace falta --acls."

DEMO_TIT[8]="respaldar y restaurar las ACL"
DEMO_CMD[8]='mkdir r; touch r/a; setfacl -m u:nobody:rw r/a
getfacl -R r > acl.txt; cat acl.txt
setfacl -b r/a; ls -l r/a
setfacl --restore=acl.txt; ls -l r/a'
DEMO_TXT[8]="getfacl -R guardó todas las ACL del árbol como texto (el mismo formato que muestra).
Después de borrarla con -b, setfacl --restore la volvió a poner. Se restaura parado en
el mismo lugar, porque las rutas del respaldo son relativas."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=uso
PASO_TXT[1]="Mirá la ACL de informe.txt con getfacl (todavía no tiene entradas extra)."
PASO_USO[1]='getfacl'
PASO_AYUDA[1]="getfacl ARCHIVO."
PASO_AYUDA2[1]="getfacl muestra la ACL completa: arriba el nombre, el dueño y el grupo, y abajo
una línea por entrada. Sin entradas extra, solo aparecen las tres clásicas: user::,
group:: y other::."
PASO_SOL[1]='getfacl informe.txt'
PASO_OK[1]="Ahí están los permisos de siempre, escritos como ACL: user::rw-, group::r--, other::---
(640).
Sin entradas extra no hay mask:: ni + en ls -l: es un archivo común.
Todo archivo 'tiene' ACL en este sentido; lo que cambia es si tiene entradas EXTRA."

PASO_TXT[2]="Dale al usuario nobody permiso de LECTURA sobre informe.txt, sin cambiar el dueño, el
grupo ni los permisos de siempre."
PASO_AYUDA[2]="setfacl -m con una entrada de usuario: u:NOMBRE:PERMISOS."
PASO_AYUDA2[2]="Con rwx solos no se puede: nobody no es el dueño ni está en el grupo, y darle a
'otros' sería darle a todos. Una entrada de ACL para ese usuario resuelve: -m agrega o
modifica entradas. La forma:  setfacl -m u:___:___ informe.txt"
PASO_SOL[2]='setfacl -m u:nobody:r informe.txt'
PASO_OK[2]="getfacl informe.txt muestra ahora user:nobody:r-- y una mask::r--.
nobody puede leer el archivo aunque no sea el dueño ni esté en el grupo, y 'otros'
sigue sin poder nada.
setfacl recalculó la máscara para que la entrada nueva entre (la parte 3 explica por
qué existe)."
verificar_2() {
    if getfacl -p informe.txt 2>/dev/null | grep -qx 'user:nobody:r--'; then pass "informe.txt tiene la entrada user:nobody:r--"
    else fail "informe.txt tiene la entrada user:nobody:r--" "una entrada de ACL para nobody, solo lectura" "$(getfacl -p --omit-header informe.txt 2>/dev/null | grep '^user:nobody' || echo 'ninguna')"; fi
}

PASO_TIPO[3]=respuesta
PASO_TXT[3]="Mirá ls -l informe.txt. ¿Qué carácter apareció al final de los permisos?"
PASO_RESP[3]='+|un +|mas|más|el +'
PASO_AYUDA[3]="Compará con ls -l de un archivo sin ACL."
PASO_AYUDA2[3]="ls -l no tiene lugar para mostrar todas las entradas de una ACL, así que solo avisa
que existen, con un carácter pegado a los permisos. Para verlas, getfacl."
PASO_SOL[3]='echo +'
PASO_OK[3]="Un +: 'este archivo tiene ACL extendida, mirala con getfacl'.
Y fijate algo más: la columna del grupo en ls -l ahora muestra la MÁSCARA, no group::.
Acá coinciden (r--), pero no siempre: es el tema de la parte 3."

PASO_TXT[4]="Dale al GRUPO users permiso de lectura y escritura sobre informe.txt, sin cambiar el
grupo del archivo."
PASO_AYUDA[4]="Igual que el paso 2, con una entrada de grupo: g:NOMBRE:PERMISOS."
PASO_AYUDA2[4]="El grupo del archivo sigue siendo el tuyo; users se suma como un SEGUNDO grupo con
sus propios permisos. -m agrega la entrada sin tocar la de nobody. La forma:
setfacl -m g:___:___ informe.txt"
PASO_SOL[4]='setfacl -m g:users:rw informe.txt'
PASO_OK[4]="Ahora informe.txt tiene group:users:rw-, además de nobody. La máscara subió a rw- para
que la nueva entrada entre.
Con chgrp users, el archivo habría dejado de ser de tu grupo; con la ACL, tiene dos
grupos a la vez.
Es lo que resuelve 'dos equipos en el mismo archivo' sin inventar un grupo nuevo."
verificar_4() {
    if getfacl -p informe.txt 2>/dev/null | grep -q '^group:users:rw-'; then pass "informe.txt tiene la entrada group:users:rw-"
    else fail "informe.txt tiene la entrada group:users:rw-" "una entrada para el grupo users con rw" "$(getfacl -p --omit-header informe.txt 2>/dev/null | grep '^group:users' || echo 'ninguna')"; fi
    check_eq "el grupo del archivo no cambió" "$(id -gn)" "$(stat -c %G informe.txt 2>/dev/null)"
}

PASO_TIPO[5]=respuesta
PASO_TXT[5]="El error típico. Corré  chmod g-w informe.txt  y mirá getfacl. ¿Qué permisos
EFECTIVOS tiene ahora el grupo users? (en letras, como rw-)"
PASO_RESP[5]='r--|r'
PASO_AYUDA[5]="Buscá la línea de group:users en getfacl: al lado aparece #effective."
PASO_AYUDA2[5]="Con ACL, la columna del grupo que toca chmod no es group:: sino la MÁSCARA. chmod
g-w bajó la máscara a r--, y la máscara es el tope de las entradas del medio:
group:users sigue escrita con rw-, pero vale lo recortado."
PASO_SOL[5]="chmod g-w informe.txt; getfacl -p informe.txt 2>/dev/null | grep '^group:users' | grep -o 'effective:...' | cut -d: -f2"
PASO_OK[5]="r--: la entrada sigue diciendo rw-, pero la máscara la recorta (#effective:r--).
chmod g-w no le sacó la w a 'el grupo': bajó la máscara, y con ella a todas las entradas
del medio (users, nobody, y el grupo del archivo).
Es el 'le di permiso con setfacl y no funciona' de siempre: mirá la máscara."

PASO_TXT[6]="Arreglalo: subí la máscara de informe.txt para que users vuelva a poder escribir (sin
tocar las entradas)."
PASO_AYUDA[6]="La máscara también es una entrada: m::PERMISOS."
PASO_AYUDA2[6]="La entrada de users sigue siendo rw-; lo que la recorta es la máscara. setfacl
-m m::rw la sube a rw-, y entonces lo efectivo de users vuelve a ser rw-. (Con chmod g+w
también la subías: con ACL, chmod g es la máscara.)"
PASO_SOL[6]='setfacl -m m::rw informe.txt'
PASO_OK[6]="mask::rw- de nuevo, y group:users ya no tiene #effective recortado: puede escribir.
chmod g+w informe.txt hacía lo mismo, porque con ACL la columna del grupo de chmod es la
máscara.
Regla: si una entrada de la ACL 'no funciona', lo primero es mirar la máscara."
verificar_6() {
    if getfacl -p informe.txt 2>/dev/null | grep -qx 'mask::rw-'; then pass "la máscara de informe.txt es rw-"
    else fail "la máscara de informe.txt es rw-" "mask::rw-" "$(getfacl -p informe.txt 2>/dev/null | grep '^mask::' || echo 'ninguna')"; fi
}

PASO_TXT[7]="Sacale a nobody el acceso a informe.txt (solo esa entrada: la de users se queda)."
PASO_AYUDA[7]="-x saca una entrada. Se escribe sin los permisos."
PASO_AYUDA2[7]="-m es agregar o cambiar; -x es sacar UNA entrada, nombrando a quién: u:nobody (sin
:r al final, porque no importa qué permisos tenía). -b borraría todas, incluida la de
users."
PASO_SOL[7]='setfacl -x u:nobody informe.txt'
PASO_OK[7]="La entrada de nobody desapareció y la de users quedó.
Con setfacl -x u:nobody:r daba error: -x va sin los permisos.
Si quisieras dejar el archivo sin ninguna ACL: setfacl -b (el paso final)."
verificar_7() {
    local acl; acl=$(getfacl -p --omit-header informe.txt 2>/dev/null)
    if grep -q '^user:nobody' <<< "$acl"; then fail "no queda la entrada de nobody" "sin user:nobody" "sigue estando"; else pass "no queda la entrada de nobody"; fi
    if grep -q '^group:users:' <<< "$acl"; then pass "la entrada de users sigue"; else fail "la entrada de users sigue" "group:users" "se borró"; fi
}

PASO_TXT[8]="Hacé que compartida/ sea de users también: que los de users puedan entrar y escribir
en ella HOY, y que todo lo que se cree adentro de ahora en más les dé rwx (ACL por
defecto)."
PASO_AYUDA[8]="Dos setfacl: uno con -d (la que heredan los nuevos) y otro sin -d (la de la
carpeta misma). Con g:users:rwx en los dos."
PASO_AYUDA2[8]="La ACL por defecto (-d) no se aplica a la carpeta: es la plantilla para lo que se
cree adentro. Para que users pueda entrar ya mismo, la carpeta necesita su propia
entrada. Son dos comandos, o uno solo con las dos entradas:
setfacl -m g:users:rwx,d:g:users:rwx compartida"
PASO_SOL[8]='setfacl -m g:users:rwx compartida
setfacl -d -m g:users:rwx compartida'
PASO_OK[8]="compartida/ tiene group:users:rwx (para usarla hoy) y default:group:users:rwx (para lo
que se cree mañana).
Con solo -d, users no podía ni entrar: la por defecto no se aplica a la carpeta misma.
Es la versión con ACL del setgid de la lección anterior: el setgid hereda el grupo; la
ACL por defecto hereda permisos para quien digas."
verificar_8() {
    local acl; acl=$(getfacl -p --omit-header compartida 2>/dev/null)
    if grep -q '^group:users:rwx' <<< "$acl"; then pass "compartida/ tiene group:users:rwx"; else fail "compartida/ tiene group:users:rwx" "la entrada para la carpeta misma" "no está"; fi
    if grep -q '^default:group:users:rwx' <<< "$acl"; then pass "compartida/ tiene la ACL por defecto para users"; else fail "compartida/ tiene la ACL por defecto para users" "default:group:users:rwx" "no está"; fi
}

PASO_TXT[9]="Creá compartida/nuevo.txt y comprobá con getfacl que heredó la entrada de users."
PASO_AYUDA[9]="touch, y después getfacl del archivo nuevo."
PASO_AYUDA2[9]="Lo que se crea adentro de una carpeta con ACL por defecto nace con esas entradas.
Fijate el #effective: touch pidió 666 (sin x), así que la máscara del archivo nuevo
recorta la x de users."
PASO_SOL[9]='touch compartida/nuevo.txt'
PASO_OK[9]="nuevo.txt nació con group:users:rwx, recortada a rw- por su máscara (#effective:rw-):
touch no pidió x, y está bien que un archivo de texto no la tenga.
Una carpeta creada adentro tendría rwx efectivo y, además, las entradas default, para
seguir pasándolas.
Ojo: lo que ya estaba en la carpeta antes del -d no cambió (para eso, setfacl -R -m)."
verificar_9() {
    check_existe "existe compartida/nuevo.txt" compartida/nuevo.txt f
    if getfacl -p compartida/nuevo.txt 2>/dev/null | grep -q '^group:users:'; then pass "nuevo.txt heredó la entrada de users"
    else fail "nuevo.txt heredó la entrada de users" "group:users en su ACL" "no la tiene (¿la ACL por defecto está?)"; fi
}

PASO_TIPO[10]=respuesta
PASO_TXT[10]="Copiá informe.txt a copia.txt con cp, sin opciones. ¿La copia tiene ACL (el + en ls -l)?
(si o no)"
PASO_RESP[10]='no'
PASO_AYUDA[10]="Corrélo y compará ls -l de los dos."
PASO_AYUDA2[10]="La ACL vive en el inodo del archivo. cp crea un inodo NUEVO y, sin opciones, copia
el contenido y poco más: los permisos pasados por la umask, y nada de ACL."
PASO_SOL[10]='cp informe.txt copia.txt; ls -l copia.txt | grep -q "^.\{10\}+" && echo si || echo no'
PASO_OK[10]="No: copia.txt no tiene el +. cp sin opciones no copia la ACL.
Con cp -a (o -p) se conservaba. Y en un respaldo con tar, hace falta --acls al crear y
al extraer.
mv, en cambio, la conserva: mover no crea un archivo nuevo."

PASO_TXT[11]="Respaldá las ACL de compartida/ (con todo lo de adentro) en acl-respaldo.txt, con
getfacl."
PASO_AYUDA[11]="getfacl recursivo, y la salida a un archivo con >."
PASO_AYUDA2[11]="getfacl -R recorre la carpeta y escribe la ACL de cada cosa, en el mismo formato
que ves en pantalla (con # file: arriba de cada una). Ese texto es el respaldo, y se
restaura con setfacl --restore=archivo, parado en el mismo lugar."
PASO_SOL[11]='getfacl -R compartida > acl-respaldo.txt'
PASO_OK[11]="acl-respaldo.txt tiene las ACL de compartida/ y de nuevo.txt, como texto.
Si alguien las rompe (un setfacl -b por error, una copia mal hecha), las devolvés con
setfacl --restore=acl-respaldo.txt , parado acá.
Es un respaldo chico y rápido: no copia los datos, solo los permisos."
verificar_11() {
    [ -f acl-respaldo.txt ] || { fail "existe acl-respaldo.txt" "un archivo" "no existe"; return; }
    if grep -q '^# file: compartida$' acl-respaldo.txt && grep -q '^# file: compartida/nuevo.txt$' acl-respaldo.txt; then pass "acl-respaldo.txt tiene las ACL de compartida/ y de lo de adentro"
    else fail "acl-respaldo.txt tiene las ACL de compartida/ y de lo de adentro" "las líneas # file: de cada uno" "falta alguna (¿fue recursivo?)"; fi
}

PASO_TXT[12]="Para terminar: dejá informe.txt sin NINGUNA ACL, como al principio."
PASO_AYUDA[12]="Hay una opción de setfacl que borra toda la ACL de una vez."
PASO_AYUDA2[12]="-x saca una entrada; -b (de 'base') saca todas las extra y deja solo los tres
permisos clásicos. Después, ls -l ya no muestra el +."
PASO_SOL[12]='setfacl -b informe.txt'
PASO_OK[12]="informe.txt volvió a ser un archivo común: sin +, con solo user::, group:: y other::.
Fijate en ls -l que el grupo quedó con los permisos que tenía la máscara: al borrar la
ACL, la máscara pasa a ser el group:: clásico.
Antes de un -b en algo importante: getfacl > respaldo, por las dudas."
verificar_12() {
    if getfacl -p --omit-header informe.txt 2>/dev/null | grep -qE '^(user|group):[^:]|^mask::'; then fail "informe.txt no tiene ACL extendida" "solo user::, group::, other::" "todavía tiene entradas extra"
    else pass "informe.txt no tiene ACL extendida"; fi
}

cierre() {
    cat <<'EOF'
  1. ¿Qué problema resuelven las ACL que los rwx no resuelven?
  2. ¿Qué es la máscara? ¿Por qué después de un chmod g-w una entrada de ACL "deja de
     funcionar"?
  3. ¿Qué diferencia hay entre una ACL común y una por defecto en una carpeta? ¿Por qué
     hacen falta las dos?
  4. ¿Qué pasa con la ACL al copiar con cp, con cp -a y al mover con mv?
  5. ¿Cómo respaldás y restaurás solo las ACL de un árbol?
EOF
}
