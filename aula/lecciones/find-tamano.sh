# Lección del Aula · buscar con find (desbloquea el átomo "find-tamano")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
LECCION_ID=find-tamano
LECCION_VERSION=2
LECCION_TITULO="Buscar con find: tipo, nombre, tamaño, -exec"
LECCION_ATOMO=find-tamano
LECCION_MINUTOS=50
LECCION_COMANDOS="find xargs mv cp wc"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: find recorre el árbol y le hace preguntas a cada cosa"
teoria_1() {
    cat <<'EOF'
find no es como ls. ls te muestra una carpeta. find RECORRE un árbol entero, archivo
por archivo y carpeta por carpeta, y a cada cosa que encuentra le hace una serie de
preguntas. Las que responden "sí" a TODAS, salen.

   find DÓNDE   PREGUNTAS…   ACCIÓN
   find almacen -type f -size +2048c -print

        almacen/
        ├── a.log         ¿es archivo? sí  · ¿pesa más de 2048? no   → afuera
        ├── c.log         ¿es archivo? sí  · ¿pesa más de 2048? sí   → -print ✔
        ├── sub/          ¿es archivo? NO  (no sigue preguntando)    → afuera
        │   └── d.log     ¿es archivo? sí  · ¿pesa más de 2048? no   → afuera
        └── .cache.bin    ¿es archivo? sí  · ¿pesa más de 2048? sí   → -print ✔

Tres cosas de este modelo que explican casi todo:

   1. find recorre TODO: las subcarpetas, y también lo oculto. El "oculto" es una
      convención del * de bash y de ls; find la ignora. Por eso find encuentra cosas
      que ls * nunca te mostraría.

   2. Las preguntas se hacen EN ORDEN, de izquierda a derecha, y unidas con "y". En
      cuanto una da "no", find deja de preguntar y pasa a lo siguiente. El orden
      importa, sobre todo con acciones que hacen algo (parte 4).

   3. Si no ponés ninguna acción, find usa -print: muestra la ruta. Por eso
      find almacen -type f   ya imprime: el -print está implícito.

¿Y los patrones de -name? Los compara FIND, no bash (es lo que aclaraste en la kata):

      find almacen -name '*.log'
      bash no toca el patrón (por las comillas) → find lo recibe intacto → y lo compara
      él mismo con el nombre de CADA cosa que recorre, en todas las carpetas.

   Sin comillas, bash se mete antes: expande *.log con los archivos de la carpeta
   donde estás parado, y find recibe otra cosa (parte 2).

Demo 1: find contra ls, sobre el mismo árbol.
EOF
}

