# Lección del Aula · inodos y enlaces (desbloquea el átomo "enlaces")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
LECCION_ID=enlaces
LECCION_VERSION=2
LECCION_TITULO="Inodos, enlaces duros y simbólicos"
LECCION_ATOMO=enlaces
LECCION_MINUTOS=45
LECCION_COMANDOS="ln stat ls readlink find"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: el nombre y el archivo son dos cosas separadas"
teoria_1() {
    cat <<'EOF'
Esta es la idea que más cosas explica de todo el sistema de archivos. Un archivo en
Linux son DOS piezas separadas:

   · el INODO: los datos más su ficha (tamaño, dueño, permisos, fechas). Cada inodo
     tiene un NÚMERO único dentro de su partición. El inodo NO tiene nombre.
   · el NOMBRE: una línea en la lista de una carpeta que dice
     "este nombre → inodo número 1234".

        carpeta datos/                         el disco
        ┌───────────────────────────┐
        │ informe.txt   → 1234  ────┼──────►  inodo 1234
        │ config.ini    → 1240  ────┼──┐      "informe trimestral…"
        └───────────────────────────┘  │
        carpeta .respaldo/             ├───►  inodo 1240
        ┌───────────────────────────┐  │      "[app] puerto=8080"
        │ cfg.bak       → 1240  ────┼──┘
        └───────────────────────────┘

   Fijate en config.ini y cfg.bak: dos nombres, en carpetas distintas, que apuntan al
   MISMO inodo. Son el mismo archivo. No hay original ni copia.

Cada inodo lleva la cuenta de cuántos nombres apuntan a él: el CONTADOR DE ENLACES.

   $ ls -li datos/
   1234 -rw-r--r-- 1 feeder feeder 30 … informe.txt
   1240 -rw-r--r-- 2 feeder feeder 18 … config.ini
   └inodo┘         └ contador: config.ini tiene 2 nombres

   Cuando borrás un nombre (rm), el contador baja. Recién cuando llega a 0, el sistema
   libera los datos. Por eso rm no "borra el archivo": borra UN nombre.

Herramientas para mirar esto:
   ls -i f                  el número de inodo
   ls -l f                  la 2.ª columna es el contador de enlaces
   stat -c '%i %h %n' f     inodo, contador y nombre (con el formato que quieras)

Con este modelo hay tres formas de tener "un archivo en dos lugares", y cada una es
otra cosa:

   ENLACE DURO      otro NOMBRE para el mismo inodo        (parte 2)
   ENLACE SIMBÓLICO un archivo nuevo que guarda una RUTA   (partes 3 y 4)
   COPIA (cp)       otro INODO con el mismo contenido      (lección de crear y copiar)

Demo 1: los inodos y el contador del sandbox.
EOF
}

