# Lección del Aula · cut y tr (desbloquea el átomo "cut-tr")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
LECCION_ID=cut-tr
LECCION_VERSION=2
LECCION_TITULO="cut y tr: cortar columnas y transformar caracteres"
LECCION_ATOMO=cut-tr
LECCION_MINUTOS=45
LECCION_COMANDOS="cut tr cat od file"

PASSWD='root:x:0:0:root:/root:/bin/bash
ana:x:1000:1000:Ana Pérez:/home/ana:/bin/bash
beto:x:1001:1001:Beto:/home/beto:/bin/zsh
www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin'
CODIGOS='AB-1234-XY
CD-5678-ZW
EF-9012-QR'
ESPACIOS='1   ana     cordoba
2 beto  rosario
3    carla   mendoza'

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: cut corta en cada separador, tr cambia letra por letra"
teoria_1() {
    cat <<'EOF'
Dos herramientas chicas que aparecen en todos los pipes. Cada una tiene una forma de
pensar muy concreta, y casi todos los errores vienen de suponer otra.

cut: una tijera que corta en CADA separador

   cut toma cada línea, la corta en cada aparición del separador que le digas (-d) y
   numera los pedazos desde 1. Después te devuelve los pedazos que pediste (-f).

   ana:x:1000:1000:Ana Pérez:/home/ana:/bin/bash          cut -d: -f1,7
   └1┘ 2 └─3┘ └─4┘ └───5───┘ └───6───┘ └───7───┘   →     ana:/bin/bash

   Lo importante: corta en CADA separador, sin pensar. Si hay dos seguidos, entre
   ellos hay un pedazo VACÍO:

   "a  b"   con -d' '  (dos espacios)    →   a | (vacío) | b
             campo 1 = a · campo 2 = nada · campo 3 = b

   cut no sabe qué es una "palabra" ni una "columna" para vos. Sabe de separadores.
   Por eso con columnas separadas por una cantidad variable de espacios, cut se
   equivoca: hay que "aplastar" los espacios antes (con tr, parte 3).

tr: una tabla de traducción, carácter por carácter

   tr recibe DOS listas de caracteres y arma una tabla: el primero de la lista 1 se
   cambia por el primero de la lista 2, el segundo por el segundo, y así.

   tr 'abc' 'xyz'        a → x      b → y      c → z
   echo 'cabeza' | tr 'abc' 'xyz'    →   zxyezx

   Nunca cambia palabras: cambia CARACTERES sueltos. 'tr gato perro' no reemplaza la
   palabra gato: arma la tabla g→p, a→e, t→r, o→r (demo 7).

   Y tr tiene una particularidad: NO acepta nombres de archivo. Lee solo de stdin.
   Le pasás un archivo con < (lección de tee) o con un pipe:

   tr 'a-z' 'A-Z' < nombres.txt          ✔
   tr 'a-z' 'A-Z' nombres.txt            ✘ "operando adicional"

Las dos trabajan línea por línea y escriben en stdout: no modifican el archivo. Para
guardar el resultado, > a un archivo NUEVO (nunca al mismo: lección de sort).
EOF
}

