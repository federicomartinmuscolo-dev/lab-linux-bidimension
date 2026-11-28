# Lección del Aula · awk (desbloquea el átomo "awk-campos")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
LECCION_ID=awk-campos
LECCION_VERSION=2
LECCION_TITULO="awk: campos, filtros y cuentas"
LECCION_ATOMO=awk-campos
LECCION_MINUTOS=55
LECCION_COMANDOS="awk sort"

GASTOS='fecha,categoria,descripcion,monto
2026-11-01,comida,supermercado,25000
2026-11-02,transporte,sube,5000
2026-11-03,comida,verduleria,8000
2026-11-04,servicios,internet,18000
2026-11-05,transporte,taxi,12000
2026-11-06,servicios,luz,N/A
2026-11-07,comida,restaurante,15000
2026-11-08,ocio,cine,12000'

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: un programa chiquito que corre una vez por línea"
teoria_1() {
    cat <<'EOF'
awk es distinto de todo lo que viste hasta ahora: no es un comando con opciones, es un
LENGUAJE de programación chiquito, hecho para texto en columnas. Lo que escribís entre
las comillas es un programa.

Ese programa siempre tiene la misma forma:

      CONDICIÓN { ACCIÓN }

y awk lo corre con un ciclo fijo, parecido al de sed (lección de sed):

      BEGIN { … }          ← una vez, ANTES de leer nada
          │
          ▼
   ┌─► lee la línea siguiente
   │     · la guarda entera en $0
   │     · la corta en campos: $1, $2, $3 …  y anota cuántos son en NF
   │     · suma 1 a NR (el número de línea)
   │     · para cada CONDICIÓN { ACCIÓN }: si la condición se cumple, corre la acción
   └──── (y vuelve, hasta que no haya más líneas)
          │
          ▼
      END { … }            ← una vez, DESPUÉS de la última línea

Con ese ciclo en la cabeza, las tres formas básicas se explican solas:

   awk '{ print $1 }' f        sin condición: la acción corre en TODAS las líneas
   awk '$4 > 100' f            sin acción: imprime la línea entera si se cumple
   awk 'END { print NR }' f    solo al final: NR quedó en el número de la última
                               línea, o sea, cuántas líneas hay (como wc -l)

Las variables "viven" a lo largo de todo el ciclo. Eso es lo que permite sumar:

   awk -F, 'NR > 1 { s += $4 } END { print s }' gastos.csv
           └─ en cada línea menos la 1, agregá el monto a s ─┘ └ al final, mostrala ┘

   s no hace falta crearla: en awk toda variable nace valiendo 0 (o texto vacío).

⚠ El programa va SIEMPRE entre comillas SIMPLES. Adentro hay $1, $4, $NF, y si van
  entre comillas dobles, BASH los reemplaza antes de que awk los vea. $1 de bash es
  otra cosa (el primer argumento del script), casi siempre vacío:

      awk "{print $1}" f    →  bash lo convierte en  awk "{print }" f
                               y awk imprime las líneas ENTERAS, sin ningún error

  Las mismas comillas de find, grep y sed, por la misma razón (demo 8).
EOF
}

TEORIA_TIT[2]="Campos: cómo corta awk cada línea"
teoria_2() {
    cat <<'EOF'
Antes de correr tu programa, awk corta cada línea en campos. El separador decide cómo:

Por defecto (sin -F): los ESPACIOS, pero con una regla inteligente

   una racha de espacios o tabs cuenta como UN separador, y los espacios del
   principio y del final no cuentan.

   "  1   ana     cordoba"     $1 = 1   $2 = ana   $3 = cordoba    NF = 3

   Es justo lo que cut NO hace (lección de cut y tr): daba campos vacíos con varios
   espacios seguidos. Para columnas alineadas con espacios (ls -l, ps, df), awk es la
   herramienta natural:   ls -l | awk '{ print $5, $9 }'   tamaño y nombre

Con -F: el separador que vos digas

   awk -F, '…'        coma (CSV)          awk -F: '…'     dos puntos (/etc/passwd)
   awk -F'\t' '…'     tabulación
   Con un separador de un carácter, cada aparición corta: dos comas seguidas sí dejan
   un campo vacío en el medio (como cut).

Las variables de los campos:

   $0         la línea entera
   $1 $2 …    cada campo                 $NF        el ÚLTIMO campo
   NF         CUÁNTOS campos tiene       $(NF-1)    el anteúltimo
   NR         el número de línea (cuenta desde 1, la cabecera es la 1)

   Ojo con la diferencia:  NF es un número (4) · $NF es el CONTENIDO del campo 4.

print y cómo se juntan los campos:

   print $3, $4      con coma: los separa con un espacio (el "separador de salida",
                     OFS, que podés cambiar:  awk -F, -v OFS=';' '{print $1, $2}')
   print $3 $4       sin coma: los PEGA (supermercado25000)
   print $3 " $" $4  texto entre comillas dobles para agregar lo que quieras

Y algo que cut no puede: REORDENAR columnas.

   awk -F: '{ print $6, $1 }' /etc/passwd       home primero, después el usuario
   (cut -f6,1 te los devuelve siempre en el orden del archivo)

Demos 1 y 9: los campos y el reordenamiento.
EOF
}