TEORIA_TIT[2]="Enlace duro: otro nombre para el mismo inodo"
teoria_2() {
    cat <<'EOF'
   ln EXISTENTE NOMBRE_NUEVO        (sin opciones, ln crea enlaces duros)

   $ ln datos/informe.txt datos/espejo.txt

        datos/informe.txt  ──┐
                             ├──►  inodo 1234  (contador: 2)
        datos/espejo.txt   ──┘

Lo que hay que entender:

   · Los dos nombres son IGUALES. Ninguno es "el original": el primero solo fue el
     primero en existir. ls -i muestra el mismo número en los dos.
   · Lo que escribís por un nombre se ve por el otro, porque es el mismo archivo:
        echo "más" >> espejo.txt   →   informe.txt también tiene "más"
   · Si borrás uno, el otro sigue funcionando, con todos los datos:
        rm informe.txt   →   el contador baja a 1, y espejo.txt sigue igual
   · El espacio se libera recién cuando se borra el ÚLTIMO nombre.

Las dos limitaciones (y por qué existen):

   · No se puede hacer un enlace duro a una CARPETA ("hard link not allowed for
     directory"). Si se pudiera, se podrían armar círculos en el árbol de carpetas.
   · No cruza particiones. El número de inodo es único solo DENTRO de su partición:
     el inodo 1234 de un disco no tiene nada que ver con el 1234 de otro.

Mismo contenido NO es mismo archivo:

   $ cp informe.txt copia.txt       otro inodo, con los mismos bytes
   Cambiar copia.txt no cambia informe.txt. Para saber si dos nombres son el mismo
   archivo, se compara el INODO (no el contenido):
      ls -i a b        stat -c %i a b        [ a -ef b ] && echo mismo

¿Dónde aparecen en la vida real? En respaldos que "deduplican" (muchos nombres, un
solo inodo, un solo espacio en disco), y en un clásico de sysadmin: borraste un log
enorme y el disco no liberó espacio. Puede ser otro nombre (un enlace duro) o un
programa que todavía lo tiene abierto.

Demos 2 y 9: el enlace duro que comparte datos, y el contador que baja con rm.
EOF
}

TEORIA_TIT[3]="Enlace simbólico: un cartel con una ruta escrita"
teoria_3() {
    cat <<'EOF'
   ln -s DESTINO NOMBRE_DEL_ENLACE

Un enlace simbólico es un ARCHIVO NUEVO (con su propio inodo) que solo guarda un
TEXTO: la ruta hacia otro lugar. Como un cartel que dice "lo que buscás está allá".

   $ ln -s datos/config.ini atajo
   $ ls -l atajo
   lrwxrwxrwx … atajo -> datos/config.ini
   └ la l es de "link"   └ la flecha muestra el texto que guarda el cartel

   Cuando un programa abre atajo, el sistema lee el cartel, sigue la ruta, y abre lo
   que haya al final. El programa ni se entera de que pasó por un enlace.

Lo que cambia respecto del duro:

   · El cartel guarda un NOMBRE, no un inodo. Si borrás o movés el destino, el cartel
     sigue diciendo lo mismo, pero ahí ya no hay nada: el enlace queda ROTO.
        cat atajo   →   "No such file or directory"   (y el enlace sigue existiendo)
   · Por la misma razón, un enlace roto puede "revivir": si alguien crea un archivo
     nuevo con ese nombre, el cartel apunta a ese, aunque no tenga nada que ver con el
     de antes (demo 8).
   · Puede apuntar a CARPETAS y a otras particiones: es solo texto, no un número de
     inodo.
   · Su contador de enlaces y su tamaño son los del cartel: el tamaño es el largo de
     la ruta que guarda (16 bytes para "datos/config.ini").

Herramientas:
   readlink ENLACE       el texto que guarda el cartel, tal cual
   readlink -f ENLACE    adónde llega al final, como ruta absoluta (si existe)
   readlink -m ENLACE    adónde llegaría, AUNQUE no exista: te dice dónde está
                         BUSCANDO un enlace roto
   ln -sf NUEVO ENLACE   reemplaza el cartel por uno nuevo (-f fuerza)
   find . -type l        todos los enlaces simbólicos
   find . -xtype l       los ROTOS (lección de find lo explica por dentro)

La parte 4 es LA trampa de los simbólicos, y merece su propia parte.

Demos 3, 4 y 8: el enlace que nace roto, dos formas de hacerlo bien, y el que revive.
EOF
}

TEORIA_TIT[4]="La trampa: desde dónde se lee una ruta relativa"
teoria_4() {
    cat <<'EOF'
Un cartel con una ruta RELATIVA ("subí una escalera y doblá a la derecha") depende de
DÓNDE ESTÁ COLGADO. No de dónde estabas vos cuando lo escribiste.

   ► Una ruta relativa en un enlace simbólico se resuelve desde la CARPETA DONDE ESTÁ
     EL ENLACE.

ln -s no interpreta nada al crearlo: guarda el texto tal cual. La interpretación pasa
después, cada vez que alguien lo usa, parado en la carpeta del enlace.

   sala/
   ├── datos/
   │   └── informe.txt          ← lo que queremos
   └── otra/
       └── informe  ->  ???     ← el cartel está colgado ACÁ, en otra/

   Estás en sala/ y escribís:   ln -s datos/informe.txt otra/informe

      El cartel dice "datos/informe.txt". Se lee parado en otra/:
         otra/ + datos/informe.txt  =  otra/datos/informe.txt     ✘ no existe

   Lo correcto:   ln -s ../datos/informe.txt otra/informe

      Se lee parado en otra/:
         ..             →  subo a sala/
         /datos         →  entro a datos/
         /informe.txt   →  ¡llegué!                                ✔

Cómo no equivocarte nunca:

   1. Pensá la ruta como si estuvieras PARADO EN LA CARPETA DEL ENLACE. Truco: andá
      ahí y probala con ls:
         cd otra
         ls ../datos/informe.txt          ← si esto funciona acá…
         ln -s ../datos/informe.txt informe   ← …esa es la ruta del cartel

   2. O dejá que ln la calcule:  ln -sr datos/informe.txt otra/informe
      -r (relative) toma la ruta como la ves VOS desde donde estás, y guarda la que
      corresponde desde la carpeta del enlace. Comodísimo, pero sabé qué hace.

   3. Para comprobar un enlace que no funciona:  readlink -m otra/informe  te dice la
      ruta completa donde está buscando. Ahí se ve el error enseguida.

¿Y una ruta ABSOLUTA (ln -s /home/feeder/sala/datos/informe.txt …)? Funciona desde
cualquier lado, pero se rompe si movés la carpeta entera. Una relativa bien hecha
sobrevive a la mudanza, porque se mueve todo junto.

Demos 3, 6 y 7: el enlace roto, readlink -m mostrando dónde busca, y el truco de
pararse en la carpeta.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ ln -s datos/informe.txt otra/informe   y queda roto
    La ruta relativa se lee desde otra/, la carpeta del enlace.
    → ln -s ../datos/informe.txt otra/informe
      o   ln -sr datos/informe.txt otra/informe

  ✘ ln -s /home/vos/sala/datos/x enlace   y se rompe al mover la carpeta
    Una ruta absoluta apunta a un lugar fijo.
    → relativa, si el enlace y el destino se mueven juntos

  ✘ "borré el original" y el enlace duro sigue funcionando
    No hay original: los dos nombres eran el mismo inodo. Funciona como debe.

  ✘ cp a b   y esperás que cambiar b cambie a
    cp crea otro inodo. Para un segundo nombre del mismo archivo: ln a b

  ✘ ln -s nuevo enlace   y "File exists"
    ln no pisa un enlace que ya existe.
    → ln -sf nuevo enlace   (y -r si la ruta es relativa)

  ✘ ln carpeta otra   y "hard link not allowed for directory"
    Los duros no van a carpetas.   → ln -s carpeta otra

  ✘ ln /otro/disco/f aca   y "Invalid cross-device link"
    Los duros no cruzan particiones.   → un simbólico, o una copia

  ✘ comparar contenidos para saber si dos nombres son el mismo archivo
    Mismo contenido no es mismo archivo.
    → ls -i a b · stat -c %i a b · [ a -ef b ] · find . -samefile a

Machete:

  ls -li                     inodos y contador de enlaces
  stat -c '%i %h %n' f       inodo, contador y nombre
  ln a b                     duro: otro nombre del mismo inodo
  ln -s DESTINO enlace       simbólico (la ruta se lee desde la carpeta del enlace)
  ln -sr DESTINO enlace      simbólico con la ruta relativa calculada
  ln -sf NUEVO enlace        reemplazar un enlace
  readlink e · -f · -m       lo que guarda · adónde llega · dónde busca
  find . -samefile f         todos los nombres del inodo de f
  find . -inum N             los nombres del inodo N
  find . -type l · -xtype l  los simbólicos · los rotos

Dónde leerlo:

  man ln        →  /-s     /-r     /-f
  man readlink  →  /-f     /-m
  man stat      →  /%i     /%h     (los formatos)
  man find      →  /-samefile     /-xtype     /-inum
  man 7 inode   →  qué guarda un inodo, campo por campo

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    mkdir -p datos otra .respaldo
    printf 'informe trimestral\nventas: 1500\n' > datos/informe.txt
    printf '[app]\npuerto=8080\n' > datos/config.ini
    cp datos/informe.txt datos/copia.txt
    ln datos/config.ini .respaldo/cfg.bak
}

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="el inodo y el contador de enlaces"
DEMO_CMD[1]='ls -li datos/
stat -c "%i %h %n" datos/config.ini .respaldo/cfg.bak'
DEMO_TXT[1]="La primera columna es el inodo. La que está después de los permisos es el contador
de nombres: config.ini tiene 2. stat lo confirma: config.ini y .respaldo/cfg.bak
tienen el MISMO inodo. Son un solo archivo con dos nombres."

DEMO_TIT[2]="un enlace duro comparte los datos"
DEMO_CMD[2]='ln datos/informe.txt duro.txt
stat -c "%i %h %n" datos/informe.txt duro.txt
echo "línea agregada por duro.txt" >> duro.txt
tail -n 1 datos/informe.txt'
DEMO_TXT[2]="Mismo inodo y contador en 2. Lo que escribiste por un nombre aparece por el otro:
son el mismo archivo. Fijate que copia.txt, hecha con cp, no tiene nada que ver: otro
inodo."

DEMO_TIT[3]="el simbólico relativo que nace roto"
DEMO_CMD[3]='ln -s datos/informe.txt otra/mal
ls -l otra/mal
cat otra/mal'
DEMO_TXT[3]="El enlace guarda el texto 'datos/informe.txt' y lo resuelve desde otra/, o sea
otra/datos/informe.txt, que no existe. Está roto desde que nació, y ln no avisó nada:
ln -s no comprueba el destino, solo escribe el cartel."

DEMO_TIT[4]="dos formas de hacerlo bien"
DEMO_CMD[4]='ln -s ../datos/informe.txt otra/bien
ln -sr datos/config.ini otra/cfg
ls -l otra/
cat otra/bien'
DEMO_TXT[4]="Con ../ la ruta se escribió como se ve desde otra/. Con -r, ln la calculó por vos
desde lo que escribiste: mirá en ls -l que otra/cfg guarda ../datos/config.ini."

DEMO_TIT[5]="buscar nombres del mismo inodo y enlaces rotos"
DEMO_CMD[5]='find . -samefile datos/config.ini
ln -s no-existe roto
find . -xtype l'
DEMO_TXT[5]="-samefile encontró los dos nombres de config.ini, el escondido incluido (find sí ve
las carpetas ocultas). -xtype l encuentra los simbólicos cuyo destino no existe."

