# Lección del Aula · procesos y señales (desbloquea "procesos")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
# Los programas de práctica (trabajador, terco, contador, durmiente) se cortan solos a los
# 15 minutos o cuando desaparece su carpeta: no quedan dando vueltas.
LECCION_ID=procesos
LECCION_VERSION=2
LECCION_TITULO="Procesos y señales (ps, pgrep, kill, jobs, nice)"
LECCION_ATOMO=procesos
LECCION_MINUTOS=50
LECCION_COMANDOS="ps pgrep pkill kill jobs fg bg nice renice top"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: un proceso es un programa corriendo, con un número"
teoria_1() {
    cat <<'EOF'
Un PROGRAMA es un archivo (/usr/bin/sleep). Un PROCESO es ese programa CORRIENDO: tiene
memoria, archivos abiertos, una carpeta actual y una identidad. El kernel le da un número
único mientras vive, el PID (process id), y anota quién lo creó, el PPID (parent PID).

   $ echo $$          ← el PID de tu shell
   4120
   $ sleep 100 &      ← tu shell crea un proceso hijo
   [1] 4188
   $ ps -o pid,ppid,user,stat,cmd
       PID    PPID USER     STAT CMD
      4120    4100 alumno   Ss   -bash
      4188    4120 alumno   S    sleep 100       ← su padre es tu shell (4120)

Todo proceso tiene un padre, y así se forma un ÁRBOL. Arriba de todo está el PID 1
(systemd en Ubuntu): lo arranca el kernel y es el antepasado de todos.

   ps -ef --forest     el árbol, dibujado      pstree -p   lo mismo, más compacto

Cada proceso lleva:
   · el UID de quien lo lanzó (lección de grupos): por eso podés terminar los TUYOS,
     y los de otros solo con root
   · su carpeta actual, sus variables de entorno, sus archivos abiertos
   · un ESTADO (columna STAT):
        R  corriendo (o listo para correr)      S  durmiendo: esperando algo (lo normal)
        D  esperando el disco (no se puede interrumpir)
        T  detenido (Ctrl+Z o SIGSTOP)  Z  zombi: terminó y el padre no lo 'recogió'
     y letras extra: s líder de sesión, + en primer plano, < o N prioridad alta o baja

Todo eso está a la vista en /proc: una carpeta por PID, con archivos de texto que arma el
kernel en el momento.

   ls /proc/$$          cwd → la carpeta actual · cmdline · environ · status · fd/
   cat /proc/$$/status  nombre, estado, PPID, UID, memoria…

Demo 1: tu shell, un hijo, y su carpeta en /proc.
EOF
}

TEORIA_TIT[2]="Mirarlos: ps, pgrep y top"
teoria_2() {
    cat <<'EOF'
ps muestra una FOTO de los procesos. Tiene dos dialectos que conviven (por historia):

   ps aux       estilo BSD (sin guion): todos los procesos, con usuario, %CPU, %MEM
   ps -ef       estilo UNIX (con guion): todos, con UID, PID, PPID y el comando completo
   ps           solo los de esta terminal (casi nunca es lo que querés)

   Elegir columnas y ordenar (lo más útil para scripts):
   ps -eo pid,ppid,user,%mem,%cpu,stat,cmd --sort=-%mem | head    los que más memoria usan
   ps -o pid=,cmd= -p 4188        las columnas con = no tienen título (bueno para $( ))
   ps -u alumno                   los de un usuario

pgrep busca procesos por NOMBRE y devuelve sus PID (como grep, pero de procesos):

   pgrep sleep            los PID de los que se llaman sleep (o lo contienen: 'sleepy')
   pgrep -x sleep         nombre EXACTO
   pgrep -a sleep         con la línea de comando completa
   pgrep -u alumno bash   solo los de ese usuario
   pgrep -f 'sleep 100'   busca en la línea de comando completa, no solo el nombre
   pgrep -c sleep         cuántos hay

   ¿Por qué no ps aux | grep sleep? Porque el propio grep aparece en la lista (su línea
   de comando contiene 'sleep'), y además hay que recortar la columna del PID.

top muestra lo mismo que ps pero ACTUALIZADO cada segundos (q para salir; M ordena por
memoria, P por CPU, k mata). Para usarlo en un script: top -b -n 1 (una sola vuelta).

   La primera línea de top y el comando uptime muestran la CARGA (load average): cuántos
   procesos en promedio querían CPU en el último 1, 5 y 15 minutos. Comparala con la
   cantidad de núcleos (nproc): una carga de 4 en 4 núcleos es 'lleno', no 'roto'.

Demos 2 y 3: ps con columnas a medida, y pgrep contra ps | grep.
EOF
}

