# Lección del Aula · tareas programadas con cron (desbloquea "cron")
# Versión 2. Las líneas se practican en tareas.cron (un archivo del sandbox); al final se instala una
# tarea de verdad en tu crontab, marcada con '# aula-cron', y el último paso la saca.
LECCION_ID=cron
LECCION_VERSION=2
LECCION_TITULO="Tareas programadas con cron: crontab, los cinco campos y el entorno de cron"
LECCION_ATOMO=cron
LECCION_MINUTOS=45
LECCION_COMANDOS="crontab"
LECCION_REQUIERE="crontab"
LECCION_INSTALAR="sudo apt install cron"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: un servicio que despierta cada minuto"
teoria_1() {
    cat <<'EOF'
cron es un servicio (un demonio, crond o cron) que se despierta UNA VEZ POR MINUTO, mira las
listas de tareas programadas, y corre las que tocan en ese minuto.

   Cada usuario tiene su lista: su CRONTAB (cron table).
      crontab -l          ver la tuya
      crontab -e          editarla (con tu EDITOR; la primera vez te pregunta cuál)
      crontab ARCHIVO     reemplazarla ENTERA por el contenido de ARCHIVO
      crontab -r          ⚠ borrarla entera, sin preguntar (la r está al lado de la e)

   Las tareas corren con TU identidad, como si las corrieras vos, pero sin terminal: no hay
   pantalla para mostrar nada.

   Además están las del sistema (con root):
      /etc/crontab y /etc/cron.d/*     como un crontab, pero con un campo más: el usuario
      /etc/cron.daily/ · .hourly/ · .weekly/ · .monthly/     scripts que se corren solos
      (ahí están, por ejemplo, la rotación de logs y la limpieza de apt)

¿cron o un timer de systemd (lección de systemd)? Hacen lo mismo. cron es más viejo, está en
todos lados y la LFCS lo pide; los timers dejan cada ejecución en el journal y recuperan lo
que se perdió con la máquina apagada (Persistent). En un servidor vas a ver los dos.

El examen y la vida real piden sobre todo dos cosas: escribir bien los cinco campos, y
entender por qué una tarea que anda en la terminal NO anda en cron (parte 3).

Demo 1: el servicio, tu crontab y los del sistema.
EOF
}

TEORIA_TIT[2]="Los cinco campos"
teoria_2() {
    cat <<'EOF'
Cada línea de un crontab: CUÁNDO (cinco campos) y QUÉ (el comando).

   ┌───────────── minuto        (0-59)
   │ ┌─────────── hora          (0-23)
   │ │ ┌───────── día del mes   (1-31)
   │ │ │ ┌─────── mes           (1-12, o jan…dec)
   │ │ │ │ ┌───── día de la semana (0-7: 0 y 7 son domingo; o sun…sat)
   │ │ │ │ │
   30 2 * * *   /usr/local/bin/respaldo.sh        todos los días a las 2:30

   *         cualquier valor                  5,35    en el 5 y en el 35
   1-5       del 1 al 5                       */15    cada 15 (0, 15, 30, 45)

   Ejemplos:
   0 * * * *          al minuto 0 de cada hora (cada hora en punto)
   */10 * * * *       cada 10 minutos
   0 18 * * 1-5       de lunes a viernes a las 18:00
   0 0 1 * *          el día 1 de cada mes, a medianoche
   15 4 * * 0         los domingos a las 4:15
   0 9,13,17 * * *    a las 9, a las 13 y a las 17

   Atajos: @reboot (al arrancar la máquina), @hourly, @daily, @weekly, @monthly.

   ⚠ * * * * * es CADA MINUTO. Un error clásico es querer 'una vez a las 2' y escribir
     * 2 * * *  (que corre 60 veces: cada minuto entre las 2:00 y las 2:59). Va 0 2 * * *.
   ⚠ si ponés día del mes Y día de la semana, cron corre cuando se cumple CUALQUIERA de los
     dos, no los dos juntos.

Demo 2: leer líneas de cron en voz alta.
EOF
}

