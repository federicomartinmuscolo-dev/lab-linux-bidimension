# Lección del Aula · redirecciones y pipes (desbloquea el átomo "flujos-redireccion")
LECCION_ID=flujos-redireccion
LECCION_TITULO="Redirecciones: > >> 2> 2>&1 | y here-doc"
LECCION_ATOMO=flujos-redireccion
LECCION_MINUTOS=35
LECCION_COMANDOS="> >> 2> 2>&1 | << wc"

SONDA_OK='OK conexión a la base
OK servicio web
OK cola de mensajes
OK copia de seguridad
OK fin del chequeo'
SONDA_ERR='ERROR disco casi lleno
ERROR certificado vencido
ERROR usuario sin permisos'
REGISTRO='== registro anterior ==
OK chequeo del lunes'

teoria() {
    cat <<'EOF'
Todo programa nace con tres "canales" abiertos, numerados:

  0  stdin    entrada estándar   (por defecto, el teclado)
  1  stdout   salida normal      (por defecto, la pantalla)
  2  stderr   salida de errores  (por defecto, TAMBIÉN la pantalla)

Por eso en pantalla ves todo mezclado, pero son dos canales distintos. Redirigir es
cambiar adónde va cada canal, y lo hace bash ANTES de correr el programa:

  cmd > archivo        stdout al archivo, borrándolo antes (trunca). Es lo mismo que 1>
  cmd >> archivo       stdout al FINAL del archivo (agrega, no borra)
  cmd 2> archivo       stderr al archivo
  cmd > f 2>&1         las dos al archivo: "2 va adonde va 1" (y 1 ya iba a f)
  cmd &> f             atajo de bash para lo mismo
  cmd 2> /dev/null     tira los errores (/dev/null es un agujero negro)
  cmd1 | cmd2          stdout de cmd1 → stdin de cmd2. ¡Solo stdout! stderr no pasa
  cmd 2>&1 | cmd2      ahora sí pasan las dos

⚠ El orden importa. Se leen de izquierda a derecha:
  cmd > f 2>&1    → 1 va a f; después 2 va adonde está 1 (f).      Las dos en f.
  cmd 2>&1 > f    → 2 va adonde está 1 AHORA (la pantalla); después 1 va a f.
                    En f queda solo la salida normal.

Here-document: varias líneas a la entrada de un comando, hasta la palabra de cierre:
  cat > notas.txt <<EOF          expande $VARIABLES y $(comandos)
  cat > notas.txt <<'EOF'        con comillas: todo literal
  …líneas…
  EOF

Un detalle de wc:  wc -l archivo  imprime "7 archivo";  wc -l < archivo  imprime "7".

Dónde leerlo:  man bash  →  /^REDIRECTION   (y dentro: /Here Documents)
               man bash  →  /^ +Pipelines
EOF
}

preparar() {
    {
        echo '#!/usr/bin/env bash'
        echo '# sonda: un chequeo de salud que escribe por stdout y por stderr'
        echo 'echo "OK conexión a la base"'
        echo 'echo "ERROR disco casi lleno" >&2'
        echo 'echo "OK servicio web"'
        echo 'echo "OK cola de mensajes"'
        echo 'echo "ERROR certificado vencido" >&2'
        echo 'echo "OK copia de seguridad"'
        echo 'echo "ERROR usuario sin permisos" >&2'
        echo 'echo "OK fin del chequeo"'
    } > sonda
    chmod +x sonda
    printf '%s\n' "$REGISTRO" > registro.txt
}

DEMO_TIT[1]="dos canales que se ven iguales"
DEMO_CMD[1]='./sonda
./sonda > /dev/null'
DEMO_TXT[1]="En pantalla, todo mezclado. Al mandar stdout a /dev/null quedan a la vista solo los
errores: venían por otro canal."

DEMO_TIT[2]="el orden de 2>&1"
DEMO_CMD[2]='./sonda > a.txt 2>&1
wc -l a.txt
./sonda 2>&1 > b.txt
wc -l b.txt'
DEMO_TXT[2]="La primera forma juntó las 8 líneas en a.txt. La segunda mandó los errores a la pantalla
(ahí los ves) y solo las 5 normales a b.txt."