TEORIA_TIT[2]="cut a fondo: campos, caracteres y el separador por defecto"
teoria_2() {
    cat <<'EOF'
Por CAMPOS (con un separador):

   cut -d: -f1 f           el campo 1, cortando en ':'
   cut -d: -f1,6 f         los campos 1 y 6. Salen unidos con el MISMO separador
                           (ana:/home/ana), y siempre en el orden del archivo:
                           -f6,1 da lo mismo que -f1,6
   cut -d, -f2- f          del campo 2 hasta el final
   cut -d, -f-3 f          del principio hasta el 3
   cut -d: -f2 --complement f      todo MENOS el campo 2
   cut -d: -f1,3 --output-delimiter=' ' f     unidos con un espacio en vez de ':'

Por CARACTERES (posiciones fijas, sin separador):

   cut -c1-8 f             los caracteres 1 a 8 de cada línea
   cut -c4- f              del 4 hasta el final
   Sirve para formatos de ancho fijo: códigos, fechas (2026-11-26 → cut -c1-4 = año).

⚠ El separador por defecto es el TAB, no el espacio.

   Si no ponés -d, cut busca tabulaciones. En una línea que no tiene ninguna, no
   encuentra nada que cortar, y la devuelve ENTERA. No da error:

   $ cut -f1 usuarios.passwd
   root:x:0:0:root:/root:/bin/bash            ← la línea entera: no había TABs

   Con -s, las líneas sin separador se descartan en vez de salir enteras.

El archivo que más vas a cortar: /etc/passwd, con 7 campos separados por ':'

   1 usuario   2 x (la contraseña vive en /etc/shadow)   3 UID   4 GID
   5 descripción (el nombre completo)   6 directorio home   7 shell

   cut -d: -f1 /etc/passwd             todos los usuarios
   cut -d: -f1,7 /etc/passwd           usuario y su shell
   grep '^ana:' /etc/passwd | cut -d: -f6     el home de ana

Las columnas separadas por espacios variables (como la salida de ls -l o ps):

   1   ana     cordoba            ← entre columna y columna hay 1, 3 o 5 espacios
   cut -d' ' -f3   te da un campo VACÍO en algunas líneas (parte 1)
   → primero  tr -s ' '  (deja un solo espacio en cada racha), después cut:
     tr -s ' ' < espacios.txt | cut -d' ' -f3

   (awk, en la lección de awk, trata los espacios variables solo.)

Demos 1, 2, 4 y 6: campos, caracteres, la trampa de los espacios y por qué pasa.
EOF
}

TEORIA_TIT[3]="tr a fondo: traducir, borrar y apretar"
teoria_3() {
    cat <<'EOF'
Las tres cosas que hace tr:

1) TRADUCIR: dos listas, posición por posición

   tr 'a-z' 'A-Z'               a-z es un RANGO: abcd…z. Pasa a mayúsculas.
   tr '[:lower:]' '[:upper:]'   lo mismo con CLASES (más claro y portable)
   tr ' ' '_'                   cambia cada espacio por un guion bajo
   tr ':' '\n'                  cada ':' por un salto de línea: un campo por renglón

   Si la segunda lista es más corta, tr repite su último carácter:
   echo abcabc | tr 'abc' 'x'    →   xxxxxx      (a→x, b→x, c→x)

2) BORRAR (-d): una sola lista, los que estén se eliminan

   tr -d '0-9'                  borra todos los dígitos
   tr -d '0-9-'                 dígitos y guiones. El guion va AL FINAL: en el medio
                                se lee como un rango ('0-9' es del 0 al 9)
   tr -d '\r'                   borra el \r de los archivos de Windows (parte 4)

   Con -c (complemento) la lista se invierte: "todos MENOS estos".
   tr -cd '0-9\n'               borra todo lo que NO sea dígito o salto de línea:
   echo 'Tel: (011) 4555-1234' | tr -cd '0-9\n'      →   01145551234

3) APRETAR (-s): una racha del mismo carácter queda en uno solo

   tr -s ' '                    'a     b'  →  'a b'
   tr -s '\n'                   saca las líneas vacías que hay entre medio
   echo hoooola | tr -s o       →   hola

Clases que podés usar:  [:lower:] [:upper:] [:digit:] [:alpha:] [:alnum:]
                        [:space:] (espacio, tab, \n, \r…)  [:punct:] (signos)
Secuencias:             \n salto de línea · \t tab · \r retorno (el de Windows)

⚠ tr trabaja con BYTES, no con letras. Una á, una é o una ñ en UTF-8 ocupan 2 bytes,
  y tr no las entiende como una letra: no las convierte, ni con [:lower:]:

  $ echo 'Pérez ñandú' | tr 'a-z' 'A-Z'
  PéREZ ñANDú                       ← la é, la ñ y la ú quedaron en minúscula

  Para texto con acentos hay otras herramientas (sed con \U, lección de sed; o awk).

