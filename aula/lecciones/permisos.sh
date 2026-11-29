# Lección del Aula · permisos: rwx, chmod octal y simbólico (desbloquea "permisos")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
LECCION_ID=permisos
LECCION_VERSION=2
LECCION_TITULO="Permisos: rwx, chmod octal y simbólico"
LECCION_ATOMO=permisos
LECCION_MINUTOS=50
LECCION_COMANDOS="chmod stat ls"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: dueño, grupo, otros, y UNA sola clase decide"
teoria_1() {
    cat <<'EOF'
Cada archivo y cada carpeta tiene, en su inodo (lección de enlaces), tres datos de
seguridad: un DUEÑO (un usuario), un GRUPO, y nueve permisos: tres para cada "clase".

   $ ls -l notas.txt
   -rw-r--r-- 1 alumno alumno 120 nov 27 10:00 notas.txt
   │└┬┘└┬┘└┬┘   └─┬──┘ └─┬──┘
   │ │  │  │      dueño   grupo
   │ │  │  └── o  otros (other): todos los demás
   │ │  └───── g  el grupo del archivo
   │ └──────── u  el dueño (user)
   └────────── el tipo: - archivo · d carpeta · l enlace simbólico

   Cada clase tiene tres letras, siempre en el mismo orden: r w x. Un - en su lugar
   es "ese permiso no está".

¿Cómo decide el sistema si podés hacer algo? Cuando un proceso tuyo quiere abrir un
archivo, el kernel hace esta pregunta, EN ORDEN, y se queda con la PRIMERA que
responde sí:

   1. ¿sos el dueño?               → valen SOLO los permisos del dueño
   2. ¿estás en el grupo?          → valen SOLO los del grupo
   3. si no                        → valen los de otros

   No se suman. Si sos el dueño, los permisos del grupo y de otros no te importan,
   aunque sean más generosos. Un archivo tuyo con ---rwxrwx: todo el mundo lo puede
   leer… menos vos (demo 2). Raro, pero es la regla.

   (root es la excepción: el kernel no le revisa r ni w. Por eso los permisos
   protegen a los usuarios entre sí, no del administrador.)

Para ver los permisos:

   ls -l archivo           la forma de siempre
   ls -ld carpeta          los de la carpeta misma (sin -d, ls muestra su contenido)
   stat -c '%A %a %U %G %n' archivo
                           letras, número, dueño, grupo y nombre

Quién cambia los permisos: el DUEÑO del archivo (o root), con chmod. No hace falta
tener permiso de escritura: alcanza con ser el dueño.

Demos 1 y 2: la anatomía de ls -l, y la regla de "una sola clase".
EOF
}

TEORIA_TIT[2]="r, w y x no significan lo mismo en un archivo y en una carpeta"
teoria_2() {
    cat <<'EOF'
En un ARCHIVO es lo intuitivo:

   r   leer el contenido                   cat, less, cp (para copiarlo)
   w   cambiar el contenido                editar, >, >>
   x   ejecutarlo como programa            ./script.sh

En una CARPETA, acordate de la lección de crear y copiar: una carpeta es una LISTA de
nombres. Los permisos son sobre esa lista:

   r   LEER la lista: ver qué nombres hay              ls
   w   CAMBIAR la lista: crear, borrar, renombrar      touch, rm, mv adentro
   x   ATRAVESAR: entrar y usar lo que hay adentro     cd, y abrir cualquier
                                                       archivo de adentro

   Las combinaciones que sorprenden:

   r sin x    ves los nombres, pero nada más: ls -l muestra ?????, y no podés
              leer ni entrar (demo 3)
   x sin r    no podés listar, pero si sabés el nombre exacto, podés abrir el
              archivo (como una puerta sin ventana)
   w sin x    no sirve para nada: para tocar la lista hay que poder atravesar

Dos consecuencias que hay que tener presentes:

   1. BORRAR un archivo no depende del archivo: depende de la CARPETA. Borrar es
      sacar un nombre de la lista, y eso es escribir en la carpeta.
         · un archivo 444 (solo lectura) en una carpeta 755 tuya: lo podés borrar
         · tu archivo 666 en una carpeta 555: NO lo podés borrar (demo 4)

   2. Para usar un archivo, hacen falta permisos en él Y x en TODAS las carpetas
      del camino. Si /home/ana es 700, nadie más puede abrir nada de adentro, aunque
      los archivos sean 644.   namei -l /ruta/al/archivo  te muestra el camino entero.

Y una sobre los scripts:

   ./script.sh       el kernel lo ejecuta: necesita x
   bash script.sh    el que corre es bash, que LEE el script: alcanza con r (demo 8)

Demos 3, 4 y 8: la carpeta sin x, el borrado que depende de la carpeta, y el script.
EOF
}