DEMO_TIT[6]="por dentro: readlink -m te dice dónde busca"
DEMO_CMD[6]='ln -s datos/informe.txt otra/mal
readlink otra/mal
readlink -f otra/mal; echo "(readlink -f: código $?)"
readlink -m otra/mal'
DEMO_TXT[6]="readlink muestra el texto del cartel, tal cual. -f quiere la ruta final, pero como no
existe, no imprime nada y falla. -m (aunque falte) la calcula igual: termina en
otra/datos/informe.txt. Ahí está el error, a la vista: está buscando datos/ ADENTRO de
otra/."

DEMO_TIT[7]="por dentro: el truco de pararse en la carpeta del enlace"
DEMO_CMD[7]='cd otra && ls datos/informe.txt
cd otra && ls ../datos/informe.txt
cd otra && ln -s ../datos/informe.txt probado && cat probado'
DEMO_TXT[7]="Parado en otra/ (donde va a estar el enlace), datos/informe.txt no existe y
../datos/informe.txt sí. La ruta que funciona con ls desde ahí es exactamente la que
va en el cartel. Con ella, el enlace anda a la primera."

DEMO_TIT[8]="por dentro: el enlace guarda un nombre, no un archivo"
DEMO_CMD[8]='echo "el archivo de antes" > nota.txt
ln -s nota.txt cartel
rm nota.txt
cat cartel
echo "un archivo TOTALMENTE nuevo" > nota.txt
cat cartel'
DEMO_TXT[8]="Al borrar nota.txt, el cartel quedó roto. Al crear otro nota.txt (otro inodo, otro
contenido), el cartel 'revivió' y ahora muestra el nuevo: solo guarda el NOMBRE, y en
ese nombre ahora hay otra cosa. Un enlace duro nunca haría eso: apunta al inodo."