Demos 3, 7, 9 y 10: traducir y borrar, por qué tr no conoce palabras, -c, y los
acentos.
EOF
}

TEORIA_TIT[4]="Los finales de línea: \\n, \\r\\n y el famoso ^M"
teoria_4() {
    cat <<'EOF'
Cada línea de un archivo de texto termina con un carácter invisible. Y no todos los
sistemas usan el mismo:

   Linux, macOS     \n         (LF, "salto de línea")
   Windows          \r\n       (CR LF: "retorno de carro" + salto de línea)

   El nombre viene de las máquinas de escribir: el retorno de carro (\r) volvía el
   carro al principio del renglón, y el salto de línea (\n) bajaba un renglón.

Cuando un archivo hecho en Windows llega a Linux, cada línea trae un \r de más, justo
antes del \n. No se ve, pero está. Tres formas de verlo:

   $ cat -A windows.txt              $ od -c windows.txt | head -n 1
   linea uno^M$                      0000000   l   i   n   e   a       u   n   o  \r  \n
                                     (od muestra cada byte: ahí está el \r)
   $ file windows.txt
   windows.txt: ASCII text, with CRLF line terminators

   En cat -A, el ^M es el \r y el $ marca dónde termina la línea.

¿Por qué importa? Porque para Linux ese \r es parte del texto.

   Un script escrito en Windows:   #!/bin/bash\r\n
                                   echo hola\r\n
   $ ./script.sh
   bash: ./script.sh: /bin/bash^M: bad interpreter: No such file or directory

   Lo que pasa por dentro: el sistema lee la primera línea (#!) para saber con qué
   programa correr el script, y el nombre que encuentra es "/bin/bash\r", con el \r
   pegado. Ese programa no existe. El error parece absurdo ("¡/bin/bash existe!"),
   pero está diciendo la verdad: el ^M es parte del nombre.

   Lo mismo con un valor de configuración: puerto=8080\r no es el número 8080, y una
   comparación "¿es igual a 8080?" da falso.

La solución: borrar el \r.

   tr -d '\r' < windows.txt > unix.txt       con tr (a un archivo NUEVO)
   sed -i 's/\r$//' archivo                  con sed, en el lugar (lección de sed)
   dos2unix archivo                          si está instalado

Y al revés, si tenés que mandar un archivo a Windows: unix2dos.

Demos 5 y 8: los ^M vistos de tres formas, y un script que se rompe por eso.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ cut -f1 /etc/passwd   y sale la línea entera
    Sin -d, cut busca TABs. No encontró ninguno, y una línea sin separador sale
    entera, sin error.
    → cut -d: -f1 /etc/passwd

  ✘ cut -d' ' -f3   en columnas con varios espacios, y salen vacíos
    cut corta en CADA espacio: dos seguidos dejan un campo vacío entre ellos.
    → tr -s ' ' < f | cut -d' ' -f3     (o awk '{print $3}', lección de awk)

  ✘ cut -d: -f6,1   esperando "home:usuario"
    cut siempre devuelve los campos en el orden en que están en la línea.
    → para reordenar columnas, awk.

  ✘ tr 'a-z' 'A-Z' archivo.txt
    tr no acepta archivos: "operando adicional".
    → tr 'a-z' 'A-Z' < archivo.txt

  ✘ tr 'error' 'aviso'   para reemplazar una palabra
    tr cambia caracteres: arma la tabla e→a, r→v, r→i, o→s, r→o, y la palabra se
    convierte en cualquier cosa.
    → para palabras, sed 's/error/aviso/g' (lección de sed)

  ✘ tr -d '0-9-a'   y desaparecen cosas que no esperabas
    Un guion en el medio de la lista arma un rango: '9-a' son todos los caracteres
    entre el 9 y la a.
    → el guion siempre al final:  tr -d '0-9a-'

  ✘ /bin/bash^M: bad interpreter
    El script tiene finales de línea de Windows.
    → tr -d '\r' < s.sh > s2.sh   ·   sed -i 's/\r$//' s.sh   ·   dos2unix s.sh

  ✘ tr '[:lower:]' '[:upper:]'   y la ñ y los acentos no cambian
    tr trabaja con bytes, y esas letras ocupan más de uno.

Machete:

  cut -d: -f1 f           campo 1          cut -d: -f1,6 f      campos 1 y 6
  cut -d, -f2- f          del 2 al final   cut -c1-8 f          caracteres 1 a 8
  cut -d: -f2 --complement f               todo menos el campo 2
  tr 'a-z' 'A-Z' < f      mayúsculas       tr -d '0-9' < f      borrar dígitos
  tr -s ' ' < f           un espacio por racha
  tr ':' '\n' < f         un campo por línea
  tr -cd '0-9\n' < f      dejar solo los dígitos
  tr -d '\r' < f > g      de Windows a Unix
  cat -A f · od -c f · file f       ver los invisibles

Dónde leerlo:

  man cut   →  /-d     /-f     /-c     /--complement     /-s
  man tr    →  /-d     /-s     /-c     y la lista de clases: /\[:alnum:\]
  man ascii →  la tabla de caracteres, con el \r (CR, 13) y el \n (LF, 10)

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    printf '%s\n' "$PASSWD" > usuarios.passwd
    printf '%s\n' "$CODIGOS" > codigos.txt
    printf '%s\n' ana beto carla > nombres.txt
    printf '%s\n' "$ESPACIOS" > espacios.txt
    printf 'linea uno\r\nlinea dos\r\nlinea tres\r\n' > windows.txt
}

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="campos con cut"
DEMO_CMD[1]='cut -d: -f1 usuarios.passwd
cut -d: -f1,7 usuarios.passwd
cut -f1 usuarios.passwd'
DEMO_TXT[1]="-d: corta en los dos puntos; -f1,7 devuelve dos campos unidos con ':'. El último no
tiene -d: busca TABs, no encuentra ninguno, y devuelve cada línea entera sin avisar."

DEMO_TIT[2]="caracteres con cut"
DEMO_CMD[2]='cut -c1-2 codigos.txt
cut -c4- codigos.txt'
DEMO_TXT[2]="-c cuenta posiciones, sin separador: -c1-2 son los dos primeros caracteres, -c4-
desde el cuarto hasta el final. Útil para formatos de ancho fijo."

DEMO_TIT[3]="traducir y borrar con tr"
DEMO_CMD[3]="tr 'a-z' 'A-Z' < nombres.txt
tr -d 'aeiou' < nombres.txt
tr ':' '\n' < usuarios.passwd | head -n 7"
DEMO_TXT[3]="tr reemplaza carácter por carácter: cada minúscula por su mayúscula, o borra las
vocales. El último cambia cada ':' por un salto de línea: los 7 campos de root, uno
por renglón. Fijate que siempre con <: tr no acepta archivos."

DEMO_TIT[4]="la trampa de los espacios repetidos"
DEMO_CMD[4]="cut -d' ' -f3 espacios.txt
tr -s ' ' < espacios.txt
tr -s ' ' < espacios.txt | cut -d' ' -f3"
DEMO_TXT[4]="Con varios espacios seguidos, el campo 3 a veces es un campo vacío (líneas en
blanco en la salida). tr -s deja un solo espacio en cada racha, y ahí cut funciona."

