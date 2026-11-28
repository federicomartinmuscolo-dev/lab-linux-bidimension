# Lección del Aula · sed (desbloquea el átomo "sed-edicion")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
LECCION_ID=sed-edicion
LECCION_VERSION=2
LECCION_TITULO="sed: buscar, reemplazar y editar en el lugar"
LECCION_ATOMO=sed-edicion
LECCION_MINUTOS=50
LECCION_COMANDOS="sed diff ln"

SITIO='url=http://ejemplo.com
api=http://api.ejemplo.com/v1
seguro=https://pagos.ejemplo.com
nota=usamos http para pruebas
espejo=http://a.com http://b.com'
SITIO_OK='url=https://ejemplo.com
api=https://api.ejemplo.com/v1
seguro=https://pagos.ejemplo.com
nota=usamos http para pruebas
espejo=https://a.com https://b.com'
ENV='# PORT del servicio
PORT=3000
ADMIN_PORT=3001
EXPORT=si
OTHER_PORT=3002'
LOGS='2026-11-24 10:00 [INFO] arranque
2026-11-24 10:00 [DEBUG] cargando módulos
2026-11-24 10:01 [INFO] modo DEBUG desactivado
2026-11-24 10:02 [ERROR] falló la conexión
2026-11-24 10:02 [DEBUG] reintento 1
2026-11-24 10:03 [INFO] conectado'
INI='[general]
nombre=app
[db]
host=db01
puerto=5432
[cache]
ttl=60
[log]
nivel=info'

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: sed es una cinta transportadora"
teoria_1() {
    cat <<'EOF'
sed ("stream editor", editor de flujo) edita texto SIN abrir un editor. Es la forma
de cambiar una línea de una configuración en un script, o en 100 servidores a la vez.

Para usarlo bien hay que entender su CICLO, que es siempre el mismo:

        ┌──────────────────────────────────────────────────────────┐
        │  1. lee UNA línea y la pone en su mesa de trabajo        │
        │     (se llama "pattern space")                           │
        │  2. le aplica tus comandos, en orden                     │
        │  3. IMPRIME lo que quedó en la mesa      ← automático    │
        │  4. tira la mesa y vuelve al 1 con la línea siguiente    │
        └──────────────────────────────────────────────────────────┘

Tres consecuencias de este ciclo, que explican casi todo lo raro de sed:

   1. sed imprime TODAS las líneas, las hayas cambiado o no (paso 3). Si le pedís
      que imprima una (con el comando p), esa sale DOS veces: la tuya y la automática.
      La opción -n apaga la impresión automática: solo sale lo que vos imprimís.

          sed 'p' f       cada línea dos veces
          sed -n 'p' f    cada línea una vez (solo la del p)
          sed -n '2p' f   solo la línea 2

   2. Borrar una línea (el comando d) es tirar la mesa SIN imprimirla y pasar a la
      siguiente. Por eso  sed '/DEBUG/d'  muestra todo menos esas líneas.

   3. sed NO toca el archivo. Lee el archivo y escribe el resultado en stdout. El
      archivo queda igual, salvo que uses -i (parte 4), que tiene su propio truco.

Un comando de sed tiene dos partes:   DIRECCIÓN  COMANDO
      la dirección dice A QUÉ líneas (parte 3): si no ponés ninguna, a todas
      el comando dice QUÉ hacerles: s (sustituir), p (imprimir), d (borrar)

      sed '2d' f              a la línea 2, borrala
      sed '/ERROR/p' f        a las líneas con ERROR, imprimilas (otra vez)
      sed 's/a/b/' f          a todas, sustituí

El programa de sed va entre comillas simples, por lo mismo que el patrón de grep: para
que bash no toque los $, *, [ ] y \ que tiene adentro.
EOF
}

