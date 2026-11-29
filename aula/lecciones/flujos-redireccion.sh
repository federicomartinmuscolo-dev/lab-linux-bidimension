# Lección del Aula · redirecciones y pipes (desbloquea el átomo "flujos-redireccion")
# Versión 3: la lección corta (~30 min). Teoría por partes, demos "por dentro", pista en dos niveles.
LECCION_ID=flujos-redireccion
LECCION_VERSION=3
LECCION_TITULO="Redirecciones: > >> 2> 2>&1 | y here-doc"
LECCION_ATOMO=flujos-redireccion
LECCION_MINUTOS=30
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

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: cada programa tiene tres mangueras"
teoria_1() {
    cat <<'EOF'
Todo programa que corre nace con TRES canales abiertos, numerados. Se llaman
"descriptores de archivo", pero pensalos como tres mangueras enchufadas al programa:

                     ┌────────────┐
   0  stdin   ─────► │            │ ─────►  1  stdout   la salida normal: los DATOS
   la entrada        │  programa  │
                     │            │ ─────►  2  stderr   los errores y avisos
                     └────────────┘

Si no tocás nada, la 0 viene del teclado, y la 1 y la 2 van a la pantalla. Por eso en
pantalla ves los datos y los errores mezclados, como si fueran una sola cosa. No lo
son: llegan por mangueras distintas, y se pueden separar.

¿Por qué dos salidas? Para que los errores no ensucien los datos. Si guardás la lista
de usuarios en un archivo, no querés que adentro quede "error: no tengo permiso".

Redirigir es cambiar adónde está enchufada cada manguera. Y lo más importante de toda
la lección: QUIÉN la cambia y CUÁNDO.

   Cuando apretás Enter, bash:
      1. lee la línea entera y arma los pipes ( | )
      2. aplica las redirecciones ( > >> 2> 2>&1 < ), de IZQUIERDA A DERECHA
      3. recién ahí arranca el programa, con las mangueras ya conectadas

   ► Las redirecciones las hace bash, ANTES de que arranque el comando,
     y con TUS permisos.

El programa no se entera: escribe en "su 1" y en "su 2", sin saber si del otro lado
hay una pantalla, un archivo o un caño hacia otro programa.

Esta frase explica las tres sorpresas de la lección:
   · por qué  >  vacía un archivo aunque el comando falle (parte 2)
   · por qué el orden de  > f 2>&1  importa (parte 3)
   · por qué  sudo echo x > /etc/f  no funciona (lección de tee)

Para verlo con tus ojos, sin creerme:  aula demo 6  le pregunta a un programa adónde
apunta cada una de sus mangueras.
EOF
}

TEORIA_TIT[2]="Redirigir la salida: > >> 2> y /dev/null"
teoria_2() {
    cat <<'EOF'
   cmd > f         la manguera 1 (stdout) al archivo f.  Es lo mismo que  1> f
   cmd >> f        la 1 al FINAL de f: agrega, no borra
   cmd 2> f        la manguera 2 (stderr) al archivo f
   cmd 2>> f       la 2, agregando
   cmd > /dev/null 2> errores.txt     cada una a su lugar

⚠ > VACÍA el archivo, y lo vacía ANTES de que el programa arranque

   Bash abre f "para escribir desde cero" (lo trunca) en el paso 2, antes de arrancar
   el comando. Consecuencias:

   · Aunque el comando falle, el archivo queda vacío:
        $ ls no-existe > registro.txt      → registro.txt: 0 líneas. Lo de antes, perdido
   · Aunque el comando no escriba nada, el archivo se crea (o se vacía).
        > vacio.txt   (sin comando) es una forma de crear o vaciar un archivo
   · Si el comando lee el MISMO archivo, lo encuentra vacío:
        sort f > f   deja f vacío (lección de sort)

   Con >> no pasa: abre el archivo para agregar al final, sin truncar. Para un log que
   va creciendo, siempre >>.

   Red de seguridad:  set -o noclobber  hace que > se niegue a pisar un archivo que ya
   existe ("cannot overwrite existing file"). Para pisarlo a propósito:  >|

/dev/null, el agujero negro

   Es un "archivo" especial: todo lo que se le escribe desaparece, y leerlo da vacío.
   cmd 2> /dev/null      tira los errores (útil con find /: ver solo lo que encontró)
   cmd > /dev/null       tira la salida normal: ves solo los errores

Dos detalles de escritura que muerden:

   · Sin espacio entre el número y el >:   2> f   ✔        2 > f   ✘
     Con espacio, el 2 deja de ser "la manguera 2" y pasa a ser un ARGUMENTO más:
        echo hola 2 > x.txt     →   x.txt dice "hola 2"
   · El espacio después del > da igual:   > f   y   >f   son lo mismo.

Demos 1, 5 y 7: los dos canales, > que vacía antes, y /dev/null.
EOF
}