DEMO_TIT[5]="los finales de línea de Windows, de tres formas"
DEMO_CMD[5]="cat -A windows.txt
od -c windows.txt | head -n 2
file windows.txt
tr -d '\\r' < windows.txt | cat -A"
DEMO_TXT[5]="cat -A muestra ^M (el \\r) antes de cada \$ (fin de línea). od -c muestra los bytes
uno por uno: ahí está el \\r antes del \\n. file lo dice con palabras: CRLF. Después de
tr -d '\\r', los ^M desaparecen."

DEMO_TIT[6]="por dentro: cut cuenta separadores, no palabras"
DEMO_CMD[6]="echo 'a  b' | tr ' ' '_'
echo 'a  b' | cut -d' ' -f2 | cat -A
echo 'a  b' | cut -d' ' -f3"
DEMO_TXT[6]="Cambiando los espacios por _ se ven: 'a__b' tiene DOS separadores. Entonces hay tres
campos: 'a', uno vacío entre los dos espacios, y 'b'. El campo 2 es una línea vacía
(cat -A muestra solo el \$) y la b es el campo 3."

DEMO_TIT[7]="por dentro: tr no conoce palabras"
DEMO_CMD[7]="echo gato | tr 'gato' 'perro'
echo 'cabeza' | tr 'abc' 'xyz'
echo abcabc | tr 'abc' 'x'"
DEMO_TXT[7]="'tr gato perro' no cambió la palabra: armó la tabla g→p, a→e, t→r, o→r, y gato quedó
'perr'. En cabeza, cada a, b y c cambió por su par. Con la segunda lista más corta,
tr repite su último carácter: todo pasó a x."