TEORIA_TIT[3]="chmod con números: el octal"
teoria_3() {
    cat <<'EOF'
Cada permiso vale un número, y por clase se SUMAN:

   r = 4      w = 2      x = 1         (una de cada, en ese orden)

   rwx = 4+2+1 = 7     rw- = 4+2 = 6     r-x = 4+1 = 5     r-- = 4     --- = 0

Tres clases, tres dígitos: dueño, grupo, otros.

   chmod 640 informe.txt      →   rw-  r--  ---
                                   6    4    0

Leer un permiso es la misma cuenta al revés, de a tres letras:

   -rwxr-x---      rwx = 7 · r-x = 5 · --- = 0      →   750

Los que vas a ver todo el tiempo:

   644   rw-r--r--    archivos comunes: vos escribís, todos leen
   600   rw-------    privados: claves, configuraciones con contraseñas (~/.ssh)
   755   rwxr-xr-x    carpetas y programas: todos entran o ejecutan, vos modificás
   700   rwx------    carpetas privadas (tu home suele ser así, o 750)
   750   rwxr-x---    carpeta para vos y tu grupo
   640   rw-r-----    archivo para vos y tu grupo
   666 / 777          todo para todos: casi nunca es buena idea

   El octal pone LOS TRES de una vez: lo que no nombrás queda en 0. Es la forma
   rápida y exacta cuando sabés el resultado que querés.

   stat -c %a archivo   te da el número directamente.

   ¿Y un cuarto dígito adelante, como 2775 o 1777? Es el de los bits especiales:
   la lección siguiente.

Demo 5: el mismo resultado con números y con letras.
EOF
}

