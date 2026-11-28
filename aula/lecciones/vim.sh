# Lección del Aula · vim: editar en cualquier servidor (desbloquea "vim")
# Versión 2. Cada paso es una edición en un archivo del sandbox, hecha con vim. El Aula mira el
# archivo y que hayas abierto vim. (Las soluciones de referencia usan vim -es: vim manejado con
# comandos de ex, sin pantalla.)
LECCION_ID=vim
LECCION_VERSION=2
LECCION_TITULO="vim: los modos, moverse, editar, buscar, reemplazar y salir"
LECCION_ATOMO=vim
LECCION_MINUTOS=45
LECCION_COMANDOS="vim vimtutor"
LECCION_REQUIERE="vim"
LECCION_INSTALAR="sudo apt install vim"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: un editor con modos"
teoria_1() {
    cat <<'EOF'
¿Por qué vim, si existe nano? Porque vi (o vim) está en CUALQUIER sistema Unix, incluso en
el más mínimo, en un servidor de rescate o en un contenedor; nano, no siempre. Y crontab -e,
visudo o git commit lo abren si no configuraste otro EDITOR. Tenés que poder, como mínimo,
editar una línea y salir sin romper nada.

La idea que confunde a todos: vim tiene MODOS. Las mismas teclas hacen cosas distintas según
el modo en que estás.

   ┌────────────┐   i  a  o   ┌────────────┐
   │   NORMAL   │ ──────────▶ │  INSERCIÓN │   acá se escribe texto
   │ (moverse,  │ ◀────────── │            │
   │  borrar,   │     Esc     └────────────┘
   │  copiar)   │      :      ┌────────────┐
   │            │ ──────────▶ │  COMANDO   │   :w guardar, :q salir, :%s/a/b/g …
   │            │ ◀────────── │ (abajo, :) │   (Enter lo ejecuta)
   └────────────┘  Enter/Esc  └────────────┘

   vim ARRANCA EN MODO NORMAL: si empezás a escribir, las letras son COMANDOS (la d borra,
   la x borra, la u deshace…). Por eso al principio 'vim hace cosas raras'.

   La regla de supervivencia: ¿perdido? Esc, Esc. Eso te deja en modo normal, siempre.

Salir, la pregunta más famosa de internet:

   :wq   guardar y salir         :x   lo mismo (solo guarda si cambió)
   :q    salir (si no cambiaste nada)
   :q!   salir SIN guardar (descartar todo)
   :w    guardar y seguir        :w otro.txt   guardar con otro nombre

Demo 1: vim manejado sin pantalla (vim -es), para ver qué hace cada comando.
EOF
}

TEORIA_TIT[2]="Moverse y editar en modo normal"
teoria_2() {
    cat <<'EOF'
Moverse (en modo normal):

   h j k l      izquierda, abajo, arriba, derecha (las flechas también andan)
   w  b         una palabra adelante, una atrás       0  $   principio y fin de la línea
   gg  G        principio y fin del archivo           5G (o :5)   a la línea 5
   Ctrl+f  Ctrl+b    una pantalla adelante, atrás

Entrar a escribir:

   i    antes del cursor          a    después del cursor
   o    una línea NUEVA abajo     O    una línea nueva arriba
   A    al final de la línea      (y Esc para volver a normal)

Editar sin entrar a escribir (verbos):

   x      borrar un carácter        dd    borrar (cortar) la línea
   yy     copiar la línea           p     pegar abajo (P: arriba)
   dw     borrar una palabra        cw    cambiar una palabra (borra y te deja escribiendo)
   u      deshacer                  Ctrl+r   rehacer
   .      repetir el último cambio (el comando más poderoso de vim)

   Con números adelante: 3dd borra tres líneas, 5j baja cinco, 2yy copia dos.

   Y el modo VISUAL, para marcar un pedazo: v (por caracteres), V (por líneas), moverse, y
   después d (borrar), y (copiar) o > (indentar).

Demo 2: dd, yy, p y el número adelante, mirados con vim -es.
EOF
}