TEORIA_TIT[2]="Sustituir: s/VIEJO/NUEVO/ por dentro"
teoria_2() {
    cat <<'EOF'
El comando que más vas a usar:

   sed 's/VIEJO/NUEVO/' f

   VIEJO es una REGEX, como en grep (lección de grep): . * [ ] ^ $ funcionan igual.
   NUEVO es texto (con dos comodines, abajo).

En cada línea, s busca la PRIMERA coincidencia de VIEJO, de izquierda a derecha, y
la reemplaza. Solo la primera:

   $ echo banana | sed 's/a/A/'        →  bAnana       (la primera a)
   $ echo banana | sed 's/a/A/g'       →  bAnAnA       (g: TODAS las de la línea)
   $ echo banana | sed 's/a/A/2'       →  banAna       (2: solo la segunda)

El separador puede ser cualquier carácter. Con rutas, la / molesta:
   sed 's/\/usr\/local/\/opt/'     ≡     sed 's#/usr/local#/opt#'

Lo que va en NUEVO, además de texto:
   &        TODO lo que coincidió:     sed -E 's/[0-9]+/[&]/'  → el puerto [42]
   \1 \2    lo que capturó cada ( ) en VIEJO (necesita -E, o \( \) sin -E):
            sed -E 's/^([^,]+), (.+)$/\2 \1/'     "Pérez, Ana"  →  "Ana Pérez"
              ([^,]+)  grupo 1: todo hasta la coma        (.+)  grupo 2: el resto
   \U \L    (GNU sed) lo que sigue, en MAYÚSCULAS / minúsculas:
            sed 's/.*/\U&/'      "pérez ñandú" → "PÉREZ ÑANDÚ"
            A diferencia de tr (lección de cut y tr), sed entiende acentos y la ñ.

La trampa del "adentro de":

   $ echo 'seguro=https://pagos' | sed 's/http/https/'
   seguro=httpss://pagos                      ← ✘

   ¿Por qué? 'http' aparece ADENTRO de 'https'. s encontró las primeras cuatro
   letras, las cambió por 'https', y la s que ya estaba quedó atrás: httpss.
   Para verlo, marcá lo que coincide con &:

   $ echo 'https://pagos' | sed 's/http/[&]/'
   [http]s://pagos                            ← eso es lo que s "agarró"

   La solución es buscar algo MÁS ESPECÍFICO, que solo esté donde querés cambiar:
   'http://' (con los dos puntos y las barras) no aparece adentro de 'https://'.

      sed 's#http://#https://#g'              ✔

Lo mismo con  's/PORT=/…/' , que también agarra ADMIN_PORT=, OTHER_PORT= y hasta
EXPORT= (EX-PORT=). Anclá:
   's/^PORT=.*/PORT=8080/'     ^ = al principio de la línea · .* = todo el resto

Demos 1, 2, 5 y 7: la primera o todas, el separador, los grupos, y el httpss visto
por dentro.
EOF
}

TEORIA_TIT[3]="Direcciones: a qué líneas se aplica cada comando"
teoria_3() {
    cat <<'EOF'
Sin dirección, un comando se aplica a todas las líneas. Con dirección, solo a las que
elijas:

   POR NÚMERO
     sed -n '5p' f            la línea 5
     sed -n '2,4p' f          de la 2 a la 4, incluidas
     sed -n '$p' f            la última ($ acá es "la última línea", no "fin de línea")
     sed '1d' f               todo menos la primera (como tail -n +2)

   POR PATRÓN (una regex entre barras)
     sed -n '/ERROR/p' f      las que tienen ERROR (como grep ERROR)
     sed '/^#/d' f            todo menos los comentarios (como grep -v '^#')

   UN RANGO ENTRE DOS PATRONES
     sed -n '/^\[db\]/,/^\[cache\]/p' datos.ini
         desde la primera línea que coincide con el primero, hasta la siguiente que
         coincide con el segundo, las dos incluidas. Así sacás un bloque de una
         configuración sin saber en qué número de línea está.
         (los corchetes se escapan: \[ \] , porque en una regex [ ] es un conjunto)

   INVERTIR: un ! después de la dirección
     sed -n '2!p' f           todas MENOS la 2
     sed '/^PORT=/!d' f       borra todas menos la de PORT (deja solo esa)

   COMBINAR dirección y sustitución
     sed '/^\[db\]/,/^\[/ s/^host=.*/host=db02/' datos.ini
         cambia host= SOLO dentro de la sección [db]

La trampa de las direcciones por patrón: el patrón busca en TODA la línea, como grep.

   2026-11-24 10:00 [DEBUG] cargando módulos          ← nivel DEBUG
   2026-11-24 10:01 [INFO] modo DEBUG desactivado     ← nivel INFO, dice DEBUG

   sed '/DEBUG/d'     borra LAS DOS
   sed '/\[DEBUG\]/d' borra solo la primera: el nivel va entre corchetes, y eso es la
                      estructura del log (lección de grep, "anclar a la estructura")

Demo 3: p, -n y d, con la trampa del DEBUG.
EOF
}