TEORIA_TIT[3]="Por qué anda en la terminal y no en cron: el entorno"
teoria_3() {
    cat <<'EOF'
cron corre tus tareas con un entorno MÍNIMO: no lee tu .bashrc ni tu .profile (lección de
entorno). Casi todos los 'en la terminal anda y en cron no' son esto:

   PATH      /usr/bin:/bin y poco más. Lo de /usr/local/bin o ~/bin no lo encuentra.
             → rutas COMPLETAS (/usr/local/bin/respaldo.sh), o un PATH=… arriba del crontab
   SHELL     /bin/sh, no bash.        → SHELL=/bin/bash arriba, o #!/bin/bash en el script
   carpeta   tu HOME, no la carpeta donde estabas   → rutas completas, o cd en el script
   %         en un crontab, % significa 'nueva línea': date +%F se rompe
             → escapalo: date +\%F   (o poné el comando en un script)

   Arriba del crontab podés poner variables, que valen para todas las líneas:
      PATH=/usr/local/bin:/usr/bin:/bin
      SHELL=/bin/bash
      MAILTO=""                 no mandar mails

La SALIDA: lo que la tarea imprime no va a ninguna pantalla. cron intenta mandarlo por
mail al usuario (MAILTO); si no hay sistema de mail, se pierde. Por eso se redirige:

   30 2 * * * /usr/local/bin/respaldo.sh >> /var/log/respaldo.log 2>&1
                                         └ salida y errores a un log (lección de redirecciones)

¿Corrió? cron deja una línea por cada ejecución en el registro del sistema:

   journalctl -u cron        (o grep CRON /var/log/syslog)

Demo 3: el entorno que ve una tarea de cron, comparado con el de tu terminal.
EOF
}

