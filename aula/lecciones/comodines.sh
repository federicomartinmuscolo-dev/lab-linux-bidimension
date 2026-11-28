# Lección del Aula · comodines del shell (desbloquea el átomo "comodines")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
LECCION_ID=comodines
LECCION_VERSION=2
LECCION_TITULO="Comodines del shell: * ? [ ]"
LECCION_ATOMO=comodines
LECCION_MINUTOS=40
LECCION_COMANDOS="echo ls mv cp mkdir touch"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: bash reemplaza el patrón ANTES de que arranque el comando"
teoria_1() {
    cat <<'EOF'
Cuando escribís  ls *.txt  parece que ls "entiende" el asterisco. No es así: ls nunca
lo ve. El que lo entiende es bash, y lo resuelve ANTES de ejecutar nada:

   tu línea:    ls *.txt
                   │
                   ▼
   bash:        "¿qué archivos de esta carpeta terminan en .txt?"
                busca en el disco → a.txt  b.txt  c.txt
                   │
                   ▼
   lo que corre: ls a.txt b.txt c.txt         ← ls recibe 3 nombres, sin ningún *

Eso se llama "expansión de nombres" (en inglés pathname expansion, o globbing). Los
símbolos * ? [ ] son COMODINES: describen la forma de un nombre, y bash los cambia
por la lista de nombres reales que tienen esa forma.

Tres consecuencias que vas a usar todo el tiempo:

   1. Funciona con CUALQUIER comando: ls, mv, cp, rm, echo, tu propio script. Ninguno
      "sabe" de comodines: todos reciben la lista ya armada.

   2. Podés VER la lista antes de usarla. echo imprime lo que recibe, así que
      echo PATRÓN  te muestra exactamente en qué lo convirtió bash:

         $ echo fotos/*.jpg
         fotos/img1.jpg fotos/img10.jpg fotos/img2.jpg

      Antes de un mv o, sobre todo, de un rm con comodines: primero echo. Siempre.

   3. Los comodines solo encuentran lo que YA EXISTE. Son un filtro sobre los
      archivos de la carpeta. No inventan nombres (eso lo hacen las llaves, parte 4).

Es la misma idea de la lección de redirecciones: bash prepara todo (expande
comodines, conecta mangueras) y recién después arranca el comando, que no se entera
de nada.

Para comprobarlo de verdad, sin creerme:  aula demo 1  le pregunta a un programa
cuántos argumentos recibió.
EOF
}

TEORIA_TIT[2]="Los comodines: * ? [ ] y [! ]"
teoria_2() {
    cat <<'EOF'
Cada comodín describe un pedazo del nombre:

   *        cualquier cantidad de caracteres, también NINGUNO
               img*        img1.jpg  img10.jpg  img3.png  (todo lo que empiece con img)
               *.jpg       todo lo que termine en .jpg
               *log*       todo lo que tenga "log" en cualquier parte

   ?        exactamente UN carácter, el que sea
               img?.jpg    img1.jpg  img2.jpg            (no img10.jpg: ahí van DOS)
               ??.txt      nombres de 2 caracteres más .txt

   [abc]    UN carácter, que sea uno de esos
               [ab].txt    a.txt  b.txt
   [a-c]    UN carácter de ese RANGO
               app-0[1-3].log      app-01.log  app-02.log  app-03.log
   [!0-9]   UN carácter que NO esté en el conjunto  ([^0-9] es lo mismo en bash)
               [!0-9]*.txt         los .txt que no empiezan con un dígito

   Clases, dentro de los corchetes:  [[:digit:]]  [[:alpha:]]  [[:upper:]]  [[:lower:]]
               img[[:digit:]].jpg  img con un solo dígito

⚠ La regla más importante: un [ ] vale por UN SOLO carácter, siempre.

   "los meses del 10 al 12"  NO es  app-[10-12].log
   Para bash, [10-12] es "un carácter que sea 1, o del 0 al 1, o 2": o sea {0, 1, 2}.
   Un solo carácter. Y en app-10.log, después de "app-" hay DOS.

   Lo correcto es pensar carácter por carácter:
      app-1[0-2].log      un 1 fijo, y después un carácter del 0 al 2

⚠ Los comodines distinguen mayúsculas:  *.png  no encuentra  Retrato.PNG
   Para aceptar las dos:  *.[pP][nN][gG]   (cada letra, en mayúscula o minúscula)
   o dos patrones juntos:  *.png *.PNG

Un detalle del orden: bash devuelve la lista ordenada alfabéticamente según el
idioma, no por número. img10.jpg puede salir antes que img2.jpg (y en español,
hasta antes que img1.jpg).

Demos 2 y 3: ? contra *, y la trampa del 10-12.
EOF
}

TEORIA_TIT[3]="Las reglas que muerden: ocultos, sin coincidencias, comillas y barras"
teoria_3() {
    cat <<'EOF'
1) Los OCULTOS quedan afuera

   Un archivo cuyo nombre empieza con punto es "oculto" (.bashrc, .config). Ni * ni ?
   coinciden con ese punto inicial: tenés que escribirlo.

      *.jpg        img1.jpg img2.jpg            (no .oculta.jpg)
      .*.jpg       .oculta.jpg
      *.jpg .*.jpg los dos

   "Oculto" no es una protección: es solo una convención de bash y de ls. find, mv,
   cp sí los ven. La trampa clásica:  cp -r carpeta/* respaldo/  deja afuera los
   ocultos del primer nivel. Lo seguro:  cp -r carpeta/. respaldo/
   (lección de crear y copiar).

2) Si NADA coincide, bash deja el patrón tal cual

   $ ls fotos/*.gif
   ls: cannot access 'fotos/*.gif': No such file or directory
                      └── con el asterisco: bash no encontró nada y le pasó el texto

   Con ls solo da un error raro. Con otros comandos puede ser peor:
      touch dia[1-3].txt      sin archivos que coincidan, crea UN archivo llamado
                              literalmente  dia[1-3].txt  (paso 11)

   bash tiene dos opciones para cambiar esto (shopt):
      shopt -s nullglob   el patrón sin coincidencias desaparece (queda vacío)
      shopt -s failglob   bash corta el comando con un error "no match"
   Por defecto las dos están apagadas, y así las vas a encontrar en el examen y en
   cualquier servidor. Si las prendiste para probar:  shopt -u nullglob failglob

3) Las COMILLAS apagan la expansión

      echo *        la lista de archivos
      echo '*'      un asterisco
      echo "*"      un asterisco (las dobles también la apagan)

   Esto es lo que hace funcionar  find -name '*.log'  y  grep 'a*' : las comillas
   evitan que bash toque el patrón: lo usa el comando (lecciones de find y de grep).

4) Los comodines NO cruzan la barra /

      fotos/*.jpg       solo los .jpg que están directo en fotos/
      fotos/*/*.jpg     los .jpg de las subcarpetas de fotos/ (un nivel)
      fotos/**/*.jpg    todos los niveles, con  shopt -s globstar  (no está por
                        defecto). Para buscar en profundidad, find (lección de find).

Demos 4, 5 y 6: los ocultos, el patrón sin coincidencias, y nullglob y failglob.
EOF
}