TEORIA_TIT[4]="Editar en el lugar: -i, y lo que hace por dentro"
teoria_4() {
    cat <<'EOF'
Hasta acá sed solo IMPRIMIÓ. Para cambiar el archivo de verdad:

   sed -i 's/viejo/nuevo/' f         edita f "en el lugar"
   sed -i.bak 's/viejo/nuevo/' f     igual, y deja una copia de cómo estaba: f.bak

¿Por qué no  sed 's/…/' f > f ?  Por lo mismo que en sort (lección de sort): bash
vacía f con el > ANTES de que sed lo lea. Queda vacío, sin ningún error.

Lo que hace -i por dentro (y por qué importa)

   sed -i no escribe sobre el archivo. Hace esto:

      1. lee f y va escribiendo el resultado en un archivo TEMPORAL nuevo
      2. al terminar, renombra el temporal con el nombre f

   El nombre f pasa a apuntar a un archivo NUEVO, con OTRO inodo (lección de enlaces).
   El archivo viejo sigue existiendo si alguien más lo nombra. Con un enlace duro:

      $ ln f.txt duro.txt          dos nombres, el mismo inodo
      $ sed -i 's/hola/chau/' f.txt
      $ cat f.txt                  chau mundo        ← inodo nuevo
      $ cat duro.txt               hola mundo        ← el inodo viejo, sin cambios

   Los dos nombres ya no son el mismo archivo. Si esperabas que el cambio se viera
   por los dos, no pasa. (Con un enlace SIMBÓLICO, sed -i reemplaza el enlace por un
   archivo común, salvo que uses --follow-symlinks.)

El método seguro, siempre:

   1. la misma línea SIN -i, y mirás la salida
   2. mejor todavía: comparala con el original usando diff (lección de diff)
         sed 's#http://#https://#g' sitio.conf | diff sitio.conf -
         (el - le dice a diff "el segundo archivo es lo que te llega por stdin")
   3. recién ahí, -i  (o -i.bak si es un archivo importante)

   Si algo sale mal:  mv f.bak f  y volvés a como estaba.

Dos usos clásicos en la vida real:

   sed -i 's/^#PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
      descomenta y fija una opción de seguridad (con sudo, en la VM del Acto III)
   sed -i 's/\r$//' script.sh
      saca los finales de línea de Windows (lección de cut y tr): \r al final ($)

Demos 8 y 9: el inodo que cambia con -i, y probar antes con diff.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ sed 's/http/https/'   y aparecen httpss
    'http' está adentro de 'https': s agarra esas 4 letras y deja la s de antes.
    → buscá algo más específico: 's#http://#https://#g'

  ✘ sed 's/x/y/'   y en algunas líneas quedan x sin cambiar
    Sin g, s cambia solo la PRIMERA coincidencia de cada línea.
    → 's/x/y/g'

  ✘ sed 's/PORT=.*/PORT=8080/'   y cambian ADMIN_PORT, OTHER_PORT y EXPORT
    El patrón busca en cualquier parte de la línea.
    → anclá al principio: 's/^PORT=.*/PORT=8080/'

  ✘ sed '2p' f   y la línea 2 sale repetida
    sed imprime todo automáticamente, y p la imprime otra vez.
    → sed -n '2p' f

  ✘ sed '/DEBUG/d'   y desaparecen líneas que no eran de nivel DEBUG
    El patrón coincide también con el mensaje.
    → '/\[DEBUG\]/d'   (la estructura del log)

  ✘ sed 's/…/' f > f   y f queda vacío
    bash vacía f antes de que sed lo lea.
    → sed -i 's/…/' f

  ✘ sed -i   y el cambio no se ve por el enlace duro
    -i crea un archivo nuevo (otro inodo) y le pone el nombre.

  ✘ sed -E 's/(a)/\1/'  sin -E  y sed se queja de los paréntesis
    Sin -E, los grupos se escriben \( \).   → usá -E

  ✘ un -i que salió mal, sin respaldo
    → antes de un -i: la misma línea sin -i (o con | diff f -). En archivos
      importantes, -i.bak.

Machete:

  sed 's/a/b/' f          la primera de cada línea      s/a/b/g   todas
  sed 's#/x#/y#g' f       otro separador (para rutas)
  sed -E 's/(..)(..)/\2\1/' f     grupos            &   todo lo que coincidió
  sed -n '5p' f           la línea 5        sed -n '2,4p' f   de la 2 a la 4
  sed -n '/x/p' f         las que tienen x  sed '/x/d' f      todas menos esas
  sed -n '/^\[a\]/,/^\[b\]/p' f           un bloque entre dos patrones
  sed '/x/ s/a/b/' f      sustituir solo en las líneas con x
  sed -i 's/a/b/' f       en el lugar       sed -i.bak …      con respaldo
  sed 's/…/' f | diff f -                 ver qué cambiaría, antes del -i

Dónde leerlo:

  man sed    →  /-i     /-n     /-E     (corto: lista las opciones)
  info sed   →  el manual de verdad, con ejemplos. En info: n es la sección
                siguiente, q sale. Buscá "The s Command" y "Addresses".

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    printf '%s\n' "$SITIO" > sitio.conf
    printf '%s\n' "$ENV" > app.env
    printf '%s\n' "$LOGS" > app.log
    printf '%s\n' "$INI" > datos.ini
    printf '%s\n' 'Pérez, Ana' 'Gómez, Beto' 'Ruiz, Carla' > personas.txt
}

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="la primera, la segunda o todas"
DEMO_CMD[1]="echo banana | sed 's/a/A/'
echo banana | sed 's/a/A/2'
echo banana | sed 's/a/A/g'"
DEMO_TXT[1]="Sin nada al final, s cambia solo la primera coincidencia de CADA línea. Con un número,
solo esa (la segunda). Con g, todas."

