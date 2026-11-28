# Lección del Aula · sort y uniq (desbloquea el átomo "sort-uniq")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
LECCION_ID=sort-uniq
LECCION_VERSION=2
LECCION_TITULO="sort y uniq: ordenar, contar y rankear"
LECCION_ATOMO=sort-uniq
LECCION_MINUTOS=45
LECCION_COMANDOS="sort uniq cut head tail"

VENTAS='fecha,vendedor,producto,cantidad,monto
2026-11-01,ana,teclado,1,15000
2026-11-01,beto,mouse,2,8000
2026-11-02,ana,monitor,1,250000
2026-11-02,carla,teclado,1,15000
2026-11-03,ana,mouse,1,4000
2026-11-03,beto,monitor,1,240000
2026-11-04,dani,cable,3,3000
2026-11-04,ana,cable,1,1000
2026-11-05,beto,teclado,1,16000
2026-11-05,carla,mouse,1,4500'

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: sort compara de a dos, uniq solo mira al vecino"
teoria_1() {
    cat <<'EOF'
Dos herramientas chicas que juntas hacen análisis de datos de verdad. Para usarlas
sin sorpresas hay que entender cómo trabaja cada una por dentro, porque trabajan
MUY distinto.

sort: lee TODO y después ordena

   sort no puede empezar a imprimir hasta haber leído la última línea (la más chica
   podría estar al final). Entonces lee todas, las compara DE A DOS con una regla
   ("¿esta va antes que esa?") y las imprime en orden.

   La regla por defecto es de TEXTO, carácter por carácter, como en un diccionario.
   Toda la parte 2 es sobre esa regla y cómo cambiarla.

uniq: lee de a una y solo se acuerda de la ANTERIOR

   uniq no ordena nada ni guarda una lista. Para cada línea se pregunta una sola
   cosa: "¿es igual a la que acabo de ver?". Si sí, no la imprime (o la cuenta).

        entrada        uniq piensa                      salida
        ana            (primera)                        ana
        beto           ¿igual a ana? no                 beto
        ana            ¿igual a beto? no                ana     ← ¡otra vez!
        ana            ¿igual a ana? sí → la salteo

   ana salió DOS veces, porque sus repeticiones no estaban juntas. uniq no "sabe"
   que ya la vio antes: solo compara con la vecina de arriba.

Por eso uniq casi siempre va DESPUÉS de sort: sort deja las iguales una al lado de
la otra, y recién ahí uniq las puede juntar.

        sort  →  ana ana ana beto   →  uniq  →  ana beto

sort -u hace las dos cosas de una (ordenar y sacar repetidas). uniq solo vale la pena
cuando querés lo que sort -u no hace: CONTAR (-c) o separar las repetidas de las
únicas (-d, -u).

Este estilo de trabajo es la filosofía de Unix: cada herramienta hace UNA cosa bien
y se conectan con pipes. cut corta una columna, sort ordena, uniq cuenta, head se
queda con las primeras. El ranking de la parte 4 es eso: seis piezas chicas.
EOF
}

TEORIA_TIT[2]="Cómo compara sort: texto, números y el idioma"
teoria_2() {
    cat <<'EOF'
Por defecto, sort compara como un diccionario: el primer carácter de cada línea, y
si empatan, el segundo, y así.

   $ sort numeros.txt              $ sort -n numeros.txt
   100                             3
   1000                            9
   25                              25
   3                               42
   42                              100
   9                               1000

   ¿Por qué 100 antes que 9? Como TEXTO, "100" empieza con '1' y "9" con '9', y '1'
   va antes que '9'. Ahí se decide: el resto ni se mira. Es lo mismo que "árbol" va
   antes que "barco", aunque "árbol" tenga más letras.

Las opciones que cambian la regla:

   -n     numérico: lee el número del principio de la línea y compara valores
          (lo que no es número vale 0: una cabecera "monto" queda primera)
   -h     tamaños legibles: 512 < 2K < 3M < 1G (lo que imprimen du -h y ls -lh)
   -r     invierte el resultado de la regla: de mayor a menor
   -f     ignora mayúsculas
   -u     después de ordenar, deja una sola copia de cada línea repetida

   Se juntan en un solo guion: -rn (numérico invertido) es de lo que más vas a tipear.

El idioma también decide (y sorprende)

   sort respeta las reglas de orden de tu idioma (el "locale"). En español, las
   mayúsculas y las minúsculas se intercalan; en el orden "C" (el de las
   computadoras, por código ASCII), todas las mayúsculas van antes:

   $ printf 'b\nA\na\nB\n' | sort             →   a A b B
   $ printf 'b\nA\na\nB\n' | LC_ALL=C sort    →   A B a b

   LC_ALL=C delante de un comando le cambia el idioma solo a ese comando. En
   scripts se usa para que el orden sea el mismo en cualquier máquina. Para el día a
   día no hace falta: solo acordate de que existe cuando un orden "no tiene sentido".

Demos 1 y 9: texto contra número, y el idioma.
EOF
}