TEORIA_TIT[3]="Señales: cómo se le habla a un proceso"
teoria_3() {
    cat <<'EOF'
Una SEÑAL es un aviso que el kernel le entrega a un proceso. Cada una tiene un número y un
nombre. El proceso puede tener preparado qué hacer con casi todas (atraparlas), salvo dos.

   1  HUP    'colgaron la terminal'. Muchos servicios la usan para 'releé tu config'
   2  INT    interrumpir: lo que manda Ctrl+C
   9  KILL   matar YA. No se puede atrapar ni ignorar: el kernel lo saca
  15  TERM   'terminá, por favor'. Es la que manda kill por defecto. El programa puede
             atraparla para cerrar prolijo (guardar, borrar temporales), o ignorarla
  19  STOP   pausar. Tampoco se puede atrapar       20 TSTP  Ctrl+Z (sí se atrapa)
  18  CONT   seguir (después de STOP o Ctrl+Z)

   kill -l                la lista completa       kill -l 15   → TERM

Mandarlas (kill no 'mata': MANDA una señal; el nombre es histórico):

   kill 4188              TERM al PID 4188
   kill -TERM 4188 · kill -15 4188 · kill -s TERM 4188      lo mismo, escrito de 3 formas
   kill -9 4188           KILL
   kill -STOP 4188 · kill -CONT 4188     pausar y seguir
   pkill -x sleep         TERM a todos los que se llaman sleep (mismas opciones que pgrep)
   killall sleep          parecido, por nombre exacto

La regla de oro: primero TERM, y KILL solo si no responde. Con KILL el programa no tiene
oportunidad de cerrar bien: archivos a medio escribir, temporales que quedan, una base de
datos que al volver tiene que repararse.

Cómo atrapa una señal un script de bash:

   trap 'echo "me pidieron terminar"; rm -f /tmp/mio.$$; exit 0' TERM

Demos 4 y 5: TERM atrapada contra KILL, y STOP/CONT con el estado T.
EOF
}

TEORIA_TIT[4]="Trabajos de la shell: &, Ctrl+Z, jobs, fg y bg"
teoria_4() {
    cat <<'EOF'
Tu shell lleva la cuenta de los procesos que lanzaste desde ESA terminal: los TRABAJOS
(jobs). Cada uno tiene un número chico (%1, %2), distinto del PID.

   comando &        lanzarlo en SEGUNDO PLANO: la shell no lo espera. Imprime [1] PID
   $!               el PID del último lanzado con &   (guardalo: pid=$!)
   Ctrl+Z           pausar el que está en PRIMER plano (le manda TSTP: queda en estado T)
   jobs -l          la lista, con PID y estado (Running, Stopped)
   fg %1            traerlo al primer plano (y seguir, si estaba pausado)
   bg %1            que siga, pero en segundo plano
   kill %1          a los trabajos se les puede mandar señales con %N

   La escena típica: lanzaste algo largo y te olvidaste del &.
      Ctrl+Z  →  bg  →  ya tenés la terminal, y el proceso sigue trabajando.

Cuando cerrás la terminal, la shell le manda HUP a sus trabajos, y casi todos mueren.
Para que algo sobreviva:

   nohup comando &          ignora HUP; la salida va a nohup.out
   disown %1                la shell se 'olvida' de ese trabajo (no le manda HUP)
   setsid comando           en una sesión nueva, sin terminal
   (y para servicios de verdad: systemd, la próxima lección)

Ojo: jobs, fg, bg y %N son de ESTA shell. En otra terminal no ves esos trabajos (pero sí
los procesos, con ps o pgrep).

Demo 6: un trabajo en segundo plano, $! y jobs.
EOF
}