DEMO_TIT[2]="otro separador para las rutas"
DEMO_CMD[2]="echo /usr/local/bin | sed 's/\\/usr\\/local/\\/opt/'
echo /usr/local/bin | sed 's#/usr/local#/opt#'"
DEMO_TXT[2]="Mismo resultado. Con / de separador hay que escapar cada barra de la ruta (\\/); con #
no hace falta. sed toma como separador el carácter que va justo después de la s."

DEMO_TIT[3]="elegir líneas: p, -n y d"
DEMO_CMD[3]="sed -n '2,3p' app.log
sed -n '/ERROR/p' app.log
sed '/DEBUG/d' app.log
sed '/\\[DEBUG\\]/d' app.log"
DEMO_TXT[3]="-n con p: solo las líneas que pediste. Fijate el tercero: borró también la línea INFO
que dice 'modo DEBUG' en el mensaje. El cuarto busca [DEBUG] con los corchetes (la
estructura del log) y borra solo las de nivel DEBUG."

DEMO_TIT[4]="anclar"
DEMO_CMD[4]="sed 's/PORT=.*/PORT=9/' app.env
sed 's/^PORT=.*/PORT=9/' app.env"
DEMO_TXT[4]="Sin ^, cambiaron ADMIN_PORT, OTHER_PORT y hasta EXPORT, que adentro tiene 'PORT='
(EX-PORT=): quedó EXPORT=9. Con ^PORT=, solo la línea que EMPIEZA así. El comentario
'# PORT del servicio' se salvó en los dos casos: después de PORT tiene un espacio."

DEMO_TIT[5]="grupos y &"
DEMO_CMD[5]="echo 'Pérez, Ana' | sed -E 's/^([^,]+), (.+)\$/\\2 \\1/'
echo 'el puerto 42' | sed -E 's/[0-9]+/[&]/'
echo 'pérez ñandú' | sed 's/.*/\\U&/'"
DEMO_TXT[5]="\\1 y \\2 son lo que capturó cada par de paréntesis: el apellido y el nombre, que se
reescriben al revés. & es todo lo que coincidió. \\U pasa a mayúsculas, y a diferencia
de tr, con la é y la ñ incluidas."

