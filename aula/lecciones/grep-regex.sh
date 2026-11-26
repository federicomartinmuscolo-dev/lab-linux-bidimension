# Lección del Aula · grep y expresiones regulares (desbloquea el átomo "grep-regex")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
LECCION_ID=grep-regex
LECCION_VERSION=2
LECCION_TITULO="grep y expresiones regulares"
LECCION_ATOMO=grep-regex
LECCION_MINUTOS=50
LECCION_COMANDOS="grep sort wc"

ACCESO='10.0.0.1 - ana [24/Nov/2026:10:00:01] "GET /index.html" 200 5120
10.0.0.2 - - [24/Nov/2026:10:00:05] "GET /api/404" 200 88
10.0.0.3 - beto [24/Nov/2026:10:01:10] "GET /admin" 403 120
10.0.0.1 - ana [24/Nov/2026:10:02:00] "GET /falta.html" 404 404
10.0.0.4 - - [24/Nov/2026:10:03:00] "POST /login" 500 0
10.0.0.5 - - [24/Nov/2026:10:03:30] "GET /no-existe" 404 210
10.0.0.4 - - [24/Nov/2026:10:04:00] "POST /login" 503 0
10.0.0.6 - carla [24/Nov/2026:10:05:00] "GET /index.html" 200 5120
10.0.0.2 - - [24/Nov/2026:10:06:00] "GET /otra" 404 99
10.0.0.7 - - [24/Nov/2026:10:07:00] "GET /api/500" 200 500
10.0.0.8 - - [24/Nov/2026:10:08:00] "GET /reporte" 500 0'
USUARIOS='root:x:0:0:root:/root:/bin/bash
ana:x:1000:1000:Ana:/home/ana:/bin/bash
chrootuser:x:1001:1001::/srv/jail:/bin/sh
groot:x:1002:1002:Groot:/home/groot:/bin/bash
Root:x:1003:1003:mayúscula:/home/Root:/bin/sh'
CONTACTOS='Ana Pérez <ana.perez@empresa.com>
beto_99@mail.ar, teléfono 1234
contacto: carla-g@sub.dominio.org
sin-dominio@
mal@dominio.c
@solo-dominio.com'
CONF='# configuración
puerto=8080

   # comentario con sangría
host=web01
#desactivado=1
modo=produccion'

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: grep pasa cada línea por un colador"
teoria_1() {
    cat <<'EOF'
grep hace una sola cosa, siempre igual: lee el texto LÍNEA POR LÍNEA y, para cada
línea, se pregunta "¿el patrón aparece en ALGÚN lugar de esta línea?". Si aparece,
imprime la línea ENTERA. Si no, la descarta.

        acceso.log                      grep 'POST'                  pantalla
   ┌─────────────────────┐          ┌──────────────┐
   │ … "GET /index" 200  │ ───────► │  ¿aparece?   │ ── no ──►  (descartada)
   │ … "POST /login" 500 │ ───────► │  ¿aparece?   │ ── sí ──►  … "POST /login" 500
   │ … "GET /admin" 403  │ ───────► │  ¿aparece?   │ ── no ──►  (descartada)
   └─────────────────────┘          └──────────────┘

Dos cosas de este modelo explican casi todos los errores con grep:

   1. "En ALGÚN lugar de la línea": grep no sabe qué es un código de error, una ruta
      o una cantidad de bytes. Si buscás 404, te trae TODA línea donde aparezcan
      esos tres caracteres seguidos, sea donde sea (parte 4).
   2. Siempre devuelve líneas ENTERAS. Si querés solo el pedazo que coincidió (una
      IP, un email), hay una opción para eso: -o (parte 3).

El patrón no es una palabra: es una EXPRESIÓN REGULAR (regex), un mini-lenguaje para
describir la FORMA de un texto. "Tres dígitos seguidos", "algo que empieza con #",
"letras, una arroba y un dominio". La parte 2 es ese lenguaje.

¿Quién lee el patrón? Dos intérpretes, en este orden:

   tu línea  ──►  bash  ──►  grep  ──►  motor de regex
                   │                       │
       expande comodines y $variables      interpreta . * [ ] ^ $
       SI EL PATRÓN NO VA ENTRE COMILLAS

Es la misma lección de las comillas con find: con comillas simples, bash no toca nada
y el patrón le llega intacto a grep. Sin comillas, bash puede "comerse" los * y [ ]
antes (demo 8). Regla práctica: el patrón de grep, SIEMPRE entre comillas simples.

Y como diff, grep también responde con su código de salida:
      0  encontró al menos una línea     1  no encontró nada     2  error
Con -q no imprime nada y solo responde: ideal para un if en un script (demo 10).
EOF
}