DEMO_TIT[3]="el pipe solo lleva stdout"
DEMO_CMD[3]='./sonda | wc -l
./sonda 2>&1 | wc -l'
DEMO_TXT[3]="wc contó 5: los errores no entraron al pipe (salieron por pantalla). Con 2>&1 antes del
pipe, entraron las 8."

DEMO_TIT[4]="here-document: con y sin comillas"
DEMO_UNO[4]=1
DEMO_CMD[4]='cat <<EOF
expandido: mi carpeta es $HOME
EOF
cat <<'"'"'EOF'"'"'
literal:   mi carpeta es $HOME
EOF'
DEMO_TXT[4]="Sin comillas, bash reemplazó \$HOME por su valor. Con 'EOF' entre comillas, todo quedó literal."

DEMO_TIT[5]="wc con nombre y sin nombre"
DEMO_CMD[5]='wc -l registro.txt
wc -l < registro.txt'
DEMO_TXT[5]="Con < el archivo entra por stdin: wc no sabe cómo se llama, así que imprime solo el número."

PASO_RC_LIBRE[1]=1
PASO_TXT[1]="Guardá la salida NORMAL de ./sonda en salida.txt"
PASO_AYUDA[1]="Redirigí stdout (el canal 1) a un archivo. Mirá qué sigue apareciendo en la pantalla."
PASO_SOL[1]='./sonda > salida.txt'
PASO_OK[1]="> es 1>. Lo que siguió en pantalla eran los errores: van por el canal 2."
verificar_1() { check_contenido "salida.txt tiene la salida normal" salida.txt "$SONDA_OK"$'\n'; }

PASO_TIPO[2]=respuesta
PASO_TXT[2]="En el paso anterior, ¿qué siguió apareciendo en la pantalla: la salida normal o los errores?"
PASO_RESP[2]='errores|los errores|error|stderr|la de errores|salida de errores|la salida de errores'
PASO_AYUDA[2]="Volvé a correr el comando del paso 1 y mirá."
PASO_SOL[2]='{ ./sonda > /dev/null; } 2>&1 | grep -q ERROR && echo errores'
PASO_OK[2]="Los errores tienen su propio canal justamente para que no se mezclen con los datos que guardás."

PASO_TXT[3]="Guardá SOLO los errores de ./sonda en errores.txt"
PASO_AYUDA[3]="Mismo operador de redirección, pero con el número del canal de errores adelante."
PASO_SOL[3]='./sonda 2> errores.txt'
PASO_OK[3]="2> sin espacio entre el 2 y el >. Ahora la salida normal fue la que quedó en pantalla."
verificar_3() { check_contenido "errores.txt tiene los errores" errores.txt "$SONDA_ERR"$'\n'; }

PASO_RC_LIBRE[4]=1
PASO_TXT[4]="Agregá la salida normal de ./sonda al FINAL de registro.txt, sin perder lo que ya tiene."
PASO_AYUDA[4]="> borra el archivo antes de escribir. Hay otro operador que agrega al final."
PASO_SOL[4]='./sonda >> registro.txt'
PASO_OK[4]="Si te equivocabas y ponías >, el registro anterior se perdía sin aviso. (Para explorar: set -o noclobber)"
verificar_4() { check_contenido "registro.txt tiene lo anterior y después la salida nueva" registro.txt "$REGISTRO"$'\n'"$SONDA_OK"$'\n'; }

PASO_TXT[5]="Guardá TODO lo que imprime ./sonda (normal y errores) en todo.txt"
PASO_AYUDA[5]="Mandá stdout al archivo y después decí que el canal 2 vaya adonde va el 1. El orden
importa (teoría y demo 2). Bash también tiene un atajo de dos caracteres."
PASO_SOL[5]='./sonda > todo.txt 2>&1'
PASO_OK[5]="> todo.txt 2>&1 o &> todo.txt. Las dos formas son correctas."
verificar_5() { check_conjunto "todo.txt tiene las 8 líneas (normales y errores)" todo.txt "$SONDA_OK"$'\n'"$SONDA_ERR"; }

