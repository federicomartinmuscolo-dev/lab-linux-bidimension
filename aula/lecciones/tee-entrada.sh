# Lección del Aula · tee y la entrada estándar (desbloquea el átomo "tee-entrada")
LECCION_ID=tee-entrada
LECCION_TITULO="tee y la entrada estándar: < <<< <<"
LECCION_ATOMO=tee-entrada
LECCION_MINUTOS=30
LECCION_COMANDOS="tee < <<< << grep"

SONDA_OUT='OK disco
WARN memoria al 85%
OK red
OK usuarios'
PALABRAS='servidor
base de datos
copia de seguridad'
BITACORA='lunes: instalé nginx
martes: renové el certificado'
HISTORICO='== chequeos anteriores =='

teoria() {
    cat <<'EOF'
La lección anterior fue sobre la SALIDA. Esta es sobre dos cosas que faltan:

1) tee: guardar Y ver al mismo tiempo
   Con > la salida se va al archivo y deja de verse. tee es una "T" de cañería: copia
   lo que le entra a la pantalla (stdout) Y a uno o más archivos.

     cmd | tee archivo          ves la salida y queda guardada (trunca el archivo)
     cmd | tee -a archivo       igual, pero AGREGA al final
     cmd | tee a.txt b.txt      a varios archivos a la vez
     cmd | tee log | grep OK    guarda todo y sigue la cadena con lo mismo

   Truco de sysadmin:  echo "linea" | sudo tee -a /etc/archivo
   (sudo echo "linea" >> /etc/archivo  NO funciona: la redirección la hace TU shell,
   sin permisos de root, antes de que sudo corra.)

2) La entrada estándar (stdin, canal 0)
   Muchos programas leen de stdin si no les das un archivo, y algunos SOLO leen de
   stdin. Tres formas de llenarla sin teclado:

     cmd < archivo              el contenido del archivo entra por stdin
     cmd <<< "texto"            here-string: ese texto (más un salto de línea)
     cmd << EOF                 here-document: varias líneas, hasta EOF
     …
     EOF

   cat archivo | cmd  también funciona, pero suma un proceso al divino botón (el
   famoso "uso inútil de cat"). Con < el programa ni se entera de cómo se llama el
   archivo: solo ve datos que llegan.

Dónde leerlo:  man tee  →  /-a
               man bash →  /Here Strings   y   /Here Documents   y   /Redirecting Input
EOF
}

preparar() {
    {
        echo '#!/usr/bin/env bash'
        echo 'echo "OK disco"'
        echo 'echo "WARN memoria al 85%"'
        echo 'echo "OK red"'
        echo 'echo "ERROR servicio de correo caído" >&2'
        echo 'echo "OK usuarios"'
    } > sonda
    {
        echo '#!/usr/bin/env bash'
        echo '# mayus: pasa a mayúsculas lo que le llega por la ENTRADA ESTÁNDAR. No acepta archivos.'
        echo 'if [ $# -gt 0 ]; then echo "mayus: no acepto archivos; solo leo de la entrada estándar" >&2; exit 1; fi'
        echo "tr '[:lower:]' '[:upper:]'"
    } > mayus
    chmod +x sonda mayus
    printf '%s\n' "$PALABRAS" > palabras.txt
    printf '%s\n' "$BITACORA" > bitacora.txt
    printf '%s\n' "$HISTORICO" > historico.log
}

DEMO_TIT[1]="tee: ver y guardar"
DEMO_CMD[1]='ls | tee copia.txt
cat copia.txt'
DEMO_TXT[1]="La lista salió en pantalla y además quedó en copia.txt."

DEMO_TIT[2]="tee pisa, tee -a agrega"
DEMO_CMD[2]='echo uno | tee f.txt
echo dos | tee f.txt
cat f.txt
echo tres | tee -a f.txt
cat f.txt'
DEMO_TXT[2]="Igual que > y >>: sin -a, tee vacía el archivo antes de escribir."

DEMO_TIT[3]="un programa que solo lee de stdin"
DEMO_CMD[3]='./mayus palabras.txt
./mayus < palabras.txt
cat palabras.txt | ./mayus'
DEMO_TXT[3]="mayus rechaza el nombre de archivo. Con < o con un pipe le llega el contenido por stdin."