TEORIA_TIT[2]="El lenguaje de las regex: cada símbolo describe un lugar"
teoria_2() {
    cat <<'EOF'
Una regex se lee de izquierda a derecha, y cada pieza describe UN lugar del texto.
Las letras y los números se describen a sí mismos: 'POST' es "una P, después una O,
después una S, después una T".

Los símbolos especiales (todos con -E, el modo cómodo; la parte 3 explica el otro):

   QUÉ CARÁCTER va en ese lugar
     .            cualquier carácter, uno solo              'a.b'  → a1b  axb  a.b
     [abc]        uno de esos                               '[aeiou]'
     [0-9]        uno del rango                             '[0-9][0-9][0-9]'
     [^0-9]       uno que NO esté en el conjunto            '[^ ]'  no-espacio
     [[:digit:]] [[:alpha:]] [[:space:]]   clases POSIX (space incluye el tab)
     \.           un punto DE VERDAD (la \ le saca lo especial)

   CUÁNTAS VECES lo anterior (afectan SOLO a la pieza que tienen justo antes)
     *            cero o más                                'ro*t' → rt  rot  root
     +            una o más                                 'ro+t' → rot  root
     ?            cero o una                                'https?' → http  https
     {3}  {2,}  {2,4}    exactamente 3 · 2 o más · entre 2 y 4

   DÓNDE en la línea
     ^            el principio de la línea                  '^#'  empieza con #
     $            el final de la línea                      '\.conf$'  termina en .conf

   AGRUPAR Y ELEGIR
     ( )          agrupa: el cuantificador afecta al grupo  '(ab)+' → ab  abab
     |            una cosa o la otra                        'GET|POST'

⚠ La trampa más grande: el * de una regex NO es el * del shell.

     en el shell (comodín)            en una regex
     *      cualquier cosa            *      "lo anterior, cero o más veces"
     ?      un carácter               .      un carácter
                                      .*     cualquier cosa (cualquier carácter,
                                             cero o más veces)

   Por eso  grep 'a*'  coincide con TODAS las líneas: "cero o más a" se cumple en
   cualquier línea, aunque no tenga ninguna a (cero a también vale). Demo 6.

Leer una regex armada, pieza por pieza:

   '^[0-9]+\.[0-9]+'
    ^         al principio de la línea
    [0-9]+    uno o más dígitos
    \.        un punto literal
    [0-9]+    uno o más dígitos         →  "10.0" al principio de cada línea del log

Si una regex te supera, desarmala así, en voz alta. Siempre se puede.
EOF
}