TEORIA_TIT[5]="Prioridad: nice y renice"
teoria_5() {
    cat <<'EOF'
Cuando varios procesos quieren CPU a la vez, el kernel reparte según la 'amabilidad' de
cada uno: el valor NICE, de -20 (el menos amable: más CPU) a 19 (el más amable: cede a
todos). Lo normal es 0.

   nice -n 10 comando       lanzarlo ya con nice 10 (sin -n, nice pone 10)
   renice -n 15 -p 4188     cambiarle el nice a uno que ya corre
   ps -o pid,ni,cmd -p 4188 ver el nice (columna NI)     top: columna NI

Sin root, solo podés hacerte MÁS amable: subir el nice de lo tuyo (0 → 10 → 19). Bajarlo
(volver de 10 a 0, o ir a negativo) es de root: si no, todos se pondrían en -20.

   ¿Para qué sirve? Un respaldo, una compresión o una compilación larga: con nice 19 no te
   frenan el resto de la máquina, y si la CPU está libre igual la usan entera. nice no es
   'más lento': es 'último en la fila'.

   (Para el disco existe ionice, con la misma idea.)

Demo 7: nice y renice, mirados con ps.
EOF
}

TEORIA_TIT[6]="Errores típicos, machete y dónde leerlo"
teoria_6() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ kill 4188   y el proceso sigue
    Atrapó o ignora TERM.   → esperá unos segundos, y recién ahí kill -9 4188

  ✘ kill -9 de entrada, siempre
    Funciona, pero no deja cerrar prolijo.   → primero TERM

  ✘ ps aux | grep sleep   y aparece una línea de más
    Es el propio grep.   → pgrep -a sleep

  ✘ pkill sleep   y mató también a 'sleepy'
    pgrep y pkill buscan 'contiene'.   → pkill -x sleep

  ✘ kill: (4188) - Operation not permitted
    No es tu proceso.   → solo los tuyos sin root

  ✘ renice -n 0 -p 4188   y Permission denied
    Bajar el nice es de root.

  ✘ cerraste la terminal y se cortó lo que corría con &
    La shell le mandó HUP.   → nohup, disown o setsid

  ✘ el proceso está en Z (zombi) y kill -9 no lo saca
    Ya terminó: ocupa un renglón hasta que el PADRE lo recoja. Se arregla en el padre.

Machete:

  ps aux · ps -ef · ps -eo pid,ppid,user,ni,stat,cmd --sort=-%mem    mirar
  ps -o stat= -p PID              el estado de uno      ps -ef --forest   el árbol
  pgrep -a NOMBRE · pgrep -x · -u USR · -f · -c        buscar
  kill PID (TERM) · kill -9 PID · kill -STOP / -CONT PID · kill -l     señales
  pkill -x NOMBRE · killall NOMBRE                     señales por nombre
  comando & · $! · Ctrl+Z · jobs -l · fg %1 · bg %1 · nohup · disown     trabajos
  nice -n 10 cmd · renice -n 15 -p PID                 prioridad
  top (q, M, P, k) · top -b -n 1 · uptime · nproc      carga
  /proc/PID/{status,cmdline,cwd,environ,fd}             el proceso por dentro

Dónde leerlo:

  man ps     →  /STANDARD FORMAT SPECIFIERS  (columnas de -o)  /PROCESS STATE CODES
  man pgrep  →  /-x   /-f   /-a
  man 7 signal  →  /Standard signals   (la tabla de señales, y cuáles no se atrapan)
  man bash   →  /JOB CONTROL   y   /trap \[
  man nice · man renice · man 5 proc

Con esto ya podés ir a los pasos: aula paso
EOF
}

