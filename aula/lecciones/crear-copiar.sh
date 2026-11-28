# Lección del Aula · crear, mover, copiar y borrar (desbloquea el átomo "crear-copiar")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
LECCION_ID=crear-copiar
LECCION_VERSION=2
LECCION_TITULO="Crear, mover, copiar y borrar"
LECCION_ATOMO=crear-copiar
LECCION_MINUTOS=45
LECCION_COMANDOS="mkdir touch mv cp rm rmdir"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: una carpeta es una lista de nombres"
teoria_1() {
    cat <<'EOF'
Para entender qué hacen de verdad mkdir, mv, cp y rm (y por qué unos son instantáneos y
otros tardan), hace falta una idea que la lección de enlaces desarrolla entera:

   Un archivo tiene dos partes separadas:
     · sus DATOS (el contenido, en el disco) más su ficha: tamaño, dueño, fechas.
       Esa ficha se llama INODO, y tiene un número.
     · su NOMBRE, que vive en otro lado: adentro de una carpeta.

   Una carpeta no "contiene" archivos: es una LISTA de nombres, y cada nombre apunta a
   un inodo.

        carpeta docs/                       el disco
        ┌──────────────────────┐
        │ notas.txt   → 3681 ──┼──────►  inodo 3681: "ideas para el año"
        │ plan.md     → 3702 ──┼──────►  inodo 3702: "# Plan"
        └──────────────────────┘

Con ese dibujo, cada comando es otra cosa:

   mkdir    crea una carpeta nueva (una lista vacía) y anota su nombre en la de arriba
   touch    si el nombre no existe, crea un inodo vacío y lo anota; si existe, solo
            le actualiza la fecha en la ficha
   mv       en el MISMO disco, no toca los datos: borra el nombre de una lista y lo
            escribe en otra (o con otro nombre). Por eso es INSTANTÁNEO aunque el
            archivo pese 10 GB: el inodo es el mismo.
   cp       crea un inodo NUEVO y copia los datos byte por byte. Tarda según el
            tamaño, y el resultado es independiente: cambiar uno no cambia el otro.
   rm       saca el nombre de la lista. Cuando un inodo se queda sin nombres, el
            sistema libera su espacio. No hay papelera: no hay "deshacer".

¿Y "el mismo disco"? En realidad es "el mismo sistema de archivos" (la misma
partición). Entre dos particiones distintas no se puede mover un nombre a otra lista:
mv tiene que copiar los datos y después borrar el original. Ahí sí tarda.

Este modelo explica la trampa principal de la lección: cp y mv deciden qué hacer
según si el destino EXISTE como carpeta o no (parte 3).

Para verlo:  aula demo 6  muestra que mv conserva el número de inodo y cp no.
EOF
}

TEORIA_TIT[2]="Crear: mkdir, touch y las llaves"
teoria_2() {
    cat <<'EOF'
mkdir CARPETA…        crea una o varias carpetas

   mkdir uno/dos/tres         falla si uno/ o uno/dos/ no existen: mkdir crea UNA
                              carpeta por nombre, y no inventa las de arriba
   mkdir -p uno/dos/tres      -p (parents) crea los padres que falten, y si la
                              carpeta ya existe NO da error. Por eso en los scripts
                              casi siempre se usa -p: el script se puede correr dos
                              veces sin romperse.

touch ARCHIVO…        crea archivos vacíos

   Si el archivo no existe, lo crea vacío. Si YA existe, no lo toca por dentro: solo
   le pone la fecha de modificación de ahora (para eso se inventó, en realidad).
   touch -d '2020-01-15' f    le pone esa fecha (útil para probar respaldos)

Las llaves: generar muchos nombres de una (lección de comodines)

   bash las expande ANTES de ejecutar, así que el comando recibe todas las rutas:

   mkdir -p sitio/{css,js,img}        →  sitio/css  sitio/js  sitio/img
   mkdir -p backup/2026/{01..12}      →  los 12 meses, con el cero adelante
   mkdir -p a/{x,y}/{1,2}             →  a/x/1  a/x/2  a/y/1  a/y/2  (se multiplican)
   touch log{1..3}.txt                →  log1.txt  log2.txt  log3.txt

   Probalo antes con echo:   echo a/{x,y}/{1,2}   te muestra las 4 rutas.

rmdir: el borrado seguro de carpetas

   rmdir CARPETA      borra la carpeta solo si está VACÍA. Si tiene algo, se niega.
   rmdir -p a/b/c     borra c, y después b y a si quedaron vacías

   Es la forma de limpiar carpetas sin riesgo: si te equivocaste de carpeta y tenía
   cosas, rmdir te frena.

Demos 1, 2 y 10: las llaves, mkdir con y sin -p, y touch sobre un archivo que ya
existe.
EOF
}