TEORIA_TIT[3]="Ordenar por columnas: -t y -k"
teoria_3() {
    cat <<'EOF'
Muchas veces no querés ordenar por la línea entera, sino por UNA columna: el monto
de una venta, el tamaño de un archivo, la tercera columna de un log.

   2026-11-02,ana,monitor,1,250000
   └──1─────┘ └2┘ └──3──┘ 4 └─5──┘      con -t, las columnas se cortan en cada coma

   -t,        el separador de columnas es la coma (sin -t, son los espacios)
   -k5,5      la CLAVE de orden es la columna 5: empieza en la 5 y TERMINA en la 5
   -k5,5n     esa clave, comparada como número
   -k5,5nr    como número y de mayor a menor (la r afecta solo a esa clave)

   $ tail -n +2 ventas.csv | sort -t, -k5,5nr | head -n 1
   2026-11-02,ana,monitor,1,250000

El detalle que más confunde: -k5 contra -k5,5

   -k5     la clave va desde la columna 5 HASTA EL FINAL de la línea
   -k5,5   la clave es SOLO la columna 5

   Si la columna está al final de la línea, da lo mismo. Si está en el medio, no:

   $ printf 'x,b,2\ny,b,1\n' | sort -t, -k2         $ … | sort -t, -k2,2
   y,b,1                                             x,b,2
   x,b,2                                             y,b,1

   Con -k2 la clave de cada línea es "b,2" y "b,1": gana "b,1". Con -k2,2 la clave
   es "b" en las dos: empatan, y sort desempata comparando la línea entera (x < y).
   Regla práctica: escribí SIEMPRE -kN,N. Nunca te equivocás.

Varias claves: si la primera empata, decide la segunda.

   sort -t, -k2,2 -k5,5nr ventas.csv      por vendedor, y dentro de cada vendedor,
                                          por monto de mayor a menor

-o: guardar en un archivo, incluso en el MISMO que lee

   sort -n -o numeros.txt numeros.txt     ✔ ordena "en el lugar"
   sort -n numeros.txt > numeros.txt      ✘ lo deja VACÍO

   ¿Por qué? Lección de redirecciones: bash redirige ANTES de arrancar sort, y > vacía
   el archivo. Cuando sort va a leer numeros.txt, ya está vacío. Con -o, el archivo
   lo abre sort, y sort lo escribe recién al final, después de haberlo leído entero.

Demos 4, 7 y 8: la cabecera, -k2 contra -k2,2, y el archivo vaciado.
EOF
}