DEMO_TIT[9]="por dentro: rm baja el contador"
DEMO_CMD[9]='ln datos/informe.txt segundo.txt
stat -c "%n: %h nombre(s)" datos/informe.txt
rm segundo.txt
stat -c "%n: %h nombre(s)" datos/informe.txt
mkdir -p carpeta/a carpeta/b
stat -c "%n: %h nombre(s)" carpeta
ln carpeta otra-carpeta'
DEMO_TXT[9]="Con dos nombres el contador dice 2; al borrar uno, baja a 1 y los datos siguen. Las
carpetas también tienen contador: 2 + una por cada subcarpeta (por el '.' de adentro,
su nombre en la de arriba, y el '..' de cada hija). Y ln se niega a hacer un enlace
duro a una carpeta."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=respuesta
PASO_TXT[1]="¿Qué número de inodo tiene datos/informe.txt?"
PASO_RESP[1]='@stat -c %i datos/informe.txt'
PASO_AYUDA[1]="ls tiene una opción que muestra el número de inodo de cada archivo (mirá la
teoría), y stat lo puede imprimir solo con un formato."
PASO_AYUDA2[1]="El nombre informe.txt es una línea en la lista de datos/, y apunta a un inodo con
un número. ls -i agrega ese número delante de cada nombre. stat -c '%i' imprime solo
el número: %i es 'inode' en el formato de stat."
PASO_SOL[1]='stat -c %i datos/informe.txt'
PASO_OK[1]="Ese número es la identidad real del archivo. El nombre es solo una etiqueta que apunta
a él, desde la lista de la carpeta.
Si renombrás o movés informe.txt dentro de la misma partición, el número no cambia
(lección de crear y copiar, demo 6).
Si lo copiás con cp, la copia tiene OTRO número: es otro archivo."