TEORIA_TIT[4]="Las tareas del sistema: /etc/cron.d, cron.daily y anacron"
teoria_4() {
    cat <<'EOF'
Tu crontab es tuyo. Las tareas de la MÁQUINA (las de los paquetes, las de root) van en otros
lugares, todos con root:

   /etc/crontab           un crontab con un campo más: el USUARIO, antes del comando
      17 *  * * *   root   cd / && run-parts --report /etc/cron.hourly
   /etc/cron.d/NOMBRE     igual que /etc/crontab (con usuario), un archivo por tarea: es lo que
                          dejan los paquetes, y donde conviene poner las tuyas de sistema
   /etc/cron.hourly/  /etc/cron.daily/  /etc/cron.weekly/  /etc/cron.monthly/
                          carpetas de SCRIPTS (sin los cinco campos): run-parts corre todos los
                          ejecutables de la carpeta a su hora. logrotate y la limpieza de apt
                          están en cron.daily.

   ⚠ los nombres de /etc/cron.d/ y de las carpetas cron.*: sin puntos (como en sudoers.d),
     o run-parts los saltea. 'respaldo' sí; 'respaldo.sh' no.

¿Y si la máquina estaba apagada a la hora de la tarea? cron la saltea. anacron (en Ubuntu,
para cron.daily/weekly/monthly) anota cuándo corrió cada cosa y, al arrancar, corre lo que
quedó pendiente. Los timers de systemd con Persistent=true hacen lo mismo.

Quién puede usar crontab: /etc/cron.allow (solo los que estén ahí) y /etc/cron.deny (todos
menos esos). Si no existe ninguno, en Ubuntu puede cualquiera.

Demo 1 ya te mostró /etc/crontab y las carpetas: volvé a mirarla con esto en mente.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ * 2 * * * comando   para 'una vez a las 2'
    Corre cada minuto de 2:00 a 2:59.   → 0 2 * * *

  ✘ respaldo.sh   y en cron 'command not found'
    El PATH de cron es mínimo.   → /usr/local/bin/respaldo.sh

  ✘ date +%F en el crontab   y la línea se corta
    % es 'nueva línea' para cron.   → date +\%F

  ✘ la tarea corre, pero 'no hace nada'
    Su salida y sus errores se pierden.   → >> log 2>&1, y mirá el log

  ✘ crontab -r   queriendo hacer crontab -e
    Borraste todo.   → crontab -l > ~/crontab.bak antes de tocarlo

  ✘ editaste /etc/crontab como un crontab de usuario
    El del sistema lleva un campo más: el USUARIO, antes del comando.

Machete:

  crontab -l · crontab -e · crontab ARCHIVO · crontab -l > respaldo · crontab -r (¡cuidado!)
  MIN HORA DÍA MES DÍASEM comando      * , - /      @reboot @daily @hourly @weekly
  0 2 * * * · */15 * * * * · 0 18 * * 1-5 · 0 0 1 * * · 0 9,13 * * *
  PATH=… · SHELL=/bin/bash · MAILTO="" · comando >> log 2>&1 · \%
  /etc/crontab y /etc/cron.d/ (con usuario) · /etc/cron.daily/ … · journalctl -u cron

Dónde leerlo:

  man 5 crontab   →  /^ +The time and date fields   (los cinco campos, y el % y los atajos)
  man crontab     →  /-e   /-l   /-r     (el comando)
  man cron        →  cómo funciona el servicio

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() { printf '# tareas.cron: tus líneas de práctica (no se instalan)\n' > tareas.cron; }

# ¿hay en tareas.cron una línea con estos campos (con alternativas) que corra algo que contenga TEXTO?
# _linea TEXTO MIN HORA DIA MES SEM   (cada campo puede traer alternativas con |)
_linea() {
    local txt=$1; shift
    awk -v txt="$txt" -v m="$1" -v h="$2" -v d="$3" -v me="$4" -v s="$5" '
        function ok(v, alts,   a, n, i) { n = split(alts, a, "|"); for (i = 1; i <= n; i++) if (tolower(v) == a[i]) return 1; return 0 }
        /^[[:space:]]*#/ || NF < 6 { next }
        index($0, txt) && ok($1, m) && ok($2, h) && ok($3, d) && ok($4, me) && ok($5, s) { hay = 1 }
        END { exit !hay }' tareas.cron 2>/dev/null
}
_instalada() { crontab -l 2>/dev/null | grep -F 'aula-cron'; }

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="el servicio, tu crontab y los del sistema"
DEMO_CMD[1]='systemctl is-active cron
crontab -l 2>&1 | head -5
ls /etc/cron.d /etc/cron.daily
grep -v "^#" /etc/crontab | grep .'
DEMO_TXT[1]="cron está corriendo. Tu crontab puede estar vacío ('no crontab for…'). Los del sistema
están en /etc/cron.d y /etc/cron.daily (logrotate, apt…). /etc/crontab tiene el campo extra
del usuario (root) antes del comando."

DEMO_TIT[2]="leer líneas de cron en voz alta"
DEMO_UNO[2]=1
DEMO_CMD[2]='while read -r mi ho di me se cmd; do
  printf "%-14s → minuto %s, hora %s, día %s, mes %s, día de semana %s: %s\n" "$mi $ho $di $me $se" "$mi" "$ho" "$di" "$me" "$se" "$cmd"
done <<EOF
30 2 * * * respaldo
*/15 * * * * chequeo
0 18 * * 1-5 informe
0 0 1 * * factura
EOF'
DEMO_TXT[2]="Cada línea, campo por campo. Leela así hasta que te salga sola: 'minuto 30, hora 2, cualquier
día, cualquier mes, cualquier día de la semana' → todos los días a las 2:30."

DEMO_TIT[3]="por dentro: el entorno de una tarea de cron"
DEMO_UNO[3]=1
DEMO_CMD[3]='echo "tu terminal:  PATH=$PATH"
echo "             SHELL=$SHELL"
env -i HOME="$HOME" LOGNAME="$USER" PATH=/usr/bin:/bin SHELL=/bin/sh /bin/sh -c "echo \"como cron:    PATH=\$PATH\"; echo \"             SHELL=\$SHELL  carpeta=\$(pwd)\"" '
DEMO_TXT[3]="Simulamos el entorno de cron (env -i lo vacía y le damos lo poco que da cron). El PATH es corto,
la shell es sh y la carpeta es el home: lo que dependa de tu .bashrc, de ~/bin o de la carpeta
actual, en cron falla."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=respuesta
PASO_TXT[1]="¿Está corriendo el servicio cron en esta máquina? (lo que dice systemctl is-active cron)"
PASO_RESP[1]='@systemctl is-active cron'
PASO_AYUDA[1]="systemctl is-active, como en la lección de systemd (sin --user: es del sistema)."
PASO_AYUDA2[1]="cron es un servicio del sistema: systemctl is-active cron contesta con una palabra."
PASO_SOL[1]='systemctl is-active cron'
PASO_OK[1]="active: cron se despierta cada minuto y revisa los crontab. Si estuviera parado, ninguna
tarea programada correría (y nadie te avisaría).
En otras distros el servicio se llama crond."

PASO_TIPO[2]=uso
PASO_TXT[2]="Mirá tu crontab (seguramente está vacío)."
PASO_USO[2]='crontab +-l'
PASO_RC_LIBRE[2]=1
PASO_AYUDA[2]="crontab, con la opción de listar."
PASO_AYUDA2[2]="crontab -l muestra tu lista. Si nunca la usaste: 'no crontab for USUARIO' (y sale con
error, que está bien)."
PASO_SOL[2]='crontab -l 2>/dev/null; true'
PASO_OK[2]="Esa es tu lista. Antes de tocarla, siempre:  crontab -l > ~/crontab.bak
crontab -e la abre en tu editor; crontab -r la BORRA entera sin preguntar (la r está al lado
de la e en el teclado)."

