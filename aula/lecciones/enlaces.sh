# Lección del Aula · inodos y enlaces (desbloquea el átomo "enlaces")
LECCION_ID=enlaces
LECCION_TITULO="Inodos, enlaces duros y simbólicos"
LECCION_ATOMO=enlaces
LECCION_MINUTOS=30
LECCION_COMANDOS="ln stat ls readlink find"

teoria() {
    cat <<'EOF'
Un archivo en Linux son dos cosas separadas:
  · el INODO: los datos y los metadatos (tamaño, dueño, permisos, fechas). Tiene un número.
  · el NOMBRE: una entrada en una carpeta que dice "este nombre → inodo número 1234".

  ls -i ARCHIVO          muestra el número de inodo
  ls -l                  la 2.ª columna es la cantidad de NOMBRES que apuntan a ese inodo
  stat -c '%i %h %n' A   inodo, cantidad de enlaces y nombre, a medida

ENLACE DURO:  ln ORIGEN NOMBRE_NUEVO
  Otro nombre para el MISMO inodo. No hay "original" y "copia": los dos son iguales.
  Si borrás uno, el otro sigue con los datos. Los datos se liberan recién cuando el
  contador de enlaces llega a 0. No funciona con carpetas ni entre discos distintos.

ENLACE SIMBÓLICO:  ln -s DESTINO NOMBRE_DEL_ENLACE
  Un archivo chiquito que guarda una RUTA (como un acceso directo). Si el destino se
  borra o se mueve, el enlace queda ROTO. Puede apuntar a carpetas y a otros discos.
  ⚠ Una ruta relativa se resuelve desde la carpeta donde está el ENLACE, no desde
  donde estabas vos al crearlo.  ln -sr  calcula la ruta relativa correcta por vos.

COPIA (cp): otro inodo con el mismo contenido. Mismo contenido ≠ mismo archivo.

Herramientas para investigar:
  readlink ENLACE        la ruta que guarda el enlace;  readlink -f  la ruta final absoluta
  find . -samefile A     todos los nombres del mismo inodo que A
  find . -inum N         los nombres del inodo número N
  find . -xtype l        los enlaces simbólicos ROTOS
  ln -sf NUEVO ENLACE    reemplaza un enlace que ya existe

Dónde leerlo:  man ln  →  /-s,  /-r  (relative),  /-f
               man find → /-samefile,  /-xtype      man stat → /%i
EOF
}

preparar() {
    mkdir -p datos otra .respaldo
    printf 'informe trimestral\nventas: 1500\n' > datos/informe.txt
    printf '[app]\npuerto=8080\n' > datos/config.ini
    cp datos/informe.txt datos/copia.txt
    ln datos/config.ini .respaldo/cfg.bak
}

DEMO_TIT[1]="el inodo y el contador de enlaces"
DEMO_CMD[1]='ls -li datos/'
DEMO_TXT[1]="La primera columna es el inodo. La que está después de los permisos es la cantidad de
nombres: config.ini tiene 2 (hay otro nombre escondido en el sandbox)."

DEMO_TIT[2]="un enlace duro comparte los datos"
DEMO_CMD[2]='ln datos/informe.txt duro.txt
stat -c "%i %h %n" datos/informe.txt duro.txt
echo "línea agregada por duro.txt" >> duro.txt
tail -n 1 datos/informe.txt'
DEMO_TXT[2]="Mismo inodo y 2 enlaces. Lo que escribiste por un nombre aparece por el otro: son el
mismo archivo."

DEMO_TIT[3]="el simbólico relativo que nace roto"
DEMO_CMD[3]='ln -s datos/informe.txt otra/mal
ls -l otra/mal
cat otra/mal'
DEMO_TXT[3]="El enlace guarda el texto 'datos/informe.txt' y lo resuelve desde otra/, o sea
otra/datos/informe.txt, que no existe. Está roto desde que nació."

DEMO_TIT[4]="dos formas de hacerlo bien"
DEMO_CMD[4]='ln -s ../datos/informe.txt otra/bien
ln -sr datos/config.ini otra/cfg
ls -l otra/
cat otra/bien'
DEMO_TXT[4]="Con ../ la ruta es relativa a otra/. Con -r, ln calcula esa ruta por vos."

DEMO_TIT[5]="buscar nombres del mismo inodo y enlaces rotos"
DEMO_CMD[5]='find . -samefile datos/config.ini
ln -s no-existe roto
find . -xtype l'
DEMO_TXT[5]="-samefile encontró los dos nombres de config.ini. -xtype l encuentra los simbólicos
cuyo destino no existe."

