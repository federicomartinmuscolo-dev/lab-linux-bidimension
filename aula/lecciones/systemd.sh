# Lección del Aula · systemd: servicios, timers y el journal (desbloquea "systemd")
# Versión 3: la lección corta (~30 min). Teoría por partes, demos "por dentro", pista en dos niveles.
# Sin root: todo con la instancia de usuario (systemctl --user). Las unidades de práctica se
# llaman aula-eco y aula-foto; el último paso las saca, y rehacer la lección también.
LECCION_ID=systemd
LECCION_VERSION=3
LECCION_TITULO="systemd: servicios, timers y el journal (systemctl --user)"
LECCION_ATOMO=systemd
LECCION_MINUTOS=30
LECCION_COMANDOS="systemctl journalctl systemd-analyze systemd-run"
LECCION_REQUIERE="systemctl journalctl"
LECCION_INSTALAR="(hace falta systemd: en WSL, systemd=true en /etc/wsl.conf)"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: systemd administra UNIDADES"
teoria_1() {
    cat <<'EOF'
systemd es el PID 1 de Ubuntu (lección de procesos): lo primero que arranca y el que arranca
todo lo demás. Pero no lanza programas sueltos: administra UNIDADES, cada una descrita en
un archivo de texto chico. El tipo va en la extensión:

   .service    un programa que corre: ssh, cron, nginx, tu script
   .timer      un reloj que arranca un .service cuando toca (el reemplazo moderno de cron)
   .target     un grupo de unidades, un 'momento' del arranque: multi-user.target,
               graphical.target. Para el que lo administra, hace el papel de los 'runlevels'
   .socket, .mount, .path…   otras formas de arrancar cosas (por conexión, por montaje…)

Hay DOS instancias de systemd corriendo:

   la del SISTEMA (PID 1)       servicios de toda la máquina, como root
      archivos: /usr/lib/systemd/system (los de los paquetes, no se tocan)
                /etc/systemd/system     (los tuyos, y los cambios a los de paquetes)
      se maneja con:  systemctl …        (cambiar cosas pide root)

   la del USUARIO (una por usuario con sesión: systemd --user)
      servicios tuyos, con tu identidad. No hace falta root
      archivos: ~/.config/systemd/user
      se maneja con:  systemctl --user …

   Es el MISMO programa con las mismas reglas: lo que practicás con --user es lo que en el
   examen (y en un servidor) hacés sin --user y con sudo. Por eso esta lección usa --user.

Dos ideas que hay que separar desde el principio:

   ARRANCAR (start / stop)        ahora mismo. No dice nada del próximo arranque
   HABILITAR (enable / disable)   que arranque solo en el próximo inicio (o en la próxima
                                  sesión, en --user). No lo arranca ahora

   Un servicio puede estar corriendo y deshabilitado, o habilitado y parado. Para las dos
   cosas a la vez: enable --now (y disable --now).

Demo 1: las dos instancias, y una unidad del sistema por dentro.
EOF
}

TEORIA_TIT[2]="systemctl: mirar y manejar"
teoria_2() {
    cat <<'EOF'
Mirar (esto no pide root, ni siquiera para las del sistema):

   systemctl status ssh              estado, PID principal, memoria y las últimas líneas
                                     del log. Lo primero que se mira cuando algo falla
   systemctl is-active ssh           una palabra: active, inactive, failed…  (para scripts)
   systemctl is-enabled ssh          enabled, disabled, static, masked…
   systemctl list-units --type=service              las cargadas (corriendo o fallidas)
   systemctl list-units --type=service --state=failed   solo las que fallaron
   systemctl list-unit-files --type=service   todas las que existen, y si están habilitadas
   systemctl cat ssh                 el archivo de la unidad (y sus agregados)
   systemctl show ssh -p MainPID,Restart   propiedades sueltas (--value: solo el valor)

Manejar (en el sistema, con sudo; con --user, no):

   start · stop · restart          arrancar, parar, parar y arrancar
   reload                          que relea su configuración sin cortar (si sabe)
   enable · disable [--now]        habilitar o no para el próximo arranque
   mask · unmask                   que NO se pueda arrancar ni a mano (enlace a /dev/null)
   daemon-reload                   releer los ARCHIVOS de unidad después de editarlos
   reset-failed                    olvidar que una unidad falló

   ¿Qué hace enable por dentro? Crea un enlace simbólico (lección de enlaces) en la carpeta
   NOMBRE.target.wants/ del target que dice la unidad en [Install]. Cuando ese target
   arranca, arranca lo que tiene 'wanted'. disable borra el enlace. Nada más.

   systemctl --user link /ruta/x.service   usar un archivo que está FUERA de las carpetas de
                                            systemd (lo enlaza en ~/.config/systemd/user)

Demos 2 y 3: status e is-active de un servicio del sistema, y lo que hace enable.
EOF
}