TEORIA_TIT[3]="Buscar, reemplazar y los comandos de :"
teoria_3() {
    cat <<'EOF'
Buscar (en modo normal):

   /texto     buscar hacia adelante (Enter)     ?texto   hacia atrás
   n   N      la siguiente coincidencia, la anterior
   *          buscar la palabra que está bajo el cursor

Reemplazar (es sed adentro del editor, lección de sed):

   :s/viejo/nuevo/          en la línea actual, la primera
   :s/viejo/nuevo/g         en la línea actual, todas
   :%s/viejo/nuevo/g        en TODO el archivo (% = todas las líneas)
   :%s/viejo/nuevo/gc       preguntando una por una (c de confirm)
   :5,10s/a/b/g             solo de la línea 5 a la 10

Otros comandos de : que se usan mucho:

   :g/DEBUG/d       borrar todas las líneas que contengan DEBUG (g de global)
   :set number      números de línea (:set nonumber para sacarlos)
   :set paste       antes de pegar texto de afuera (que no se desordene la indentación)
   :e otro.txt      abrir otro archivo     :!ls   correr un comando de la shell
   :help dd         la ayuda de cualquier cosa (:q para salir de la ayuda)

   vim +5 archivo     abrir directo en la línea 5
   vim -R archivo     solo lectura (o view archivo)

Demo 3: :%s con y sin g, y :g/…/d.
EOF
}

TEORIA_TIT[4]="Configurarlo un poco, elegir tu editor y editar archivos de root"
teoria_4() {
    cat <<'EOF'
vim lee ~/.vimrc al arrancar: ahí van tus opciones de siempre (las mismas que :set).

   set number          números de línea
   syntax on           colores según el tipo de archivo (bash, yaml, ini…)
   set expandtab       la tecla Tab escribe espacios (lo que piden YAML y Python)
   set tabstop=4 shiftwidth=4     de a cuántos espacios
   set ignorecase smartcase       buscar sin distinguir mayúsculas, salvo que escribas alguna

Qué editor abren crontab -e, visudo, git commit y otros: el de la variable EDITOR (lección de
entorno). En tu ~/.bashrc:

   export EDITOR=vim          (o nano, si preferís: es tu elección)
   sudo update-alternatives --config editor      el editor por defecto de todo el sistema

Editar un archivo de root (en /etc) sin abrir vim COMO root:

   sudoedit /etc/hosts        sudo copia el archivo, lo abrís con tu vim y tu .vimrc, y al
                              guardar lo copia de vuelta con permisos de root
   (sudo vim también anda, pero entonces todo vim corre como root, incluso :!comandos)

Y para comparar dos archivos lado a lado: vimdiff a.txt b.txt (lección de diff).

Si no te gusta vim, está bien usar nano para el día a día; lo que importa es poder salir y
editar una línea con vim cuando sea lo único que hay.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ escribís y 'pasan cosas raras' (se borra, se mueve, aparece texto)
    Estás en modo normal: las letras son comandos.   → Esc, u (deshacer), y i para escribir

  ✘ :wq   y 'E45: readonly option is set' o 'can't open file for writing'
    No tenés permiso (un archivo de root).   → :q!, y sudoedit archivo (o sudo vim)

  ✘ :q   y 'E37: No write since last change'
    Cambiaste algo.   → :wq para guardar, o :q! para descartar

  ✘ 'E325: ATTENTION … swap file'
    Otro vim tiene el archivo abierto, o uno anterior se cortó.   → (O)pen Read-Only para mirar,
    o (R)ecover; si sabés que no hay otro, (D)elete it

  ✘ pegaste un bloque y la indentación quedó en escalera
    vim indentó cada línea.   → :set paste antes de pegar

  ✘ Ctrl+s   y la terminal se congela
    Es de la terminal, no de vim (pausa la salida).   → Ctrl+q la descongela

Machete:

  i a o A (escribir) · Esc (a normal) · :w :q :wq :x :q! · :w otro.txt
  h j k l · w b · 0 $ · gg G · 5G
  x · dd · yy · p P · dw · cw · u · Ctrl+r · . · 3dd · v V
  /texto · n N · * · :%s/a/b/g · :%s/a/b/gc · :g/pat/d · :set number · :set paste
  vim +N archivo · vim -R archivo · vimtutor

Dónde leerlo:

  vimtutor        un tutorial de 30 minutos ADENTRO de vim (en español, si tu sistema lo
                  está: el mejor primer paso)
  :help           la ayuda completa de vim (:help :s, :help dd…)
  man vim         las opciones de la línea de comandos

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    printf 'primera nota\nsegunda nota\n' > notas.txt
    printf 'manzana\nbanana\nPAPA (esta no va)\nnaranja\nuva\n' > lista.txt
    printf 'el auto rojo\nla casa roja no\nun rojo y otro rojo\n' > colores.txt
    printf '[servidor]\nnombre=web\nusuario=www\nlog=/var/log/web.log\npuerto=80\n' > config.ini
    printf 'INFO arranca\nDEBUG detalle 1\nINFO conecta\nDEBUG detalle 2\nERROR algo falló\nDEBUG detalle 3\n' > app.log
    printf '#!/bin/bash\necho "versión 1"\n' > script.sh
}

