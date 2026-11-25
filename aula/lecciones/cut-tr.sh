# Lección del Aula · cut y tr (desbloquea el átomo "cut-tr")
LECCION_ID=cut-tr
LECCION_TITULO="cut y tr: cortar columnas y transformar caracteres"
LECCION_ATOMO=cut-tr
LECCION_MINUTOS=30
LECCION_COMANDOS="cut tr cat"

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

teoria() {
    cat <<'EOF'
cut corta un pedazo de cada línea. tr cambia o borra caracteres. Son chiquitos, rápidos
y aparecen en todos lados entre pipes.

cut:
  cut -d: -f1 archivo       campo 1, usando ':' como separador
  cut -d: -f1,6             campos 1 y 6 (salen unidos con el mismo separador)
  cut -d, -f2-              del campo 2 hasta el final
  cut -c1-8                 caracteres 1 a 8            cut -c4-   del 4 al final
  --complement              todo MENOS lo que pediste
  ⚠ El separador por defecto es el TAB. Sin -d, en un archivo con ':' la línea sale entera.
  ⚠ Cada separador cuenta: dos espacios seguidos = un campo vacío en el medio.

tr  (lee SOLO de la entrada estándar: tr … < archivo, o con un pipe)
  tr 'a-z' 'A-Z'            traduce: cada letra de la primera lista por la de la segunda
  tr '[:lower:]' '[:upper:]'    lo mismo con clases (más portable)
  tr -d '0-9'               borra esos caracteres
  tr -s ' '                 "aprieta": una racha de espacios queda en uno solo
  tr -d '\r'                borra los \r de los archivos de Windows
  Clases: [:lower:] [:upper:] [:digit:] [:space:] [:alpha:] [:alnum:] [:punct:]
  ⚠ tr trabaja con bytes: las letras con acento y la ñ no se convierten bien.

El combo para columnas separadas por espacios variables:
  tr -s ' ' < archivo | cut -d' ' -f3

Windows termina las líneas con \r\n; Linux con \n. Ese \r invisible rompe scripts
("bad interpreter: /bin/bash^M"). Lo ves con  cat -A  (aparece como ^M) o con  file.

Dónde leerlo:  man cut → /-d,  /-f,  /-c,  /--complement     man tr → /-d,  /-s
EOF
}

preparar() {
    printf '%s\n' "$PASSWD" > usuarios.passwd
    printf '%s\n' "$CODIGOS" > codigos.txt
    printf '%s\n' ana beto carla > nombres.txt
    printf '%s\n' "$ESPACIOS" > espacios.txt
    printf 'linea uno\r\nlinea dos\r\nlinea tres\r\n' > windows.txt
}

DEMO_TIT[1]="campos con cut"
DEMO_CMD[1]='cut -d: -f1 usuarios.passwd
cut -d: -f1,7 usuarios.passwd
cut -f1 usuarios.passwd'
DEMO_TXT[1]="El último no tiene -d: busca TABs, no encuentra ninguno y devuelve la línea entera."

DEMO_TIT[2]="caracteres con cut"
DEMO_CMD[2]='cut -c1-2 codigos.txt
cut -c4- codigos.txt'
DEMO_TXT[2]="-c cuenta posiciones. Útil para formatos de ancho fijo."

DEMO_TIT[3]="traducir y borrar con tr"
DEMO_CMD[3]="tr 'a-z' 'A-Z' < nombres.txt
tr -d 'aeiou' < nombres.txt"
DEMO_TXT[3]="tr reemplaza carácter por carácter, nunca palabras enteras."

DEMO_TIT[4]="la trampa de los espacios repetidos"
DEMO_CMD[4]="cut -d' ' -f3 espacios.txt
tr -s ' ' < espacios.txt
tr -s ' ' < espacios.txt | cut -d' ' -f3"
DEMO_TXT[4]="Con varios espacios seguidos, el campo 3 a veces es un campo vacío. tr -s deja un solo espacio y ahí cut funciona."

DEMO_TIT[5]="los finales de línea de Windows"
DEMO_CMD[5]="cat -A windows.txt
file windows.txt
tr -d '\\r' < windows.txt | cat -A"
DEMO_TXT[5]="cat -A muestra ^M (el \\r) antes de cada \$ (fin de línea). Después de tr -d, desaparece."

PASO_TIPO[1]=respuesta
PASO_TXT[1]="¿Qué shell (campo 7) tiene el usuario beto en usuarios.passwd?"
PASO_RESP[1]='/bin/zsh'
PASO_AYUDA[1]="cut con separador ':' y el campo 7. Para quedarte solo con beto: grep '^beto:' antes."
PASO_SOL[1]="grep '^beto:' usuarios.passwd | cut -d: -f7"
PASO_OK[1]="/etc/passwd tiene 7 campos: usuario, x, UID, GID, descripción, home y shell."

PASO_TXT[2]="Guardá en homes.txt el usuario y el directorio home (campos 1 y 6) de usuarios.passwd,
separados por ':' como en el original (ej.: ana:/home/ana)."
PASO_AYUDA[2]="Una lista de campos separados por coma en -f. cut los une con el mismo separador."
PASO_SOL[2]='cut -d: -f1,6 usuarios.passwd > homes.txt'
PASO_OK[2]="Si quisieras otro separador en la salida: --output-delimiter=' '"
verificar_2() { check_contenido "homes.txt tiene usuario:home" homes.txt $'root:/root\nana:/home/ana\nbeto:/home/beto\nwww-data:/var/www\n'; }