TEORIA_TIT[2]="Las preguntas: tipo, nombre, tamaño y fecha"
teoria_2() {
    cat <<'EOF'
POR TIPO
   -type f      archivo regular        -type d    carpeta
   -type l      enlace simbólico       (-xtype l: enlace roto, lección de enlaces)

POR NOMBRE
   -name 'PATRÓN'     con los comodines de siempre: * ? [ ]
   -iname 'PATRÓN'    igual, sin distinguir mayúsculas (.LOG, .Log, .log)
   -path 'PATRÓN'     sobre la ruta entera ('*/sub/*'), no solo el nombre

   ⚠ Las comillas, siempre. Mirá lo que pasa si en la carpeta donde estás parado hay
     un archivo prueba.log:

      $ echo find almacen -name *.log
      find almacen -name prueba.log           ← lo que find recibe de verdad

     bash expandió *.log ANTES, con los archivos de TU carpeta. find buscó archivos
     llamados exactamente "prueba.log": ninguno. Y si en tu carpeta hay dos .log,
     find recibe -name a.log b.log y da un error raro ("paths must precede
     expression"). Si no hay ninguno, bash pasa el patrón literal y "anda" de
     casualidad: el peor caso, porque mañana, en otra carpeta, deja de andar.

POR TAMAÑO   -size N  con unidad:  c bytes · k KiB · M MiB · G GiB
   -size +2048c     MÁS de 2048 bytes
   -size -2048c     MENOS de 2048 bytes
   -size 2048c      EXACTAMENTE 2048 bytes

   ⚠ El redondeo: con k, M o G, find primero redondea el tamaño HACIA ARRIBA, a
     unidades enteras, y recién después compara.

        un archivo de 500 bytes  →  para find, "1k" (lo redondeó a 1 unidad)
        -size -1k  =  "menos de 1 unidad"  =  0 unidades  =  solo archivos VACÍOS

     Para bordes exactos, medí en bytes:  -size -1024c  (menos de 1 KiB de verdad).

POR FECHA
   -mtime +30       modificado hace MÁS de 30 días     -mtime -1   en el último día
   -mmin -60        en los últimos 60 minutos          -newer f    más nuevo que f

OTRAS
   -empty           archivos de 0 bytes o carpetas vacías
   -user ana        cuyo dueño es ana
   -perm -o+w       que cualquiera puede escribir (lo vas a usar en el Acto III)
   -maxdepth 1      no bajar más de 1 nivel (va ANTES de las demás preguntas)

Demos 2 y 3: las comillas, y los tamaños con el redondeo.
EOF
}

TEORIA_TIT[3]="Combinar preguntas: y, o, no (y los paréntesis)"
teoria_3() {
    cat <<'EOF'
Varias preguntas una al lado de la otra se unen con "Y" (todas tienen que dar sí):

   find almacen -type f -name '*.log' -size +1k     archivo Y .log Y más de 1k

Para negar, ! (o -not). Para "O", -o:

   find almacen -type f ! -name '*.log'              archivos que NO son .log
   find almacen -name '*.log' -o -name '*.tmp'       .log O .tmp

⚠ La trampa del -o: el "y" pesa más que el "o", como la multiplicación en matemática.

   find al -name '*.log' -o -name '*.tmp' -print

   find lo lee así:   (-name '*.log')   O   (-name '*.tmp' Y -print)

   El -print quedó pegado solo a la segunda pregunta: los .log coinciden, pero nadie
   los imprime. Sale solo el .tmp.

   La solución, como en matemática: paréntesis. En la terminal llevan barra (para que
   bash no los interprete), y espacios alrededor:

   find al \( -name '*.log' -o -name '*.tmp' \) -print       ✔ salen todos

   Sin ninguna acción explícita no pasa, porque find agrega el -print a TODA la
   expresión. El problema aparece en cuanto ponés una acción: -print, -exec, -delete.

El orden es parte de la lógica (cortocircuito):

   Como find corta en el primer "no", poner primero la pregunta más barata hace todo
   más rápido:  -type f -name '*.log'  primero descarta las carpetas sin mirar el
   nombre. Pero en las acciones el orden es mucho más que velocidad (parte 4).

Demo 6: el -o sin y con paréntesis.
EOF
}

TEORIA_TIT[4]="Actuar sobre lo encontrado: -exec, -delete, -print0 y xargs"
teoria_4() {
    cat <<'EOF'
-exec CMD {} \;      corre CMD UNA VEZ POR CADA resultado. {} se reemplaza por la ruta,
                     y \; marca dónde termina el comando (la barra, para que bash no se
                     quede con el ;)

-exec CMD {} +       junta MUCHOS resultados en UNA sola ejecución de CMD:
                     cmd a.log b.log c.log… Mucho más rápido con miles de archivos.
                     Regla: con +, el {} tiene que ir AL FINAL del comando.

   Y ahí aparece un problema con mv y cp, que quieren el destino al final:
      -exec mv {} cuarentena/ +       ✘ no se puede: {} no está al final
      -exec mv -t cuarentena/ {} +    ✔ -t pone el destino PRIMERO y deja los
                                        archivos al final

   find le pasa cada ruta como UN argumento entero, sin pasar por bash. Por eso con
   -exec los espacios en los nombres no rompen nada.

-delete              borra lo encontrado. ⚠ Es una acción, y las acciones se ejecutan
                     en su lugar de la expresión:

   find t -name 'x*' -delete       ✔ pregunta por el nombre, y borra solo los que dan sí
   find t -delete -name 'x*'       ✘ -delete va PRIMERO: borra TODO lo que recorre, la
                                     carpeta t incluida, y después pregunta el nombre.

   La regla de oro: corré el find SIN -delete, mirá la lista, y recién después agregá
   -delete AL FINAL. Lo mismo con -exec rm.

-print0 | xargs -0   otra forma de pasarle los resultados a un comando:

   find almacen -name '*.tmp' | xargs ls -l          ✘ xargs corta en cualquier
                                                      espacio: 'viejo backup.tmp' se
                                                      vuelve 'viejo' y 'backup.tmp'
   find almacen -name '*.tmp' -print0 | xargs -0 ls -l      ✔

   -print0 termina cada ruta con el byte nulo (\0) en vez de un salto de línea, y
   xargs -0 corta solo ahí. El \0 es el único carácter (junto con /) que NO puede
   aparecer en un nombre de archivo: nunca se confunde.

   xargs también usa -t para mv y cp:   … -print0 | xargs -0 mv -t cuarentena/

Demos 4, 5 y 7: \; contra +, los espacios con xargs, y el -delete mal ubicado.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ find . -name *.log   (sin comillas)
    bash expande *.log en TU carpeta antes de que find lo vea.
    → find . -name '*.log'

  ✘ find -size -1k   y no encuentra un archivo de 500 bytes
    find redondea hacia arriba: 500 bytes = 1k, y 1 no es menos que 1.
    → -size -1024c   (bytes, sin redondeo)

  ✘ find -size +2048c   y falta el archivo de 2048 justos
    + es "más de", estricto.   → -size +2047c, o pensá bien el borde

  ✘ find . -name '*.log' -o -name '*.tmp' -print   y faltan los .log
    El "y" pesa más que el "o": el -print quedó solo con el segundo.
    → find . \( -name '*.log' -o -name '*.tmp' \) -print

  ✘ find dir -delete -name 'x*'   y se borró todo
    -delete se ejecuta donde está: antes de la pregunta.
    → probá sin -delete, y ponelo AL FINAL

  ✘ -exec mv {} destino/ +   y find se queja
    Con +, el {} tiene que ir al final.
    → -exec mv -t destino/ {} +

  ✘ find … | xargs rm   y falla con nombres con espacios
    xargs corta en los espacios.   → find … -print0 | xargs -0 rm

  ✘ find sin -type f   y se mueven o copian carpetas enteras
    Una carpeta también puede cumplir el tamaño o el nombre.
    → -type f, siempre que hablás de archivos

Machete:

  find d                         todo el árbol         find d -maxdepth 1   un nivel
  find d -type f · -type d       archivos · carpetas
  find d -name '*.log'           por nombre            -iname   sin mayúsculas
  find d -size +10M              más de 10 MiB         -size -1024c   menos de 1 KiB
  find d -mtime +30              modificados hace más de 30 días
  find d -empty                  vacíos                ! -name 'x'   negar
  find d \( -name a -o -name b \)     a o b
  find d … -exec cmd {} \;       una vez por cada uno
  find d … -exec cmd {} +        una sola vez con todos
  find d … -exec mv -t dest/ {} +     mover todos de una
  find d … -print0 | xargs -0 cmd     a prueba de espacios
  find d … -delete               borrar (¡al final, y probado antes!)

Dónde leerlo:

  man find   →  /-size     (con la explicación del redondeo)
             →  /-exec     /-print0     /-mtime     /-empty     /-delete
             →  /OPERATORS (el orden de ! , -a, -o y los paréntesis)
  man xargs  →  /-0
  man mv     →  /-t

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    mkdir -p almacen/sub/profundo almacen/vacio almacen/vacio2/interno cuarentena
    head -c 500   /dev/zero > almacen/a.log
    head -c 2048  /dev/zero > almacen/b.log
    head -c 3000  /dev/zero > almacen/c.log
    head -c 5000  /dev/zero > "almacen/informe final.pdf"
    head -c 10000 /dev/zero > almacen/.cache.bin
    head -c 1500  /dev/zero > almacen/sub/d.log
    : > almacen/sub/e.tmp
    head -c 4096  /dev/zero > almacen/sub/profundo/f.dat
    head -c 100   /dev/zero > "almacen/viejo backup.tmp"
    local viejo=$(( $(date +%s) - 90 * 86400 ))
    touch -d "@$viejo" almacen/a.log almacen/c.log
}

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="find ve todo; ls solo lo de arriba"
DEMO_CMD[1]='ls almacen
find almacen'
DEMO_TXT[1]="ls no muestra .cache.bin ni lo que hay adentro de sub/. find recorre todo el árbol,
ocultos incluidos, y muestra cada ruta completa."

DEMO_TIT[2]="por dentro: las comillas en -name"
DEMO_CMD[2]='touch x.log
echo find almacen -name *.log
find almacen -name *.log
find almacen -name "*.log"'
DEMO_TXT[2]="El echo muestra lo que find RECIBE sin comillas: bash vio x.log en la carpeta actual
y cambió *.log por x.log antes de que find arrancara. find buscó archivos llamados
exactamente x.log y no encontró ninguno en almacen/. Con comillas, el patrón le llegó a
find, que lo comparó con cada archivo del árbol."

DEMO_TIT[3]="tamaños: más, exacto y el redondeo"
DEMO_CMD[3]='find almacen -type f -size +2048c
find almacen -type f -size 2048c
find almacen -type f -size -1k
find almacen -type f -size -1024c'
DEMO_TXT[3]="+2048c deja afuera a b.log, que pesa justo 2048. -size -1k encontró solo el archivo
vacío: a.log (500 bytes) y 'viejo backup.tmp' (100) pesan menos de 1 KiB, pero find los
redondeó a 1k, y 1 no es menos que 1. En bytes (-1024c) no hay redondeo: salen los
tres."

DEMO_TIT[4]="por dentro: -exec con \\; contra +"
DEMO_CMD[4]=$(cat <<'EOF'
find almacen -name "*.log" -exec sh -c 'echo "una ejecución con $# archivo(s)"' _ {} \;
find almacen -name "*.log" -exec sh -c 'echo "una ejecución con $# archivo(s)"' _ {} +
EOF
)
DEMO_TXT[4]="El programita cuenta cuántos archivos le llegaron. Con \\; corrió cuatro veces, con
uno cada vez. Con + corrió una sola vez, con los cuatro juntos. Con miles de archivos,
esa diferencia son miles de procesos de menos."

DEMO_TIT[5]="espacios en los nombres: -print0 y xargs -0"
DEMO_CMD[5]='find almacen -name "*.tmp" | xargs ls -l
find almacen -name "*.tmp" -print0 | xargs -0 ls -l'
DEMO_TXT[5]="xargs corta por espacios: 'viejo backup.tmp' se convirtió en dos nombres que no
existen ('almacen/viejo' y 'backup.tmp'). Con -print0 y -0 el separador es el byte
nulo, que no puede aparecer en un nombre."

DEMO_TIT[6]="por dentro: el -o sin y con paréntesis"
DEMO_CMD[6]='find almacen -name "*.log" -o -name "*.tmp" -print
find almacen \( -name "*.log" -o -name "*.tmp" \) -print'
DEMO_TXT[6]="El primero solo imprimió los .tmp: find leyó (.log) O (.tmp Y -print), porque el
'y' pesa más que el 'o'. Los .log coincidieron, pero nadie los imprimió. Con
paréntesis (escapados con \\), el -print se aplica a todo el 'o'."

DEMO_TIT[7]="por dentro: el -delete mal ubicado"
DEMO_CMD[7]='mkdir prueba && touch prueba/a prueba/b prueba/x1
find prueba -name "x*"
find prueba -delete -name "x*"
ls prueba'
DEMO_TXT[7]="Primero, sin -delete: la lista muestra solo prueba/x1. Después, con -delete ANTES del
-name: find borró cada cosa que recorrió (a, b, x1 y la carpeta prueba) y recién
después preguntó por el nombre. No quedó nada. Por eso: probar sin -delete, y ponerlo
al final."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=uso
PASO_TXT[1]="Listá con find TODO lo que hay dentro de almacen/ (archivos, carpetas, ocultos)."
PASO_USO[1]='find +(\./)?almacen'
PASO_AYUDA[1]="find DÓNDE, sin condiciones: muestra todo el árbol."
PASO_AYUDA2[1]="Sin preguntas, find recorre almacen/ entero y a cada cosa le aplica la acción por
defecto, -print: mostrar su ruta. No hay nada que filtre, así que sale todo, las
subcarpetas y lo oculto incluidos. La forma:  find ___"
PASO_SOL[1]='find almacen'
PASO_OK[1]="Todo el árbol, con rutas completas.
Ahí está .cache.bin, que ls almacen no te mostraba, y todo lo que hay adentro de las
subcarpetas.
Lo 'oculto' es una convención del * de bash y de ls: find la ignora y recorre todo."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="¿Cuántos ARCHIVOS regulares hay en almacen/, contando subcarpetas y ocultos?"
PASO_RESP[2]='9'
PASO_AYUDA[2]="Hay un test de tipo para quedarte solo con archivos regulares. Para contar, pasale
la salida a wc -l con un pipe."
PASO_AYUDA2[2]="A cada cosa que recorre, find le pregunta '¿sos un archivo regular?' (-type f).
Las carpetas responden que no y quedan afuera. Cada ruta que sale es una línea, y wc
-l cuenta líneas."
PASO_SOL[2]='find almacen -type f | wc -l'
PASO_OK[2]="Nueve archivos.
-type f descartó las carpetas. Sin él habrías contado también almacen, sub, vacio,
vacio2, interno y profundo: 15.
Pensá en -type f como un filtro que va primero: casi toda búsqueda de archivos lo
necesita."

PASO_TIPO[3]=respuesta
PASO_TXT[3]="¿Cuántos archivos .log hay en todo almacen/?"
PASO_RESP[3]='4'
PASO_AYUDA[3]="-name con un patrón. Acordate de las comillas (demo 2)."
PASO_AYUDA2[3]="-name compara el NOMBRE de cada cosa (no la ruta entera) con el patrón. El patrón
lo tiene que comparar find, archivo por archivo: por eso va entre comillas, para que
bash no lo expanda antes con lo que hay en tu carpeta."
PASO_SOL[3]='find almacen -name "*.log" | wc -l'
PASO_OK[3]="Cuatro: a.log, b.log, c.log y sub/d.log.
El * de -name lo comparó find con el nombre de cada cosa que recorrió, también adentro
de las subcarpetas.
Acá sin comillas también habría funcionado, de casualidad: en la carpeta donde estás no
hay ningún .log. El paso que sigue te muestra qué pasa cuando sí hay."

PASO_TIPO[4]=respuesta
PASO_TXT[4]="El error típico. Corré estos dos comandos (el primero crea un .log en TU carpeta):
    touch prueba.log
    find almacen -name *.log | wc -l
¿Qué número da ahora, sin las comillas?"
PASO_RESP[4]='0|cero'
PASO_AYUDA[4]="Corrélos. Después mirá qué recibió find de verdad:  echo find almacen -name *.log"
PASO_AYUDA2[4]="Sin comillas, bash ve el * antes que nadie y lo expande en la carpeta donde estás
parado. Ahí hay un archivo que coincide: prueba.log. Entonces find recibe
-name prueba.log, y busca en almacen/ archivos que se llamen exactamente así."
PASO_SOL[4]='touch prueba.log; find almacen -name *.log | wc -l'
PASO_OK[4]="Cero: find buscó archivos llamados exactamente 'prueba.log' en almacen/, y no hay.
bash expandió *.log con los archivos de TU carpeta antes de que find arrancara. Las
comillas no son para find: son para que bash NO toque el patrón.
Lo peligroso es que en el paso anterior 'funcionaba' sin comillas. Un comando que
anda o no según la carpeta donde estás es un error esperando a pasar."

PASO_TIPO[5]=respuesta
PASO_TXT[5]="¿Cuántos archivos pesan MÁS de 2048 bytes?"
PASO_RESP[5]='4'
PASO_AYUDA[5]="-size con + y la unidad de bytes (c). Sumale -type f."
PASO_AYUDA2[5]="-size +2048c pregunta 'más de 2048 bytes', estricto: 2048 justos no entra. En
bytes (c) no hay redondeo. Y -type f evita que se cuele una carpeta que por casualidad
pese más."
PASO_SOL[5]='find almacen -type f -size +2048c | wc -l'
PASO_OK[5]="Cuatro: c.log, informe final.pdf, .cache.bin y f.dat.
b.log pesa justo 2048: 'más de' lo deja afuera. Así funcionan los bordes en find: + y
- son estrictos.
Si querés 'de 2048 en adelante': -size +2047c."

PASO_TIPO[6]=respuesta
PASO_TXT[6]="Pensalo antes de ejecutarlo: ¿cuántos archivos encuentra
find almacen -type f -size -1k ? Después comprobalo."
PASO_RESP[6]='1'
PASO_AYUDA[6]="Leé el aviso del redondeo en la teoría (aula teoria 2) o mirá el demo 3."
PASO_AYUDA2[6]="Con k, find primero redondea cada tamaño HACIA ARRIBA a KiB enteras: 1 byte, 100
o 500 son '1k'; 0 bytes es '0k'. Después compara: -1k es 'menos de 1', o sea 0. ¿Qué
archivos de almacen/ tienen 0 bytes?"
PASO_SOL[6]='find almacen -type f -size -1k | wc -l'
PASO_OK[6]="Uno: solo el archivo vacío (sub/e.tmp).
a.log (500 bytes) y 'viejo backup.tmp' (100) pesan menos de 1 KiB, pero find los
redondeó a 1k antes de comparar, y 1 no es menos que 1.
Para 'menos de 1 KiB' de verdad: -size -1024c. En bytes no hay redondeo."

PASO_TXT[7]="Mové a cuarentena/ todos los archivos .tmp de almacen/ (están en distintas carpetas
y uno tiene un espacio en el nombre), usando find."
PASO_AYUDA[7]="find encuentra los .tmp y -exec ejecuta mv por cada uno: {} es la ruta encontrada
y el comando termina con \\; . find pasa la ruta entera como UN argumento, así que el
espacio no rompe nada."
PASO_AYUDA2[7]="Por cada .tmp que encuentra, find arma el comando mv reemplazando {} por la ruta,
y lo ejecuta directamente, sin pasar por bash: la ruta 'almacen/viejo backup.tmp'
llega a mv como un solo argumento, con el espacio adentro. El \\; marca el final del
comando. (Con +, mv -t: es el paso que sigue.)"
PASO_SOL[7]='find almacen -name "*.tmp" -exec mv {} cuarentena/ \;'
PASO_OK[7]="Los dos .tmp están en cuarentena/, el del espacio incluido.
Con -exec no hay problema de espacios: find no pasa por el shell para armar los
argumentos, así que cada ruta llega entera.
Con  find … | xargs mv  se rompía: xargs corta en los espacios (demo 5)."
verificar_7() {
    check_conjunto_txt "cuarentena/ tiene los .tmp" "$(ls -A cuarentena 2>/dev/null | grep -v '^grandes$')" $'e.tmp\nviejo backup.tmp'
    check_eq "no quedan .tmp en almacen/" 0 "$(find almacen -name '*.tmp' | wc -l)"
}