TEORIA_TIT[3]="Escribir un servicio: [Unit], [Service] e [Install]"
teoria_3() {
    cat <<'EOF'
Un .service tiene tres secciones. Esto es un servicio completo:

   [Unit]
   Description=Eco: escribe un latido cada 5 segundos
   After=network.target           ordenar: arrancar DESPUÉS de esto (no lo arranca)

   [Service]
   Type=simple                    el programa queda corriendo (lo más común)
   ExecStart=/home/alumno/eco.sh  ¡ruta COMPLETA! systemd no usa tu PATH ni tu carpeta
   Restart=on-failure             si termina con error, volver a arrancarlo
   RestartSec=3                   esperando 3 segundos
   Environment=MODO=prueba        variables de entorno

   [Install]
   WantedBy=default.target        qué target lo 'quiere' cuando lo habilitás
                                  (default.target en --user; multi-user.target en sistema)

   Type=oneshot     corre, termina, y listo (para tareas: un respaldo, una limpieza)
   Restart=always   volver a arrancarlo siempre, aunque haya terminado bien
   User=www-data    (solo en el sistema) correr con otra identidad

Lo que el programa escribe en la salida (echo) va al JOURNAL, el registro de systemd: no
hace falta que tu script maneje archivos de log.

El ciclo de trabajo, siempre igual:

   1. escribir o editar el archivo
   2. systemctl --user daemon-reload      ← si cambiaste un archivo que ya estaba cargado
   3. systemctl --user start x  (o restart)
   4. systemctl --user status x  /  journalctl --user -u x

   Sin daemon-reload, systemd sigue usando la versión VIEJA del archivo (y status te avisa:
   'unit file changed on disk').

En el sistema, para cambiar un servicio de un paquete NO se edita /usr/lib: se usa
systemctl edit ssh, que crea un agregado (drop-in) en /etc/systemd/system/ssh.service.d/.

Demo 4: un servicio de usuario completo, arrancado con systemd-run (sin archivo).
EOF
}

TEORIA_TIT[4]="Timers: el cron de systemd"
teoria_4() {
    cat <<'EOF'
Un .timer arranca el .service de su MISMO nombre (respaldo.timer → respaldo.service).
El servicio suele ser Type=oneshot, y el que se habilita es el TIMER, no el servicio.

   [Unit]
   Description=Respaldo diario

   [Timer]
   OnCalendar=*-*-* 03:30:00     en una fecha y hora del calendario
   Persistent=true               si la máquina estaba apagada a esa hora, correrlo al volver

   [Install]
   WantedBy=timers.target

Las expresiones de OnCalendar:  DíaSemana Año-Mes-Día Hora:Minuto:Segundo

   *-*-* 03:30:00           todos los días a las 3:30          (= daily, a las 00:00)
   Mon *-*-* 08:15:00       los lunes a las 8:15                Mon..Fri  de lunes a viernes
   *-*-01 00:00:00          el 1 de cada mes                    (= monthly)
   *:0/15                   cada 15 minutos (minuto 0, 15, 30, 45)
   hourly · daily · weekly  atajos

   systemd-analyze calendar 'Mon *-*-* 08:15'     ¿está bien escrita? ¿cuándo toca?

O relativo a un momento (monotónicos):

   OnBootSec=5min           5 minutos después de arrancar la máquina
   OnUnitActiveSec=1h       una hora después de la última vez que corrió

Verlos:   systemctl list-timers  (--user)   cuándo tocan, y cuándo corrieron por última vez

¿Y cron? Sigue existiendo (crontab -e) y la LFCS lo pide. Los timers ganan en que cada
ejecución queda en el journal, se ve si falló, Persistent recupera lo perdido y se prueban
a mano con systemctl start x.service.

Demo 5: systemd-analyze calendar con varias expresiones.
EOF
}