DEMO_TIT[8]="por dentro: el ^M que rompe un script"
DEMO_CMD[8]="printf '#!/bin/bash\\r\\necho hola\\r\\n' > script.sh
chmod +x script.sh
cat -A script.sh
./script.sh
tr -d '\\r' < script.sh > arreglado.sh
chmod +x arreglado.sh
./arreglado.sh"
DEMO_TXT[8]="El sistema lee la primera línea para saber con qué programa correr el script, y
encuentra '/bin/bash' con un \\r pegado: ese programa no existe. Por eso el error dice
'/bin/bash^M: bad interpreter'. Sin los \\r, el mismo script funciona."

DEMO_TIT[9]="tr -c: quedarse solo con lo que querés"
DEMO_CMD[9]="echo 'Tel: (011) 4555-1234' | tr -cd '0-9\\n'
echo 'Tel: (011) 4555-1234' | tr -cs '0-9' '\\n'"
DEMO_TXT[9]="-c invierte la lista: 'todo lo que NO sea dígito o salto de línea' se borra, y
quedan los números pegados. En el segundo, todo lo que no es dígito se cambia por un
salto de línea y -s aprieta las rachas: cada número en su renglón."

DEMO_TIT[10]="tr y los acentos"
DEMO_CMD[10]="echo 'Pérez ñandú' | tr 'a-z' 'A-Z'
echo 'Pérez ñandú' | tr '[:lower:]' '[:upper:]'"
DEMO_TXT[10]="La é, la ñ y la ú quedaron en minúscula, aun con las clases. En UTF-8 esas letras
ocupan 2 bytes, y tr trabaja byte por byte: no las reconoce como una letra."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=respuesta
PASO_TXT[1]="¿Qué shell (campo 7) tiene el usuario beto en usuarios.passwd?"
PASO_RESP[1]='/bin/zsh'
PASO_AYUDA[1]="cut con separador ':' y el campo 7. Para quedarte solo con beto: grep '^beto:'
antes."
PASO_AYUDA2[1]="Son dos estaciones: grep '^beto:' deja pasar solo la línea de beto (el ^ y el :
evitan que se cuele otro usuario que contenga 'beto'), y cut la corta en cada ':' y
te da el pedazo número 7. La forma:  grep '^beto:' usuarios.passwd | cut -d_ -f_"
PASO_SOL[1]="grep '^beto:' usuarios.passwd | cut -d: -f7"
PASO_OK[1]="/bin/zsh. cut cortó la línea de beto en cada ':' y te dio el pedazo 7.
/etc/passwd tiene siempre 7 campos: usuario, x, UID, GID, descripción, home y shell.
Si hubieras usado cut -d: -f7 sin el grep, te daba la shell de TODOS los usuarios, y
tendrías que adivinar cuál era la de beto."