TEORIA_TIT[3]="Condiciones y acciones: qué líneas y qué hacer con ellas"
teoria_3() {
    cat <<'EOF'
CONDICIONES (deciden en qué líneas corre la acción)

   comparar         $4 > 12000     $2 == "comida"     $2 != "ocio"     NR == 5
                    (== es comparar; un solo = es asignar: cuidado)
   por regex        $0 ~ /ERROR/   (o solo /ERROR/: como grep)
                    $2 ~ /^tra/    el campo 2 empieza con "tra"
                    $3 !~ /x/      el campo 3 NO tiene x
   combinar         &&  (y)        ||  (o)        !  (no)
                    NR > 1 && $2 == "comida"
   rangos           NR >= 2 && NR <= 4             de la línea 2 a la 4

   La condición más usada con CSV:  NR > 1  ("todas menos la cabecera").

ACCIONES (lo que va entre llaves; varias, separadas con ;)

   print $1, $3               imprimir
   s += $4                    acumular (s = s + $4)
   n++                        contar (n = n + 1)
   max = $4                   guardar un valor
   if ($4 > max) max = $4     también hay if, como en cualquier lenguaje

printf: imprimir con FORMATO (sin salto de línea automático: va el \n)

   printf "%.2f\n", 10/3         →  3.33        %.2f = número con 2 decimales
   printf "%d\n", 42             →  42          %d   = entero
   printf "%-12s %8d\n", $3, $4  →  columnas alineadas: texto a la izquierda en 12
                                    lugares, número a la derecha en 8

Pasar valores desde el shell: -v

   awk -v umbral=10000 '$4 > umbral' f
   Adentro del programa, umbral es una variable de awk (SIN $: $umbral sería "el campo
   número umbral"). Con una variable del shell:  awk -v u="$LIMITE" …
   ¿Por qué no meter $LIMITE adentro del programa? Porque el programa va entre
   comillas simples, y ahí bash no reemplaza nada. -v es el puente limpio.

Demos 2, 3 y 6: condiciones, sumar con END y el ciclo completo.
EOF
}

TEORIA_TIT[4]="Texto contra número: cómo decide awk (y la trampa del N/A)"
teoria_4() {
    cat <<'EOF'
Esta es la trampa principal de awk, y del desafío. Mirá:

   $ awk -F, '$4 > 12000 { print $3, $4 }' gastos.csv
   descripcion monto          ← ¿la cabecera?
   supermercado 25000
   internet 18000
   luz N/A                    ← ¿N/A es mayor que 12000?
   restaurante 15000

¿Por qué se colaron dos líneas que no son montos? Porque awk tiene DOS formas de
comparar, y elige una según cómo se vean los dos valores:

   · si los dos "parecen números" → compara como NÚMEROS       9 < 10
   · si alguno NO parece número   → compara como TEXTO, carácter por carácter,
                                    como sort sin -n (lección de sort)

   "N/A" no parece un número, así que awk compara "N/A" con "12000" como texto: el
   primer carácter de cada uno, 'N' contra '1'. En la tabla de caracteres las letras
   van después de los dígitos: 'N' > '1', y la comparación da VERDADERO.
   Lo mismo con la cabecera: "monto" > "12000" porque 'm' > '1'.

   $ echo "N/A 12000" | awk '{ print ($1 > $2) }'      →  1   (verdadero, como texto)
   $ echo "9 10"      | awk '{ print ($1 > $2) }'      →  0   (falso, como números)
   $ awk 'BEGIN { print ("9" > "10") }'                →  1   ("9" y "10" escritos
                                                               entre comillas en el
                                                               programa son TEXTO)

Las tres soluciones, de la más rápida a la más correcta:

   1. saltear la cabecera:     NR > 1 && …
   2. forzar número:           $4+0 > 12000
      Sumarle 0 obliga a awk a convertirlo en número. Lo que no es número vale 0:
      "N/A"+0 es 0, y 0 > 12000 es falso. ✔ para filtrar.
   3. excluir lo que no es dato:   $4 != "N/A"   o   $4 ~ /^[0-9]+$/

La segunda trampa: un dato FALTANTE no es un CERO.

   Para SUMAR, que N/A valga 0 no molesta: sumar 0 no cambia nada.
   Para el PROMEDIO, sí: si contás la línea N/A como un gasto más, dividís por 8 en
   vez de 7 y el promedio da más bajo de lo real (11875 en vez de 13571.43).

      awk -F, 'NR > 1 && $4 != "N/A" { s += $4; n++ } END { printf "%.2f\n", s/n }'

   Regla para cualquier cuenta: primero decidí qué hacés con los datos que faltan,
   y recién después sumá, contá o promediá.

Demos 4 y 7: la trampa con este archivo y la regla de comparación, por dentro.
EOF
}

TEORIA_TIT[5]="Arrays: agrupar, contar y resumir en una línea"
teoria_5() {
    cat <<'EOF'
Un array de awk es una fila de cajitas con nombre. El nombre (la "clave") puede ser
cualquier texto:

   t["comida"] += 25000       crea la cajita "comida" (nace en 0) y le suma 25000

Con una clave que sale de cada línea, awk agrupa solo:

   awk -F, 'NR > 1 { t[$2] += $4 } END { for (k in t) print k, t[k] }' gastos.csv

   línea                              qué pasa
   …,comida,supermercado,25000        t["comida"]     = 25000
   …,transporte,sube,5000             t["transporte"] = 5000
   …,comida,verduleria,8000           t["comida"]     = 33000
   …                                  …
   END: for (k in t)                  recorre las cajitas: k es cada clave

   Es el GROUP BY de SQL ("total por categoría") en una línea.

Las variantes que más vas a usar:

   c[$2]++                       CONTAR cuántas líneas hay de cada clave
   t[$2] += $4                   SUMAR por clave
   if ($4 > m[$2]) m[$2] = $4    el MÁXIMO de cada clave

   El ranking de la lección de sort, hecho con awk:
   awk '{ c[$1]++ } END { for (k in c) print c[k], k }' acceso.log | sort -rn | head
   (cuenta cuántas veces aparece cada IP; sort -rn y head hacen el top)

⚠ for (k in t) recorre las claves en un orden NO garantizado (depende de cómo awk las
  guarda por dentro). Si te importa el orden, pasá la salida por sort.

Encontrar el máximo, sin array (el patrón "guardar el mejor hasta ahora"):

   awk -F, 'NR > 1 && $4+0 > max { max = $4+0; d = $3 } END { print d, max }' f

   En cada línea: si este monto supera al mejor que vi, lo guardo (y su descripción).
   Al final, el que quedó guardado es el máximo. Sirve para el archivo más grande, el
   proceso que más memoria usa, el usuario con más accesos…

Demos 5 y 10: arrays con printf, y el ranking con awk.
EOF
}

TEORIA_TIT[6]="Errores típicos, machete y dónde leerlo"
teoria_6() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ awk -F, '$4 > 12000'   y se cuelan la cabecera y el N/A
    Compara como texto lo que no parece número: 'N' y 'm' van después de '1'.
    → NR > 1 && $4+0 > 12000

  ✘ el promedio da más bajo de lo esperado
    Contaste los datos faltantes (N/A) como si fueran 0.
    → NR > 1 && $4 != "N/A" { s += $4; n++ }

  ✘ awk "{print $1}" f   y salen las líneas enteras
    Con comillas dobles, bash reemplazó $1 (vacío) antes de que awk lo viera.
    → comillas simples:  awk '{print $1}' f

  ✘ awk '{print $1}' datos.csv   y sale la línea entera
    Sin -F, awk corta por espacios, y en un CSV no hay.
    → awk -F, '{print $1}' datos.csv

  ✘ awk '$2 = "comida"'   y todas las líneas pasan a ser "comida"
    Un solo = es ASIGNAR. Para comparar, ==.

  ✘ awk -v u=10 '$4 > $u'
    $u es "el campo número u" (el campo 10). La variable es u, sin $.

  ✘ print $3 $4   y salen pegados
    Sin coma, print concatena.   → print $3, $4

  ✘ el resultado de for (k in t) sale desordenado
    El orden de un array no está garantizado.   → … | sort

Machete:

  awk '{print $1}' f              campo 1 (espacios)
  awk -F, '{print $2}' f          campo 2 de un CSV
  awk '{print $NF}' f             el último campo       awk '{print NF}' f    cuántos
  awk 'NR == 5' f                 la línea 5            awk 'NR > 1' f     sin cabecera
  awk '$3 > 100' f                filtrar               awk '/ERROR/' f       como grep
  awk '{s += $2} END {print s}' f                       sumar una columna
  awk '{t[$1] += $2} END {for (k in t) print k, t[k]}' f    total por clave
  awk '{c[$1]++} END {for (k in c) print c[k], k}' f        contar por clave
  awk -v x=5 '$2 > x' f           una variable desde el shell
  printf "%.2f\n", s/n            2 decimales           $4+0   forzar número

Dónde leerlo:

  man awk      →  /-F      /-v      /NR      /NF      /printf
               →  /BEGIN   (los bloques BEGIN y END)
  info gawk    →  el manual completo (es un libro entero, muy bueno). Buscá
                  "Comparison Operators": la regla de texto contra número.

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() { printf '%s\n' "$GASTOS" > gastos.csv; }

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="campos"
DEMO_CMD[1]=$(cat <<'EOF'
echo "  uno   dos tres" | awk '{print $2}'
awk -F, '{print $3}' gastos.csv | head -n 3
awk -F, '{print NF, $NF}' gastos.csv | head -n 3
EOF
)
DEMO_TXT[1]="Sin -F, los espacios repetidos (y los del principio) cuentan como un solo
separador: \$2 es 'dos'. Con -F, cada coma corta. NF es cuántos campos hay (4) y \$NF
el contenido del último."

DEMO_TIT[2]="condiciones"
DEMO_CMD[2]=$(cat <<'EOF'
awk -F, 'NR == 1' gastos.csv
awk -F, 'NR > 1 && $2 == "comida"' gastos.csv
awk -F, '$2 ~ /^s/ { print $2, $3 }' gastos.csv
EOF
)
DEMO_TXT[2]="Una condición sola imprime las líneas que la cumplen. && combina dos condiciones. ~
compara un campo con una regex: categorías que empiezan con s."

DEMO_TIT[3]="sumar con END"
DEMO_CMD[3]=$(cat <<'EOF'
awk -F, 'NR > 1 { s += $4 } END { print "total:", s }' gastos.csv
awk -F, 'NR > 1 { s += $4; print $4, "→ acumulado", s }' gastos.csv
EOF
)
DEMO_TXT[3]="El bloque del medio corre en cada línea; END, una vez al final, con la suma lista. El
segundo muestra cómo crece s línea por línea. Fijate que N/A sumó 0."

DEMO_TIT[4]="la trampa de texto contra número"
DEMO_CMD[4]=$(cat <<'EOF'
awk -F, '$4 > 12000 { print $3, $4 }' gastos.csv
awk -F, 'NR > 1 && $4+0 > 12000 { print $3, $4 }' gastos.csv
EOF
)
DEMO_TXT[4]="El primero coló la cabecera y la línea N/A: los comparó con 12000 como TEXTO, y 'm' y
'N' van después de '1'. Con NR > 1 y \$4+0 (forzar número) queda bien."

DEMO_TIT[5]="arrays y printf"
DEMO_CMD[5]=$(cat <<'EOF'
awk -F, 'NR > 1 { c[$2] += $4 } END { for (k in c) print k, c[k] }' gastos.csv
awk -F, 'NR > 1 { c[$2]++ } END { for (k in c) printf "%-12s %d gastos\n", k, c[k] }' gastos.csv
awk 'BEGIN { printf "%.2f\n", 10 / 3 }'
EOF
)
DEMO_TXT[5]="c[\$2] crea una cajita por categoría: en el primero suma, en el segundo cuenta.
printf alinea: %-12s es texto a la izquierda en 12 lugares. for (k in c) recorre en
un orden no garantizado: si importa, | sort."

DEMO_TIT[6]="por dentro: el ciclo de awk"
DEMO_CMD[6]=$(cat <<'EOF'
awk -F, 'BEGIN { print "antes de leer" } NR <= 3 { print NR ": " $3 } END { print "después; líneas:", NR }' gastos.csv
EOF
)
DEMO_TXT[6]="BEGIN corrió una vez antes de leer nada. El bloque del medio, en cada línea donde su
condición se cumplía (las 3 primeras). END, una vez al final: ahí NR quedó en el
número de la última línea, o sea, cuántas hay."

DEMO_TIT[7]="por dentro: cuándo compara como número y cuándo como texto"
DEMO_CMD[7]=$(cat <<'EOF'
echo "N/A 12000" | awk '{ print ($1 > $2) }'
echo "9 10" | awk '{ print ($1 > $2) }'
awk 'BEGIN { print ("9" > "10") }'
echo "N/A" | awk '{ print $1 + 0 }'
EOF
)
DEMO_TXT[7]="1 es verdadero, 0 falso. 'N/A' no parece número: comparado como texto, 'N' > '1'.
'9' y '10' leídos de la entrada parecen números: 9 < 10. Pero escritos entre comillas
en el programa son texto, y como texto '9' > '1'. Sumarle 0 fuerza número: 'N/A'
vale 0."

DEMO_TIT[8]="por dentro: comillas dobles y el \$1 de bash"
DEMO_CMD[8]=$(cat <<'EOF'
echo awk "{print $1}" gastos.csv
awk "{print $1}" gastos.csv | head -n 2
awk -F, '{print $1}' gastos.csv | head -n 2
EOF
)
DEMO_TXT[8]="El echo muestra lo que awk RECIBE: bash reemplazó \$1 por nada (no hay un primer
argumento), y el programa quedó '{print }': imprime las líneas enteras, sin ningún
error. Con comillas simples, el \$1 le llega intacto a awk."

