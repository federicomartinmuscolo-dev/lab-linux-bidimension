# Lección del Aula · awk (desbloquea el átomo "awk-campos")
LECCION_ID=awk-campos
LECCION_TITULO="awk: campos, filtros y cuentas"
LECCION_ATOMO=awk-campos
LECCION_MINUTOS=35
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

teoria() {
    cat <<'EOF'
awk es un mini-lenguaje para texto en columnas. Lee línea por línea, la parte en CAMPOS
y, para cada línea, ejecuta:   CONDICIÓN { ACCIÓN }

  awk '{print $1}' archivo           sin condición: todas las líneas
  awk '$3 > 100' archivo             sin acción: imprime la línea entera
  awk -F, '{print $2, $4}' x.csv     -F cambia el separador (por defecto: espacios,
                                     y varios seguidos cuentan como uno)

Variables que ya vienen:
  $0  la línea entera     $1 $2 …  los campos     $NF  el último campo
  NF  cuántos campos tiene la línea   NR  el número de línea (NR > 1 saltea la cabecera)

Bloques especiales:
  BEGIN { … }   antes de leer nada          END { … }   después de la última línea
  awk -F, 'NR > 1 { s += $4 } END { print s }' gastos.csv      → suma la columna 4

Las variables nacen valiendo 0 (o ""), así que  s += $4  no necesita inicializar.
Arrays asociativos: acumular por clave
  awk -F, 'NR > 1 { t[$2] += $4 } END { for (k in t) print k, t[k] }' gastos.csv
printf para dar formato:  printf "%.2f\n", s / n      %d entero · %s texto · %-10s alineado

Pasar valores desde el shell:  awk -v limite=500 '$4 > limite' archivo

⚠ Texto contra número: si un campo dice "N/A", awk puede compararlo como TEXTO
  ("N/A" > "12000" es verdadero, porque "N" va después de "1"). Forzá número con $4+0,
  o filtrá antes:  $4 != "N/A" .  Lo mismo con la cabecera: "monto" > 12000 también da verdadero.

Dónde leerlo:  man awk → /-F,  /NR,  /END,  /printf
EOF
}

preparar() { printf '%s\n' "$GASTOS" > gastos.csv; }

DEMO_TIT[1]="campos"
DEMO_CMD[1]=$(cat <<'EOF'
echo "uno   dos tres" | awk '{print $2}'
awk -F, '{print $3}' gastos.csv | head -n 3
awk -F, '{print NF, $NF}' gastos.csv | head -n 3
EOF
)
DEMO_TXT[1]="Sin -F, los espacios repetidos cuentan como uno (a diferencia de cut). \$NF es el último campo."

DEMO_TIT[2]="condiciones"
DEMO_CMD[2]=$(cat <<'EOF'
awk -F, 'NR == 1' gastos.csv
awk -F, 'NR > 1 && $2 == "comida"' gastos.csv
EOF
)
DEMO_TXT[2]="Una condición sola imprime las líneas que la cumplen. && y || combinan condiciones."

DEMO_TIT[3]="sumar con END"
DEMO_CMD[3]=$(cat <<'EOF'
awk -F, 'NR > 1 { s += $4 } END { print "total:", s }' gastos.csv
EOF
)
DEMO_TXT[3]="El bloque del medio corre en cada línea; END, una vez al final, con la suma lista."

DEMO_TIT[4]="la trampa de texto contra número"
DEMO_CMD[4]=$(cat <<'EOF'
awk -F, '$4 > 12000 { print $3, $4 }' gastos.csv
awk -F, 'NR > 1 && $4+0 > 12000 { print $3, $4 }' gastos.csv
EOF
)
DEMO_TXT[4]="El primero coló la cabecera y la línea N/A: las comparó como texto. Con NR > 1 y \$4+0 queda bien."

DEMO_TIT[5]="arrays y printf"
DEMO_CMD[5]=$(cat <<'EOF'
awk -F, 'NR > 1 { c[$2] += $4 } END { for (k in c) print k, c[k] }' gastos.csv
awk 'BEGIN { printf "%.2f\n", 10 / 3 }'
EOF
)
DEMO_TXT[5]="c[\$2] crea una 'cajita' por categoría y va sumando. for (k in c) recorre en orden no garantizado (pasalo por sort)."

PASO_TIPO[1]=uso
PASO_TXT[1]="Mostrá con awk solo la columna descripcion (la 3) de gastos.csv."
PASO_USO[1]='awk .*\$3'
PASO_AYUDA[1]="El separador es la coma: -F, . La acción es imprimir el campo 3."
PASO_SOL[1]="awk -F, '{print \$3}' gastos.csv"
PASO_OK[1]="Fijate que también salió la palabra 'descripcion' de la cabecera: eso se arregla con NR."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="¿Cuántos campos tiene cada línea de gastos.csv?"
PASO_RESP[2]='4|cuatro'
PASO_AYUDA[2]="Hay una variable de awk que dice cuántos campos tiene la línea actual."
PASO_SOL[2]="awk -F, '{print NF}' gastos.csv | head -n 1"
PASO_OK[2]="NF = número de campos; \$NF = el valor del último."