TEORIA_TIT[4]="uniq y el ranking: la receta más usada de la terminal"
teoria_4() {
    cat <<'EOF'
Las opciones de uniq (siempre sobre una entrada YA ordenada):

   uniq           una copia de cada línea (lo mismo que sort -u)
   uniq -c        antepone CUÁNTAS veces aparecía:      3 ana
   uniq -d        solo las que estaban repetidas (una copia de cada una)
   uniq -u        solo las que aparecían UNA vez
   uniq -i        ignora mayúsculas al comparar

head y tail, para quedarte con un pedazo:

   head -n 3          las 3 primeras líneas
   tail -n 3          las 3 últimas
   tail -n +2         desde la línea 2 hasta el final: "saltear la cabecera"
   head -n -1         todas menos la última

El ranking: "¿quién aparece más?"

   cut -d, -f2 ventas.csv | tail -n +2 | sort | uniq -c | sort -rn | head -n 3

Leelo como una cadena de montaje, mirando qué pasa en cada estación:

   cut -d, -f2        vendedor ana beto ana carla ana beto dani ana beto carla
                      (solo la columna 2, con la cabecera "vendedor" incluida)
   tail -n +2         ana beto ana carla ana beto dani ana beto carla
                      (sin la cabecera)
   sort               ana ana ana ana beto beto beto carla carla dani
                      (las iguales, juntas: ahora uniq puede trabajar)
   uniq -c            4 ana · 3 beto · 2 carla · 1 dani
                      (cada nombre con su cantidad adelante)
   sort -rn           igual, ordenado por esa cantidad, de mayor a menor
                      (-n lee el número del principio: el que puso uniq -c)
   head -n 3          4 ana · 3 beto · 2 carla

   Cambiá la columna y la pregunta cambia: -f3 son los productos más vendidos, la
   columna 1 de un log de acceso son las IPs que más pidieron. La receta es la misma.

Un detalle de uniq -c: el número va con espacios adelante para alinear ("      4
ana"). Si después tenés que procesar esa salida, acordate de que esos espacios están.

Si te trabás armando un ranking, construilo de a una estación: agregá un comando,
mirá la salida, agregá el siguiente. Así ves dónde se rompe. Demo 5.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ sort archivo  con números
    Compara como texto: 100 antes que 9.
    → sort -n  (y -rn para mayor a menor)

  ✘ uniq archivo  sin ordenar
    uniq solo compara con la línea anterior: las repetidas separadas no las ve.
    → sort archivo | uniq   (o sort -u)

  ✘ sort -n ventas.csv  y la cabecera queda primera
    "monto" no es un número: para -n vale 0.
    → tail -n +2 ventas.csv | sort -n …

  ✘ sort -t, -k2  y el orden sale "raro"
    -k2 toma desde la columna 2 hasta el final de la línea.
    → -k2,2  (empieza y termina en la 2)

  ✘ sort -k5,5n  en un CSV, sin -t,
    Sin -t, las columnas se separan por espacios: en un CSV toda la línea es UNA
    columna, y no hay columna 5.
    → sort -t, -k5,5n

  ✘ sort archivo > archivo
    bash vacía el archivo antes de que sort lo lea. Queda vacío, sin ningún error.
    → sort -o archivo archivo

  ✘ el ranking ordenado al revés o como texto
    Después de uniq -c hay que ordenar por el NÚMERO: sort -rn, no sort.

Machete:

  sort f              texto, A→Z           sort -n f       números, menor → mayor
  sort -rn f          números, mayor → menor               sort -h f   2K < 1G
  sort -u f           ordenado y sin repetir               sort -f f   sin mayúsculas
  sort -t, -k5,5n f   por la columna 5, como número
  sort -o f f         ordenar un archivo en el lugar
  sort | uniq -c      contar cada valor    uniq -d   repetidos    uniq -u   únicos
  tail -n +2          sin la cabecera      head -n 3   las primeras 3
  … | sort | uniq -c | sort -rn | head    EL RANKING

Dónde leerlo:

  man sort  →  /-k     (y /KEYDEF: cómo se escribe una clave)
            →  /-t     /-n     /-h     /-o     /-u
  man uniq  →  /-c     /-d     /-u     (y el aviso: compara líneas ADYACENTES)
  man tail  →  /-n     (el +NUM: "desde la línea NUM")

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    printf '%s\n' "$VENTAS" > ventas.csv
    printf '%s\n' 9 100 25 3 1000 42 > numeros.txt
    printf '%s\n' ana@x.com beto@x.com ana@x.com ana@x.com carla@x.com beto@x.com dani@x.com > suscriptos.txt
}

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="texto contra número"
DEMO_CMD[1]='sort numeros.txt | tr "\n" " "; echo
sort -n numeros.txt | tr "\n" " "; echo
sort -rn numeros.txt | tr "\n" " "; echo'
DEMO_TXT[1]="Como texto, '1000' va antes que '25' porque '1' < '2' y ahí se decide. Con -n se
comparan los valores. Con -rn, al revés. (El tr pone todo en una línea para leerlo
fácil.)"

DEMO_TIT[2]="uniq solo ve vecinos"
DEMO_CMD[2]='uniq suscriptos.txt
sort suscriptos.txt | uniq
sort -u suscriptos.txt'
DEMO_TXT[2]="Sin sort, ana y beto aparecen dos veces: sus repeticiones no estaban juntas y uniq
solo compara con la línea anterior. Con sort antes, quedan juntas y uniq las colapsa.
sort -u hace lo mismo en un solo comando."

DEMO_TIT[3]="contar y quedarse con los repetidos"
DEMO_CMD[3]='sort suscriptos.txt | uniq -c
sort suscriptos.txt | uniq -d
sort suscriptos.txt | uniq -u'
DEMO_TXT[3]="-c antepone la cantidad; -d muestra cada repetida una sola vez; -u solo las que
aparecían una vez. Las tres necesitan el sort antes."

DEMO_TIT[4]="ordenar por una columna (y la cabecera)"
DEMO_CMD[4]='sort -t, -k5,5n ventas.csv | head -n 3
tail -n +2 ventas.csv | sort -t, -k5,5n | head -n 3'
DEMO_TXT[4]="La cabecera 'monto' no es un número: para -n vale 0 y queda primera. Con tail -n +2
la sacás antes de ordenar."

DEMO_TIT[5]="el ranking, estación por estación"
DEMO_CMD[5]='cut -d, -f2 ventas.csv | head -n 4
cut -d, -f2 ventas.csv | tail -n +2 | sort | head -n 5
cut -d, -f2 ventas.csv | tail -n +2 | sort | uniq -c
cut -d, -f2 ventas.csv | tail -n +2 | sort | uniq -c | sort -rn | head -n 3'
DEMO_TXT[5]="Cada línea agrega una estación a la cadena. Primero la columna sola (con la
cabecera). Después sin cabecera y ordenada: las iguales quedan juntas. Después uniq -c
las cuenta. Al final sort -rn ordena por ese número y head se queda con el top 3. Así
se arma (y se depura) cualquier ranking."