DEMO_TIT[9]="reordenar columnas (lo que cut no puede)"
DEMO_CMD[9]=$(cat <<'EOF'
awk -F, 'NR > 1 { print $4, $3 }' gastos.csv | head -n 3
awk -F, -v OFS=' | ' 'NR > 1 { print $2, $3 }' gastos.csv | head -n 3
awk -F, 'NR > 1 { print $3 $4 }' gastos.csv | head -n 2
EOF
)
DEMO_TXT[9]="awk imprime los campos en el orden que le pidas: monto antes que descripción. OFS
cambia lo que pone la coma del print. Sin coma, los campos salen pegados."

DEMO_TIT[10]="el ranking, hecho con awk"
DEMO_CMD[10]=$(cat <<'EOF'
awk -F, 'NR > 1 { c[$2]++ } END { for (k in c) print c[k], k }' gastos.csv | sort -rn
awk -F, 'NR > 1 && $4+0 > max { max = $4+0; d = $3 } END { print "el más caro:", d, max }' gastos.csv
EOF
)
DEMO_TXT[10]="c[\$2]++ cuenta cuántos gastos hay por categoría (como sort | uniq -c), y sort -rn los
ordena. El segundo es el patrón 'guardar el mejor hasta ahora': al final, max tiene
el monto más alto y d su descripción."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=uso
PASO_TXT[1]="Mostrá con awk solo la columna descripcion (la 3) de gastos.csv."
PASO_USO[1]='awk .*\$3'
PASO_AYUDA[1]="El separador es la coma: -F, . La acción es imprimir el campo 3."
PASO_AYUDA2[1]="awk corta cada línea en campos usando el separador de -F, y los numera \$1, \$2…
Un programa sin condición corre en todas las líneas. La acción print \$3 imprime el
tercer pedazo. El programa, entre comillas simples para que bash no toque el \$3.
La forma:  awk -F_ '{print \$_}' gastos.csv"
PASO_SOL[1]="awk -F, '{print \$3}' gastos.csv"
PASO_OK[1]="La columna 3 de cada línea. awk cortó cada línea en las comas y vos imprimiste el
tercer pedazo.
Fijate que también salió 'descripcion', la palabra de la cabecera: el programa corrió
en TODAS las líneas, la 1 incluida. Eso se arregla con la condición NR > 1.
Si ponías el programa entre comillas dobles, bash se comía el \$3 y salían las líneas
enteras (demo 8)."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="¿Cuántos campos tiene cada línea de gastos.csv?"
PASO_RESP[2]='4|cuatro'
PASO_AYUDA[2]="Hay una variable de awk que dice cuántos campos tiene la línea actual."
PASO_AYUDA2[2]="Cada vez que awk corta una línea, anota en NF cuántos pedazos le quedaron. NF es
un número; \$NF (con \$) sería el contenido del último pedazo. Con print NF ves el
número de cada línea."
PASO_SOL[2]="awk -F, '{print NF}' gastos.csv | head -n 1"
PASO_OK[2]="4: awk cortó cada línea en 4 pedazos.
NF es el número de campos; \$NF es el valor del último (el monto). Y \$(NF-1), el
anteúltimo.
NF sirve para detectar líneas rotas: awk -F, 'NF != 4' gastos.csv te mostraría las
que no tienen 4 campos."