TEORIA_TIT[3]="Regex básica y extendida, y las opciones de grep"
teoria_3() {
    cat <<'EOF'
grep entiende DOS dialectos de regex, por razones históricas:

   grep 'patrón'       regex BÁSICA (BRE): +  ?  |  ( )  { }  son caracteres comunes;
                       para que sean especiales llevan barra:  \+  \?  \|  \( \)  \{2\}
   grep -E 'patrón'    regex EXTENDIDA (ERE): son especiales tal cual. La cómoda.
   grep -F 'texto'     sin regex: busca el texto literal (ni el punto es especial).

   $ echo 'roooot ro+t' | grep -o 'ro+t'        →  ro+t        (+ es un + común)
   $ echo 'roooot ro+t' | grep -oE 'ro+t'       →  roooot      (+ = "una o más")

   . * [ ] ^ $ funcionan igual en los dos. Mi consejo: usá siempre -E, así no tenés
   que acordarte de qué lleva barra. (egrep es un nombre viejo de grep -E.)

Las opciones, agrupadas por lo que cambian:

   QUÉ líneas
     -i   ignora mayúsculas y minúsculas      'root' encuentra Root y ROOT
     -v   invierte: las que NO coinciden       grep -v '^#'  todo menos comentarios
     -w   el patrón como PALABRA entera: antes y después no puede haber letra,
          número ni _ .   'root' con -w: root sí · chrootuser y groot no

   QUÉ muestra
     -n   agrega el número de línea ("3:…")
     -o   solo el pedazo que coincidió, uno por renglón (no la línea entera)
     -A 2 / -B 2 / -C 2    además, 2 líneas de contexto después / antes / alrededor

   QUÉ cuenta o responde
     -c   cuenta LÍNEAS que coinciden (no coincidencias)
     -q   no imprime nada: solo el código de salida (0 encontró · 1 no)
     -l   solo los NOMBRES de los archivos que tienen alguna coincidencia

   DÓNDE busca
     grep 'x' a.txt b.txt      en varios archivos (y antepone el nombre a cada línea)
     grep -r 'x' carpeta/      recursivo: todos los archivos de la carpeta
     cmd | grep 'x'            en lo que le llega por stdin (sin archivo)

⚠ -c cuenta LÍNEAS. Si una línea tiene la palabra 3 veces, -c suma 1. Para contar
  coincidencias: cada una en su renglón con -o, y contás renglones con wc -l.

     $ echo '404 404 404' | grep -c 404             →  1
     $ echo '404 404 404' | grep -o 404 | wc -l     →  3

Las opciones se combinan:  grep -ic  (contar sin importar mayúsculas),  grep -rl
(buscar en carpetas y listar archivos),  grep -vE  (invertir con regex extendida).
EOF
}

