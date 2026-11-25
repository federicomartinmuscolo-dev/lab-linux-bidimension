# Lección del Aula · tar (desbloquea el átomo "tar-empaquetar")
LECCION_ID=tar-empaquetar
LECCION_TITULO="tar: empaquetar, comprimir y extraer"
LECCION_ATOMO=tar-empaquetar
LECCION_MINUTOS=35
LECCION_COMANDOS="tar gzip xz"

teoria() {
    cat <<'EOF'
tar junta muchos archivos y carpetas en UN archivo (un "tarball"), conservando las
rutas, los permisos y las fechas. Opcionalmente lo comprime. Es la base de los
respaldos y de cómo se distribuye software en Linux.

Siempre elegís UN modo y casi siempre -f:
  -c   crear            tar -cf respaldo.tar proyecto
  -t   listar           tar -tf respaldo.tar           (mirar sin extraer)
  -x   extraer          tar -xf respaldo.tar
  -f   ARCHIVO          el nombre del tar. Va AL FINAL del grupo de letras: -czf x.tar.gz
                        (con -cfz, el archivo se llamaría "z")

Compresión (al crear; al listar y extraer, GNU tar la detecta solo):
  -z  gzip  → .tar.gz / .tgz        -J  xz  → .tar.xz        -j  bzip2 → .tar.bz2

Las opciones que hacen la diferencia:
  -v                    verbose: muestra cada archivo (con -t, en formato largo)
  -C CARPETA            "parate en CARPETA" antes de empaquetar o de extraer
                          tar -czf src.tar.gz -C proyecto src   → rutas: src/...
                          tar -xzf x.tar.gz -C destino          → extrae adentro de destino
  --exclude='PATRÓN'    deja afuera lo que coincida (con comillas)
  --strip-components=N  al extraer, saca N niveles del principio de cada ruta

Al extraer podés nombrar miembros: solo salen esos (con su ruta interna EXACTA):
  tar -xzf x.tar.gz -C destino etc/db.conf

⚠ Regla de oro: antes de extraer un tar que no armaste vos, LISTALO (-t). Puede traer
rutas que pisan tus archivos o mil archivos sueltos en tu carpeta actual.

Dónde leerlo:  man tar  →  /-C,  /--exclude,  /--strip-components,  /-z
EOF
}

preparar() {
    mkdir -p proyecto/src proyecto/docs proyecto/logs
    echo "# Proyecto" > proyecto/README.md
    echo 'int main(void) { return 0; }' > proyecto/src/main.c
    echo 'int suma(int a, int b) { return a + b; }' > proyecto/src/util.c
    echo "trazas de depuración" > proyecto/src/debug.log
    echo "Guía de uso" > proyecto/docs/guia.md
    echo "log de la aplicación" > proyecto/logs/app.log
    # el archivo que "llegó de otro equipo"
    mkdir -p .armado/etc .armado/bin
    echo "puerto=8080" > .armado/etc/app.conf
    echo "puerto=9090" > .armado/etc/app.conf.bak
    echo "host=db01" > .armado/etc/db.conf
    printf '#!/bin/sh\necho corriendo\n' > .armado/bin/run.sh
    echo "Instrucciones" > .armado/LEEME.txt
    tar -czf entrega.tar.gz -C .armado etc bin LEEME.txt
    rm -rf .armado
}

DEMO_TIT[1]="crear, listar y listar en detalle"
DEMO_CMD[1]='tar -cf a.tar proyecto
tar -tf a.tar
tar -tvf a.tar'
DEMO_TXT[1]="-t muestra las rutas internas. Con -v, además, permisos, dueño, tamaño y fecha (como ls -l)."

DEMO_TIT[2]="las rutas internas: con y sin -C"
DEMO_CMD[2]='tar -czf b.tar.gz proyecto/src
tar -tzf b.tar.gz
tar -czf c.tar.gz -C proyecto src
tar -tzf c.tar.gz'
DEMO_TXT[2]="Lo que escribís es la ruta que queda guardada: proyecto/src/... Con -C proyecto, tar se para
adentro de proyecto y guarda src/... Al extraerlo, eso decide dónde aparecen los archivos."

DEMO_TIT[3]="la f va al final"
DEMO_CMD[3]='tar -cfz x.tar proyecto
ls'
DEMO_TXT[3]="Con -cfz, lo que sigue a la f es el nombre del archivo: tar intentó crear uno llamado 'z' y
meterle 'x.tar' (que no existe). Por eso: -czf, siempre la f al final."

DEMO_TIT[4]="mirar antes de extraer"
DEMO_CMD[4]='tar -tzf entrega.tar.gz
mkdir destino
tar -xzf entrega.tar.gz -C destino
find destino'
DEMO_TXT[4]="Primero la lista (rutas sin carpeta contenedora: si lo extraías acá, te llenaba el sandbox),
después la extracción adentro de una carpeta con -C."

