# Lección del Aula · tee y la entrada estándar (desbloquea el átomo "tee-entrada")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
LECCION_ID=tee-entrada
LECCION_VERSION=2
LECCION_TITULO="tee y la entrada estándar: < <<< <<"
LECCION_ATOMO=tee-entrada
LECCION_MINUTOS=45
LECCION_COMANDOS="tee < <<< << grep sudo"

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

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: cada programa tiene tres mangueras"
teoria_1() {
    cat <<'EOF'
Todo lo de hoy se apoya en una sola idea de la lección de redirecciones. Vale la pena
tenerla clara.

Cada programa que corre tiene TRES canales numerados (descriptores de archivo).
Pensalos como tres mangueras enchufadas al programa:

                     ┌────────────┐
   0  stdin   ─────► │            │ ─────►  1  stdout   lo que el programa "dice"
   lo que le entra   │  programa  │
                     │            │ ─────►  2  stderr   sus quejas: errores, avisos
                     └────────────┘

Si no tocás nada, las tres van a la terminal: la 0 viene del teclado y la 1 y la 2
van a la pantalla. Por eso la salida normal y los errores se ven mezclados.

¿Quién enchufa las mangueras? EL SHELL, no el programa. Cuando apretás Enter, bash:

   1. lee la línea entera y arma los pipes ( | )
   2. aplica las redirecciones ( <  >  >>  2>  2>&1 ), de izquierda a derecha
   3. recién ahí arranca el programa, con las mangueras ya conectadas

El programa no se entera de nada: escribe en "su 1" y lee de "su 0", sin saber si
del otro lado hay una pantalla, un archivo u otro programa.

   ► Las redirecciones las hace bash, ANTES de que arranque el comando,
     y con TUS permisos.

Guardá esa frase: explica el 90 % de lo raro que te va a pasar hoy.

Una consecuencia que al principio sorprende: cada manguera va a UN solo lugar.
Si en la misma línea le pedís a stdout que vaya a un archivo Y a un pipe, no se
reparte: gana la redirección (bash la aplica después de armar el pipe) y el pipe
queda vacío. Para mandar lo mismo a dos lugares hace falta otra pieza: tee.

Para verlo con tus ojos, sin creerme:  aula demo 1  te muestra adónde apunta cada
manguera de un programa de verdad, antes y después de redirigir.
EOF
}

TEORIA_TIT[2]="tee: la T de la cañería"
teoria_2() {
    cat <<'EOF'
El problema: querés GUARDAR la salida de un comando y, a la vez, VERLA o seguir
procesándola. Con > no se puede: la manguera va al archivo y ahí termina el viaje.

   cmd > log          cmd ══════►  🪣 log           (no ves nada, no sigue nada)

tee es una pieza de plomería con forma de T (de ahí el nombre): lo que le entra por
stdin lo copia a uno o más archivos Y lo deja salir por stdout, igualito, para que
siga su camino.

   cmd | tee log      cmd ══► tee ══════►  pantalla
                               ║
                               ╚═══════►  🪣 log

   cmd | tee log | grep OK
                      cmd ══► tee ══► grep OK ══►  pantalla  (solo los OK)
                               ║
                               ╚═══════►  🪣 log  (TODO, sin filtrar)

tee no cambia nada de lo que pasa: copia. Por eso lo podés meter en el medio de
cualquier cadena sin romperla.

Las opciones que vas a usar:

   cmd | tee f.txt                vacía f.txt y escribe            (como >)
   cmd | tee -a f.txt             agrega al final, sin vaciar      (como >>)
   cmd | tee a.txt b.txt          la misma copia en dos archivos
   cmd | tee f.txt > /dev/null    guarda sin mostrar (tirás la salida de tee)

Ejemplo real:

   $ printf 'OK disco\nWARN memoria\n' | tee chequeo.txt | grep OK
   OK disco                      ← lo que pasó el filtro
   $ cat chequeo.txt
   OK disco                      ← tee guardó las dos líneas
   WARN memoria

El error clásico, el que vas a ver en el paso 9:

   ./sonda >> historico.log | grep OK > ultima.txt       ✘ ultima.txt queda VACÍO

   bash arma el pipe y después aplica el >>, que DESCONECTA stdout del pipe y lo
   enchufa al archivo. Todo va a historico.log y a grep le llega un caño vacío.
   La manguera es una sola: si querés las dos cosas, la T la pone tee.

   ./sonda | tee -a historico.log | grep OK > ultima.txt  ✔

Ojo: tee solo ve lo que le llega por el pipe, y el pipe lleva solo la manguera 1.
Los errores (la 2) siguen yendo a la pantalla sin pasar por tee: no quedan en el log.
Si los querés guardar, mandalos al mismo caño:

   ./sonda 2>&1 | tee log.txt

El 2>&1 va ANTES del | y funciona igual, porque bash conecta el pipe primero: cuando
aplica 2>&1 ("la 2 va adonde va la 1"), la 1 ya apunta al pipe.

Los demos 2, 3 y 4 muestran todo esto funcionando, el error clásico incluido.
EOF
}