TEORIA_TIT[4]="Anclar a la estructura: buscar sin falsos positivos"
teoria_4() {
    cat <<'EOF'
Volvamos a la parte 1: grep busca en CUALQUIER lugar de la línea. En un log, eso es
un problema. Mirá estas tres líneas de acceso.log:

   10.0.0.2 - - [24/Nov/2026:10:00:05] "GET /api/404" 200 88        ← 404 en la RUTA
   10.0.0.1 - ana [24/Nov/2026:10:02:00] "GET /falta.html" 404 404  ← código y bytes
   10.0.0.5 - - [24/Nov/2026:10:03:30] "GET /no-existe" 404 210     ← código

   grep '404' las trae a las tres. Pero errores 404 hay solo DOS. La primera es un
   pedido que salió bien (200) a una ruta que se llama /api/404. Un falso positivo.

La técnica: antes de escribir el patrón, mirá la FORMA de la línea y buscá qué hay
alrededor de lo que querés.

   10.0.0.5 - - [24/Nov/2026:10:03:30] "GET /no-existe" 404 210
   └──IP──┘     └─────fecha y hora────┘ └────pedido────┘ └┬┘ └┬┘
                                                       código bytes

   El código de respuesta está SIEMPRE justo después de la comilla que cierra el
   pedido, con un espacio antes y uno después:   " 404
   Entonces:   grep '" 404 ' acceso.log      ← la comilla y los espacios son el ancla

   Ahora /api/404 no entra (después de 404 viene una comilla, no un espacio) y el 404
   de los bytes tampoco (antes no tiene comilla).

Lo mismo con las demás herramientas de anclaje:
   ^ y $      '^#'  comentario solo si el # está al PRINCIPIO
   -w         'root' como palabra: no se cuela chrootuser
   [^ ]+      "una secuencia sin espacios": un campo entero de un log

Armar un patrón por partes (el email del paso 9):

   usuario       [A-Za-z0-9._-]+       letras, números, punto, guion, guion bajo
   arroba        @
   dominio       [A-Za-z0-9.-]+        letras, números, puntos, guiones
   punto         \.                    un punto literal
   terminación   [A-Za-z]{2,}          dos o más letras (com, ar, org)

   juntos, con -o para quedarte solo con el email:
   grep -oE '[A-Za-z0-9._-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' contactos.txt

   Cada parte filtra un error: 'sin-dominio@' no tiene dominio, 'mal@dominio.c' tiene
   una terminación de 1 letra, '@solo-dominio.com' no tiene usuario.

Regla del oficio: después de escribir un patrón, MIRÁ las líneas que trajo (sin -c)
antes de confiar en el número. Un conteo correcto con líneas equivocadas es el error
más caro: parece que funcionó.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ grep 404 acceso.log  para contar errores 404
    grep busca en cualquier parte: se cuelan rutas y bytes con 404.
    → anclá a la estructura:  grep '" 404 ' acceso.log

  ✘ grep 'a*' archivo  para "las líneas que empiezan con a" o "que tienen a"
    El * de regex es "cero o más de lo anterior": coincide con TODAS las líneas.
    → '^a' (empieza con a) · 'a' (tiene una a) · 'a.*b' (una a, algo, una b)

  ✘ grep a* archivo   (sin comillas)
    bash expande a* con los nombres de la carpeta ANTES de grep. El patrón termina
    siendo el nombre de un archivo.
    → siempre comillas simples:  grep 'a*' archivo

  ✘ grep -c 'error'  para contar errores, cuando hay varios por línea
    -c cuenta líneas.
    → grep -o 'error' archivo | wc -l

  ✘ grep 'a.b'  para buscar el texto "a.b"
    El punto es "cualquier carácter": también encuentra a1b, axb.
    → 'a\.b'  o  grep -F 'a.b'

  ✘ grep 'ro+t'  y no encuentra "root"
    Sin -E, el + es un carácter común (regex básica).
    → grep -E 'ro+t'

  ✘ grep root /etc/passwd  y se cuelan chrootuser y groot
    → grep -w root   o, mejor para este archivo,  grep '^root:'

Machete:

  grep 'x' f                líneas que tienen x       grep -v 'x' f    las que no
  grep -i  · -w · -n        sin mayúsculas · palabra · número de línea
  grep -c 'x' f             cuántas LÍNEAS
  grep -o 'x' f | wc -l     cuántas VECES aparece
  grep -oE 'regex' f        extraer solo lo que coincide
  grep -rl 'x' carpeta/     qué archivos lo tienen    grep -q 'x' f    solo el código
  grep -vE '^[[:space:]]*(#|$)' f     una config sin comentarios ni líneas vacías
  .  [abc]  [^abc]  [0-9]   un carácter              *  +  ?  {2,}   cuántas veces
  ^  $                      principio y fin           ( )  |          grupo y "o"

Dónde leerlo:

  man grep  →  /-w     /-o     /-v     /-c
            →  /^REGULAR EXPRESSIONS    el lenguaje entero, con las clases [[:...:]]
            →  /Basic vs Extended       qué cambia entre grep y grep -E
  man 7 regex  →  la referencia completa de las regex POSIX

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    printf '%s\n' "$ACCESO" > acceso.log
    printf '%s\n' "$USUARIOS" > usuarios.txt
    printf '%s\n' "$CONTACTOS" > contactos.txt
    printf '%s\n' "$CONF" > app.conf
}

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="el número suelto contra la estructura"
DEMO_CMD[1]="grep 404 acceso.log
grep '\" 404 ' acceso.log"
DEMO_TXT[1]="El primero trajo /api/404 (una ruta, pedido que salió bien) y la línea donde 404
también son los bytes. El segundo ancla el código entre la comilla y un espacio:
solo los 404 de verdad."

DEMO_TIT[2]="el punto es cualquier carácter"
DEMO_CMD[2]="echo 'a1b axb a.b' | grep -o 'a.b'
echo 'a1b axb a.b' | grep -o 'a\.b'"
DEMO_TXT[2]="'a.b' encontró las tres: el punto acepta 1, x o un punto. Con \\. el punto es literal
y solo queda a.b."

DEMO_TIT[3]="-w y -i"
DEMO_CMD[3]='grep root usuarios.txt
grep -w root usuarios.txt
grep -iw root usuarios.txt'
DEMO_TXT[3]="Sin -w, root aparece adentro de chrootuser y de groot. Con -w, solo como palabra
entera: la línea de root (que lo tiene dos veces). -i suma la línea de Root."

