# Lección del Aula · binarios y codificación (desbloquea el átomo "binarios")
LECCION_ID=binarios
LECCION_TITULO="Binarios y codificación: file, base64, strings, xxd"
LECCION_ATOMO=binarios
LECCION_MINUTOS=30
LECCION_COMANDOS="file base64 strings xxd od tr"

_PNG_B64="iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg=="
MENSAJE='la reunión se pasó a las 15 hs'
SECRETO='Nos vemos en el Puerto 8080'

teoria() {
    cat <<'EOF'
Para Linux un archivo es una secuencia de bytes: la extensión (.png, .txt) es solo parte
del nombre y no garantiza nada. Para saber qué hay adentro se miran los bytes.

  file ARCHIVO          identifica el tipo por el CONTENIDO (los "números mágicos" del
                        principio), no por el nombre.   -i: el tipo MIME
  Números mágicos:  PNG 89 50 4e 47 ("\x89PNG") · gzip 1f 8b · ELF 7f 45 4c 46 ("\x7fELF")
                    PDF 25 50 44 46 ("%PDF") · zip 50 4b ("PK")

  xxd ARCHIVO           volcado hexadecimal: posición, bytes en hex y su texto
    -l N  solo N bytes     -s N  desde el byte N     -p  hex "plano", sin adornos
    -r    al revés: de hex a binario
  od -A x -t x1z ARCHIVO   la alternativa POSIX a xxd

  strings ARCHIVO       extrae las secuencias de texto imprimible de un binario
    -n N  largo mínimo (por defecto 4)      útil para ver rutas, URLs, claves, versiones

base64 NO es cifrado: es una CODIFICACIÓN reversible para pasar bytes como texto (mails,
JSON, cabeceras HTTP, tokens). Cualquiera la deshace.
  base64 ARCHIVO        codifica          base64 -d ARCHIVO   decodifica
  ⚠ echo agrega un salto de línea al final, que también se codifica. Para el texto exacto:
    printf 'texto' | base64

ROT13 tampoco es seguro: corre cada letra 13 lugares, y aplicarlo dos veces devuelve el
original.   tr 'A-Za-z' 'N-ZA-Mn-za-m'

En ciberseguridad esto es el día a día: un adjunto "factura.pdf" que en realidad es un
ejecutable, una clave escondida en un binario, un token en base64 que alguien creyó cifrado.

Dónde leerlo:  man file · man xxd → /-p,  /-l    man strings → /-n    man base64 → /-d
EOF
}

preparar() {
    mkdir -p muestras
    base64 -d <<< "$_PNG_B64" > muestras/vacaciones.txt          # el PNG de verdad
    printf 'esto no es una imagen\n' > muestras/logo.png
    echo "datos comprimidos" | gzip -n > muestras/informe.pdf
    printf '%%PDF-1.4\n%% documento\n' > muestras/foto.jpg
    printf '%s' "$MENSAJE" | base64 > mensaje.b64
    { head -c 200 /dev/zero; printf 'CLAVE=dragon42'; head -c 100 /dev/zero
      printf 'version 1.0.3'; head -c 50 /dev/zero; } > firmware.bin
    echo hola | gzip -n > paquete.gz
    tr 'A-Za-z' 'N-ZA-Mn-za-m' <<< "$SECRETO" > secreto.rot13
}

DEMO_TIT[1]="file mira adentro, no el nombre"
DEMO_CMD[1]='file muestras/*'
DEMO_TXT[1]="Cuatro nombres, cuatro mentiras. file lee los primeros bytes y los compara con su catálogo de números mágicos."

DEMO_TIT[2]="los bytes en hexadecimal"
DEMO_CMD[2]='xxd -l 16 muestras/vacaciones.txt
xxd -l 16 paquete.gz
xxd -p -l 4 paquete.gz'
DEMO_TXT[2]="89 50 4e 47 = \\x89PNG. 1f 8b = gzip. Con -p sale solo el hex, ideal para comparar o guardar."