TEORIA_TIT[3]="Mover y copiar: la regla del destino"
teoria_3() {
    cat <<'EOF'
mv ORIGEN DESTINO     mueve o renombra (en Linux, renombrar ES mover)
cp ORIGEN DESTINO     copia            (cp -r para carpetas)

LA REGLA que decide qué hacen, y que explica casi todas las sorpresas:

   ¿DESTINO es una carpeta que YA existe?
       SÍ  →  el origen va ADENTRO, con su mismo nombre:   destino/origen
       NO  →  el origen pasa a LLAMARSE destino

   mv notas.txt docs/          docs/ existe → queda docs/notas.txt
   mv notas.txt notas2.txt     no existe    → se renombra
   cp -r proyecto copia        la primera vez (copia no existe) → copia/ es la copia
   cp -r proyecto copia        la segunda vez (copia SÍ existe) → copia/proyecto/  ✘

   El mismo comando, dos resultados distintos, según cómo esté el disco. Por eso en
   un script conviene ser explícito.

La barra final, como protección: escribí  destino/  cuando querés que sea una carpeta.
   mv informe.txt archivo/     si archivo/ no existe, da error en vez de crear un
                               ARCHIVO llamado "archivo" (o pisar uno).

Copiar el CONTENIDO de una carpeta a otra que ya existe:
   cp -r proyecto/. destino/   "." es la carpeta misma: entra todo, ocultos incluidos,
                               sin que aparezca destino/proyecto
   cp -r proyecto/* destino/   ✘ el * no ve los ocultos (lección de comodines)

⚠ mv y cp PISAN sin avisar. Si el destino es un archivo que existe, lo reemplazan:
   $ echo nuevo > y; mv y informe.txt      el informe viejo desapareció, sin aviso
   -i      pregunta antes de pisar ("¿sobrescribir?")
   -n      mv -n no pisa nunca (en cp, la forma nueva es  cp --update=none)
   -b      hace una copia de respaldo del que iba a pisar (informe.txt~)

Qué conserva una copia:
   cp f g        un archivo nuevo, con la fecha de AHORA y vos como dueño
   cp -p f g     conserva fechas, permisos y (si sos root) el dueño
   cp -a d e     "archivo": recursivo + conserva todo + copia los enlaces simbólicos
                 COMO enlaces. Es la opción de los respaldos.

   ¿Por qué importan las fechas? Sin ellas, todo parece "modificado hoy": un respaldo
   incremental vuelve a copiar todo, y find -mtime (lección de find) te miente.

Demos 3, 4, 7 y 8: cp -r dos veces, la fecha, -a con un enlace, y el pisado.
EOF
}

TEORIA_TIT[4]="Borrar: rm no tiene papelera"
teoria_4() {
    cat <<'EOF'
rm ARCHIVO…          saca el nombre de la carpeta. Si era el último nombre del inodo,
                     los datos se liberan. No hay papelera ni "deshacer".

   rm f                    un archivo
   rm -r carpeta           una carpeta con TODO lo que tiene adentro (recursivo)
   rm -i f                 pregunta antes de cada uno
   rm -I *.log             pregunta UNA vez si son más de 3 (un buen término medio)
   rm -f f                 no pregunta nunca y no se queja si no existe
   rm -rf carpeta          las dos: borra todo sin preguntar. La más peligrosa.

Por qué rm con comodines es peligroso: rm no ve el comodín (lección de comodines).
Recibe la lista que armó bash y borra todo lo que esté en ella, sin preguntar.

   rm -r temp*             temp1, temp2… y también temp-guardar/ si existe
   rm -r basura *          ← un ESPACIO de más: "basura" y "*" son dos argumentos.
                           El * es TODO lo de la carpeta actual.

   El método: el MISMO comando con echo adelante. Ves la lista exacta que recibiría rm:

      $ echo rm -r temp*
      rm -r temp1 temp2 temp-guardar         ← ahí está el problema, antes de que pase

   O  ls -d temp*  : lista lo que coincide sin entrar en las carpetas.

Archivos con nombres molestos:
   rm -- -archivo          un nombre que empieza con guion: -- dice "acá terminan
                           las opciones", así rm no lo lee como una opción
   rm 'mi archivo.txt'     con espacios: entre comillas
   rm 'dia[1-3].txt'       con corchetes: entre comillas, para que bash no expanda

Antes de borrar algo importante, preguntate: ¿hay copia? En un servidor real, el
borrado irreversible es de los errores más caros que existen.

Demos 5 y 9: rmdir contra rm -r, y el espacio de más (con echo, sin riesgo).
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ cp -r proyecto copia   (por segunda vez)   y aparece copia/proyecto
    Si el destino existe como carpeta, cp mete el origen ADENTRO.
    → cp -r proyecto/. copia/   para volcar el contenido

  ✘ cp -r carpeta/* respaldo/   y faltan los ocultos
    El * no ve los nombres que empiezan con punto.
    → cp -r carpeta/. respaldo/   (o cp -a, para conservar todo)

  ✘ mkdir a/b/c   y "No such file or directory"
    mkdir no crea los padres que faltan.
    → mkdir -p a/b/c

  ✘ un respaldo con todas las fechas de hoy
    cp sin opciones crea archivos nuevos.
    → cp -a  (o cp -p para archivos sueltos)

  ✘ mv nuevo.txt informe.txt   y el informe viejo se perdió
    mv y cp pisan el destino sin preguntar.
    → mv -i  o  mv -n   (cp -i  o  cp --update=none)

  ✘ mv informe.txt archivo   y en vez de moverlo a la carpeta, lo renombró
    La carpeta archivo/ no existía.
    → mv informe.txt archivo/   (con la barra: si no existe, da error)

  ✘ rm -r temp*   y se fue algo que no querías
    El comodín abarcó más de lo que pensabas.
    → echo rm -r temp*  primero

  ✘ rmdir carpeta   y "Directory not empty"
    rmdir solo borra carpetas vacías: está haciendo su trabajo.
    → si de verdad querés borrar todo: rm -r (mirando antes qué hay adentro)

Machete:

  mkdir -p a/b/c              crear con padres      mkdir -p x/{a,b}   varias
  touch f                     crear vacío o actualizar la fecha
  mv a b                      renombrar             mv a dir/          mover adentro
  mv -i · mv -n · mv -b       preguntar · no pisar · respaldar el pisado
  cp f g                      copiar                cp -r d e          una carpeta
  cp -r d/. e/                el contenido de d en e (ocultos incluidos)
  cp -a d e                   respaldo: conserva fechas, permisos y enlaces
  rm f · rm -r d · rm -i f    borrar · carpeta · preguntando
  rmdir d                     borrar carpeta vacía (la segura)
  echo rm -r patrón           ver qué borraría, ANTES

Dónde leerlo:

  man cp     →  /-a     /-p     /-r     /--update
  man mv     →  /-i     /-n     /-b
  man mkdir  →  /-p
  man rm     →  /-r     /-i     /-I     /-f
  info coreutils  →  el manual completo de todos estos (cp y mv tienen capítulo propio)

Con esto ya podés ir a los pasos: aula paso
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

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="las llaves se combinan"
DEMO_CMD[1]='echo sitio/{css,js}/{a,b}.txt
mkdir -p arbol/{x,y}/{1,2}
find arbol'
DEMO_TXT[1]="bash generó las cuatro combinaciones antes de ejecutar nada (2 × 2), y mkdir -p
recibió 4 rutas. find muestra el árbol que quedó, con las carpetas intermedias que -p
creó en el camino."

DEMO_TIT[2]="mkdir con y sin -p"
DEMO_CMD[2]='mkdir uno/dos/tres
mkdir -p uno/dos/tres
mkdir -p uno/dos/tres
find uno'
DEMO_TXT[2]="Sin -p, mkdir no crea los padres que faltan (uno y uno/dos) y falla. Con -p sí. Y la
segunda vez con -p, aunque ya existe, no da error: por eso -p es lo normal en
scripts."

DEMO_TIT[3]="cp -r dos veces: la carpeta que aparece adentro"
DEMO_CMD[3]='cp -r proyecto copia
find copia -maxdepth 1
cp -r proyecto copia
find copia -maxdepth 1'
DEMO_TXT[3]="La primera vez 'copia' no existía y se creó como copia de proyecto. La segunda vez YA
existía, así que cp metió proyecto ADENTRO: apareció copia/proyecto. Mismo comando,
otro resultado, porque cambió el estado del disco."

DEMO_TIT[4]="cp contra cp -p: la fecha"
DEMO_CMD[4]='stat -c "%y  %n" fotos_viejas/viaje.jpg
cp fotos_viejas/viaje.jpg nueva.jpg
cp -p fotos_viejas/viaje.jpg conservada.jpg
stat -c "%y  %n" nueva.jpg conservada.jpg'
DEMO_TXT[4]="cp crea un archivo nuevo con la fecha de ahora. cp -p (y cp -a) copia también la
fecha original, la de 2020: es lo que querés en un respaldo."

DEMO_TIT[5]="rmdir es la versión segura"
DEMO_CMD[5]='rmdir basura
rm -r basura
ls'
DEMO_TXT[5]="rmdir se niega si la carpeta tiene algo adentro. rm -r borra todo el árbol, sin
papelera y sin preguntar."

DEMO_TIT[6]="por dentro: mv no copia nada, cp sí"
DEMO_CMD[6]='echo "datos" > original.txt
ls -i original.txt
mv original.txt movido.txt
ls -i movido.txt
cp movido.txt copiado.txt
ls -i movido.txt copiado.txt'
DEMO_TXT[6]="ls -i muestra el número de inodo. Después del mv, el número es EL MISMO: mv solo
cambió el nombre en la carpeta, no tocó los datos. Por eso es instantáneo con
cualquier tamaño. cp creó un inodo NUEVO (otro número) y copió los datos: un archivo
independiente."

DEMO_TIT[7]="por dentro: cp -a copia un enlace como enlace"
DEMO_CMD[7]='ln -s proyecto/README.md enlace
cp enlace copia-comun
cp -a enlace copia-a
ls -l enlace copia-comun copia-a'
DEMO_TXT[7]="cp sin opciones SIGUIÓ el enlace y copió el archivo al que apuntaba: copia-comun es
un archivo normal (empieza con -). cp -a copió el enlace tal cual: copia-a es otro
enlace (empieza con l, y la flecha). En un respaldo, eso es lo que querés."

DEMO_TIT[8]="mv y cp pisan sin avisar"
DEMO_CMD[8]='echo "el informe importante" > informe.txt
echo "un borrador" > nuevo.txt
mv nuevo.txt informe.txt
cat informe.txt
echo "otra vez importante" > informe.txt
echo "otro borrador" > nuevo.txt
mv -n nuevo.txt informe.txt
cat informe.txt'
DEMO_TXT[8]="El primer mv reemplazó el informe sin preguntar nada: el contenido importante se
perdió. Con -n, mv no pisó: informe.txt quedó igual, y nuevo.txt sigue donde estaba.
Con -i te pregunta; con -b guarda el pisado como informe.txt~."

DEMO_TIT[9]="el espacio de más (visto con echo, sin riesgo)"
DEMO_CMD[9]='echo rm -r basura/temp*
echo rm -r basura/ temp*
echo rm -r basura *'
DEMO_TXT[9]="Con echo adelante ves la lista que recibiría rm, sin borrar nada. El primero es lo
que querías. En el segundo, el espacio separó 'basura/' de 'temp*': rm borraría la
carpeta basura/ ENTERA (y temp* quedó literal: no coincide con nada acá). En el
tercero, el * solo es TODO lo de la carpeta: rm se habría llevado la lección entera.
Antes de un rm con comodines, siempre echo."

DEMO_TIT[10]="touch sobre un archivo que ya existe"
DEMO_CMD[10]='stat -c "%y  %n" fotos_viejas/mapa.png
cat fotos_viejas/mapa.png
touch fotos_viejas/mapa.png
stat -c "%y  %n" fotos_viejas/mapa.png
cat fotos_viejas/mapa.png'
DEMO_TXT[10]="touch no vació el archivo ni lo cambió por dentro: el contenido sigue siendo 'mapa'.
Solo le actualizó la fecha de modificación a ahora. Crear archivos vacíos es su uso
más común, pero es un efecto secundario."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TXT[1]="Creá la carpeta sitio con tres subcarpetas adentro: css, js e img. Un solo comando."
PASO_AYUDA[1]="mkdir acepta varias rutas, y las llaves {a,b,c} generan varias rutas a partir de
una: sitio/{a,b} se convierte en sitio/a sitio/b. Si sitio no existe, mkdir necesita
-p para crearla en el camino."
PASO_AYUDA2[1]="bash expande las llaves antes de ejecutar: mkdir recibe tres rutas,
sitio/css sitio/js sitio/img. Para crear sitio/css, mkdir necesita que sitio/ exista,
y todavía no existe: -p crea los padres que falten. La forma:  mkdir -p sitio/{_,_,_}"
PASO_SOL[1]='mkdir -p sitio/{css,js,img}'
PASO_OK[1]="bash convirtió sitio/{css,js,img} en tres rutas, y mkdir -p creó también sitio, que
no existía.
Sin -p, mkdir fallaba en las tres: no puede crear sitio/css si sitio/ no está.
Probá  echo sitio/{css,js,img}  para ver lo que recibió mkdir: tres palabras, ninguna
llave."
verificar_1() {
    local d
    for d in css js img; do check_existe "existe sitio/$d" "sitio/$d" d; done
}

PASO_TXT[2]="Creá backup/2026/01, backup/2026/02 y backup/2026/03 (backup todavía no existe)."
PASO_AYUDA[2]="Son tres carpetas a dos niveles de profundidad, y los padres no existen: llaves
para los meses y -p para los padres."
PASO_AYUDA2[2]="Las llaves generan los tres meses (también podés usar la secuencia {01..03},
que respeta el cero). Para cada una, -p va creando lo que falte en el camino: backup,
después backup/2026, después el mes. Si una carpeta del camino ya existe, -p la usa y
sigue."
PASO_SOL[2]='mkdir -p backup/2026/{01,02,03}'
PASO_OK[2]="Los tres meses, con backup/ y backup/2026/ creadas en el camino.
Sin -p habría fallado: backup y backup/2026 no existían.
Si corrés el mismo comando otra vez, no da error: -p acepta que la carpeta ya exista.
Esa es la razón por la que en los scripts siempre se usa."
verificar_2() {
    local d
    for d in 01 02 03; do check_existe "existe backup/2026/$d" "backup/2026/$d" d; done
}

PASO_TXT[3]="Creá dos archivos vacíos: sitio/index.html y sitio/css/estilo.css, en un solo
comando."
PASO_AYUDA[3]="touch crea archivos vacíos y acepta varios nombres a la vez."
PASO_AYUDA2[3]="touch recibe una lista de nombres y, para cada uno que no exista, crea un archivo
vacío (y lo anota en su carpeta). Las carpetas tienen que existir: touch no crea
carpetas. sitio/ y sitio/css/ ya las creaste en el paso 1."
PASO_SOL[3]='touch sitio/index.html sitio/css/estilo.css'
PASO_OK[3]="Los dos archivos, vacíos.
touch crea el archivo si no existe; si existe, no lo toca por dentro: solo le cambia la
fecha de modificación (demo 10).
Si sitio/css/ no existiera, touch fallaba: no crea carpetas. Para eso, mkdir -p
antes."
verificar_3() {
    check_existe "existe sitio/index.html" sitio/index.html f
    check_existe "existe sitio/css/estilo.css" sitio/css/estilo.css f
}

PASO_TXT[4]="Renombrá notas.txt a notas-2026.txt"
PASO_AYUDA[4]="En Linux no hay un comando aparte para renombrar: renombrar es mover a otro nombre
en la misma carpeta."
PASO_AYUDA2[4]="Renombrar es cambiar el nombre en la lista de la carpeta, sin tocar los datos. Eso
es exactamente lo que hace mv cuando el destino NO es una carpeta existente: el origen
pasa a llamarse como el destino. La forma:  mv VIEJO NUEVO"
PASO_SOL[4]='mv notas.txt notas-2026.txt'
PASO_OK[4]="notas.txt pasó a llamarse notas-2026.txt, con el mismo contenido.
mv no copió nada: cambió el nombre en la carpeta. El inodo es el mismo (ls -i lo
muestra), y por eso es instantáneo aunque el archivo pese 10 GB.
Ojo: si notas-2026.txt ya hubiera existido, mv lo pisaba sin preguntar (paso 12)."
verificar_4() {
    check_falta "notas.txt ya no está" notas.txt
    check_existe "existe notas-2026.txt" notas-2026.txt f
    [ -f notas-2026.txt ] && check_eq "conserva su contenido" "ideas para el año" "$(cat notas-2026.txt)"
}

PASO_TXT[5]="Mové notas-2026.txt adentro de backup/2026/01/"
PASO_AYUDA[5]="Mismo comando que el paso anterior: cuando el destino es una carpeta que existe, mv
mete el archivo adentro con el mismo nombre."
PASO_AYUDA2[5]="La regla del destino: si es una carpeta que YA existe, el origen va adentro, con
su mismo nombre. backup/2026/01 existe (paso 2). La barra final dice 'esto tiene que
ser una carpeta': si no existiera, mv daría error en vez de renombrar."
PASO_SOL[5]='mv notas-2026.txt backup/2026/01/'
PASO_OK[5]="notas-2026.txt está ahora en backup/2026/01/, con su nombre.
Es el mismo mv del paso anterior: la diferencia la hizo que el destino fuera una
carpeta existente.
La barra final es una buena costumbre: si la carpeta no existiera, mv da error en vez
de crear un archivo llamado '01'."
verificar_5() {
    check_existe "está en backup/2026/01/notas-2026.txt" backup/2026/01/notas-2026.txt f
    check_falta "ya no está en la raíz" notas-2026.txt
}

PASO_TXT[6]="Hacé una copia completa de la carpeta proyecto llamada proyecto-copia."
PASO_AYUDA[6]="cp copia archivos; para copiar una carpeta con todo lo que tiene adentro necesita
una opción de recursivo. Como proyecto-copia no existe, se crea con el contenido."
PASO_AYUDA2[6]="Sin -r, cp se niega a copiar una carpeta ('omitting directory'). Con -r recorre
la carpeta y todo lo que tiene adentro. Y como proyecto-copia no existe, la regla del
destino dice que la copia pasa a LLAMARSE proyecto-copia."
PASO_SOL[6]='cp -r proyecto proyecto-copia'
PASO_OK[6]="proyecto-copia es una copia completa, .config incluido.
Como proyecto-copia no existía, cp -r la creó con el contenido de proyecto. Al copiar
la carpeta entera no hay comodín que se salte los ocultos.
Ahora proyecto-copia SÍ existe. Fijate qué pasa si corrés lo mismo otra vez: es el
paso siguiente."
verificar_6() {
    check_existe "existe proyecto-copia/src/main.c" proyecto-copia/src/main.c f
    check_existe "la copia incluye el oculto .config" proyecto-copia/.config f
    check_falta "no hay una carpeta proyecto adentro de la copia" proyecto-copia/proyecto
    check_existe "el original sigue en su lugar" proyecto/src/main.c f
}

PASO_TIPO[7]=respuesta
PASO_TXT[7]="Ahora corré OTRA VEZ exactamente el mismo comando del paso anterior. ¿Dónde quedó
esta segunda copia? Respondé con la ruta de la carpeta nueva que apareció."
PASO_RESP[7]='proyecto-copia/proyecto'
PASO_AYUDA[7]="Esta vez el destino ya existía. Mirá qué hay adentro de proyecto-copia con ls."
PASO_AYUDA2[7]="Aplicá la regla del destino: ¿proyecto-copia es ahora una carpeta que existe?
Sí. Entonces cp no la reemplaza ni la mezcla: mete el origen ADENTRO, con su nombre
original. ¿Cómo se llamaba el origen?"
PASO_SOL[7]='cp -r proyecto proyecto-copia && ls -d proyecto-copia/proyecto'
PASO_OK[7]="proyecto-copia/proyecto: una carpeta adentro de otra.
Mismo comando, otro resultado: la primera vez el destino no existía (se creó como
copia), la segunda sí existía (cp metió el origen adentro).
Es la trampa número uno de cp -r y mv, y la principal del desafío. En un script
corrido dos veces, te deja copias anidadas sin ningún error."

PASO_TXT[8]="Borrá la carpeta duplicada proyecto-copia/proyecto, y SOLO esa."
PASO_AYUDA[8]="rm solo borra archivos; para una carpeta con contenido necesita la opción de
recursivo. Escribí la ruta completa y mirala dos veces antes del Enter."
PASO_AYUDA2[8]="rm -r recorre la carpeta y saca cada nombre, de adentro hacia afuera, hasta
borrar la carpeta misma. No hay papelera. La ruta exacta es la que respondiste en el
paso 7. Antes del rm, podés verificarla con  ls -d proyecto-copia/proyecto"
PASO_SOL[8]='rm -r proyecto-copia/proyecto'
PASO_OK[8]="La copia duplicada desapareció, y el resto de proyecto-copia sigue intacto.
rm -r no tiene papelera. Una costumbre sana: ls -d RUTA antes de rm -r RUTA, o echo
rm -r RUTA para ver la lista exacta.
Un espacio de más (rm -r proyecto-copia/ proyecto) y te llevabas el ORIGINAL (demo
9)."
verificar_8() {
    check_falta "proyecto-copia/proyecto ya no existe" proyecto-copia/proyecto
    check_existe "el resto de proyecto-copia sigue ahí" proyecto-copia/src/main.c f
}

PASO_TXT[9]="La carpeta deploy/ ya existe y está vacía. Copiá adentro TODO el contenido de
proyecto/, ocultos incluidos, sin que aparezca una carpeta deploy/proyecto."
PASO_AYUDA[9]="Si copiás 'proyecto' a una carpeta que existe, aparece deploy/proyecto (el paso
7). Si usás proyecto/*, el * no ve .config. La salida: copiar la carpeta '.' de
adentro de proyecto (proyecto/.), que es la carpeta misma con todo su contenido."
PASO_AYUDA2[9]="Cada carpeta tiene adentro una entrada llamada '.' que es ella misma. Cuando cp
copia 'proyecto/.', copia esa carpeta '.', pero como el nombre es '.', no crea una
subcarpeta nueva en el destino: vuelca lo que tiene adentro. Y no es un comodín, así
que no se saltea los ocultos."
PASO_SOL[9]='cp -r proyecto/. deploy/'
PASO_OK[9]="deploy/ tiene README.md, .config y src/, sin ninguna deploy/proyecto.
proyecto/. significa 'el contenido de proyecto, todo'. Es la forma segura de volcar
una carpeta en otra que ya existe.
Con proyecto/* te faltaba .config: el * de bash no ve los ocultos, y ni cp ni vos lo
notaban."
verificar_9() {
    check_existe "deploy/README.md" deploy/README.md f
    check_existe "deploy/.config (el oculto)" deploy/.config f
    check_existe "deploy/src/util.c" deploy/src/util.c f
    check_falta "no hay deploy/proyecto" deploy/proyecto
}

PASO_TXT[10]="Hacé un respaldo de fotos_viejas/ llamado fotos_respaldo que conserve las fechas
originales de los archivos (son de 2020)."
PASO_AYUDA[10]="cp -r copia, pero los archivos nuevos quedan con la fecha de hoy. Hay una opción
que conserva fechas y permisos, y otra que hace eso y además es recursiva (pensada
para respaldos)."
PASO_AYUDA2[10]="cp crea inodos nuevos, y un inodo nuevo nace con la fecha de ahora. Para que
la copia tenga la fecha del original, cp tiene que copiar también esa parte de la
ficha. La opción de 'archivo' (archive) lo hace, y además es recursiva y copia los
enlaces como enlaces: una sola letra."
PASO_SOL[10]='cp -a fotos_viejas fotos_respaldo'
PASO_OK[10]="fotos_respaldo tiene los archivos con su fecha de 2020.
cp -a = recursivo + conservar todo (fechas, permisos, dueño si sos root, enlaces como
enlaces).
Con cp -r, todos quedaban con la fecha de hoy: un respaldo incremental los vería como
'nuevos', y find -mtime (lección de find) te diría que se modificaron hoy."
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
PASO_AYUDA2[11]="rmdir solo borra carpetas vacías, y basura/ tiene archivos y una subcarpeta. rm
-r recorre todo: borra cada archivo, cada subcarpeta (ya vacía) y al final la carpeta
misma. Probá primero rmdir basura, para ver cómo se niega."
PASO_SOL[11]='rm -r basura'
PASO_OK[11]="basura/ desapareció, con todo lo que tenía adentro.
rm -r borró de adentro hacia afuera: los archivos, la subcarpeta y al final basura/.
rm -rf hace lo mismo sin preguntar nunca: con un comodín mal escrito o un espacio de
más, es la forma más rápida de perder datos."
verificar_11() {
    check_falta "basura/ ya no existe" basura
    check_existe "todo lo demás sigue en su lugar" proyecto/README.md f
}

PASO_TIPO[12]=respuesta
PASO_TXT[12]="El error típico. Corré estos tres comandos:
    echo 'el informe importante' > informe.txt
    echo 'un borrador' > nuevo.txt
    mv nuevo.txt informe.txt
¿Qué dice ahora informe.txt? (copiá el texto)"
PASO_RESP[12]='un borrador'
PASO_AYUDA[12]="Corrélos y mirá con  cat informe.txt . ¿mv te preguntó algo?"
PASO_AYUDA2[12]="mv mueve nuevo.txt a un destino que se llama informe.txt. Ese destino existe,
pero es un ARCHIVO, no una carpeta: no hay 'adentro'. mv hace lo único que puede:
reemplazarlo. Y por defecto no pregunta."
PASO_SOL[12]="echo 'el informe importante' > informe.txt; echo 'un borrador' > nuevo.txt; mv nuevo.txt informe.txt; cat informe.txt"
PASO_OK[12]="'un borrador': el informe importante se perdió, y mv no te preguntó nada.
mv y cp pisan un archivo existente sin aviso. No hay papelera ni deshacer.
Para que no pase: mv -i (pregunta), mv -n (no pisa nunca) o mv -b (guarda el pisado
como informe.txt~). En cp: cp -i o cp --update=none (demo 8)."

cierre() {
    cat <<'EOF'
  1. ¿Por qué  cp -r proyecto copia  dio dos resultados distintos la primera y la
     segunda vez?
  2. ¿Qué diferencia hay entre  cp -r proyecto/* destino/  y  cp -r proyecto/. destino/ ?
  3. ¿Para qué querés conservar las fechas en un respaldo? ¿Qué opción lo hace?
  4. ¿Por qué mv es instantáneo aunque el archivo pese 10 GB (si es en el mismo disco)?
     ¿Y por qué cp no?
  5. ¿Cómo hacés para que mv no pise un archivo que ya existe?
EOF
}
