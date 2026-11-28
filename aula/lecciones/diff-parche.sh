# Lección del Aula · diff y patch (desbloquea el átomo "diff-parche")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
LECCION_ID=diff-parche
LECCION_VERSION=2
LECCION_TITULO="diff, patch y comparar archivos"
LECCION_ATOMO=diff-parche
LECCION_MINUTOS=45
LECCION_COMANDOS="diff patch cmp"

ORIG='# configuración de la app
host=localhost
puerto=8080
modo=desarrollo
log=/var/log/app.log
usuarios_max=50'
NUEVO='# configuración de la app
host=localhost
puerto=443
modo=produccion
log=/var/log/app.log
usuarios_max=50
tls=activado'
SERV='ServerName ejemplo.local
Listen 80
DocumentRoot /var/www/html
Timeout 300
KeepAlive Off'
SERV_OK='ServerName ejemplo.local
Listen 8080
DocumentRoot /var/www/html
Timeout 300
KeepAlive On'
BASE='[red]
ip=10.0.0.5
mascara=255.255.255.0
puerta=10.0.0.1'

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: diff escribe las indicaciones para ir de A a B"
teoria_1() {
    cat <<'EOF'
diff no "muestra las diferencias" así, en general. Hace algo más preciso: escribe
las INSTRUCCIONES para convertir el primer archivo en el segundo.

Pensalo como pedir indicaciones para ir de una casa a otra:

      diff VIEJO NUEVO   =   "¿cómo llego de VIEJO a NUEVO?"

      VIEJO ───────────────────────────────►  NUEVO
              cambiá la línea 3, borrá la 5,
              agregá una al final

Si das vuelta el orden, diff te da el camino de VUELTA: las mismas diferencias, con
las instrucciones invertidas. Por eso el orden importa, y la convención es siempre
la misma: primero el viejo, después el nuevo.

¿Cómo lo calcula? Busca la secuencia más larga de líneas que los dos archivos tienen
en común, en el mismo orden. Esas líneas no se tocan (son el "contexto"). Todo lo
demás es lo que hay que borrar o agregar.

Dos consecuencias que conviene tener claras desde el principio:

   1. diff trabaja por LÍNEAS. Si cambiás una sola letra, para diff cambió la línea
      entera: "sale la vieja, entra la nueva".
   2. Para diff, un espacio al final de una línea ya es una diferencia. Dos archivos
      que en pantalla se ven iguales pueden ser distintos (lo vemos en la parte 4).

Y además de instrucciones, diff da una RESPUESTA, en su código de salida:

      0  son iguales      1  son distintos      2  hubo un error (ej.: no existe)

Fijate que "distintos" devuelve 1, que para el shell es "falló". No es un error de
diff: es su respuesta. Esto es lo que usan los scripts (parte 4).

La gran idea de hoy:  el diff, guardado en un archivo, es un PARCHE. Se lo podés
mandar a otra persona, y con patch esa persona aplica tus instrucciones a SU copia
del archivo viejo. Así se compartió el código durante décadas, y así funciona git
por debajo.
EOF
}

TEORIA_TIT[2]="Leer un diff: el formato normal y el unificado"
teoria_2() {
    cat <<'EOF'
Ejemplo real, con dos versiones de una configuración:

   app.conf.orig                      app.conf.nuevo
   1 # configuración de la app        1 # configuración de la app
   2 host=localhost                   2 host=localhost
   3 puerto=8080                      3 puerto=443
   4 modo=desarrollo                  4 modo=produccion
   5 log=/var/log/app.log             5 log=/var/log/app.log
   6 usuarios_max=50                  6 usuarios_max=50
                                      7 tls=activado

1) El formato NORMAL (diff a b), corto y pensado para máquinas viejas:

   $ diff app.conf.orig app.conf.nuevo
   3,4c3,4                     ← las líneas 3 y 4 del viejo se CAMBIAN (c) por la 3 y 4
   < puerto=8080               ← "<" = lo que había en el primero
   < modo=desarrollo
   ---
   > puerto=443                ← ">" = lo que queda en el segundo
   > modo=produccion
   6a7                         ← después de la línea 6, AGREGAR (a) la 7
   > tls=activado

   Las letras son c (change, cambiar), a (add, agregar) y d (delete, borrar).