PASO_TXT[1]="Creá respaldo.tar (sin comprimir) con toda la carpeta proyecto."
PASO_AYUDA[1]="Modo crear + -f con el nombre del archivo, y después lo que querés empaquetar. Sin
letras de compresión."
PASO_SOL[1]='tar -cf respaldo.tar proyecto'
PASO_OK[1]="respaldo.tar guarda proyecto/... con rutas relativas. Mirá su tamaño: un tar sin comprimir pesa
un poco más que la suma de sus archivos."
verificar_1() {
    check_existe "existe respaldo.tar" respaldo.tar f
    [ -f respaldo.tar ] || return 0
    if tar -tf respaldo.tar 2>/dev/null | grep -qx 'proyecto/src/main.c'; then pass "tiene proyecto/src/main.c adentro"
    else fail "tiene proyecto/src/main.c adentro" "la ruta proyecto/src/main.c" "no está (¿qué empaquetaste?)"; fi
    if gzip -t respaldo.tar 2>/dev/null || xz -t respaldo.tar 2>/dev/null; then fail "está sin comprimir" "un tar plano" "está comprimido"
    else pass "está sin comprimir"; fi
}

PASO_TIPO[2]=respuesta
PASO_TXT[2]="Sin extraerlo: ¿cuántos ARCHIVOS (no carpetas) hay dentro de respaldo.tar?"
PASO_RESP[2]='6'
PASO_AYUDA[2]="El modo listar muestra todas las entradas. Las carpetas aparecen terminadas en /, así
que podés contarlas a ojo o filtrar con grep -v '/\$' y contar con wc -l."
PASO_SOL[2]="tar -tf respaldo.tar | grep -v '/\$' | wc -l"
PASO_OK[2]="README, main.c, util.c, debug.log, guia.md y app.log. Listar es gratis: hacelo siempre antes de extraer."

PASO_TXT[3]="Creá respaldo.tar.gz: lo mismo, pero comprimido con gzip."
PASO_AYUDA[3]="Una letra más en el grupo: la de gzip. Acordate de que la f va última."
PASO_SOL[3]='tar -czf respaldo.tar.gz proyecto'
PASO_OK[3]="-z pasa el tar por gzip. La extensión .tar.gz es una convención para los humanos: tar mira el contenido."
verificar_3() {
    check_existe "existe respaldo.tar.gz" respaldo.tar.gz f
    [ -f respaldo.tar.gz ] || return 0
    if gzip -t respaldo.tar.gz 2>/dev/null; then pass "está comprimido con gzip"; else fail "está comprimido con gzip" "un archivo gzip" "otro formato"; fi
    if tar -tzf respaldo.tar.gz 2>/dev/null | grep -qx 'proyecto/src/main.c'; then pass "tiene proyecto/src/main.c adentro"
    else fail "tiene proyecto/src/main.c adentro" "la ruta proyecto/src/main.c" "no está"; fi
}

PASO_TXT[4]="Creá src.tar.gz (gzip) con la carpeta src de proyecto, pero de modo que ADENTRO las rutas
empiecen con src/ (no con proyecto/src/)."
PASO_AYUDA[4]="La ruta que escribís es la que se guarda. Hay una opción para que tar se pare dentro de
proyecto antes de empaquetar (demo 2)."
PASO_SOL[4]='tar -czf src.tar.gz -C proyecto src'
PASO_OK[4]="-C cambia de carpeta solo para tar. Así armás paquetes con rutas limpias sin moverte vos."
verificar_4() {
    check_existe "existe src.tar.gz" src.tar.gz f
    [ -f src.tar.gz ] || return 0
    local l; l=$(tar -tzf src.tar.gz 2>/dev/null)
    if grep -qx 'src/main.c' <<< "$l"; then pass "tiene src/main.c"; else fail "tiene src/main.c" "la ruta src/main.c" "$(head -n1 <<< "$l")…"; fi
    check_eq "todas las rutas empiezan con src/" 0 "$(grep -vc '^src/' <<< "$l")"
}

PASO_TXT[5]="Creá sin-logs.tar.gz con toda la carpeta proyecto, pero SIN ningún archivo .log (hay en
dos lugares distintos)."
PASO_AYUDA[5]="Hay una opción de exclusión que recibe un patrón. Ponelo entre comillas para que lo
interprete tar y no bash."
PASO_SOL[5]="tar -czf sin-logs.tar.gz --exclude='*.log' proyecto"
PASO_OK[5]="--exclude se aplica en todos los niveles. Muy útil para dejar afuera node_modules, .git o cachés."
verificar_5() {
    check_existe "existe sin-logs.tar.gz" sin-logs.tar.gz f
    [ -f sin-logs.tar.gz ] || return 0
    local l; l=$(tar -tzf sin-logs.tar.gz 2>/dev/null)
    check_eq "no tiene archivos .log" 0 "$(grep -c '\.log$' <<< "$l")"
    if grep -qx 'proyecto/README.md' <<< "$l"; then pass "tiene el resto del proyecto"; else fail "tiene el resto del proyecto" "proyecto/README.md adentro" "no está"; fi
}