PASO_TXT[3]="En tareas.cron (solo un archivo de práctica, no se instala) escribí la línea que corre
/usr/local/bin/respaldo.sh todos los días a las 2:30."
PASO_AYUDA[3]="Cinco campos: minuto, hora, día del mes, mes y día de la semana, y después el comando."
PASO_AYUDA2[3]="Minuto 30, hora 2, y * en los otros tres (cualquier día, mes y día de la semana):
echo '30 2 * * * /usr/local/bin/respaldo.sh' >> tareas.cron"
PASO_SOL[3]="echo '30 2 * * * /usr/local/bin/respaldo.sh' >> tareas.cron"
PASO_OK[3]="30 2 * * *: a las 2:30, todos los días. La ruta completa del script, porque el PATH de cron
es mínimo.
Con * 2 * * * habría corrido 60 veces: cada minuto entre las 2:00 y las 2:59."
verificar_3() { if _linea respaldo.sh 30 2 '*' '*' '*'; then pass "la línea del respaldo diario a las 2:30"; else fail "la línea del respaldo diario a las 2:30" "30 2 * * * …respaldo.sh" "no hay una línea así"; fi; }

PASO_TXT[4]="Agregá a tareas.cron una línea que corra /usr/local/bin/chequeo.sh cada 15 minutos."
PASO_AYUDA[4]="Hay una forma de decir 'cada N' en el campo de los minutos."
PASO_AYUDA2[4]="*/15 en el minuto es 'cada 15' (0, 15, 30 y 45). El resto, *."
PASO_SOL[4]="echo '*/15 * * * * /usr/local/bin/chequeo.sh' >> tareas.cron"
PASO_OK[4]="*/15 * * * *: en los minutos 0, 15, 30 y 45 de cada hora. Escribir 0,15,30,45 era lo mismo.
Para cada 15 minutos pero solo de día: */15 8-20 * * *
Con 15 * * * * habría corrido una vez por hora (en el minuto 15), no cada 15 minutos."
verificar_4() { if _linea chequeo.sh '*/15|0,15,30,45' '*' '*' '*' '*'; then pass "la línea del chequeo cada 15 minutos"; else fail "la línea del chequeo cada 15 minutos" "*/15 * * * * …chequeo.sh" "no hay una línea así"; fi; }

