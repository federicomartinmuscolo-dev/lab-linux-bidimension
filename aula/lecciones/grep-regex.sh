# Lección del Aula · grep y expresiones regulares (desbloquea el átomo "grep-regex")
LECCION_ID=grep-regex
LECCION_TITULO="grep y expresiones regulares"
LECCION_ATOMO=grep-regex
LECCION_MINUTOS=35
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

teoria() {
    cat <<'EOF'
grep imprime las líneas que coinciden con un PATRÓN. El patrón es una expresión
regular (regex): un mini-lenguaje para describir texto.

  grep PATRÓN archivo        grep 'error' app.log
  cmd | grep PATRÓN          también filtra lo que le llega por un pipe

Opciones de todos los días:
  -i  ignora mayúsculas      -v  invierte: las que NO coinciden
  -c  CUENTA líneas          -n  muestra el número de línea
  -o  solo la parte que coincide, una por renglón
  -w  el patrón como palabra completa (root sí, chroot no)
  -E  regex extendida (la cómoda)   -F  texto fijo, sin regex
  -r  busca en carpetas      -l  solo los nombres de archivo

Lo básico de las regex (con -E):
  .        CUALQUIER carácter (un punto literal: \.  o  [.])
  ^  $     principio y fin de línea:   '^#'  líneas que empiezan con #
  [abc] [0-9] [^0-9]   uno del conjunto / uno que NO esté
  [[:digit:]] [[:alpha:]] [[:space:]]   clases POSIX (space incluye el tab)
  *  +  ?  cero o más / uno o más / cero o uno del anterior
  {2,}     dos o más del anterior          (a|b)   a o b
Sin -E (regex básica) +, ?, |, ( ) y { } necesitan barra: \+  \|  \{2,\}

⚠ Las comillas simples alrededor del patrón son obligatorias en la práctica: si no,
  bash puede interpretar * [ ] $ | antes que grep.
⚠ -c cuenta LÍNEAS, no coincidencias. Para contar coincidencias: grep -o … | wc -l
⚠ En logs, anclá a la ESTRUCTURA: el 404 del código está entre comillas y espacios
  ('" 404 '); un 404 suelto puede ser una ruta o una cantidad de bytes.

Dónde leerlo:  man grep → /-w,  /-o,  /-v    y   /^REGULAR EXPRESSIONS
EOF
}

preparar() {
    printf '%s\n' "$ACCESO" > acceso.log
    printf '%s\n' "$USUARIOS" > usuarios.txt
    printf '%s\n' "$CONTACTOS" > contactos.txt
    printf '%s\n' "$CONF" > app.conf
}

DEMO_TIT[1]="el número suelto contra la estructura"
DEMO_CMD[1]="grep 404 acceso.log
grep '\" 404 ' acceso.log"
DEMO_TXT[1]="El primero trajo /api/404 (una ruta) y una línea donde 404 son los bytes. El segundo ancla el
código entre la comilla y un espacio: solo los 404 de verdad."

DEMO_TIT[2]="el punto es cualquier carácter"
DEMO_CMD[2]="echo 'a1b axb a.b' | grep -o 'a.b'
echo 'a1b axb a.b' | grep -o 'a\.b'"
DEMO_TXT[2]="'a.b' encontró las tres. Con \\. el punto es literal."

DEMO_TIT[3]="-w y -i"
DEMO_CMD[3]='grep root usuarios.txt
grep -w root usuarios.txt
grep -iw root usuarios.txt'
DEMO_TXT[3]="Sin -w, root aparece adentro de chrootuser y groot. Con -w solo como palabra. -i suma Root."

DEMO_TIT[4]="-o: solo lo que coincide"
DEMO_CMD[4]="grep -oE '^[0-9.]+' acceso.log | head -n 3
grep -oE '[a-z._-]+@[a-z.-]+' contactos.txt"
DEMO_TXT[4]="-o recorta: cada coincidencia en su renglón. Así se extraen IPs, emails o números de un texto."

DEMO_TIT[5]="sacar comentarios y líneas vacías"
DEMO_CMD[5]="grep -v '^#' app.conf
grep -vE '^[[:space:]]*(#|\$)' app.conf"
DEMO_TXT[5]="El primero deja pasar la línea vacía y el comentario con sangría. El segundo acepta espacios
antes del #, y la alternativa \$ (línea que termina enseguida) descarta las vacías."

PASO_TIPO[1]=uso
PASO_TXT[1]="Mostrá las líneas de acceso.log que tienen el texto POST."
PASO_USO[1]='grep .*POST'
PASO_AYUDA[1]="grep PATRÓN ARCHIVO, con el patrón entre comillas simples."
PASO_SOL[1]="grep 'POST' acceso.log"
PASO_OK[1]="Dos pedidos POST a /login. grep distingue mayúsculas: 'post' no habría encontrado nada."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="¿Cuántas líneas de acceso.log contienen el texto 404 en CUALQUIER parte?"
PASO_RESP[2]='4'
PASO_AYUDA[2]="grep tiene una opción que cuenta las líneas que coinciden."
PASO_SOL[2]='grep -c 404 acceso.log'
PASO_OK[2]="4… pero ¿son todos códigos 404? Mirá las líneas sin -c antes de seguir."

PASO_TIPO[3]=respuesta
PASO_TXT[3]="¿Cuántos pedidos de acceso.log tienen CÓDIGO de respuesta 404? (el código va después del
pedido entre comillas: \"GET /x\" 404 …)"
PASO_RESP[3]='3'
PASO_AYUDA[3]="El número suelto también aparece en una ruta y en los bytes. Anclá el patrón a lo que hay
alrededor del código: la comilla de cierre y un espacio antes, un espacio después."
PASO_SOL[3]="grep -c '\" 404 ' acceso.log"
PASO_OK[3]="Anclar a la estructura es LA técnica para leer logs sin falsos positivos."