TEORIA_TIT[5]="journalctl, errores típicos y dónde leerlo"
teoria_5() {
    cat <<'EOF'
journalctl lee el journal: lo que escriben los servicios, el kernel y systemd.
   journalctl -u ssh  [--user -u aula-eco]   los mensajes de una unidad
   -n 20 las últimas · -f seguir en vivo · --since '1 hour ago' · -p err solo errores
   -b desde el último arranque · -o cat solo los mensajes · --no-pager sin less
   Demo 6.

Errores típicos:
  ✘ ExecStart=eco.sh   y 'Executable path is not absolute'   → la ruta completa
  ✘ editaste la unidad y sigue igual: tiene la vieja   → daemon-reload, después restart
  ✘ enable x   y 'x no corre': enable es para el PRÓXIMO arranque  → start, o enable --now
  ✘ habilitaste el .service del timer: el que se habilita y arranca es el .timer
  ✘ el servicio queda en 'failed'      → systemctl status x  y  journalctl -u x -n 50
  ✘ sin --user en tus unidades: son dos systemd distintos, cada uno ve las suyas

Machete:
  systemctl [--user] status · is-active · start / stop / restart · enable / disable [--now]
  systemctl [--user] daemon-reload · list-units --type=service · list-timers · link RUTA
  systemd-analyze calendar 'EXPR'      probar una expresión de OnCalendar

Dónde leerlo:

  man systemctl  →  /^ *enable   /daemon-reload   ·   man systemd.service  →  /Restart=
  man systemd.timer  →  /OnCalendar=   ·   man systemd.time  →  /CALENDAR EVENTS
  man journalctl  →  /-u   /--since   /-p

Con esto ya podés ir a los pasos: aula paso
EOF
}

# ── práctica ───────────────────────────────────────────────────────────────
_limpiar_unidades() {
    local u
    for u in aula-eco.service aula-foto.timer aula-foto.service; do
        systemctl --user disable --now "$u" >/dev/null 2>&1
        rm -f "$HOME/.config/systemd/user/$u"
    done
    systemctl --user daemon-reload >/dev/null 2>&1
    systemctl --user reset-failed aula-eco.service aula-foto.service >/dev/null 2>&1
    return 0
}

preparar() {
    _limpiar_unidades
    cat > eco.sh <<'EOF'
#!/bin/bash
# eco: escribe un latido cada 5 segundos (y se corta solo a la media hora)
for (( i = 1; i <= 360; i++ )); do
    echo "latido $i"
    sleep 5
done
EOF
    cat > foto.sh <<'EOF'
#!/bin/bash
# foto: anota la hora en fotos.log y termina
cd "${0%/*}" && date '+%F %T' >> fotos.log
EOF
    chmod +x eco.sh foto.sh
}

_u() { systemctl --user "$@" 2>/dev/null; }
_prop() { systemctl --user show "$1" -p "$2" --value 2>/dev/null; }

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="las dos instancias, y una unidad del sistema por dentro"
DEMO_CMD[1]='ps -o pid,user,cmd -C systemd
systemctl cat systemd-journald.service | head -16'
DEMO_TXT[1]="Hay un systemd como PID 1 (root) y otro por cada usuario con sesión (systemd --user).
El archivo de una unidad es texto común, con secciones [Unit], [Service] e [Install]: lo que
vas a escribir en esta lección."

DEMO_TIT[2]="status e is-active de un servicio del sistema (sin root)"
DEMO_CMD[2]='systemctl status systemd-journald --no-pager -n 3
systemctl is-active systemd-journald
systemctl is-enabled systemd-journald
systemctl list-units --type=service --state=failed --no-legend | head -5'
DEMO_TXT[2]="status junta todo: si está cargado, activo, desde cuándo, el PID principal y las
últimas líneas del log. is-active e is-enabled dan una sola palabra, para scripts. 'static'
quiere decir que no tiene [Install]: no se habilita, lo arranca otra unidad."