TEORIA_TIT[4]="Las llaves no son comodines: generan nombres"
teoria_4() {
    cat <<'EOF'
Las llaves se parecen a los comodines, pero hacen lo contrario.

   COMODINES  * ? [ ]     FILTRAN: buscan en el disco y devuelven lo que existe
   LLAVES     { }         GENERAN: arman palabras de texto, exista algo o no

   {a,b,c}       una lista:      img.{jpg,png}     →  img.jpg img.png
   {1..5}        una secuencia:  dia{1..5}.txt     →  dia1.txt … dia5.txt
   {01..12}      con ceros:      app-{01..12}.log  →  app-01.log … app-12.log
   {a..e}        letras

   Se combinan: cada llave multiplica a la otra.
      d{a,b}{1,2}               →  da1 da2 db1 db2
      mkdir -p proyecto/{src,docs}/{v1,v2}       crea las 4 carpetas de una

Por qué la diferencia importa: con archivos que NO existen.

   touch dia{1..3}.txt     las llaves generan dia1.txt dia2.txt dia3.txt, y touch
                           crea los TRES archivos
   touch dia[1-3].txt      el comodín busca archivos que coincidan. No hay ninguno,
                           así que bash deja el patrón literal (parte 3), y touch
                           crea UN archivo con un nombre raro:  dia[1-3].txt

   Para borrar ese archivo raro, con comillas (para que bash no intente expandir):
      rm 'dia[1-3].txt'

El orden en que bash hace las cosas: primero las LLAVES y después los COMODINES.
   echo fotos/*.{jpg,png}  →  primero  fotos/*.jpg fotos/*.png , y después cada uno
                              se expande con los archivos que existen.

Un truco de sysadmin con llaves, para hacer un respaldo rápido de un archivo:
      cp config.ini{,.bak}     →  cp config.ini config.ini.bak
      (la llave tiene dos opciones: nada, y ".bak")

Demo 7: llaves contra corchetes con archivos que no existen.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ app-[10-12].log   para los meses 10 a 12
    Un [ ] es UN carácter: [10-12] es uno de {0, 1, 2}.
    → app-1[0-2].log

  ✘ cp -r carpeta/* respaldo/   y faltan archivos
    El * no ve los ocultos (los que empiezan con punto).
    → cp -r carpeta/. respaldo/

  ✘ mv *.png png/   y Retrato.PNG se queda
    Los comodines distinguen mayúsculas.
    → mv *.[pP][nN][gG] png/   o   mv *.png *.PNG png/

  ✘ touch dia[1-3].txt   para crear tres archivos
    Los comodines no inventan nombres; sin coincidencias, el patrón queda literal y
    se crea UN archivo llamado dia[1-3].txt.
    → touch dia{1..3}.txt

  ✘ "no such file: *.gif"
    Ningún archivo coincidió y bash pasó el texto del patrón.
    → mirá antes con echo; si en un script querés que desaparezca: shopt -s nullglob

  ✘ rm -r temp*   y se fue también temp-guardar/
    El * abarca todo lo que empiece con temp.
    → echo temp*  antes. Siempre.

  ✘ find -name *.log   sin comillas
    bash expande el * en la carpeta actual antes de que find lo vea.
    → find -name '*.log'

  ✘ img*.jpg   y esperabas que no incluyera img10.jpg
    * es "cualquier cantidad". Para un solo carácter: img?.jpg

Machete:

  *          cualquier cosa (también nada)     ?        un carácter
  [abc]      uno de esos                       [a-z]    uno del rango
  [!0-9]     uno que no sea dígito             [[:upper:]]   una mayúscula
  .*         los ocultos (el punto, escrito)   */*.txt  un nivel más abajo
  echo PATRÓN               ver en qué se convierte, ANTES de usarlo
  '*'  "*"                  comillas: sin expansión
  {a,b} {1..5} {01..12}     llaves: generan nombres (no buscan)
  shopt -s nullglob · failglob · dotglob · globstar     (por defecto apagadas)

Dónde leerlo:

  man bash  →  /Pathname Expansion      los comodines y las reglas de los ocultos
            →  /Pattern Matching        qué significa cada símbolo
            →  /Brace Expansion         las llaves
            →  /nullglob                (failglob, dotglob y globstar, en la misma lista)
  man 7 glob   →  la referencia completa (si está instalada)

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    mkdir -p fotos logs docs
    touch fotos/img1.jpg fotos/img2.jpg fotos/img10.jpg fotos/img3.png fotos/img11.png \
          fotos/Retrato.PNG fotos/.oculta.jpg fotos/notas.txt
    local m
    for m in 01 02 03 04 05 06 07 08 09 10 11 12; do echo "log del mes $m" > "logs/app-$m.log"; done
    echo "log del sistema" > logs/sistema.log
    for m in a b Z 1 2; do echo "doc $m" > "docs/$m.txt"; done
    echo "# notas" > docs/notas.md
}

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="por dentro: bash expande el patrón antes que el comando"
DEMO_CMD[1]=$(cat <<'EOF'
echo fotos/*
echo "fotos/*"
printf '%s\n' fotos/*.jpg
bash -c 'echo "el programa recibió $# argumentos: $*"' _ fotos/*.jpg
EOF
)
DEMO_TXT[1]="El primer echo recibió la lista de nombres (sin .oculta.jpg: el * no ve ocultos). Con
comillas, bash no expandió y echo imprimió el texto literal. printf '%s\\n' imprime cada
argumento en su línea: se ven los 3 por separado. Y el último es un programita que
cuenta lo que le llegó: 3 argumentos, ningún *. Ningún comando ve el comodín."

DEMO_TIT[2]="? es un solo carácter, * es cualquier cantidad"
DEMO_CMD[2]='echo fotos/img?.*
echo fotos/img*'
DEMO_TXT[2]="img?.* no incluye img10.jpg ni img11.png: después de 'img' hay DOS caracteres antes
del punto, y ? vale por uno solo. img* sí los incluye: * acepta cualquier cantidad.
Fijate también el orden: alfabético según el idioma, no numérico."

DEMO_TIT[3]="los corchetes son UN carácter (la trampa del 10-12)"
DEMO_CMD[3]='echo logs/app-1[0-2].log
echo logs/app-[10-12].log'
DEMO_TXT[3]="[10-12] no es 'del 10 al 12': es UN carácter del conjunto {1, 0-1, 2}. Como ningún
archivo tiene un solo carácter ahí, no hubo coincidencias y bash dejó el patrón
literal. app-1[0-2] piensa carácter por carácter: un 1 fijo y un 0, 1 o 2."

DEMO_TIT[4]="ocultos y el punto explícito"
DEMO_CMD[4]='echo fotos/*.jpg
echo fotos/.*.jpg
echo fotos/*.jpg fotos/.*.jpg'
DEMO_TXT[4]="Para incluir ocultos hay que escribir el punto inicial. Podés combinar varios
patrones en el mismo comando: bash expande cada uno por separado."

DEMO_TIT[5]="por dentro: el patrón sin coincidencias queda literal"
DEMO_CMD[5]='echo fotos/*.gif
ls fotos/*.gif
touch sin-coincidencias[1-3].txt
ls'
DEMO_TXT[5]="No hay ningún .gif: bash le pasó el texto 'fotos/*.gif' tal cual, y ls se quejó con
el asterisco en el mensaje. Con touch es peor: no había archivos 'sin-coincidencias1'
a '3', así que touch recibió el patrón literal y creó UN archivo con corchetes en el
nombre. Sin ningún error."

DEMO_TIT[6]="nullglob y failglob: cambiar la regla"
DEMO_CMD[6]=$(cat <<'EOF'
shopt -s nullglob; echo "con nullglob: [" fotos/*.gif "]"
shopt -s failglob; echo fotos/*.gif; echo "esto no se ejecuta"
echo "sin opciones: [" fotos/*.gif "]"
EOF
)
DEMO_TXT[6]="Con nullglob, el patrón sin coincidencias desapareció: los corchetes quedaron vacíos.
Con failglob, bash cortó la línea entera con 'no match' (ni el segundo echo corrió). La
última línea es el comportamiento por defecto, el de todos lados: el patrón literal."

DEMO_TIT[7]="llaves contra corchetes, con archivos que no existen"
DEMO_CMD[7]='echo nuevo{1..3}.txt
echo nuevo[1-3].txt
echo app-{01..12}.log
echo d{a,b}{1,2}'
DEMO_TXT[7]="Las llaves generaron tres nombres aunque no exista ningún archivo. Los corchetes
buscaron, no encontraron nada y quedaron literales. {01..12} respeta los ceros, y dos
llaves juntas se multiplican: 2 × 2 = 4 palabras."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=uso
PASO_TXT[1]="Mostrá en pantalla, con echo, en qué convierte bash el patrón fotos/*"
PASO_USO[1]='echo .*\*'
PASO_AYUDA[1]="echo imprime sus argumentos. Si le pasás un patrón sin comillas, lo que imprime
es la lista que armó bash. Es la forma más segura de probar un patrón."
PASO_AYUDA2[1]="Antes de ejecutar echo, bash ve el * en fotos/*, busca todos los nombres que
hay adentro de fotos/ y reemplaza el patrón por esa lista. echo no hace nada
especial: imprime lo que recibió. La forma:  echo fotos/_  (sin comillas)."
PASO_SOL[1]='echo fotos/*'
PASO_OK[1]="Ahí está la lista que armó bash: cada archivo de fotos/, ya resuelto.
Fijate que no aparece fotos/.oculta.jpg: el * no ve los archivos que empiezan con
punto.
Si lo ponías entre comillas (echo 'fotos/*'), bash no expandía y echo imprimía el
asterisco literal. echo PATRÓN es tu forma de probar cualquier patrón sin riesgo."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="¿Cuántos archivos .jpg (sin contar ocultos) hay en fotos/?"
PASO_RESP[2]='3'
PASO_AYUDA[2]="Un patrón que termine en .jpg, dentro de fotos/. Podés listarlos con ls y
contarlos a mano, o pasarle la lista a wc -l con un pipe (|)."
PASO_AYUDA2[2]="*.jpg es 'cualquier cosa, y después .jpg'. bash lo convierte en la lista de los
.jpg de fotos/ (sin los que empiezan con punto). ls los imprime uno por línea cuando
su salida va a un pipe, y wc -l cuenta líneas."
PASO_SOL[2]='ls fotos/*.jpg | wc -l'
PASO_OK[2]="Tres: img1.jpg, img2.jpg e img10.jpg.
.oculta.jpg también es un .jpg, pero el * no lo ve: el punto inicial hay que
escribirlo.
Fijate que wc no contó nada 'de comodines': contó las líneas que imprimió ls, que a su
vez imprimió los nombres que le pasó bash."

PASO_TIPO[3]=respuesta
PASO_TXT[3]="¿Cuántos archivos de fotos/ coinciden con el patrón img?.*  ?"
PASO_RESP[3]='3'
PASO_AYUDA[3]="? vale exactamente un carácter. Probá el patrón con echo o con ls -d y contá."
PASO_AYUDA2[3]="Leé el patrón carácter por carácter: 'i', 'm', 'g', después UN carácter
cualquiera (el ?), después un punto, y después cualquier cosa (*). En img10.jpg,
entre 'img' y el punto hay dos caracteres: el ? no alcanza."
PASO_SOL[3]='ls -d fotos/img?.* | wc -l'
PASO_OK[3]="Tres: img1.jpg, img2.jpg e img3.png.
img10.jpg e img11.png quedan afuera: tienen DOS caracteres entre 'img' y el punto, y
? vale por uno solo.
Con img*.* entraban los cinco: * acepta cualquier cantidad. Elegir entre ? y * es
elegir qué tan exacto querés ser."

PASO_TXT[4]="Creá la carpeta fotos/png y mové ahí TODOS los PNG de fotos/, estén en minúsculas o
en mayúsculas (.png o .PNG). El resto de los archivos no se mueve."
PASO_AYUDA[4]="Los comodines distinguen mayúsculas: *.png no encuentra Retrato.PNG. Con
corchetes podés aceptar las dos formas de cada letra: [pP] es 'p o P'. mkdir crea la
carpeta y mv ARCHIVOS… CARPETA/ mueve varios archivos de una vez."
PASO_AYUDA2[4]="bash compara cada nombre con el patrón letra por letra, y 'p' no es 'P'. Un [pP]
acepta cualquiera de las dos en ese lugar. Tres corchetes seguidos, uno por letra,
cubren png, PNG, Png y cualquier mezcla. Probá antes:  echo fotos/*.[pP][nN][gG]"
PASO_SOL[4]='mkdir fotos/png
mv fotos/*.[pP][nN][gG] fotos/png/'
PASO_OK[4]="Los tres PNG están en fotos/png, Retrato.PNG incluido.
Con [pP][nN][gG] cubriste png, PNG y cualquier mezcla. Otra opción válida: dos patrones
en el mismo comando, *.png *.PNG.
Con *.png solo, Retrato.PNG se quedaba en fotos/ sin ningún aviso: bash no 'sabe' que
querías las dos formas."
verificar_4() {
    check_existe "existe la carpeta fotos/png" fotos/png d
    check_conjunto_txt "fotos/png tiene los PNG" "$(ls -A fotos/png 2>/dev/null)" $'img3.png\nimg11.png\nRetrato.PNG'
    check_eq "no quedan PNG sueltos en fotos/" 0 "$(find fotos -maxdepth 1 -type f -iname '*.png' | wc -l)"
    check_eq "los otros archivos siguen en fotos/" 5 "$(find fotos -maxdepth 1 -type f | wc -l)"
}

PASO_TIPO[5]=respuesta
PASO_TXT[5]="Ahora contá TODOS los .jpg de fotos/, ocultos incluidos. ¿Cuántos son?"
PASO_RESP[5]='4'
PASO_AYUDA[5]="Para que un patrón encuentre ocultos, el punto inicial tiene que estar escrito en
el patrón: .*.jpg . Podés poner dos patrones en el mismo comando."
PASO_AYUDA2[5]="bash tiene una regla fija: un punto al principio del nombre solo coincide con
un punto escrito en el patrón, nunca con * ni con ?. Entonces necesitás dos patrones:
uno para los visibles (*.jpg) y otro que empiece con punto (.*.jpg). ls -d evita que
ls entre en carpetas."
PASO_SOL[5]='ls -d fotos/*.jpg fotos/.*.jpg | wc -l'
PASO_OK[5]="Cuatro: los 3 visibles más .oculta.jpg.
El segundo patrón, con el punto escrito, encontró al oculto. bash expandió cada patrón
por separado y le pasó a ls la lista completa.
Ese punto inicial es la trampa número uno de los respaldos con *: cp -r carpeta/*
deja afuera los ocultos (lección de crear y copiar)."

PASO_TXT[6]="Creá logs/q4 y mové ahí los logs del cuarto trimestre: app-10.log, app-11.log y
app-12.log, con UN solo patrón (sin escribir los tres nombres)."
PASO_AYUDA[6]="Los tres empiezan con 'app-1' y después tienen un carácter entre 0 y 2. Un [ ] es
un solo carácter, así que el rango va solo sobre la última cifra. Probalo antes con
echo."
PASO_AYUDA2[6]="Pensalo carácter por carácter: 'app-', después un 1 que es igual en los tres,
después UN carácter que puede ser 0, 1 o 2, y después '.log'. El corchete va solo en
la posición que cambia. Antes del mv:  echo logs/app-1___.log"
PASO_SOL[6]='mkdir logs/q4
mv logs/app-1[0-2].log logs/q4/'
PASO_OK[6]="Los tres meses del cuarto trimestre están en logs/q4.
app-1[0-2].log: el 1 es fijo y el corchete cubre la segunda cifra.
Con app-[10-12].log no se movía nada: para bash es UN carácter de {0, 1, 2}, y mv
recibía el patrón literal y se quejaba de que no existe (demo 3)."
verificar_6() {
    check_existe "existe la carpeta logs/q4" logs/q4 d
    check_conjunto_txt "logs/q4 tiene los meses 10, 11 y 12" "$(ls -A logs/q4 2>/dev/null)" $'app-10.log\napp-11.log\napp-12.log'
    check_eq "en logs/ quedan los meses 01 a 09" 9 "$(find logs -maxdepth 1 -name 'app-0*.log' | wc -l)"
    check_existe "logs/sistema.log sigue en su lugar" logs/sistema.log f
}

PASO_TXT[7]="Creá logs/q1 y mové ahí los logs de enero, febrero y marzo (app-01.log a
app-03.log), otra vez con un solo patrón."
PASO_AYUDA[7]="Ahora la cifra fija es el 0 y la que cambia va del 1 al 3."
PASO_AYUDA2[7]="Mismo razonamiento que el paso 6: 'app-', un 0 fijo, UN carácter del rango que
cambia (1 al 3) y '.log'. Ojo con usar * en lugar del corchete: app-0* también
abarca del 04 al 09."
PASO_SOL[7]='mkdir logs/q1
mv logs/app-0[1-3].log logs/q1/'
PASO_OK[7]="Enero, febrero y marzo, en logs/q1.
Mismo truco, otro rango: un 0 fijo y [1-3] para la cifra que cambia.
Si hubieras puesto app-0*.log, te llevabas todo el año hasta septiembre: * no sabe
dónde parar."
verificar_7() {
    check_existe "existe la carpeta logs/q1" logs/q1 d
    check_conjunto_txt "logs/q1 tiene los meses 01, 02 y 03" "$(ls -A logs/q1 2>/dev/null)" $'app-01.log\napp-02.log\napp-03.log'
    check_eq "en logs/ quedan los meses 04 a 09" 6 "$(find logs -maxdepth 1 -name 'app-0*.log' | wc -l)"
}

PASO_TXT[8]="Creá docs/backup y COPIÁ ahí (sin moverlos) todos los .txt de docs/ cuyo nombre NO
empiece con un número."
PASO_AYUDA[8]="[!0-9] es 'un carácter que no sea un dígito'. Ponelo al principio del patrón y
seguí con *.txt. Para copiar en vez de mover: cp."
PASO_AYUDA2[8]="El ! justo después del [ invierte el conjunto: [!0-9] es cualquier carácter
MENOS un dígito. Al principio del patrón, describe la primera letra del nombre. Después
* para el resto y .txt para el final."
PASO_SOL[8]='mkdir docs/backup
cp docs/[!0-9]*.txt docs/backup/'
PASO_OK[8]="a.txt, b.txt y Z.txt, copiados. 1.txt y 2.txt quedaron afuera.
[!0-9] y [^0-9] son lo mismo en bash: 'cualquier carácter que no sea un dígito'.
Fijate que notas.md no entró: no termina en .txt. Y los originales siguen en docs/,
porque cp copia."
verificar_8() {
    check_existe "existe la carpeta docs/backup" docs/backup d
    check_conjunto_txt "docs/backup tiene los .txt que no empiezan con número" "$(ls -A docs/backup 2>/dev/null)" $'a.txt\nb.txt\nZ.txt'
    check_eq "los originales siguen en docs/ (era copiar)" 5 "$(find docs -maxdepth 1 -name '*.txt' | wc -l)"
}

PASO_TIPO[9]=uso
PASO_RC_LIBRE[9]=1
PASO_TXT[9]="Probá qué pasa cuando un patrón no coincide con nada: listá con ls los .gif de
fotos/ (no hay ninguno). Leé bien el mensaje de error."
PASO_USO[9]='ls .*\*\.gif'
PASO_AYUDA[9]="Es un comando normal de ls con un patrón *.gif. Va a fallar: el objetivo es leer
el error."
PASO_AYUDA2[9]="bash busca archivos que terminen en .gif, no encuentra ninguno y, por defecto,
le pasa a ls el TEXTO del patrón, con el asterisco. ls busca un archivo que se llame
literalmente así. Fijate qué nombre aparece en el error."
PASO_SOL[9]='ls fotos/*.gif'
PASO_OK[9]="ls se quejó de 'fotos/*.gif', con el asterisco: como no hubo coincidencias, bash le
pasó el patrón literal.
Con ls solo es un error raro. Con touch o con un script, ese texto literal se usa como
nombre de archivo (el paso que viene).
Si en un script preferís que desaparezca: shopt -s nullglob (demo 6). Pero por defecto
está apagado en todos lados."

PASO_TXT[10]="Creá en docs/ los archivos vacíos dia1.txt, dia2.txt, dia3.txt, dia4.txt y
dia5.txt con un solo comando corto (sin escribir los cinco nombres)."
PASO_AYUDA[10]="Un comodín no sirve: solo encuentra archivos que YA existen. Lo que genera
nombres nuevos son las llaves: {1..5} se convierte en 1 2 3 4 5. touch crea archivos
vacíos."
PASO_AYUDA2[10]="Las llaves no buscan en el disco: arman texto. dia{1..5}.txt se convierte, antes
de ejecutar nada, en cinco palabras: dia1.txt dia2.txt … dia5.txt. touch recibe esas
cinco y crea cada una. La forma:  touch docs/dia{_.._}.txt"
PASO_SOL[10]='touch docs/dia{1..5}.txt'
PASO_OK[10]="Los cinco archivos, creados con un solo comando.
Las llaves generan texto aunque no exista nada; los comodines filtran lo que existe.
Probá:  echo dia{1..5}.txt  y vas a ver las cinco palabras.
Con dia[1-5].txt no funcionaba, y el paso siguiente te muestra qué pasa en ese caso."
verificar_10() {
    local k
    for k in 1 2 3 4 5; do check_existe "existe docs/dia$k.txt" "docs/dia$k.txt" f; done
}

PASO_TIPO[11]=respuesta
PASO_TXT[11]="El error típico. Corré este comando (no hay ningún mes1.txt, mes2.txt ni mes3.txt):
    touch docs/mes[1-3].txt
y mirá qué apareció en docs/ (ls docs). ¿Cuántos archivos nuevos que empiezan con
'mes' se crearon? (si alguna vez activaste nullglob, antes:  shopt -u nullglob)"
PASO_RESP[11]='1|uno'
PASO_AYUDA[11]="Corrélo y mirá con  ls docs . Fijate el NOMBRE exacto del archivo nuevo."
PASO_AYUDA2[11]="bash ve el comodín [1-3] y busca archivos que se llamen mes1.txt, mes2.txt o
mes3.txt. No hay ninguno, así que deja el patrón tal cual: touch recibe UNA palabra,
'docs/mes[1-3].txt', y crea un archivo con ese nombre, corchetes incluidos."
PASO_SOL[11]="touch docs/mes[1-3].txt; ls docs | grep -c '^mes'"
PASO_OK[11]="Uno, y con un nombre raro: 'mes[1-3].txt', con los corchetes adentro.
bash no encontró coincidencias y le pasó el patrón literal a touch, que lo usó como
nombre. Sin ningún error.
Para borrarlo, con comillas (así bash no intenta expandirlo):  rm 'docs/mes[1-3].txt'
Para crear los tres de verdad: llaves, touch docs/mes{1..3}.txt"

cierre() {
    cat <<'EOF'
  1. ¿Quién expande el *: bash o ls? ¿Cómo lo podés comprobar?
  2. ¿Por qué [10-12] no sirve para los meses 10 a 12? ¿Cuál es el patrón correcto?
  3. Vas a hacer un respaldo con  cp -r carpeta/* destino/ . ¿Qué archivos se pierden
     y por qué?
  4. ¿Qué diferencia hay entre  touch dia{1..3}.txt  y  touch dia[1-3].txt  si los
     archivos no existen? ¿Qué crea cada uno?
EOF
}