TEORIA_TIT[4]="chmod con letras: el modo simbólico"
teoria_4() {
    cat <<'EOF'
El modo simbólico CAMBIA lo que le decís y deja el resto como estaba. Se arma con:

   QUIÉN          u (dueño) · g (grupo) · o (otros) · a (todos: u, g y o)
   QUÉ HACER      +  agregar      -  sacar      =  dejar EXACTAMENTE esto
   QUÉ PERMISO    r  w  x  (y X, abajo)

   chmod u+x script.sh          al dueño, agregale x (lo demás, igual)
   chmod go-w informe.txt       al grupo y a otros, sacales w
   chmod o= privado.txt         otros: nada (= sin letras borra todo)
   chmod a+r leeme.txt          todos pueden leer
   chmod u=rw,g=r,o= f          varias partes, separadas por COMA (sin espacios)

Octal o letras:
   · octal cuando sabés el resultado completo:     chmod 640 f
   · letras cuando querés cambiar UNA cosa sin pensar en el resto:  chmod g+w f
     (con octal tendrías que saber cómo estaba todo antes)

Recursivo: -R aplica a la carpeta y a todo lo que tiene adentro.

   chmod -R g+w proyecto/

   El problema: archivos y carpetas quieren permisos distintos (las carpetas
   necesitan x para entrar; los archivos de texto no deberían tener x). La X
   MAYÚSCULA resuelve eso:

   X   da x SOLO a las carpetas (y a los archivos que ya tenían x para alguien)

   chmod -R u=rwX,go=rX web/     →   carpetas 755, archivos 644, en un solo comando

⚠ La trampa de -R con carpetas:   chmod -R a-x carpeta/
   chmod le saca la x a carpeta/ ANTES de entrar a ella, y después no puede entrar
   ("Permiso denegado"): se cortó a sí mismo (demo 7). Por eso X existe: no le saca
   la x a lo que la necesita.

Copiar los permisos de otro archivo:  chmod --reference=modelo.txt nuevo.txt

Demos 5, 6 y 7: octal contra letras, la X mayúscula, y el -R que se corta.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ chmod 777 archivo   "para que funcione"
    Funciona porque le das todo a todos, incluido escribir. Casi siempre alcanza
    con 755 (programas y carpetas) o 644 (archivos).

  ✘ ls -l carpeta   para ver los permisos de la carpeta
    Muestra los de lo que tiene adentro.   → ls -ld carpeta

  ✘ "tengo r en el archivo y no lo puedo leer"
    Falta x en alguna carpeta del camino.   → namei -l /ruta/completa

  ✘ "el archivo es de solo lectura y lo borraron igual"
    Borrar depende de w en la CARPETA, no en el archivo. (La lección siguiente
    muestra cómo protegerlo: el sticky bit.)

  ✘ ./script.sh   y "Permission denied"
    Le falta x.   → chmod u+x script.sh   (o bash script.sh, que solo necesita r)

  ✘ chmod -R 644 proyecto/   y no podés entrar a ninguna carpeta
    Las carpetas perdieron la x.   → chmod -R u=rwX,go=rX proyecto/

  ✘ chmod u=rw, g=r f   (con espacio después de la coma)
    Son dos argumentos: chmod toma "g=r" como nombre de archivo.   → sin espacios

  ✘ creer que el permiso del grupo te sirve si sos el dueño
    Si sos el dueño, valen SOLO los del dueño.

Machete:

  ls -l f · ls -ld d · stat -c '%A %a' f     ver permisos
  r=4 w=2 x=1                                 sumar por clase: u g o
  644 600 755 700 750 640                     los de todos los días
  chmod 640 f                                 octal: el resultado completo
  chmod u+x f · go-w · o= · a+r               simbólico: cambiar una parte
  chmod u=rw,g=r,o= f                         varias partes, con coma
  chmod -R u=rwX,go=rX d/                     carpetas 755, archivos 644
  chmod --reference=modelo f                  copiar permisos
  namei -l /ruta                              los permisos de todo el camino

Dónde leerlo:

  man chmod   →  /SYMBOLIC   (en la versión GNU: man gnuchmod, más completa)
  info coreutils 'Mode Structure'   ·   info coreutils 'Symbolic Modes'
  man namei   →  /-l

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    printf 'ideas para el proyecto\n' > notas.txt; chmod 644 notas.txt
    mkdir -p privado compartida bloqueada solo-lectura
    printf 'clave=secreta\n' > privado/clave.txt; chmod 664 privado/clave.txt
    printf '#!/bin/bash\necho "el script corrió"\n' > script.sh; chmod 644 script.sh
    printf 'informe del equipo\n' > compartida/informe.txt; chmod 644 compartida/informe.txt
    printf 'dato importante\n' > bloqueada/dato.txt; chmod 644 bloqueada/dato.txt; chmod 755 bloqueada
    printf 'no me borres\n' > solo-lectura/archivo.txt; chmod 644 solo-lectura/archivo.txt; chmod 755 solo-lectura
    mkdir -p web/css web/img/fondos
    printf '<h1>hola</h1>\n' > web/index.html; chmod 600 web/index.html
    printf 'body{}\n' > web/css/estilo.css; chmod 666 web/css/estilo.css
    printf 'png\n' > web/img/logo.png; chmod 640 web/img/logo.png
    printf 'jpg\n' > web/img/fondos/mar.jpg; chmod 600 web/img/fondos/mar.jpg
    chmod 700 web/css; chmod 777 web/img; chmod 700 web/img/fondos; chmod 750 web
}

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="la anatomía de ls -l y stat"
DEMO_CMD[1]='ls -l notas.txt script.sh
ls -ld privado
ls -l privado
stat -c "%A %a %U %G %n" notas.txt privado'
DEMO_TXT[1]="El primer carácter es el tipo (- archivo, d carpeta) y después tres grupos de rwx:
dueño, grupo, otros. Fijate la diferencia entre ls -ld privado (los permisos de la
carpeta) y ls -l privado (los de lo que tiene adentro). stat te da letras, número,
dueño y grupo juntos."

DEMO_TIT[2]="por dentro: si sos el dueño, solo cuenta el dueño"
DEMO_CMD[2]='echo "secreto" > raro.txt
chmod 077 raro.txt
ls -l raro.txt
cat raro.txt
chmod 600 raro.txt; cat raro.txt'
DEMO_TXT[2]="Con 077, el grupo y otros tienen rwx, y el dueño nada. Vos sos el dueño: el kernel
mira SOLO los permisos del dueño y te niega la lectura, aunque 'todo el mundo' pueda
leerlo. No se suman: gana la primera clase que te corresponde."

