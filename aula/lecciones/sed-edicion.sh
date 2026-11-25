# Lección del Aula · sed (desbloquea el átomo "sed-edicion")
LECCION_ID=sed-edicion
LECCION_TITULO="sed: buscar, reemplazar y editar en el lugar"
LECCION_ATOMO=sed-edicion
LECCION_MINUTOS=35
LECCION_COMANDOS="sed"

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

teoria() {
    cat <<'EOF'
sed ("stream editor") lee un texto línea por línea, le aplica comandos y lo imprime. Es la
forma de editar archivos SIN abrir un editor: ideal para scripts y para cambiar una
línea de una config en 100 servidores.

El comando estrella, sustituir:
  sed 's/VIEJO/NUEVO/' archivo       reemplaza la PRIMERA coincidencia de cada línea
  sed 's/VIEJO/NUEVO/g' archivo      g = TODAS las de cada línea
  sed 's#/usr/local#/opt#' archivo   el separador puede ser otro (cómodo con rutas)
  VIEJO es una regex (como en grep): ^ $ . [ ] * funcionan igual.

Por defecto sed IMPRIME el resultado y NO toca el archivo:
  -i               edita el archivo en el lugar        -i.bak  y deja una copia .bak
  -n               no imprime nada salvo lo que pidas con p
  -E               regex extendida: grupos ( ) y + ? sin barras

Direcciones (a qué líneas aplicar el comando):
  sed -n '5p'              solo la línea 5        sed -n '2,4p'   de la 2 a la 4
  sed -n '$p'              la última              sed -n '/ERROR/p'  las que coinciden
  sed '/DEBUG/d'           BORRA las que coinciden (d = delete)
  sed -n '/^\[db\]/,/^\[cache\]/p'   desde una línea que coincide hasta otra

Grupos (con -E): lo que capturás entre ( ) lo reusás con \1, \2; & es toda la coincidencia
  sed -E 's/^([^,]+), (.+)$/\2 \1/'   "Pérez, Ana" → "Ana Pérez"

⚠ Anclá siempre que puedas: 's/PORT=/…/' también cambia ADMIN_PORT=. Con ^PORT= no.
⚠ 's/http/https/' convierte https en httpss. Buscá lo más específico: http://
⚠ Probá SIEMPRE sin -i primero, mirando la salida.

Dónde leerlo:  man sed → /-i,  /-n,  /-E      info sed (más completo)
EOF
}

preparar() {
    printf '%s\n' "$SITIO" > sitio.conf
    printf '%s\n' "$ENV" > app.env
    printf '%s\n' "$LOGS" > app.log
    printf '%s\n' "$INI" > datos.ini
    printf '%s\n' 'Pérez, Ana' 'Gómez, Beto' 'Ruiz, Carla' > personas.txt
}

DEMO_TIT[1]="la primera o todas"
DEMO_CMD[1]="echo banana | sed 's/a/A/'
echo banana | sed 's/a/A/g'"
DEMO_TXT[1]="Sin g, solo la primera coincidencia de CADA línea."

DEMO_TIT[2]="otro separador para las rutas"
DEMO_CMD[2]="echo /usr/local/bin | sed 's/\\/usr\\/local/\\/opt/'
echo /usr/local/bin | sed 's#/usr/local#/opt#'"
DEMO_TXT[2]="Mismo resultado. Con # no hace falta escapar cada barra."

DEMO_TIT[3]="elegir líneas: p, -n y d"
DEMO_CMD[3]="sed -n '2,3p' app.log
sed -n '/ERROR/p' app.log
sed '/DEBUG/d' app.log"
DEMO_TXT[3]="Fijate el último: borró también la línea INFO que dice 'modo DEBUG'. El patrón tiene que ser más preciso."

DEMO_TIT[4]="anclar"
DEMO_CMD[4]="sed 's/PORT=.*/PORT=9/' app.env
sed 's/^PORT=.*/PORT=9/' app.env"
DEMO_TXT[4]="Sin ^, cambió ADMIN_PORT y OTHER_PORT. Con ^PORT=, solo la variable que querías."