DEMO_TIT[4]="here-string: comillas dobles y simples"
DEMO_CMD[4]='./mayus <<< "mi carpeta es $HOME"
./mayus <<< '"'"'mi carpeta es $HOME'"'"''
DEMO_TXT[4]="<<< manda una sola línea. Las reglas de comillas son las de siempre: dobles expanden, simples no."

DEMO_TIT[5]="here-document a un programa"
DEMO_UNO[5]=1
DEMO_CMD[5]='./mayus <<EOF
primera línea
segunda línea
EOF'
DEMO_TXT[5]="Todas las líneas hasta EOF entran por stdin. La palabra de cierre tiene que estar sola en su línea."

PASO_TXT[1]="Mostrá en pantalla la lista larga de archivos del sandbox (ls -l) y, A LA VEZ,
guardala en listado.txt"
PASO_AYUDA[1]="Con > la verías solo en el archivo. Pasale la salida de ls -l a un programa que la
copie a la pantalla y a un archivo."
PASO_SOL[1]='ls -l | tee listado.txt'
PASO_OK[1]="tee no cambia lo que pasa: lo copia. Por eso podés ponerlo en el medio de cualquier cadena."
verificar_1() {
    if grep -q 'palabras.txt' listado.txt 2>/dev/null; then pass "listado.txt tiene el listado"; else fail "listado.txt tiene el listado" "la salida de ls -l" "$( [ -f listado.txt ] && echo 'otro contenido' || echo 'no existe')"; fi
    if usado '\|[[:space:]]*tee([[:space:]]+-[a-z]+)*[[:space:]]+listado'; then pass "usaste tee para verlo y guardarlo a la vez"; else fail "usaste tee para verlo y guardarlo a la vez" "un comando con | tee" "no lo veo en tu historial"; fi
}

PASO_TXT[2]="Agregá la fecha y hora de ahora (el comando date) al FINAL de bitacora.txt, viéndola
también en pantalla, sin perder lo que bitacora.txt ya tiene."
PASO_AYUDA[2]="tee, como >, vacía el archivo antes de escribir. Tiene una opción para agregar (demo 2)."
PASO_SOL[2]='date | tee -a bitacora.txt'
PASO_OK[2]="tee -a es el >> de tee. Es la forma típica de ir sumando líneas a un log mientras mirás."
verificar_2() {
    local n; n=$(grep -c '' bitacora.txt 2>/dev/null)
    check_eq "bitacora.txt conserva sus 2 líneas y tiene 1 más" 3 "${n:-0}"
    check_eq "las líneas viejas siguen arriba" "$BITACORA" "$(head -n 2 bitacora.txt 2>/dev/null)"
    if usado 'tee +(-[a-z]*a[a-z]* +)*bitacora|tee +--append'; then pass "lo agregaste con tee"; else fail "lo agregaste con tee" "un comando con | tee y la opción de agregar" "no lo veo en tu historial"; fi
}

PASO_TXT[3]="Guardá la salida NORMAL de ./sonda en a.txt y en b.txt a la vez, con un solo comando."
PASO_AYUDA[3]="tee acepta varios archivos. Si no querés ver los errores, mandalos a /dev/null."
PASO_SOL[3]='./sonda 2> /dev/null | tee a.txt b.txt'
PASO_OK[3]="Un tee, dos copias. Si además no querés verla en pantalla: … | tee a.txt b.txt > /dev/null"
verificar_3() {
    check_contenido "a.txt tiene la salida normal" a.txt "$SONDA_OUT"$'\n'
    check_contenido "b.txt tiene la salida normal" b.txt "$SONDA_OUT"$'\n'
}

PASO_TIPO[4]=respuesta
PASO_TXT[4]="Si corrés  ./sonda | tee log.txt , ¿la línea de ERROR queda guardada en log.txt? (si o no)"
PASO_RESP[4]='no'
PASO_AYUDA[4]="Probalo y mirá log.txt. Pensá qué canal viaja por el pipe (lección anterior)."
PASO_SOL[4]='{ ./sonda | tee log.txt; } > /dev/null 2>&1; grep -q ERROR log.txt && echo si || echo no'
PASO_OK[4]="El pipe lleva solo stdout, así que tee nunca vio el error. Para guardarlo: ./sonda 2>&1 | tee log.txt"