DEMO_TIT[6]="por dentro: uniq -c sin sort cuenta rachas"
DEMO_CMD[6]="printf 'ana\nbeto\nana\nana\n' | uniq -c
printf 'ana\nbeto\nana\nana\n' | sort | uniq -c"
DEMO_TXT[6]="Sin sort, uniq -c no cuenta cuántas veces aparece ana: cuenta cada RACHA de líneas
iguales seguidas (1 ana, después 1 beto, después 2 ana). Con sort, todas las ana
forman una sola racha: 3."

DEMO_TIT[7]="por dentro: -k2 contra -k2,2"
DEMO_CMD[7]="printf 'x,b,2\ny,b,1\n' | sort -t, -k2
printf 'x,b,2\ny,b,1\n' | sort -t, -k2,2"
DEMO_TXT[7]="Con -k2 la clave es 'desde la columna 2 hasta el final': 'b,2' contra 'b,1', y gana
y. Con -k2,2 la clave es solo 'b' en las dos: empatan, y sort desempata con la línea
entera, donde gana x. Mismo dato, otro orden: por eso conviene escribir siempre -kN,N."

DEMO_TIT[8]="por dentro: sort archivo > archivo lo deja vacío"
DEMO_CMD[8]='cp numeros.txt copia.txt
sort -n copia.txt > copia.txt
wc -l copia.txt
cp numeros.txt copia.txt
sort -n -o copia.txt copia.txt
cat copia.txt | tr "\n" " "; echo'
DEMO_TXT[8]="Ningún error, y copia.txt quedó con 0 líneas. Bash abrió copia.txt con > (y lo
vació) ANTES de arrancar sort: cuando sort fue a leerlo, ya no había nada. Con -o el
archivo lo maneja sort, que lo lee entero y recién al final escribe el resultado."

DEMO_TIT[9]="el idioma cambia el orden"
DEMO_CMD[9]="printf 'b\nA\na\nB\n' | sort | tr '\n' ' '; echo
printf 'b\nA\na\nB\n' | LC_ALL=C sort | tr '\n' ' '; echo"
DEMO_TXT[9]="Con el idioma del sistema, mayúsculas y minúsculas se intercalan. Con LC_ALL=C (el
orden de la tabla ASCII) todas las mayúsculas van primero. Si un orden te parece
'raro', puede ser esto. En scripts, LC_ALL=C da el mismo orden en cualquier máquina."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=respuesta
PASO_TXT[1]="Si ordenás numeros.txt con sort SIN opciones, ¿qué número queda primero?"
PASO_RESP[1]='100'
PASO_AYUDA[1]="Probalo: sort numeros.txt. Pensá en cómo se ordenan las palabras en un
diccionario."
PASO_AYUDA2[1]="Sin opciones, sort compara como TEXTO: el primer carácter de cada línea, y solo
si empatan mira el segundo. Los números de numeros.txt empiezan con 9, 1, 2, 3, 1 y 4.
Entre los que empiezan con 1 (100 y 1000), decide el carácter siguiente... o que uno
se termine antes."
PASO_SOL[1]='sort numeros.txt | head -n 1'
PASO_OK[1]="100. Como texto, '100' empieza con '1', y eso ya le gana a '25', '3', '42' y '9'.
Contra '1000' empatan '1', '0' y '0', y '100' se termina antes: el más corto va
primero, como 'casa' antes que 'casas'.
sort no 'lee números' a menos que se lo pidas. Ese es el paso siguiente."