DEMO_TIT[4]="-o: solo lo que coincide"
DEMO_CMD[4]="grep -oE '^[0-9.]+' acceso.log | head -n 3
grep -oE '[a-z._-]+@[a-z.-]+' contactos.txt"
DEMO_TXT[4]="-o recorta: cada coincidencia en su renglón, sin el resto de la línea. Así se
extraen IPs, emails o números de un texto. El patrón de email es flojo a propósito:
dejó pasar mal@dominio.c y se perdió beto_99@mail.ar (no acepta números). En el paso 9
armás uno bien."

DEMO_TIT[5]="sacar comentarios y líneas vacías"
DEMO_CMD[5]="grep -v '^#' app.conf
grep -vE '^[[:space:]]*(#|\$)' app.conf"
DEMO_TXT[5]="El primero deja pasar la línea vacía y el comentario con sangría (su # no está al
principio). El segundo acepta espacios antes del #, y la alternativa \$ (la línea
termina enseguida) descarta las vacías."

DEMO_TIT[6]="por dentro: el * de regex no es el del shell"
DEMO_CMD[6]="echo 'rt rot root' | grep -o 'ro*t'
printf 'hola\nxyz\n' | grep 'a*'
printf 'hola\nxyz\n' | grep 'a.*'"
DEMO_TXT[6]="'ro*t' = una r, CERO O MÁS o, una t: entran rt, rot y root. El * afecta solo a la o.
'a*' trajo también xyz, que no tiene ninguna a: 'cero a' se cumple en cualquier
línea. Lo que en el shell es *, en regex es .* (cualquier carácter, cero o más):
'a.*' exige una a y después lo que sea."

DEMO_TIT[7]="regex básica contra extendida"
DEMO_CMD[7]="echo 'root roooot ro+t' | grep -o 'ro+t'
echo 'root roooot ro+t' | grep -oE 'ro+t'
echo 'root roooot ro+t' | grep -o 'ro\+t'"
DEMO_TXT[7]="Sin -E, el + es un carácter común: solo encontró el texto 'ro+t'. Con -E, + es
'una o más': root y roooot. En la regex básica, para que el + sea especial va con
barra (\\+). Usá -E y te olvidás de las barras."

DEMO_TIT[8]="por dentro: sin comillas, bash se mete primero"
DEMO_CMD[8]='echo grep a* usuarios.txt
grep a* usuarios.txt; echo "código de grep: $?"
grep "a*" usuarios.txt | head -n 2'
DEMO_TXT[8]="El echo muestra lo que grep RECIBE de verdad: bash expandió a* con los archivos de
la carpeta (acceso.log app.conf). Entonces grep buscó el texto 'acceso.log' en
app.conf y usuarios.txt, no encontró nada y devolvió 1. Con comillas, el patrón
llegó intacto. Es la regla de find, otra vez."

DEMO_TIT[9]="por dentro: -c cuenta líneas, no coincidencias"
DEMO_CMD[9]='echo "404 404 404" | grep -c 404
echo "404 404 404" | grep -o 404
echo "404 404 404" | grep -o 404 | wc -l'
DEMO_TXT[9]="Una línea con tres 404: -c dice 1, porque cuenta LÍNEAS que coinciden. -o pone cada
coincidencia en su propio renglón, y wc -l cuenta renglones: 3."