PASO_TXT[8]="Creá cuarentena/grandes y COPIÁ ahí todos los archivos de almacen/ de más de 4000
bytes, usando -exec con + (una sola ejecución de cp)."
PASO_AYUDA[8]="Con + el {} tiene que ir al final, pero cp quiere el destino al final… cp tiene
una opción que pone el destino PRIMERO: -t DESTINO. Entonces: -exec cp -t DESTINO {} +"
PASO_AYUDA2[8]="Con +, find junta todas las rutas y las pone en el lugar del {}, que tiene que
ser lo último. cp normalmente es 'cp ORIGENES… DESTINO', con el destino al final, y eso
choca. Con -t DESTINO el destino va primero y los orígenes pueden ir al final, donde
find los quiere."
PASO_SOL[8]='mkdir cuarentena/grandes
find almacen -type f -size +4000c -exec cp -t cuarentena/grandes {} +'
PASO_OK[8]="Los tres archivos de más de 4000 bytes, copiados con UNA sola ejecución de cp.
-t puso el destino primero, y el {} quedó al final, donde + lo necesita.
-t es la llave para combinar mv o cp con {} + y con xargs (es lo que usaste en la
kata). Sin -type f, una carpeta que pesara más de 4000 también se copiaba."
verificar_8() {
    check_existe "existe cuarentena/grandes" cuarentena/grandes d
    check_conjunto_txt "cuarentena/grandes tiene los archivos de más de 4000 bytes" "$(ls -A cuarentena/grandes 2>/dev/null)" $'informe final.pdf\n.cache.bin\nf.dat'
    check_eq "los originales siguen en almacen/ (era copiar)" 3 "$(find almacen -type f -size +4000c | wc -l)"
}