PASO_TXT[2]="Creá un enlace DURO llamado datos/espejo.txt que sea otro nombre de
datos/informe.txt"
PASO_AYUDA[2]="ln sin opciones crea enlaces duros: ln EXISTENTE NOMBRE_NUEVO."
PASO_AYUDA2[2]="Un enlace duro es agregar una línea más en la lista de una carpeta: 'espejo.txt →
el mismo inodo que informe.txt'. ln hace eso sin opciones. No se copia ningún dato y el
contador del inodo sube a 2. La forma:  ln datos/informe.txt ___"
PASO_SOL[2]='ln datos/informe.txt datos/espejo.txt'
PASO_OK[2]="Ahora el inodo tiene dos nombres, informe.txt y espejo.txt. Ninguno es 'el
original'.
Con ls -i datos/ vas a ver el mismo número en los dos. Lo que escribas por uno se ve
por el otro.
Si hubieras usado ln -s, espejo.txt sería un cartel con una ruta (otro inodo), no otro
nombre del mismo archivo."
verificar_2() {
    if [ -L datos/espejo.txt ]; then fail "datos/espejo.txt es un enlace duro" "un enlace duro" "un enlace simbólico"; return; fi
    check_existe "existe datos/espejo.txt" datos/espejo.txt f
    [ -f datos/espejo.txt ] && check_eq "comparte el inodo de informe.txt" "$(stat -c %i datos/informe.txt)" "$(stat -c %i datos/espejo.txt)"
}

PASO_TIPO[3]=respuesta
PASO_TXT[3]="¿Cuántos enlaces (nombres) tiene ahora el inodo de datos/informe.txt?"
PASO_RESP[3]='2'
PASO_AYUDA[3]="Es la segunda columna de ls -l, o el formato %h de stat."
PASO_AYUDA2[3]="Cada inodo lleva la cuenta de cuántos nombres apuntan a él. Acabás de agregar
uno (espejo.txt) al que ya tenía (informe.txt). ls -l lo muestra después de los
permisos; stat -c %h lo imprime solo (%h es 'hard links')."
PASO_SOL[3]='stat -c %h datos/informe.txt'
PASO_OK[3]="Dos: informe.txt y espejo.txt.
Cuando ese número llegue a 0, recién ahí se liberan los datos. Un rm baja el contador
en uno: no borra 'el archivo', borra un nombre.
Por eso, si borrás un log enorme y el disco no libera espacio, una pregunta es:
¿tiene otro nombre en algún lado? (paso 11)."