DEMO_TIT[5]="grupos y &"
DEMO_CMD[5]="echo 'Pérez, Ana' | sed -E 's/^([^,]+), (.+)\$/\\2 \\1/'
echo 'el puerto 42' | sed -E 's/[0-9]+/[&]/'"
DEMO_TXT[5]="\\1 y \\2 son lo que capturaron los paréntesis. & es todo lo que coincidió."

PASO_TIPO[1]=respuesta
PASO_TXT[1]="Probá SIN -i (solo en pantalla):  sed 's/http/https/' sitio.conf
¿Cómo quedó la línea que empieza con seguro= ?"
PASO_RESP[1]='seguro=httpss://pagos.ejemplo.com|httpss://pagos.ejemplo.com'
PASO_AYUDA[1]="Corrélo tal cual y buscá esa línea en la salida (o agregale | grep seguro)."
PASO_SOL[1]="sed 's/http/https/' sitio.conf | grep '^seguro='"
PASO_OK[1]="httpss: el patrón 'http' también está adentro de 'https'. Por eso hay que buscar algo más específico."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="Ahora con el patrón específico y SIN la g:  sed 's#http://#https://#' sitio.conf
En la línea espejo= hay dos direcciones. ¿Cuántas quedaron con https?"
PASO_RESP[2]='1|una'
PASO_AYUDA[2]="Corrélo y mirá la línea espejo=."
PASO_SOL[2]="sed 's#http://#https://#' sitio.conf | grep '^espejo=' | grep -o 'https://' | wc -l"
PASO_OK[2]="Sin g, sed cambia solo la primera de cada línea."

PASO_TXT[3]="Editando sitio.conf EN EL LUGAR, cambiá TODAS las direcciones http:// por https://. Las que
ya son https:// y la palabra http suelta tienen que quedar igual."
PASO_AYUDA[3]="Juntá lo de los dos pasos anteriores (patrón específico + g) y agregá la opción de editar
en el lugar."
PASO_SOL[3]="sed -i 's#http://#https://#g' sitio.conf"
PASO_OK[3]="Antes de un -i en serio, siempre la misma línea sin -i para mirar el resultado."
verificar_3() { check_contenido "sitio.conf quedó con https:// en todas las direcciones" sitio.conf "$SITIO_OK"$'\n'; }

PASO_TXT[4]="En app.env (editándolo en el lugar), cambiá el valor de la variable PORT a 8080. Solo PORT:
ni ADMIN_PORT, ni OTHER_PORT, ni EXPORT, ni el comentario."
PASO_AYUDA[4]="Anclá al principio de la línea (^) y reemplazá todo lo que viene después del = (.*)."
PASO_SOL[4]="sed -i 's/^PORT=.*/PORT=8080/' app.env"
PASO_OK[4]="^PORT= solo coincide si la línea EMPIEZA así. El comentario '# PORT…' y ADMIN_PORT quedan a salvo."
verificar_4() { check_contenido "app.env tiene PORT=8080 y el resto igual" app.env "${ENV/PORT=3000/PORT=8080}"$'\n'; }

PASO_TXT[5]="Generá sin-debug.log con el contenido de app.log SIN las líneas de nivel [DEBUG]. Ojo: hay
una línea INFO que dice DEBUG en el mensaje, y esa se queda. app.log no se toca."
PASO_AYUDA[5]="El comando d borra las líneas que coinciden. El nivel está entre corchetes, y los corchetes
en una regex hay que escaparlos: \\[DEBUG\\]."
PASO_SOL[5]="sed '/\\[DEBUG\\]/d' app.log > sin-debug.log"
PASO_OK[5]="Buscar '[DEBUG]' con corchetes es anclarse a la estructura del log, como con el 404 en grep."
verificar_5() {
    check_contenido "sin-debug.log no tiene las líneas [DEBUG]" sin-debug.log "$(grep -v '\[DEBUG\]' <<< "$LOGS")"$'\n'
    check_contenido "app.log quedó igual" app.log "$LOGS"$'\n'
}