PASO_TIPO[6]=respuesta
PASO_TXT[6]="Pensalo antes de probarlo: con  ./sonda 2>&1 > solo.txt , ¿qué termina en solo.txt:
la salida normal, los errores o las dos? Después comprobalo."
PASO_RESP[6]='normal|la normal|salida normal|la salida normal|stdout|solo la normal|solo la salida normal'
PASO_AYUDA[6]="Leé las redirecciones de izquierda a derecha: cuando bash procesa 2>&1, ¿adónde
apunta el canal 1 en ese momento?"
PASO_SOL[6]='{ ./sonda 2>&1 > solo.txt; } > /dev/null 2>&1; grep -q ERROR solo.txt && echo las dos || echo normal'
PASO_OK[6]="2>&1 copia el destino ACTUAL de 1 (la pantalla). Que después 1 se vaya a un archivo no cambia esa copia."

PASO_TXT[7]="Descartá los errores y contá cuántas líneas de salida normal produce ./sonda. Guardá
SOLO el número en cuenta.txt"
PASO_AYUDA[7]="Los errores van a /dev/null, la salida normal entra por un pipe a wc -l, y la salida
de wc va al archivo."
PASO_SOL[7]='./sonda 2> /dev/null | wc -l > cuenta.txt'
PASO_OK[7]="Tres redirecciones en una línea: 2> para descartar, | para encadenar y > para guardar."
verificar_7() { check_numero "cuenta.txt tiene la cantidad de líneas normales" cuenta.txt 5; }

PASO_TXT[8]="Ahora al revés: contá cuántas líneas de ERROR produce ./sonda pasándolas por un pipe, y
guardá solo el número en cuenta-errores.txt"
PASO_AYUDA[8]="El pipe solo lleva stdout: para que los errores entren, tenés que mandar el canal 2
adonde va el 1 ANTES del |. Después, o descartás la salida normal, o te quedás solo con
las líneas que dicen ERROR (grep -c cuenta líneas que coinciden)."
PASO_SOL[8]='./sonda 2>&1 > /dev/null | wc -l > cuenta-errores.txt'
PASO_OK[8]="Acá el orden 2>&1 > /dev/null juega a favor: los errores van al pipe y la salida normal a la basura.
Otra solución: ./sonda 2>&1 | grep -c ERROR > cuenta-errores.txt"
verificar_8() { check_numero "cuenta-errores.txt tiene la cantidad de errores" cuenta-errores.txt 3; }

PASO_TXT[9]="Creá config.txt con un solo comando (un here-document), con estas tres líneas EXACTAS:
    servidor=web01
    puerto=8080
    ruta=\$HOME
La tercera línea tiene que decir literalmente \$HOME (el texto, no tu carpeta)."
PASO_AYUDA[9]="cat > config.txt << PALABRA … PALABRA. Si la palabra de cierre va entre comillas, bash
no expande nada adentro (demo 4)."
PASO_SOL[9]="cat > config.txt <<'EOF'
servidor=web01
puerto=8080
ruta=\$HOME
EOF"
PASO_OK[9]="Con <<'EOF' todo es literal. Útil para escribir scripts o configs que tienen \$ adentro."
verificar_9() { check_contenido "config.txt tiene las tres líneas exactas" config.txt $'servidor=web01\npuerto=8080\nruta=$HOME\n'; }

PASO_TXT[10]="Guardá en lineas.txt SOLO el número de líneas que tiene ahora registro.txt (sin el
nombre del archivo al lado)."
PASO_AYUDA[10]="wc -l ARCHIVO pone el nombre al lado. Si el archivo le llega por la entrada estándar,
wc no sabe cómo se llama (demo 5)."
PASO_SOL[10]='wc -l < registro.txt > lineas.txt'
PASO_OK[10]="< conecta el archivo a stdin. Es la redirección de ENTRADA, la que vas a ver a fondo en la próxima lección."
verificar_10() { check_numero "lineas.txt tiene solo la cantidad de líneas de registro.txt" lineas.txt "$(grep -c '' registro.txt)"; }

cierre() {
    cat <<'EOF'
  1. ¿Por qué con  ./sonda > f  seguís viendo errores en la pantalla?
  2. ¿Por qué  cmd > f 2>&1  y  cmd 2>&1 > f  hacen cosas distintas?
  3. ¿Qué pasa con los errores en un pipe? ¿Cómo hacés que entren?
  4. ¿Qué diferencia hay entre  <<EOF  y  <<'EOF' ?
EOF
}