PASO_TXT[5]="Una más: /usr/local/bin/informe.sh de lunes a viernes a las 18:00."
PASO_AYUDA[5]="El quinto campo es el día de la semana: 1 es lunes. Y un rango se escribe con guion."
PASO_AYUDA2[5]="Minuto 0, hora 18, día y mes *, día de la semana 1-5 (de lunes a viernes; mon-fri también
sirve): 0 18 * * 1-5"
PASO_SOL[5]="echo '0 18 * * 1-5 /usr/local/bin/informe.sh' >> tareas.cron"
PASO_OK[5]="0 18 * * 1-5: a las 18:00, solo los días hábiles. 0 y 7 son domingo, 6 es sábado.
Con 18 * * * 1-5 (el minuto y la hora al revés), habría corrido a las 18 de cada hora… que no
existe: cron no lo habría corrido nunca."
verificar_5() { if _linea informe.sh '0|00' 18 '*' '*' '1-5|mon-fri|1,2,3,4,5'; then pass "la línea del informe de lunes a viernes a las 18"; else fail "la línea del informe de lunes a viernes a las 18" "0 18 * * 1-5 …informe.sh" "no hay una línea así"; fi; }

PASO_TXT[6]="Y /usr/local/bin/factura.sh el día 1 de cada mes, a medianoche."
PASO_AYUDA[6]="Ahora el que no es * es el día del mes."
PASO_AYUDA2[6]="Minuto 0, hora 0, día del mes 1, mes y día de la semana *: 0 0 1 * *  (o el atajo @monthly)."
PASO_SOL[6]="echo '0 0 1 * * /usr/local/bin/factura.sh' >> tareas.cron"
PASO_OK[6]="0 0 1 * *: a las 00:00 del día 1. @monthly hace exactamente eso.
Si además pusieras un día de la semana (0 0 1 * 1), cron correría el 1 Y todos los lunes: con
los dos campos, alcanza con que se cumpla UNO."
verificar_6() {
    if _linea factura.sh '0|00' '0|00' 1 '*' '*' || grep -qE '^@monthly .*factura\.sh' tareas.cron 2>/dev/null; then pass "la línea de la factura del día 1"
    else fail "la línea de la factura del día 1" "0 0 1 * * …factura.sh" "no hay una línea así"; fi
}

PASO_TIPO[7]=respuesta
PASO_TXT[7]="En el quinto campo (día de la semana), ¿qué día es el 0?"
PASO_RESP[7]='domingo|el domingo|sunday|sun'
PASO_AYUDA[7]="man 5 crontab, en la tabla de los campos."
PASO_AYUDA2[7]="Los días van de 0 a 7, empezando por el día que en inglés empieza la semana. El 7 es el mismo
que el 0."
PASO_SOL[7]='echo domingo'
PASO_OK[7]="Domingo (y el 7 también). Lunes es 1, sábado 6. Con nombres en inglés (sun, mon…) no hay
que acordarse de los números.
15 4 * * 0 es 'los domingos a las 4:15'."