PASO_TIPO[4]=respuesta
PASO_TXT[4]="datos/copia.txt tiene exactamente el mismo contenido que datos/informe.txt.
¿Es el mismo archivo (el mismo inodo)? Respondé si o no."
PASO_RESP[4]='no'
PASO_AYUDA[4]="Compará los números de inodo de los dos, con ls -i o con stat."
PASO_AYUDA2[4]="Para saber si dos nombres son el mismo archivo no alcanza con el contenido: hay
que ver si apuntan al mismo inodo. copia.txt se hizo con cp, y cp siempre crea un inodo
nuevo. Compará los números con  ls -i datos/copia.txt datos/informe.txt"
PASO_SOL[4]='[ "$(stat -c %i datos/copia.txt)" = "$(stat -c %i datos/informe.txt)" ] && echo si || echo no'
PASO_OK[4]="No: copia.txt se hizo con cp, y es otro inodo con el mismo contenido.
Si cambiás copia.txt, informe.txt no se entera; si cambiás espejo.txt, sí (es el mismo
inodo).
Mismo contenido no es mismo archivo. La prueba directa en un script:
[ datos/copia.txt -ef datos/informe.txt ] && echo mismo"

PASO_TXT[5]="Creá en la raíz del sandbox un enlace SIMBÓLICO llamado atajo-config que apunte a
datos/config.ini (y que funcione)."
PASO_AYUDA[5]="ln con la opción de simbólico: ln -s DESTINO NOMBRE_DEL_ENLACE. Como el enlace va
a estar en la raíz del sandbox, la ruta datos/config.ini se resuelve bien desde ahí."
PASO_AYUDA2[5]="ln -s crea un cartel que guarda el texto que le des como destino. Ese texto se va
a leer desde la carpeta del enlace: acá el enlace queda en la raíz del sandbox, la
misma carpeta donde estás parado, así que 'datos/config.ini' se lee bien. Fijate el
orden: primero adónde apunta, después cómo se llama el cartel."
PASO_SOL[5]='ln -s datos/config.ini atajo-config'
PASO_OK[5]="atajo-config es un cartel que guarda 'datos/config.ini'.
Mirá ls -l atajo-config: la l del principio dice que es un enlace, y la flecha muestra
la ruta que guarda.
Funcionó a la primera porque el enlace está en la misma carpeta desde donde escribiste
la ruta. El paso que sigue no tiene esa suerte."
verificar_5() {
    check_existe "atajo-config es un enlace simbólico" atajo-config l
    [ -L atajo-config ] || return 0
    if [ -e atajo-config ]; then pass "el enlace funciona (no está roto)"; else fail "el enlace funciona" "que lleve a datos/config.ini" "está roto"; fi
    check_eq "apunta a datos/config.ini" "$(readlink -f datos/config.ini)" "$(readlink -f atajo-config)"
}

PASO_TXT[6]="Creá DENTRO de la carpeta otra/ un enlace simbólico llamado informe que apunte a
datos/informe.txt, y que funcione (no puede quedar roto)."
PASO_AYUDA[6]="Acá está la trampa del demo 3: la ruta del enlace se resuelve desde otra/. O
escribís la ruta como se ve desde otra/ (subiendo un nivel con ..), o le pedís a ln que
la calcule con la opción -r."
PASO_AYUDA2[6]="El cartel va a estar colgado en otra/. Lo que escribas como destino se va a leer
PARADO EN otra/, no donde estás vos. Desde otra/, ¿cómo llegás a datos/informe.txt?
Hay que subir un nivel primero. Probalo:  cd otra; ls ../datos/informe.txt; cd ..
Esa misma ruta va en el ln -s. (O ln -sr, que la calcula por vos.)"
PASO_SOL[6]='ln -sr datos/informe.txt otra/informe'
PASO_OK[6]="otra/informe funciona. Con -r, ln guardó la ruta ../datos/informe.txt (fijate con
ls -l otra/).
Si escribías  ln -s datos/informe.txt otra/informe , el cartel se leía desde otra/:
otra/datos/informe.txt, que no existe. Roto, y sin ningún aviso de ln (demo 3).
La regla: la ruta relativa se lee desde la carpeta del ENLACE. Es la trampa principal
del desafío."
verificar_6() {
    check_existe "otra/informe es un enlace simbólico" otra/informe l
    [ -L otra/informe ] || return 0
    if [ -e otra/informe ]; then pass "el enlace funciona"; else fail "el enlace funciona" "que lleve a datos/informe.txt" "está roto (¿desde dónde se resuelve la ruta?)"; fi
    check_eq "apunta a datos/informe.txt" "$(readlink -f datos/informe.txt)" "$(readlink -f otra/informe)"
}