DEMO_TIT[3]="por dentro: enable es un enlace simbólico"
DEMO_UNO[3]=1
DEMO_CMD[3]='printf "[Service]\nExecStart=/bin/sleep 60\n[Install]\nWantedBy=default.target\n" > demo-lab.service
systemctl --user link "$PWD/demo-lab.service" 2>&1
systemctl --user enable demo-lab 2>&1
ls -l ~/.config/systemd/user/default.target.wants/ | grep demo-lab
systemctl --user is-active demo-lab
systemctl --user disable demo-lab 2>&1'
DEMO_TXT[3]="link puso un enlace al archivo en ~/.config/systemd/user. enable no arrancó nada: creó
OTRO enlace, en default.target.wants/, que es lo que systemd mira al arrancar. Por eso
is-active dice inactive. disable borró los enlaces."

DEMO_TIT[4]="un servicio al vuelo con systemd-run, y su journal"
DEMO_UNO[4]=1
DEMO_CMD[4]='systemd-run --user --unit=demo-vuelo -q bash -c "echo hola desde systemd; echo mi PID es \$\$"
sleep 1
systemctl --user status demo-vuelo --no-pager 2>&1 | head -4
journalctl --user -u demo-vuelo -o cat --no-pager | tail -3'
DEMO_TXT[4]="systemd-run creó un servicio temporal (sin escribir archivo) y lo arrancó. Lo que el
programa escribió con echo no fue a la pantalla: fue al journal. Ya terminó, así que status
lo muestra inactivo (o directamente no lo encuentra), pero su log queda."

DEMO_TIT[5]="systemd-analyze calendar: probar expresiones de OnCalendar"
DEMO_CMD[5]='systemd-analyze calendar "*-*-* 03:30" "Mon..Fri 08:15" "*:0/15" weekly 2>&1 | grep -E "Original|Normalized|Next"'
DEMO_TXT[5]="Para cada expresión, la forma normalizada (como la entiende systemd) y la próxima vez
que toca. Antes de poner un OnCalendar en un timer, probalo así: si está mal escrita, acá da
error."

DEMO_TIT[6]="el journal de una unidad: -n, -o cat, --since"
DEMO_CMD[6]='journalctl --user -u demo-vuelo --no-pager -n 3
journalctl --user -u demo-vuelo -o cat --no-pager --since "10 min ago"
journalctl --user -p err --since today --no-pager | tail -3'
DEMO_TXT[6]="-n limita a las últimas líneas; -o cat deja solo el mensaje (sin fecha, máquina ni
proceso); --since filtra por tiempo. -p err muestra solo errores: si no hay ninguno de hoy,
no aparece nada (o '-- No entries --')."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TXT[1]="Escribí la unidad aula-eco.service (acá, en esta carpeta) para que corra eco.sh: con una
descripción, Type=simple, y que se pueda habilitar para tu sesión (default.target). Ojo:
ExecStart necesita la ruta COMPLETA de eco.sh."
PASO_AYUDA[1]="Tres secciones: [Unit] con Description, [Service] con Type y ExecStart, e [Install]
con WantedBy."
PASO_AYUDA2[1]="La ruta completa es la de pwd más /eco.sh. Con un editor, o con printf y \$PWD:
printf '[Unit]\\nDescription=Eco\\n[Service]\\nType=simple\\nExecStart=%s/eco.sh\\n[Install]\\nWantedBy=default.target\\n' \"\$PWD\" > aula-eco.service"
PASO_SOL[1]="printf '[Unit]\nDescription=Eco de práctica\n[Service]\nType=simple\nExecStart=%s/eco.sh\n[Install]\nWantedBy=default.target\n' \"\$PWD\" > aula-eco.service"
PASO_OK[1]="aula-eco.service tiene las tres secciones: qué es ([Unit]), cómo se corre ([Service]) y
quién lo quiere al habilitarlo ([Install]).
Con ExecStart=eco.sh (sin ruta), systemd la rechazaba: no usa tu carpeta ni tu PATH.
En el sistema sería igual, en /etc/systemd/system y con WantedBy=multi-user.target."
verificar_1() {
    [ -f aula-eco.service ] || { fail "existe aula-eco.service" "el archivo de la unidad" "no existe"; return; }
    local f=aula-eco.service exe
    grep -qx '\[Service\]' $f && pass "tiene la sección [Service]" || fail "tiene la sección [Service]" "[Service]" "no está"
    exe=$(sed -n 's/^ExecStart=[[:space:]]*//p' $f | head -n1)
    if [ "$exe" = "$PWD/eco.sh" ] || [ "$exe" = "$(pwd -P)/eco.sh" ]; then pass "ExecStart tiene la ruta completa de eco.sh"
    else fail "ExecStart tiene la ruta completa de eco.sh" "$PWD/eco.sh" "${exe:-sin ExecStart}"; fi
    grep -q '^Type=simple' $f && pass "Type=simple" || fail "Type=simple" "Type=simple" "$(grep '^Type=' $f || echo 'no está')"
    grep -q '^WantedBy=default.target' $f && pass "[Install] con WantedBy=default.target" || fail "[Install] con WantedBy=default.target" "WantedBy=default.target" "$(grep '^WantedBy=' $f || echo 'no está')"
}

