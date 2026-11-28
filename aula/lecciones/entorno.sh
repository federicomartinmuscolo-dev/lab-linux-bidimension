# Lección del Aula · el entorno de la shell (desbloquea "entorno")
# Versión 2. Se practica en un archivo perfil.sh del sandbox (como si fuera tu ~/.bashrc), para no
# tocar tu configuración real: el Aula lo prueba cargándolo en una shell nueva.
LECCION_ID=entorno
LECCION_VERSION=2
LECCION_TITULO="El entorno de la shell: variables, export, PATH, alias, funciones y .bashrc"
LECCION_ATOMO=entorno
LECCION_MINUTOS=45
LECCION_COMANDOS="export env printenv alias type source"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: variables de la shell y variables de entorno"
teoria_1() {
    cat <<'EOF'
Tu shell (bash) guarda VARIABLES: nombres con un valor. Hay dos clases, y casi todos los
problemas de 'mi variable no anda' vienen de confundirlas:

   VARIABLE DE SHELL    solo la ve ESTA shell           SALUDO=hola
   VARIABLE DE ENTORNO  la ven también los programas    export SALUDO=hola
                        que esta shell lance (sus hijos)

   Cada programa que lanzás recibe una COPIA del entorno de su padre (lección de
   procesos: cada proceso tiene su /proc/PID/environ). Las variables de shell sin export
   no viajan.

   tu bash ── SALUDO=hola (sin export) ──┐
      │                                  │   el hijo NO la ve
      └─ bash -c 'echo $SALUDO' ─────────┘   (imprime vacío)

   tu bash ── export SALUDO=hola ────────┐
      │                                  │   el hijo recibe una copia
      └─ bash -c 'echo $SALUDO' ─────────┘   (imprime hola)

Dos reglas que salen de esto:

   1. El entorno va de padre a hijo, NUNCA al revés. Un script que hace export X=1 no
      cambia tu shell: cuando termina, su entorno muere con él.
   2. Por eso, para que un archivo cambie TU shell (variables, alias, funciones), no se
      ejecuta: se CARGA con source (o con un punto: . archivo). source lo lee y lo corre
      en tu shell actual, no en una hija.

   Sintaxis: VAR=valor, SIN espacios alrededor del =. 'VAR = valor' es correr un comando
   llamado VAR con los argumentos = y valor.

   echo $VAR · echo "${VAR}"     usar el valor ($ adelante)
   unset VAR                     borrarla
   env · printenv                las de ENTORNO      set   todas (también las de shell)
   VAR=valor comando             una variable solo para ese comando (env LANG=C sort …)

Demo 1: la misma variable, con y sin export, mirada por un hijo.
EOF
}

TEORIA_TIT[2]="Las variables que importan, y cómo encuentra los comandos (PATH)"
teoria_2() {
    cat <<'EOF'
   HOME     tu carpeta personal (cd sin nada, y ~, van ahí)
   USER     tu usuario            SHELL   tu shell de inicio      PWD   la carpeta actual
   PATH     dónde buscar los comandos (abajo)
   PS1      cómo se ve el prompt  (\u usuario, \h máquina, \w carpeta)
   LANG     el idioma de los mensajes (LANG=C: en inglés, como en el examen)
   EDITOR   el editor que usan crontab -e, visudo, git commit…
   ?        el código de salida del último comando (lección de scripts)

PATH es una lista de carpetas separadas por ':'. Cuando escribís ls, bash la recorre en
orden y corre el PRIMER ls que encuentra:

   $ echo $PATH
   /usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
     └── primero acá ──┘                    └── último ──┘

   type ls          qué es ls y de dónde sale (ls is /usr/bin/ls, o is aliased to…)
   type -a ls       TODOS los ls que encontraría, en orden
   command -v ls    solo la ruta (para scripts)

   Agregar una carpeta, SIN perder las de antes:
      export PATH="$HOME/bin:$PATH"       adelante: lo tuyo gana
      export PATH="$PATH:$HOME/bin"       al final: lo del sistema gana
   ⚠ PATH=$HOME/bin  (sin :$PATH) te deja sin ls, sin cat, sin nada: bash no encuentra
     ningún comando. (Se arregla con PATH=/usr/bin:/bin, o abriendo otra terminal.)

   ¿Por qué ./script.sh y no script.sh? Porque la carpeta actual NO está en PATH (a
   propósito: si lo estuviera, un 'ls' trucho en /tmp se correría en vez del verdadero).

Demos 2 y 3: PATH por dentro, y type para cada clase de comando.
EOF
}