PASO_TIPO[3]=respuesta
PASO_TXT[3]="¿Qué descripción tiene la línea 5 del archivo (contando la cabecera como línea 1)?"
PASO_RESP[3]='internet'
PASO_AYUDA[3]="Una condición con la variable del número de línea, y la acción de imprimir el campo 3."
PASO_SOL[3]="awk -F, 'NR == 5 {print \$3}' gastos.csv"
PASO_OK[3]="NR == 5 es el 'dame la línea 5' de awk. Combinado: NR >= 2 && NR <= 4."

PASO_TXT[4]="Escribí en total.txt solo la suma de todos los montos (los N/A no suman)."
PASO_AYUDA[4]="Acumulá \$4 en una variable para cada línea que no sea la cabecera, y en END imprimila."
PASO_SOL[4]="awk -F, 'NR > 1 { s += \$4 } END { print s }' gastos.csv > total.txt"
PASO_OK[4]="'N/A' sumado como número vale 0, así que la suma da bien. El promedio no va a tener tanta suerte."
verificar_4() { check_numero "total.txt tiene la suma" total.txt 95000; }

PASO_TXT[5]="Guardá en caros.txt los gastos de MÁS de 12000 pesos, cada uno como 'descripcion monto'
(separados por un espacio), en el orden del archivo."
PASO_AYUDA[5]="Condición: no es la cabecera y el monto, como NÚMERO, es mayor a 12000 (demo 4). Acción:
print \$3, \$4 (la coma pone un espacio)."
PASO_SOL[5]="awk -F, 'NR > 1 && \$4+0 > 12000 { print \$3, \$4 }' gastos.csv > caros.txt"
PASO_OK[5]="taxi y cine valen justo 12000: 'más de' los deja afuera. Y N/A y la cabecera no se colaron."
verificar_5() { check_contenido "caros.txt tiene los gastos de más de 12000" caros.txt $'supermercado 25000\ninternet 18000\nrestaurante 15000\n'; }

PASO_TXT[6]="Guardá en por-categoria.txt el total de cada categoría, una por línea: 'categoria total'."
PASO_AYUDA[6]="Un array indexado por la categoría (\$2) que acumula \$4, y en END un for (k in t) que
imprime k y t[k]."
PASO_SOL[6]="awk -F, 'NR > 1 { t[\$2] += \$4 } END { for (k in t) print k, t[k] }' gastos.csv > por-categoria.txt"
PASO_OK[6]="Esto es un GROUP BY de SQL en una línea. Si querés el orden, agregá | sort."
verificar_6() { check_conjunto "por-categoria.txt tiene el total de cada categoría" por-categoria.txt $'comida 48000\ntransporte 17000\nservicios 18000\nocio 12000'; }

PASO_TXT[7]="Escribí en promedio.txt solo el monto PROMEDIO, con 2 decimales (ej.: 1234.50). Los N/A no
cuentan: ni suman ni cuentan como gasto."
PASO_AYUDA[7]="Además de sumar, contá cuántos gastos válidos hay (n++), saltando la cabecera y los N/A.
En END: printf \"%.2f\\n\", s / n."
PASO_SOL[7]="awk -F, 'NR > 1 && \$4 != \"N/A\" { s += \$4; n++ } END { printf \"%.2f\\n\", s / n }' gastos.csv > promedio.txt"
PASO_OK[7]="Si contabas la línea N/A, dividías por 8 y daba 11875.00. Un dato faltante no es un cero."
verificar_7() { check_numero "promedio.txt tiene el promedio con 2 decimales" promedio.txt 13571.43; }

PASO_TIPO[8]=respuesta
PASO_TXT[8]="¿Cuál es la descripción del gasto más caro?"
PASO_RESP[8]='supermercado'
PASO_AYUDA[8]="Podés ordenar (sort -t, -k4,4nr) y mirar el primero, o recorrer con awk guardando el
máximo:  \$4+0 > max { max = \$4+0; d = \$3 }  y en END imprimir d."
PASO_SOL[8]="awk -F, 'NR > 1 && \$4+0 > max { max = \$4+0; d = \$3 } END { print d }' gastos.csv"
PASO_OK[8]="El patrón 'guardar el máximo' sirve para encontrar el proceso que más memoria usa, el archivo más grande…"

PASO_TXT[9]="Usando -v para pasar el umbral desde la línea de comando (umbral=10000), guardá en
sobre-umbral.txt las DESCRIPCIONES de los gastos mayores a ese umbral, una por línea."
PASO_AYUDA[9]="awk -v umbral=10000 y adentro usás umbral como cualquier variable (sin \$)."
PASO_SOL[9]="awk -F, -v umbral=10000 'NR > 1 && \$4+0 > umbral { print \$3 }' gastos.csv > sobre-umbral.txt"
PASO_OK[9]="-v es la forma limpia de meter variables del shell en awk:  awk -v u=\"\$LIMITE\" …"
verificar_9() {
    check_conjunto "sobre-umbral.txt tiene las descripciones de más de 10000" sobre-umbral.txt $'supermercado\ninternet\ntaxi\nrestaurante\ncine'
    if usado 'awk .*-v'; then pass "usaste -v"; else fail "usaste -v" "un awk con -v umbral=…" "no lo veo en tu historial"; fi
}

cierre() {
    cat <<'EOF'
  1. ¿Qué significan $1, $NF, NF y NR?
  2. ¿Por qué  '$4 > 12000'  dejó pasar la cabecera y el N/A? ¿Cómo se arregla?
  3. ¿Para qué sirve el bloque END? ¿Y un array como t[$2]?
  4. ¿Por qué el promedio da distinto si contás la línea N/A?
EOF
}