PASO_TIPO[3]=respuesta
PASO_TXT[3]="Si corrés  cut -f1 usuarios.passwd  (sin -d), ¿corta algo? (si o no)"
PASO_RESP[3]='no'
PASO_AYUDA[3]="Probalo y compará con el archivo original. ¿Cuál es el separador por defecto de cut?"
PASO_SOL[3]='[ "$(cut -f1 usuarios.passwd)" = "$(cat usuarios.passwd)" ] && echo no || echo si'
PASO_OK[3]="Sin -d, cut busca TABs. Línea sin separador = línea entera (salvo con -s, que las descarta)."

PASO_TXT[4]="Guardá en prefijos.txt los primeros 8 caracteres de cada línea de codigos.txt."
PASO_AYUDA[4]="cut por caracteres, con un rango."
PASO_SOL[4]='cut -c1-8 codigos.txt > prefijos.txt'
PASO_OK[4]="-c1-8. Con -c-8 también funciona (desde el principio hasta el 8)."
verificar_4() { check_contenido "prefijos.txt tiene los primeros 8 caracteres" prefijos.txt $'AB-1234-\nCD-5678-\nEF-9012-\n'; }

PASO_TXT[5]="Guardá en mayus.txt los nombres de nombres.txt en MAYÚSCULAS."
PASO_AYUDA[5]="tr con dos listas (o dos clases). Ojo: tr no acepta un nombre de archivo, solo lee de stdin."
PASO_SOL[5]="tr '[:lower:]' '[:upper:]' < nombres.txt > mayus.txt"
PASO_OK[5]="tr ... < archivo > otro: entra por un lado y sale por el otro, como ./mayus en la lección de tee."
verificar_5() { check_contenido "mayus.txt tiene los nombres en mayúsculas" mayus.txt $'ANA\nBETO\nCARLA\n'; }

PASO_TXT[6]="Guardá en letras.txt los códigos de codigos.txt SIN dígitos ni guiones (solo las letras)."
PASO_AYUDA[6]="tr -d con un conjunto que tenga los dígitos y el guion. Poné el guion al final para que no
se interprete como un rango."
PASO_SOL[6]="tr -d '0-9-' < codigos.txt > letras.txt"
PASO_OK[6]="Fijate que el salto de línea no estaba en el conjunto: por eso sigue habiendo una línea por código."
verificar_6() { check_contenido "letras.txt tiene solo las letras" letras.txt $'ABXY\nCDZW\nEFQR\n'; }

PASO_TXT[7]="espacios.txt tiene columnas separadas por una cantidad VARIABLE de espacios. Guardá en
ciudades.txt solo la tercera columna."
PASO_AYUDA[7]="Mirá el demo 4: primero aplastá los espacios repetidos con tr -s, y recién después cortá."
PASO_SOL[7]="tr -s ' ' < espacios.txt | cut -d' ' -f3 > ciudades.txt"
PASO_OK[7]="En la lección de awk vas a ver que  awk '{print \$3}'  ya trata los espacios variables solo."
verificar_7() { check_contenido "ciudades.txt tiene la tercera columna" ciudades.txt $'cordoba\nrosario\nmendoza\n'; }

PASO_TXT[8]="windows.txt viene de Windows (cada línea termina en \\r\\n). Guardá en unix.txt el mismo
texto con finales de línea de Unix."
PASO_AYUDA[8]="Hay que borrar el carácter \\r. tr -d lo entiende escrito así, entre comillas."
PASO_SOL[8]="tr -d '\\r' < windows.txt > unix.txt"
PASO_OK[8]="Comprobalo con cat -A unix.txt: ya no hay ^M. (dos2unix hace lo mismo, si está instalado.)"
verificar_8() {
    check_contenido "unix.txt tiene el texto con finales de Unix" unix.txt $'linea uno\nlinea dos\nlinea tres\n'
}

PASO_TXT[9]="Guardá en sin-pass.txt el contenido de usuarios.passwd SIN el campo 2 (la x)."
PASO_AYUDA[9]="Dos caminos: pedir los campos 1 y del 3 en adelante (-f1,3-), o pedir el 2 y agregar la
opción que invierte la selección."
PASO_SOL[9]='cut -d: -f2 --complement usuarios.passwd > sin-pass.txt'
PASO_OK[9]="--complement es cómodo cuando querés sacar una columna del medio."
verificar_9() { check_contenido "sin-pass.txt no tiene el campo 2" sin-pass.txt "$(sed 's/^\([^:]*\):[^:]*:/\1:/' <<< "$PASSWD")"$'\n'; }

PASO_TIPO[10]=respuesta
PASO_TXT[10]="¿Qué imprime  echo hoooola | tr -s o ?"
PASO_RESP[10]='hola'
PASO_AYUDA[10]="Probalo. -s aprieta las rachas del carácter indicado."
PASO_SOL[10]='echo hoooola | tr -s o'
PASO_OK[10]="tr -s sirve para limpiar espacios, guiones o saltos de línea repetidos."

cierre() {
    cat <<'EOF'
  1. ¿Por qué  cut -f1 usuarios.passwd  devuelve la línea entera?
  2. ¿Por qué cut falla con columnas separadas por espacios variables y cómo lo arreglás?
  3. tr no acepta un nombre de archivo: ¿cómo le pasás uno?
  4. ¿Qué es el ^M que muestra cat -A en un archivo de Windows y por qué rompe un script?
EOF
}