DEMO_TIT[6]="por dentro: el ciclo de sed"
DEMO_CMD[6]="printf 'uno\ndos\n' | sed 'p'
printf 'uno\ndos\n' | sed -n 'p'
printf 'uno\ndos\n' | sed -n '2p'"
DEMO_TXT[6]="Con 'p' cada línea sale dos veces: la que imprimió p y la que sed imprime solo al
final de cada ciclo. -n apaga esa impresión automática: con -n 'p' sale una vez, y
con -n '2p' solo la línea 2."

DEMO_TIT[7]="por dentro: el httpss, visto"
DEMO_CMD[7]="echo 'https://pagos' | sed 's/http/[&]/'
echo 'https://pagos' | sed 's/http/https/'
echo 'http://web https://pagos' | sed 's#http://#[&]#g'"
DEMO_TXT[7]="El primero marca con corchetes lo que s 'agarró': [http], y la s que ya estaba queda
afuera, después. Por eso al reemplazar por https queda httpss. Con 'http://' el
patrón solo coincide en la dirección que de verdad es http."

DEMO_TIT[8]="por dentro: -i crea un archivo nuevo"
DEMO_CMD[8]="echo 'hola mundo' > f.txt
ln f.txt duro.txt
ls -i f.txt duro.txt
sed -i 's/hola/chau/' f.txt
ls -i f.txt duro.txt
cat f.txt duro.txt"
DEMO_TXT[8]="Antes del -i, f.txt y duro.txt tienen el mismo inodo: son el mismo archivo. sed -i
escribió el resultado en un archivo nuevo y le puso el nombre f.txt: f.txt tiene otro
inodo, y duro.txt sigue nombrando al viejo, que todavía dice 'hola mundo'."

DEMO_TIT[9]="probar antes, con diff"
DEMO_CMD[9]="sed 's#http://#https://#g' sitio.conf | diff sitio.conf -
sed 's/http/https/g' sitio.conf | diff sitio.conf -"
DEMO_TXT[9]="diff compara el archivo con lo que sed IMPRIMIRÍA (el - es 'lo que llega por
stdin'). El primero cambia solo las direcciones http://. El segundo muestra el
desastre ANTES de hacerlo: httpss y la palabra 'http' de la nota también cambiada.
Nada se tocó: sin -i, sed solo imprime."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=respuesta
PASO_TXT[1]="Probá SIN -i (solo en pantalla):  sed 's/http/https/' sitio.conf
¿Cómo quedó la línea que empieza con seguro= ?"
PASO_RESP[1]='seguro=httpss://pagos.ejemplo.com|httpss://pagos.ejemplo.com'
PASO_AYUDA[1]="Corrélo tal cual y buscá esa línea en la salida (o agregale | grep seguro)."
PASO_AYUDA2[1]="En cada línea, s busca la PRIMERA aparición de 'http', de izquierda a derecha.
En 'seguro=https://…' las letras h-t-t-p están al principio de https. s reemplaza esas
cuatro letras por 'https', y la s que venía después sigue ahí. Fijate qué queda."
PASO_SOL[1]="sed 's/http/https/' sitio.conf | grep '^seguro='"
PASO_OK[1]="httpss: el patrón 'http' también está ADENTRO de 'https'. s agarró esas 4 letras,
las cambió por 'https', y la s de antes quedó atrás.
Si lo hacías con -i, rompías la única dirección que ya estaba bien, sin ningún aviso.
Por eso hay que buscar algo más específico (http://, que no está adentro de https://)
y probar siempre sin -i primero."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="Ahora con el patrón específico y SIN la g:  sed 's#http://#https://#' sitio.conf
En la línea espejo= hay dos direcciones. ¿Cuántas quedaron con https?"
PASO_RESP[2]='1|una'
PASO_AYUDA[2]="Corrélo y mirá la línea espejo=."
PASO_AYUDA2[2]="s cambia la PRIMERA coincidencia de cada línea y pasa a la línea siguiente. En
'espejo=http://a.com http://b.com' hay dos coincidencias: la primera cambia, ¿y la
segunda?"
PASO_SOL[2]="sed 's#http://#https://#' sitio.conf | grep '^espejo=' | grep -o 'https://' | wc -l"
PASO_OK[2]="Una: sin g, sed cambia solo la primera de cada línea. La segunda dirección de
espejo= quedó con http://.
Es fácil no darse cuenta, porque en las otras líneas hay una sola dirección y ahí
funciona perfecto.
La g (global) dice 'todas las de la línea'. Es lo que falta en el paso siguiente."

PASO_TXT[3]="Editando sitio.conf EN EL LUGAR, cambiá TODAS las direcciones http:// por https://.
Las que ya son https:// y la palabra http suelta tienen que quedar igual."
PASO_AYUDA[3]="Juntá lo de los dos pasos anteriores (patrón específico + g) y agregá la opción de
editar en el lugar."
PASO_AYUDA2[3]="Tres piezas: 'http://' como VIEJO (específico: no está adentro de https:// ni en
la palabra http suelta), la g al final para todas las de la línea, y -i para que sed
escriba el resultado en el archivo en vez de la pantalla. Probalo primero sin -i:
sed 's#…#…#g' sitio.conf | diff sitio.conf -"
PASO_SOL[3]="sed -i 's#http://#https://#g' sitio.conf"
PASO_OK[3]="Todas las direcciones http:// pasaron a https://, la que ya era https:// quedó igual,
y la palabra 'http' de la nota también.
-i hizo que sed escribiera el resultado en el archivo (en realidad, en un archivo
nuevo con el mismo nombre: parte 4).
Antes de un -i en serio, siempre la misma línea sin -i, mirando la salida o con
| diff sitio.conf - (demo 9)."
verificar_3() { check_contenido "sitio.conf quedó con https:// en todas las direcciones" sitio.conf "$SITIO_OK"$'\n'; }