TEORIA_TIT[3]="Alias y funciones"
teoria_3() {
    cat <<'EOF'
Un ALIAS es un reemplazo de texto: cuando la primera palabra de un comando es un alias, bash
la cambia por su valor antes de correrlo.

   alias ll='ls -lh'             ahora ll = ls -lh
   alias rm='rm -i'              que rm pregunte (Ubuntu trae varios así)
   alias                         todos los alias      unalias ll   sacar uno
   \rm archivo                   saltear el alias UNA vez (la barra adelante)

   Los alias no aceptan argumentos en el medio: el resto de la línea va al final.

Una FUNCIÓN es un mini programa con nombre, adentro de la shell. Sí acepta argumentos
($1, $2… como un script):

   mkcd() { mkdir -p "$1" && cd "$1"; }      crear una carpeta y entrar
   respaldo() { cp -a "$1" "$1.$(date +%F)"; }

   ¿Por qué mkcd tiene que ser una función y no un script? Porque un script corre en una
   shell HIJA: su cd cambiaría la carpeta del hijo, no la tuya (regla 1 de la parte 1).

   type mkcd     mkcd is a function (y te muestra el cuerpo)
   type -t X     una palabra: alias, function, builtin, keyword o file

Qué gana cuando hay varios con el mismo nombre: alias → función → builtin → PATH.
Por eso type es lo primero que se mira cuando 'un comando hace algo raro'.

Demo 4: un alias, una función, y por qué mkcd no anda como script.
EOF
}