DEMO_TIT[10]="el código de salida y -q, para scripts"
DEMO_CMD[10]='grep -q POST acceso.log && echo "hay pedidos POST"
grep -q PUT acceso.log || echo "no hay pedidos PUT"
grep POST no-existe.log; echo "código: $?"'
DEMO_TXT[10]="-q no imprime nada: solo responde con el código (0 encontró, 1 no). && corre lo de
la derecha si el código fue 0, || si no fue 0. Un archivo que no existe da 2: error,
que no es lo mismo que 'no encontré'."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=uso
PASO_TXT[1]="Mostrá las líneas de acceso.log que tienen el texto POST."
PASO_USO[1]='grep .*POST'
PASO_AYUDA[1]="grep PATRÓN ARCHIVO, con el patrón entre comillas simples."
PASO_AYUDA2[1]="grep lee acceso.log línea por línea, y para cada una se pregunta si 'POST'
aparece en algún lugar. Las que sí, las imprime enteras. Las comillas son para que
bash le pase el patrón intacto. La forma:  grep '___' acceso.log"
PASO_SOL[1]="grep 'POST' acceso.log"
PASO_OK[1]="Dos pedidos POST a /login: grep imprimió las líneas enteras donde apareció POST.
grep distingue mayúsculas: 'post' no habría encontrado nada (con -i, sí).
Acá POST no tiene trampa porque solo aparece en el método del pedido. Con 404, en el
paso que sigue, no va a ser tan fácil."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="¿Cuántas líneas de acceso.log contienen el texto 404 en CUALQUIER parte?"
PASO_RESP[2]='4'
PASO_AYUDA[2]="grep tiene una opción que cuenta las líneas que coinciden."
PASO_AYUDA2[2]="Con -c, grep no imprime las líneas: al final imprime cuántas coincidieron. Ojo:
cuenta LÍNEAS, y una línea cuenta una vez aunque tenga el 404 dos veces."
PASO_SOL[2]='grep -c 404 acceso.log'
PASO_OK[2]="4. Pero ¿son 4 errores 404? Antes de seguir, corré  grep 404 acceso.log  sin -c y
mirá cada línea.
Vas a ver que una es un pedido a /api/404 que salió bien (código 200), y que en otra
el 404 aparece dos veces (código y bytes). grep no sabe qué es un código: busca
caracteres."

PASO_TIPO[3]=respuesta
PASO_TXT[3]="¿Cuántos pedidos de acceso.log tienen CÓDIGO de respuesta 404? (el código va después
del pedido entre comillas: \"GET /x\" 404 …)"
PASO_RESP[3]='3'
PASO_AYUDA[3]="El número suelto también aparece en una ruta y en los bytes. Anclá el patrón a lo
que hay alrededor del código: la comilla de cierre y un espacio antes, un espacio
después."
PASO_AYUDA2[3]="Mirá la forma de una línea: … \"GET /no-existe\" 404 210. El código está SIEMPRE
justo después de la comilla que cierra el pedido y un espacio, y lo sigue otro
espacio. Si esos caracteres son parte del patrón, /api/404 (que sigue con una
comilla) y los bytes (sin comilla antes) quedan afuera. El patrón va entre comillas
simples porque adentro tiene una doble:  grep -c '\" 404 ' acceso.log"
PASO_SOL[3]="grep -c '\" 404 ' acceso.log"
PASO_OK[3]="3, no 4: /api/404 era una ruta. Con la comilla y los espacios, el patrón describe
la ESTRUCTURA del log, no solo los números.
Si te hubieras quedado con el 4 del paso anterior, el informe estaba mal y nada te
avisaba: el conteo 'funcionó'.
Anclar a la estructura es LA técnica para leer logs sin falsos positivos, y es la
trampa principal del desafío de grep."

PASO_TIPO[4]=respuesta
PASO_TXT[4]="¿Cuántas líneas de usuarios.txt contienen root, SIN importar mayúsculas y aunque
sea dentro de otra palabra?"
PASO_RESP[4]='4'
PASO_AYUDA[4]="Contar e ignorar mayúsculas: dos opciones juntas."
PASO_AYUDA2[4]="-i hace que grep compare sin distinguir mayúsculas (root, Root y ROOT son lo
mismo) y -c cuenta las líneas. Las opciones de una letra se pueden juntar: -ic. Sin
-w, 'root' también coincide adentro de otras palabras."
PASO_SOL[4]='grep -ic root usuarios.txt'
PASO_OK[4]="Cuatro: root, chrootuser, groot y Root.
Sin -w, grep encuentra 'root' adentro de chrootuser y de groot, porque solo busca
esos cuatro caracteres seguidos. Y -i sumó Root.
Si lo que querés es el USUARIO root, son demasiados. El paso siguiente afina."