# ── programas de práctica ──────────────────────────────────────────────────
# (programa_practica, del motor: se cortan solos a los 15 minutos, o al rehacer la lección,
#  aunque estén detenidos)
preparar() {
    limpiar_practica trabajador terco contador durmiente pesado
    programa_practica trabajador 15 "trap 'echo \"recibí TERM: cierro prolijo\" >> trabajador.log; exit 0' TERM"
    programa_practica terco 15 "trap 'echo \"recibí TERM y la ignoro\" >> terco.log' TERM"
    programa_practica contador 15
    programa_practica durmiente 15
    programa_practica pesado 15
}

# los PID vivos con ese nombre y la carpeta actual de esta lección
_vivos() { vivos_aqui "$1"; }
_estado() { ps -o stat= -p "$1" 2>/dev/null | cut -c1; }

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="tu shell, un hijo, y su carpeta en /proc"
DEMO_UNO[1]=1
DEMO_CMD[1]='echo "mi PID: $$"
sleep 30 & hijo=$!
echo "el hijo: $hijo"
ps -o pid,ppid,stat,cmd -p $$,$hijo
grep -E "^(Name|State|PPid|Uid)" /proc/$hijo/status
readlink /proc/$hijo/cwd
kill $hijo'
DEMO_TXT[1]="El PPID del sleep es el PID de la shell que lo lanzó: así se arma el árbol. En
/proc/PID está todo lo que el kernel sabe de él (nombre, estado S de 'durmiendo', padre,
dueño) y su carpeta actual. Al final, kill le mandó TERM y terminó."

DEMO_TIT[2]="ps con columnas a medida, y ordenado"
DEMO_CMD[2]='ps -eo pid,ppid,user,%mem,stat,comm --sort=-%mem | head -6
ps -o pid=,comm= -p 1
ps -ef --forest | tail -5'
DEMO_TXT[2]="Con -o elegís las columnas y con --sort el orden (el - es de mayor a menor). Con = al
final de cada columna, ps no imprime títulos: ideal para guardar en una variable. El PID 1
es systemd, el antepasado de todos. --forest dibuja el árbol."

DEMO_TIT[3]="por dentro: pgrep contra ps | grep"
DEMO_UNO[3]=1
DEMO_CMD[3]='sleep 41 & sleep 42 &
ps aux | grep "sleep 4"
echo "--- pgrep:"
pgrep -a -f "^sleep 4[12]$"
pkill -f "^sleep 4[12]$"'
DEMO_TXT[3]="ps | grep muestra también al propio grep, porque su línea de comando contiene el texto
que busca. pgrep busca en la lista de procesos sin aparecer en ella; -a agrega la línea de
comando y -f busca en ella (no solo en el nombre). pkill, con la misma búsqueda, les mandó
TERM a esos dos. Con pkill -x sleep habría terminado TODOS tus sleep, también los ajenos
a la demo: antes de un pkill, probá la búsqueda con pgrep -a."

DEMO_TIT[4]="por dentro: TERM se puede atrapar, KILL no"
DEMO_UNO[4]=1
DEMO_CMD[4]='./trabajador & t=$!
./terco & r=$!
sleep 0.3; kill $t $r; sleep 0.5
cat trabajador.log terco.log
ps -o pid,stat,comm -p $t,$r
kill -9 $r; sleep 0.3
ps -o pid,stat,comm -p $r || echo "terco ya no existe"
rm -f trabajador.log terco.log'
DEMO_TXT[4]="Los dos recibieron TERM. trabajador la atrapó con trap, escribió su log y salió; terco
también la atrapó pero no salió: sigue vivo. KILL no le pregunta al programa: el kernel lo
sacó sin que pudiera escribir nada. Por eso, primero TERM; KILL, al final."

