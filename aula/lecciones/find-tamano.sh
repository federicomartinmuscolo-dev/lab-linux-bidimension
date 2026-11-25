# Lección del Aula · buscar con find (desbloquea el átomo "find-tamano")
LECCION_ID=find-tamano
LECCION_TITULO="Buscar con find: tipo, nombre, tamaño, -exec"
LECCION_ATOMO=find-tamano
LECCION_MINUTOS=35
LECCION_COMANDOS="find xargs mv cp wc"

teoria() {
    cat <<'EOF'
find recorre un árbol de carpetas ENTERO (subcarpetas y ocultos incluidos) y se queda
con lo que cumple TODAS las condiciones que le pongas:

  find DÓNDE  CONDICIONES…  ACCIÓN

Condiciones de todos los días:
  -type f / d / l        archivo regular / carpeta / enlace simbólico
  -name 'PATRÓN'         por nombre, con comodines. ¡Con comillas! Si no, bash expande el
                         patrón antes y find recibe otra cosa.   -iname: sin mayúsculas
  -size N                por tamaño. Unidades: c bytes · k KiB · M MiB · G GiB
                           +N más de N   ·   -N menos de N   ·   N exactamente N
  -mtime N               días desde la última modificación (+30: hace más de 30 días)
  -empty                 archivos o carpetas vacíos
  -maxdepth N            no bajar más de N niveles
  ! COND   o  -not COND  niega;   COND1 -o COND2  "o"

⚠ El redondeo de -size: find redondea HACIA ARRIBA a la unidad. Un archivo de 500 bytes
"pesa" 1k para find, así que  -size -1k  solo encuentra archivos vacíos. Para bordes
exactos, usá bytes:  -size +2048c .

Acciones (si no ponés ninguna, es -print: muestra la ruta):
  -exec CMD {} \;        corre CMD una vez POR CADA resultado ({} es la ruta)
  -exec CMD {} +         junta muchos resultados en UNA ejecución (más rápido). {} tiene
                         que ir al final: para mv y cp usá -t DESTINO, que pone el destino primero
  -delete                borra lo encontrado (probá primero sin -delete)
  -print0                separa con el byte nulo, para pasárselo a  xargs -0  sin que
                         los espacios en los nombres rompan nada

Dónde leerlo:  man find  →  /-size,  /-exec,  /-print0,  /-mtime,  /-empty
               man xargs → /-0        man mv → /-t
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

DEMO_TIT[1]="find ve todo; ls solo lo de arriba"
DEMO_CMD[1]='ls almacen
find almacen'
DEMO_TXT[1]="ls no muestra .cache.bin ni lo que hay en sub/. find recorre todo el árbol, ocultos incluidos."

DEMO_TIT[2]="las comillas en -name"
DEMO_CMD[2]='touch x.log
find almacen -name *.log
find almacen -name "*.log"'
DEMO_TXT[2]="Sin comillas, bash vio x.log en la carpeta actual y cambió *.log por x.log: find buscó
archivos llamados exactamente x.log. Con comillas, el patrón le llega a find."

DEMO_TIT[3]="tamaños: más, exacto y el redondeo"
DEMO_CMD[3]='find almacen -type f -size +2048c
find almacen -type f -size 2048c
find almacen -type f -size -1k'
DEMO_TXT[3]="+2048c deja afuera a b.log (pesa justo 2048). -size -1k encontró solo el archivo vacío:
viejo backup.tmp pesa 100 bytes, pero find lo redondea a 1k, y 1 no es menos que 1."

DEMO_TIT[4]="-exec con \\; contra +"
DEMO_CMD[4]='find almacen -name "*.log" -exec echo uno: {} \;
find almacen -name "*.log" -exec echo todos: {} +'
DEMO_TXT[4]="Con \\; echo corrió cuatro veces. Con + corrió una sola vez con las cuatro rutas."

DEMO_TIT[5]="espacios en los nombres: -print0 y xargs -0"
DEMO_CMD[5]='find almacen -name "*.tmp" | xargs ls -l
find almacen -name "*.tmp" -print0 | xargs -0 ls -l'
DEMO_TXT[5]="xargs corta por espacios: 'viejo backup.tmp' se convirtió en dos nombres que no existen.
Con -print0 y -0 el separador es el byte nulo, que no puede aparecer en un nombre."

PASO_TIPO[1]=uso
PASO_TXT[1]="Listá con find TODO lo que hay dentro de almacen/ (archivos, carpetas, ocultos)."
PASO_USO[1]='find +(\./)?almacen'
PASO_AYUDA[1]="find DÓNDE, sin condiciones: muestra todo el árbol."
PASO_SOL[1]='find almacen'
PASO_OK[1]="Ahí está .cache.bin, que ls no te mostraba, y todo lo de las subcarpetas."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="¿Cuántos ARCHIVOS regulares hay en almacen/, contando subcarpetas y ocultos?"
PASO_RESP[2]='9'
PASO_AYUDA[2]="Hay un test de tipo para quedarte solo con archivos regulares. Para contar, pasale la
salida a wc -l con un pipe."
PASO_SOL[2]='find almacen -type f | wc -l'
PASO_OK[2]="-type f descarta las carpetas. Sin él habrías contado también almacen, sub, vacio…"

PASO_TIPO[3]=respuesta
PASO_TXT[3]="¿Cuántos archivos .log hay en todo almacen/?"
PASO_RESP[3]='4'
PASO_AYUDA[3]="-name con un patrón. Acordate de las comillas (demo 2)."
PASO_SOL[3]='find almacen -name "*.log" | wc -l'
PASO_OK[3]="a.log, b.log, c.log y sub/d.log. El * de -name lo interpreta find, que también mira adentro de las subcarpetas."

PASO_TIPO[4]=respuesta
PASO_TXT[4]="¿Cuántos archivos pesan MÁS de 2048 bytes?"
PASO_RESP[4]='4'
PASO_AYUDA[4]="-size con + y la unidad de bytes (c). Sumale -type f."
PASO_SOL[4]='find almacen -type f -size +2048c | wc -l'
PASO_OK[4]="b.log pesa justo 2048: 'más de' lo deja afuera. Así funcionan los bordes en find."

PASO_TIPO[5]=respuesta
PASO_TXT[5]="Pensalo antes de ejecutarlo: ¿cuántos archivos encuentra  find almacen -type f -size -1k ?
Después comprobalo."
PASO_RESP[5]='1'
PASO_AYUDA[5]="Leé el aviso del redondeo en la teoría (aula teoria) o mirá el demo 3."
PASO_SOL[5]='find almacen -type f -size -1k | wc -l'
PASO_OK[5]="Solo el vacío. Para 'menos de 1 KiB' de verdad: -size -1024c."

PASO_TXT[6]="Mové a cuarentena/ todos los archivos .tmp de almacen/ (están en distintas carpetas y
uno tiene un espacio en el nombre), usando find."
PASO_AYUDA[6]="find encuentra los .tmp y -exec ejecuta mv por cada uno: {} es la ruta encontrada y el
comando termina con \\; . find pasa la ruta entera como UN argumento, así que el
espacio no rompe nada."
PASO_SOL[6]='find almacen -name "*.tmp" -exec mv {} cuarentena/ \;'
PASO_OK[6]="Con -exec no hay problema de espacios: find no pasa por el shell para armar los argumentos."
verificar_6() {
    check_conjunto_txt "cuarentena/ tiene los .tmp" "$(ls -A cuarentena 2>/dev/null | grep -v '^grandes$')" $'e.tmp\nviejo backup.tmp'
    check_eq "no quedan .tmp en almacen/" 0 "$(find almacen -name '*.tmp' | wc -l)"
}