PASO_TXT[5]="./mayus pasa texto a mayúsculas, pero NO acepta archivos como argumento (probalo).
Pasale palabras.txt con una redirección de ENTRADA y guardá el resultado en MAYUS.txt"
PASO_AYUDA[5]="< archivo conecta el archivo al stdin del programa. Y la salida la guardás con >,
como siempre. Las dos redirecciones van en el mismo comando."
PASO_SOL[5]='./mayus < palabras.txt > MAYUS.txt'
PASO_OK[5]="< y > juntas: entra por un lado, sale por el otro. mayus nunca supo cómo se llamaba el archivo."
verificar_5() { check_contenido "MAYUS.txt tiene palabras.txt en mayúsculas" MAYUS.txt "$(tr '[:lower:]' '[:upper:]' <<< "$PALABRAS")"$'\n'; }

PASO_TXT[6]="Pasale a ./mayus el texto  hola mundo  SIN crear archivos y sin echo ni pipe, y guardá
el resultado en saludo.txt"
PASO_AYUDA[6]="Hay una redirección de entrada que recibe un texto directamente (here-string): <<< "
PASO_SOL[6]='./mayus <<< "hola mundo" > saludo.txt'
PASO_OK[6]="<<< es ideal para pasarle a un programa el valor de una variable: cmd <<< \"\$texto\""
verificar_6() {
    check_contenido "saludo.txt dice HOLA MUNDO" saludo.txt $'HOLA MUNDO\n'
    if usado '<<<'; then pass "usaste un here-string"; else fail "usaste un here-string" "un comando con <<<" "no lo veo en tu historial"; fi
}

PASO_TXT[7]="Pasale a ./mayus tres líneas (uno, dos y tres, una por línea) con un HERE-DOCUMENT y
guardá el resultado en lista.txt"
PASO_AYUDA[7]="./mayus > lista.txt << FIN, después las líneas, y FIN solo en la última línea (demo 5)."
PASO_SOL[7]="./mayus > lista.txt <<'EOF'
uno
dos
tres
EOF"
PASO_OK[7]="Here-doc para varias líneas, here-string para una. Las dos alimentan stdin."
verificar_7() {
    check_contenido "lista.txt tiene UNO, DOS y TRES" lista.txt $'UNO\nDOS\nTRES\n'
    if usado "(^|[^<])<<-?[[:space:]]*['\"]?[A-Za-z_]"; then pass "usaste un here-document"; else fail "usaste un here-document" "un comando con << PALABRA" "no lo veo en tu historial"; fi
}

PASO_TXT[8]="En UN solo comando: corré ./sonda (sin los errores), AGREGÁ su salida a historico.log y
guardá en ultima.txt solo las líneas que dicen OK."
PASO_AYUDA[8]="tee puede estar en el medio de la cadena: guarda una copia y deja pasar todo al
siguiente comando, que puede ser un grep."
PASO_SOL[8]='./sonda 2> /dev/null | tee -a historico.log | grep OK > ultima.txt'
PASO_OK[8]="Así se arma un log de todo y, a la vez, un resumen filtrado."
verificar_8() {
    check_contenido "historico.log tiene lo anterior y la salida nueva" historico.log "$HISTORICO"$'\n'"$SONDA_OUT"$'\n'
    check_contenido "ultima.txt tiene solo las líneas OK" ultima.txt "$(grep OK <<< "$SONDA_OUT")"$'\n'
}

PASO_TIPO[9]=respuesta
PASO_TXT[9]="Última, de concepto: en  sudo echo hola >> /etc/archivo  la escritura falla por falta de
permisos. ¿Quién abre /etc/archivo para escribir: sudo o tu shell?"
PASO_RESP[9]='shell|el shell|la shell|tu shell|mi shell|bash|el bash'
PASO_AYUDA[9]="Las redirecciones las prepara bash ANTES de ejecutar el comando (y el comando es sudo)."
PASO_SOL[9]='echo shell   # la redirección la hace tu shell, como tu usuario; sudo solo eleva a echo'
PASO_OK[9]="Por eso se usa  echo hola | sudo tee -a /etc/archivo : el que abre el archivo es tee, y tee corre como root."

cierre() {
    cat <<'EOF'
  1. ¿Qué hace tee que no hace > ? ¿Y qué agrega -a?
  2. ¿Por qué  ./sonda | tee log  no guarda los errores?
  3. ¿Qué diferencia hay entre  cmd < archivo ,  cmd <<< "texto"  y  cmd << EOF ?
  4. ¿Por qué  echo x | sudo tee -a /etc/f  funciona y  sudo echo x >> /etc/f  no?
EOF
}