TEORIA_TIT[3]="2>&1 y el orden: copiar adónde apunta una manguera"
teoria_3() {
    cat <<'EOF'
   cmd > f 2>&1     las dos mangueras al archivo f
   cmd &> f         atajo de bash para lo mismo

¿Qué significa 2>&1? "Enchufá la manguera 2 donde AHORA está enchufada la 1". El &
dice que el 1 es una manguera, no un archivo llamado "1".

La palabra clave es AHORA. 2>&1 no ata la 2 a la 1 para siempre: COPIA el destino que
la 1 tiene en ese momento. Y bash aplica las redirecciones de izquierda a derecha.
Seguilo paso a paso:

   cmd > f 2>&1
      paso 1:  > f     la 1 pasa a f                    1 → f     2 → pantalla
      paso 2:  2>&1    la 2 va adonde está la 1: f      1 → f     2 → f        ✔

   cmd 2>&1 > f
      paso 1:  2>&1    la 2 va adonde está la 1: ¡la pantalla!
                                                        1 → pant.  2 → pantalla
      paso 2:  > f     la 1 pasa a f                    1 → f     2 → pantalla ✘

   En el segundo, cuando se copió el destino, la 1 todavía apuntaba a la pantalla.
   Que después la 1 se vaya a f no cambia la copia: los errores siguen en pantalla.

   Regla para recordarlo: primero mandá la 1 adonde quieras, y DESPUÉS 2>&1.

¿Y el orden "al revés" sirve para algo? Sí, con un pipe (parte 4):

   cmd 2>&1 > /dev/null | grep ERROR
      la 2 va adonde está la 1 (el pipe) y después la 1 va a la basura:
      por el caño pasan SOLO los errores. Es el paso 7.

Si alguna vez dudás de qué quedó dónde, no adivines: preguntale al sistema. Con
/proc/self/fd/N ves adónde apunta la manguera N de un programa (demo 6).

Demos 2 y 6: el orden, y las mangueras vistas por dentro.
EOF
}