_uso_vim() { usado '(^|[ ;|&(])(vim?|view|vimdiff)( |$)'; }
_vim_ok() { if _uso_vim; then pass "lo editaste con vim"; else fail "lo editaste con vim" "abrir el archivo con vim" "no veo vim en lo que tipeaste"; fi; }

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="vim manejado sin pantalla (vim -es)"
DEMO_UNO[1]=1
DEMO_CMD[1]='printf "uno\ndos\ntres\n" > demo.txt
vim -es -c "call append(1, \"insertada después de la línea 1\")" -c wq demo.txt
cat demo.txt'
DEMO_TXT[1]="vim -es corre vim sin pantalla, con comandos de modo comando (-c). Es lo que usa el Aula
para resolver los pasos, y sirve para automatizar ediciones. Vos vas a hacer lo mismo con la
pantalla: o para abrir una línea, escribir, Esc y :wq."

DEMO_TIT[2]="dd, yy, p y el número adelante"
DEMO_UNO[2]=1
DEMO_CMD[2]='printf "1\n2\n3\n4\n5\n" > d.txt
vim -es -c "normal 2Gdd" -c wq d.txt; echo "después de 2G dd:  $(paste -sd" " d.txt)"
vim -es -c "normal ggyyGp" -c wq d.txt; echo "después de gg yy G p: $(paste -sd" " d.txt)"
vim -es -c "normal gg2dd" -c wq d.txt; echo "después de gg 2dd: $(paste -sd" " d.txt)"'
DEMO_TXT[2]="normal TECLAS ejecuta teclas de modo normal: 2G va a la línea 2 y dd la borra; gg yy G p
copia la primera y la pega al final; 2dd borra dos líneas de una. Son las mismas teclas que
vas a tocar en la pantalla."

DEMO_TIT[3]=":%s con y sin g, y :g/…/d"
DEMO_UNO[3]=1
DEMO_CMD[3]='printf "rojo rojo\nazul rojo\n" > c.txt
vim -es -c "%s/rojo/verde/" -c wq c.txt; echo "%s sin g:  $(paste -sd"|" c.txt)"
printf "rojo rojo\nazul rojo\n" > c.txt
vim -es -c "%s/rojo/verde/g" -c wq c.txt; echo "%s con g:  $(paste -sd"|" c.txt)"
printf "INFO a\nDEBUG b\nINFO c\n" > l.txt; vim -es -c "g/DEBUG/d" -c wq l.txt; echo "g/DEBUG/d: $(paste -sd"|" l.txt)"'
DEMO_TXT[3]="Sin g, :%s cambia la PRIMERA de cada línea; con g, todas (igual que sed). :g/DEBUG/d borra
cada línea que contiene DEBUG. Las mismas expresiones regulares de grep y sed."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TXT[1]="Abrí notas.txt con vim, agregá al final una línea que diga: hola desde vim  y guardá y salí."
PASO_AYUDA[1]="G te lleva al final, o abre una línea nueva abajo y te deja escribiendo, Esc vuelve, :wq guarda y sale."
PASO_AYUDA2[1]="vim notas.txt → G (última línea) → o (línea nueva abajo, en modo inserción) → escribís →
Esc → :wq y Enter. Si algo sale mal: Esc, u (deshacer)."
PASO_SOL[1]="vim -es -c 'call append(line(\"\$\"), \"hola desde vim\")' -c wq notas.txt"
PASO_OK[1]="notas.txt termina con 'hola desde vim'. Pasaste por los tres modos: normal (G), inserción (o y
el texto) y comando (:wq).
Si al abrirlo escribiste directo, sin la o, las letras eran comandos: por eso 'hacía cosas'."
verificar_1() {
    _vim_ok
    check_eq "la última línea de notas.txt" "hola desde vim" "$(tail -n1 notas.txt)"
    check_eq "las de antes siguen" "primera nota" "$(head -n1 notas.txt)"
}