PASO_TXT[2]="Guardá en ordenados.txt los números de numeros.txt de MAYOR a MENOR."
PASO_AYUDA[2]="Dos opciones de sort: numérico e invertido. Se pueden juntar en un solo guion."
PASO_AYUDA2[2]="-n cambia la regla de comparación: en vez de carácter por carácter, lee el
número entero de cada línea y compara valores. -r invierte el resultado, así el más
grande va primero. Las dos juntas: -rn. Y > guarda la salida en el archivo NUEVO."
PASO_SOL[2]='sort -rn numeros.txt > ordenados.txt'
PASO_OK[2]="1000, 100, 42, 25, 9 y 3: -n comparó valores y -r dio vuelta el orden.
-rn es de las combinaciones que más vas a tipear: 'los más grandes primero' (archivos
más pesados, IPs con más pedidos, procesos que más memoria usan).
Fijate que guardaste en un archivo DISTINTO del que leías. Si hubieras puesto el mismo,
pasaba lo del paso siguiente."
verificar_2() { check_contenido "ordenados.txt va de mayor a menor" ordenados.txt $'1000\n100\n42\n25\n9\n3\n'; }

PASO_TIPO[3]=respuesta
PASO_TXT[3]="El error típico: ordenar un archivo 'en el mismo archivo' con una redirección.
Corré estos dos comandos:
    cp numeros.txt copia.txt
    sort -n copia.txt > copia.txt
¿Cuántas líneas tiene ahora copia.txt? (un número)"
PASO_RESP[3]='0|cero|ninguna'
PASO_AYUDA[3]="Corrélos y contá con wc -l copia.txt. Después pensá: ¿quién abre copia.txt para
escribir, y cuándo? (lección de redirecciones)"
PASO_AYUDA2[3]="Antes de arrancar sort, bash procesa  > copia.txt : abre el archivo para escribir
y lo VACÍA (es lo que hace >). Recién después arranca sort, que abre copia.txt para
leer... y lo encuentra vacío. Ordena cero líneas y escribe cero líneas."
PASO_SOL[3]='cp numeros.txt copia.txt; sort -n copia.txt > copia.txt; wc -l < copia.txt'
PASO_OK[3]="Cero. Ningún mensaje de error, y el archivo se perdió: bash lo vació con > antes de
que sort llegara a leerlo.
Pasa con cualquier comando que lea y escriba el mismo archivo (sort, grep, sed, cut…).
La regla de la lección de redirecciones, otra vez: la redirección va primero.
Para sort la solución es -o:  sort -n -o copia.txt copia.txt . Ahí el archivo lo
maneja sort, que lo lee entero antes de escribir (demo 8)."

PASO_TIPO[4]=respuesta
PASO_TXT[4]="¿Cuántas ventas tiene ventas.csv SIN contar la cabecera?"
PASO_RESP[4]='10'
PASO_AYUDA[4]="tail -n +2 empieza desde la segunda línea. Contá con wc -l."
PASO_AYUDA2[4]="tail -n 2 serían las 2 ÚLTIMAS líneas; con el + adelante, tail -n +2 cambia el
significado: 'desde la línea 2 hasta el final'. Es decir, todo menos la primera, que
en un CSV es la cabecera. Después wc -l cuenta las líneas que pasaron."
PASO_SOL[4]='tail -n +2 ventas.csv | wc -l'
PASO_OK[4]="10. tail -n +2 se saltea la primera línea, y wc -l cuenta las que quedan.
Si hubieras contado ventas.csv entero, te daba 11: la cabecera también es una línea.
tail -n +2 es el 'saltear cabecera' universal, y lo vas a necesitar antes de cada sort
-n de un CSV. Su opuesto es head -n -1: todas menos la última."

