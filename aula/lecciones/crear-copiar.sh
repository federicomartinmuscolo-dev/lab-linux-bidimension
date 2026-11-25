# Lección del Aula · crear, mover, copiar y borrar (desbloquea el átomo "crear-copiar")
LECCION_ID=crear-copiar
LECCION_TITULO="Crear, mover, copiar y borrar"
LECCION_ATOMO=crear-copiar
LECCION_MINUTOS=30
LECCION_COMANDOS="mkdir touch mv cp rm rmdir"

teoria() {
    cat <<'EOF'
Cinco comandos mueven todo el trabajo diario con archivos:

  mkdir CARPETA…       crea carpetas.  -p crea los padres que falten y no se queja si ya existe
  touch ARCHIVO…       crea archivos vacíos (si existen, solo les actualiza la fecha)
  mv ORIGEN DESTINO    mueve o renombra. Si DESTINO es una carpeta que existe, mueve ADENTRO
  cp ORIGEN DESTINO    copia.  -r copia carpetas (recursivo)
                               -p conserva permisos, dueño y FECHAS
                               -a "archivo": -r + -p + enlaces; la opción de los respaldos
  rm ARCHIVO…          borra (no hay papelera).  -r carpetas con contenido · -f sin preguntar
  rmdir CARPETA        borra una carpeta solo si está vacía (es la versión segura)

Las llaves {} las expande bash y se combinan:
  mkdir -p sitio/{css,js}        →  sitio/css  sitio/js
  mkdir -p a/{x,y}/{1,2}         →  a/x/1 a/x/2 a/y/1 a/y/2
  touch log{1..3}.txt            →  log1.txt log2.txt log3.txt

La trampa más famosa de cp -r (y de mv) es el destino:
  cp -r proyecto copia    si "copia" NO existe → se crea copia/ con el contenido de proyecto
                          si "copia" YA existe → queda copia/proyecto/  (una carpeta adentro)

Para copiar el CONTENIDO de una carpeta (ocultos incluidos) a otra que ya existe:
  cp -r proyecto/. destino/      el "." es la carpeta misma: entra todo, también .config
  cp -r proyecto/* destino/      ✗ el * no ve los ocultos: .config se queda afuera

Antes de borrar con comodines, mirá qué va a borrar:  ls -d patrón   o   echo patrón

Dónde leerlo:  man cp  →  /-a,   /-p,   /-r
               man mkdir → /-p      man rm → /-r      man mv → /-i
EOF
}

preparar() {
    mkdir -p proyecto/src deploy fotos_viejas basura/sub
    echo "# Proyecto" > proyecto/README.md
    echo "modo=produccion" > proyecto/.config
    echo 'int main(void) { return 0; }' > proyecto/src/main.c
    echo 'int suma(int a, int b) { return a + b; }' > proyecto/src/util.c
    echo "ideas para el año" > notas.txt
    echo "foto" > fotos_viejas/viaje.jpg
    echo "mapa" > fotos_viejas/mapa.png
    touch -d @1579100000 fotos_viejas/viaje.jpg fotos_viejas/mapa.png   # enero de 2020
    touch basura/temp1 basura/temp2 basura/sub/temp3
}

DEMO_TIT[1]="las llaves se combinan"
DEMO_CMD[1]='echo sitio/{css,js}/{a,b}.txt
mkdir -p arbol/{x,y}/{1,2}
find arbol'
DEMO_TXT[1]="bash generó las cuatro combinaciones antes de ejecutar nada. mkdir -p recibió 4 rutas."

DEMO_TIT[2]="mkdir con y sin -p"
DEMO_CMD[2]='mkdir uno/dos/tres
mkdir -p uno/dos/tres
find uno'
DEMO_TXT[2]="Sin -p, mkdir no crea los padres que faltan (uno y uno/dos). Con -p sí, y si ya
existe no da error: por eso -p es lo normal en scripts."

DEMO_TIT[3]="cp -r dos veces: la carpeta que aparece adentro"
DEMO_CMD[3]='cp -r proyecto copia
find copia -maxdepth 1
cp -r proyecto copia
find copia -maxdepth 1'
DEMO_TXT[3]="La primera vez 'copia' no existía y se creó como copia de proyecto. La segunda vez
YA existía, así que cp metió proyecto ADENTRO: apareció copia/proyecto."

DEMO_TIT[4]="cp contra cp -p: la fecha"
DEMO_CMD[4]='stat -c "%y  %n" fotos_viejas/viaje.jpg
cp fotos_viejas/viaje.jpg nueva.jpg
cp -p fotos_viejas/viaje.jpg conservada.jpg
stat -c "%y  %n" nueva.jpg conservada.jpg'
DEMO_TXT[4]="cp solo crea un archivo nuevo con fecha de ahora. cp -p (y cp -a) conserva la fecha
original: es lo que querés en un respaldo."

DEMO_TIT[5]="rmdir es la versión segura"
DEMO_CMD[5]='rmdir basura
rm -r basura
ls'
DEMO_TXT[5]="rmdir se niega si la carpeta tiene algo adentro. rm -r borra todo el árbol, sin papelera."

PASO_TXT[1]="Creá la carpeta sitio con tres subcarpetas adentro: css, js e img. Un solo comando."
PASO_AYUDA[1]="mkdir acepta varias rutas, y las llaves {a,b,c} generan varias rutas a partir de una:
sitio/{a,b} se convierte en sitio/a sitio/b. Si sitio no existe, mkdir necesita -p
para crearla en el camino."
PASO_SOL[1]='mkdir -p sitio/{css,js,img}'
PASO_OK[1]="bash convirtió sitio/{css,js,img} en tres rutas, y mkdir -p creó también sitio."
verificar_1() {
    local d
    for d in css js img; do check_existe "existe sitio/$d" "sitio/$d" d; done
}

PASO_TXT[2]="Creá backup/2026/01, backup/2026/02 y backup/2026/03 (backup todavía no existe)."
PASO_AYUDA[2]="Son tres carpetas a dos niveles de profundidad, y los padres no existen: llaves para
los meses y -p para los padres."
PASO_SOL[2]='mkdir -p backup/2026/{01,02,03}'
PASO_OK[2]="Sin -p habría fallado: backup y backup/2026 no existían."
verificar_2() {
    local d
    for d in 01 02 03; do check_existe "existe backup/2026/$d" "backup/2026/$d" d; done
}

PASO_TXT[3]="Creá dos archivos vacíos: sitio/index.html y sitio/css/estilo.css, en un solo comando."
PASO_AYUDA[3]="touch crea archivos vacíos y acepta varios nombres a la vez."
PASO_SOL[3]='touch sitio/index.html sitio/css/estilo.css'
PASO_OK[3]="touch crea el archivo si no existe; si existe, solo le cambia la fecha de modificación."
verificar_3() {
    check_existe "existe sitio/index.html" sitio/index.html f
    check_existe "existe sitio/css/estilo.css" sitio/css/estilo.css f
}

PASO_TXT[4]="Renombrá notas.txt a notas-2026.txt"
PASO_AYUDA[4]="En Linux no hay un comando aparte para renombrar: renombrar es mover a otro nombre
en la misma carpeta."
PASO_SOL[4]='mv notas.txt notas-2026.txt'
PASO_OK[4]="mv no copió nada: cambió el nombre en la carpeta. Por eso es instantáneo aunque el archivo sea enorme."
verificar_4() {
    check_falta "notas.txt ya no está" notas.txt
    check_existe "existe notas-2026.txt" notas-2026.txt f
    [ -f notas-2026.txt ] && check_eq "conserva su contenido" "ideas para el año" "$(cat notas-2026.txt)"
}

PASO_TXT[5]="Mové notas-2026.txt adentro de backup/2026/01/"
PASO_AYUDA[5]="Mismo comando que el paso anterior: cuando el destino es una carpeta que existe, mv
mete el archivo adentro con el mismo nombre."
PASO_SOL[5]='mv notas-2026.txt backup/2026/01/'
PASO_OK[5]="La barra final en backup/2026/01/ es una buena costumbre: si la carpeta no existiera, mv daría error en vez de renombrar."
verificar_5() {
    check_existe "está en backup/2026/01/notas-2026.txt" backup/2026/01/notas-2026.txt f
    check_falta "ya no está en la raíz" notas-2026.txt
}

PASO_TXT[6]="Hacé una copia completa de la carpeta proyecto llamada proyecto-copia."
PASO_AYUDA[6]="cp copia archivos; para copiar una carpeta con todo lo que tiene adentro necesita una
opción de recursivo. Como proyecto-copia no existe, se crea con el contenido."
PASO_SOL[6]='cp -r proyecto proyecto-copia'
PASO_OK[6]="Como proyecto-copia no existía, cp -r la creó como copia de proyecto (con .config incluido:
al copiar la carpeta entera no hay comodín que se salte los ocultos)."
verificar_6() {
    check_existe "existe proyecto-copia/src/main.c" proyecto-copia/src/main.c f
    check_existe "la copia incluye el oculto .config" proyecto-copia/.config f
    check_falta "no hay una carpeta proyecto adentro de la copia" proyecto-copia/proyecto
    check_existe "el original sigue en su lugar" proyecto/src/main.c f
}

PASO_TIPO[7]=respuesta
PASO_TXT[7]="Ahora corré OTRA VEZ exactamente el mismo comando del paso anterior. ¿Dónde quedó esta
segunda copia? Respondé con la ruta de la carpeta nueva que apareció."
PASO_RESP[7]='proyecto-copia/proyecto'
PASO_AYUDA[7]="Esta vez el destino ya existía. Mirá qué hay adentro de proyecto-copia con ls."
PASO_SOL[7]='cp -r proyecto proyecto-copia && ls -d proyecto-copia/proyecto'
PASO_OK[7]="Mismo comando, otro resultado: depende de si el destino existe. Es la trampa número uno de cp -r y mv."

PASO_TXT[8]="Borrá la carpeta duplicada proyecto-copia/proyecto, y SOLO esa."
PASO_AYUDA[8]="rm solo borra archivos; para una carpeta con contenido necesita la opción de recursivo.
Escribí la ruta completa y mirala dos veces antes del Enter."
PASO_SOL[8]='rm -r proyecto-copia/proyecto'
PASO_OK[8]="rm -r no tiene papelera. Una costumbre sana: ls -d RUTA antes de rm -r RUTA."
verificar_8() {
    check_falta "proyecto-copia/proyecto ya no existe" proyecto-copia/proyecto
    check_existe "el resto de proyecto-copia sigue ahí" proyecto-copia/src/main.c f
}

PASO_TXT[9]="La carpeta deploy/ ya existe y está vacía. Copiá adentro TODO el contenido de proyecto/,
ocultos incluidos, sin que aparezca una carpeta deploy/proyecto."
PASO_AYUDA[9]="Si copiás 'proyecto' a una carpeta que existe, aparece deploy/proyecto (el paso 7). Si
usás proyecto/*, el * no ve .config. La salida: copiar la carpeta '.' de adentro de
proyecto (proyecto/.), que es la carpeta misma con todo su contenido."
PASO_SOL[9]='cp -r proyecto/. deploy/'
PASO_OK[9]="proyecto/. significa 'el contenido de proyecto, todo'. Es la forma segura de volcar una carpeta en otra."
verificar_9() {
    check_existe "deploy/README.md" deploy/README.md f
    check_existe "deploy/.config (el oculto)" deploy/.config f
    check_existe "deploy/src/util.c" deploy/src/util.c f
    check_falta "no hay deploy/proyecto" deploy/proyecto
}

PASO_TXT[10]="Hacé un respaldo de fotos_viejas/ llamado fotos_respaldo que conserve las fechas
originales de los archivos (son de 2020)."
PASO_AYUDA[10]="cp -r copia, pero los archivos nuevos quedan con la fecha de hoy. Hay una opción que
conserva fechas y permisos, y otra que hace eso y además es recursiva (pensada para respaldos)."
PASO_SOL[10]='cp -a fotos_viejas fotos_respaldo'
PASO_OK[10]="cp -a = recursivo + conservar todo. Si una fecha cambia, un respaldo incremental cree que el archivo es nuevo."
verificar_10() {
    local f
    for f in viaje.jpg mapa.png; do
        if [ -f "fotos_respaldo/$f" ]; then
            check_eq "fotos_respaldo/$f conserva la fecha" "$(date -d @"$(stat -c %Y "fotos_viejas/$f")" +%F)" "$(date -d @"$(stat -c %Y "fotos_respaldo/$f")" +%F)"
        else
            fail "existe fotos_respaldo/$f" "un archivo" "no existe"
        fi
    done
}

PASO_TXT[11]="Borrá la carpeta basura/ con todo lo que tiene adentro."
PASO_AYUDA[11]="rmdir no puede: la carpeta no está vacía. Necesitás borrar recursivamente."
PASO_SOL[11]='rm -r basura'
PASO_OK[11]="Listo. rm -rf hace lo mismo sin preguntar nunca: con un comodín mal escrito es la forma más rápida de perder datos."
verificar_11() {
    check_falta "basura/ ya no existe" basura
    check_existe "todo lo demás sigue en su lugar" proyecto/README.md f
}

cierre() {
    cat <<'EOF'
  1. ¿Por qué  cp -r proyecto copia  dio dos resultados distintos la primera y la segunda vez?
  2. ¿Qué diferencia hay entre  cp -r proyecto/* destino/  y  cp -r proyecto/. destino/ ?
  3. ¿Para qué querés conservar las fechas en un respaldo? ¿Qué opción lo hace?
  4. ¿Por qué mv es instantáneo aunque el archivo pese 10 GB (si es en el mismo disco)?
EOF
}