TEORIA_TIT[3]="¿Quién abre el archivo? sudo y tee"
teoria_3() {
    cat <<'EOF'
Ahora, lo que hace famoso a tee entre los sysadmins.

Querés agregar una línea a un archivo de /etc, que solo root puede escribir:

   sudo echo "nueva línea" >> /etc/archivo          ✘ Permission denied

¿Por qué, si pusiste sudo? Seguí lo que hace bash (parte 1):

   1. ve ">> /etc/archivo" y trata de abrirlo para escribir  ← lo hace bash, COMO VOS
   2. no tenés permiso: Permission denied
   3. el comando (sudo) nunca arranca

Una analogía: vos sos un empleado sin llave de la bóveda (/etc) y sudo es llamar al
gerente, que sí la tiene. Con >> le pedís al gerente que diga la línea, pero la
puerta de la bóveda la abrís VOS, y la abrís antes de llamarlo. Está cerrada.

   ► sudo eleva al COMANDO. La redirección no es parte del comando: es de bash.

La salida es que el archivo lo abra un programa que corre como root. Ese es tee:

   echo "nueva línea" | sudo tee -a /etc/archivo     ✔

   1. bash arma el pipe entre echo y sudo (para eso no hace falta ningún permiso)
   2. sudo arranca a tee como root
   3. tee recibe /etc/archivo como ARGUMENTO y lo abre él mismo, siendo root

La regla, para siempre:

   cmd > /etc/f    redirección   lo abre BASH, antes del comando   con TUS permisos
   cmd /etc/f      argumento     lo abre EL COMANDO                con los suyos

tee convierte "escribir en un archivo" de algo que hace bash (una redirección) en
algo que hace el comando (un argumento). Y al comando sí lo podés elevar con sudo.

Detalles útiles:
   - tee igual muestra la línea en pantalla. Si molesta:
         echo "x" | sudo tee -a /etc/f > /dev/null
   - La otra forma: darle la redirección a un shell que ya sea root.
         sudo sh -c 'echo "x" >> /etc/f'
   - La prueba de que bash falla ANTES de sudo: corré  sudo -k  (sudo olvida tu
     contraseña) y después  sudo echo hola > /etc/prueba . Da Permission denied y
     NO te pide la contraseña: sudo ni llegó a arrancar.

Sin sudo también se ve quién abre el archivo:  aula demo 5 . El error de la
redirección lo firma bash ("bash: …"), y el de tee no. Y vas a ver algo más: un
archivo creado por una redirección aunque el comando haya fallado.
EOF
}

TEORIA_TIT[4]="La entrada estándar: tres formas de llenarla"
teoria_4() {
    cat <<'EOF'
Hasta acá todo fue sobre la SALIDA. Ahora la manguera 0, stdin: lo que le entra.

Muchos programas, si no les das un archivo, leen de stdin: cat, grep, sort, wc. Y
algunos SOLO leen de stdin y no aceptan nombres de archivo. El clásico es tr:

   $ tr a-z A-Z palabras.txt
   tr: operando adicional 'palabras.txt'           ← no acepta archivos

Tres formas de llenar stdin sin el teclado:

1) cmd < archivo          el archivo entra por stdin

   bash abre el archivo y lo enchufa en la manguera 0. El programa no sabe cómo se
   llama: solo ve datos que llegan. Se nota con wc:

   $ wc -l palabras.txt              $ wc -l < palabras.txt
   3 palabras.txt                    3                  ← no sabe el nombre

   cat archivo | cmd  hace lo mismo, pero suma un proceso al divino botón (el
   famoso "uso inútil de cat").