PASO_TXT[7]="Creá cuarentena/grandes y COPIÁ ahí todos los archivos de almacen/ de más de 4000
bytes, usando -exec con + (una sola ejecución de cp)."
PASO_AYUDA[7]="Con + el {} tiene que ir al final, pero cp quiere el destino al final… cp tiene una
opción que pone el destino PRIMERO: -t DESTINO. Entonces: -exec cp -t DESTINO {} +"
PASO_SOL[7]='mkdir cuarentena/grandes
find almacen -type f -size +4000c -exec cp -t cuarentena/grandes {} +'
PASO_OK[7]="-t es la llave para combinar mv o cp con {} + y con xargs."
verificar_7() {
    check_existe "existe cuarentena/grandes" cuarentena/grandes d
    check_conjunto_txt "cuarentena/grandes tiene los archivos de más de 4000 bytes" "$(ls -A cuarentena/grandes 2>/dev/null)" $'informe final.pdf\n.cache.bin\nf.dat'
    check_eq "los originales siguen en almacen/ (era copiar)" 3 "$(find almacen -type f -size +4000c | wc -l)"
}

PASO_TIPO[8]=uso
PASO_TXT[8]="Contá las líneas de todos los .log de almacen/ pasándole los nombres a wc -l con
-print0 y xargs -0."
PASO_USO[8]='-print0.*\|.*xargs +-0'
PASO_AYUDA[8]="find … -print0 | xargs -0 COMANDO : xargs arma la línea de comando con los nombres que
le llegan por el pipe."
PASO_SOL[8]='find almacen -name "*.log" -print0 | xargs -0 wc -l'
PASO_OK[8]="Son archivos de ceros sin saltos de línea, por eso wc dice 0: lo importante es el mecanismo,
que no se rompe con espacios."

PASO_TXT[9]="Borrá con find todas las carpetas VACÍAS que haya dentro de almacen/ (hay una vacía
adentro de otra)."
PASO_AYUDA[9]="Combiná el tipo carpeta con el test de vacío, y la acción de borrar. Probá primero sin
la acción para ver qué encuentra."
PASO_SOL[9]='find almacen -type d -empty -delete'
PASO_OK[9]="-delete trabaja de abajo hacia arriba: borró interno, y entonces vacio2 quedó vacía y también se borró."
verificar_9() {
    check_eq "no quedan carpetas vacías en almacen/" 0 "$(find almacen -type d -empty | wc -l)"
    check_existe "las carpetas con contenido siguen (almacen/sub)" almacen/sub/d.log f
}

PASO_TIPO[10]=respuesta
PASO_TXT[10]="¿Cuántos archivos de almacen/ se modificaron por última vez hace MÁS de 30 días?"
PASO_RESP[10]='2'
PASO_AYUDA[10]="Hay un test de find que cuenta días desde la última modificación, con + para 'más de'."
PASO_SOL[10]='find almacen -type f -mtime +30 | wc -l'
PASO_OK[10]="-mtime cuenta días; -mmin cuenta minutos. Combinados con -delete limpian logs viejos (con cuidado)."

cierre() {
    cat <<'EOF'
  1. ¿Por qué  -name "*.log"  lleva comillas y qué pasa si no las ponés?
  2. ¿Por qué  find -size -1k  no encuentra un archivo de 500 bytes?
  3. ¿Qué diferencia hay entre  -exec CMD {} \;  y  -exec CMD {} + ? ¿Para qué sirve mv -t?
  4. ¿Qué problema resuelven -print0 y xargs -0?
EOF
}
