# Lección del Aula · tar (desbloquea el átomo "tar-empaquetar")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
LECCION_ID=tar-empaquetar
LECCION_VERSION=2
LECCION_TITULO="tar: empaquetar, comprimir y extraer"
LECCION_ATOMO=tar-empaquetar
LECCION_MINUTOS=50
LECCION_COMANDOS="tar gzip xz file"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: una caja, y un compresor aparte"
teoria_1() {
    cat <<'EOF'
tar hace UNA sola cosa: mete muchos archivos y carpetas en UN archivo. Su nombre viene
de "tape archive": se inventó para grabar respaldos en cintas, que solo se pueden
escribir de corrido, un byte detrás del otro.

Por dentro, un tar es una fila: una ficha, un archivo, otra ficha, otro archivo…

   respaldo.tar
   ┌────────────────┬───────────┬────────────────┬───────────┬─────┐
   │ ficha:         │ los bytes │ ficha:         │ los bytes │ …   │
   │ proyecto/      │ de        │ proyecto/src/  │ de        │     │
   │ README.md      │ README.md │ main.c         │ main.c    │     │
   │ permisos, dueño│           │ permisos, dueño│           │     │
   │ fecha, tamaño  │           │ fecha, tamaño  │           │     │
   └────────────────┴───────────┴────────────────┴───────────┴─────┘

   Cada ficha guarda la RUTA del archivo (tal como la escribiste al crear: parte 3),
   sus permisos, su dueño y su fecha. Por eso un tar sirve de respaldo: al extraer,
   los archivos vuelven con todo eso.

tar NO comprime. Un tar pesa lo mismo que sus archivos, o más: guarda todo en
bloques de 512 bytes, así que dos archivos de 14 bytes dan un tar de 10240 (demo 5).

La compresión la hace OTRO programa (gzip, xz, bzip2), que recibe el tar entero y lo
achica. La letra de compresión de tar es un atajo para "pasalo por ese programa":

      tar -czf x.tar.gz proyecto              c: crear · z: por gzip
      es lo mismo que
      tar -cf - proyecto | gzip > x.tar.gz    el - después de la f es "a stdout"

   Por eso los nombres tienen dos extensiones: .tar (la caja) y .gz (el compresor).
   .tgz es la abreviatura de .tar.gz.

Esta separación es la filosofía de Unix otra vez: tar empaqueta, gzip comprime, y se
conectan. Por eso un .gz suelto (sin tar) es un solo archivo comprimido, y un .tar
suelto es una caja sin comprimir.

Demo 5: la caja y el compresor, por separado y juntos.
EOF
}

TEORIA_TIT[2]="Los modos y las letras: -c -t -x y la f al final"
teoria_2() {
    cat <<'EOF'
Siempre elegís UN modo:

   -c   crear        tar -cf respaldo.tar proyecto
   -t   listar       tar -tf respaldo.tar             (mirar adentro SIN extraer)
   -x   extraer      tar -xf respaldo.tar

y casi siempre -f ARCHIVO: el nombre del tar con el que trabajás. Sin -f, tar usa
stdin y stdout (así funciona en un pipe, como en la parte 1).

⚠ La f va AL FINAL del grupo de letras, porque lo que viene justo después es el
  nombre del archivo:

      tar -czf x.tar.gz proyecto     ✔  c, z, y f seguida del nombre
      tar -cfz x.tar.gz proyecto     ✘  para tar, el nombre es "z": crea un archivo
                                        llamado z, y trata de meterle "x.tar.gz" (que
                                        no existe) y proyecto

Compresión (se elige al CREAR):

   -z    gzip     .tar.gz  .tgz    rápido, el más común
   -J    xz       .tar.xz          comprime más, es más lento (los paquetes del kernel)
   -j    bzip2    .tar.bz2         intermedio, más viejo
   -a    según la extensión:  tar -caf x.tar.xz proyecto  elige xz solo

Al LISTAR y EXTRAER, GNU tar mira los primeros bytes del archivo (los números
mágicos, lección de binarios) y detecta la compresión. No mira la extensión: un
.tar.gz renombrado a .tar se abre igual (demo 6). Igual podés poner la letra.

Las opciones de todos los días:

   -v                 verbose: muestra cada archivo mientras trabaja. Con -t,
                      formato largo: permisos, dueño, tamaño y fecha (como ls -l)
   -C CARPETA         "parate en CARPETA" antes de seguir (parte 3)
   --exclude='PATRÓN' deja afuera lo que coincida, en todos los niveles

Las letras se pueden escribir pegadas con un guion (-czvf) o separadas (-c -z -v -f).
Incluso sin guion (tar czf), una costumbre vieja que vas a ver en tutoriales.

Demos 1 y 3: crear y listar, y la f mal ubicada.
EOF
}