2) cmd <<< "texto"        here-string: UNA línea de texto, sin archivo

   $ tr a-z A-Z <<< "hola mundo"
   HOLA MUNDO

   Dos cosas que muerden:
   - Las comillas valen como siempre: "…" reemplaza $variables y $(comandos), y
     '…' no toca nada.        tr a-z A-Z <<< "$USER"   →  FEEDER
   - Bash le agrega un salto de línea al final:
         $ wc -c <<< "hola"          →  5      (h o l a \n)
         $ printf 'hola' | wc -c     →  4
     Casi nunca importa. Con un hash o un base64, sí (lección de binarios).

3) cmd << EOF … EOF       here-document: VARIAS líneas, hasta la palabra de cierre

   $ tr a-z A-Z << EOF
   > primera línea                    ← el > es bash pidiendo la línea siguiente
   > segunda línea
   > EOF
   PRIMERA LÍNEA
   SEGUNDA LÍNEA

   - EOF no es mágica: es la palabra que elegís (FIN, END…). La de cierre tiene que
     estar SOLA en su línea y pegada al margen. Con un espacio adelante, bash no la
     reconoce y sigue leyendo hasta el final.
   - << EOF reemplaza variables y comandos adentro; << 'EOF' (con comillas) deja
     todo literal. Es la misma regla de las comillas simples.
   - El uso más común: escribir un archivo de configuración desde un script.
         cat > app.conf << 'EOF'
         puerto=8080
         EOF

Resumen:   < archivo  → un archivo   ·   <<< "texto"  → una línea
           << EOF     → varias líneas.  Los tres llenan la misma manguera: la 0.

Demos 6 a 9: un programa que solo lee stdin, el nombre que wc no ve, el salto de
línea extra del here-string y un here-document con y sin comillas.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen con estos temas, y POR QUÉ pasan:

  ✘ cmd >> log | grep X > r.txt
    r.txt queda vacío. La manguera 1 se fue al archivo y al pipe no le quedó nada.
    → cmd | tee -a log | grep X > r.txt

  ✘ cmd | tee log            (y esperás ver los errores en log)
    No están: el pipe lleva solo stdout.
    → cmd 2>&1 | tee log

  ✘ cmd | tee log            (todos los días, para juntar el historial)
    Cada corrida borra la anterior: tee sin -a vacía el archivo, como >.
    → cmd | tee -a log

  ✘ sudo echo x >> /etc/f
    Permission denied: la redirección la hace bash, como vos, antes de sudo.
    → echo x | sudo tee -a /etc/f

  ✘ tee notas.txt            (sin nada antes)
    Parece colgado: tee espera su stdin, que es el teclado. Lo que tipees va al
    archivo; terminás con Ctrl+D (fin de la entrada).

  ✘ tr a-z A-Z archivo.txt
    "operando adicional": tr solo lee de stdin.
    → tr a-z A-Z < archivo.txt

  ✘ un here-document que no termina nunca
    La palabra de cierre tiene espacios adelante o atrás. Tiene que estar sola.

Machete:

  cmd | tee f                ver y guardar
  cmd | tee -a f             ver y agregar
  cmd | tee a b              dos copias
  cmd | tee f > /dev/null    guardar sin ver
  cmd 2>&1 | tee f           guardar también los errores
  x | sudo tee -a /etc/f     escribir donde solo root puede
  cmd < f                    el archivo f entra por stdin
  cmd <<< "$var"             una línea (con salto de línea al final)
  cmd << 'EOF' … EOF         varias líneas, literales

Dónde leerlo (en man, la búsqueda empieza con / y n va a la siguiente):

  man tee    →  /-a           la opción de agregar
  man bash   →  /^REDIRECTION toda la sección de redirecciones
             →  /Here Strings · /Here Documents
             →  /^ *Pipelines lo del orden: el pipe se conecta antes que las
                              redirecciones del comando

