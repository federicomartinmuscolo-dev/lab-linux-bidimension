# Lección del Aula · sort y uniq (desbloquea el átomo "sort-uniq")
LECCION_ID=sort-uniq
LECCION_TITULO="sort y uniq: ordenar, contar y rankear"
LECCION_ATOMO=sort-uniq
LECCION_MINUTOS=30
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

teoria() {
    cat <<'EOF'
sort ordena líneas. uniq colapsa líneas repetidas. Juntos, con cut, head y tail, arman
la herramienta de análisis más usada en la terminal: el "ranking".

sort:
  sort archivo          orden de TEXTO: compara carácter por carácter → "100" va antes que "9"
  -n                    numérico (9 < 100)       -h  tamaños legibles (2K < 1G)
  -r                    invierte                 -u  sin repetidos
  -t,                   separador de campos (acá, coma)
  -k5,5n                ordenar por la columna 5, SOLO la 5, como número
                        (-k5 sin ",5" toma desde la 5 hasta el final de la línea)
  -o archivo            guarda en archivo (puede ser el mismo que lee)

uniq:  ⚠ solo compara líneas VECINAS. Si las repetidas no están juntas, no las ve.
       Por eso casi siempre va después de sort.
  uniq -c               cuenta cuántas veces se repite cada una
  uniq -d               solo las que se repiten      -u  solo las que NO se repiten

head y tail:
  head -n 3             las primeras 3 líneas
  tail -n +2            desde la línea 2 hasta el final (saltear la cabecera de un CSV)

El ranking clásico (de memoria, lo vas a usar toda tu vida):
  cut -d, -f2 ventas.csv | tail -n +2 | sort | uniq -c | sort -rn | head -n 3
  └ columna ┘             └ sin cabecera┘ └ junta ┘ └cuenta┘ └ mayor primero ┘ └ top 3 ┘

Dónde leerlo:  man sort → /-k,  /-t,  /-n    man uniq → /-c,  /-d    man tail → /+NUM
EOF
}

preparar() {
    printf '%s\n' "$VENTAS" > ventas.csv
    printf '%s\n' 9 100 25 3 1000 42 > numeros.txt
    printf '%s\n' ana@x.com beto@x.com ana@x.com ana@x.com carla@x.com beto@x.com dani@x.com > suscriptos.txt
}

DEMO_TIT[1]="texto contra número"
DEMO_CMD[1]='sort numeros.txt | tr "\n" " "; echo
sort -n numeros.txt | tr "\n" " "; echo
sort -rn numeros.txt | tr "\n" " "; echo'
DEMO_TXT[1]="Como texto, '1000' va antes que '25' porque '1' < '2'. Con -n se comparan como números."

DEMO_TIT[2]="uniq solo ve vecinos"
DEMO_CMD[2]='uniq suscriptos.txt
sort suscriptos.txt | uniq
sort -u suscriptos.txt'
DEMO_TXT[2]="Sin sort, ana y beto aparecen dos veces porque sus repeticiones no estaban juntas."

DEMO_TIT[3]="contar y quedarse con los repetidos"
DEMO_CMD[3]='sort suscriptos.txt | uniq -c
sort suscriptos.txt | uniq -d'
DEMO_TXT[3]="-c antepone la cantidad; -d muestra cada repetida una sola vez."

DEMO_TIT[4]="ordenar por una columna (y la cabecera)"
DEMO_CMD[4]='sort -t, -k5,5n ventas.csv | head -n 3
tail -n +2 ventas.csv | sort -t, -k5,5n | head -n 3'
DEMO_TXT[4]="La cabecera 'monto' no es un número: para -n vale 0 y queda primera. Con tail -n +2 la sacás antes."

DEMO_TIT[5]="el ranking completo"
DEMO_CMD[5]='cut -d, -f3 ventas.csv | tail -n +2 | sort | uniq -c | sort -rn'
DEMO_TXT[5]="Productos más vendidos (en cantidad de ventas). Leelo de izquierda a derecha: cada pieza hace una sola cosa."

PASO_TIPO[1]=respuesta
PASO_TXT[1]="Si ordenás numeros.txt con sort SIN opciones, ¿qué número queda primero?"
PASO_RESP[1]='100'
PASO_AYUDA[1]="Probalo: sort numeros.txt. Pensá en cómo se comparan las palabras en un diccionario."
PASO_SOL[1]='sort numeros.txt | head -n 1'
PASO_OK[1]="Orden de diccionario: '100' empieza con '1', así que gana a '25', '3' y '9'."

PASO_TXT[2]="Guardá en ordenados.txt los números de numeros.txt de MAYOR a MENOR."
PASO_AYUDA[2]="Dos opciones de sort: numérico e invertido. Se pueden juntar en un solo guion."
PASO_SOL[2]='sort -rn numeros.txt > ordenados.txt'
PASO_OK[2]="-rn es de las combinaciones que más vas a tipear."
verificar_2() { check_contenido "ordenados.txt va de mayor a menor" ordenados.txt $'1000\n100\n42\n25\n9\n3\n'; }

PASO_TIPO[3]=respuesta
PASO_TXT[3]="¿Cuántas ventas tiene ventas.csv SIN contar la cabecera?"
PASO_RESP[3]='10'
PASO_AYUDA[3]="tail -n +2 empieza desde la segunda línea. Contá con wc -l."
PASO_SOL[3]='tail -n +2 ventas.csv | wc -l'
PASO_OK[3]="tail -n +2 es el 'saltear cabecera' universal. head -n -1 sería 'todo menos la última'."