DEMO_TIT[3]="por dentro: una carpeta sin x, y una sin r"
DEMO_CMD[3]='chmod u=rw bloqueada
ls bloqueada
ls -l bloqueada
cat bloqueada/dato.txt
chmod u=wx bloqueada
ls bloqueada
cat bloqueada/dato.txt
chmod 755 bloqueada'
DEMO_TXT[3]="Con r pero sin x: ls muestra el NOMBRE (leyó la lista), pero ls -l muestra ????? y
cat falla: sin x no se puede atravesar la carpeta para llegar al archivo. Con x pero
sin r: ls falla (no puede leer la lista), pero cat del nombre exacto funciona. La
puerta sin ventana."

DEMO_TIT[4]="por dentro: borrar depende de la carpeta"
DEMO_CMD[4]='chmod 444 solo-lectura/archivo.txt
ls -l solo-lectura/archivo.txt
rm -f solo-lectura/archivo.txt && echo "borrado, aunque era de solo lectura"
touch solo-lectura/nuevo.txt
chmod 555 solo-lectura
rm -f solo-lectura/nuevo.txt
chmod 755 solo-lectura'
DEMO_TXT[4]="El archivo era 444, pero la carpeta era 755: borrarlo es sacar un nombre de la
lista, y para eso alcanza con w en la carpeta. Al revés, con la carpeta en 555 (sin w),
nuevo.txt no se pudo borrar aunque era tuyo y escribible."

DEMO_TIT[5]="octal y letras: el mismo resultado"
DEMO_CMD[5]='cp notas.txt a.txt; cp notas.txt b.txt
chmod 640 a.txt
chmod u=rw,g=r,o= b.txt
stat -c "%A %a %n" a.txt b.txt
chmod g+w a.txt
stat -c "%A %a %n" a.txt'
DEMO_TXT[5]="640 y u=rw,g=r,o= dan exactamente lo mismo: rw-r-----. Después, g+w cambió SOLO
el grupo (640 → 660) sin tocar lo demás. El octal pone todo de una; las letras cambian
una parte."

DEMO_TIT[6]="la X mayúscula: x solo para las carpetas"
DEMO_CMD[6]='find web -exec stat -c "%a %n" {} +
chmod -R u=rwX,go=rX web
find web -exec stat -c "%a %n" {} +'
DEMO_TXT[6]="Antes: un desorden (600, 666, 700, 777…). Después de un solo chmod -R: todas las
carpetas 755 y todos los archivos 644. La X dio x a las carpetas (para entrar) y no a
los archivos, que no la tenían."

DEMO_TIT[7]="por dentro: chmod -R a-x se corta a sí mismo"
DEMO_CMD[7]='mkdir -p arbol/sub; touch arbol/sub/f.txt
chmod -R a-x arbol
ls -ld arbol arbol/sub
chmod -R u+rwX arbol; ls -ld arbol arbol/sub'
DEMO_TXT[7]="chmod le sacó la x a arbol ANTES de entrar, y después no pudo entrar a arbol/sub:
'Permiso denegado'. Quedó a medias: arbol sin x, arbol/sub sin tocar. Con u+rwX se
arregla, porque X devuelve la x a las carpetas."

DEMO_TIT[8]="ejecutar un script: ./ necesita x, bash solo r"
DEMO_CMD[8]='ls -l script.sh
./script.sh
bash script.sh
chmod u+x script.sh; ./script.sh'
DEMO_TXT[8]="Sin x, ./script.sh da 'Permission denied': el kernel se niega a ejecutarlo. Con
bash script.sh funciona igual: el programa que corre es bash, y bash solo LEE el
script (r). Con u+x, ./ funciona."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=respuesta
PASO_TXT[1]="¿Qué permisos tiene notas.txt, en número octal? (tres dígitos)"
PASO_RESP[1]='@stat -c %a notas.txt'
PASO_AYUDA[1]="ls -l te los muestra en letras, y stat tiene un formato que te da el número
directamente."
PASO_AYUDA2[1]="En ls -l, después del tipo vienen tres grupos de tres letras: dueño, grupo y
otros. Cada grupo se convierte en un dígito sumando r=4, w=2, x=1. O pedíselo a stat
con el formato %a:  stat -c %a notas.txt"
PASO_SOL[1]='stat -c %a notas.txt'
PASO_OK[1]="644: rw- (6) para vos, r-- (4) para el grupo, r-- (4) para otros. El permiso típico
de un archivo común: vos escribís, todos leen.
stat -c %a da el número; %A da las letras, como ls -l.
Fijate que tu umask hace que los archivos nuevos nazcan con 664 o 644 según el
sistema: es la lección siguiente."