PASO_TXT[4]="En app.env (editándolo en el lugar), cambiá el valor de la variable PORT a 8080.
Solo PORT: ni ADMIN_PORT, ni OTHER_PORT, ni EXPORT, ni el comentario."
PASO_AYUDA[4]="Anclá al principio de la línea (^) y reemplazá todo lo que viene después del =
(.*)."
PASO_AYUDA2[4]="'PORT=' aparece en tres líneas: PORT=, ADMIN_PORT= y OTHER_PORT=. Lo que
distingue a la tuya es que EMPIEZA con PORT=: con ^ adelante, solo coincide ahí. Y .*
después del = agarra todo el valor viejo, sea cual sea, para reemplazar la línea
entera por PORT=8080."
PASO_SOL[4]="sed -i 's/^PORT=.*/PORT=8080/' app.env"
PASO_OK[4]="Solo cambió PORT. ^PORT= coincide si la línea EMPIEZA así: el comentario '# PORT…' y
ADMIN_PORT quedan a salvo.
Sin el ^, ADMIN_PORT, OTHER_PORT y hasta EXPORT (EX-PORT=) también cambiaban (demo
4): una configuración rota, sin errores.
El .* hizo que no importe cuál era el valor anterior: reemplazaste la línea entera."
verificar_4() { check_contenido "app.env tiene PORT=8080 y el resto igual" app.env "${ENV/PORT=3000/PORT=8080}"$'\n'; }

PASO_TXT[5]="Generá sin-debug.log con el contenido de app.log SIN las líneas de nivel [DEBUG].
Ojo: hay una línea INFO que dice DEBUG en el mensaje, y esa se queda. app.log no se
toca."
PASO_AYUDA[5]="El comando d borra las líneas que coinciden. El nivel está entre corchetes, y los
corchetes en una regex hay que escaparlos: \\[DEBUG\\]."
PASO_AYUDA2[5]="Una dirección /patrón/ con el comando d: las líneas que coinciden se tiran sin
imprimir, y las demás salen por stdout (que mandás a sin-debug.log con >). Si el
patrón es solo DEBUG, también coincide con el mensaje de la línea INFO. Con los
corchetes coincide solo con el nivel, pero en una regex [ ] es un conjunto: \\[ y \\]
son los corchetes de verdad."
PASO_SOL[5]="sed '/\\[DEBUG\\]/d' app.log > sin-debug.log"
PASO_OK[5]="Se fueron las dos líneas de nivel DEBUG, y quedó la INFO que dice 'modo DEBUG'.
Buscar '[DEBUG]' con corchetes es anclarse a la estructura del log, como con el 404 en
grep.
Sin -i, app.log quedó intacto: sed solo leyó el archivo y escribió el resultado en
otro."
verificar_5() {
    check_contenido "sin-debug.log no tiene las líneas [DEBUG]" sin-debug.log "$(grep -v '\[DEBUG\]' <<< "$LOGS")"$'\n'
    check_contenido "app.log quedó igual" app.log "$LOGS"$'\n'
}