PASO_TXT[8]="Ahora una tarea DE VERDAD en tu crontab: que cada minuto agregue la fecha (date) al final de
latido.log en ESTA carpeta (con su ruta completa). Terminá la línea con el comentario # aula-cron,
para reconocerla."
PASO_AYUDA[8]="crontab -e y agregás la línea; o, sin editor: (crontab -l; echo 'LÍNEA') | crontab -"
PASO_AYUDA2[8]="La línea: * * * * * date >> RUTA/latido.log # aula-cron  (RUTA es la de pwd: cron corre en tu
home, no acá). Sin editor, conservando lo que ya tenías:
( crontab -l 2>/dev/null; echo \"* * * * * date >> \$PWD/latido.log # aula-cron\" ) | crontab -"
PASO_SOL[8]="( crontab -l 2>/dev/null; echo \"* * * * * date >> \$PWD/latido.log # aula-cron\" ) | crontab -"
PASO_OK[8]="crontab -l ya la muestra. En el próximo cambio de minuto, cron la corre por primera vez.
Con 'latido.log' sin ruta, el archivo habría aparecido en tu home (ahí corre cron).
crontab - (con guion) lee la lista nueva de la entrada: así se instala desde un script."
verificar_8() {
    local l; l=$(_instalada)
    [ -n "$l" ] || { fail "hay una tarea # aula-cron en tu crontab" "la línea del latido" "no está"; return; }
    pass "hay una tarea # aula-cron en tu crontab"
    if [[ $l == '* * * * *'* ]] && [[ $l == *"$(pwd -P)/latido.log"* || $l == *"$PWD/latido.log"* ]]; then pass "corre cada minuto y escribe en latido.log de esta carpeta"
    else fail "corre cada minuto y escribe en latido.log de esta carpeta" "* * * * * … >> $PWD/latido.log" "$l"; fi
}

PASO_TXT[9]="Esperá a que cron la corra (hasta un minuto) y comprobá que latido.log ya tiene al menos una
línea. Mirá también el registro: journalctl -u cron -n 5"
PASO_AYUDA[9]="Es esperar: cron se despierta al cambiar de minuto."
PASO_AYUDA2[9]="cat latido.log cuando pase el minuto. En journalctl -u cron vas a ver una línea por ejecución:
(TU_USUARIO) CMD (date >> …)."
PASO_SOL[9]='for i in $(seq 75); do [ -s latido.log ] && break; sleep 1; done; true'
PASO_OK[9]="latido.log tiene la fecha: cron corrió la tarea, sin terminal, como vos.
journalctl -u cron muestra cada ejecución: así se comprueba que una tarea corrió, aunque no
deje nada a la vista. Si no aparecía nada, ahí estaría el error."
verificar_9() { if [ -s latido.log ]; then pass "cron corrió la tarea (latido.log tiene algo)"; else fail "cron corrió la tarea (latido.log tiene algo)" "al menos una línea" "vacío o no existe: ¿pasó el minuto?"; fi; }

PASO_TIPO[10]=respuesta
PASO_TXT[10]="Si en la línea hubieras puesto date +%F, ¿qué carácter tendrías que escapar con una barra
para que cron no la corte?"
PASO_RESP[10]='%|el %|porcentaje|el porcentaje'
PASO_AYUDA[10]="Para cron, ese carácter significa 'nueva línea' en el comando."
PASO_AYUDA2[10]="man 5 crontab: en el comando, un % sin escapar termina el comando (lo que sigue va como
entrada). Se escribe \\%."
PASO_SOL[10]='echo %'
PASO_OK[10]="El %: date +\\%F. Es el error más raro de cron, porque en la terminal anda perfecto.
Sin la barra, cron corta el comando en el % y le pasa el resto como entrada: date recibe '+'.
La forma más prolija: poner el comando en un script (ahí % es normal) y llamar al script."

PASO_TXT[11]="Para terminar, sacá de tu crontab la tarea # aula-cron (sin tocar lo que ya tuvieras)."
PASO_AYUDA[11]="crontab -e y borrás la línea; o filtrás con grep -v y la volvés a instalar."
PASO_AYUDA2[11]="crontab -l | grep -v 'aula-cron' | crontab -  (lista actual, sin esa línea, como lista nueva).
Ojo: crontab -r borraría TODO."
PASO_SOL[11]="crontab -l 2>/dev/null | grep -v 'aula-cron' | crontab -"
PASO_OK[11]="La tarea ya no está; lo demás de tu crontab, intacto. latido.log deja de crecer.
Es el mismo patrón que para agregar: leer la lista, cambiarla, y volver a instalarla entera.
Para el sistema (con root), las tareas van en /etc/cron.d/, con el usuario antes del comando."
verificar_11() { if [ -z "$(_instalada)" ]; then pass "ya no hay tareas # aula-cron"; else fail "ya no hay tareas # aula-cron" "la línea fuera del crontab" "sigue"; fi; }

cierre() {
    cat <<'EOF'
  1. ¿Qué significa cada uno de los cinco campos? ¿Qué hace */15 en el primero?
  2. ¿Por qué * 2 * * * no es 'una vez a las 2'?
  3. ¿Por qué una tarea que anda en la terminal puede fallar en cron? Nombrá dos razones.
  4. ¿Adónde va lo que imprime una tarea de cron, y cómo sabés si corrió?
  5. ¿Qué diferencia hay entre crontab -e, crontab ARCHIVO y crontab -r?
EOF
}