PASO_TIPO[9]=uso
PASO_TXT[9]="Contá las líneas de todos los .log de almacen/ pasándole los nombres a wc -l con
-print0 y xargs -0."
PASO_USO[9]='-print0.*\|.*xargs +-0'
PASO_AYUDA[9]="find … -print0 | xargs -0 COMANDO : xargs arma la línea de comando con los nombres
que le llegan por el pipe."
PASO_AYUDA2[9]="-print0 hace que find escriba cada ruta terminada en el byte nulo (\\0) en vez
de un salto de línea. xargs lee lo que le llega por el pipe, lo corta (con -0, solo en
los \\0) y arma UN comando con todas las rutas al final: wc -l ruta1 ruta2…"
PASO_SOL[9]='find almacen -name "*.log" -print0 | xargs -0 wc -l'
PASO_OK[9]="wc -l recibió las cuatro rutas de una vez, armadas por xargs.
Son archivos de ceros sin saltos de línea, por eso wc dice 0: lo importante es el
mecanismo, que no se rompe con espacios ni con saltos de línea en los nombres.
-print0 | xargs -0 y -exec … + hacen casi lo mismo. xargs es más flexible (por ejemplo,
-P corre varios en paralelo)."

PASO_TXT[10]="Borrá con find todas las carpetas VACÍAS que haya dentro de almacen/ (hay una
vacía adentro de otra)."
PASO_AYUDA[10]="Combiná el tipo carpeta con el test de vacío, y la acción de borrar. Probá
primero sin la acción para ver qué encuentra."
PASO_AYUDA2[10]="Tres piezas, en este orden: -type d (solo carpetas), -empty (vacías) y -delete
al FINAL, para que solo borre las que pasaron las dos preguntas. Con -delete, find
recorre de abajo hacia arriba: primero lo de adentro. Corrélo primero sin -delete."
PASO_SOL[10]='find almacen -type d -empty -delete'
PASO_OK[10]="No quedan carpetas vacías, y las que tenían algo siguen.
-delete trabaja de abajo hacia arriba: borró interno, entonces vacio2 quedó vacía, y
cuando find llegó a ella también la borró.
Con -delete ANTES de las preguntas, find borraba todo lo que recorría (demo 7). Por eso
va al final, y siempre se prueba antes sin él."
verificar_10() {
    check_eq "no quedan carpetas vacías en almacen/" 0 "$(find almacen -type d -empty | wc -l)"
    check_existe "las carpetas con contenido siguen (almacen/sub)" almacen/sub/d.log f
}