Con esto ya podés ir a los pasos: aula paso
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

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="por dentro: adónde apunta cada manguera"
DEMO_CMD[1]='readlink /proc/self/fd/0 /proc/self/fd/1 /proc/self/fd/2
readlink /proc/self/fd/0 /proc/self/fd/1 /proc/self/fd/2 < palabras.txt 2> /dev/null
readlink /proc/self/fd/0 /proc/self/fd/1 /proc/self/fd/2 < palabras.txt > canales.txt 2>&1
cat canales.txt'
DEMO_TXT[1]="/proc/self/fd/N es la manguera N del programa que está corriendo (readlink), y
readlink te dice adónde está enchufada. Las tres líneas de cada salida son la 0, la 1
y la 2.

 - Primera: sin redirecciones. La 0 es tu terminal (o lo que tenga el motor), y la 1 y
   la 2 son un pipe: el motor del Aula las conecta a un caño para mostrarte la salida.
 - Segunda: con < palabras.txt la 0 pasó a ser el archivo, y con 2> /dev/null la 2 se
   fue al tacho. readlink no hizo nada distinto: bash le cambió las mangueras.
 - Tercera: > canales.txt 2>&1 mandó la 1 al archivo y la 2 adonde estaba la 1. Por eso
   no viste nada hasta el cat, y en canales.txt la 1 y la 2 dicen lo mismo."

DEMO_TIT[2]="tee: ver y guardar a la vez"
DEMO_CMD[2]='ls | tee copia.txt
cat copia.txt'
DEMO_TXT[2]="La lista salió en pantalla (la salida de tee) y además quedó en copia.txt (la
copia). Con  ls > copia.txt  el archivo sería el mismo, pero la pantalla quedaría vacía."

DEMO_TIT[3]="tee pisa, tee -a agrega"
DEMO_CMD[3]='echo uno | tee f.txt
echo dos | tee f.txt
cat f.txt
echo tres | tee -a f.txt
cat f.txt'
DEMO_TXT[3]="El segundo tee borró el 'uno': sin -a, tee vacía el archivo antes de escribir, como >.
Con -a agregó 'tres' abajo, como >>. Si usás tee para juntar un historial, -a siempre."

DEMO_TIT[4]="el error clásico: >> y | en la misma manguera"
DEMO_CMD[4]='./sonda 2> /dev/null >> todo.log | grep OK > ultima.txt
wc -l todo.log ultima.txt
./sonda 2> /dev/null | tee -a todo2.log | grep OK > ultima2.txt
wc -l todo2.log ultima2.txt'
DEMO_TXT[4]="Primer intento: todo.log tiene las 4 líneas y ultima.txt tiene 0. El >> le sacó la
manguera al pipe, y grep recibió un caño vacío. Fijate que no hubo NINGÚN error: el
comando 'funcionó', solo que no hizo lo que querías. Por eso este error engaña.
Segundo intento, con tee: el log tiene las 4 y el resumen las 3 OK. La T repartió."

DEMO_TIT[5]="por dentro: ¿quién abre el archivo?"
DEMO_CMD[5]='mkdir cerrado && chmod 555 cerrado
echo hola > cerrado/f
echo hola | tee cerrado/f
ls no-existe > creado.txt
ls -l creado.txt'
DEMO_TXT[5]="cerrado/ no deja crear archivos (permisos 555), como /etc para tu usuario.
 - echo hola > cerrado/f : el error empieza con 'bash: …'. Lo firma bash porque fue bash
   el que intentó abrir el archivo, y echo ni llegó a correr.
 - echo hola | tee cerrado/f : bash no se queja. El error es de tee, que abrió el
   archivo él mismo (en GNU dice 'tee: …'; acá Ubuntu usa uutils y lo escribe distinto).
   Y tee igual mostró 'hola' en pantalla: echo sí corrió.
 - ls no-existe > creado.txt : ls falló, pero creado.txt EXISTE (vacío). Bash lo creó
   antes de arrancar ls. La redirección siempre va primero."

DEMO_TIT[6]="un programa que solo lee de stdin"
DEMO_CMD[6]='./mayus palabras.txt
./mayus < palabras.txt
tr a-z A-Z palabras.txt
tr a-z A-Z < palabras.txt'
DEMO_TXT[6]="mayus y tr rechazan el nombre del archivo. Con < les llega el CONTENIDO por la
manguera 0, y funcionan. Ellos nunca abrieron el archivo: lo abrió bash."

DEMO_TIT[7]="con < el programa no sabe cómo se llama el archivo"
DEMO_CMD[7]='wc -l palabras.txt
wc -l < palabras.txt
cat palabras.txt | wc -l'
DEMO_TXT[7]="Con el nombre como argumento, wc abre el archivo y lo nombra en la salida. Con <,
wc solo recibe datos: muestra el número y nada más. El cat con pipe da lo mismo que <,
pero con un proceso de más."