PASO_TIPO[1]=respuesta
PASO_TXT[1]="¿Qué número de inodo tiene datos/informe.txt?"
PASO_RESP[1]='@stat -c %i datos/informe.txt'
PASO_AYUDA[1]="ls tiene una opción que muestra el número de inodo de cada archivo (mirá la teoría),
y stat lo puede imprimir solo con un formato."
PASO_SOL[1]='stat -c %i datos/informe.txt'
PASO_OK[1]="Ese número es la identidad real del archivo. El nombre es solo una etiqueta que apunta a él."

PASO_TXT[2]="Creá un enlace DURO llamado datos/espejo.txt que sea otro nombre de datos/informe.txt"
PASO_AYUDA[2]="ln sin opciones crea enlaces duros: ln EXISTENTE NOMBRE_NUEVO."
PASO_SOL[2]='ln datos/informe.txt datos/espejo.txt'
PASO_OK[2]="Ahora el inodo tiene dos nombres. Ninguno es 'el original'."
verificar_2() {
    if [ -L datos/espejo.txt ]; then fail "datos/espejo.txt es un enlace duro" "un enlace duro" "un enlace simbólico"; return; fi
    check_existe "existe datos/espejo.txt" datos/espejo.txt f
    [ -f datos/espejo.txt ] && check_eq "comparte el inodo de informe.txt" "$(stat -c %i datos/informe.txt)" "$(stat -c %i datos/espejo.txt)"
}

PASO_TIPO[3]=respuesta
PASO_TXT[3]="¿Cuántos enlaces (nombres) tiene ahora el inodo de datos/informe.txt?"
PASO_RESP[3]='2'
PASO_AYUDA[3]="Es la segunda columna de ls -l, o el formato %h de stat."
PASO_SOL[3]='stat -c %h datos/informe.txt'
PASO_OK[3]="informe.txt y espejo.txt. Cuando ese número llegue a 0, recién ahí se liberan los datos."

PASO_TIPO[4]=respuesta
PASO_TXT[4]="datos/copia.txt tiene exactamente el mismo contenido que datos/informe.txt.
¿Es el mismo archivo (el mismo inodo)? Respondé si o no."
PASO_RESP[4]='no'
PASO_AYUDA[4]="Compará los números de inodo de los dos, con ls -i o con stat."
PASO_SOL[4]='[ "$(stat -c %i datos/copia.txt)" = "$(stat -c %i datos/informe.txt)" ] && echo si || echo no'
PASO_OK[4]="copia.txt se hizo con cp: otro inodo con el mismo contenido. Si cambiás uno, el otro no se entera."

PASO_TXT[5]="Creá en la raíz del sandbox un enlace SIMBÓLICO llamado atajo-config que apunte a
datos/config.ini (y que funcione)."
PASO_AYUDA[5]="ln con la opción de simbólico: ln -s DESTINO NOMBRE_DEL_ENLACE. Como el enlace va a
estar en la raíz del sandbox, la ruta datos/config.ini se resuelve bien desde ahí."
PASO_SOL[5]='ln -s datos/config.ini atajo-config'
PASO_OK[5]="Mirá ls -l atajo-config: la flecha muestra la ruta que guarda el enlace."
verificar_5() {
    check_existe "atajo-config es un enlace simbólico" atajo-config l
    [ -L atajo-config ] || return 0
    if [ -e atajo-config ]; then pass "el enlace funciona (no está roto)"; else fail "el enlace funciona" "que lleve a datos/config.ini" "está roto"; fi
    check_eq "apunta a datos/config.ini" "$(readlink -f datos/config.ini)" "$(readlink -f atajo-config)"
}

PASO_TXT[6]="Creá DENTRO de la carpeta otra/ un enlace simbólico llamado informe que apunte a
datos/informe.txt, y que funcione (no puede quedar roto)."
PASO_AYUDA[6]="Acá está la trampa del demo 3: la ruta del enlace se resuelve desde otra/. O escribís
la ruta como se ve desde otra/ (subiendo un nivel con ..), o le pedís a ln que la
calcule con la opción -r."
PASO_SOL[6]='ln -sr datos/informe.txt otra/informe'
PASO_OK[6]="Con -r, ln guardó la ruta ../datos/informe.txt. Fijate con ls -l otra/."
verificar_6() {
    check_existe "otra/informe es un enlace simbólico" otra/informe l
    [ -L otra/informe ] || return 0
    if [ -e otra/informe ]; then pass "el enlace funciona"; else fail "el enlace funciona" "que lleve a datos/informe.txt" "está roto (¿desde dónde se resuelve la ruta?)"; fi
    check_eq "apunta a datos/informe.txt" "$(readlink -f datos/informe.txt)" "$(readlink -f otra/informe)"
}