PASO_TXT[4]="Guardá en por-monto.csv las ventas SIN la cabecera, ordenadas por monto (columna 5) de MENOR
a MAYOR."
PASO_AYUDA[4]="Primero sacá la cabecera, después sort con separador coma (-t,) y la clave de la columna 5
como número (-k5,5n)."
PASO_SOL[4]='tail -n +2 ventas.csv | sort -t, -k5,5n > por-monto.csv'
PASO_OK[4]="-k5,5n: empezar Y terminar en la 5. Con montos al final de la línea no cambia, pero en el medio sí."
verificar_4() {
    [ -f por-monto.csv ] || { fail "existe por-monto.csv" "un archivo" "no existe"; return; }
    check_conjunto "tiene las 10 ventas y no la cabecera" por-monto.csv "$(tail -n +2 <<< "$VENTAS")"
    local m; m=$(cut -d, -f5 por-monto.csv | tr '\n' ' ')
    check_eq "los montos van de menor a mayor" "$(cut -d, -f5 por-monto.csv | sort -n | tr '\n' ' ')" "$m"
}

PASO_TXT[5]="Guardá en productos.txt los productos DISTINTOS de ventas.csv (columna 3), uno por línea,
sin repetir y sin la palabra de la cabecera."
PASO_AYUDA[5]="cut -d, -f3 saca la columna; tail -n +2 la cabecera; sort -u ordena y saca repetidos."
PASO_SOL[5]='cut -d, -f3 ventas.csv | tail -n +2 | sort -u > productos.txt'
PASO_OK[5]="sort -u es lo mismo que sort | uniq (sin contar)."
verificar_5() {
    check_conjunto "productos.txt tiene los 4 productos" productos.txt $'teclado\nmouse\nmonitor\ncable'
    check_eq "sin repetir" 4 "$(grep -c . productos.txt 2>/dev/null)"
}

PASO_TIPO[6]=respuesta
PASO_TXT[6]="¿Cuántas líneas devuelve  uniq suscriptos.txt  (sin sort)?"
PASO_RESP[6]='6'
PASO_AYUDA[6]="Corrélo y contá, o pasalo por wc -l. Después compará con sort suscriptos.txt | uniq."
PASO_SOL[6]='uniq suscriptos.txt | wc -l'
PASO_OK[6]="6 en vez de 4: uniq solo junta repeticiones vecinas. Sin sort antes, miente."

PASO_TXT[7]="Guardá en repetidos.txt las direcciones de suscriptos.txt que aparecen MÁS DE UNA VEZ
(cada una, una sola vez)."
PASO_AYUDA[7]="sort para juntarlas y una opción de uniq que deja solo las repetidas."
PASO_SOL[7]='sort suscriptos.txt | uniq -d > repetidos.txt'
PASO_OK[7]="uniq -d: los duplicados. uniq -u: los que aparecen una sola vez."
verificar_7() {
    check_conjunto "repetidos.txt tiene las direcciones repetidas" repetidos.txt $'ana@x.com\nbeto@x.com'
    check_eq "cada una una sola vez" 2 "$(grep -c . repetidos.txt 2>/dev/null)"
}

PASO_TXT[8]="Guardá en top.txt los 3 vendedores con MÁS ventas (cantidad de líneas), de mayor a menor,
cada línea con la cantidad y el nombre (por ejemplo: 4 ana)."
PASO_AYUDA[8]="Es el ranking de la teoría con la columna del vendedor (2): cut, saltear cabecera, sort,
uniq -c, sort -rn y head -n 3."
PASO_SOL[8]='cut -d, -f2 ventas.csv | tail -n +2 | sort | uniq -c | sort -rn | head -n 3 > top.txt'
PASO_OK[8]="Seis comandos chicos, una respuesta. Este patrón sirve para IPs de un log, usuarios, errores…"
verificar_8() {
    [ -f top.txt ] || { fail "existe top.txt" "un archivo" "no existe"; return; }
    check_eq "top.txt tiene el top 3 con cantidad y nombre" "4 ana|3 beto|2 carla" "$(sed -e 's/^[[:space:]]*//' -e 's/[[:space:]][[:space:]]*/ /g' top.txt | paste -sd'|')"
}

PASO_TIPO[9]=respuesta
PASO_TXT[9]="¿Qué vendedor hizo la venta de MAYOR monto?"
PASO_RESP[9]='ana'
PASO_AYUDA[9]="Ordená las ventas (sin cabecera) por la columna 5 numérica e invertida, quedate con la
primera línea y mirá el vendedor (o cortalo con cut)."
PASO_SOL[9]='tail -n +2 ventas.csv | sort -t, -k5,5nr | head -n 1 | cut -d, -f2'
PASO_OK[9]="Fijate que la r puede ir pegada a la clave: -k5,5nr invierte solo esa columna."

cierre() {
    cat <<'EOF'
  1. ¿Por qué  sort numeros.txt  pone 100 antes que 9? ¿Qué opción lo arregla?
  2. ¿Por qué uniq casi siempre va después de sort?
  3. ¿Qué diferencia hay entre  -k5  y  -k5,5 ?
  4. Escribí de memoria el ranking: las 5 IPs que más aparecen en la columna 1 de un log.
EOF
}