PASO_TXT[5]="Guardá en root.txt las líneas de usuarios.txt que mencionan root en minúsculas y
como PALABRA completa (chrootuser y groot no cuentan)."
PASO_AYUDA[5]="Hay una opción de palabra completa. Sin -i, Root con mayúscula queda afuera solo."
PASO_AYUDA2[5]="Con -w, grep acepta la coincidencia solo si antes y después NO hay un carácter
de palabra (letra, número o _). En 'chrootuser' antes de root hay una h; en 'groot',
una o. En 'root:x:…' antes está el principio de la línea y después un ':', que no es
de palabra. La forma:  grep ___ root usuarios.txt > root.txt"
PASO_SOL[5]='grep -w root usuarios.txt > root.txt'
PASO_OK[5]="Solo la línea de root: -w exige que antes y después del patrón no haya letra,
número ni _.
chrootuser quedó afuera (la h pegada), groot también (la o pegada), y Root por la
mayúscula.
Para /etc/passwd hay una opción todavía más precisa: grep '^root:' (al principio de
la línea y seguido del separador). Anclar a la estructura, otra vez."
verificar_5() { check_contenido "root.txt tiene solo la línea de root" root.txt "$(head -n1 <<< "$USUARIOS")"$'\n'; }

PASO_TXT[6]="Guardá en ips.txt las IPs que recibieron algún código 500 o 503, una por línea, sin
repetir."
PASO_AYUDA[6]="Tres piezas: un grep -E con el código anclado ('\" 50[03] '), algo que recorte la
IP del principio (grep -oE '^[0-9.]+' o cut -d' ' -f1) y sort -u para no repetir."
PASO_AYUDA2[6]="Es una cadena de filtros: el primero se queda con las LÍNEAS que tienen el
código (anclado como en el paso 3; [03] es 'un 0 o un 3'), el segundo saca de cada
línea solo la IP del principio (-o con ^), y el tercero ordena y elimina las
repetidas. Cada comando le pasa al siguiente lo que dejó pasar."
PASO_SOL[6]="grep -E '\" 50[03] ' acceso.log | grep -oE '^[0-9.]+' | sort -u > ips.txt"
PASO_OK[6]="10.0.0.4 (dos veces, con 500 y 503: sort -u la dejó una) y 10.0.0.8.
Sin anclar se te colaba 10.0.0.7: su pedido es a /api/500 y pesa 500 bytes, pero
salió bien (200).
'50[03]' es un 5, un 0 y después un 0 o un 3: el [ ] vale por un solo carácter, como
en los comodines."
verificar_6() {
    check_conjunto "ips.txt tiene las IPs con 500 o 503" ips.txt $'10.0.0.4\n10.0.0.8'
    check_eq "sin repetir" 2 "$(grep -c . ips.txt 2>/dev/null)"
}

PASO_TIPO[7]=respuesta
PASO_TXT[7]="¿En qué número de línea de acceso.log está el pedido a /admin?"
PASO_RESP[7]='3'
PASO_AYUDA[7]="grep tiene una opción que antepone el número de línea."
PASO_AYUDA2[7]="Con -n, grep sigue imprimiendo las líneas que coinciden, pero adelante de cada
una pone su número y dos puntos: '3:10.0.0.3 - beto …'. El número es la posición en
el archivo, contando desde 1."
PASO_SOL[7]="grep -n '/admin' acceso.log | cut -d: -f1"
PASO_OK[7]="Línea 3. -n antepone el número de línea y dos puntos.
Sirve para ir directo a la línea con un editor (vim +3 acceso.log) o para decir en un
informe DÓNDE está el problema.
Con -C 2 sumás 2 líneas de contexto alrededor: útil para ver qué pasó justo antes."

PASO_TIPO[8]=respuesta
PASO_TXT[8]="Buscando en TODOS los archivos del sandbox a la vez: ¿cuál contiene el texto web01?
(respondé con el nombre del archivo)"
PASO_RESP[8]='app.conf'
PASO_AYUDA[8]="grep puede recorrer carpetas (recursivo) y mostrar solo los nombres de archivo
que coinciden. La carpeta actual es ."
PASO_AYUDA2[8]="-r hace que grep entre en la carpeta que le das y en todas sus subcarpetas,
archivo por archivo. -l cambia lo que muestra: en vez de las líneas, solo el nombre
de cada archivo que tuvo alguna coincidencia (y pasa al siguiente). La forma:
grep -__ web01 ."
PASO_SOL[8]='grep -rl web01 .'
PASO_OK[8]="app.conf: grep -r recorrió la carpeta entera y -l mostró solo el nombre del archivo.
Es tu buscador de configuraciones: grep -rl 'PermitRootLogin' /etc te dice qué
archivo hay que editar.
Sin -l te mostraba cada línea con el nombre del archivo adelante; con -n, también el
número de línea."