PASO_TIPO[7]=respuesta
PASO_TXT[7]="¿A qué ruta ABSOLUTA lleva, al final, el enlace otra/informe?"
PASO_RESP[7]='@readlink -f datos/informe.txt'
PASO_AYUDA[7]="readlink muestra la ruta que guarda el enlace; con una opción la resuelve hasta la
ruta final y absoluta (mirá la teoría o man readlink)."
PASO_AYUDA2[7]="readlink solo, sin opciones, te devuelve el texto del cartel (../datos/informe.txt).
Con -f, sigue el cartel (y cualquier otro que haya en el camino), resuelve los .. y te
da la ruta completa, desde /, del archivo real al que llega."
PASO_SOL[7]='readlink -f otra/informe'
PASO_OK[7]="Esa es la ruta real: readlink -f siguió el cartel, resolvió el .. y te dio la ruta
desde /.
Sin -f te devolvía solo el texto guardado: ../datos/informe.txt. realpath hace lo
mismo que readlink -f.
Para un enlace roto, -f no imprime nada; -m te muestra dónde está buscando (paso 12)."

PASO_TXT[8]="Borrá datos/informe.txt"
PASO_AYUDA[8]="Con rm. Después mirá qué pasó con espejo.txt (cat) y con otra/informe (ls -l, cat)."
PASO_AYUDA2[8]="rm saca el nombre informe.txt de la lista de datos/ y el contador del inodo baja
de 2 a 1: espejo.txt sigue apuntando a ese inodo. Y el cartel otra/informe guardaba una
RUTA que pasaba por el nombre informe.txt, que ya no está."
PASO_SOL[8]='rm datos/informe.txt'
PASO_OK[8]="espejo.txt sigue teniendo los datos: era otro nombre del mismo inodo, y el contador
bajó a 1, no a 0.
Pero otra/informe quedó ROTO: guardaba la ruta a un NOMBRE que ya no existe.
Esa es la diferencia de fondo: el duro apunta al inodo, el simbólico apunta a un
nombre."
verificar_8() {
    check_falta "datos/informe.txt ya no existe" datos/informe.txt
    if grep -q 'ventas: 1500' datos/espejo.txt 2>/dev/null; then pass "datos/espejo.txt conserva los datos"
    else fail "datos/espejo.txt conserva los datos" "el contenido del informe" "no está o cambió"; fi
}

PASO_TXT[9]="Guardá en rotos.txt la lista de enlaces simbólicos ROTOS que hay en todo el sandbox,
uno por línea."
PASO_AYUDA[9]="find tiene un test para enlaces simbólicos cuyo destino no existe (está en la
teoría). Redirigí su salida a rotos.txt con >."
PASO_AYUDA2[9]="-type l es 'es un enlace simbólico', funcione o no. -xtype l mira el tipo de lo que
hay al FINAL del enlace: si hay un archivo, es f; si no hay nada (roto), no puede
seguirlo y responde por el enlace mismo, que es l. Por eso -xtype l solo encuentra los
rotos. find recorre todo el sandbox desde ."
PASO_SOL[9]='find . -xtype l > rotos.txt'
PASO_OK[9]="Solo otra/informe: atajo-config sigue funcionando (config.ini existe).
-type l encuentra todos los simbólicos; -xtype l mira el tipo del DESTINO, y un
destino que no existe sigue siendo 'l': por eso encuentra solo los rotos.
Útil para limpiar un sistema:  find / -xtype l 2>/dev/null"
verificar_9() {
    check_conjunto "rotos.txt tiene los enlaces rotos" rotos.txt "otra/informe"
}