PASO_TIPO[7]=respuesta
PASO_TXT[7]="¿A qué ruta ABSOLUTA lleva, al final, el enlace otra/informe?"
PASO_RESP[7]='@readlink -f datos/informe.txt'
PASO_AYUDA[7]="readlink muestra la ruta que guarda el enlace; con una opción la resuelve hasta la ruta
final y absoluta (mirá la teoría o man readlink)."
PASO_SOL[7]='readlink -f otra/informe'
PASO_OK[7]="readlink -f sigue todos los enlaces hasta el archivo real. realpath hace lo mismo."

PASO_TXT[8]="Borrá datos/informe.txt"
PASO_AYUDA[8]="Con rm. Después mirá qué pasó con espejo.txt (cat) y con otra/informe (ls -l, cat)."
PASO_SOL[8]='rm datos/informe.txt'
PASO_OK[8]="espejo.txt sigue teniendo los datos (era otro nombre del mismo inodo), pero otra/informe
quedó ROTO: guardaba la ruta a un nombre que ya no existe."
verificar_8() {
    check_falta "datos/informe.txt ya no existe" datos/informe.txt
    if grep -q 'ventas: 1500' datos/espejo.txt 2>/dev/null; then pass "datos/espejo.txt conserva los datos"
    else fail "datos/espejo.txt conserva los datos" "el contenido del informe" "no está o cambió"; fi
}

PASO_TXT[9]="Guardá en rotos.txt la lista de enlaces simbólicos ROTOS que hay en todo el sandbox,
uno por línea."
PASO_AYUDA[9]="find tiene un test para enlaces simbólicos cuyo destino no existe (está en la teoría).
Redirigí su salida a rotos.txt con >."
PASO_SOL[9]='find . -xtype l > rotos.txt'
PASO_OK[9]="-type l encuentra todos los simbólicos; -xtype l mira el tipo del DESTINO, y un destino
que no existe sigue siendo 'l': por eso encuentra solo los rotos."
verificar_9() {
    check_conjunto "rotos.txt tiene los enlaces rotos" rotos.txt "otra/informe"
}

PASO_TXT[10]="Arreglá el enlace roto: que otra/informe apunte ahora a datos/espejo.txt"
PASO_AYUDA[10]="ln -s no pisa un enlace existente, salvo que le agregues la opción de forzar. No te
olvides de que la ruta se resuelve desde otra/."
PASO_SOL[10]='ln -sfr datos/espejo.txt otra/informe'
PASO_OK[10]="-f reemplazó el enlace viejo, -r calculó la ruta relativa. Ya no hay enlaces rotos."
verificar_10() {
    check_existe "otra/informe es un enlace simbólico" otra/informe l
    [ -L otra/informe ] || return 0
    if [ -e otra/informe ]; then pass "el enlace funciona"; else fail "el enlace funciona" "que lleve a datos/espejo.txt" "sigue roto"; fi
    check_eq "apunta a datos/espejo.txt" "$(readlink -f datos/espejo.txt)" "$(readlink -f otra/informe)"
}

PASO_TIPO[11]=respuesta
PASO_TXT[11]="datos/config.ini tiene DOS nombres: alguien dejó otro enlace duro escondido en el
sandbox. ¿Cuál es la ruta de ese otro nombre?"
PASO_RESP[11]='.respaldo/cfg.bak'
PASO_AYUDA[11]="find puede buscar todos los nombres de un mismo inodo (mirá la teoría). Ojo: está en
una carpeta oculta, y find sí ve las carpetas ocultas."
PASO_SOL[11]='find . -samefile datos/config.ini ! -path ./datos/config.ini'
PASO_OK[11]="Así se encuentra 'el otro nombre' de un archivo. Útil cuando borrás algo y el disco no libera espacio."

cierre() {
    cat <<'EOF'
  1. Si borrás el "original" de un enlace duro, ¿qué pasa con el otro nombre? ¿Y si era simbólico?
  2. ¿Por qué  ln -s datos/informe.txt otra/informe  queda roto? ¿Desde dónde se resuelve la ruta?
  3. ¿Qué te dice el número de la segunda columna de ls -l?
  4. Dos archivos tienen el mismo contenido. ¿Cómo sabés si son el mismo archivo o una copia?
EOF
}