PASO_TXT[9]="Guardá en emails.txt las direcciones de email VÁLIDAS de contactos.txt, una por
línea, en el orden en que aparecen. Válida = usuario@dominio.terminación, con
terminación de 2 o más letras. El usuario puede tener letras, números, punto, guion
y guion bajo."
PASO_AYUDA[9]="grep -oE con cinco partes: [A-Za-z0-9._-]+ para el usuario, @, un dominio con
letras, números, puntos y guiones, y al final \\. seguido de [A-Za-z]{2,}."
PASO_AYUDA2[9]="Armalo pieza por pieza (parte 4 de la teoría): cada pieza describe un tramo
del email, y + o {2,} dicen cuántas veces se repite. -o es indispensable: sin -o,
grep te da la línea entera ('Ana Pérez <ana.perez@…>'), y con -o solo el pedazo
que coincidió. El \\. es un punto literal: sin la barra sería 'cualquier carácter'."
PASO_SOL[9]="grep -oE '[A-Za-z0-9._-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' contactos.txt > emails.txt"
PASO_OK[9]="Tres emails válidos, cada uno en su renglón gracias a -o.
Quedaron afuera: 'sin-dominio@' (después de la @ no hay dominio), 'mal@dominio.c' (la
terminación tiene 1 letra y {2,} pide 2 o más) y '@solo-dominio.com' (antes de la @
no hay usuario, y + pide al menos uno).
Cada parte de la regex filtró un error distinto: así se diseña un patrón."
verificar_9() { check_contenido "emails.txt tiene los 3 emails válidos, en orden" emails.txt $'ana.perez@empresa.com\nbeto_99@mail.ar\ncarla-g@sub.dominio.org\n'; }

PASO_TXT[10]="Guardá en limpio.conf las líneas de app.conf que NO son comentarios ni están vacías,
en el mismo orden. Un comentario empieza con # (puede haber espacios antes)."
PASO_AYUDA[10]="grep -v para invertir, con -E y un patrón anclado al principio: espacios
opcionales ([[:space:]]*) y después un # o el fin de línea: (#|\$)."
PASO_AYUDA2[10]="Pensalo al revés: primero describí las líneas que NO querés, y -v se queda con
el resto. Las que no querés empiezan (^) con cero o más espacios ([[:space:]]*) y
después tienen un # o se terminan ahí mismo (\$). Juntos:  ^[[:space:]]*(#|\$)
Con -v grep invierte: imprime las que NO coinciden."
PASO_SOL[10]="grep -vE '^[[:space:]]*(#|\$)' app.conf > limpio.conf"
PASO_OK[10]="Quedaron las tres líneas de configuración, en orden.
Con  grep -v '^#'  se te colaban la línea vacía y el comentario con sangría: su # no
está en el principio exacto de la línea (demo 5).
Es la forma clásica de leer una config sin ruido:
grep -vE '^[[:space:]]*(#|\$)' /etc/ssh/sshd_config"
verificar_10() { check_contenido "limpio.conf tiene solo las líneas de configuración" limpio.conf $'puerto=8080\nhost=web01\nmodo=produccion\n'; }

cierre() {
    cat <<'EOF'
  1. ¿Por qué  grep 404 acceso.log  no cuenta bien los errores 404? ¿Cómo lo arreglás?
  2. ¿Qué diferencia hay entre  grep root  y  grep -w root ?
  3. ¿Por qué  -c  no sirve para contar coincidencias cuando hay varias por línea?
  4. ¿Qué significa el * en una regex? ¿Por qué  grep 'a*'  trae todas las líneas?
  5. ¿Qué significa el punto en una regex y cómo buscás un punto de verdad?
EOF
}