PASO_TXT[2]="Guardá en homes.txt el usuario y el directorio home (campos 1 y 6) de
usuarios.passwd, separados por ':' como en el original (ej.: ana:/home/ana)."
PASO_AYUDA[2]="Una lista de campos separados por coma en -f. cut los une con el mismo separador."
PASO_AYUDA2[2]="cut corta cada línea en sus 7 pedazos y te devuelve los que pongas en -f, en el
orden del archivo, pegados con el mismo separador que usaste para cortar. Para los
pedazos 1 y 6, la lista es '1,6'."
PASO_SOL[2]='cut -d: -f1,6 usuarios.passwd > homes.txt'
PASO_OK[2]="Usuario y home de cada uno, pegados con ':' como en el original.
cut une los campos con el mismo separador que usó para cortar. Si quisieras otro:
--output-delimiter=' '
Y si pedías -f6,1 te daba exactamente lo mismo: cut nunca reordena, siempre respeta el
orden de la línea. Para dar vuelta columnas hace falta awk."
verificar_2() { check_contenido "homes.txt tiene usuario:home" homes.txt $'root:/root\nana:/home/ana\nbeto:/home/beto\nwww-data:/var/www\n'; }

PASO_TIPO[3]=respuesta
PASO_TXT[3]="Si corrés  cut -f1 usuarios.passwd  (sin -d), ¿corta algo? (si o no)"
PASO_RESP[3]='no'
PASO_AYUDA[3]="Probalo y compará con el archivo original. ¿Cuál es el separador por defecto de
cut?"
PASO_AYUDA2[3]="Sin -d, cut usa como separador el TAB. En usuarios.passwd no hay ningún TAB:
cada línea es, para cut, un solo pedazo sin cortar. Y cuando una línea no tiene el
separador, cut la devuelve entera (salvo que le pongas -s)."
PASO_SOL[3]='[ "$(cut -f1 usuarios.passwd)" = "$(cat usuarios.passwd)" ] && echo no || echo si'
PASO_OK[3]="No: salió el archivo tal cual. Sin -d, cut busca TABs, y en una línea sin
separador no hay nada que cortar.
Lo peligroso es que no da error: parece que funcionó. En un script, te quedás con la
línea entera creyendo que es el campo 1.
Con -s, las líneas sin separador se descartan en vez de salir enteras: así al menos
notás que algo está mal (no sale nada)."

PASO_TXT[4]="Guardá en prefijos.txt los primeros 8 caracteres de cada línea de codigos.txt."
PASO_AYUDA[4]="cut por caracteres, con un rango."
PASO_AYUDA2[4]="Con -c, cut no busca separadores: cuenta posiciones desde 1. Un rango se escribe
inicio-fin, así que los primeros 8 son del 1 al 8. Funciona con cualquier línea, tenga
el formato que tenga."
PASO_SOL[4]='cut -c1-8 codigos.txt > prefijos.txt'
PASO_OK[4]="AB-1234-, CD-5678- y EF-9012-: los caracteres 1 a 8 de cada línea.
-c-8 también funciona: sin el inicio, el rango arranca desde el principio. Y -c4-, sin
el final, va hasta el final de la línea.
Sirve para formatos de ancho fijo. Por ejemplo, de una fecha 2026-11-26, cut -c1-4 es
el año."
verificar_4() { check_contenido "prefijos.txt tiene los primeros 8 caracteres" prefijos.txt $'AB-1234-\nCD-5678-\nEF-9012-\n'; }