PASO_TIPO[3]=respuesta
PASO_TXT[3]="¿Qué descripción tiene la línea 5 del archivo (contando la cabecera como línea
1)?"
PASO_RESP[3]='internet'
PASO_AYUDA[3]="Una condición con la variable del número de línea, y la acción de imprimir el
campo 3."
PASO_AYUDA2[3]="awk lleva la cuenta de las líneas en NR: vale 1 en la primera, 2 en la segunda…
Una condición NR == 5 se cumple en una sola línea, y ahí corre la acción. Ojo: == es
comparar; con un solo = estarías asignando."
PASO_SOL[3]="awk -F, 'NR == 5 {print \$3}' gastos.csv"
PASO_OK[3]="internet. La condición NR == 5 se cumplió solo en la quinta línea, y ahí corrió el
print.
NR == 5 es el 'dame la línea 5' de awk. Con rangos: NR >= 2 && NR <= 4.
Y NR > 1 es la condición que vas a escribir en casi todo CSV: todas menos la
cabecera."

PASO_TXT[4]="Escribí en total.txt solo la suma de todos los montos (los N/A no suman)."
PASO_AYUDA[4]="Acumulá \$4 en una variable para cada línea que no sea la cabecera, y en END
imprimila."
PASO_AYUDA2[4]="Las variables de awk viven durante todo el ciclo y nacen valiendo 0. En cada línea
(menos la cabecera) le sumás el monto a una variable: s += \$4. Cuando ya no hay más
líneas corre el bloque END, una sola vez: ahí s tiene el total, y lo imprimís."
PASO_SOL[4]="awk -F, 'NR > 1 { s += \$4 } END { print s }' gastos.csv > total.txt"
PASO_OK[4]="95000. El bloque del medio sumó cada monto en s, y END la imprimió una vez al final.
'N/A' sumado como número vale 0, así que la suma da bien de casualidad.
Sin NR > 1 también daba bien ('monto' también vale 0), pero no te acostumbres: el
promedio y los filtros no van a tener tanta suerte."
verificar_4() { check_numero "total.txt tiene la suma" total.txt 95000; }