PASO_TXT[6]="Guardá en lineas.txt las líneas 2 a 4 (incluidas) de app.log."
PASO_AYUDA[6]="-n para que no imprima todo, una dirección con un rango y el comando p."
PASO_AYUDA2[6]="La dirección '2,4' son las líneas de la 2 a la 4. El comando p las imprime. Pero
sed imprime TODAS las líneas solo, al final de cada ciclo: sin -n, te salían todas
(y las 2 a 4, dos veces). Con -n solo sale lo que imprime p."
PASO_SOL[6]="sed -n '2,4p' app.log > lineas.txt"
PASO_OK[6]="Las líneas 2, 3 y 4, una vez cada una.
-n apagó la impresión automática y p imprimió solo las del rango.
sed -n 'N,Mp' es el 'mostrame de la línea N a la M'. head -n 4 | tail -n 3 también
llega, pero hay que hacer la cuenta."
verificar_6() { check_contenido "lineas.txt tiene las líneas 2 a 4" lineas.txt "$(sed -n '2,4p' <<< "$LOGS")"$'\n'; }

PASO_TIPO[7]=respuesta
PASO_TXT[7]="¿Cuántas líneas imprime  sed '2p' app.log  (SIN -n)?"
PASO_RESP[7]='7|siete'
PASO_AYUDA[7]="Probalo con | wc -l. app.log tiene 6 líneas."
PASO_AYUDA2[7]="Seguí el ciclo de sed con las 6 líneas: cada una se imprime sola al final de su
ciclo (eso son 6). Y en el ciclo de la línea 2, el comando p la imprime una vez más."
PASO_SOL[7]="sed '2p' app.log | wc -l"
PASO_OK[7]="7: sed imprimió las 6 líneas automáticamente, y p imprimió la 2 una vez más.
Por eso p casi siempre va con -n: si no, la línea que querías ver sale repetida en el
medio de todo el archivo.
Es la consecuencia más visible del ciclo de sed (demo 6)."

PASO_TXT[8]="Guardá en seccion.txt las líneas de datos.ini desde la que dice [db] hasta la que
dice [cache], las dos incluidas."
PASO_AYUDA[8]="Una dirección puede ser un rango entre dos patrones: /desde/,/hasta/. Escapá los
corchetes y usá -n con p."
PASO_AYUDA2[8]="sed empieza a imprimir en la primera línea que coincide con el patrón 'desde' y
sigue línea por línea hasta la siguiente que coincide con 'hasta', incluida. No
importa en qué número de línea estén. Los patrones van anclados (^) y con los
corchetes escapados: /^\\[db\\]/"
PASO_SOL[8]="sed -n '/^\\[db\\]/,/^\\[cache\\]/p' datos.ini > seccion.txt"
PASO_OK[8]="De [db] a [cache], con host y puerto en el medio.
Los rangos por patrón sacan un bloque de una configuración sin saber en qué número de
línea está: si mañana alguien agrega líneas arriba, el comando sigue funcionando.
Sin el ^, un comentario que dijera '[db]' en el medio de una línea también abría el
rango."
verificar_8() { check_contenido "seccion.txt va de [db] a [cache]" seccion.txt $'[db]\nhost=db01\npuerto=5432\n[cache]\n'; }