PASO_TXT[2]="privado/clave.txt tiene una contraseña. Dejalo para que SOLO vos lo puedas leer y
escribir: el grupo y otros, nada."
PASO_AYUDA[2]="Con octal: el dígito del dueño es rw (4+2) y los otros dos, 0."
PASO_AYUDA2[2]="Pensá cada clase por separado. Dueño: leer y escribir, sin ejecutar = 4+2 = 6.
Grupo: nada = 0. Otros: nada = 0. El octal pone las tres de una vez:
chmod ___ privado/clave.txt"
PASO_SOL[2]='chmod 600 privado/clave.txt'
PASO_OK[2]="600: rw------- . Es el permiso de las claves privadas: ssh se NIEGA a usar una clave
privada si otros la pueden leer.
Con chmod go= privado/clave.txt (letras) llegabas a lo mismo: dejarle 'nada' al grupo y
a otros, sin tocar al dueño.
Ojo: la carpeta privado/ sigue siendo listable por otros. Para esconder también los
nombres, habría que cerrar la carpeta."
verificar_2() { check_eq "privado/clave.txt tiene 600" 600 "$(stat -c %a privado/clave.txt 2>/dev/null)"; }

PASO_TXT[3]="Hacé que script.sh se pueda ejecutar, pero solo para VOS (el grupo y otros, como
están). Comprobalo con ./script.sh"
PASO_AYUDA[3]="Modo simbólico: a quién (u), agregar (+), qué (x)."
PASO_AYUDA2[3]="Si usás octal tenés que saber cómo estaba todo (644) y calcular el resultado
(744). Con letras le decís solo el cambio: al dueño (u) agregale (+) ejecutar (x). Lo
demás queda igual. La forma:  chmod ___ script.sh"
PASO_SOL[3]='chmod u+x script.sh'
PASO_OK[3]="744: rwxr--r--. u+x agregó la x del dueño y no tocó el grupo ni otros.
Ese es el valor del modo simbólico: cambiás una cosa sin pensar en el resto.
chmod +x (sin u) le da x a TODOS, respetando la umask: para un script personal, mejor
u+x."
verificar_3() { check_eq "script.sh tiene 744 (x solo para el dueño)" 744 "$(stat -c %a script.sh 2>/dev/null)"; }

PASO_TIPO[4]=respuesta
PASO_TXT[4]="Leé este permiso:  -rwxr-x---   ¿Qué número octal es?"
PASO_RESP[4]='750'
PASO_AYUDA[4]="De a tres letras, después del primer carácter: rwx, r-x, ---. Sumá r=4, w=2,
x=1 en cada grupo."
PASO_AYUDA2[4]="El primer carácter (-) es el tipo: no entra en la cuenta. Después: rwx = 4+2+1,
r-x = 4+0+1, --- = 0. Escribí los tres dígitos en orden: dueño, grupo, otros."
PASO_SOL[4]='echo 750'
PASO_OK[4]="750: rwx (7) para el dueño, r-x (5) para el grupo, --- (0) para otros.
En una carpeta, 750 es 'yo hago todo, mi grupo entra y lista, el resto no ve nada'.
Leerlo rápido es práctica: de a tres, sumando 4, 2 y 1."

PASO_TXT[5]="A compartida/informe.txt: que el GRUPO pueda escribir y que OTROS no puedan nada,
sin tocar los permisos del dueño. Usá el modo simbólico."
PASO_AYUDA[5]="Dos cambios en un solo chmod, separados por coma: uno para g y otro para o."
PASO_AYUDA2[5]="Al grupo hay que agregarle w (g+w). A otros hay que dejarlos exactamente en nada:
con = sin letras (o=), se borra lo que tuvieran. Las dos partes van juntas, con una coma
y SIN espacios:  chmod ___,___ compartida/informe.txt"
PASO_SOL[5]='chmod g+w,o= compartida/informe.txt'
PASO_OK[5]="660: rw-rw----. g+w sumó la escritura del grupo y o= le sacó todo a otros, en un
comando.
Con un espacio después de la coma, chmod habría tomado la segunda parte como un nombre
de archivo.
Es el permiso típico de un archivo de trabajo en equipo: lo leen y escriben vos y tu
grupo, nadie más."
verificar_5() { check_eq "compartida/informe.txt tiene 660" 660 "$(stat -c %a compartida/informe.txt 2>/dev/null)"; }