PASO_TIPO[2]=respuesta
PASO_TXT[2]="¿Qué escribís (en modo comando) para salir de vim SIN guardar los cambios?"
PASO_RESP[2]=':q!|q!'
PASO_AYUDA[2]="Es :q con algo que lo fuerza."
PASO_AYUDA2[2]=":q solo sale si no hay cambios. El ! fuerza: sale y los descarta."
PASO_SOL[2]="echo ':q!'"
PASO_OK[2]=":q!: sale y descarta todo lo que no guardaste. Es la salida de emergencia cuando rompiste algo.
:wq (o :x) guarda y sale; :w guarda sin salir.
Si vim no te deja escribir ':', primero Esc (estás en modo inserción)."

PASO_TXT[3]="En lista.txt, borrá la línea 3 (la de PAPA), con vim."
PASO_AYUDA[3]="Ir a la línea 3 y el comando que borra una línea entera."
PASO_AYUDA2[3]="vim lista.txt → 3G (o :3 Enter) → dd → :wq. dd corta la línea (podés pegarla con p si te
equivocaste)."
PASO_SOL[3]="vim -es -c '3d' -c wq lista.txt"
PASO_OK[3]="lista.txt ya no tiene PAPA. dd borró la línea entera, estuviera donde estuviera el cursor.
3dd habría borrado tres líneas desde ahí. Y u (deshacer) la traía de vuelta, antes de :wq.
Con x habrías borrado de a un carácter: dd es la línea completa."
verificar_3() {
    _vim_ok
    check_eq "lista.txt sin la línea de PAPA" "$(printf 'manzana\nbanana\nnaranja\nuva')" "$(cat lista.txt)"
}

PASO_TXT[4]="En colores.txt, cambiá TODAS las palabras 'rojo' por 'azul' (todas: también cuando hay dos en la
misma línea), con vim. 'roja' no se toca."
PASO_AYUDA[4]="Un reemplazo de modo comando, en todo el archivo, con la g del final."
PASO_AYUDA2[4]=":%s/rojo/azul/g → % es todas las líneas, g todas las de cada línea. Sin la g, en 'un rojo y
otro rojo' cambiaba solo el primero. 'roja' no coincide con 'rojo': no se toca."
PASO_SOL[4]="vim -es -c '%s/rojo/azul/g' -c wq colores.txt"
PASO_OK[4]="Todos los 'rojo' son 'azul', y 'roja' quedó. Es el mismo s/// de sed, adentro del editor.
Con :%s/rojo/azul/gc te preguntaba cada uno (y/n): útil cuando no querés cambiarlos todos.
Sin la g, la última línea habría quedado 'un azul y otro rojo'."
verificar_4() {
    _vim_ok
    check_eq "colores.txt con azul" "$(printf 'el auto azul\nla casa roja no\nun azul y otro azul')" "$(cat colores.txt)"
}

PASO_TXT[5]="En config.ini, cambiá el puerto 80 por 8080 (solo esa línea), con vim."
PASO_AYUDA[5]="Ir a esa línea (o buscarla con /puerto) y cambiar el número."
PASO_AYUDA2[5]="/puerto Enter te lleva a la línea. Después: A (al final, escribiendo), borrás con la tecla de
borrar y escribís 8080; o :s/80/8080/ en esa línea. Esc y :wq."
PASO_SOL[5]="vim -es -c '/^puerto=/s/=80\$/=8080/' -c wq config.ini"
PASO_OK[5]="puerto=8080 y nada más cambió. /texto busca hacia adelante; n va a la siguiente coincidencia.
Con :%s/80/8080/g también habrías cambiado el 80 de… nada en este archivo, pero en uno real
podías romper un 1800 o una IP: por eso conviene reemplazar solo en la línea."
verificar_5() {
    _vim_ok
    check_eq "config.ini con el puerto 8080" "$(printf '[servidor]\nnombre=web\nusuario=www\nlog=/var/log/web.log\npuerto=8080')" "$(cat config.ini)"
}