PASO_TIPO[4]=respuesta
PASO_TXT[4]="¿Cuántas líneas de usuarios.txt contienen root, SIN importar mayúsculas y aunque sea
dentro de otra palabra?"
PASO_RESP[4]='4'
PASO_AYUDA[4]="Contar + ignorar mayúsculas: dos opciones juntas."
PASO_SOL[4]='grep -ic root usuarios.txt'
PASO_OK[4]="root, chrootuser, groot y Root. Ahora vas a afinar."

PASO_TXT[5]="Guardá en root.txt las líneas de usuarios.txt que mencionan root en minúsculas y como
PALABRA completa (chrootuser y groot no cuentan)."
PASO_AYUDA[5]="Hay una opción de palabra completa. Sin -i, Root con mayúscula queda afuera solo."
PASO_SOL[5]='grep -w root usuarios.txt > root.txt'
PASO_OK[5]="-w exige que antes y después no haya letra, número ni _. Es lo que querés para nombres de usuario."
verificar_5() { check_contenido "root.txt tiene solo la línea de root" root.txt "$(head -n1 <<< "$USUARIOS")"$'\n'; }

PASO_TXT[6]="Guardá en ips.txt las IPs que recibieron algún código 500 o 503, una por línea, sin repetir."
PASO_AYUDA[6]="Tres piezas: un grep -E con el código anclado ('\" 50[03] '), algo que recorte la IP del
principio (grep -oE '^[0-9.]+' o cut -d' ' -f1) y sort -u para no repetir."
PASO_SOL[6]="grep -E '\" 50[03] ' acceso.log | grep -oE '^[0-9.]+' | sort -u > ips.txt"
PASO_OK[6]="Ojo con /api/500 y con los 500 bytes de 10.0.0.7: sin anclar, se te colaba."
verificar_6() {
    check_conjunto "ips.txt tiene las IPs con 500 o 503" ips.txt $'10.0.0.4\n10.0.0.8'
    check_eq "sin repetir" 2 "$(grep -c . ips.txt 2>/dev/null)"
}

PASO_TIPO[7]=respuesta
PASO_TXT[7]="¿En qué número de línea de acceso.log está el pedido a /admin?"
PASO_RESP[7]='3'
PASO_AYUDA[7]="grep tiene una opción que antepone el número de línea."
PASO_SOL[7]="grep -n '/admin' acceso.log | cut -d: -f1"
PASO_OK[7]="-n es clave para ir directo a la línea con un editor (vim +3 archivo)."

PASO_TIPO[8]=respuesta
PASO_TXT[8]="Buscando en TODOS los archivos del sandbox a la vez: ¿cuál contiene el texto web01?
(respondé con el nombre del archivo)"
PASO_RESP[8]='app.conf'
PASO_AYUDA[8]="grep puede recorrer carpetas (recursivo) y mostrar solo los nombres de archivo que
coinciden. La carpeta actual es ."
PASO_SOL[8]='grep -rl web01 .'
PASO_OK[8]="grep -rl es tu buscador de configuraciones: grep -rl 'PermitRootLogin' /etc"

PASO_TXT[9]="Guardá en emails.txt las direcciones de email VÁLIDAS de contactos.txt, una por línea, en el
orden en que aparecen. Válida = usuario@dominio.terminación, con terminación de 2 o más
letras. El usuario puede tener letras, números, punto, guion y guion bajo."
PASO_AYUDA[9]="grep -oE con tres partes: [A-Za-z0-9._-]+ para el usuario, @, un dominio con letras,
números, puntos y guiones, y al final \\. seguido de [A-Za-z]{2,}."
PASO_SOL[9]="grep -oE '[A-Za-z0-9._-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' contactos.txt > emails.txt"
PASO_OK[9]="sin-dominio@, mal@dominio.c y @solo-dominio.com quedaron afuera: cada parte de la regex filtra un error."
verificar_9() { check_contenido "emails.txt tiene los 3 emails válidos, en orden" emails.txt $'ana.perez@empresa.com\nbeto_99@mail.ar\ncarla-g@sub.dominio.org\n'; }

PASO_TXT[10]="Guardá en limpio.conf las líneas de app.conf que NO son comentarios ni están vacías, en el
mismo orden. Un comentario empieza con # (puede haber espacios antes)."
PASO_AYUDA[10]="grep -v para invertir, con -E y un patrón anclado al principio: espacios opcionales
([[:space:]]*) y después un # o el fin de línea: (#|\$)."
PASO_SOL[10]="grep -vE '^[[:space:]]*(#|\$)' app.conf > limpio.conf"
PASO_OK[10]="La forma clásica de leer una config sin ruido:  grep -vE '^\\s*(#|\$)' /etc/ssh/sshd_config"
verificar_10() { check_contenido "limpio.conf tiene solo las líneas de configuración" limpio.conf $'puerto=8080\nhost=web01\nmodo=produccion\n'; }

cierre() {
    cat <<'EOF'
  1. ¿Por qué  grep 404 acceso.log  no cuenta bien los errores 404?
  2. ¿Qué diferencia hay entre  grep root  y  grep -w root ?
  3. ¿Por qué  -c  no sirve para contar coincidencias cuando hay varias por línea?
  4. ¿Qué significa el punto en una regex y cómo buscás un punto de verdad?
EOF
}