DEMO_TIT[8]="here-string: comillas y el salto de línea extra"
DEMO_CMD[8]="./mayus <<< \"mi carpeta es \$HOME\"
./mayus <<< 'mi carpeta es \$HOME'
wc -c <<< \"hola\"
printf 'hola' | wc -c
od -c <<< \"hola\""
DEMO_TXT[8]="Con comillas dobles, bash reemplazó \$HOME; con simples, lo dejó literal.
'hola' tiene 4 letras, pero por <<< llegaron 5 bytes: od -c muestra el \\n que agregó
bash al final. printf no lo agrega."

DEMO_TIT[9]="here-document con y sin comillas"
DEMO_UNO[9]=1
DEMO_CMD[9]="./mayus <<EOF
usuario: \$USER
EOF
./mayus <<'EOF'
usuario: \$USER
EOF"
DEMO_TXT[9]="Las líneas hasta la palabra de cierre entraron por stdin. Con <<EOF bash reemplazó
\$USER por tu usuario; con <<'EOF' quedó literal. La palabra de cierre está sola en su
línea y pegada al margen: si no, el here-document no termina."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TXT[1]="Mostrá en pantalla la lista larga de archivos del sandbox (ls -l) y, A LA VEZ,
guardala en listado.txt"
PASO_AYUDA[1]="Con > la verías solo en el archivo, y la pantalla quedaría vacía. Necesitás un
programa en el medio que haga de T: que reciba la salida de ls -l y la copie a un
archivo y a la pantalla."
PASO_AYUDA2[1]="ls -l escribe en su manguera 1. Con | bash la conecta a la manguera 0 del
programa siguiente. Ese programa (tee) lee todo lo que le llega y lo escribe dos
veces: en el archivo que le pasás como argumento y en su propia manguera 1, que va a
la pantalla. La forma:  ls -l | ___ listado.txt"
PASO_SOL[1]='ls -l | tee listado.txt'
PASO_OK[1]="ls -l escribió en su stdout, el pipe se lo pasó a tee, y tee hizo dos copias: una
en listado.txt y otra en su propio stdout, que fue a la pantalla.
Con  ls -l > listado.txt  el archivo quedaba igual, pero la pantalla vacía: la
manguera iba al archivo y ahí terminaba el viaje.
tee no cambia los datos, solo los copia. Por eso podés ponerlo en el medio de
cualquier cadena sin romperla."
verificar_1() {
    if grep -q 'palabras.txt' listado.txt 2>/dev/null; then pass "listado.txt tiene el listado"; else fail "listado.txt tiene el listado" "la salida de ls -l" "$( [ -f listado.txt ] && echo 'otro contenido' || echo 'no existe')"; fi
    if usado '\|[[:space:]]*tee([[:space:]]+-[a-z]+)*[[:space:]]+listado'; then pass "usaste tee para verlo y guardarlo a la vez"; else fail "usaste tee para verlo y guardarlo a la vez" "un comando con | tee" "no lo veo en tu historial"; fi
}

PASO_TXT[2]="Agregá la fecha y hora de ahora (el comando date) al FINAL de bitacora.txt, viéndola
también en pantalla, sin perder lo que bitacora.txt ya tiene."
PASO_AYUDA[2]="tee, igual que >, vacía el archivo antes de escribir: perderías las 2 líneas que
ya tiene. tee tiene una opción para agregar al final (mirá el demo 3)."
PASO_AYUDA2[2]="Cuando un programa abre un archivo para escribir, lo abre en un modo. El modo
normal es 'truncar': vaciarlo y escribir desde cero, el mismo que usa bash con >.
La opción de agregar de tee lo abre en modo 'append': cada escritura va al final,
como hace bash con >>. Buscala en  man tee  →  /append"
PASO_SOL[2]='date | tee -a bitacora.txt'
PASO_OK[2]="tee -a es el >> de tee: abrió bitacora.txt en modo 'agregar' y escribió la fecha
debajo de lo que ya había.
Sin -a la habría abierto en modo 'vaciar', y te quedabas con una sola línea: la fecha.
Es la forma típica de ir sumando a un log mientras mirás: cada corrida agrega y
ninguna pisa a la anterior."
verificar_2() {
    local n; n=$(grep -c '' bitacora.txt 2>/dev/null)
    check_eq "bitacora.txt conserva sus 2 líneas y tiene 1 más" 3 "${n:-0}"
    check_eq "las líneas viejas siguen arriba" "$BITACORA" "$(head -n 2 bitacora.txt 2>/dev/null)"
    if usado 'tee +(-[a-z]*a[a-z]* +)*bitacora|tee +--append'; then pass "lo agregaste con tee"; else fail "lo agregaste con tee" "un comando con | tee y la opción de agregar" "no lo veo en tu historial"; fi
}