PASO_TXT[5]="Guardá en por-monto.csv las ventas SIN la cabecera, ordenadas por monto (columna 5)
de MENOR a MAYOR."
PASO_AYUDA[5]="Primero sacá la cabecera, después sort con separador coma (-t,) y la clave de la
columna 5 como número (-k5,5n)."
PASO_AYUDA2[5]="Para que sort ordene por una columna necesita dos datos: dónde se corta cada
columna (-t, porque es un CSV) y cuál es la clave (-k5,5: empieza y termina en la 5).
La n pegada a la clave dice que esa columna se compara como número. Y la cabecera la
sacás antes con tail -n +2, porque 'monto' para -n vale 0."
PASO_SOL[5]='tail -n +2 ventas.csv | sort -t, -k5,5n > por-monto.csv'
PASO_OK[5]="De 1000 a 250000, sin la cabecera.
-t, le dijo a sort que las columnas se cortan en las comas, y -k5,5n que compare solo
la columna 5, como número.
Sin -t, sort habría buscado columnas separadas por espacios, y en un CSV no hay: la
línea entera era una sola columna. Sin la n, 15000 iba antes que 4000 (orden de
texto)."
verificar_5() {
    [ -f por-monto.csv ] || { fail "existe por-monto.csv" "un archivo" "no existe"; return; }
    check_conjunto "tiene las 10 ventas y no la cabecera" por-monto.csv "$(tail -n +2 <<< "$VENTAS")"
    local m; m=$(cut -d, -f5 por-monto.csv | tr '\n' ' ')
    check_eq "los montos van de menor a mayor" "$(cut -d, -f5 por-monto.csv | sort -n | tr '\n' ' ')" "$m"
}

PASO_TXT[6]="Guardá en productos.txt los productos DISTINTOS de ventas.csv (columna 3), uno por
línea, sin repetir y sin la palabra de la cabecera."
PASO_AYUDA[6]="cut -d, -f3 saca la columna; tail -n +2, la cabecera; sort -u ordena y saca
repetidos."
PASO_AYUDA2[6]="Es una cadena de tres estaciones: cut se queda con la columna 3 de cada línea
(cortando en las comas), tail le saca la primera ('producto'), y sort -u las ordena
para que las iguales queden juntas y deja una copia de cada una."
PASO_SOL[6]='cut -d, -f3 ventas.csv | tail -n +2 | sort -u > productos.txt'
PASO_OK[6]="cable, monitor, mouse y teclado: cuatro productos distintos.
sort -u es lo mismo que sort | uniq: ordena, y después deja una copia de cada línea.
Funciona porque al ordenar las repetidas quedan juntas.
El orden de las estaciones importa poco acá, pero el tail tiene que ir antes del sort:
si no, 'producto' se mezcla con los demás y ya no es la primera línea."
verificar_6() {
    check_conjunto "productos.txt tiene los 4 productos" productos.txt $'teclado\nmouse\nmonitor\ncable'
    check_eq "sin repetir" 4 "$(grep -c . productos.txt 2>/dev/null)"
}

PASO_TIPO[7]=respuesta
PASO_TXT[7]="¿Cuántas líneas devuelve  uniq suscriptos.txt  (sin sort)?"
PASO_RESP[7]='6'
PASO_AYUDA[7]="Corrélo y contá, o pasalo por wc -l. Después compará con  sort suscriptos.txt |
uniq ."
PASO_AYUDA2[7]="uniq lee de a una línea y la compara SOLO con la anterior. Mirá el orden de
suscriptos.txt: ana, beto, ana, ana, carla, beto, dani. ¿Cuántas veces cambia la
línea respecto de la de arriba? Cada cambio es una línea en la salida."
PASO_SOL[7]='uniq suscriptos.txt | wc -l'
PASO_OK[7]="6 en vez de 4 direcciones distintas. uniq solo juntó las dos ana que estaban
seguidas; la ana del principio y las dos beto quedaron separadas.
uniq no recuerda lo que vio antes: compara con la vecina de arriba y nada más.
Sin sort antes, uniq 'miente' sin dar ningún error. Es la trampa del desafío."