DEMO_TIT[3]="base64 ida y vuelta, y la trampa de echo"
DEMO_CMD[3]="printf 'hola' | base64
echo 'hola' | base64
echo aG9sYQ== | base64 -d; echo"
DEMO_TXT[3]="Con echo, el salto de línea final también se codifica y el resultado cambia (aG9sYQo=)."

DEMO_TIT[4]="texto escondido en un binario"
DEMO_CMD[4]='cat firmware.bin | head -c 80 | xxd | head -n 3
strings firmware.bin'
DEMO_TXT[4]="Con cat no ves nada útil (son bytes nulos). strings saca solo las secuencias legibles."

DEMO_TIT[5]="ROT13 es su propia inversa"
DEMO_CMD[5]="echo 'Hola Mundo' | tr 'A-Za-z' 'N-ZA-Mn-za-m'
echo 'Hola Mundo' | tr 'A-Za-z' 'N-ZA-Mn-za-m' | tr 'A-Za-z' 'N-ZA-Mn-za-m'"
DEMO_TXT[5]="Aplicado dos veces vuelve al original. Ofuscar no es cifrar."

PASO_TIPO[1]=respuesta
PASO_TXT[1]="En muestras/ hay cuatro archivos cuyos nombres mienten. ¿Cuál es DE VERDAD una imagen PNG?
(respondé con el nombre del archivo)"
PASO_RESP[1]='vacaciones.txt|muestras/vacaciones.txt'
PASO_AYUDA[1]="Hay un comando que identifica el tipo por el contenido. Acepta varios archivos a la vez."
PASO_SOL[1]="file muestras/* | grep 'PNG image' | cut -d: -f1"
PASO_OK[1]="Se llama .txt pero empieza con \\x89PNG. El sistema de archivos no sabe ni le importa la extensión."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="¿Qué es en realidad muestras/informe.pdf? Respondé con una palabra: gzip, texto, png, pdf o elf."
PASO_RESP[2]='gzip|gz'
PASO_AYUDA[2]="file sobre ese archivo, o mirá sus primeros bytes con xxd -l 4 y compará con la tabla de la teoría."
PASO_SOL[2]="file -b muestras/informe.pdf | grep -qi gzip && echo gzip"
PASO_OK[2]="Empieza con 1f 8b: un gzip disfrazado de PDF. Así llegan muchos adjuntos maliciosos."

PASO_TXT[3]="mensaje.b64 está codificado en base64. Guardá el texto original en mensaje.txt"
PASO_AYUDA[3]="base64 tiene una opción para decodificar."
PASO_SOL[3]='base64 -d mensaje.b64 > mensaje.txt'
PASO_OK[3]="base64 -d no pidió ninguna clave: cualquiera puede leerlo. Nunca guardes contraseñas 'protegidas' con base64."
verificar_3() { check_contenido "mensaje.txt tiene el texto original" mensaje.txt "$MENSAJE"; }

PASO_TXT[4]="Codificá en base64 el texto  admin:secreto  EXACTO (sin salto de línea al final) y guardá el
resultado en credencial.b64"
PASO_AYUDA[4]="echo agrega un salto de línea que también se codificaría (demo 3). printf no lo agrega si no
se lo pedís."
PASO_SOL[4]="printf 'admin:secreto' | base64 > credencial.b64"
PASO_OK[4]="YWRtaW46c2VjcmV0bw== es exactamente lo que viaja en una cabecera HTTP 'Authorization: Basic'. Por eso sin HTTPS es como mandarla en texto plano."
verificar_4() {
    [ -f credencial.b64 ] || { fail "existe credencial.b64" "un archivo" "no existe"; return; }
    local enc; enc=$(tr -d ' \r\n' < credencial.b64)
    if [ "$enc" = "YWRtaW46c2VjcmV0bw==" ]; then pass "credencial.b64 codifica admin:secreto exacto"
    elif [ "$enc" = "YWRtaW46c2VjcmV0bwo=" ]; then fail "credencial.b64 codifica admin:secreto exacto" "el texto sin salto de línea" "se codificó también un salto de línea"
    else fail "credencial.b64 codifica admin:secreto exacto" "base64 de admin:secreto" "otra cosa"; fi
}