PASO_TIPO[5]=respuesta
PASO_TXT[5]="El error típico. Corré este filtro, que busca los gastos de más de 12000:
    awk -F, '\$4 > 12000 { print \$3 }' gastos.csv
¿Cuántas líneas imprime? (Gastos de verdad de más de 12000 hay 3.)"
PASO_RESP[5]='5|cinco'
PASO_AYUDA[5]="Corrélo con | wc -l, y después mirá qué líneas son las que sobran."
PASO_AYUDA2[5]="awk compara como número solo si los dos valores parecen números. La cabecera
dice 'monto' y una línea dice 'N/A': no parecen números, así que awk los compara con
12000 como TEXTO, carácter por carácter. ¿Qué va primero en la tabla de caracteres,
'm' y 'N', o '1'?"
PASO_SOL[5]="awk -F, '\$4 > 12000 { print \$3 }' gastos.csv | wc -l"
PASO_OK[5]="5: se colaron 'descripcion' (la cabecera) y 'luz' (la del N/A).
'monto' y 'N/A' no parecen números, así que awk los comparó con 12000 como texto: 'm'
y 'N' van después de '1', y la comparación dio verdadero.
No hubo ningún error: el filtro 'funcionó'. Es la trampa principal del desafío de awk,
y se arregla en el paso que sigue."