PASO_TXT[10]="Arreglá el enlace roto: que otra/informe apunte ahora a datos/espejo.txt"
PASO_AYUDA[10]="ln -s no pisa un enlace existente, salvo que le agregues la opción de forzar. No te
olvides de que la ruta se resuelve desde otra/."
PASO_AYUDA2[10]="Tres cosas en un ln: -s (simbólico), -f (reemplazar el cartel que ya existe) y la
ruta correcta desde otra/, que podés escribir con ../ o pedirle a ln con -r. Las
opciones se juntan: -sfr."
PASO_SOL[10]='ln -sfr datos/espejo.txt otra/informe'
PASO_OK[10]="otra/informe funciona otra vez, ahora hacia espejo.txt.
-f reemplazó el cartel viejo (sin -f, ln se quejaba de que ya existe) y -r calculó la
ruta relativa desde otra/.
Ya no hay enlaces rotos: si corrés  find . -xtype l , no sale nada."
verificar_10() {
    check_existe "otra/informe es un enlace simbólico" otra/informe l
    [ -L otra/informe ] || return 0
    if [ -e otra/informe ]; then pass "el enlace funciona"; else fail "el enlace funciona" "que lleve a datos/espejo.txt" "sigue roto"; fi
    check_eq "apunta a datos/espejo.txt" "$(readlink -f datos/espejo.txt)" "$(readlink -f otra/informe)"
}

PASO_TIPO[11]=respuesta
PASO_TXT[11]="datos/config.ini tiene DOS nombres: alguien dejó otro enlace duro escondido en el
sandbox. ¿Cuál es la ruta de ese otro nombre?"
PASO_RESP[11]='.respaldo/cfg.bak'
PASO_AYUDA[11]="find puede buscar todos los nombres de un mismo inodo (mirá la teoría). Ojo: está
en una carpeta oculta, y find sí ve las carpetas ocultas."
PASO_AYUDA2[11]="-samefile ARCHIVO hace que find compare el inodo de cada cosa que recorre con el
inodo de ARCHIVO, y te muestre las que coinciden. Va a salir datos/config.ini y el otro
nombre. find no se saltea los ocultos: eso solo lo hace el * de bash."
PASO_SOL[11]='find . -samefile datos/config.ini ! -path ./datos/config.ini'
PASO_OK[11]=".respaldo/cfg.bak, en una carpeta oculta.
find -samefile comparó inodos, no nombres ni contenidos. Y find ve las carpetas que
empiezan con punto, a diferencia del * de bash.
Así se encuentra 'el otro nombre' de un archivo: útil cuando borrás algo y el disco no
libera espacio."

PASO_TIPO[12]=respuesta
PASO_TXT[12]="Por dentro de la trampa. Creá a propósito el enlace mal hecho y preguntale dónde
busca:
    ln -s datos/config.ini otra/roto
    readlink -m otra/roto
¿Qué ruta, desde el sandbox, está buscando? (por ejemplo: carpeta/archivo)"
PASO_RESP[12]='otra/datos/config.ini|@readlink -m otra/roto'
PASO_AYUDA[12]="Corrélos. readlink -m te da la ruta completa: quedate con la parte que viene
después de la carpeta del sandbox."
PASO_AYUDA2[12]="El cartel otra/roto guarda 'datos/config.ini'. Como es relativo, se lee parado
en la carpeta del enlace, otra/. readlink -m arma la ruta completa aunque no exista:
la carpeta del enlace + lo que guarda el cartel."
PASO_SOL[12]="ln -sf datos/config.ini otra/roto; readlink -m otra/roto | sed \"s#^\$PWD/##\""
PASO_OK[12]="otra/datos/config.ini: el cartel está buscando datos/ ADENTRO de otra/, donde no hay
nada.
readlink -m te mostró el error a la vista: la carpeta del enlace más el texto del
cartel. Es la herramienta para diagnosticar cualquier enlace roto.
Para arreglarlo:  ln -sfr datos/config.ini otra/roto  (o con ../ escrito a mano)."

cierre() {
    cat <<'EOF'
  1. Si borrás el "original" de un enlace duro, ¿qué pasa con el otro nombre? ¿Y si era
     simbólico? ¿Por qué la diferencia?
  2. ¿Por qué  ln -s datos/informe.txt otra/informe  queda roto? ¿Desde dónde se
     resuelve la ruta, y cómo lo comprobás?
  3. ¿Qué te dice el número de la segunda columna de ls -l?
  4. Dos archivos tienen el mismo contenido. ¿Cómo sabés si son el mismo archivo o una
     copia?
EOF
}