PASO_TXT[6]="Guardá en lineas.txt las líneas 2 a 4 (incluidas) de app.log."
PASO_AYUDA[6]="-n para que no imprima todo, una dirección con un rango y el comando p."
PASO_SOL[6]="sed -n '2,4p' app.log > lineas.txt"
PASO_OK[6]="sed -n 'N,Mp' es el 'mostrame de la línea N a la M'. head + tail también llegan, pero con más vueltas."
verificar_6() { check_contenido "lineas.txt tiene las líneas 2 a 4" lineas.txt "$(sed -n '2,4p' <<< "$LOGS")"$'\n'; }

PASO_TIPO[7]=respuesta
PASO_TXT[7]="¿Cuántas líneas imprime  sed '2p' app.log  (SIN -n)?"
PASO_RESP[7]='7|siete'
PASO_AYUDA[7]="Probalo con | wc -l. app.log tiene 6 líneas."
PASO_SOL[7]="sed '2p' app.log | wc -l"
PASO_OK[7]="7: sed imprime todas igual, y p imprime la 2 una vez más. Por eso p casi siempre va con -n."

PASO_TXT[8]="Guardá en seccion.txt las líneas de datos.ini desde la que dice [db] hasta la que dice
[cache], las dos incluidas."
PASO_AYUDA[8]="Una dirección puede ser un rango entre dos patrones: /desde/,/hasta/. Escapá los corchetes
y usá -n con p."
PASO_SOL[8]="sed -n '/^\\[db\\]/,/^\\[cache\\]/p' datos.ini > seccion.txt"
PASO_OK[8]="Rangos por patrón: así sacás un bloque de una config sin saber en qué número de línea está."
verificar_8() { check_contenido "seccion.txt va de [db] a [cache]" seccion.txt $'[db]\nhost=db01\npuerto=5432\n[cache]\n'; }

PASO_TXT[9]="personas.txt tiene 'Apellido, Nombre'. Guardá en invertido.txt cada persona como
'Nombre Apellido' (sin coma), en el mismo orden."
PASO_AYUDA[9]="sed -E con dos grupos: ([^,]+) captura todo hasta la coma, después ', ' y (.+) el resto.
En el reemplazo, \\2 \\1."
PASO_SOL[9]="sed -E 's/^([^,]+), (.+)\$/\\2 \\1/' personas.txt > invertido.txt"
PASO_OK[9]="Los grupos son la herramienta para reordenar campos sin awk."
verificar_9() { check_contenido "invertido.txt tiene 'Nombre Apellido'" invertido.txt $'Ana Pérez\nBeto Gómez\nCarla Ruiz\n'; }

PASO_TXT[10]="Comentá la línea EXPORT=si de app.env (agregale un # al principio), editando en el lugar
pero dejando una copia de respaldo app.env.bak con cómo estaba antes."
PASO_AYUDA[10]="-i acepta un sufijo pegado: -i.bak. Y para comentar: reemplazá ^EXPORT= por #EXPORT=."
PASO_SOL[10]="sed -i.bak 's/^EXPORT=/#EXPORT=/' app.env"
PASO_OK[10]="-i.bak es tu red de seguridad: si algo sale mal, mv app.env.bak app.env."
verificar_10() {
    local antes=${ENV/PORT=3000/PORT=8080}
    check_contenido "app.env tiene EXPORT comentado" app.env "${antes/EXPORT=si/#EXPORT=si}"$'\n'
    check_contenido "app.env.bak tiene cómo estaba antes" app.env.bak "$antes"$'\n'
}

cierre() {
    cat <<'EOF'
  1. ¿Por qué  s/http/https/  rompe las direcciones que ya eran https?
  2. ¿Para qué sirve la g al final de s///?
  3. ¿Por qué  sed '2p'  imprime la línea 2 dos veces? ¿Qué agrega -n?
  4. ¿Qué cambia entre  s/PORT=/  y  s/^PORT=/ ?
EOF
}