PASO_TXT[3]="Guardá la salida NORMAL de ./sonda en a.txt y en b.txt a la vez, con un solo comando."
PASO_AYUDA[3]="tee acepta varios archivos como argumentos y escribe la misma copia en cada uno.
Los errores de ./sonda no los quiere el enunciado: mandá la manguera 2 a /dev/null."
PASO_AYUDA2[3]="./sonda escribe las líneas OK y WARN en su manguera 1, y el ERROR en la 2. El
pipe solo lleva la 1, pero la 2 seguiría saliendo por pantalla: con  2> /dev/null  la
tirás. A tee le pasás dos nombres y abre los dos: cada línea que le llega la escribe
en los dos archivos y en la pantalla."
PASO_SOL[3]='./sonda 2> /dev/null | tee a.txt b.txt'
PASO_OK[3]="Un tee, dos copias: tee abrió a.txt y b.txt, y escribió cada línea en los dos y
además en la pantalla.
El 2> /dev/null tiró el ERROR antes de que llegara a ningún lado: por eso no está en
los archivos y tampoco lo viste.
Si además no querés ver nada:  ./sonda 2> /dev/null | tee a.txt b.txt > /dev/null
(ahí tirás la salida de tee, no la de sonda: los archivos se llenan igual)."
verificar_3() {
    check_contenido "a.txt tiene la salida normal" a.txt "$SONDA_OUT"$'\n'
    check_contenido "b.txt tiene la salida normal" b.txt "$SONDA_OUT"$'\n'
}

PASO_TIPO[4]=respuesta
PASO_TXT[4]="Si corrés  ./sonda | tee log.txt , ¿la línea de ERROR queda guardada en log.txt?
(si o no)"
PASO_RESP[4]='no'
PASO_AYUDA[4]="Probalo: corré el comando y después mirá log.txt (cat log.txt). Pensá qué manguera
viaja por el pipe."
PASO_AYUDA2[4]="El | conecta SOLO la manguera 1 de ./sonda con la entrada de tee. La 2, la de
los errores, no la tocó nadie: sigue yendo directo a la pantalla, sin pasar por tee.
Y tee solo puede guardar lo que le llega."
PASO_SOL[4]='{ ./sonda | tee log.txt; } > /dev/null 2>&1; grep -q ERROR log.txt && echo si || echo no'
PASO_OK[4]="No: el pipe lleva solo stdout, así que tee nunca vio la línea de ERROR. Por eso la
viste en pantalla pero no quedó en log.txt.
Para guardarla:  ./sonda 2>&1 | tee log.txt . El 2>&1 manda la manguera 2 adonde va
la 1, que ya es el pipe (bash arma el pipe antes de aplicar las redirecciones).
En bash también existe el atajo  ./sonda |& tee log.txt , que hace lo mismo."

PASO_TXT[5]="./mayus pasa texto a mayúsculas, pero NO acepta archivos como argumento (probalo).
Pasale palabras.txt con una redirección de ENTRADA y guardá el resultado en MAYUS.txt"
PASO_AYUDA[5]="./mayus solo lee de la entrada estándar. Con < archivo, bash enchufa el archivo en
su manguera 0. La salida la guardás con >, como siempre: las dos redirecciones van en
el mismo comando."
PASO_AYUDA2[5]="Antes de arrancar ./mayus, bash hace dos cosas: abre palabras.txt para LEER y
lo enchufa en la manguera 0, y crea MAYUS.txt para ESCRIBIR y lo enchufa en la 1.
Recién ahí arranca mayus, que lee de su 0 y escribe en su 1 sin saber que del otro
lado hay archivos. Acá el orden de las dos redirecciones no importa: tocan mangueras
distintas."
PASO_SOL[5]='./mayus < palabras.txt > MAYUS.txt'
PASO_OK[5]="Entró por un lado y salió por el otro: bash enchufó palabras.txt en la manguera 0
de mayus y MAYUS.txt en la 1.
mayus nunca supo cómo se llamaban los archivos: para él solo había datos entrando y
saliendo. Por eso un programa que 'no acepta archivos' igual los puede procesar.
tr funciona solo así:  tr a-z A-Z < palabras.txt"
verificar_5() { check_contenido "MAYUS.txt tiene palabras.txt en mayúsculas" MAYUS.txt "$(tr '[:lower:]' '[:upper:]' <<< "$PALABRAS")"$'\n'; }