2) El formato UNIFICADO (diff -u a b), el que vas a ver en todos lados (GitHub, git
   diff, los parches de Linux):

   $ diff -u app.conf.orig app.conf.nuevo
   --- app.conf.orig  2026-11-26 …      ← el archivo de partida
   +++ app.conf.nuevo 2026-11-26 …      ← el de llegada
   @@ -1,6 +1,7 @@                      ← un "bloque" (hunk): ver abajo
    # configuración de la app           ← empieza con ESPACIO: contexto, no cambia
    host=localhost
   -puerto=8080                         ← empieza con -: SALE
   -modo=desarrollo
   +puerto=443                          ← empieza con +: ENTRA
   +modo=produccion
    log=/var/log/app.log
    usuarios_max=50
   +tls=activado

   La cabecera del bloque:  @@ -1,6 +1,7 @@
      -1,6   en el viejo, el bloque empieza en la línea 1 y abarca 6 líneas
      +1,7   en el nuevo, empieza en la 1 y abarca 7 (una más: entró tls)

   El primer carácter de cada línea es lo único que importa para leerlo: espacio,
   - o +. Un cambio siempre se ve como un par: una línea que sale y otra que entra.

Otras vistas útiles:
   diff -q a b          solo dice SI difieren ("Files a and b differ")
   diff -y a b          lado a lado ( | cambiada, < solo en a, > solo en b)
   diff -r dir1 dir2    compara carpetas enteras, archivo por archivo

Demos 1, 2 y 3: los tres formatos con estos mismos archivos.
EOF
}

TEORIA_TIT[3]="patch: aplicar las indicaciones (y deshacerlas)"
teoria_3() {
    cat <<'EOF'
Un parche es la salida de diff -u guardada en un archivo. Nada más: es texto.

   diff -u viejo nuevo > cambios.patch       crear el parche
   patch archivo < cambios.patch             aplicarlo a "archivo"

¿Cómo sabe patch DÓNDE aplicar cada cambio? Acá está el truco: no se guía solo por
el número de línea. Busca las líneas de CONTEXTO (las que empiezan con espacio y
con -) dentro del archivo, y aplica el cambio donde las encuentra.

   el parche dice:                       el archivo tiene 2 líneas nuevas arriba:
     ServerName ejemplo.local              # comentario
    -Listen 80                             #
    +Listen 8080                           ServerName ejemplo.local   ← ¡acá está!
     DocumentRoot /var/www/html            Listen 80
                                           …
   patch:  Hunk #1 succeeded at 3 (offset 2 lines).

"offset 2 lines" quiere decir: lo encontré 2 líneas más abajo de lo que decía el
parche, y lo apliqué igual. Por eso un parche sigue sirviendo aunque el archivo haya
cambiado en OTRAS partes.

¿Y si el contexto no coincide? Si alguien ya tocó esas mismas líneas, patch no
adivina:

   Hunk #1 FAILED at 1.
   1 out of 1 hunk FAILED -- saving rejects to file servidor.conf.rej

   El bloque que no entró queda en  .rej  (para que lo apliques a mano) y el archivo
   como estaba antes queda en  .orig . patch nunca te deja un archivo a medio cambiar
   sin avisar.

Las opciones que vas a usar:

   patch --dry-run f < p     SIMULA: dice si entra, sin tocar nada. Siempre antes
                             de tocar algo importante.
   patch -R f < p            al REVÉS: deshace un parche ya aplicado (cada + pasa a
                             ser - y viceversa). Tu botón de deshacer.
   patch -N f < p            si el parche YA estaba aplicado, lo saltea en vez de
                             preguntarte. Útil en scripts.
   patch -p1 < p             para parches de git, que nombran los archivos a/ruta y
                             b/ruta: -p1 saca el primer nivel ("a/") de la ruta.

Si aplicás un parche que ya estaba aplicado, patch lo detecta ("Reversed (or
previously applied) patch detected!"): encuentra las líneas + donde esperaba las -.

Demos 4, 5 y 8: el offset, el rechazo con su .rej, y simular, aplicar, repetir y
deshacer.
EOF
}