PASO_TXT[2]="Hacé que tu systemd conozca aula-eco.service (el archivo está FUERA de sus carpetas) y
arrancalo."
PASO_AYUDA[2]="Hay un subcomando para usar un archivo de otra carpeta, y después start."
PASO_AYUDA2[2]="systemd busca unidades en ~/.config/systemd/user. link pone ahí un enlace a tu archivo
(con la ruta completa). Después start. En dos líneas:
systemctl --user link \"\$PWD/aula-eco.service\"   y   systemctl --user start aula-eco"
PASO_SOL[2]='systemctl --user link "$PWD/aula-eco.service" 2>/dev/null; systemctl --user start aula-eco'
PASO_OK[2]="aula-eco está active (running): systemd lanzó eco.sh y lo vigila.
El enlace quedó en ~/.config/systemd/user/aula-eco.service. Copiar el archivo ahí también
servía (y es lo que se hace en /etc/systemd/system para el sistema).
Mirá systemctl --user status aula-eco: el PID, la memoria y los últimos latidos."
verificar_2() {
    check_eq "aula-eco está activo" active "$(_u is-active aula-eco)"
    local fr; fr=$(readlink -f "$(_prop aula-eco FragmentPath)" 2>/dev/null)
    check_eq "la unidad cargada es la de esta carpeta" "$(pwd -P)/aula-eco.service" "$fr"
}

PASO_TIPO[3]=uso
PASO_TXT[3]="Leé lo que escribió aula-eco, en el journal."
PASO_USO[3]='journalctl .*(--user|--user-unit).*aula-eco|journalctl .*aula-eco.*--user'
PASO_AYUDA[3]="journalctl, con la opción de tu instancia y la de 'una unidad'."
PASO_AYUDA2[3]="Lo que eco.sh escribe con echo no va a la pantalla ni a un archivo: va al journal.
journalctl --user muestra el tuyo, y -u filtra una unidad. Con -f lo seguís en vivo:
journalctl --user -u aula-eco -n 5"
PASO_SOL[3]='journalctl --user -u aula-eco -n 3 --no-pager'
PASO_OK[3]="Ahí están los latidos, con fecha, máquina y el nombre del proceso.
eco.sh no maneja ningún archivo de log: systemd captura su salida. Con -f lo seguís en vivo;
con -o cat ves solo los mensajes; con --since '5 min ago', solo lo reciente."

PASO_TXT[4]="Habilitá aula-eco para que arranque solo en tu próxima sesión."
PASO_AYUDA[4]="El subcomando del próximo arranque (no es start)."
PASO_AYUDA2[4]="enable crea un enlace en default.target.wants/ (por el WantedBy de [Install]). No lo
arranca ahora: eso ya lo hiciste con start. systemctl --user enable aula-eco"
PASO_SOL[4]='systemctl --user enable aula-eco 2>/dev/null'
PASO_OK[4]="is-enabled dice enabled: hay un enlace en ~/.config/systemd/user/default.target.wants/.
start es AHORA; enable es el PRÓXIMO arranque. Para las dos cosas juntas: enable --now.
Si faltaba [Install], enable se quejaba: no sabría dónde poner el enlace."
verificar_4() { check_eq "aula-eco está habilitado" enabled "$(_u is-enabled aula-eco)"; }