DEMO_TIT[5]="pausar y seguir: STOP, CONT y el estado T"
DEMO_UNO[5]=1
DEMO_CMD[5]='./contador & c=$!
sleep 0.3; ps -o pid,stat,comm -p $c
kill -STOP $c; sleep 0.3; ps -o pid,stat,comm -p $c
kill -CONT $c; sleep 0.3; ps -o pid,stat,comm -p $c
kill $c'
DEMO_TXT[5]="S es durmiendo (esperando su sleep). Con STOP pasó a T: detenido, no usa CPU, pero
conserva todo (memoria, archivos abiertos). Con CONT volvió a S, desde donde estaba. Es lo
mismo que hace Ctrl+Z, con la diferencia de que STOP no se puede atrapar."

DEMO_TIT[6]="un trabajo en segundo plano, \$! y jobs"
DEMO_UNO[6]=1
DEMO_CMD[6]='sleep 50 &
echo "PID con \$!: $!"
jobs -l
kill %1; sleep 0.2
jobs -l'
DEMO_TXT[6]="& lo mandó a segundo plano; \$! guardó su PID, y jobs lo muestra con su número de trabajo
[1]. A los trabajos se les habla con %1. Después de kill, jobs lo muestra como terminado
(Terminated) una vez, y después desaparece de la lista."

DEMO_TIT[7]="nice y renice, mirados con ps"
DEMO_UNO[7]=1
DEMO_CMD[7]='nice -n 5 sleep 60 & s=$!
ps -o pid,ni,comm -p $s
renice -n 12 -p $s
ps -o pid,ni,comm -p $s
renice -n 3 -p $s
kill $s'
DEMO_TXT[7]="nice lo lanzó con 5. renice lo subió a 12 sin problema (más amable). Volver a 3 dio
Permission denied: bajar el nice, aunque sea a algo positivo, es de root."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=uso
PASO_TXT[1]="Mirá TODOS los procesos de la máquina, con el usuario de cada uno."
PASO_USO[1]='ps +(aux|axu|-ef|-eF|-ely|-e|-A|ax)|ps +.*-e.*-o|top|ps +-u'
PASO_AYUDA[1]="ps tiene dos estilos: uno sin guion (letras de BSD) y otro con guion."
PASO_AYUDA2[1]="ps solo muestra los de esta terminal. Para ver todos: ps aux (BSD: a todos los
usuarios, u formato con usuario, x también los que no tienen terminal) o ps -ef (UNIX: -e
todos, -f formato completo)."
PASO_SOL[1]='ps aux'
PASO_OK[1]="Cada línea es un proceso: usuario, PID, %CPU, %MEM, estado (STAT) y comando.
La mayoría están en S (durmiendo): esperando algo, sin usar CPU.
ps -ef da casi lo mismo con otras columnas (UID, PPID). Los dos sirven; elegí uno y
usalo siempre."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="¿Qué PID tiene el primer proceso, el antepasado de todos?"
PASO_RESP[2]='1|pid 1'
PASO_AYUDA[2]="Lo arranca el kernel antes que a ningún otro."
PASO_AYUDA2[2]="El kernel lanza un solo proceso al arrancar (en Ubuntu, systemd), y todos los demás
descienden de él. Mirá ps -o pid,comm -p con distintos números chicos, o el árbol de
ps -ef --forest."
PASO_SOL[2]='echo 1'
PASO_OK[2]="El 1: systemd (antes, init). Si un proceso queda huérfano porque su padre murió, lo
'adopta' el 1 (o un proceso designado de la sesión).
Matar al PID 1 es apagar la máquina: por eso el kernel lo protege."

PASO_TXT[3]="Lanzá ./trabajador en SEGUNDO PLANO y guardá su PID en trabajador.pid (sin copiarlo
a mano)."
PASO_AYUDA[3]="& lo manda a segundo plano, y hay una variable con el PID del último lanzado así."
PASO_AYUDA2[3]="Después de un comando con &, la variable \$! tiene su PID. Se puede todo en una
línea:  ./trabajador & echo \$! > trabajador.pid"
PASO_SOL[3]='./trabajador & echo $! > trabajador.pid'
PASO_OK[3]="trabajador corre en segundo plano y su PID quedó en trabajador.pid.
\$! es la forma confiable de saber el PID de lo que acabás de lanzar: no hay que buscarlo
después con ps.
(Los programas de práctica se cortan solos a los 15 minutos.)"
verificar_3() {
    [ -f trabajador.pid ] || { fail "existe trabajador.pid" "un archivo con el PID" "no existe"; return; }
    local p; p=$(tr -d ' \r\n' < trabajador.pid)
    if [ -n "$p" ] && _vivos trabajador | grep -qx "$p"; then pass "trabajador.pid tiene el PID de un trabajador vivo"
    else fail "trabajador.pid tiene el PID de un trabajador vivo" "el PID de ./trabajador, corriendo" "${p:-vacío} ($(_vivos trabajador | grep -c .) trabajadores vivos)"; fi
}