TEORIA_TIT[4]="Comparar en scripts: códigos de salida, cmp y los invisibles"
teoria_4() {
    cat <<'EOF'
En un script no querés LEER un diff: querés una respuesta, sí o no. Para eso está el
código de salida (parte 1):

   if diff -q actual.conf respaldo.conf > /dev/null; then
       echo "sin cambios"
   else
       echo "¡la configuración cambió!"
   fi

   if ejecuta el comando y mira solo su código: 0 es "sí", cualquier otro es "no".

cmp: la pregunta más directa

   cmp compara BYTE por byte, sin pensar en líneas.
   $ cmp base.conf versiones/v1.conf
   base.conf versiones/v1.conf differ: byte 15, line 2     ← dónde está la primera
   $ cmp -s base.conf versiones/v2.conf; echo $?
   0                                                       ← -s: callado, solo el código

   Para "¿son idénticos?", cmp -s es lo más rápido: corta en la primera diferencia.

Los invisibles: cuando "parece igual" pero no lo es

   Espacios al final de una línea, tabulaciones en vez de espacios, o el fin de línea
   de Windows (\r\n en vez de \n). En pantalla no se ven, pero diff y cmp sí los ven.
   Para verlos, cat -A:

   $ cat -A versiones/v3.conf
   ip=10.0.0.5   $          ← los espacios antes del $ (el $ marca el fin de línea)
   $ printf 'hola\r\n' | cat -A
   hola^M$                  ← ^M es el \r de Windows

   Si querés que diff los ignore:
   diff -w a b                     ignora TODOS los espacios y tabulaciones
   diff -b a b                     ignora cambios en la CANTIDAD de espacios
   diff --strip-trailing-cr a b    ignora el \r de Windows

Muchos archivos contra uno: en vez de un diff por archivo, un bucle con cmp -s:

   for f in versiones/*.conf; do cmp -s "$f" base.conf && echo "$f igual"; done

   (o sha256sum de todos y mirar qué huellas se repiten: lección de sha256)

Demos 7 y 9: los códigos de salida y los invisibles.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ diff -u nuevo viejo > cambios.patch
    El parche quedó al revés: describe el camino de vuelta. Aplicado al viejo, no
    entra (o patch te avisa "Reversed patch detected").
    → diff -u VIEJO NUEVO, siempre en ese orden.

  ✘ un script que corta porque diff "falló"
    Con set -e, diff devuelve 1 cuando hay diferencias y el script se detiene. No es
    un error: es la respuesta "son distintos".
    → usalo dentro de un if, o  diff a b || true  si solo querés mirar.

  ✘ diff dice que son distintos y a la vista son iguales
    Espacios al final, tabulaciones o \r de Windows.
    → cat -A para verlos · diff -w o --strip-trailing-cr para ignorarlos.

  ✘ patch se queda esperando
    Le faltó el < : patch lee el parche de stdin, y stdin es el teclado.
    → patch archivo < cambios.patch   (Ctrl+C para salir)

  ✘ aparecieron archivos .rej y .orig
    Un bloque no entró porque su contexto no coincidió. El .rej tiene lo que falta
    aplicar a mano; el .orig, el archivo como estaba antes.

  ✘ aplicar el mismo parche dos veces
    La segunda vez patch encuentra el resultado en vez del original.
    → patch -N lo saltea; --dry-run antes te avisa.

Machete:

  diff a b                  formato normal (c, a, d; < y >)
  diff -u a b               unificado (-, +, contexto, @@)
  diff -q a b               solo si difieren        diff -y a b    lado a lado
  diff -r d1 d2             carpetas                diff -w a b    sin espacios
  diff -u viejo nuevo > p   crear un parche
  patch f < p               aplicar                 patch -R f < p   deshacer
  patch --dry-run f < p     simular                 patch -N f < p   saltear si ya está
  cmp -s a b; echo $?       0 iguales · 1 distintos · 2 error
  cat -A f                  ver espacios, tabs (^I) y \r (^M)

Dónde leerlo:

  man diff    →  /-u   /-q   /-w   /--strip-trailing-cr
              →  /EXIT STATUS     (el 0, 1 y 2; puede decir "Exit status")
  man patch   →  /-R   /--dry-run   /-N   /-p
  man cmp     →  /-s
  info diff   →  el manual completo de diffutils, con el formato unificado explicado

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    mkdir -p versiones
    printf '%s\n' "$ORIG" > app.conf.orig
    printf '%s\n' "$NUEVO" > app.conf.nuevo
    printf '%s\n' "$SERV" > servidor.conf
    printf '%s\n' "$SERV_OK" > .arreglado
    diff -u --label a/servidor.conf --label b/servidor.conf servidor.conf .arreglado > arreglo.patch
    rm .arreglado
    printf '%s\n' "$BASE" > base.conf
    sed 's/10.0.0.5/10.0.0.9/' base.conf > versiones/v1.conf
    cp base.conf versiones/v2.conf
    sed 's/^ip=10.0.0.5$/ip=10.0.0.5   /' base.conf > versiones/v3.conf
    cp base.conf versiones/v4.conf
}

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="el formato normal"
DEMO_CMD[1]='diff app.conf.orig app.conf.nuevo'
DEMO_TXT[1]="3,4c3,4 = las líneas 3 y 4 del viejo se cambian por la 3 y 4 del nuevo; 6a7 =
después de la línea 6 se agrega la 7. < es lo del primero, > lo del segundo."

DEMO_TIT[2]="el formato unificado"
DEMO_CMD[2]='diff -u app.conf.orig app.conf.nuevo'
DEMO_TXT[2]="Las líneas con - salen, las con + entran, las que empiezan con espacio son
contexto. @@ -1,6 +1,7 @@ = en el viejo el bloque son 6 líneas desde la 1; en el
nuevo, 7. Es lo mismo que ves en GitHub."

DEMO_TIT[3]="lado a lado"
DEMO_CMD[3]='diff -y -W 70 app.conf.orig app.conf.nuevo'
DEMO_TXT[3]="| marca una línea cambiada, > una que solo está en el segundo. Cómodo para mirar a
ojo; para mandar cambios se usa -u."

DEMO_TIT[4]="por dentro: patch busca por contexto, no por número de línea"
DEMO_CMD[4]='cat arreglo.patch
{ echo "# dos líneas nuevas"; echo "#"; cat servidor.conf; } > movido.conf
patch movido.conf < arreglo.patch
cat movido.conf'
DEMO_TXT[4]="El parche dice 'desde la línea 1', pero en movido.conf todo bajó 2 líneas. patch
buscó las líneas de contexto (ServerName, DocumentRoot…), las encontró más abajo y
aplicó igual: 'succeeded at 3 (offset 2 lines)'. Por eso un parche sobrevive a
cambios en OTRAS partes del archivo."

DEMO_TIT[5]="por dentro: un parche que no entra (.rej y .orig)"
DEMO_CMD[5]='sed "s/Listen 80/Listen 9090/" servidor.conf > tocado.conf
patch tocado.conf < arreglo.patch
ls tocado.conf*
cat tocado.conf.rej'
DEMO_TXT[5]="Alguien ya había cambiado Listen a 9090. El parche espera ver '-Listen 80' y no
lo encuentra: el bloque FALLA. patch no adivina: guarda el bloque que no entró en
tocado.conf.rej (para aplicarlo a mano) y el archivo previo en tocado.conf.orig."

DEMO_TIT[6]="el orden importa: diff al revés"
DEMO_CMD[6]='diff -u app.conf.nuevo app.conf.orig'
DEMO_TXT[6]="Las mismas diferencias, con las instrucciones invertidas: ahora SALE puerto=443 y
ENTRA puerto=8080, y tls=activado sale. Es el camino de vuelta. Un parche hecho así,
aplicado al viejo, no tiene sentido."

DEMO_TIT[7]="el código de salida: la respuesta para los scripts"
DEMO_CMD[7]='diff -q base.conf versiones/v1.conf; echo "código de diff: $?"
cmp -s base.conf versiones/v2.conf; echo "código de cmp: $?"
cmp base.conf versiones/v1.conf
diff base.conf no-existe.conf; echo "código: $?"'
DEMO_TXT[7]="1 = distintos, 0 = idénticos, 2 = error (el archivo no existe). cmp -s no imprime
nada: solo el código. Sin -s, cmp te dice en qué byte y línea está la primera
diferencia."

DEMO_TIT[8]="simular, aplicar, repetir y deshacer"
DEMO_CMD[8]='cp servidor.conf prueba.conf
patch --dry-run prueba.conf < arreglo.patch
patch prueba.conf < arreglo.patch
patch -N prueba.conf < arreglo.patch
patch -R prueba.conf < arreglo.patch
diff servidor.conf prueba.conf && echo "prueba.conf volvió a ser idéntico al original"'
DEMO_TXT[8]="--dry-run dijo que entraba sin tocar nada. Después se aplicó de verdad. La segunda
vez, con -N, patch detectó que ya estaba aplicado y lo salteó (y guardó un .rej).
-R lo deshizo, y diff confirma que el archivo quedó como el original."

DEMO_TIT[9]="los invisibles: cuando parece igual y no lo es"
DEMO_CMD[9]="cat versiones/v3.conf
cat -A versiones/v3.conf
diff base.conf versiones/v3.conf
diff -w base.conf versiones/v3.conf && echo 'con -w: iguales'
printf 'ip=10.0.0.5\r\n' | cat -A"
DEMO_TXT[9]="A simple vista v3.conf es igual a base.conf. cat -A muestra los 3 espacios antes del
\$ (fin de línea). diff los ve y marca la línea; con -w los ignora. La última línea
muestra un fin de línea de Windows: el ^M es el \\r que vas a encontrar en archivos
editados en Windows."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=uso
PASO_RC_LIBRE[1]=1
PASO_TXT[1]="Mirá las diferencias entre app.conf.orig y app.conf.nuevo con diff (en el formato
que quieras)."
PASO_USO[1]='diff +(-[a-zA-Z]+ +)*app\.conf\.orig +app\.conf\.nuevo'
PASO_AYUDA[1]="diff VIEJO NUEVO, en ese orden. Cuando hay diferencias diff termina con código 1:
no es un error, es su respuesta."
PASO_AYUDA2[1]="diff lee los dos archivos, busca las líneas que tienen en común en el mismo
orden, y te escribe las instrucciones para convertir el PRIMERO en el SEGUNDO. Por
eso va primero el viejo: querés el camino de ida. La forma:  diff ___ ___"
PASO_SOL[1]='diff app.conf.orig app.conf.nuevo'
PASO_OK[1]="Cambian el puerto y el modo, y se agrega tls: esas son las instrucciones para ir del
viejo al nuevo.
diff terminó con código 1 porque los archivos son distintos. Para el shell eso es
'falló', pero es la respuesta de diff, no un error.
Si los dabas vuelta (diff nuevo orig), diff describía el camino de vuelta: lo ves en
el demo 6."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="En formato UNIFICADO, ¿cuántas líneas ENTRAN (empiezan con + , sin contar la
cabecera +++)?"
PASO_RESP[2]='3'
PASO_AYUDA[2]="Corré diff -u y contá las líneas que empiezan con un solo +. A mano está bien, o
con grep -c '^+[^+]'."
PASO_AYUDA2[2]="En el formato unificado el PRIMER carácter de cada línea dice qué es: espacio =
contexto, - = sale, + = entra. La cabecera +++ es la excepción: nombra el archivo
nuevo. Un cambio de línea siempre suma una - y una +."
PASO_SOL[2]="diff -u app.conf.orig app.conf.nuevo | grep -c '^+[^+]'"
PASO_OK[2]="Tres: puerto=443, modo=produccion y tls=activado.
Fijate que dos de esas tres no son líneas 'nuevas': son cambios. diff trabaja por
líneas, así que un cambio se ve como un par: sale la línea vieja (-) y entra la
nueva (+).
Las que empiezan con espacio son el contexto: no cambian, pero le sirven a patch para
encontrar dónde aplicar."

PASO_TXT[3]="Generá cambios.patch: un diff en formato UNIFICADO que convierta app.conf.orig en
app.conf.nuevo. No modifiques esos dos archivos."
PASO_AYUDA[3]="diff con la opción de unificado, el viejo primero, y la salida redirigida a un
archivo."
PASO_AYUDA2[3]="Un parche no es un formato especial: es exactamente lo que diff -u imprime en
pantalla, guardado en un archivo con >. Y el orden decide para qué lado van las
instrucciones: VIEJO NUEVO es 'cómo llegar al nuevo'. La forma:
diff ___ app.conf.orig app.conf.nuevo > cambios.patch"
PASO_SOL[3]='diff -u app.conf.orig app.conf.nuevo > cambios.patch'
PASO_OK[3]="Ese archivo es un parche: texto con instrucciones. Se lo podés mandar a otro, y con
patch él aplica tus cambios a su copia del archivo viejo.
El verificador lo aplicó a app.conf.orig y comprobó que da exactamente app.conf.nuevo.
Con el orden al revés, el parche describiría el camino de vuelta y aplicado al viejo
no daría el nuevo. Ese es el paso siguiente."
verificar_3() {
    check_existe "existe cambios.patch" cambios.patch f
    [ -f cambios.patch ] || return 0
    if grep -q '^@@ ' cambios.patch && grep -q '^--- ' cambios.patch; then pass "está en formato unificado"
    else fail "está en formato unificado" "cabeceras --- / +++ y bloques @@" "otro formato"; fi
    local t; t=$(mktemp /tmp/aula-patch.XXXXXX)
    if patch -s -f -o "$t" app.conf.orig cambios.patch < /dev/null >/dev/null 2>&1 && cmp -s "$t" app.conf.nuevo; then
        pass "aplicado a app.conf.orig da app.conf.nuevo"
    else
        fail "aplicado a app.conf.orig da app.conf.nuevo" "el contenido de app.conf.nuevo" "otra cosa (¿el orden viejo/nuevo?)"
    fi
    rm -f "$t" "$t.rej" "$t.orig"
    check_eq "app.conf.orig sigue intacto" "$ORIG" "$(cat app.conf.orig)"
}

PASO_TIPO[4]=respuesta
PASO_TXT[4]="El error típico: generar el diff con el orden dado vuelta. Mirá el resultado de
    diff -u app.conf.nuevo app.conf.orig
¿Qué valor de puerto ENTRA (en la línea que empieza con +)? (solo el número)"
PASO_RESP[4]='8080|puerto=8080'
PASO_AYUDA[4]="Corrélo y buscá la línea +puerto. Pensá cuál de los dos archivos es ahora el
'viejo' para diff."
PASO_AYUDA2[4]="diff siempre describe cómo convertir el PRIMER archivo en el SEGUNDO. Si el
primero es app.conf.nuevo (puerto=443) y el segundo app.conf.orig (puerto=8080),
las instrucciones dicen: sale 443, entra 8080. Es el camino de vuelta."
PASO_SOL[4]="diff -u app.conf.nuevo app.conf.orig | grep '^+puerto' | cut -d= -f2"
PASO_OK[4]="8080: con el orden al revés, diff te dio el camino de VUELTA, del nuevo al viejo.
Ese parche, aplicado a tu app.conf.orig, intentaría sacar un puerto=443 que no está:
patch fallaría o te avisaría 'Reversed patch detected'.
Por eso la regla de oro es diff VIEJO NUEVO. Y si alguna vez lo hiciste al revés, no
pasa nada: patch -R aplica un parche al revés (lo usás dos pasos más adelante)."

PASO_TXT[5]="Un compañero te mandó arreglo.patch para servidor.conf. Aplicalo."
PASO_AYUDA[5]="patch ARCHIVO < PARCHE. Antes podés mirar el parche con cat: ¿qué líneas cambia?"
PASO_AYUDA2[5]="patch lee el parche por su entrada estándar (por eso el <) y, para cada bloque,
busca en servidor.conf las líneas de contexto y las que empiezan con -. Donde las
encuentra, cambia las - por las +. La forma:  patch servidor.conf ___ arreglo.patch"
PASO_SOL[5]='patch servidor.conf < arreglo.patch'
PASO_OK[5]="Listen pasó a 8080 y KeepAlive a On. patch dijo 'patching file servidor.conf' y no
se quejó: el contexto coincidió.
Si alguien hubiera cambiado esas mismas líneas antes, el bloque habría fallado y
patch te dejaba un servidor.conf.rej con lo que no entró (demo 5).
Sin el <, patch se queda esperando el parche por el teclado: Ctrl+C y probás de nuevo."
verificar_5() { check_contenido "servidor.conf tiene el arreglo aplicado" servidor.conf "$SERV_OK"$'\n'; }

PASO_TXT[6]="Deshacé el parche: dejá servidor.conf como estaba antes del paso 5."
PASO_AYUDA[6]="patch tiene una opción para aplicar un parche al revés (Reverse)."
PASO_AYUDA2[6]="Aplicar un parche al revés es leerlo con los signos cambiados: cada + pasa a ser
una línea que SALE y cada - una que ENTRA. Así, lo que el parche agregó se quita y
lo que quitó vuelve. Es el mismo parche, el mismo <, más una opción de una letra."
PASO_SOL[6]='patch -R servidor.conf < arreglo.patch'
PASO_OK[6]="patch -R leyó el parche dado vuelta: sacó Listen 8080 y KeepAlive On, y puso las
líneas originales.
Es tu botón de deshacer cuando un cambio salió mal, y funciona porque el parche
guarda las dos versiones de cada línea (la - y la +).
Si lo corrés otra vez, patch te avisa que ya no hay nada que deshacer."
verificar_6() { check_contenido "servidor.conf volvió al original" servidor.conf "$SERV"$'\n'; }

PASO_TIPO[7]=uso
PASO_TXT[7]="Probá aplicar arreglo.patch a servidor.conf otra vez, pero SIN modificar nada: solo
simulando."
PASO_USO[7]='patch .*--dry-run|--dry-run.*patch|patch +.*-C'
PASO_AYUDA[7]="patch tiene una opción para hacer una 'corrida en seco' (mirá man patch)."
PASO_AYUDA2[7]="Una corrida en seco hace todo el trabajo de buscar dónde va cada bloque y te dice
si entraría, pero no escribe nada en el disco. Su nombre en inglés es justo ese:
'dry run'. Va antes del nombre del archivo, como cualquier opción."
PASO_SOL[7]='patch --dry-run servidor.conf < arreglo.patch'
PASO_OK[7]="patch dijo 'checking file servidor.conf' en vez de 'patching': revisó que todo
entraba, y servidor.conf no cambió.
Antes de tocar un archivo de producción, siempre --dry-run: si un bloque va a fallar,
te enterás sin haber roto nada.
Combinado con -N, en un script te avisa si el parche ya estaba aplicado."

PASO_TIPO[8]=respuesta
PASO_TXT[8]="¿Qué código de salida (\$?) da diff al comparar base.conf con versiones/v2.conf?"
PASO_RESP[8]='0'
PASO_AYUDA[8]="Corré el diff y, en el comando siguiente, echo \$? ."
PASO_AYUDA2[8]="\$? guarda el código de salida del ÚLTIMO comando. diff responde con él: 0 si
son iguales, 1 si son distintos, 2 si hubo un error. Ojo: si entre el diff y el echo
corrés otro comando, \$? ya es el de ese otro."
PASO_SOL[8]='diff -q base.conf versiones/v2.conf > /dev/null; echo $?'
PASO_OK[8]="0 = idénticos. diff no imprimió nada porque no había nada que convertir.
Por eso  if diff -q a b > /dev/null; then …  funciona en un script: if solo mira el
código, y 0 es 'sí'.
Con v1.conf te habría dado 1, y con un archivo que no existe, 2."

PASO_TXT[9]="Escribí en iguales.txt los nombres de los archivos de versiones/ que son IDÉNTICOS
a base.conf (solo el nombre, como v2.conf, uno por línea)."
PASO_AYUDA[9]="Compará base.conf contra cada uno (diff -q o cmp -s) y anotá los iguales. Podés
escribir iguales.txt a mano. Otra vía: sha256sum de todos, y mirás qué huellas
coinciden."
PASO_AYUDA2[9]="Para 'idéntico' alcanza con el código de salida: cmp -s no imprime nada y
devuelve 0 si son iguales byte por byte. Un bucle  for f in versiones/*.conf  más
cmp -s y && te imprime solo los iguales (basename RUTA te da solo el nombre, sin la
carpeta: basename versiones/v2.conf → v2.conf). Ojo con uno que PARECE igual: mirá los
cuatro con cat -A."
PASO_SOL[9]='for f in versiones/*.conf; do cmp -s "$f" base.conf && basename "$f"; done > iguales.txt'
PASO_OK[9]="v2 y v4. v3 PARECE igual, pero tiene espacios al final de una línea: para cmp
(byte por byte) eso ya es otro archivo.
Si lo hubieras decidido mirando con cat, habrías puesto v3 también: los espacios al
final no se ven. cat -A versiones/v3.conf los muestra antes del \$.
Este es el error típico del desafío: confiar en lo que se ve."
verificar_9() { check_conjunto "iguales.txt tiene los archivos idénticos a base.conf" iguales.txt $'v2.conf\nv4.conf'; }

PASO_TIPO[10]=respuesta
PASO_TXT[10]="versiones/v3.conf difiere de base.conf solo en espacios. Si comparás IGNORANDO los
espacios, ¿diff dice que son iguales? (si o no)"
PASO_RESP[10]='si|sí'
PASO_AYUDA[10]="diff tiene una opción para ignorar los espacios (parte 4 de la teoría). Fijate qué
imprime y el código."
PASO_AYUDA2[10]="Con -w, diff compara cada línea como si no tuviera espacios ni tabulaciones:
'ip=10.0.0.5   ' y 'ip=10.0.0.5' pasan a ser la misma. Si no queda ninguna
diferencia, no imprime nada y devuelve 0."
PASO_SOL[10]='diff -w -q base.conf versiones/v3.conf > /dev/null && echo si || echo no'
PASO_OK[10]="Sí: con -w diff ignoró los espacios y no encontró diferencias (código 0).
Pero cmp, sin esa opción, los seguiría viendo distintos: depende de qué pregunta
hacés. ¿El CONTENIDO es el mismo? -w. ¿Es el mismo ARCHIVO, byte por byte? cmp.
Para los \r de Windows la opción es --strip-trailing-cr."

cierre() {
    cat <<'EOF'
  1. ¿Por qué importa el orden en  diff viejo nuevo ? ¿Qué pasa si lo das vuelta?
  2. ¿Qué significan las líneas con -, con + y con espacio en un diff -u?
     ¿Para qué le sirven a patch las de espacio?
  3. ¿Cómo deshacés un parche que ya aplicaste? ¿Y cómo probás uno sin aplicarlo?
  4. ¿Qué te devuelve cmp -s y por qué es útil en un script?
  5. Dos archivos se ven iguales con cat pero cmp dice que difieren. ¿Qué puede ser
     y cómo lo comprobás?
EOF
}