PASO_TIPO[6]=respuesta
PASO_TXT[6]="El error típico: una carpeta sin x. Corré:
    chmod 644 bloqueada
    cat bloqueada/dato.txt
¿Pudiste leer el archivo? (si o no)"
PASO_RESP[6]='no'
PASO_AYUDA[6]="Corrélo y fijate el mensaje. El archivo es 644: ¿qué le falta a la carpeta?"
PASO_AYUDA2[6]="Para abrir bloqueada/dato.txt hay que ATRAVESAR la carpeta bloqueada, y en una
carpeta atravesar es la x. 644 es rw-: el dueño puede leer la lista y cambiarla, pero
no entrar. No importa que el archivo de adentro tenga r."
PASO_SOL[6]='chmod 644 bloqueada; cat bloqueada/dato.txt > /dev/null 2>&1 && echo si || echo no'
PASO_OK[6]="No: 'Permission denied'. dato.txt es 644, pero para llegar a él hay que atravesar
bloqueada, y 644 en una carpeta no tiene x.
Es el error clásico de chmod -R 644 sobre un proyecto: todas las carpetas quedan sin
x y nada se puede abrir.
Para un archivo que 'tiene permisos pero no se puede leer', mirá todo el camino:
namei -l bloqueada/dato.txt"

PASO_TXT[7]="Arreglá bloqueada: que VOS puedas entrar, listar y crear cosas, y que nadie más
pueda ni listar ni entrar."
PASO_AYUDA[7]="Para vos: rwx. Para el grupo y otros: nada."
PASO_AYUDA2[7]="En una carpeta, r es listar, w es crear o borrar adentro y x es entrar. Vos
necesitás las tres (7). El grupo y otros, ninguna (0 y 0): sin r no ven los nombres y
sin x no pueden entrar."
PASO_SOL[7]='chmod 700 bloqueada'
PASO_OK[7]="700: rwx------. Ahora entrás y leés dato.txt, y nadie más ve ni los nombres.
Es el permiso típico de una carpeta privada. Muchas distribuciones crean el home de
cada usuario con 700 o 750.
Si los archivos de adentro fueran 644, igual quedan protegidos: para llegar a ellos
hay que atravesar la carpeta."
verificar_7() {
    check_eq "bloqueada tiene 700" 700 "$(stat -c %a bloqueada 2>/dev/null)"
    if cat bloqueada/dato.txt >/dev/null 2>&1; then pass "podés leer bloqueada/dato.txt"; else fail "podés leer bloqueada/dato.txt" "que se pueda leer" "no se puede"; fi
}

PASO_TXT[8]="web/ es un desorden de permisos. Dejá TODAS sus carpetas en 755 y TODOS sus
archivos en 644, con UN solo chmod recursivo."
PASO_AYUDA[8]="chmod -R con el modo simbólico, y la X mayúscula, que da x solo a las carpetas."
PASO_AYUDA2[8]="Un octal recursivo (chmod -R 644 o 755) pone lo mismo a archivos y carpetas. Con
letras y X: al dueño rw y X, al grupo y a otros r y X, usando = para que quede
exactamente eso. X se convierte en x solo en las carpetas (y en archivos que ya tenían
x). La forma:  chmod -R u=___,go=___ web"
PASO_SOL[8]='chmod -R u=rwX,go=rX web'
PASO_OK[8]="Carpetas 755 y archivos 644, en un comando. La X dio x a las carpetas (para poder
entrar) y no a los archivos.
Con chmod -R 755 los archivos quedaban ejecutables; con chmod -R 644 las carpetas
quedaban sin x y no se podía entrar a ninguna (paso 6).
Es el chmod que vas a usar para publicar una web o un proyecto."
verificar_8() {
    local malas
    malas=$(find web -type d ! -perm 755 2>/dev/null | wc -l)
    check_eq "todas las carpetas de web/ tienen 755" 0 "$malas"
    malas=$(find web -type f ! -perm 644 2>/dev/null | wc -l)
    check_eq "todos los archivos de web/ tienen 644" 0 "$malas"
}