PASO_TIPO[5]=respuesta
PASO_TXT[5]="firmware.bin es un binario. ¿Qué número de versión dice adentro?"
PASO_RESP[5]='1.0.3|version 1.0.3'
PASO_AYUDA[5]="cat no te va a servir. Hay un comando que extrae solo el texto legible de un binario."
PASO_SOL[5]="strings firmware.bin | grep version | cut -d' ' -f2"
PASO_OK[5]="strings es lo primero que se corre sobre un ejecutable sospechoso: URLs, IPs, rutas y mensajes salen a la luz."

PASO_TXT[6]="Dentro de firmware.bin también hay un texto CLAVE=… Escribí en clave.txt SOLO el valor (lo
que va después del =)."
PASO_AYUDA[6]="strings, después grep para quedarte con la línea de CLAVE= y cut -d= -f2 para el valor."
PASO_SOL[6]="strings firmware.bin | grep 'CLAVE=' | cut -d= -f2 > clave.txt"
PASO_OK[6]="Tres herramientas encadenadas otra vez: strings saca texto, grep filtra y cut recorta."
verificar_6() { check_numero "clave.txt tiene solo el valor de la clave" clave.txt dragon42; }

PASO_TIPO[7]=uso
PASO_TXT[7]="Mirá los primeros 16 bytes de paquete.gz en hexadecimal (con xxd o con od)."
PASO_USO[7]='(xxd|od|hexdump).*paquete\.gz'
PASO_AYUDA[7]="xxd con la opción que limita cuántos bytes mostrar."
PASO_SOL[7]='xxd -l 16 paquete.gz'
PASO_OK[7]="1f 8b al principio: la firma de gzip. Con esa tabla de números mágicos en la cabeza, leés cualquier archivo."

PASO_TXT[8]="Escribí en firma.txt los primeros 4 bytes de paquete.gz en hexadecimal, en minúsculas y sin
espacios (8 caracteres, como 0a1b2c3d)."
PASO_AYUDA[8]="xxd tiene un modo 'plano' que imprime solo el hex, sin posición ni texto, y otro para
limitar la cantidad de bytes."
PASO_SOL[8]='xxd -p -l 4 paquete.gz > firma.txt'
PASO_OK[8]="1f8b0800: firma de gzip (1f 8b), método deflate (08) y banderas (00)."
verificar_8() { check_numero "firma.txt tiene los 4 primeros bytes en hex" firma.txt 1f8b0800; }

PASO_TXT[9]="secreto.rot13 está 'cifrado' con ROT13 (cada letra corrida 13 lugares). Guardá el texto
descifrado en secreto.txt"
PASO_AYUDA[9]="tr con dos conjuntos: A-Za-z se traduce a N-ZA-Mn-za-m (la teoría lo tiene). Respetá
mayúsculas y minúsculas."
PASO_SOL[9]="tr 'A-Za-z' 'N-ZA-Mn-za-m' < secreto.rot13 > secreto.txt"
PASO_OK[9]="El mismo tr cifra y descifra. Los números quedaron igual: ROT13 solo toca letras."
verificar_9() { check_contenido "secreto.txt tiene el texto descifrado" secreto.txt "$SECRETO"$'\n'; }

PASO_TIPO[10]=respuesta
PASO_TXT[10]="Para cerrar: ¿base64 sirve para proteger una contraseña? (si o no)"
PASO_RESP[10]='no'
PASO_AYUDA[10]="Pensá en el paso 3: ¿te pidió alguna clave para leerlo?"
PASO_SOL[10]='echo no   # base64 es una codificación: se revierte sin ninguna clave'
PASO_OK[10]="Codificar (base64), ofuscar (ROT13) y cifrar (AES, con una clave) son tres cosas distintas."

cierre() {
    cat <<'EOF'
  1. ¿Por qué no podés confiar en la extensión de un archivo? ¿Cómo sabés qué es?
  2. ¿Qué diferencia hay entre codificar (base64) y cifrar?
  3. ¿Por qué  echo texto | base64  y  printf texto | base64  dan resultados distintos?
  4. Te llega un binario sospechoso. ¿Qué tres comandos de esta lección le corrés primero y qué buscás con cada uno?
EOF
}