PASO_TXT[5]="Cambiá aula-eco.service para que, si eco.sh termina con ERROR, systemd lo vuelva a
arrancar. Y que systemd tome el cambio."
PASO_AYUDA[5]="Una línea en [Service], y después releer los archivos de unidad."
PASO_AYUDA2[5]="Restart=on-failure va en [Service]. Pero systemd tiene cargada la versión vieja del
archivo: hasta que no corras systemctl --user daemon-reload, no se entera. Agregar la línea:
sed -i '/^ExecStart=/a Restart=on-failure' aula-eco.service"
PASO_SOL[5]="sed -i '/^ExecStart=/a Restart=on-failure' aula-eco.service; systemctl --user daemon-reload"
PASO_OK[5]="systemctl --user show aula-eco -p Restart ahora dice on-failure.
Sin daemon-reload decía no: el archivo cambió en el disco, pero systemd seguía con lo que
había leído (status te avisa: 'changed on disk'). Para que el proceso use la versión nueva,
además, restart."
verificar_5() {
    grep -q '^Restart=on-failure' aula-eco.service 2>/dev/null && pass "el archivo tiene Restart=on-failure" || fail "el archivo tiene Restart=on-failure" "Restart=on-failure en [Service]" "no está"
    check_eq "systemd ya tomó el cambio" on-failure "$(_prop aula-eco Restart)"
}

PASO_TXT[6]="Pará aula-eco (sin deshabilitarlo)."
PASO_AYUDA[6]="El opuesto de start."
PASO_AYUDA2[6]="stop termina el servicio ahora (le manda TERM al proceso, lección de procesos). No toca
el enlace de enable: en la próxima sesión arrancaría igual. systemctl --user stop aula-eco"
PASO_SOL[6]='systemctl --user stop aula-eco'
PASO_OK[6]="aula-eco está inactive, pero sigue enabled: parado ahora, arranca en la próxima sesión.
Restart=on-failure no lo volvió a levantar: un stop a mano no es una falla.
Con kill -9 al proceso, en cambio, systemd lo habría vuelto a arrancar."
verificar_6() {
    check_eq "aula-eco está parado" inactive "$(_u is-active aula-eco)"
    check_eq "y sigue habilitado" enabled "$(_u is-enabled aula-eco)"
}

PASO_TXT[7]="Un timer: escribí aula-foto.service (Type=oneshot, que corra foto.sh) y aula-foto.timer
que lo dispare cada 2 minutos con OnCalendar. Enlazá los dos y arrancá el timer."
PASO_AYUDA[7]="El timer arranca el .service de su mismo nombre. La expresión de 'cada 2 minutos' es
como la de 'cada 15' de la teoría."
PASO_AYUDA2[7]="aula-foto.service: [Service] con Type=oneshot y ExecStart=RUTA/foto.sh. aula-foto.timer:
[Timer] con OnCalendar=*:0/2 e [Install] con WantedBy=timers.target. Después link de los dos
(con la ruta completa) y systemctl --user start aula-foto.timer (el timer, no el service)."
PASO_SOL[7]="printf '[Service]\nType=oneshot\nExecStart=%s/foto.sh\n' \"\$PWD\" > aula-foto.service
printf '[Timer]\nOnCalendar=*:0/2\n[Install]\nWantedBy=timers.target\n' > aula-foto.timer
systemctl --user link \"\$PWD/aula-foto.service\" \"\$PWD/aula-foto.timer\" 2>/dev/null; systemctl --user start aula-foto.timer"
PASO_OK[7]="El timer está active (waiting): esperando el próximo minuto par. Cuando toque, arranca
aula-foto.service, que anota la hora en fotos.log y termina (oneshot).
Para probar el servicio sin esperar: systemctl --user start aula-foto.service.
Para que el timer arranque solo en cada sesión: enable aula-foto.timer (el timer)."
verificar_7() {
    grep -q '^Type=oneshot' aula-foto.service 2>/dev/null && pass "aula-foto.service es oneshot" || fail "aula-foto.service es oneshot" "Type=oneshot" "no está"
    check_eq "aula-foto.timer está activo" active "$(_u is-active aula-foto.timer)"
    local cal; cal=$(sed -n 's/^OnCalendar=[[:space:]]*//p' aula-foto.timer 2>/dev/null | head -n1)
    check_eq "OnCalendar es cada 2 minutos" '*-*-* *:00/2:00' "$(systemd-analyze calendar "$cal" 2>/dev/null | sed -n 's/^ *Normalized form: //p')"
}