PASO_TXT[6]="Pasale a ./mayus el texto  hola mundo  SIN crear archivos y sin echo ni pipe, y guardá
el resultado en saludo.txt"
PASO_AYUDA[6]="Hay una redirección de entrada que recibe un texto directamente, sin archivo: el
here-string, con tres signos <. El texto va entre comillas."
PASO_AYUDA2[6]="Con  <<< \"texto\"  bash arma él mismo una entrada con ese texto (más un salto de
línea al final) y la enchufa en la manguera 0 de mayus. Es como un archivo de una
línea que nunca existió en el disco. Después,  > saludo.txt  enchufa la manguera 1
en el archivo."
PASO_SOL[6]='./mayus <<< "hola mundo" > saludo.txt'
PASO_OK[6]="<<< le pasó \"hola mundo\" a mayus por stdin, sin echo, sin pipe y sin archivo
intermedio.
Bash le agregó un salto de línea al final: por eso saludo.txt termina en una línea
completa. Casi siempre es lo que querés, pero acordate cuando calcules un hash o un
base64 (lección de binarios).
Brilla con variables:  ./mayus <<< \"\$nombre\"  le pasa el valor de la variable directo."
verificar_6() {
    check_contenido "saludo.txt dice HOLA MUNDO" saludo.txt $'HOLA MUNDO\n'
    if usado '<<<'; then pass "usaste un here-string"; else fail "usaste un here-string" "un comando con <<<" "no lo veo en tu historial"; fi
}

PASO_TXT[7]="Pasale a ./mayus tres líneas (uno, dos y tres, una por línea) con un HERE-DOCUMENT y
guardá el resultado en lista.txt"
PASO_AYUDA[7]="Para varias líneas, el here-document: << y una palabra de cierre que elegís vos.
Escribís las líneas y terminás con esa palabra sola en una línea (mirá el demo 9). La
redirección de salida puede ir antes del <<."
PASO_AYUDA2[7]="Cuando bash ve  << FIN , se pone a leer las líneas que siguen (te muestra el >
de continuación) y las junta hasta una línea que diga exactamente FIN, sola y sin
espacios. Todo eso lo enchufa en la manguera 0 de mayus. La forma:
./mayus > lista.txt << FIN   y en las líneas siguientes: uno, dos, tres, FIN."
PASO_SOL[7]="./mayus > lista.txt <<'EOF'
uno
dos
tres
EOF"
PASO_OK[7]="Bash juntó las tres líneas hasta la palabra de cierre y se las dio a mayus por
stdin, de una.
Here-string para una línea, here-document para varias: los dos llenan la manguera 0.
El uso más común en la vida real es escribir un archivo desde un script:
cat > config.txt << 'EOF' … EOF . Con las comillas en 'EOF', lo de adentro queda literal."
verificar_7() {
    check_contenido "lista.txt tiene UNO, DOS y TRES" lista.txt $'UNO\nDOS\nTRES\n'
    if usado "(^|[^<])<<-?[[:space:]]*['\"]?[A-Za-z_]"; then pass "usaste un here-document"; else fail "usaste un here-document" "un comando con << PALABRA" "no lo veo en tu historial"; fi
}

PASO_TXT[8]="En UN solo comando: corré ./sonda (sin los errores), AGREGÁ su salida a historico.log y
guardá en ultima.txt solo las líneas que dicen OK."
PASO_AYUDA[8]="tee puede ir en el MEDIO de la cadena: guarda una copia y deja pasar todo al
comando siguiente, que puede ser un grep. Dos detalles: hay que AGREGAR al histórico
(no pisarlo) y los errores no se quieren."
PASO_AYUDA2[8]="La salida de ./sonda tiene que ir a DOS lugares: al histórico (entera) y a grep
(para filtrar). Una manguera va a un solo lugar: si le ponés  >> historico.log , al
pipe ya no le llega nada (es el paso 9). La T es tee:
./sonda (sin errores) | tee (agregando) historico.log | grep OK > ultima.txt"
PASO_SOL[8]='./sonda 2> /dev/null | tee -a historico.log | grep OK > ultima.txt'
PASO_OK[8]="Cada pieza hizo una sola cosa: 2> /dev/null tiró los errores, tee -a agregó una
copia completa al histórico y dejó pasar todo, grep se quedó con los OK y > los guardó.
Así se arma un log de todo y, a la vez, un resumen filtrado, en una sola línea.
El paso que sigue es justo el error que sale cuando se intenta sin tee."
verificar_8() {
    check_contenido "historico.log tiene lo anterior y la salida nueva" historico.log "$HISTORICO"$'\n'"$SONDA_OUT"$'\n'
    check_contenido "ultima.txt tiene solo las líneas OK" ultima.txt "$(grep OK <<< "$SONDA_OUT")"$'\n'
}