PASO_TXT[5]="Guardá en mayus.txt los nombres de nombres.txt en MAYÚSCULAS."
PASO_AYUDA[5]="tr con dos listas (o dos clases). Ojo: tr no acepta un nombre de archivo, solo
lee de stdin."
PASO_AYUDA2[5]="tr arma una tabla: el primer carácter de la lista 1 por el primero de la lista
2, y así. [:lower:] son las minúsculas y [:upper:] las mayúsculas, en el mismo orden:
a→A, b→B… El archivo entra por la manguera 0 con <, y el resultado sale por la 1,
que mandás a mayus.txt con >."
PASO_SOL[5]="tr '[:lower:]' '[:upper:]' < nombres.txt > mayus.txt"
PASO_OK[5]="ANA, BETO y CARLA. tr tradujo cada minúscula por su mayúscula, letra por letra.
tr … < archivo > otro: entra por un lado y sale por el otro, como ./mayus en la
lección de tee.
Si le pasabas el archivo como argumento (tr a-z A-Z nombres.txt), tr se quejaba con
'operando adicional': solo lee de stdin."
verificar_5() { check_contenido "mayus.txt tiene los nombres en mayúsculas" mayus.txt $'ANA\nBETO\nCARLA\n'; }

PASO_TXT[6]="Guardá en letras.txt los códigos de codigos.txt SIN dígitos ni guiones (solo las
letras)."
PASO_AYUDA[6]="tr -d con un conjunto que tenga los dígitos y el guion. Poné el guion al final
para que no se interprete como un rango."
PASO_AYUDA2[6]="Con -d, tr recibe una sola lista y borra cada carácter que esté en ella. Los
dígitos son el rango 0-9. El guion también tiene que estar en la lista, pero un guion
entre dos caracteres arma un rango: por eso va al final, donde no tiene nada a la
derecha y se lee como un guion común."
PASO_SOL[6]="tr -d '0-9-' < codigos.txt > letras.txt"
PASO_OK[6]="ABXY, CDZW y EFQR: tr borró cada dígito y cada guion.
Fijate que el salto de línea no estaba en la lista: por eso sigue habiendo una línea
por código. Si lo agregabas (tr -d '0-9\\n-'), te quedaba todo pegado en una sola
línea.
Con el guion en el medio, como '0-9-A', tr leía el rango '9-A' y borraba más cosas
de las que querías."
verificar_6() { check_contenido "letras.txt tiene solo las letras" letras.txt $'ABXY\nCDZW\nEFQR\n'; }

PASO_TXT[7]="espacios.txt tiene columnas separadas por una cantidad VARIABLE de espacios.
Guardá en ciudades.txt solo la tercera columna."
PASO_AYUDA[7]="Mirá el demo 4: primero aplastá los espacios repetidos con tr -s, y recién
después cortá."
PASO_AYUDA2[7]="cut corta en CADA espacio: en '1   ana' hay tres espacios, así que entre el 1 y
ana hay dos campos vacíos, y el 'campo 3' no es la ciudad (demo 6). Si antes cada
racha de espacios queda en uno solo (tr -s ' '), cada columna queda separada por un
único espacio, y ahí el campo 3 sí es la ciudad."
PASO_SOL[7]="tr -s ' ' < espacios.txt | cut -d' ' -f3 > ciudades.txt"
PASO_OK[7]="cordoba, rosario y mendoza. tr -s ' ' dejó un solo espacio entre columna y columna,
y recién ahí cut -d' ' -f3 dio la tercera.
Sin el tr, cut te daba campos vacíos en algunas líneas (las que tenían varios espacios
seguidos), sin ningún error.
En la lección de awk vas a ver que  awk '{print \$3}'  ya trata solos los espacios
variables: para columnas así, awk es la herramienta natural."
verificar_7() { check_contenido "ciudades.txt tiene la tercera columna" ciudades.txt $'cordoba\nrosario\nmendoza\n'; }

