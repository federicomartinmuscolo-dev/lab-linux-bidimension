# Lección del Aula · binarios y codificación (desbloquea el átomo "binarios")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
LECCION_ID=binarios
LECCION_VERSION=2
LECCION_TITULO="Binarios y codificación: file, base64, strings, xxd"
LECCION_ATOMO=binarios
LECCION_MINUTOS=50
LECCION_COMANDOS="file base64 strings xxd od tr"

_PNG_B64="iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg=="
MENSAJE='la reunión se pasó a las 15 hs'
SECRETO='Nos vemos en el Puerto 8080'

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: para Linux, todo archivo es una fila de bytes"
teoria_1() {
    cat <<'EOF'
Para Linux no existen "archivos de texto", "imágenes" o "programas". Existe una sola
cosa: una FILA DE BYTES. Lo que la hace texto, imagen o programa es qué bytes tiene y
quién los interpreta.

Un byte son 8 bits: un número del 0 al 255. Para escribirlo cómodo se usa el sistema
HEXADECIMAL (base 16: 0-9 y a-f), donde cada byte son exactamente DOS dígitos:

      decimal     0     10     104    255
      hex         00    0a     68     ff
      bits        00000000  00001010  01101000  11111111

El texto también son bytes: cada carácter tiene su número en una tabla (ASCII, y su
extensión UTF-8). Un archivo que dice "hola" y termina en salto de línea es esto:

      bytes en hex     68   6f   6c   61   0a
      carácter          h    o    l    a   \n  (salto de línea, invisible)

      Las letras con acento y la ñ ocupan 2 bytes en UTF-8: por eso tr se confunde
      con ellas (lección de cut y tr).

¿Y la extensión, el .txt o el .png? Es solo parte del NOMBRE. Linux no la mira para
nada: podés llamar "foto.jpg" a un programa, o "notas.txt" a una imagen, y el
archivo es exactamente el mismo. La extensión es una etiqueta que alguien escribió,
y puede mentir.

Para saber qué es un archivo DE VERDAD hay que mirar sus bytes. Casi todos los
formatos empiezan con una firma fija, sus "números mágicos":

      PNG    89 50 4e 47    (\x89 P N G)          gzip   1f 8b
      PDF    25 50 44 46    (% P D F)             zip    50 4b   (P K)
      ELF    7f 45 4c 46    (\x7f E L F)  ← los programas de Linux
      JPEG   ff d8 ff                             script #!     23 21

Esta lección son las herramientas para mirar bytes (parte 2), para pasar bytes como
texto (base64, parte 3), y la diferencia entre codificar, ofuscar y cifrar (parte 4).

En ciberseguridad esto es el día a día: un adjunto "factura.pdf" que en realidad es
un ejecutable, una clave olvidada adentro de un binario, una contraseña "protegida"
con base64. Todo se descubre mirando los bytes.
EOF
}