PASO_TXT[4]="Pedile a trabajador que TERMINE, de la forma amable (la que le deja cerrar prolijo)."
PASO_AYUDA[4]="kill manda señales; sin decirle cuál, manda la amable."
PASO_AYUDA2[4]="La señal 'terminá, por favor' es TERM (15), y es la que kill manda por defecto.
trabajador la atrapa y escribe en trabajador.log antes de salir. Con el PID guardado:
kill \$(cat trabajador.pid)"
PASO_SOL[4]='kill $(cat trabajador.pid)'
PASO_OK[4]="trabajador recibió TERM, escribió 'cierro prolijo' en trabajador.log y salió.
Con kill -9 no habría log: KILL no le da al programa ni un instante.
Así terminan bien los servicios: guardan, cierran conexiones, borran temporales."
verificar_4() {
    if [ -z "$(_vivos trabajador)" ]; then pass "trabajador ya no corre"; else fail "trabajador ya no corre" "ningún trabajador vivo" "$(_vivos trabajador | grep -c .) vivo(s)"; fi
    if grep -q 'recibí TERM' trabajador.log 2>/dev/null; then pass "terminó con TERM (dejó su log)"
    else fail "terminó con TERM (dejó su log)" "la línea de TERM en trabajador.log" "no está: ¿fue con otra señal?"; fi
}

PASO_TXT[5]="Ahora lanzá ./terco en segundo plano y terminalo. (Spoiler: no hace caso a la primera.)"
PASO_AYUDA[5]="Probá lo amable primero. Si no alcanza, ¿qué señal no se puede ignorar?"
PASO_AYUDA2[5]="terco atrapa TERM y no sale: escribe en terco.log y sigue. Las dos señales que
ningún programa puede atrapar ni ignorar son KILL (9) y STOP. Para terminar: kill -9 PID
(o kill -KILL PID)."
PASO_SOL[5]='./terco & p=$!; sleep 0.5; kill $p; sleep 1; kill -9 $p'
PASO_OK[5]="terco ignoró TERM (está en terco.log) y KILL lo sacó: esa no se puede atrapar.
Es la secuencia correcta en la vida real: TERM, esperar unos segundos, y KILL solo si
hace falta.
Si hubieras ido directo con -9, no sabrías si el programa sabía cerrar bien."
verificar_5() {
    if [ -z "$(_vivos terco)" ]; then pass "terco ya no corre"; else fail "terco ya no corre" "ningún terco vivo" "$(_vivos terco | grep -c .) vivo(s)"; fi
    if grep -q 'ignoro' terco.log 2>/dev/null; then pass "primero probaste con TERM"
    else fail "primero probaste con TERM" "que terco haya recibido TERM antes" "terco.log no lo tiene: fuiste directo a KILL"; fi
}

PASO_TIPO[6]=respuesta
PASO_TXT[6]="¿Qué número tiene la señal KILL?"
PASO_RESP[6]='9|sigkill 9|-9'
PASO_AYUDA[6]="kill -l las lista todas, con su número."
PASO_AYUDA2[6]="kill -l KILL te devuelve el número; kill -l 15 te devuelve el nombre (TERM). También
está la tabla en man 7 signal, en la parte de Standard signals."
PASO_SOL[6]='kill -l KILL'
PASO_OK[6]="9: el famoso kill -9. TERM es 15, INT (Ctrl+C) es 2 y HUP es 1.
Los nombres son más claros que los números (kill -KILL, kill -TERM), y algunos números
cambian entre arquitecturas: los nombres, no."