PASO_TXT[8]="windows.txt viene de Windows (cada línea termina en \\r\\n). Guardá en unix.txt el
mismo texto con finales de línea de Unix."
PASO_AYUDA[8]="Hay que borrar el carácter \\r. tr -d lo entiende escrito así, entre comillas."
PASO_AYUDA2[8]="Cada línea de windows.txt termina con dos caracteres invisibles: \\r y después
\\n. Unix usa solo el \\n. Si borrás todos los \\r, queda cada línea con su \\n y nada
más. tr entiende la secuencia '\\r' (barra y r, entre comillas simples) como ese
carácter."
PASO_SOL[8]="tr -d '\\r' < windows.txt > unix.txt"
PASO_OK[8]="tr -d '\\r' borró el retorno de carro de cada línea, y quedaron los finales de Unix.
Comprobalo con cat -A unix.txt: ya no hay ^M antes del \$. Y file unix.txt ya no dice
CRLF.
Es exactamente lo que arregla el 'bad interpreter: /bin/bash^M' de un script hecho
en Windows (demo 8). dos2unix hace lo mismo, si está instalado."
verificar_8() {
    check_contenido "unix.txt tiene el texto con finales de Unix" unix.txt $'linea uno\nlinea dos\nlinea tres\n'
}

PASO_TXT[9]="Guardá en sin-pass.txt el contenido de usuarios.passwd SIN el campo 2 (la x)."
PASO_AYUDA[9]="Dos caminos: pedir los campos 1 y del 3 en adelante (-f1,3-), o pedir el 2 y
agregar la opción que invierte la selección."
PASO_AYUDA2[9]="cut te deja elegir los campos que querés, pero también 'todos menos estos': con
--complement, la lista de -f pasa a ser la de los que se SACAN. Así no tenés que
saber cuántos campos hay después del que querés sacar."
PASO_SOL[9]='cut -d: -f2 --complement usuarios.passwd > sin-pass.txt'
PASO_OK[9]="Cada línea con 6 campos: el de la x desapareció y los demás quedaron unidos con ':'.
--complement invirtió la selección: -f2 pasó a ser 'todos menos el 2'.
-f1,3- da lo mismo ('el 1 y del 3 al final'). --complement es más cómodo cuando la
columna está en el medio y no sabés cuántas hay después."
verificar_9() { check_contenido "sin-pass.txt no tiene el campo 2" sin-pass.txt "$(sed 's/^\([^:]*\):[^:]*:/\1:/' <<< "$PASSWD")"$'\n'; }

PASO_TIPO[10]=respuesta
PASO_TXT[10]="¿Qué imprime  echo hoooola | tr -s o ?"
PASO_RESP[10]='hola'
PASO_AYUDA[10]="Probalo. -s aprieta las rachas del carácter indicado."
PASO_AYUDA2[10]="Con -s, tr mira el texto de izquierda a derecha y, cuando un carácter de la lista
aparece varias veces SEGUIDAS, deja una sola copia. 'hoooola' tiene una racha de
cuatro o: queda una."
PASO_SOL[10]='echo hoooola | tr -s o'
PASO_OK[10]="hola: la racha de cuatro o quedó en una.
-s solo aprieta rachas SEGUIDAS: 'hoola ola' daría 'hola ola', porque la segunda o está
sola.
Sirve para limpiar espacios, guiones o líneas vacías repetidas (tr -s '\\n'). Y es la
pieza que hizo funcionar a cut en el paso 7."

cierre() {
    cat <<'EOF'
  1. ¿Por qué  cut -f1 usuarios.passwd  devuelve la línea entera, sin error?
  2. ¿Por qué cut falla con columnas separadas por espacios variables? ¿Cómo lo arreglás?
  3. tr no acepta un nombre de archivo: ¿cómo le pasás uno? ¿Por qué  tr gato perro  no
     cambia la palabra?
  4. ¿Qué es el ^M que muestra cat -A en un archivo de Windows, y por qué hace que un
     script dé "bad interpreter"?
EOF
}