PASO_TXT[8]="Escribí en calendario.txt la expresión de OnCalendar para 'todos los lunes a las 08:15'
(probala antes con systemd-analyze calendar)."
PASO_AYUDA[8]="DíaSemana Año-Mes-Día Hora:Minuto. Los días van en inglés y abreviados."
PASO_AYUDA2[8]="La forma es  DíaSemana *-*-* HH:MM  (con * en lo que no importa). El lunes es Mon.
systemd-analyze calendar 'TU EXPRESIÓN' te muestra cómo la entiende y cuándo toca."
PASO_SOL[8]="echo 'Mon *-*-* 08:15' > calendario.txt"
PASO_OK[8]="systemd la normaliza como Mon *-*-* 08:15:00: los lunes de cualquier año y mes, a las 8:15.
De lunes a viernes sería Mon..Fri; dos días, Mon,Thu.
Con crontab, lo mismo es  15 8 * * 1 : otro orden y números en vez de nombres."
verificar_8() {
    [ -f calendario.txt ] || { fail "existe calendario.txt" "la expresión" "no existe"; return; }
    check_eq "la expresión es los lunes a las 08:15" 'Mon *-*-* 08:15:00' "$(systemd-analyze calendar "$(head -n1 calendario.txt | tr -d '\r')" 2>/dev/null | sed -n 's/^ *Normalized form: //p')"
}

PASO_TXT[9]="Para terminar, dejá todo limpio: que aula-eco quede deshabilitado y aula-foto.timer,
parado y deshabilitado (sin que tu systemd los conozca más)."
PASO_AYUDA[9]="disable, con la opción que además para. Para las unidades enlazadas, disable también saca
el enlace de link."
PASO_AYUDA2[9]="disable --now hace stop + disable. En las unidades que agregaste con link, disable
también borra ese enlace, así que systemd deja de conocerlas (is-enabled → not-found):
systemctl --user disable --now aula-eco aula-foto.timer aula-foto.service"
PASO_SOL[9]='systemctl --user disable --now aula-eco.service aula-foto.timer aula-foto.service 2>/dev/null'
PASO_OK[9]="Las tres unidades quedaron paradas y fuera de ~/.config/systemd/user.
En un servidor, para un servicio que no querés que arranque NI a mano: systemctl mask.
Repasá con systemctl --user list-unit-files | grep aula : no debería quedar nada."
verificar_9() {
    local u e
    for u in aula-eco.service aula-foto.timer; do
        e=$(_u is-enabled "$u"); [ "$e" = enabled ] && fail "$u no está habilitado" "disabled o not-found" "$e" || pass "$u no está habilitado"
        e=$(_u is-active "$u"); [ "$e" = active ] && fail "$u no está corriendo" "inactive" "$e" || pass "$u no está corriendo"
    done
}

cierre() {
    cat <<'EOF'
  1. ¿Qué diferencia hay entre start y enable? ¿Qué hace enable por dentro?
  2. ¿Para qué sirve daemon-reload, y qué pasa si te lo olvidás?
  3. ¿Qué va en cada sección de un .service? ¿Por qué ExecStart necesita la ruta completa?
  4. ¿Cómo se relacionan un .timer y su .service? ¿Cuál se habilita?
  5. ¿Dónde va lo que un servicio escribe en la salida, y cómo lo leés?
EOF
}