PASO_TXT[6]="Creá docs.tar.xz, comprimido con XZ, con la carpeta proyecto/docs."
PASO_AYUDA[6]="Cada compresor tiene su letra: z para gzip, J (mayúscula) para xz, j para bzip2."
PASO_SOL[6]='tar -cJf docs.tar.xz proyecto/docs'
PASO_OK[6]="xz comprime más que gzip pero es más lento. Los paquetes del kernel se publican en .tar.xz."
verificar_6() {
    check_existe "existe docs.tar.xz" docs.tar.xz f
    [ -f docs.tar.xz ] || return 0
    if xz -t docs.tar.xz 2>/dev/null; then pass "está comprimido con xz"; else fail "está comprimido con xz" "un archivo xz" "otro formato"; fi
    if tar -tJf docs.tar.xz 2>/dev/null | grep -q 'docs/guia.md$'; then pass "tiene docs/guia.md"; else fail "tiene docs/guia.md" "la guía adentro" "no está"; fi
}

PASO_TIPO[7]=respuesta
PASO_TXT[7]="Te llegó entrega.tar.gz de otro equipo. SIN extraerlo: ¿cuántos archivos terminados
exactamente en .conf trae? (un .conf.bak no cuenta)"
PASO_RESP[7]='2'
PASO_AYUDA[7]="Listá su contenido y filtralo con grep: un patrón anclado al final de la línea (\$)."
PASO_SOL[7]="tar -tzf entrega.tar.gz | grep -c '\.conf\$'"
PASO_OK[7]="etc/app.conf y etc/db.conf. Fijate que las rutas no tienen carpeta contenedora: extraído acá, te desparramaba etc/, bin/ y LEEME.txt."

PASO_TXT[8]="Creá la carpeta recibido y extraé ahí adentro todo entrega.tar.gz (nada tiene que quedar
suelto en la raíz del sandbox)."
PASO_AYUDA[8]="Modo extraer + -f, y la opción que le dice a tar en qué carpeta pararse. La carpeta
tiene que existir antes."
PASO_SOL[8]='mkdir recibido
tar -xzf entrega.tar.gz -C recibido'
PASO_OK[8]="-C también sirve al extraer: es el destino. Sin él, todo cae en tu carpeta actual."
verificar_8() {
    check_existe "recibido/etc/app.conf" recibido/etc/app.conf f
    check_existe "recibido/bin/run.sh" recibido/bin/run.sh f
    check_existe "recibido/LEEME.txt" recibido/LEEME.txt f
    check_falta "no quedó etc/ suelto en la raíz" etc
    check_falta "no quedó LEEME.txt suelto en la raíz" LEEME.txt
}

PASO_TXT[9]="Creá la carpeta solo-db y extraé ahí SOLO el archivo etc/db.conf de entrega.tar.gz
(conservando su ruta interna). Nada más."
PASO_AYUDA[9]="Después del nombre del tar podés poner los miembros que querés sacar, con la ruta
EXACTA que muestra el listado."
PASO_SOL[9]='mkdir solo-db
tar -xzf entrega.tar.gz -C solo-db etc/db.conf'
PASO_OK[9]="Así se recupera un solo archivo de un respaldo enorme sin extraer todo."
verificar_9() {
    check_existe "existe solo-db/etc/db.conf" solo-db/etc/db.conf f
    check_eq "en solo-db hay un solo archivo" 1 "$(find solo-db -type f 2>/dev/null | wc -l)"
}

PASO_TXT[10]="Creá la carpeta plano y extraé ahí src.tar.gz de modo que main.c quede en plano/main.c
(sin la carpeta src/ en el medio)."
PASO_AYUDA[10]="Hay una opción de extracción que saca N niveles del principio de cada ruta interna. Acá
sobra un nivel: src/."
PASO_SOL[10]='mkdir plano
tar -xzf src.tar.gz -C plano --strip-components=1'
PASO_OK[10]="--strip-components=1 convirtió src/main.c en main.c. Clásico al instalar programas que vienen en programa-1.2/…"
verificar_10() {
    check_existe "existe plano/main.c" plano/main.c f
    check_existe "existe plano/util.c" plano/util.c f
    check_falta "no hay plano/src" plano/src
}

cierre() {
    cat <<'EOF'
  1. ¿Por qué  tar -cfz x.tar carpeta  no hace lo que querías?
  2. ¿Qué cambia en las rutas internas entre  tar -czf a.tgz proyecto/src  y  tar -czf a.tgz -C proyecto src ?
  3. ¿Por qué conviene listar (-t) un tar antes de extraerlo?
  4. ¿Cómo sacás un solo archivo de un respaldo de 50 GB?
EOF
}