TEORIA_TIT[3]="Las rutas internas: lo que escribís es lo que se guarda"
teoria_3() {
    cat <<'EOF'
tar guarda cada archivo con la ruta tal como se la diste al crear. Y al extraer, la
recrea a partir de la carpeta donde estás (o de la de -C). Así que la ruta que
escribís al crear decide DÓNDE van a aparecer los archivos al extraer.

   tar -czf a.tgz proyecto/src        adentro:  proyecto/src/main.c …
                                      al extraer, aparece proyecto/src/ entera

   tar -czf a.tgz -C proyecto src     adentro:  src/main.c …
                                      -C hizo que tar se parara en proyecto/ y desde
                                      ahí empaquetó src. Al extraer, aparece src/ sola

   -C afecta a lo que viene DESPUÉS en la línea, y vos no te movés de carpeta: solo
   tar, y solo para ese comando.

Las rutas absolutas pierden la / del principio:

   $ tar -cf abs.tar /home/alumno/proyecto/README.md
   tar: Removing leading `/' from member names
   adentro:  home/alumno/proyecto/README.md      ← relativa

   Es una protección: si se guardara /etc/passwd con la barra, al extraer se
   escribiría sobre TU /etc/passwd. Sin la barra, se extrae en ./etc/passwd.

Extraer solo una parte: nombrá los miembros después del archivo, con su ruta EXACTA
(la que muestra -t):

   tar -xzf entrega.tar.gz -C destino etc/db.conf     solo ese archivo, con su ruta
   tar -xzf entrega.tar.gz -C destino etc/            una carpeta entera
   Así se recupera un archivo de un respaldo de 50 GB sin extraer todo.

Sacar niveles del principio al extraer:

   tar -xzf src.tar.gz -C plano --strip-components=1
      src/main.c  →  main.c        (sacó 1 nivel: src/)
   Clásico al instalar programas que vienen empaquetados como programa-1.2/…

Dejar cosas afuera al crear, con un patrón entre comillas (para que lo use tar y no
bash):

   tar -czf x.tgz --exclude='*.log' --exclude='node_modules' proyecto

Demos 2, 7 y 9: las rutas con y sin -C, la / que se pierde, y --strip-components.
EOF
}

TEORIA_TIT[4]="Extraer con cuidado: listar antes, y lo que se pisa"
teoria_4() {
    cat <<'EOF'
Extraer un tar es escribir archivos en tu disco, con los nombres que eligió QUIEN lo
armó. Dos cosas pueden salir mal.

1) El "tarbomb": cientos de archivos sueltos en tu carpeta

   Si el tar no tiene una carpeta contenedora (adentro dice etc/, bin/, LEEME.txt y no
   entrega/etc/…), al extraerlo te llena la carpeta actual de cosas mezcladas con las
   tuyas.

   La regla de oro: antes de extraer un tar que no armaste vos, LISTALO.

      tar -tzf entrega.tar.gz | head          ¿tiene una carpeta contenedora?
      mkdir recibido && tar -xzf entrega.tar.gz -C recibido     extraelo aparte

   -C también sirve al extraer: es la carpeta de destino. Tiene que existir antes.

2) Extraer PISA sin avisar

   Si ya existe un archivo con el mismo nombre, tar lo reemplaza por el del tar, sin
   preguntar. Es lo mismo que mv y cp (lección de crear y copiar).

      $ echo "mi cambio" > proyecto/README.md
      $ tar -xf respaldo.tar
      $ cat proyecto/README.md
      # Proyecto                        ← tu cambio se perdió: volvió el del respaldo

   A veces es justo lo que querés (restaurar un respaldo). Si no:
      -k                       no pisa archivos que ya existen ("File exists")
      --keep-newer-files       no pisa los que son más nuevos que los del tar
      extraer en una carpeta aparte (-C) y comparar con diff (lección de diff)

Lo que vuelve con los archivos:

   tar conserva en las fichas los permisos y las fechas, y al extraer los restaura.
   El dueño se restaura solo si extraés como root; como usuario común, todo queda a tu
   nombre. Para respaldos de sistema, en el Acto III: sudo tar … --preserve-permissions.

Mirar adentro de un archivo del tar sin extraerlo:

   tar -xzf entrega.tar.gz -O etc/app.conf        -O manda el contenido a stdout

Demos 4 y 8: mirar antes de extraer, y el pisado (con y sin -k).
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ tar -cfz x.tar.gz proyecto   y aparece un archivo llamado "z"
    Lo que sigue a la f es el nombre del archivo.
    → tar -czf x.tar.gz proyecto   (la f al final)

  ✘ al extraer, los archivos aparecen en proyecto/src/ y los querías en src/
    La ruta que escribiste al crear es la que quedó guardada.
    → al crear:  -C proyecto src   ·   al extraer:  --strip-components=1

  ✘ extraer un tar ajeno y llenar tu carpeta de archivos sueltos
    No tenía carpeta contenedora.
    → listar con -t primero, y extraer con -C en una carpeta nueva

  ✘ extraer un respaldo y perder cambios que tenías
    tar pisa los archivos que ya existen, sin preguntar.
    → -k, o extraer aparte y comparar con diff

  ✘ tar -xzf x.tar.gz -C destino   y "Cannot open: No such file or directory"
    La carpeta de -C tiene que existir.
    → mkdir destino  antes

  ✘ tar -xzf x.tar.gz db.conf   y "Not found in archive"
    El miembro va con su ruta interna exacta.
    → tar -tzf x.tar.gz | grep db.conf   para ver la ruta, y usala tal cual

  ✘ --exclude=*.log   sin comillas
    bash puede expandir el patrón antes. Hoy anda; mañana, en otra carpeta, no.
    → --exclude='*.log'

  ✘ creer que .tar comprime
    tar solo empaqueta.   → -z, -J o -j

Machete:

  tar -cf x.tar d             crear                tar -czf x.tar.gz d    con gzip
  tar -cJf x.tar.xz d         con xz               tar -caf x.tar.xz d   según extensión
  tar -tf x.tar               listar               tar -tvf x.tar        en detalle
  tar -xf x.tar               extraer acá          tar -xf x.tar -C dest  en dest/
  tar -czf x.tgz -C padre d   rutas que empiezan en d/
  tar -czf x.tgz --exclude='*.log' d               sin los .log
  tar -xf x.tar ruta/interna  solo ese miembro     tar -xf x.tar -O ruta  a stdout
  tar -xf x.tar --strip-components=1               sin el primer nivel
  tar -xkf x.tar              sin pisar lo que existe
  tar -cf - d | gzip > x.tgz  lo mismo que -czf, con un pipe

Dónde leerlo:

  man tar   →  /-C       /--exclude       /--strip-components
            →  /-z       /-J              /-a, --auto-compress
            →  /-k, --keep-old-files
  info tar  →  el manual completo (GNU tar tiene uno muy detallado, con ejemplos)

Con esto ya podés ir a los pasos: aula paso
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

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="crear, listar y listar en detalle"
DEMO_CMD[1]='tar -cf a.tar proyecto
tar -tf a.tar
tar -tvf a.tar'
DEMO_TXT[1]="-t muestra las rutas guardadas en las fichas. Con -v, además, permisos, dueño, tamaño
y fecha de cada uno (como ls -l): todo eso viaja adentro del tar."

DEMO_TIT[2]="las rutas internas: con y sin -C"
DEMO_CMD[2]='tar -czf b.tar.gz proyecto/src
tar -tzf b.tar.gz
tar -czf c.tar.gz -C proyecto src
tar -tzf c.tar.gz'
DEMO_TXT[2]="Lo que escribís es la ruta que queda guardada: proyecto/src/... Con -C proyecto, tar
se para adentro de proyecto y guarda src/... Al extraerlo, eso decide dónde aparecen
los archivos."

DEMO_TIT[3]="la f va al final"
DEMO_CMD[3]='tar -cfz x.tar proyecto
ls'
DEMO_TXT[3]="Con -cfz, lo que sigue a la f es el nombre del archivo: tar creó uno llamado 'z' y
trató de meterle 'x.tar' (que no existe, por eso el error). Fijate el archivo z en el
ls. Por eso: -czf, siempre la f al final."

DEMO_TIT[4]="mirar antes de extraer"
DEMO_CMD[4]='tar -tzf entrega.tar.gz
mkdir destino
tar -xzf entrega.tar.gz -C destino
find destino'
DEMO_TXT[4]="Primero la lista: rutas sin carpeta contenedora (etc/, bin/, LEEME.txt). Si lo
extraías acá, te llenaba la carpeta. Después, la extracción adentro de una carpeta
nueva con -C: todo queda junto."

DEMO_TIT[5]="por dentro: la caja y el compresor"
DEMO_CMD[5]='tar -cf caja.tar proyecto
ls -l caja.tar
du -cb proyecto/README.md proyecto/src/*.c | tail -n 1
tar -cf - proyecto | gzip > con-pipe.tar.gz
tar -czf con-z.tar.gz proyecto
ls -l con-pipe.tar.gz con-z.tar.gz
file caja.tar con-z.tar.gz'
DEMO_TXT[5]="Los archivos suman pocos bytes, pero caja.tar pesa 10240: tar guarda todo en bloques
de 512 y no comprime nada. Con 'tar -cf -' tar escribe la caja a stdout, y gzip la
comprime: pesa lo mismo que con -z, porque -z es eso. file distingue la caja ('tar
archive') del comprimido ('gzip')."

DEMO_TIT[6]="por dentro: tar mira el contenido, no la extensión"
DEMO_CMD[6]='tar -czf de-verdad.tar.gz proyecto/docs
cp de-verdad.tar.gz disfrazado.tar
file disfrazado.tar
tar -tf disfrazado.tar'
DEMO_TXT[6]="disfrazado.tar se llama .tar, pero es un gzip (file lo dice). tar -tf, sin la z, lo
abrió igual: GNU tar leyó los primeros bytes (1f 8b, la firma de gzip, lección de
binarios) y detectó la compresión solo. La extensión es para los humanos."

DEMO_TIT[7]="por dentro: las rutas absolutas pierden la /"
DEMO_CMD[7]='tar -cf abs.tar "$PWD/proyecto/README.md"
tar -tf abs.tar'
DEMO_TXT[7]="tar avisó 'Removing leading /' y guardó la ruta sin la barra inicial. Es una
protección: al extraer, el archivo va a ir a ./home/…, adentro de donde estés, y no
va a pisar el original en /home/…"

DEMO_TIT[8]="extraer pisa sin avisar (y -k)"
DEMO_CMD[8]='tar -cf r.tar proyecto
echo "mi cambio sin guardar" > proyecto/README.md
tar -xf r.tar
cat proyecto/README.md
echo "mi cambio sin guardar" > proyecto/README.md
tar -xkf r.tar
cat proyecto/README.md'
DEMO_TXT[8]="La primera extracción reemplazó tu README.md por el del tar, sin preguntar: tu cambio
se perdió. Con -k (keep), tar se negó a pisar los que ya existían ('File exists') y tu
cambio quedó."

DEMO_TIT[9]="--strip-components: sacar niveles al extraer"
DEMO_CMD[9]='tar -czf s.tar.gz proyecto/src
mkdir uno dos
tar -xzf s.tar.gz -C uno
tar -xzf s.tar.gz -C dos --strip-components=2
find uno dos -type f'
DEMO_TXT[9]="En uno/ quedó la ruta completa: uno/proyecto/src/main.c. En dos/, con
--strip-components=2, tar sacó los dos primeros niveles (proyecto/ y src/) de cada
ruta: dos/main.c."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TXT[1]="Creá respaldo.tar (sin comprimir) con toda la carpeta proyecto."
PASO_AYUDA[1]="Modo crear + -f con el nombre del archivo, y después lo que querés empaquetar. Sin
letras de compresión."
PASO_AYUDA2[1]="tar -c arma la caja: recorre proyecto y escribe una ficha y los bytes de cada
cosa. -f le dice dónde escribir la caja (el nombre que sigue). Lo último de la línea
es qué empaquetar. La forma:  tar -c_ respaldo.tar proyecto  (la f al final)"
PASO_SOL[1]='tar -cf respaldo.tar proyecto'
PASO_OK[1]="respaldo.tar guarda proyecto/… con rutas relativas, permisos y fechas.
Mirá su tamaño (ls -l): pesa más que la suma de sus archivos, porque tar guarda todo
en bloques de 512 bytes y no comprime nada.
Si escribías -fc, tar tomaba 'c' como nombre de archivo y se quejaba: la f va al
final."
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
PASO_AYUDA[2]="El modo listar muestra todas las entradas. Las carpetas aparecen terminadas en /,
así que podés contarlas a ojo o filtrar con grep -v '/\$' y contar con wc -l."
PASO_AYUDA2[2]="tar -t lee las fichas de la caja una por una y muestra la ruta de cada una, sin
escribir nada en el disco. En las fichas de carpetas la ruta termina en /. Filtrá esas
(grep -v, con el \$ que ancla al final) y contá las líneas que quedan."
PASO_SOL[2]="tar -tf respaldo.tar | grep -v '/\$' | wc -l"
PASO_OK[2]="Seis: README.md, main.c, util.c, debug.log, guia.md y app.log.
tar -t leyó las fichas sin extraer nada. Listar es gratis y no toca tu disco.
Hacelo siempre antes de extraer un tar que no armaste vos (parte 4)."

PASO_TXT[3]="Creá respaldo.tar.gz: lo mismo, pero comprimido con gzip."
PASO_AYUDA[3]="Una letra más en el grupo: la de gzip. Acordate de que la f va última."
PASO_AYUDA2[3]="-z le dice a tar que pase la caja por gzip antes de escribirla. Es exactamente
lo mismo que  tar -cf - proyecto | gzip > respaldo.tar.gz . En el grupo de letras, la
z va en cualquier lugar menos después de la f."
PASO_SOL[3]='tar -czf respaldo.tar.gz proyecto'
PASO_OK[3]="respaldo.tar.gz: la misma caja, pasada por gzip.
-z es un atajo: tar armó la caja y se la dio a gzip para comprimir. Compará el tamaño
con respaldo.tar.
La extensión .tar.gz es una convención para los humanos: al extraer, tar mira el
contenido (demo 6)."
verificar_3() {
    check_existe "existe respaldo.tar.gz" respaldo.tar.gz f
    [ -f respaldo.tar.gz ] || return 0
    if gzip -t respaldo.tar.gz 2>/dev/null; then pass "está comprimido con gzip"; else fail "está comprimido con gzip" "un archivo gzip" "otro formato"; fi
    if tar -tzf respaldo.tar.gz 2>/dev/null | grep -qx 'proyecto/src/main.c'; then pass "tiene proyecto/src/main.c adentro"
    else fail "tiene proyecto/src/main.c adentro" "la ruta proyecto/src/main.c" "no está"; fi
}

PASO_TXT[4]="Creá src.tar.gz (gzip) con la carpeta src de proyecto, pero de modo que ADENTRO las
rutas empiecen con src/ (no con proyecto/src/)."
PASO_AYUDA[4]="La ruta que escribís es la que se guarda. Hay una opción para que tar se pare
dentro de proyecto antes de empaquetar (demo 2)."
PASO_AYUDA2[4]="tar guarda cada archivo con la ruta tal como la escribiste, contada desde donde
está parado. Si le decís 'proyecto/src', esa ruta queda adentro. Con -C proyecto, tar
se para en proyecto/ (vos no te movés) y desde ahí la ruta es solo 'src'. -C va antes
de lo que querés empaquetar."
PASO_SOL[4]='tar -czf src.tar.gz -C proyecto src'
PASO_OK[4]="Todas las rutas adentro empiezan con src/.
-C cambió de carpeta solo para tar y solo para este comando: vos seguís donde
estabas.
Con  tar -czf src.tar.gz proyecto/src  las rutas eran proyecto/src/…, y al extraer
aparecía la carpeta proyecto/ entera."
verificar_4() {
    check_existe "existe src.tar.gz" src.tar.gz f
    [ -f src.tar.gz ] || return 0
    local l; l=$(tar -tzf src.tar.gz 2>/dev/null)
    if grep -qx 'src/main.c' <<< "$l"; then pass "tiene src/main.c"; else fail "tiene src/main.c" "la ruta src/main.c" "$(head -n1 <<< "$l")…"; fi
    check_eq "todas las rutas empiezan con src/" 0 "$(grep -vc '^src/' <<< "$l")"
}

PASO_TXT[5]="Creá sin-logs.tar.gz con toda la carpeta proyecto, pero SIN ningún archivo .log
(hay en dos lugares distintos)."
PASO_AYUDA[5]="Hay una opción de exclusión que recibe un patrón. Ponelo entre comillas para que
lo interprete tar y no bash."
PASO_AYUDA2[5]="--exclude='PATRÓN' hace que tar, mientras recorre proyecto, compare el nombre de
cada cosa con el patrón y saltee las que coinciden, en todos los niveles. El patrón lo
tiene que comparar tar (como -name en find): por eso las comillas."
PASO_SOL[5]="tar -czf sin-logs.tar.gz --exclude='*.log' proyecto"
PASO_OK[5]="sin-logs.tar.gz tiene todo el proyecto menos los dos .log.
--exclude se aplicó en todos los niveles: src/debug.log y logs/app.log quedaron
afuera.
Muy útil para dejar afuera node_modules, .git o cachés. Con varias exclusiones, un
--exclude por patrón."
verificar_5() {
    check_existe "existe sin-logs.tar.gz" sin-logs.tar.gz f
    [ -f sin-logs.tar.gz ] || return 0
    local l; l=$(tar -tzf sin-logs.tar.gz 2>/dev/null)
    check_eq "no tiene archivos .log" 0 "$(grep -c '\.log$' <<< "$l")"
    if grep -qx 'proyecto/README.md' <<< "$l"; then pass "tiene el resto del proyecto"; else fail "tiene el resto del proyecto" "proyecto/README.md adentro" "no está"; fi
}

PASO_TXT[6]="Creá docs.tar.xz, comprimido con XZ, con la carpeta proyecto/docs."
PASO_AYUDA[6]="Cada compresor tiene su letra: z para gzip, J (mayúscula) para xz, j para bzip2."
PASO_AYUDA2[6]="Es el paso 3 con otro compresor: la letra de xz es la J mayúscula (la j
minúscula es bzip2: no las confundas). tar arma la misma caja y se la pasa a xz en vez
de a gzip. También existe -a, que elige el compresor según la extensión del nombre."
PASO_SOL[6]='tar -cJf docs.tar.xz proyecto/docs'
PASO_OK[6]="docs.tar.xz, comprimido con xz.
xz comprime más que gzip pero es más lento. Los paquetes del kernel de Linux se
publican en .tar.xz.
Con  tar -caf docs.tar.xz proyecto/docs  tar elegía xz solo, mirando la extensión."
verificar_6() {
    check_existe "existe docs.tar.xz" docs.tar.xz f
    [ -f docs.tar.xz ] || return 0
    if xz -t docs.tar.xz 2>/dev/null; then pass "está comprimido con xz"; else fail "está comprimido con xz" "un archivo xz" "otro formato"; fi
    if tar -tJf docs.tar.xz 2>/dev/null | grep -q 'docs/guia.md$'; then pass "tiene docs/guia.md"; else fail "tiene docs/guia.md" "la guía adentro" "no está"; fi
}

PASO_TIPO[7]=respuesta
PASO_TXT[7]="Te llegó entrega.tar.gz de otro equipo. SIN extraerlo: ¿cuántos archivos
terminados exactamente en .conf trae? (un .conf.bak no cuenta)"
PASO_RESP[7]='2'
PASO_AYUDA[7]="Listá su contenido y filtralo con grep: un patrón anclado al final de la línea
(\$)."
PASO_AYUDA2[7]="tar -t te da una ruta por línea. grep con '\\.conf\$' deja pasar solo las que
TERMINAN en .conf (el \$ es 'fin de línea', y el \\. es un punto literal). Así
app.conf.bak queda afuera: después del .conf viene .bak. -c cuenta las que pasaron."
PASO_SOL[7]="tar -tzf entrega.tar.gz | grep -c '\.conf\$'"
PASO_OK[7]="Dos: etc/app.conf y etc/db.conf.
Fijate que las rutas no tienen carpeta contenedora: etc/, bin/ y LEEME.txt van
directo. Extraído acá, te desparramaba todo en el sandbox.
Sin el \$, grep contaba también app.conf.bak: anclar a la estructura, otra vez."

PASO_TXT[8]="Creá la carpeta recibido y extraé ahí adentro todo entrega.tar.gz (nada tiene que
quedar suelto en la raíz del sandbox)."
PASO_AYUDA[8]="Modo extraer + -f, y la opción que le dice a tar en qué carpeta pararse. La
carpeta tiene que existir antes."
PASO_AYUDA2[8]="Al extraer, tar recrea cada ruta de las fichas a partir de la carpeta donde está
parado. Con -C recibido, se para en recibido/ antes de escribir, y etc/, bin/ y
LEEME.txt aparecen adentro. -C no crea la carpeta: mkdir primero."
PASO_SOL[8]='mkdir recibido
tar -xzf entrega.tar.gz -C recibido'
PASO_OK[8]="Todo quedó adentro de recibido/, y nada suelto en el sandbox.
-C también sirve al extraer: es el destino. Sin él, todo caía en tu carpeta actual,
mezclado con tus archivos.
Si recibido/ no existía, tar daba 'Cannot open: No such file or directory'."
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
PASO_AYUDA2[9]="Lo que va después de las opciones son los 'miembros': las rutas internas que
querés extraer. tar recorre las fichas y solo escribe las que coinciden exactamente.
La ruta es la que viste con -t: etc/db.conf (no db.conf solo). Y -C, como en el paso
8, para el destino."
PASO_SOL[9]='mkdir solo-db
tar -xzf entrega.tar.gz -C solo-db etc/db.conf'
PASO_OK[9]="solo-db/etc/db.conf, y nada más.
tar recorrió las fichas y escribió solo la que coincidía con el miembro que pediste,
con su ruta interna.
Así se recupera un solo archivo de un respaldo de 50 GB sin extraer todo. Con db.conf
solo, sin el etc/, tar respondía 'Not found in archive'."
verificar_9() {
    check_existe "existe solo-db/etc/db.conf" solo-db/etc/db.conf f
    check_eq "en solo-db hay un solo archivo" 1 "$(find solo-db -type f 2>/dev/null | wc -l)"
}

PASO_TXT[10]="Creá la carpeta plano y extraé ahí src.tar.gz de modo que main.c quede en
plano/main.c (sin la carpeta src/ en el medio)."
PASO_AYUDA[10]="Hay una opción de extracción que saca N niveles del principio de cada ruta
interna. Acá sobra un nivel: src/."
PASO_AYUDA2[10]="Las rutas guardadas en src.tar.gz empiezan con src/ (paso 4). Al extraer, tar
puede recortar los primeros N pedazos de cada ruta antes de escribirla: con N=1,
src/main.c pasa a ser main.c. La opción es larga: --strip-components=N."
PASO_SOL[10]='mkdir plano
tar -xzf src.tar.gz -C plano --strip-components=1'
PASO_OK[10]="plano/main.c y plano/util.c, sin src/ en el medio.
--strip-components=1 recortó el primer nivel de cada ruta: src/main.c pasó a ser
main.c.
Clásico al instalar programas que vienen empaquetados como programa-1.2/bin/…: con
--strip-components=1, lo de adentro va directo a tu carpeta."
verificar_10() {
    check_existe "existe plano/main.c" plano/main.c f
    check_existe "existe plano/util.c" plano/util.c f
    check_falta "no hay plano/src" plano/src
}

PASO_TIPO[11]=respuesta
PASO_TXT[11]="El error típico. Corré estos dos comandos:
    echo 'mi cambio' > proyecto/README.md
    tar -xf respaldo.tar
(respaldo.tar lo creaste en el paso 1). ¿Qué dice ahora proyecto/README.md? (copiá el
texto)"
PASO_RESP[11]='# Proyecto|proyecto'
PASO_AYUDA[11]="Corrélos y mirá con  cat proyecto/README.md . ¿tar te preguntó algo?"
PASO_AYUDA2[11]="respaldo.tar tiene una ficha de proyecto/README.md, con el contenido de cuando
lo creaste. Al extraer, tar escribe cada archivo de la caja en su ruta. Si ya hay un
archivo ahí, por defecto lo reemplaza, sin preguntar."
PASO_SOL[11]="echo 'mi cambio' > proyecto/README.md; tar -xf respaldo.tar; cat proyecto/README.md"
PASO_OK[11]="'# Proyecto': tu cambio se perdió, y tar no preguntó nada.
Al extraer, tar reemplazó el README.md que existía por el del respaldo. Es lo que
querés cuando restaurás, y lo que NO querés cuando tenías cambios.
Para que no pase: -k (no pisa nada que exista), o extraer en una carpeta aparte con -C
y comparar con diff (lección de diff)."

cierre() {
    cat <<'EOF'
  1. ¿Por qué  tar -cfz x.tar carpeta  no hace lo que querías?
  2. ¿Qué cambia en las rutas internas entre  tar -czf a.tgz proyecto/src  y
     tar -czf a.tgz -C proyecto src ?
  3. ¿Por qué conviene listar (-t) un tar antes de extraerlo? ¿Qué más puede salir mal
     al extraer?
  4. ¿Cómo sacás un solo archivo de un respaldo de 50 GB?
  5. ¿Qué hace tar y qué hace gzip en un .tar.gz?
EOF
}