PASO_TXT[6]="En app.log, borrá todas las líneas que contienen DEBUG, con vim (de una sola vez, no una por una)."
PASO_AYUDA[6]="Hay un comando 'global' de modo comando que hace algo en cada línea que coincide."
PASO_AYUDA2[6]=":g/DEBUG/d → para cada línea que contenga DEBUG, d (borrarla). Es como grep -v, pero
adentro del archivo."
PASO_SOL[6]="vim -es -c 'g/DEBUG/d' -c wq app.log"
PASO_OK[6]="app.log quedó con las líneas INFO y ERROR. :g/patrón/comando corre el comando en cada línea que
coincide; :v/patrón/d (o :g!) borra las que NO coinciden.
Con dd una por una, en un log de miles de líneas, no terminabas más."
verificar_6() {
    _vim_ok
    check_eq "app.log sin DEBUG" "$(printf 'INFO arranca\nINFO conecta\nERROR algo falló')" "$(cat app.log)"
}

PASO_TXT[7]="En lista.txt, copiá la primera línea (manzana) y pegala al final del archivo, con vim."
PASO_AYUDA[7]="Copiar una línea, ir al final, pegar."
PASO_AYUDA2[7]="gg (primera línea) → yy (copiar la línea) → G (última) → p (pegar abajo) → :wq."
PASO_SOL[7]="vim -es -c 'normal ggyyGp' -c wq lista.txt"
PASO_OK[7]="manzana está al principio y al final. yy copió (y de 'yank'), p pegó DEBAJO del cursor (P, arriba).
dd + p es cortar y pegar: así se mueve una línea.
Lo que borrás con dd también queda para pegar: borrar en vim es cortar."
verificar_7() {
    _vim_ok
    check_eq "lista.txt con manzana al final" "$(printf 'manzana\nbanana\nnaranja\nuva\nmanzana')" "$(cat lista.txt)"
}

PASO_TXT[8]="Abrí script.sh con vim y guardalo TAMBIÉN como script-v2.sh (el original queda), sin salir de vim
para hacerlo."
PASO_AYUDA[8]=":w acepta un nombre."
PASO_AYUDA2[8]=":w script-v2.sh guarda una copia con ese nombre; vim sigue editando script.sh. Después :q."
PASO_SOL[8]="vim -es -c 'w script-v2.sh' -c q script.sh"
PASO_OK[8]="script-v2.sh es una copia de script.sh. Sirve para hacer un respaldo antes de tocar algo
(:w archivo.bak) sin salir del editor.
:saveas otro.txt guarda con otro nombre y sigue editando ESE (no el original)."
verificar_8() {
    _vim_ok
    check_existe "existe script-v2.sh" script-v2.sh f
    check_eq "es igual a script.sh" "$(cat script.sh)" "$(cat script-v2.sh 2>/dev/null)"
}

PASO_TIPO[9]=respuesta
PASO_TXT[9]="En modo normal, ¿qué tecla te deja escribiendo en una línea NUEVA debajo de la actual?"
PASO_RESP[9]='o'
PASO_AYUDA[9]="La usaste en el paso 1."
PASO_AYUDA2[9]="i escribe antes del cursor, a después, y otra letra abre una línea nueva (la mayúscula, arriba)."
PASO_SOL[9]='echo o'
PASO_OK[9]="o (y O la abre arriba). Con i, a, o y A cubrís casi todo lo que es 'empezar a escribir'.
Siempre que termines de escribir: Esc. Recién ahí funcionan dd, yy, :wq…
Si en vez de o apretabas Enter en modo normal, el cursor solo bajaba una línea."

PASO_TIPO[10]=respuesta
PASO_TXT[10]="Para cerrar: ¿qué comando abre el tutorial de 30 minutos que viene con vim?"
PASO_RESP[10]='vimtutor'
PASO_AYUDA[10]="Se llama como vim, más una palabra que dice lo que es."
PASO_AYUDA2[10]="Es un programa aparte que abre un archivo de práctica en vim, con las instrucciones adentro."
PASO_SOL[10]='echo vimtutor'
PASO_OK[10]="vimtutor: un archivo que te va guiando mientras lo editás. Es la mejor práctica después de esta
lección (30 minutos, y si tu sistema está en español, viene en español).
Y :help, adentro de vim, para todo lo demás."

cierre() {
    cat <<'EOF'
  1. ¿Cuáles son los tres modos de vim, y cómo pasás de uno a otro?
  2. ¿Por qué al abrir vim y escribir 'pasan cosas raras'?
  3. ¿Qué diferencia hay entre :wq, :q y :q!?
  4. ¿Qué hace :%s/a/b/g, y qué cambia sin la g?
  5. ¿Qué hacen dd, yy, p y u?
EOF
}