PASO_TXT[7]="Lanzá ./contador en segundo plano, guardá su PID en contador.pid, y PAUSALO (que siga
existiendo, pero detenido)."
PASO_AYUDA[7]="Hay una señal que detiene sin terminar."
PASO_AYUDA2[7]="STOP pausa un proceso (como Ctrl+Z, pero desde afuera y sin que se pueda atrapar).
Queda en estado T. Algo así:
./contador & echo \$! > contador.pid; kill -___ \$(cat contador.pid)"
PASO_SOL[7]='./contador & echo $! > contador.pid; sleep 0.5; kill -STOP $(cat contador.pid)'
PASO_OK[7]="contador está en estado T (detenido): no usa CPU, pero conserva su memoria y sus
archivos abiertos.
Mirá: ps -o pid,stat,comm -p \$(cat contador.pid)  →  T.
Sirve para frenar un momento algo pesado sin perder lo que lleva hecho."
verificar_7() {
    [ -f contador.pid ] || { fail "existe contador.pid" "un archivo con el PID" "no existe"; return; }
    local p; p=$(tr -d ' \r\n' < contador.pid)
    if [ -z "$p" ] || ! _vivos contador | grep -qx "$p"; then fail "contador.pid tiene el PID de un contador vivo" "el PID de ./contador" "${p:-vacío}"; return; fi
    check_eq "contador está detenido (estado T)" T "$(_estado "$p")"
}

PASO_TXT[8]="Hacé que contador SIGA desde donde estaba (sin lanzarlo de nuevo)."
PASO_AYUDA[8]="La señal opuesta a STOP."
PASO_AYUDA2[8]="CONT (continuar) despierta a un proceso detenido, con todo lo que tenía. Es lo que
hacen fg y bg con los trabajos de la shell. kill -CONT \$(cat contador.pid)"
PASO_SOL[8]='kill -CONT $(cat contador.pid)'
PASO_OK[8]="contador volvió a S (durmiendo entre vuelta y vuelta): el mismo PID, desde donde estaba.
Si contador fuera un trabajo de tu shell, bg %N hacía lo mismo, y fg además lo traía al
primer plano."
verificar_8() {
    local p; p=$(tr -d ' \r\n' < contador.pid 2>/dev/null)
    if [ -z "$p" ] || ! _vivos contador | grep -qx "$p"; then fail "contador sigue vivo, con el mismo PID" "el PID de contador.pid, vivo" "no está"; return; fi
    local e; e=$(_estado "$p")
    if [ "$e" != T ]; then pass "contador ya no está detenido"; else fail "contador ya no está detenido" "un estado distinto de T" "T"; fi
}

PASO_TXT[9]="Lanzá ./durmiente TRES veces en segundo plano, y guardá en durmientes.txt los PID de
todos los durmiente (uno por línea), buscándolos por nombre."
PASO_AYUDA[9]="Hay un comando que busca procesos por nombre y devuelve sus PID."
PASO_AYUDA2[9]="pgrep NOMBRE imprime los PID, uno por línea. Con -x pide el nombre exacto. Algo así:
./durmiente & ./durmiente & ./durmiente &   y después:  pgrep -x durmiente > durmientes.txt"
PASO_SOL[9]='./durmiente & ./durmiente & ./durmiente & sleep 0.3; pgrep -x durmiente > durmientes.txt'
PASO_OK[9]="Tres PID, sin copiar nada de ps a mano.
pgrep -a durmiente los muestra con la línea de comando; pgrep -c, cuántos hay.
Con ps aux | grep durmiente te aparecía además la línea del propio grep."
verificar_9() {
    local v; v=$(_vivos durmiente)
    check_eq "hay tres durmiente vivos" 3 "$(grep -c . <<< "$v")"
    check_conjunto "durmientes.txt tiene sus PID" durmientes.txt "$v"
}