PASO_TIPO[11]=respuesta
PASO_TXT[11]="¿Cuántos archivos de almacen/ se modificaron por última vez hace MÁS de 30 días?"
PASO_RESP[11]='2'
PASO_AYUDA[11]="Hay un test de find que cuenta días desde la última modificación, con + para
'más de'."
PASO_AYUDA2[11]="-mtime mira la fecha de modificación de cada archivo y la convierte en días
(enteros) hasta hoy. +30 es 'más de 30 días', -30 'menos de 30'. Sumale -type f, como
siempre que hablás de archivos."
PASO_SOL[11]='find almacen -type f -mtime +30 | wc -l'
PASO_OK[11]="Dos: a.log y c.log, que tienen 90 días.
-mtime cuenta días; -mmin cuenta minutos. Por eso importa conservar las fechas en un
respaldo (lección de crear y copiar): si no, todo parece de hoy.
Combinados con -delete limpian logs viejos:  find /var/log/app -name '*.log' -mtime
+30 -delete  (probado antes sin -delete)."

cierre() {
    cat <<'EOF'
  1. ¿Por qué  -name "*.log"  lleva comillas y qué pasa si no las ponés? ¿Quién compara
     el patrón: bash o find?
  2. ¿Por qué  find -size -1k  no encuentra un archivo de 500 bytes?
  3. ¿Qué diferencia hay entre  -exec CMD {} \;  y  -exec CMD {} + ? ¿Para qué sirve
     mv -t?
  4. ¿Qué problema resuelven -print0 y xargs -0?
  5. ¿Por qué  find dir -delete -name 'x*'  borra todo?
EOF
}