TEORIA_TIT[4]="Pipes y here-documents"
teoria_4() {
    cat <<'EOF'
El pipe: la salida de un programa, a la entrada de otro

   cmd1 | cmd2       la manguera 1 de cmd1 se conecta a la manguera 0 de cmd2

        cmd1  ══ 1 ══►  │  ══ 0 ══►  cmd2 ══ 1 ══►  pantalla
          └══ 2 ═══════════════════════════════════►  pantalla  (¡no entra al caño!)

   ⚠ El pipe lleva SOLO la manguera 1. Los errores (la 2) siguen yendo a la pantalla,
     sin pasar por cmd2.

        ./sonda | wc -l        cuenta 5: solo las líneas normales
        ./sonda 2>&1 | wc -l   cuenta 8: ahora la 2 va al mismo caño

   ¿Por qué 2>&1 funciona ANTES del |? Porque bash arma el pipe primero (paso 1 del
   modelo). Cuando aplica 2>&1, la manguera 1 ya apunta al caño, y la 2 se copia ahí.
   Atajo de bash:   cmd |& cmd2   es lo mismo que   cmd 2>&1 | cmd2

   Los pipes se encadenan: cada programa hace una cosa y le pasa el resultado al
   siguiente. Es la base de todo lo que viene (grep, sort, cut, awk…).

      ./sonda 2> /dev/null | grep OK | wc -l > cuenta.txt
      tira errores ─┘       filtra ─┘  cuenta ─┘  guarda ─┘

El here-document: varias líneas a la entrada de un comando

   cat > notas.txt << EOF
   primera línea
   segunda línea
   EOF

   bash junta las líneas que siguen hasta una que diga exactamente EOF (sola, pegada
   al margen), y las enchufa en la manguera 0 del comando. EOF es la palabra que vos
   elijas: FIN, END…

   << EOF       reemplaza $VARIABLES y $(comandos) adentro
   << 'EOF'     con comillas: todo literal (la misma regla de las comillas simples)

   Para escribir un script o una configuración que tiene $ adentro: siempre 'EOF'.
   La próxima lección (tee y stdin) cuenta esto a fondo.

Demos 3 y 4: el pipe que no lleva errores, y el here-document con y sin comillas.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
  ✘ ./sonda > f   y los errores siguen en pantalla: > es solo la 1   → > f 2>&1  (o &> f)
  ✘ ./sonda 2>&1 > f   y los errores siguen en pantalla
    2>&1 copió el destino de la 1 cuando todavía era la pantalla.  → primero > f
  ✘ cmd > registro.txt   todos los días, y solo queda lo de hoy      → cmd >> registro.txt
  ✘ ./sonda | grep ERROR   no encuentra nada: el pipe lleva la 1    → ./sonda 2>&1 | grep
  ✘ cmd 2 > errores.txt   y hay un "2" en el archivo: con espacio es un argumento → 2>
  ✘ un here-document que reemplazó las variables                     → << 'EOF'
  ✘ wc -l archivo   y sale el nombre al lado                         → wc -l < archivo

Machete:
  cmd > f  (vacía antes) · >> f  al final · 2> f  errores · 2> /dev/null  tirarlos
  cmd > f 2>&1  todo a f (o &> f) · cmd1 | cmd2 · cmd 2>&1 | cmd2  datos y errores
  cmd 2>&1 > /dev/null | cmd2   solo los errores al otro · set -o noclobber  no pisar
  cat > f << 'EOF' … EOF        escribir varias líneas literales

Dónde leerlo:

  man bash  →  /^REDIRECTION  (adentro: /Here Documents)  ·  /^ *Pipelines  ·  /noclobber

Con esto ya podés ir a los pasos: aula paso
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

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="dos canales que se ven iguales"
DEMO_CMD[1]='./sonda
./sonda > /dev/null
./sonda 2> /dev/null'
DEMO_TXT[1]="En pantalla, todo mezclado. Al mandar la manguera 1 a /dev/null quedan a la vista solo
los errores: venían por la 2. Al tirar la 2, quedan solo los datos. Siempre fueron dos
canales."

DEMO_TIT[2]="el orden de 2>&1"
DEMO_CMD[2]='./sonda > a.txt 2>&1
wc -l a.txt
./sonda 2>&1 > b.txt
wc -l b.txt'
DEMO_TXT[2]="La primera forma juntó las 8 líneas en a.txt. La segunda mandó los errores a la
pantalla (ahí los ves, entre los dos wc) y solo las 5 normales a b.txt: cuando se
copió el destino de la 1, todavía era la pantalla."

DEMO_TIT[3]="el pipe solo lleva stdout"
DEMO_CMD[3]='./sonda | wc -l
./sonda 2>&1 | wc -l
./sonda 2>&1 > /dev/null | wc -l'
DEMO_TXT[3]="wc contó 5: los errores no entraron al caño (salieron por pantalla). Con 2>&1 antes
del pipe, entraron las 8. Con 2>&1 > /dev/null, al caño fueron solo los errores: 3."

DEMO_TIT[4]="here-document: con y sin comillas"
DEMO_UNO[4]=1
DEMO_CMD[4]='cat <<EOF
expandido: mi carpeta es $HOME
EOF
cat <<'"'"'EOF'"'"'
literal:   mi carpeta es $HOME
EOF'
DEMO_TXT[4]="Sin comillas, bash reemplazó \$HOME por su valor. Con 'EOF' entre comillas, todo quedó
literal."

DEMO_TIT[5]="por dentro: > vacía el archivo antes de que el comando corra"
DEMO_CMD[5]='wc -l registro.txt
ls no-existe > registro.txt
wc -l registro.txt
> nuevo.txt
ls -l nuevo.txt'
DEMO_TXT[5]="registro.txt tenía 2 líneas. ls falló (el archivo no existe) y no escribió nada… pero
registro.txt quedó con 0: bash lo vació al aplicar el >, ANTES de arrancar ls. Y un >
solo, sin comando, crea un archivo vacío: bash abre el archivo aunque después no corra
nada."

DEMO_TIT[6]="por dentro: adónde apunta cada manguera"
DEMO_CMD[6]='readlink /proc/self/fd/1 /proc/self/fd/2
readlink /proc/self/fd/1 /proc/self/fd/2 > c.txt 2>&1
cat c.txt
readlink /proc/self/fd/1 /proc/self/fd/2 2>&1 > d.txt
cat d.txt'
DEMO_TXT[6]="/proc/self/fd/N es la manguera N del programa que corre, y readlink dice adónde está
enchufada. Primera: las dos van al caño que usa el motor para mostrártelo. Con
> c.txt 2>&1, las dos dicen c.txt. Con 2>&1 > d.txt, la 1 dice d.txt pero la 2 sigue
en el caño: se copió el destino de la 1 ANTES de que cambiara. El orden, a la vista."

DEMO_TIT[7]="/dev/null y el espacio que cambia todo"
DEMO_CMD[7]='echo "esto desaparece" > /dev/null
cat /dev/null | wc -c
echo hola 2 > x.txt
cat x.txt'
DEMO_TXT[7]="Lo que se escribe en /dev/null desaparece, y leerlo da 0 bytes. En el segundo par,
el espacio entre el 2 y el > convirtió al 2 en un argumento de echo: x.txt dice 'hola
2'. Para la manguera 2, el número va PEGADO al >."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_RC_LIBRE[1]=1
PASO_TXT[1]="Guardá la salida NORMAL de ./sonda en salida.txt"
PASO_AYUDA[1]="Redirigí stdout (el canal 1) a un archivo. Mirá qué sigue apareciendo en la
pantalla."
PASO_AYUDA2[1]="Antes de arrancar ./sonda, bash abre salida.txt y enchufa ahí la manguera 1.
La 2 no la tocás: sigue en la pantalla. ./sonda escribe sus OK en la 1 (van al
archivo) y sus ERROR en la 2 (van a la pantalla). La forma:  ./sonda _ salida.txt"
PASO_SOL[1]='./sonda > salida.txt'
PASO_OK[1]="salida.txt tiene las 5 líneas OK.
> es 1>: redirigió solo la manguera 1. Lo que siguió en pantalla eran los errores,
que van por la 2.
Si salida.txt ya hubiera existido, > lo vaciaba antes de escribir, sin preguntar."
verificar_1() { check_contenido "salida.txt tiene la salida normal" salida.txt "$SONDA_OK"$'\n'; }

PASO_TXT[2]="Guardá SOLO los errores de ./sonda en errores.txt"
PASO_AYUDA[2]="Mismo operador de redirección, pero con el número del canal de errores adelante."
PASO_AYUDA2[2]="El número delante del > dice QUÉ manguera redirigís: sin número es la 1, con 2
es la de errores. El número va pegado al >, sin espacio: con espacio, el 2 sería un
argumento más de ./sonda (demo 7)."
PASO_SOL[2]='./sonda 2> errores.txt'
PASO_OK[2]="errores.txt tiene las 3 líneas ERROR.
2> redirigió la manguera 2. Ahora la salida normal fue la que quedó en pantalla: al
revés que en el paso 1.
2> sin espacio entre el 2 y el >. Con '2 >', ./sonda recibía un '2' como argumento y
la 1 iba al archivo."
verificar_2() { check_contenido "errores.txt tiene los errores" errores.txt "$SONDA_ERR"$'\n'; }

PASO_RC_LIBRE[3]=1
PASO_TXT[3]="Agregá la salida normal de ./sonda al FINAL de registro.txt, sin perder lo que ya
tiene."
PASO_AYUDA[3]="> borra el archivo antes de escribir. Hay otro operador que agrega al final."
PASO_AYUDA2[3]="Bash abre el archivo en un 'modo' según el operador: > lo abre para escribir
desde cero (lo vacía), >> lo abre para escribir al final (lo que había, queda). Las
dos lo hacen antes de arrancar el comando. Elegí el que no vacía."
PASO_SOL[3]='./sonda >> registro.txt'
PASO_OK[3]="registro.txt tiene las 2 líneas de antes y abajo las 5 nuevas.
>> abrió el archivo para agregar al final, sin vaciarlo.
Si ponías >, el registro anterior se perdía sin aviso: bash lo vaciaba antes de que
./sonda escribiera nada. Red de seguridad para eso: set -o noclobber."
verificar_3() { check_contenido "registro.txt tiene lo anterior y después la salida nueva" registro.txt "$REGISTRO"$'\n'"$SONDA_OK"$'\n'; }

PASO_TXT[4]="Guardá TODO lo que imprime ./sonda (normal y errores) en todo.txt"
PASO_AYUDA[4]="Mandá stdout al archivo y después decí que el canal 2 vaya adonde va el 1. El
orden importa (teoría parte 3 y demo 2). Bash también tiene un atajo de dos
caracteres."
PASO_AYUDA2[4]="Bash procesa las redirecciones de izquierda a derecha. Primero enchufá la 1 en
todo.txt. Después, 2>&1 copia el destino ACTUAL de la 1 (que ya es todo.txt) a la 2.
Si lo escribís al revés, la copia se hace cuando la 1 todavía es la pantalla."
PASO_SOL[4]='./sonda > todo.txt 2>&1'
PASO_OK[4]="todo.txt tiene las 8 líneas, normales y errores.
> todo.txt mandó la 1 al archivo, y después 2>&1 copió ese destino a la 2. Las dos
mangueras, al mismo archivo.
&> todo.txt hace lo mismo en bash. Las dos formas son correctas; la primera funciona
en cualquier shell."
verificar_4() { check_conjunto "todo.txt tiene las 8 líneas (normales y errores)" todo.txt "$SONDA_OK"$'\n'"$SONDA_ERR"; }

PASO_TIPO[5]=respuesta
PASO_TXT[5]="Pensalo antes de probarlo: con  ./sonda 2>&1 > solo.txt , ¿qué termina en
solo.txt: la salida normal, los errores o las dos? Después comprobalo."
PASO_RESP[5]='normal|la normal|salida normal|la salida normal|stdout|solo la normal|solo la salida normal'
PASO_AYUDA[5]="Leé las redirecciones de izquierda a derecha: cuando bash procesa 2>&1, ¿adónde
apunta el canal 1 en ese momento?"
PASO_AYUDA2[5]="Seguí los dos pasos con un dibujo: al principio, 1 → pantalla y 2 → pantalla.
Paso 1, 2>&1: la 2 va adonde está la 1, o sea, la pantalla (no cambió nada). Paso 2,
> solo.txt: la 1 va al archivo. ¿Y la 2? Se quedó con lo que copió en el paso 1."
PASO_SOL[5]='{ ./sonda 2>&1 > solo.txt; } > /dev/null 2>&1; grep -q ERROR solo.txt && echo las dos || echo normal'
PASO_OK[5]="Solo la normal. 2>&1 copió el destino ACTUAL de la 1, que era la pantalla. Que
después la 1 se fuera a un archivo no cambió esa copia.
No es un 'atado': es una copia del momento. Por eso el orden de las redirecciones es
parte del comando, no un detalle.
Si dudás, preguntale al sistema: demo 6, con /proc/self/fd."

PASO_TXT[6]="Descartá los errores y contá cuántas líneas de salida normal produce ./sonda.
Guardá SOLO el número en cuenta.txt"
PASO_AYUDA[6]="Los errores van a /dev/null, la salida normal entra por un pipe a wc -l, y la
salida de wc va al archivo."
PASO_AYUDA2[6]="Tres mangueras para conectar, en una línea: la 2 de ./sonda al agujero negro
(2> /dev/null), la 1 de ./sonda al caño (|) que la lleva a la 0 de wc -l, y la 1 de
wc al archivo (> cuenta.txt). Cada redirección va pegada al comando cuya manguera
cambia."
PASO_SOL[6]='./sonda 2> /dev/null | wc -l > cuenta.txt'
PASO_OK[6]="cuenta.txt dice 5.
Tres redirecciones en una línea: 2> para descartar los errores de sonda, | para
encadenar, y > para guardar lo que imprimió wc.
Sin el 2> /dev/null los errores igual no se contaban (no entran al caño), pero te
ensuciaban la pantalla."
verificar_6() { check_numero "cuenta.txt tiene la cantidad de líneas normales" cuenta.txt 5; }

PASO_TXT[7]="Ahora al revés: contá cuántas líneas de ERROR produce ./sonda pasándolas por un
pipe, y guardá solo el número en cuenta-errores.txt"
PASO_AYUDA[7]="El pipe solo lleva stdout: para que los errores entren, tenés que mandar el canal
2 adonde va el 1 ANTES del |. Después, o descartás la salida normal, o te quedás solo
con las líneas que dicen ERROR (grep -c cuenta líneas que coinciden)."
PASO_AYUDA2[7]="bash arma el caño primero: la 1 de ./sonda ya apunta al pipe. Entonces 2>&1
copia ese destino a la 2 (los errores entran al caño), y DESPUÉS > /dev/null saca a
la 1 del caño. Al caño quedan solo los errores. Es el orden 'al revés' del paso 5,
usado a propósito."
PASO_SOL[7]='./sonda 2>&1 > /dev/null | wc -l > cuenta-errores.txt'
PASO_OK[7]="cuenta-errores.txt dice 3.
Acá el orden 2>&1 > /dev/null juega a favor: la 2 copió el destino de la 1 (el caño)
y después la 1 se fue a la basura. Por el caño viajaron solo los errores.
Otra solución, más simple de leer:  ./sonda 2>&1 | grep -c ERROR > cuenta-errores.txt"
verificar_7() { check_numero "cuenta-errores.txt tiene la cantidad de errores" cuenta-errores.txt 3; }

PASO_TXT[8]="Creá config.txt con un solo comando (un here-document), con estas tres líneas
EXACTAS:
    servidor=web01
    puerto=8080
    ruta=\$HOME
La tercera línea tiene que decir literalmente \$HOME (el texto, no tu carpeta)."
PASO_AYUDA[8]="cat > config.txt << PALABRA … PALABRA. Si la palabra de cierre va entre comillas,
bash no expande nada adentro (demo 4)."
PASO_AYUDA2[8]="bash junta las líneas hasta la palabra de cierre y se las da a cat por la manguera
0; cat las copia a su 1, que va a config.txt. Sin comillas en la palabra, bash
reemplazaría \$HOME por tu carpeta ANTES de dárselas a cat. Con la palabra entre
comillas simples ('EOF'), las deja literales."
PASO_SOL[8]="cat > config.txt <<'EOF'
servidor=web01
puerto=8080
ruta=\$HOME
EOF"
PASO_OK[8]="config.txt tiene las tres líneas, con \$HOME escrito tal cual.
Con <<'EOF' todo es literal. Sin las comillas, la tercera línea habría dicho
ruta=/home/alumno: bash la reemplazaba antes de que cat la viera.
Es la forma de escribir scripts o configuraciones que tienen \$ adentro."
verificar_8() { check_contenido "config.txt tiene las tres líneas exactas" config.txt $'servidor=web01\npuerto=8080\nruta=$HOME\n'; }

PASO_TIPO[9]=respuesta
PASO_TXT[9]="El error típico, por dentro. Corré estos dos comandos:
    cp registro.txt prueba.txt
    ls archivo-que-no-existe > prueba.txt
ls falla y no escribe nada. ¿Cuántas líneas tiene ahora prueba.txt? (un número)"
PASO_RESP[9]='0|cero|ninguna'
PASO_AYUDA[9]="Corrélos y contá con  wc -l prueba.txt . ¿Cuándo abrió bash prueba.txt: antes o
después de saber si ls iba a fallar?"
PASO_AYUDA2[9]="Bash aplica el > en el paso 2 del modelo: abre prueba.txt para escribir desde
cero (lo vacía). Recién en el paso 3 arranca ls, que falla y no escribe nada en su
manguera 1. El archivo ya estaba vacío."
PASO_SOL[9]='cp registro.txt prueba.txt; ls archivo-que-no-existe > prueba.txt 2>/dev/null; wc -l < prueba.txt'
PASO_OK[9]="Cero: prueba.txt quedó vacío aunque ls no escribió nada.
Bash lo vació al aplicar el >, ANTES de arrancar ls. Cuando ls falló, ya no había
vuelta atrás.
Por eso > con un archivo importante es peligroso: si el comando falla, perdés lo que
había. Para agregar, >>; como red de seguridad, set -o noclobber."

cierre() {
    cat <<'EOF'
  1. ¿Por qué con  ./sonda > f  seguís viendo errores en la pantalla?
  2. ¿Por qué  cmd > f 2>&1  y  cmd 2>&1 > f  hacen cosas distintas?
  3. ¿Qué pasa con los errores en un pipe? ¿Cómo hacés que entren?
  4. ¿Qué diferencia hay entre  <<EOF  y  <<'EOF' ?
  5. ¿Por qué  ls no-existe > registro.txt  deja registro.txt vacío?
EOF
}