PASO_TXT[10]="Terminá TODOS los durmiente de una vez, por nombre (sin escribir sus PID)."
PASO_AYUDA[10]="El hermano de pgrep que, en vez de listar, manda una señal."
PASO_AYUDA2[10]="pkill acepta las mismas opciones que pgrep y les manda TERM a todos los que
coincidan. Con -x, solo los que se llaman exactamente así:  pkill -x durmiente"
PASO_SOL[10]='pkill -x durmiente'
PASO_OK[10]="Los tres recibieron TERM y terminaron.
Sin -x, pkill durmiente también le mandaba TERM a un 'durmiente2' o a 'mi-durmiente'.
Antes de un pkill en un servidor, probá la misma búsqueda con pgrep -a: ves a quién le
va a llegar."
verificar_10() {
    if [ -z "$(_vivos durmiente)" ]; then pass "no queda ningún durmiente"; else fail "no queda ningún durmiente" 0 "$(_vivos durmiente | grep -c .) vivo(s)"; fi
}

PASO_TXT[11]="Lanzá ./pesado en segundo plano con la prioridad más baja que se pueda (el nice más
amable), y guardá su PID en pesado.pid."
PASO_AYUDA[11]="nice va de -20 (el menos amable) a 19 (el más amable)."
PASO_AYUDA2[11]="nice -n VALOR comando lo lanza con ese nice. El más amable es 19. Con & y \$! como en
el paso 3:  nice -n 19 ./pesado & echo \$! > pesado.pid"
PASO_SOL[11]='nice -n 19 ./pesado & echo $! > pesado.pid'
PASO_OK[11]="pesado corre con nice 19: si alguien más quiere CPU, pesado cede; si la CPU está libre,
la usa entera.
Si ya estaba corriendo, renice -n 19 -p PID hacía lo mismo.
Volver a 0 no se puede sin root: probá renice -n 0 -p \$(cat pesado.pid)."
verificar_11() {
    [ -f pesado.pid ] || { fail "existe pesado.pid" "un archivo con el PID" "no existe"; return; }
    local p; p=$(tr -d ' \r\n' < pesado.pid)
    if [ -z "$p" ] || ! _vivos pesado | grep -qx "$p"; then fail "pesado.pid tiene el PID de un pesado vivo" "el PID de ./pesado" "${p:-vacío}"; return; fi
    check_eq "pesado corre con el nice más amable" 19 "$(ps -o ni= -p "$p" | tr -d ' ')"
}

PASO_TIPO[12]=respuesta
PASO_TXT[12]="Para cerrar: lanzaste algo largo SIN el &, y ocupa la terminal. ¿Qué combinación de
teclas lo pausa, para después mandarlo a segundo plano con bg?"
PASO_RESP[12]='ctrl+z|ctrl-z|^z|ctrl z|control+z|control z'
PASO_AYUDA[12]="No es Ctrl+C: ese lo interrumpe."
PASO_AYUDA2[12]="Ctrl+C manda INT (interrumpir: casi siempre termina). La otra manda TSTP: pausa el
proceso del primer plano y te devuelve la terminal; después bg lo hace seguir en segundo
plano, y fg lo trae de vuelta."
PASO_SOL[12]='echo ctrl+z'
PASO_OK[12]="Ctrl+Z: el proceso queda detenido (T) y la shell te avisa [1]+ Stopped.
bg → sigue en segundo plano, y tenés la terminal.   fg → vuelve al primer plano.
Acordate de terminar lo que quede: pkill -x contador; pkill -x pesado (o se cortan solos
a los 15 minutos)."

cierre() {
    cat <<'EOF'
  1. ¿Qué diferencia hay entre un programa y un proceso? ¿Qué son el PID y el PPID?
  2. ¿Por qué primero TERM y después KILL? ¿Qué no puede hacer un programa que recibe KILL?
  3. ¿Qué pasa con un proceso que recibe STOP? ¿Y con CONT?
  4. ¿Por qué pgrep y no ps aux | grep? ¿Para qué sirve -x?
  5. ¿Qué es el nice? ¿Por qué sin root solo lo podés subir?
EOF
}