PASO_TXT[9]="personas.txt tiene 'Apellido, Nombre'. Guardá en invertido.txt cada persona como
'Nombre Apellido' (sin coma), en el mismo orden."
PASO_AYUDA[9]="sed -E con dos grupos: ([^,]+) captura todo hasta la coma, después ', ' y (.+)
el resto. En el reemplazo, \\2 \\1."
PASO_AYUDA2[9]="Los paréntesis en VIEJO 'guardan' lo que coincidió, numerado: el primer par es
\\1 y el segundo \\2. [^,]+ es 'uno o más caracteres que no sean coma': el apellido. La
coma y el espacio quedan afuera de los grupos (se pierden), y (.+) agarra el nombre.
En NUEVO los escribís en el orden que quieras."
PASO_SOL[9]="sed -E 's/^([^,]+), (.+)\$/\\2 \\1/' personas.txt > invertido.txt"
PASO_OK[9]="Ana Pérez, Beto Gómez y Carla Ruiz. Cada grupo guardó un pedazo, y el reemplazo los
escribió al revés.
La coma y el espacio no estaban en ningún grupo: por eso desaparecieron.
Sin -E, los paréntesis son caracteres comunes y había que escribir \\( \\). Los grupos
son la herramienta para reordenar campos sin awk."
verificar_9() { check_contenido "invertido.txt tiene 'Nombre Apellido'" invertido.txt $'Ana Pérez\nBeto Gómez\nCarla Ruiz\n'; }

PASO_TXT[10]="Comentá la línea EXPORT=si de app.env (agregale un # al principio), editando en el
lugar pero dejando una copia de respaldo app.env.bak con cómo estaba antes."
PASO_AYUDA[10]="-i acepta un sufijo pegado: -i.bak. Y para comentar: reemplazá ^EXPORT= por
#EXPORT=."
PASO_AYUDA2[10]="Con -i.bak, antes de reemplazar app.env sed guarda el original como app.env.bak
(el sufijo va pegado a la -i, sin espacio). Para comentar una línea, se sustituye su
principio: ^EXPORT= pasa a ser #EXPORT=, y el resto de la línea queda igual."
PASO_SOL[10]="sed -i.bak 's/^EXPORT=/#EXPORT=/' app.env"
PASO_OK[10]="EXPORT quedó comentado, y app.env.bak tiene el archivo como estaba antes.
-i.bak es tu red de seguridad: si algo sale mal, mv app.env.bak app.env y listo.
Ojo con el espacio: -i .bak (separado) en GNU sed no es un sufijo: .bak pasa a ser el
programa de sed, y da error."
verificar_10() {
    local antes=${ENV/PORT=3000/PORT=8080}
    check_contenido "app.env tiene EXPORT comentado" app.env "${antes/EXPORT=si/#EXPORT=si}"$'\n'
    check_contenido "app.env.bak tiene cómo estaba antes" app.env.bak "$antes"$'\n'
}

PASO_TIPO[11]=respuesta
PASO_TXT[11]="Por dentro de -i. Corré estos dos comandos:
    ln -f app.log copia-dura.log
    sed -i 's/arranque/inicio/' app.log
(el primero crea un ENLACE DURO: dos nombres para un archivo, lección de enlaces).
¿copia-dura.log dice 'arranque' o 'inicio'?"
PASO_RESP[11]='arranque'
PASO_AYUDA[11]="Corrélos y mirá con  grep arranque copia-dura.log . Después compará los inodos
con ls -i app.log copia-dura.log."
PASO_AYUDA2[11]="sed -i no escribe sobre el archivo: escribe el resultado en un archivo NUEVO y
después le pone el nombre app.log. Ese nombre pasa a apuntar a otro inodo. ¿Y a qué
inodo apunta todavía copia-dura.log?"
PASO_SOL[11]="ln -f app.log copia-dura.log; sed -i 's/arranque/inicio/' app.log; grep -q arranque copia-dura.log && echo arranque || echo inicio"
PASO_OK[11]="'arranque': copia-dura.log quedó con el contenido viejo.
sed -i escribió el resultado en un archivo nuevo y le puso el nombre app.log, así que
app.log ahora es OTRO inodo (ls -i lo muestra). copia-dura.log sigue nombrando al
inodo de antes, que nadie tocó.
Si esperabas que un cambio con sed -i se viera por todos los nombres de un archivo,
no pasa: el enlace duro se 'separa'. La lección de enlaces y esta, juntas."

cierre() {
    cat <<'EOF'
  1. ¿Por qué  s/http/https/  rompe las direcciones que ya eran https?
  2. ¿Para qué sirve la g al final de s///?
  3. ¿Por qué  sed '2p'  imprime la línea 2 dos veces? ¿Qué agrega -n?
  4. ¿Qué cambia entre  s/PORT=/  y  s/^PORT=/ ?
  5. ¿Qué hace sed -i por dentro, y por qué después de usarlo un enlace duro queda con
     el contenido viejo?
EOF
}