PASO_TXT[6]="Guardá en caros.txt los gastos de MÁS de 12000 pesos, cada uno como 'descripcion
monto' (separados por un espacio), en el orden del archivo."
PASO_AYUDA[6]="Condición: no es la cabecera y el monto, como NÚMERO, es mayor a 12000 (demo 4).
Acción: print \$3, \$4 (la coma pone un espacio)."
PASO_AYUDA2[6]="Dos condiciones juntas con &&: NR > 1 deja afuera la cabecera, y \$4+0 > 12000
obliga a awk a convertir el monto en número antes de comparar (lo que no es número,
como N/A, vale 0, y 0 no es mayor que 12000). En print, la coma entre \$3 y \$4 pone
un espacio."
PASO_SOL[6]="awk -F, 'NR > 1 && \$4+0 > 12000 { print \$3, \$4 }' gastos.csv > caros.txt"
PASO_OK[6]="supermercado, internet y restaurante: los 3 de verdad.
NR > 1 sacó la cabecera y \$4+0 convirtió N/A en 0, que no pasa el filtro.
taxi y cine valen justo 12000: 'más de' (>) los deja afuera. Con >= entraban. Leé
siempre la consigna con cuidado: 'más de' y 'al menos' no son lo mismo."
verificar_6() { check_contenido "caros.txt tiene los gastos de más de 12000" caros.txt $'supermercado 25000\ninternet 18000\nrestaurante 15000\n'; }