TEORIA_TIT[2]="Mirar los bytes: file, xxd, od y strings"
teoria_2() {
    cat <<'EOF'
file: "¿qué es esto?"

   file lee los PRIMEROS bytes del archivo y los compara con su catálogo de números
   mágicos. El nombre no lo usa para nada.

   $ file muestras/vacaciones.txt
   muestras/vacaciones.txt: PNG image data, 1 x 1, 8-bit/color RGBA
   $ file -b f        sin el nombre adelante     file -i f    el tipo MIME (image/png)
   $ file -L /usr/bin/ls     -L sigue los enlaces simbólicos (sin -L te dice "symbolic
                             link to …", que también es cierto)

xxd: los bytes, tal cual

   $ xxd -l 16 muestras/vacaciones.txt
   00000000: 8950 4e47 0d0a 1a0a 0000 000d 4948 4452  .PNG........IHDR
   └posición┘ └──────── los bytes, en hex ─────────┘  └─ como texto ──┘

   · la posición (en hex) del primer byte de la fila
   · 16 bytes en hex, agrupados de a 2
   · los mismos bytes como texto: lo que no es imprimible sale como un punto

   -l N    solo N bytes          -s N     desde el byte N (saltea los primeros)
   -p      hex "plano": solo los dígitos, sin posición ni texto
   -b      en BITS en vez de hex (lo vas a usar en la parte 3)
   -r      al revés: de hex a binario. Con -p:  xxd -p f | xxd -r -p  devuelve f

od: la alternativa POSIX (existe en cualquier Unix)

   od -c f               cada byte como carácter (\n, \r, \0 se ven escritos)
   od -A x -t x1z f      posición en hex, bytes en hex y el texto: como xxd

strings: el texto que hay escondido en un binario

   Un programa compilado es casi todo bytes ilegibles, pero adentro tiene textos:
   mensajes de error, rutas, URLs, versiones, a veces claves. strings busca las
   secuencias de 4 o más caracteres imprimibles seguidos y te muestra solo esas.

   $ cat firmware.bin            ← basura en la terminal (o nada)
   $ strings firmware.bin
   CLAVE=dragon42
   version 1.0.3
   $ strings -n 10 f             solo secuencias de 10 o más (menos ruido)

   Lo primero que se corre sobre un ejecutable sospechoso: strings f | less

Demos 1, 2, 4 y 8: file, xxd, strings, y file por dentro.
EOF
}

TEORIA_TIT[3]="base64 por dentro: de 3 bytes a 4 letras"
teoria_3() {
    cat <<'EOF'
El problema que resuelve: muchos canales (el mail, JSON, una cabecera HTTP, una URL)
solo aceptan TEXTO común. Un byte 00 o ff los rompe. base64 convierte cualquier fila
de bytes en una fila de letras seguras, y se puede volver atrás exacto.

Cómo lo hace, paso a paso, con el texto "hol":

   1. los 3 bytes, en bits (8 cada uno):
        h          o          l
        01101000   01101111   01101100

   2. los MISMOS 24 bits, reagrupados de a 6:
        011010   000110   111101   101100
          26        6       61       44

   3. cada número de 0 a 63 es una letra del alfabeto de base64:
        A-Z = 0 a 25 · a-z = 26 a 51 · 0-9 = 52 a 61 · + = 62 · / = 63
          26 → a     6 → G     61 → 9     44 → s

   $ printf 'hol' | base64
   aG9s

   De cada 3 bytes salen 4 letras: el resultado es un tercio más grande.

¿Y si la cantidad de bytes no es múltiplo de 3? Se completa con =, que significa
"acá no había nada":

   printf 'hola'  | base64     aG9sYQ==      (4 bytes: sobran 1 → dos =)
   printf 'holaa' | base64     aG9sYWE=      (5 bytes: sobran 2 → un =)

   Por eso tantos textos en base64 terminan en = o ==: es una pista para reconocerlo.

Las opciones:
   base64 f            codifica (corta la salida en líneas de 76 caracteres)
   base64 -w0 f        codifica en UNA sola línea (para pegarla en un JSON o un comando)
   base64 -d f         decodifica. Con algo que no es base64 válido: "invalid input"

⚠ La trampa de echo: echo agrega un salto de línea (\n, byte 0a) al final, y ese byte
  también se codifica:

   printf 'hola' | base64     aG9sYQ==      ← h o l a
   echo 'hola'   | base64     aG9sYQo=      ← h o l a \n    (¡otro resultado!)

   Si tenés que codificar un texto EXACTO (una credencial, una clave), printf sin \n,
   o echo -n. Lo mismo vale para <<< (lección de tee), que también agrega el \n.

Demos 3, 6 y 7: ida y vuelta, los bits reagrupados, y el byte de más de echo.
EOF
}

TEORIA_TIT[4]="Codificar, ofuscar y cifrar no son lo mismo"
teoria_4() {
    cat <<'EOF'
Las tres cosas "esconden" un texto, pero solo una lo protege:

   CODIFICAR (base64, hex)
      Cambia la forma de escribir los bytes, con una regla PÚBLICA y sin clave.
      Cualquiera lo deshace con base64 -d. Sirve para TRANSPORTAR, no para proteger.

   OFUSCAR (ROT13 y parecidos)
      Una regla fija para que no se lea "a simple vista". Tampoco hay clave.
      ROT13 corre cada letra 13 lugares:  A→N  B→O … M→Z  N→A … Z→M
      Como el alfabeto tiene 26 letras, correr 13 dos veces da la vuelta completa:
      aplicarlo dos veces devuelve el original. El mismo comando cifra y descifra:

         tr 'A-Za-z' 'N-ZA-Mn-za-m'
            A-Z → N-ZA-M : la A va a la N, … la M a la Z, la N a la A, … la Z a la M
            a-z → n-za-m : lo mismo con las minúsculas. Números y signos no cambian.

   CIFRAR (AES, ChaCha20, GPG…)
      Transforma los bytes con un algoritmo y una CLAVE secreta. Sin la clave, no se
      puede volver atrás en un tiempo razonable. Esto sí protege.
         gpg -c archivo          cifra con una contraseña
         openssl enc -aes-256-cbc -pbkdf2 -in f -out f.enc

   (Y un HASH, como el de la lección de sha256, es otra cosa: no se puede volver
   atrás de ninguna forma. No esconde el dato: lo resume para verificarlo.)

Por qué importa en la vida real:

   · La autenticación "Basic" de HTTP manda  Authorization: Basic YWRtaW46c2VjcmV0bw==
     Eso es base64 de "admin:secreto". Sin HTTPS, cualquiera que vea el tráfico lo
     decodifica en un segundo.
   · Los tokens JWT son tres pedazos de base64 separados por puntos: el contenido se
     lee con base64 -d. Lo que los protege es la FIRMA, no la codificación.
   · Un script malicioso suele traer su código "escondido" en base64 para que no lo
     detecte un grep. Un analista lo decodifica y lo lee.
   · Un adjunto "informe.pdf" que file identifica como ejecutable o como zip es la
     señal clásica de un ataque.

Regla: si algo no pidió una CLAVE para leerse, no estaba protegido.

Demos 5 y 10: ROT13 dos veces, y una credencial "protegida" leída en un segundo.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ confiar en la extensión
    "foto.jpg" puede ser cualquier cosa: la extensión es parte del nombre.
    → file foto.jpg   (mira los números mágicos)

  ✘ echo 'texto' | base64   para codificar algo exacto
    echo agrega un \n al final, que también se codifica: aG9sYQo= en vez de aG9sYQ==.
    → printf 'texto' | base64   o   echo -n 'texto' | base64

  ✘ cat binario   para ver qué tiene
    Llena la terminal de basura (y a veces la desconfigura: arreglala con reset).
    → strings binario · xxd binario | less · file binario

  ✘ creer que base64 o ROT13 protegen algo
    No tienen clave: se deshacen con un comando.
    → para proteger, cifrar con una clave (gpg, openssl)

  ✘ base64 -d  y "invalid input"
    El texto tiene algo que no es del alfabeto, o le cortaste un pedazo.

  ✘ file /usr/bin/algo  dice "symbolic link"
    Es un enlace (lección de enlaces).   → file -L lo sigue hasta el archivo real

  ✘ comparar firmas en hex con mayúsculas y espacios
    xxd muestra '1f8b 0800'; una firma se escribe '1f8b0800'.
    → xxd -p -l 4 f   (plano, sin espacios)

Machete:

  file f                    qué es (por el contenido)   file -L   siguiendo enlaces
  xxd f | less              volcado hex                 xxd -l 16 f   los primeros 16
  xxd -p -l 4 f             la firma, plana             xxd -b f      en bits
  xxd -p f | xxd -r -p      de hex a binario (ida y vuelta)
  od -c f                   cada byte como carácter     od -A x -t x1z f   como xxd
  strings f                 el texto escondido          strings -n 10 f    menos ruido
  printf 'x' | base64       codificar exacto            base64 -w0 f   en una línea
  base64 -d f               decodificar
  tr 'A-Za-z' 'N-ZA-Mn-za-m'   ROT13 (ida y vuelta)

  Firmas:  PNG 89504e47 · gzip 1f8b · PDF 25504446 · ELF 7f454c46 · zip 504b

Dónde leerlo:

  man file     →  /-b     /-i     /-L
  man xxd      →  /-p     /-l     /-r     /-b
  man strings  →  /-n
  man base64   →  /-d     /-w
  man ascii    →  la tabla de caracteres con sus números en hex (h = 68, \n = 0a)

Con esto ya podés ir a los pasos: aula paso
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

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="file mira adentro, no el nombre"
DEMO_CMD[1]='file muestras/*'
DEMO_TXT[1]="Cuatro nombres, cuatro mentiras: el .txt es un PNG, el .png es texto, el .pdf es un
gzip y el .jpg es un PDF. file leyó los primeros bytes de cada uno y los comparó con su
catálogo de números mágicos."

DEMO_TIT[2]="los bytes en hexadecimal"
DEMO_CMD[2]='xxd -l 16 muestras/vacaciones.txt
xxd -l 16 paquete.gz
xxd -p -l 4 paquete.gz'
DEMO_TXT[2]="89 50 4e 47 = \\x89PNG (a la derecha se lee .PNG). 1f 8b = gzip. Con -p sale solo
el hex, sin posición ni texto: ideal para comparar firmas o guardarlas."

DEMO_TIT[3]="base64 ida y vuelta, y la trampa de echo"
DEMO_CMD[3]="printf 'hola' | base64
echo 'hola' | base64
echo aG9sYQ== | base64 -d; echo"
DEMO_TXT[3]="Con echo, el salto de línea final también se codifica y el resultado cambia
(aG9sYQo=). base64 -d vuelve atrás sin pedir nada: el echo del final es solo para que
el prompt no quede pegado."

DEMO_TIT[4]="texto escondido en un binario"
DEMO_CMD[4]='head -c 80 firmware.bin | xxd | head -n 3
strings firmware.bin'
DEMO_TXT[4]="Los primeros bytes son todos 00 (nulos): con cat no ves nada útil. strings recorre el
archivo entero y saca solo las secuencias legibles de 4 o más caracteres."

DEMO_TIT[5]="ROT13 es su propia inversa"
DEMO_CMD[5]="echo 'Hola Mundo 2026' | tr 'A-Za-z' 'N-ZA-Mn-za-m'
echo 'Hola Mundo 2026' | tr 'A-Za-z' 'N-ZA-Mn-za-m' | tr 'A-Za-z' 'N-ZA-Mn-za-m'"
DEMO_TXT[5]="Cada letra corrida 13 lugares; los números quedan igual. Aplicado dos veces da la
vuelta completa al alfabeto (26 letras) y vuelve al original. Ofuscar no es cifrar."

DEMO_TIT[6]="por dentro: base64 reagrupa los bits"
DEMO_CMD[6]="printf 'hol' | xxd -b
printf 'hol' | base64
printf 'hola' | base64
printf 'holaa' | base64"
DEMO_TXT[6]="xxd -b muestra los 24 bits de 'hol'. Reagrupados de a 6 son 26, 6, 61 y 44, que en el
alfabeto de base64 son a, G, 9 y s: aG9s. Con 4 o 5 bytes sobran bits para un grupo
incompleto, y base64 completa con = : uno o dos, según cuánto falte."

DEMO_TIT[7]="por dentro: el byte de más de echo"
DEMO_CMD[7]="printf 'hola' | xxd
echo 'hola' | xxd
echo -n 'hola' | xxd"
DEMO_TXT[7]="printf mandó 4 bytes (68 6f 6c 61). echo mandó 5: el 0a del final es el salto de línea
(a la derecha, el punto después de hola). echo -n no lo agrega. Ese 0a es el que
cambia el resultado de base64, de un hash o de una comparación."

DEMO_TIT[8]="por dentro: file solo lee los primeros bytes"
DEMO_CMD[8]="printf '%%PDF-1.4 esto no es un PDF' > falso.txt
file falso.txt
head -c 4 /usr/bin/ls | xxd
file /usr/bin/ls
file -L /usr/bin/ls"
DEMO_TXT[8]="Bastó con que falso.txt EMPIECE con %PDF para que file diga que es un PDF: mira la
firma, no revisa el archivo entero. /usr/bin/ls empieza con 7f 45 4c 46 (.ELF): un programa.
En Ubuntu 26.04 es un enlace simbólico al binario de uutils: file sin -L te dice eso, y
con -L sigue el enlace."

DEMO_TIT[9]="ida y vuelta: de binario a hex y de vuelta"
DEMO_CMD[9]="xxd -p paquete.gz
xxd -p paquete.gz | xxd -r -p | gunzip"
DEMO_TXT[9]="xxd -p escribe el gzip entero como texto hex. xxd -r -p lo vuelve a convertir en los
bytes originales, y gunzip los descomprime: 'hola'. Así se pasa un binario por un
lugar que solo acepta texto (como base64, pero ocupando el doble)."

DEMO_TIT[10]="una credencial 'protegida', leída en un segundo"
DEMO_CMD[10]="echo 'Authorization: Basic YWRtaW46c2VjcmV0bw=='
echo 'YWRtaW46c2VjcmV0bw==' | base64 -d; echo"
DEMO_TXT[10]="Esa es la cabecera que manda un navegador con autenticación Basic. El base64 no pidió
ninguna clave: admin:secreto. Por eso Basic sin HTTPS es como mandar la contraseña en
texto plano."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=respuesta
PASO_TXT[1]="En muestras/ hay cuatro archivos cuyos nombres mienten. ¿Cuál es DE VERDAD una imagen
PNG? (respondé con el nombre del archivo)"
PASO_RESP[1]='vacaciones.txt|muestras/vacaciones.txt'
PASO_AYUDA[1]="Hay un comando que identifica el tipo por el contenido. Acepta varios archivos a
la vez."
PASO_AYUDA2[1]="file lee los primeros bytes de cada archivo y los compara con su catálogo de
firmas. Un PNG siempre empieza con 89 50 4e 47 (\\x89PNG), se llame como se llame. Con
muestras/* le pasás los cuatro de una (bash expande el comodín)."
PASO_SOL[1]="file muestras/* | grep 'PNG image' | cut -d: -f1"
PASO_OK[1]="vacaciones.txt: se llama .txt pero empieza con \\x89PNG.
file no miró el nombre: miró los bytes. Para Linux la extensión es solo parte del
nombre, y nadie la controla.
Si hubieras elegido por el nombre, decías logo.png, que es texto. Es el error que
explota un atacante cuando manda 'factura.pdf'."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="¿Qué es en realidad muestras/informe.pdf? Respondé con una palabra: gzip, texto,
png, pdf o elf."
PASO_RESP[2]='gzip|gz'
PASO_AYUDA[2]="file sobre ese archivo, o mirá sus primeros bytes con xxd -l 4 y compará con la
tabla de la teoría."
PASO_AYUDA2[2]="Un PDF de verdad empieza con 25 50 44 46 (%PDF). Mirá los primeros 4 bytes de
informe.pdf con xxd -l 4: si son otros, no es un PDF. Buscalos en la tabla de firmas
de la parte 1 (o dejá que file haga esa comparación por vos)."
PASO_SOL[2]="file -b muestras/informe.pdf | grep -qi gzip && echo gzip"
PASO_OK[2]="gzip: empieza con 1f 8b, no con %PDF.
Un archivo comprimido disfrazado de PDF es exactamente como llegan muchos adjuntos
maliciosos: el nombre dice una cosa, los bytes otra.
Lo verificaste de dos formas posibles: file (que compara con su catálogo) o xxd (que
te muestra los bytes para que compares vos)."

PASO_TXT[3]="mensaje.b64 está codificado en base64. Guardá el texto original en mensaje.txt"
PASO_AYUDA[3]="base64 tiene una opción para decodificar."
PASO_AYUDA2[3]="Decodificar es hacer el camino al revés: cada 4 letras de base64 se convierten
en sus 24 bits, se reagrupan de a 8 y vuelven a ser los 3 bytes originales. No hace
falta ninguna clave: la regla es pública. La opción es una letra (decode)."
PASO_SOL[3]='base64 -d mensaje.b64 > mensaje.txt'
PASO_OK[3]="'la reunión se pasó a las 15 hs': base64 -d deshizo la codificación sin pedir nada.
Cualquiera que tenga el archivo puede leerlo. Nunca guardes contraseñas 'protegidas'
con base64.
Fijate que las letras con acento también volvieron bien: base64 trabaja con bytes, y
los 2 bytes de cada letra con acento viajaron intactos."
verificar_3() { check_contenido "mensaje.txt tiene el texto original" mensaje.txt "$MENSAJE"; }

PASO_TIPO[4]=respuesta
PASO_TXT[4]="El error típico. Corré los dos y compará:
    echo 'admin' | base64
    printf 'admin' | base64
¿Dan el mismo resultado? (si o no)"
PASO_RESP[4]='no'
PASO_AYUDA[4]="Corrélos uno abajo del otro y fijate en el final de cada uno. Para entender por
qué, pasá cada uno por xxd en vez de base64."
PASO_AYUDA2[4]="base64 codifica TODOS los bytes que le llegan. echo manda 'admin' y un salto de
línea (el byte 0a); printf manda solo 'admin'. Son entradas distintas, de 6 y de 5
bytes: los resultados no pueden ser iguales."
PASO_SOL[4]='[ "$(echo admin | base64)" = "$(printf admin | base64)" ] && echo si || echo no'
PASO_OK[4]="No: echo dio YWRtaW4K y printf dio YWRtaW4=.
echo agregó un salto de línea (0a) al final, y ese byte también se codificó (demo 7).
El texto 'se ve igual', pero los bytes no.
Si esa codificación era una credencial, la del echo no funciona: el servidor espera
'admin', no 'admin' más un salto de línea. El paso siguiente es eso, en serio."

PASO_TXT[5]="Codificá en base64 el texto  admin:secreto  EXACTO (sin salto de línea al final) y
guardá el resultado en credencial.b64"
PASO_AYUDA[5]="echo agrega un salto de línea que también se codificaría (paso 4). printf no lo
agrega si no se lo pedís."
PASO_AYUDA2[5]="Lo que tiene que llegarle a base64 son exactamente los 13 bytes de
'admin:secreto', ni uno más. printf imprime su texto tal cual (el salto de línea solo
aparece si escribís \\n). Su salida, por un pipe, a base64, y la de base64 al archivo."
PASO_SOL[5]="printf 'admin:secreto' | base64 > credencial.b64"
PASO_OK[5]="YWRtaW46c2VjcmV0bw==: los 13 bytes exactos, completados con dos =.
Es exactamente lo que viaja en una cabecera HTTP 'Authorization: Basic'. Por eso sin
HTTPS es como mandarla en texto plano (demo 10).
Con echo habrías obtenido YWRtaW46c2VjcmV0bwo=: un byte más codificado, y una
credencial que el servidor rechaza."
verificar_5() {
    [ -f credencial.b64 ] || { fail "existe credencial.b64" "un archivo" "no existe"; return; }
    local enc; enc=$(tr -d ' \r\n' < credencial.b64)
    if [ "$enc" = "YWRtaW46c2VjcmV0bw==" ]; then pass "credencial.b64 codifica admin:secreto exacto"
    elif [ "$enc" = "YWRtaW46c2VjcmV0bwo=" ]; then fail "credencial.b64 codifica admin:secreto exacto" "el texto sin salto de línea" "se codificó también un salto de línea"
    else fail "credencial.b64 codifica admin:secreto exacto" "base64 de admin:secreto" "otra cosa"; fi
}

PASO_TIPO[6]=respuesta
PASO_TXT[6]="firmware.bin es un binario. ¿Qué número de versión dice adentro?"
PASO_RESP[6]='1.0.3|version 1.0.3'
PASO_AYUDA[6]="cat no te va a servir. Hay un comando que extrae solo el texto legible de un
binario."
PASO_AYUDA2[6]="strings recorre todos los bytes del archivo y, cada vez que encuentra 4 o más
caracteres imprimibles seguidos, los muestra en una línea. Todo lo demás (los bytes
nulos, la basura) lo ignora. Entre lo que muestre va a estar la versión."
PASO_SOL[6]="strings firmware.bin | grep version | cut -d' ' -f2"
PASO_OK[6]="1.0.3. strings ignoró los cientos de bytes nulos y te mostró solo los textos.
Con cat habrías visto nada o basura, porque los bytes 00 no se imprimen.
strings es lo primero que se corre sobre un ejecutable sospechoso: URLs, IPs, rutas,
versiones y mensajes salen a la luz."

PASO_TXT[7]="Dentro de firmware.bin también hay un texto CLAVE=… Escribí en clave.txt SOLO el
valor (lo que va después del =)."
PASO_AYUDA[7]="strings, después grep para quedarte con la línea de CLAVE= y cut -d= -f2 para el
valor."
PASO_AYUDA2[7]="Tres estaciones: strings saca los textos del binario, grep deja pasar solo el que
tiene 'CLAVE=', y cut lo corta en el = y se queda con el pedazo 2. La salida de cut,
al archivo."
PASO_SOL[7]="strings firmware.bin | grep 'CLAVE=' | cut -d= -f2 > clave.txt"
PASO_OK[7]="dragon42. Tres herramientas encadenadas otra vez: strings saca texto, grep filtra y
cut recorta.
Esto pasa de verdad: claves y tokens 'olvidados' adentro de programas y firmwares.
Por eso nunca se guarda una clave en el código: con strings la ve cualquiera."
verificar_7() { check_numero "clave.txt tiene solo el valor de la clave" clave.txt dragon42; }

PASO_TIPO[8]=uso
PASO_TXT[8]="Mirá los primeros 16 bytes de paquete.gz en hexadecimal (con xxd o con od)."
PASO_USO[8]='(xxd|od|hexdump).*paquete\.gz'
PASO_AYUDA[8]="xxd con la opción que limita cuántos bytes mostrar."
PASO_AYUDA2[8]="xxd muestra todo el archivo, 16 bytes por fila: la posición, los bytes en hex y
el texto. Con una opción de 'largo' (length) y un número, se detiene después de esa
cantidad de bytes."
PASO_SOL[8]='xxd -l 16 paquete.gz'
PASO_OK[8]="1f 8b al principio: la firma de gzip. A la derecha, la mayoría salen como puntos:
no son caracteres imprimibles.
Con la tabla de números mágicos en la cabeza, leés el tipo de cualquier archivo en sus
primeros bytes.
Con od:  od -A x -t x1z -N 16 paquete.gz  muestra lo mismo."

PASO_TXT[9]="Escribí en firma.txt los primeros 4 bytes de paquete.gz en hexadecimal, en
minúsculas y sin espacios (8 caracteres, como 0a1b2c3d)."
PASO_AYUDA[9]="xxd tiene un modo 'plano' que imprime solo el hex, sin posición ni texto, y otro
para limitar la cantidad de bytes."
PASO_AYUDA2[9]="Lo que viste en el paso 8 tiene posición, espacios y texto. -p (plain) saca todo
eso y deja solo los dígitos hex, pegados. Combinado con -l 4, son exactamente 4
bytes: 8 dígitos."
PASO_SOL[9]='xxd -p -l 4 paquete.gz > firma.txt'
PASO_OK[9]="1f8b0800: la firma de gzip (1f 8b), el método de compresión (08, deflate) y las
banderas (00).
Así se guardan y comparan firmas en un script: if [ \"\$(xxd -p -l 2 f)\" = 1f8b ];
then es un gzip.
xxd -r -p hace el camino al revés: de hex a bytes (demo 9)."
verificar_9() { check_numero "firma.txt tiene los 4 primeros bytes en hex" firma.txt 1f8b0800; }

PASO_TXT[10]="secreto.rot13 está 'cifrado' con ROT13 (cada letra corrida 13 lugares). Guardá el
texto descifrado en secreto.txt"
PASO_AYUDA[10]="tr con dos conjuntos: A-Za-z se traduce a N-ZA-Mn-za-m (la teoría lo tiene).
Respetá mayúsculas y minúsculas."
PASO_AYUDA2[10]="tr arma una tabla letra por letra (lección de cut y tr). La lista A-Za-z son las 52
letras; N-ZA-Mn-za-m son las mismas, pero empezando 13 lugares más adelante y dando la
vuelta. Como 13 + 13 = 26, la misma tabla que 'cifra' también 'descifra'. tr lee de
stdin: el archivo entra con <."
PASO_SOL[10]="tr 'A-Za-z' 'N-ZA-Mn-za-m' < secreto.rot13 > secreto.txt"
PASO_OK[10]="'Nos vemos en el Puerto 8080'. El mismo tr que lo ofuscó lo desofuscó: correr 13
lugares dos veces da la vuelta completa al alfabeto.
Los números quedaron igual: ROT13 solo toca letras.
No hizo falta ninguna clave: ofuscar no es cifrar (parte 4)."
verificar_10() { check_contenido "secreto.txt tiene el texto descifrado" secreto.txt "$SECRETO"$'\n'; }

PASO_TIPO[11]=respuesta
PASO_TXT[11]="Para cerrar: ¿base64 sirve para proteger una contraseña? (si o no)"
PASO_RESP[11]='no'
PASO_AYUDA[11]="Pensá en el paso 3: ¿te pidió alguna clave para leerlo?"
PASO_AYUDA2[11]="Proteger quiere decir que sin un secreto (una clave) no se pueda leer. base64
tiene una regla pública y ninguna clave: cualquiera con base64 -d lo deshace, como
hiciste en el paso 3."
PASO_SOL[11]='echo no   # base64 es una codificación: se revierte sin ninguna clave'
PASO_OK[11]="No. base64 es una codificación: sirve para transportar bytes como texto, y se
revierte sin ninguna clave.
Codificar (base64), ofuscar (ROT13) y cifrar (AES, con una clave) son tres cosas
distintas, y solo la última protege.
Si en una auditoría encontrás contraseñas en base64, es lo mismo que encontrarlas en
texto plano."

cierre() {
    cat <<'EOF'
  1. ¿Por qué no podés confiar en la extensión de un archivo? ¿Cómo sabés qué es?
  2. ¿Qué diferencia hay entre codificar (base64), ofuscar (ROT13) y cifrar?
  3. ¿Por qué  echo texto | base64  y  printf texto | base64  dan resultados distintos?
  4. ¿Por qué de 3 bytes base64 saca 4 letras? ¿Qué significan los = del final?
  5. Te llega un binario sospechoso. ¿Qué tres comandos de esta lección le corrés
     primero, y qué buscás con cada uno?
EOF
}