PASO_TIPO[9]=respuesta
PASO_TXT[9]="Pensalo antes de probarlo: en una carpeta con permisos 555 (sin w), ¿podés BORRAR
un archivo tuyo que tiene permiso de escritura (666)? (si o no)"
PASO_RESP[9]='no'
PASO_AYUDA[9]="Borrar, ¿es cambiar el archivo, o cambiar la lista de la carpeta?"
PASO_AYUDA2[9]="rm no toca el contenido del archivo: saca su nombre de la lista de la carpeta.
Cambiar esa lista es escribir en la carpeta, y eso es la w de la carpeta. Los permisos
del archivo no entran en la cuenta."
PASO_SOL[9]='echo no'
PASO_OK[9]="No: borrar es sacar un nombre de la lista de la carpeta, y eso necesita w en la
CARPETA. Los permisos del archivo no importan (demo 4).
Al revés también vale: un archivo de solo lectura (444) en una carpeta con w se borra
sin problema. rm te pregunta 'remove write-protected file?', pero si decís sí, lo borra.
Para proteger archivos en una carpeta compartida existe el sticky bit: la lección
siguiente."

PASO_TXT[10]="Dejá solo-lectura/ para que se pueda entrar y leer lo de adentro, pero que NADIE
(ni vos) pueda crear ni borrar archivos ahí."
PASO_AYUDA[10]="Para todos: r y x, sin w."
PASO_AYUDA2[10]="r para listar, x para entrar, y ninguna w, que es la que permite crear y borrar
entradas en la lista. Las tres clases iguales: r-x = 4+1 = 5."
PASO_SOL[10]='chmod 555 solo-lectura'
PASO_OK[10]="555: r-xr-xr-x. Se puede entrar y leer, y nadie crea ni borra nada adentro (salvo
root).
Ojo: el archivo de adentro sigue siendo 644, así que su CONTENIDO lo podés cambiar
(echo >> archivo.txt funciona). Lo que no podés es crear, borrar o renombrar.
Proteger la carpeta y proteger el archivo son dos cosas distintas."
verificar_10() {
    check_eq "solo-lectura tiene 555" 555 "$(stat -c %a solo-lectura 2>/dev/null)"
    check_existe "solo-lectura/archivo.txt sigue ahí" solo-lectura/archivo.txt f
}

PASO_TIPO[11]=respuesta
PASO_TXT[11]="Sacale la x a script.sh (chmod u-x script.sh) y probá  bash script.sh . ¿Funciona?
(si o no)"
PASO_RESP[11]='si|sí'
PASO_AYUDA[11]="Corrélo. ¿Quién ejecuta el script en ese caso: el kernel, o bash?"
PASO_AYUDA2[11]="Con ./script.sh el kernel tiene que ejecutar el archivo, y para eso pide x. Con
bash script.sh, el programa que se ejecuta es bash (que sí tiene x), y bash abre el
script para LEERLO, línea por línea. Para leer alcanza con r."
PASO_SOL[11]='chmod u-x script.sh; bash script.sh > /dev/null && echo si || echo no'
PASO_OK[11]="Sí: bash script.sh funciona con solo r, porque el que se ejecuta es bash y el
script es un archivo que bash lee.
Por eso sacarle la x a un script no es una protección: cualquiera que lo pueda leer lo
puede correr con bash.
./script.sh, en cambio, necesita x: lo ejecuta el kernel, mirando la línea #! (lección
14)."

cierre() {
    cat <<'EOF'
  1. Si sos el dueño de un archivo ---rwxrwx, ¿lo podés leer? ¿Por qué?
  2. ¿Qué significan r, w y x en una CARPETA? ¿Por qué  chmod -R 644  rompe un
     proyecto?
  3. ¿De qué depende poder BORRAR un archivo: de sus permisos o de los de la carpeta?
  4. ¿Cuándo usás octal y cuándo letras? ¿Qué hace la X mayúscula?
  5. ¿Por qué  bash script.sh  funciona sin x y  ./script.sh  no?
EOF
}