PASO_TXT[7]="Guardá en por-categoria.txt el total de cada categoría, una por línea: 'categoria
total'."
PASO_AYUDA[7]="Un array indexado por la categoría (\$2) que acumula \$4, y en END un for (k in t)
que imprime k y t[k]."
PASO_AYUDA2[7]="Un array es una fila de cajitas con nombre. t[\$2] += \$4 usa la categoría de la
línea como nombre de la cajita y le suma el monto: si la cajita no existía, nace en 0.
Al final, for (k in t) recorre todas las cajitas; k es cada nombre y t[k] su total."
PASO_SOL[7]="awk -F, 'NR > 1 { t[\$2] += \$4 } END { for (k in t) print k, t[k] }' gastos.csv > por-categoria.txt"
PASO_OK[7]="Una línea por categoría con su total: comida 48000, transporte 17000, servicios
18000 y ocio 12000.
Cada categoría tuvo su cajita, y cada línea le sumó su monto a la cajita de su
categoría. Es un GROUP BY de SQL en una línea.
El orden en que salen no está garantizado: si lo querés ordenado, agregá | sort."
verificar_7() { check_conjunto "por-categoria.txt tiene el total de cada categoría" por-categoria.txt $'comida 48000\ntransporte 17000\nservicios 18000\nocio 12000'; }