TEORIA_TIT[4]="Los archivos de arranque: .profile, .bashrc y source"
teoria_4() {
    cat <<'EOF'
Todo lo que definís a mano se pierde al cerrar la terminal. Para que quede, va en un archivo
que bash lee al arrancar. Cuál lee depende de cómo arrancó:

   SHELL DE LOGIN (entraste: ssh, la consola, su -)
      /etc/profile → ~/.profile (o ~/.bash_profile, si existe)
   SHELL INTERACTIVA, NO de login (una pestaña nueva de la terminal, bash a secas)
      /etc/bash.bashrc → ~/.bashrc
   SCRIPT (bash script.sh): no lee ninguno (solo lo que diga BASH_ENV)

   En Ubuntu, ~/.profile carga ~/.bashrc, así que en la práctica:
      ~/.bashrc    alias, funciones, el prompt, variables tuyas      ← casi todo va acá
      ~/.profile   variables de entorno 'de la sesión' (PATH, EDITOR) y cosas de login
      ~/.bash_aliases   Ubuntu lo carga desde .bashrc, si existe: para tus alias

   Para todos los usuarios (con root): /etc/profile.d/*.sh, /etc/bash.bashrc y
   /etc/environment (solo VAR=valor, sin export: lo lee PAM, no bash).

Después de editar ~/.bashrc, la terminal abierta NO se entera sola:

   source ~/.bashrc      (o . ~/.bashrc)  recargarlo en esta shell
   o abrir una terminal nueva

   Si rompés tu .bashrc (un error de sintaxis), las terminales nuevas avisan el error y
   arrancan igual: se arregla editándolo. Antes de tocarlo: cp ~/.bashrc ~/.bashrc.bak

En esta lección practicás todo en perfil.sh, en el sandbox: es tu .bashrc de mentira.
El Aula lo prueba con bash -c 'source perfil.sh; …', igual que haría una terminal nueva.

Demo 5: qué archivos lee una shell de login y una que no.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ SALUDO = hola   →   SALUDO: command not found
    Espacios alrededor del =.   → SALUDO=hola

  ✘ definiste una variable y un script no la ve
    Faltó export (el script es un hijo).   → export VAR=valor

  ✘ un script hace export / cd / alias y 'no hace nada'
    Corrió en una shell hija.   → source script.sh (o una función en .bashrc)

  ✘ PATH=$HOME/bin   y ya no anda ningún comando
    Pisaste la lista entera.   → export PATH="$HOME/bin:$PATH"

  ✘ agregaste un alias a ~/.bashrc y no existe
    La terminal abierta no lo releyó.   → source ~/.bashrc

  ✘ un alias en un script no funciona
    Los scripts no expanden alias (shopt expand_aliases).   → una función, o el comando entero

  ✘ comando: command not found, y el archivo está en la carpeta actual
    La carpeta actual no está en PATH.   → ./comando

Machete:

  VAR=valor · export VAR=valor · unset VAR · echo "$VAR" · env · printenv VAR · set
  VAR=valor comando    (solo para ese comando)
  export PATH="$HOME/bin:$PATH" · type [-a|-t] X · command -v X · hash -r
  alias N='cmd' · unalias N · \N · N() { …; } · type N
  source ARCHIVO · . ARCHIVO
  ~/.bashrc (interactiva) · ~/.profile (login) · ~/.bash_aliases · /etc/profile.d/

Dónde leerlo:

  man bash  →  /^INVOCATION   (qué archivos lee y cuándo)
               /^ENVIRONMENT    /^ALIASES    /^FUNCTIONS
  help export · help alias · help source · help type   (son builtins: help, no man)

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    mkdir -p bin
    printf '#!/bin/sh\necho "hola desde tu bin"\n' > bin/hola; chmod +x bin/hola
    printf '#!/bin/sh\necho "el color es: [$COLOR]"\n' > hijo.sh; chmod +x hijo.sh
    printf '# perfil.sh: tu .bashrc de práctica\n' > perfil.sh
}

# carga perfil.sh en una shell nueva (sin tus archivos de arranque) y corre algo
_con_perfil() { env -i HOME="$HOME" PATH=/usr/bin:/bin bash --norc --noprofile -c "source ./perfil.sh >/dev/null 2>&1; $1" 2>/dev/null; }

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="la misma variable, con y sin export"
DEMO_UNO[1]=1
DEMO_CMD[1]='SALUDO=hola
bash -c "echo hijo sin export: [\$SALUDO]"
export SALUDO
bash -c "echo hijo con export: [\$SALUDO]"
bash -c "export SALUDO=chau"; echo "después de que el hijo la cambió: $SALUDO"'
DEMO_TXT[1]="Sin export, el hijo no recibe SALUDO. Con export, recibe una copia. Y lo que el hijo hace
con su copia (export SALUDO=chau) muere con él: el padre sigue diciendo hola. El entorno va
de padre a hijo, nunca al revés."

DEMO_TIT[2]="por dentro: PATH, carpeta por carpeta"
DEMO_CMD[2]='echo "$PATH" | tr ":" "\n"
type -a ls
command -v ls'
DEMO_TXT[2]="PATH es una lista: bash la recorre en orden y corre el primer ls que encuentra. type -a
muestra todos (en Ubuntu, /usr/bin/ls y /bin/ls son el mismo, por usrmerge). command -v da
solo la ruta, cómodo para scripts."

DEMO_TIT[3]="type para cada clase de comando"
DEMO_UNO[3]=1
DEMO_CMD[3]='alias ll="ls -lh"; saluda() { echo hola; }
for c in ll saluda cd if ls; do printf "%-7s → %s\n" "$c" "$(type -t "$c")"; done'
DEMO_TXT[3]="type -t clasifica: alias, función, builtin (viene adentro de bash: cd, echo, export),
keyword (palabra del lenguaje: if, for) y file (un programa del PATH). En ese orden gana
cuando hay dos con el mismo nombre."

DEMO_TIT[4]="por qué mkcd tiene que ser una función"
DEMO_UNO[4]=1
DEMO_CMD[4]='cd /tmp
printf "mkdir -p \"\$1\" && cd \"\$1\"\n" > /tmp/mkcd.sh
bash /tmp/mkcd.sh prueba-script; pwd
mkcd() { mkdir -p "$1" && cd "$1"; }
mkcd prueba-funcion; pwd
cd /tmp; rm -rf prueba-script prueba-funcion /tmp/mkcd.sh'
DEMO_TXT[4]="El script creó la carpeta e hizo cd… en SU shell, que terminó: seguís en /tmp. La función
corre en tu shell: después de mkcd estás adentro de la carpeta nueva."

DEMO_TIT[5]="qué archivos lee una shell de login y una que no"
DEMO_CMD[5]='ls -la ~ | grep -E " \.(profile|bashrc|bash_profile|bash_aliases|bash_logout)$"
grep -n "bashrc" ~/.profile
bash -lc "shopt -q login_shell && echo esta es de login"; bash -c "shopt -q login_shell || echo esta no es de login"'
DEMO_TXT[5]="En tu home están .profile (login) y .bashrc (interactiva). .profile carga .bashrc (la línea
que lo nombra): por eso, en Ubuntu, casi todo va en .bashrc. shopt login_shell dice de qué
clase es la shell actual."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=respuesta
PASO_TXT[1]="Definí en tu shell SALUDO=hola (sin export) y corré:  bash -c 'echo [\$SALUDO]'
¿Qué imprime?"
PASO_RESP[1]='[]'
PASO_AYUDA[1]="bash -c lanza una shell HIJA. ¿Los hijos reciben las variables sin export?"
PASO_AYUDA2[1]="Una variable sin export es solo de tu shell. El hijo arranca con una COPIA del entorno, y
SALUDO no está en el entorno: está solo en tu shell. Imprime los corchetes vacíos."
PASO_SOL[1]="SALUDO=hola; bash -c 'echo [\$SALUDO]'"
PASO_OK[1]="[]: el hijo no la ve. Para tu shell, SALUDO existe (echo \$SALUDO dice hola); para los
programas que lanzás, no.
Es por qué 'definí la variable y el script no la ve': le faltó export."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="Ahora hacé export SALUDO y corré lo mismo. ¿Qué imprime?"
PASO_RESP[2]='[hola]'
PASO_AYUDA[2]="export la pone en el entorno: los hijos reciben una copia."
PASO_AYUDA2[2]="export SALUDO (o export SALUDO=hola de una) la marca para el entorno. Todo lo que lances
desde ahora recibe SALUDO=hola."
PASO_SOL[2]="export SALUDO=hola; bash -c 'echo [\$SALUDO]'"
PASO_OK[2]="[hola]: ahora sí. El hijo tiene su COPIA: si la cambia, la tuya no cambia.
Las variables que usan los programas (EDITOR, LANG, PATH) son de entorno: por eso se
definen con export."

PASO_TXT[3]="En perfil.sh (tu .bashrc de práctica): hacé que EDITOR valga nano y que la vean los
programas que lances."
PASO_AYUDA[3]="Una línea de export en el archivo."
PASO_AYUDA2[3]="echo 'export EDITOR=nano' >> perfil.sh (con >>, para agregar al final). Con nano o vim
también podés editarlo. El Aula lo prueba cargando perfil.sh y mirando lo que ve un hijo."
PASO_SOL[3]="echo 'export EDITOR=nano' >> perfil.sh"
PASO_OK[3]="Cargado perfil.sh, un hijo (crontab -e, git commit, visudo) ve EDITOR=nano y abre nano.
Sin export, solo tu shell lo sabría, y crontab -e abriría el editor por defecto.
En tu ~/.bashrc real iría la misma línea."
verificar_3() { check_eq "con perfil.sh cargado, un hijo ve EDITOR=nano" nano "$(_con_perfil 'bash -c "echo \$EDITOR"')"; }

PASO_TXT[4]="En perfil.sh: un alias ll que sea ls -lh."
PASO_AYUDA[4]="alias NOMBRE='COMANDO', con comillas simples."
PASO_AYUDA2[4]="echo \"alias ll='ls -lh'\" >> perfil.sh. Las comillas simples adentro guardan el valor tal cual;
las dobles de afuera son para que echo las escriba."
PASO_SOL[4]="echo \"alias ll='ls -lh'\" >> perfil.sh"
PASO_OK[4]="Cargado perfil.sh, alias ll muestra alias ll='ls -lh'. Al tipear ll, bash lo reemplaza
antes de correrlo.
Los alias no se heredan a los hijos (no son entorno): por eso van en .bashrc, que lee cada
shell interactiva."
verificar_4() { check_eq "ll es un alias de ls -lh" "alias ll='ls -lh'" "$(_con_perfil 'alias ll')"; }

PASO_TXT[5]="En bin/ hay un programa hola. En perfil.sh, agregá la ruta COMPLETA de esa carpeta bin al
PRINCIPIO del PATH, sin perder las carpetas que ya tiene."
PASO_AYUDA[5]="export PATH=\"…:\$PATH\": lo nuevo, dos puntos, y el PATH de antes."
PASO_AYUDA2[5]="La ruta completa es la de pwd más /bin. Con comillas dobles al escribirlo, \$PWD se expande
ahora (queda la ruta fija) y \\\$PATH se deja para cuando se cargue:
echo \"export PATH=\\\"\$PWD/bin:\\\$PATH\\\"\" >> perfil.sh"
PASO_SOL[5]="echo \"export PATH=\\\"\$PWD/bin:\\\$PATH\\\"\" >> perfil.sh"
PASO_OK[5]="Cargado perfil.sh, hola se encuentra (command -v hola → tu bin/hola) y ls sigue andando.
Al principio, lo tuyo gana: si hubiera otro hola en /usr/bin, corre el tuyo.
Con PATH=\"\$PWD/bin\" (sin :\$PATH) te quedabas sin ls: el paso que sigue."
verificar_5() {
    check_eq "hola se encuentra en tu bin" "$(pwd -P)/bin/hola" "$(_con_perfil 'command -v hola' | xargs -r readlink -f)"
    check_eq "ls sigue andando" /usr/bin/ls "$(_con_perfil 'command -v ls')"
}

PASO_TIPO[6]=respuesta
PASO_TXT[6]="Pensalo (o probalo en una terminal que puedas cerrar): si en vez de eso escribieras
PATH=\$PWD/bin  (sin :\$PATH), ¿bash encontraría ls? (si o no)"
PASO_RESP[6]='no'
PASO_AYUDA[6]="¿Qué carpetas quedarían en la lista?"
PASO_AYUDA2[6]="PATH sería UNA sola carpeta, tu bin. ls está en /usr/bin, que ya no está en la lista."
PASO_SOL[6]='echo no'
PASO_OK[6]="No: 'ls: command not found'. Ni ls, ni cat, ni nada de /usr/bin.
Se arregla en esa misma terminal con PATH=/usr/bin:/bin (o usando /usr/bin/ls con la ruta
completa), o abriendo otra. Por eso siempre :\$PATH."

PASO_TIPO[7]=respuesta
PASO_TXT[7]="¿Qué tipo de comando es cd, según type -t?"
PASO_RESP[7]='builtin|un builtin|shell builtin'
PASO_AYUDA[7]="type -t contesta con una palabra."
PASO_AYUDA2[7]="Las clases son alias, function, builtin, keyword y file. cd no puede ser un programa
aparte: tiene que cambiar la carpeta de TU shell."
PASO_SOL[7]='type -t cd'
PASO_OK[7]="builtin: viene adentro de bash. Si cd fuera un programa del PATH, cambiaría la carpeta de un
hijo y vos seguirías donde estabas (la misma razón de mkcd).
Por eso man cd no existe: es help cd."

PASO_TXT[8]="En perfil.sh: una función mkcd que cree la carpeta que le pasás (con las de arriba, si
faltan) y entre en ella."
PASO_AYUDA[8]="NOMBRE() { …; } con mkdir -p y cd, y el argumento \$1."
PASO_AYUDA2[8]="mkcd() { mkdir -p \"\$1\" && cd \"\$1\"; }  (con && para no entrar si mkdir falló). Para
agregarla con echo, comillas simples afuera: echo 'mkcd() { mkdir -p \"\$1\" && cd \"\$1\"; }' >> perfil.sh"
PASO_SOL[8]="echo 'mkcd() { mkdir -p \"\$1\" && cd \"\$1\"; }' >> perfil.sh"
PASO_OK[8]="Cargado perfil.sh, mkcd x/y crea x/y y te deja adentro.
Como script no funcionaría: el cd sería del hijo. Una función corre en tu shell.
type mkcd te muestra el cuerpo de la función."
verificar_8() {
    check_eq "mkcd es una función" function "$(_con_perfil 'type -t mkcd')"
    check_eq "mkcd crea la carpeta y entra" /tmp/aula-mkcd-prueba/x/y "$(_con_perfil 'cd /tmp && rm -rf aula-mkcd-prueba && mkcd aula-mkcd-prueba/x/y && pwd; rm -rf /tmp/aula-mkcd-prueba')"
}

PASO_TXT[9]="hijo.sh imprime la variable COLOR. Hacé que, con perfil.sh cargado, ./hijo.sh imprima
[rojo]."
PASO_AYUDA[9]="hijo.sh es un programa aparte: ¿qué necesita COLOR para llegarle?"
PASO_AYUDA2[9]="COLOR=rojo sola no le llega a hijo.sh (es un hijo). Con export, sí:
echo 'export COLOR=rojo' >> perfil.sh"
PASO_SOL[9]="echo 'export COLOR=rojo' >> perfil.sh"
PASO_OK[9]="hijo.sh imprime [rojo]. Con COLOR=rojo sin export, imprimía [].
Es el mismo mecanismo que EDITOR o LANG: los programas solo ven el entorno.
Otra forma, solo para una vez: COLOR=rojo ./hijo.sh"
verificar_9() { check_eq "hijo.sh imprime [rojo]" "el color es: [rojo]" "$(_con_perfil './hijo.sh')"; }

PASO_TIPO[10]=respuesta
PASO_TXT[10]="Si mañana agregás algo a tu ~/.bashrc real, ¿con qué comando hacés que la terminal que ya
tenés abierta lo lea, sin cerrarla?"
PASO_RESP[10]='source ~/.bashrc|. ~/.bashrc|source .bashrc|. .bashrc|source $HOME/.bashrc|source ~/.bashrc|source'
PASO_AYUDA[10]="El comando que carga un archivo en la shell actual (o su atajo, un punto)."
PASO_AYUDA2[10]="Ejecutar ~/.bashrc lo correría en un hijo (no te serviría). Hay que CARGARLO en tu shell:
source, o su abreviatura, el punto."
PASO_SOL[10]='echo "source ~/.bashrc"'
PASO_OK[10]="source ~/.bashrc (o . ~/.bashrc). Es lo mismo que hizo el Aula con perfil.sh en cada paso.
Las terminales nuevas lo leen solas: source es para la que ya está abierta.
Antes de editar tu .bashrc real: cp ~/.bashrc ~/.bashrc.bak"

cierre() {
    cat <<'EOF'
  1. ¿Qué diferencia hay entre una variable de shell y una de entorno? ¿Qué hace export?
  2. ¿Por qué un script que hace export o cd no cambia tu terminal? ¿Qué hace source?
  3. ¿Cómo agregás una carpeta al PATH sin romperlo? ¿Por qué ./script y no script?
  4. ¿Por qué mkcd tiene que ser una función y no un script?
  5. ¿Qué lee bash al abrir una terminal, y qué al entrar por ssh?
EOF
}