PASO_TXT[8]="Guardá en repetidos.txt las direcciones de suscriptos.txt que aparecen MÁS DE UNA
VEZ (cada una, una sola vez)."
PASO_AYUDA[8]="sort para juntarlas y una opción de uniq que deja solo las repetidas."
PASO_AYUDA2[8]="Después de sort, todas las copias de una dirección quedan seguidas. uniq tiene
una opción que, de cada grupo de líneas iguales seguidas, imprime una sola copia, y
SOLO si el grupo tenía más de una línea (las 'duplicadas'). Buscala en man uniq."
PASO_SOL[8]='sort suscriptos.txt | uniq -d > repetidos.txt'
PASO_OK[8]="ana y beto, una vez cada una. uniq -d imprime una copia de cada grupo que tenía
repetidas.
Su opuesto es uniq -u: solo las que aparecían una sola vez (carla y dani).
Sin el sort, uniq -d no habría encontrado a beto (sus dos copias estaban separadas)."
verificar_8() {
    check_conjunto "repetidos.txt tiene las direcciones repetidas" repetidos.txt $'ana@x.com\nbeto@x.com'
    check_eq "cada una una sola vez" 2 "$(grep -c . repetidos.txt 2>/dev/null)"
}

PASO_TXT[9]="Guardá en top.txt los 3 vendedores con MÁS ventas (cantidad de líneas), de mayor a
menor, cada línea con la cantidad y el nombre (por ejemplo: 4 ana)."
PASO_AYUDA[9]="Es el ranking de la teoría con la columna del vendedor (2): cut, saltear
cabecera, sort, uniq -c, sort -rn y head -n 3."
PASO_AYUDA2[9]="Armalo de a una estación, mirando la salida cada vez (demo 5): la columna 2, sin
cabecera, ordenada (para que uniq pueda contar), contada con uniq -c (queda 'N
nombre'), ordenada otra vez pero por ese número y de mayor a menor (-rn), y las 3
primeras."
PASO_SOL[9]='cut -d, -f2 ventas.csv | tail -n +2 | sort | uniq -c | sort -rn | head -n 3 > top.txt'
PASO_OK[9]="4 ana, 3 beto y 2 carla: seis comandos chicos, una respuesta.
Hay DOS sort con trabajos distintos: el primero junta los nombres iguales para que
uniq -c los pueda contar; el segundo ordena por la cantidad que puso uniq -c.
Este patrón sirve para IPs de un log, usuarios, errores, lo que sea: cambia la columna
y la receta es la misma."
verificar_9() {
    [ -f top.txt ] || { fail "existe top.txt" "un archivo" "no existe"; return; }
    check_eq "top.txt tiene el top 3 con cantidad y nombre" "4 ana|3 beto|2 carla" "$(sed -e 's/^[[:space:]]*//' -e 's/[[:space:]][[:space:]]*/ /g' top.txt | paste -sd'|')"
}

PASO_TIPO[10]=respuesta
PASO_TXT[10]="¿Qué vendedor hizo la venta de MAYOR monto?"
PASO_RESP[10]='ana'
PASO_AYUDA[10]="Ordená las ventas (sin cabecera) por la columna 5 numérica e invertida, quedate
con la primera línea y mirá el vendedor (o cortalo con cut)."
PASO_AYUDA2[10]="Es el paso 5 dado vuelta: -k5,5nr ordena por la columna 5 como número y de
mayor a menor, así la venta más grande queda arriba. head -n 1 se queda con esa
línea y cut -d, -f2 saca el vendedor."
PASO_SOL[10]='tail -n +2 ventas.csv | sort -t, -k5,5nr | head -n 1 | cut -d, -f2'
PASO_OK[10]="ana, con el monitor de 250000.
Fijate que la r puede ir pegada a la clave: -k5,5nr invierte solo esa columna. Con
varias claves, cada una puede tener su propio orden.
Si te hubieras olvidado la n, como texto '8000' le ganaba a '250000' ('8' > '2'), y
el vendedor era beto: la respuesta mal, sin ningún error."

cierre() {
    cat <<'EOF'
  1. ¿Por qué  sort numeros.txt  pone 100 antes que 9? ¿Qué opción lo arregla?
  2. ¿Por qué uniq casi siempre va después de sort? ¿Qué compara uniq exactamente?
  3. ¿Qué diferencia hay entre  -k5  y  -k5,5 ?
  4. ¿Por qué  sort f > f  deja el archivo vacío? ¿Cómo lo hacés bien?
  5. Escribí de memoria el ranking: las 5 IPs que más aparecen en la columna 1 de un
     log.
EOF
}