PASO_TXT[8]="Escribí en promedio.txt solo el monto PROMEDIO, con 2 decimales (ej.: 1234.50). Los
N/A no cuentan: ni suman ni cuentan como gasto."
PASO_AYUDA[8]="Además de sumar, contá cuántos gastos válidos hay (n++), saltando la cabecera y
los N/A. En END: printf \"%.2f\\n\", s / n."
PASO_AYUDA2[8]="El promedio es la suma dividida por la CANTIDAD de gastos válidos. Si la línea
N/A entra en la cuenta, dividís por un gasto que no existe. Por eso la condición tiene
que dejarla afuera: \$4 != \"N/A\". En cada línea válida, s += \$4 y n++. En END,
printf con %.2f para los dos decimales (printf no agrega el salto de línea: va \\n)."
PASO_SOL[8]="awk -F, 'NR > 1 && \$4 != \"N/A\" { s += \$4; n++ } END { printf \"%.2f\\n\", s / n }' gastos.csv > promedio.txt"
PASO_OK[8]="13571.43: 95000 dividido 7 gastos válidos.
Si contabas la línea N/A, dividías por 8 y daba 11875.00: un promedio más bajo de lo
real, sin ningún error.
Un dato FALTANTE no es un CERO. Para sumar da igual (sumar 0 no cambia nada); para
contar y promediar, no."
verificar_8() { check_numero "promedio.txt tiene el promedio con 2 decimales" promedio.txt 13571.43; }

PASO_TIPO[9]=respuesta
PASO_TXT[9]="¿Cuál es la descripción del gasto más caro?"
PASO_RESP[9]='supermercado'
PASO_AYUDA[9]="Podés ordenar (sort -t, -k4,4nr) y mirar el primero, o recorrer con awk guardando
el máximo:  \$4+0 > max { max = \$4+0; d = \$3 }  y en END imprimir d."
PASO_AYUDA2[9]="El patrón 'guardar el mejor hasta ahora': max nace en 0. En cada línea, si el
monto supera a max, lo guardás en max y guardás su descripción en d. Cuando termina el
archivo, d tiene la descripción del más grande. El +0 evita que la cabecera o el N/A
ganen comparando como texto."
PASO_SOL[9]="awk -F, 'NR > 1 && \$4+0 > max { max = \$4+0; d = \$3 } END { print d }' gastos.csv"
PASO_OK[9]="supermercado, con 25000.
awk fue guardando el mayor que había visto: arrancó en 0, después 25000, y ninguno lo
superó.
El patrón 'guardar el máximo' sirve para encontrar el proceso que más memoria usa, el
archivo más grande, el usuario con más accesos… Sin el +0, la cabecera 'monto' ganaba
como texto."

PASO_TXT[10]="Usando -v para pasar el umbral desde la línea de comando (umbral=10000), guardá en
sobre-umbral.txt las DESCRIPCIONES de los gastos mayores a ese umbral, una por línea."
PASO_AYUDA[10]="awk -v umbral=10000 y adentro usás umbral como cualquier variable (sin \$)."
PASO_AYUDA2[10]="-v umbral=10000 crea una variable de awk ANTES de que empiece el ciclo. Adentro
del programa se usa por su nombre, sin \$: \$umbral sería 'el campo número 10000'. El
resto es el filtro del paso 6, con umbral en lugar del 12000."
PASO_SOL[10]="awk -F, -v umbral=10000 'NR > 1 && \$4+0 > umbral { print \$3 }' gastos.csv > sobre-umbral.txt"
PASO_OK[10]="Cinco descripciones: supermercado, internet, taxi, restaurante y cine.
-v metió el valor 10000 en una variable de awk, y el programa la usó por su nombre.
Es la forma limpia de pasarle variables del shell a awk:  awk -v u=\"\$LIMITE\" …
Meter \$LIMITE adentro del programa no funciona, porque va entre comillas simples y
ahí bash no reemplaza nada."
verificar_10() {
    check_conjunto "sobre-umbral.txt tiene las descripciones de más de 10000" sobre-umbral.txt $'supermercado\ninternet\ntaxi\nrestaurante\ncine'
    if usado 'awk .*-v'; then pass "usaste -v"; else fail "usaste -v" "un awk con -v umbral=…" "no lo veo en tu historial"; fi
}

cierre() {
    cat <<'EOF'
  1. ¿Qué significan $1, $NF, NF y NR? ¿Qué diferencia hay entre NF y $NF?
  2. ¿Por qué  '$4 > 12000'  dejó pasar la cabecera y el N/A? ¿Cómo se arregla?
  3. ¿Para qué sirve el bloque END? ¿Y un array como t[$2]?
  4. ¿Por qué el promedio da distinto si contás la línea N/A?
  5. ¿Por qué el programa de awk va entre comillas simples? ¿Qué pasa con  awk "{print $1}" ?
EOF
}