PASO_TIPO[9]=respuesta
PASO_TXT[9]="Corré este comando, que es el intento típico de hacer el paso 8 sin tee:
    ./sonda 2> /dev/null >> prueba.log | grep OK > vacio.txt
¿Cuántas líneas tiene vacio.txt? (un número)"
PASO_RESP[9]='0|cero|ninguna|ninguna linea|ninguna línea|0 lineas|0 líneas'
PASO_AYUDA[9]="Corrélo y contá las líneas de vacio.txt (wc -l). Después pensá: ¿a cuántos
lugares puede ir una manguera de salida?"
PASO_AYUDA2[9]="Bash primero conecta el stdout de ./sonda al pipe que va a grep. Después aplica
las redirecciones de ./sonda, y  >> prueba.log  DESCONECTA esa manguera del pipe y la
enchufa al archivo. Todo va a prueba.log, y grep recibe un caño vacío: no tiene nada
que filtrar."
PASO_SOL[9]='./sonda 2> /dev/null >> prueba.log | grep OK > vacio.txt; wc -l < vacio.txt'
PASO_OK[9]="Cero. Toda la salida fue a prueba.log (miralo: tiene las 4 líneas) y a grep no le
llegó nada.
La regla:  >  y  >>  TERMINAN el viaje de la manguera;  | tee archivo |  guarda una copia
y SIGUE.
Si alguna vez ves un archivo de resultados vacío sin ningún error, sospechá de esto:
una redirección que se 'comió' lo que tenía que ir al pipe."

PASO_TIPO[10]=respuesta
PASO_TXT[10]="Última, de concepto: en  sudo echo hola >> /etc/archivo  la escritura falla por falta de
permisos. ¿Quién abre /etc/archivo para escribir: sudo o tu shell?"
PASO_RESP[10]='shell|el shell|la shell|tu shell|mi shell|bash|el bash'
PASO_AYUDA[10]="Las redirecciones las prepara bash ANTES de ejecutar el comando. Y en esa línea,
¿cuál es el comando? (parte 3 de la teoría)"
PASO_AYUDA2[10]="Bash lee la línea, ve  >> /etc/archivo  y trata de abrir ese archivo con tus
permisos, antes de arrancar nada. Recién si pudiera, arrancaría el comando, que es
sudo (y sudo arrancaría echo como root). El archivo lo abre siempre el que hace la
redirección."
PASO_SOL[10]='echo shell   # la redirección la hace tu shell, como tu usuario; sudo solo eleva a echo'
PASO_OK[10]="La abre tu shell, con tu usuario, antes de que sudo arranque: por eso falla aunque
hayas puesto sudo. sudo eleva al comando, no a la redirección.
La solución:  echo hola | sudo tee -a /etc/archivo . Ahí /etc/archivo es un ARGUMENTO
de tee, y tee lo abre él mismo, corriendo como root.
Lo vas a usar todo el tiempo cuando edites /etc en el Acto III."

cierre() {
    cat <<'EOF'
  1. ¿Qué hace tee que no hace > ? ¿Por qué lo podés poner en el medio de una cadena?
  2. ¿Por qué  cmd >> log | grep OK > r.txt  deja r.txt vacío, sin dar ningún error?
  3. ¿Por qué  ./sonda | tee log  no guarda los errores? ¿Cómo lo arreglás?
  4. ¿Qué diferencia hay entre  cmd < archivo ,  cmd <<< "texto"  y  cmd << EOF ?
     ¿Qué le agrega <<< al texto?
  5. En  sudo echo x >> /etc/f , ¿quién abre /etc/f y con qué permisos?
     ¿Por qué con  echo x | sudo tee -a /etc/f  sí funciona?
EOF
}
