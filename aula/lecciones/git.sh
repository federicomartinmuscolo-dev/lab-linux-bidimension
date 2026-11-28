# Lección del Aula · git: versionar tu trabajo (desbloquea "git")
# Versión 2. Todo en repositorios del sandbox; la identidad se configura solo en el repositorio de
# práctica (git config sin --global), así no se toca tu ~/.gitconfig.
LECCION_ID=git
LECCION_VERSION=2
LECCION_TITULO="git: init, add, commit, log, diff, ramas, merge, deshacer y clone"
LECCION_ATOMO=git
LECCION_MINUTOS=55
LECCION_COMANDOS="git"
LECCION_REQUIERE="git"
LECCION_INSTALAR="sudo apt install git"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: fotos del proyecto, y tres lugares"
teoria_1() {
    cat <<'EOF'
git guarda la HISTORIA de una carpeta: una serie de 'fotos' (COMMITS) de cómo estaba cada
archivo en cada momento, con quién la sacó, cuándo y por qué (el mensaje). Con eso podés ver
qué cambió, volver atrás, y trabajar en paralelo sin pisarte. Es lo que usás con este lab:
cada 'día AAAA-MM-DD' es un commit.

Un REPOSITORIO es la carpeta + una subcarpeta oculta .git/, donde git guarda toda la
historia. Borrar .git es borrar la historia (los archivos quedan).

Tres lugares por los que pasa un cambio:

   carpeta de trabajo ──git add──▶ área de preparación ──git commit──▶ repositorio
   (lo que editás)                 (staging, 'index':                  (la historia:
                                    lo que va a entrar                  los commits)
                                    en el PRÓXIMO commit)

   ¿Por qué el paso del medio? Para elegir QUÉ entra en cada commit: cambiaste tres archivos,
   pero hoy commiteás solo dos, con un mensaje que explique esos dos.

Cada commit tiene un identificador (un hash, como sha256 en la lección de integridad: el
commit 3f2a9c…), y apunta a su commit anterior: la historia es una cadena.

   git status    en qué estado está cada archivo: sin seguimiento (untracked), modificado,
                 preparado para el commit, o igual al último commit
   git log       la historia

Antes del primer commit, git necesita saber quién sos (va en cada commit):

   git config --global user.name "Tu Nombre"       para todos tus repositorios
   git config user.name "Tu Nombre"                solo para ESTE (lo que vas a hacer acá)

Demo 1: un repositorio por dentro: la carpeta .git.
EOF
}

TEORIA_TIT[2]="Lo de todos los días: status, add, commit, log, diff"
teoria_2() {
    cat <<'EOF'
   git init -b main proyecto      crear un repositorio (con la rama principal llamada main)
   git status                     ¿qué cambió? (lo vas a usar todo el tiempo)
   git add leeme.txt              preparar un archivo     git add .   todo lo de la carpeta
   git commit -m "mensaje"        sacar la foto de lo preparado
   git commit -am "mensaje"       add + commit de lo que YA estaba en seguimiento (no de los nuevos)

   git log                        la historia     git log --oneline   una línea por commit
   git log -p leeme.txt           los cambios de un archivo, commit por commit
   git show HASH                  un commit entero (qué cambió y quién)

   git diff                       lo que cambiaste y todavía NO preparaste
   git diff --staged              lo que preparaste (lo que entraría en el commit)
   git diff HASH1 HASH2           entre dos commits

   Un diff de git es el formato unificado de la lección de diff: - lo que se fue, + lo que
   entró, @@ dónde.

Un buen mensaje de commit dice QUÉ y POR QUÉ, en presente y corto: 'Agrega el respaldo de
/etc', no 'cambios'. Lo vas a agradecer cuando busques algo en el log dentro de un año.

.gitignore: un archivo con patrones (como los comodines) de lo que git tiene que ignorar:
logs, temporales, contraseñas, lo que se genera solo.

   *.log            todos los .log
   tmp/             la carpeta tmp
   secretos.env     un archivo
   git check-ignore -v ARCHIVO       ¿lo ignora, y por qué regla?

Demos 2 y 3: el ciclo status → add → commit, y git diff antes y después del add.
EOF
}

TEORIA_TIT[3]="Ramas y merge"
teoria_3() {
    cat <<'EOF'
Una RAMA es una línea de trabajo paralela: un nombre que apunta a un commit, y que avanza con
cada commit nuevo. main es la principal; para probar algo sin romperla, abrís otra:

   git switch -c arreglo          crear la rama arreglo y pasarte a ella
   git switch main                volver a main        (git checkout hace lo mismo: el viejo)
   git branch                     las ramas (* la actual)     git branch -d arreglo   borrarla

        main:     A───B
                       \
        arreglo:        C───D        (dos commits en arreglo; main no se enteró)

   git merge arreglo   (parado en main)   traer los commits de arreglo a main

        main:     A───B───────M     (o directamente B→C→D, si main no avanzó: 'fast-forward')
                       \     /
        arreglo:        C───D

CONFLICTOS: si las dos ramas cambiaron LAS MISMAS líneas, git no sabe con cuál quedarse y te
lo marca en el archivo:

   <<<<<<< HEAD
   lo que había en main
   =======
   lo que había en arreglo
   >>>>>>> arreglo

   Lo resolvés editando (dejás lo que va, borrás las marcas), y después git add + git commit.
   git merge --abort deshace el intento.

Demo 4: una rama, un commit en ella, y el merge.
EOF
}

TEORIA_TIT[4]="Deshacer, y trabajar con otro repositorio (clone, push, pull)"
teoria_4() {
    cat <<'EOF'
Deshacer, de lo más suave a lo más fuerte:

   git restore leeme.txt          tirar los cambios NO preparados (vuelve a la del último commit)
   git restore --staged leeme.txt sacarlo de la preparación (el cambio queda en el archivo)
   git commit --amend             corregir el ÚLTIMO commit (el mensaje, o sumarle algo)
   git revert HASH                un commit NUEVO que deshace aquel (la historia queda)
   git reset --hard HASH          ⚠ volver todo a ese commit, BORRANDO lo de después (y tus
                                   cambios sin commitear). No en commits que ya compartiste

   Lo commiteado casi nunca se pierde: git reflog muestra por dónde anduvo HEAD.

Otro repositorio (un REMOTO): GitHub, un servidor, otra carpeta.

   git clone URL [carpeta]        copiar un repositorio entero (con toda su historia)
                                  (URL puede ser https://…, git@github.com:…, o una ruta local)
   git remote -v                  a qué remotos está conectado (origin = de donde clonaste)
   git pull                       traer y mezclar lo nuevo del remoto
   git push                       mandar tus commits al remoto
   git fetch                      traer sin mezclar (para mirar antes)

   El flujo diario: git pull → trabajar → git add → git commit → git push. Es lo que hacés con
   tu progreso del lab (y el bundle con el que actualizo la VM es otra forma de 'pasar commits').

Demo 5: clonar una carpeta local y ver que trae la historia.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ git commit   y 'nothing added to commit'
    Faltó el add.   → git add ARCHIVO (o -a para lo que ya estaba en seguimiento)

  ✘ 'Please tell me who you are'
    Falta la identidad.   → git config user.name / user.email

  ✘ un archivo nuevo no entra con git commit -am
    -a solo agarra lo que YA estaba en seguimiento.   → git add primero

  ✘ commiteaste una contraseña
    Queda en la HISTORIA aunque la borres después.   → .gitignore antes; si ya pasó, cambiá
    la contraseña (sacarla de la historia es otro tema)

  ✘ 'Your branch is behind'   y el push te rechaza
    Hay commits en el remoto que no tenés.   → git pull, y después push

  ✘ git reset --hard   y perdiste trabajo
    Borra los cambios sin commitear sin preguntar.   → git restore para un archivo; y si era
    algo commiteado, git reflog

  ✘ modificaste .gitignore y un archivo sigue apareciendo
    Ya estaba en seguimiento: .gitignore no afecta a lo ya agregado.   → git rm --cached ARCH

Machete:

  git init -b main · git config [--global] user.name/user.email · git status
  git add ARCH / . · git commit -m · -am · --amend · git log --oneline / -p / --graph
  git diff · --staged · git show HASH · git blame ARCH
  git switch -c RAMA · git switch RAMA · git branch [-d] · git merge RAMA · git merge --abort
  git restore ARCH · --staged · git revert HASH · git reset --hard (¡cuidado!) · git reflog
  git clone URL · git remote -v · git pull · git push · git fetch · .gitignore · git check-ignore -v

Dónde leerlo:

  git help COMANDO   (o man git-COMANDO: man git-commit, man git-merge…)
  git COMANDO -h     el resumen corto de opciones
  man gitignore · man gittutorial (un tutorial completo, en el manual)

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() { :; }

_g() { git -C proyecto "$@" 2>/dev/null; }

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="un repositorio por dentro: la carpeta .git"
DEMO_UNO[1]=1
DEMO_CMD[1]='git init -q -b main demo && cd demo
ls -A
ls .git
git status'
DEMO_TXT[1]="La carpeta solo tiene .git (oculta): ahí vive toda la historia (objects/ son los commits y
archivos; refs/ las ramas; HEAD dice dónde estás). git status: rama main, sin commits todavía."

DEMO_TIT[2]="el ciclo status → add → commit"
DEMO_UNO[2]=1
DEMO_CMD[2]='git init -q -b main demo2 && cd demo2 && git config user.name demo && git config user.email demo@example.com
echo hola > a.txt; git status --short
git add a.txt; git status --short
git commit -qm "Agrega a.txt"; git status --short; git log --oneline'
DEMO_TXT[2]="?? es 'sin seguimiento'. Con add pasa a A (preparado). Después del commit, status no muestra
nada: todo está igual a la última foto. git log --oneline muestra el commit con su hash corto."

DEMO_TIT[3]="por dentro: git diff antes y después del add"
DEMO_UNO[3]=1
DEMO_CMD[3]='git init -q -b main demo3 && cd demo3 && git config user.name demo && git config user.email demo@example.com
printf "uno\ndos\n" > n.txt; git add n.txt; git commit -qm inicial
echo tres >> n.txt
echo "--- git diff:"; git diff
git add n.txt
echo "--- git diff (después del add):"; git diff; echo "--- git diff --staged:"; git diff --staged'
DEMO_TXT[3]="git diff mostró el +tres mientras no estaba preparado. Después del add, git diff quedó vacío
(lo preparado ya no es 'sin preparar') y el cambio se ve con --staged. Son los tres lugares
de la parte 1."

DEMO_TIT[4]="una rama, un commit en ella, y el merge"
DEMO_UNO[4]=1
DEMO_CMD[4]='git init -q -b main demo4 && cd demo4 && git config user.name demo && git config user.email demo@example.com
echo v1 > app.txt; git add .; git commit -qm v1
git switch -qc arreglo; echo arreglado >> app.txt; git commit -qam "Arregla app"
git switch -q main; echo "main ve: $(cat app.txt | tr "\n" " ")"
git merge -q arreglo; echo "después del merge: $(cat app.txt | tr "\n" " ")"
git log --oneline --graph'
DEMO_TXT[4]="El commit se hizo en arreglo: main no lo veía. git merge arreglo lo trajo. Como main no había
avanzado, fue un fast-forward: main simplemente pasó a apuntar al commit de arreglo."

DEMO_TIT[5]="clonar una carpeta local y ver que trae la historia"
DEMO_UNO[5]=1
DEMO_CMD[5]='git init -q -b main origen && cd origen && git config user.name demo && git config user.email demo@example.com
echo uno > x; git add x; git commit -qm uno; echo dos > x; git commit -qam dos; cd ..
git clone -q origen copia
git -C copia log --oneline
git -C copia remote -v'
DEMO_TXT[5]="La copia trae los dos commits (toda la historia), y recuerda de dónde vino: el remoto origin
es la carpeta origen. Con GitHub es igual, con una URL en vez de una ruta."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TXT[1]="Creá el repositorio proyecto (una carpeta nueva), con la rama principal llamada main."
PASO_AYUDA[1]="git init, con una opción para el nombre de la rama."
PASO_AYUDA2[1]="git init -b main proyecto crea la carpeta proyecto con su .git adentro. Sin -b, la rama
puede llamarse master (según la versión y la configuración de git)."
PASO_SOL[1]='git init -q -b main proyecto'
PASO_OK[1]="proyecto/.git existe: ahí va a vivir la historia. Todavía no hay commits.
Si borraras proyecto/.git, la carpeta quedaría como una carpeta común, sin historia.
cd proyecto para los pasos que siguen (o git -C proyecto … desde acá)."
verificar_1() {
    check_existe "existe proyecto/.git" proyecto/.git d
    check_eq "la rama es main" main "$(git -C proyecto symbolic-ref --short HEAD 2>/dev/null)"
}

PASO_TXT[2]="Configurá tu nombre y tu email SOLO para este repositorio (sin --global)."
PASO_AYUDA[2]="git config user.name y user.email, adentro de proyecto."
PASO_AYUDA2[2]="Adentro de proyecto: git config user.name \"Tu Nombre\" y git config user.email \"tu@ejemplo.com\".
Sin --global queda en proyecto/.git/config y no toca tu ~/.gitconfig."
PASO_SOL[2]='git -C proyecto config user.name "Practica Aula"; git -C proyecto config user.email "aula@example.com"'
PASO_OK[2]="Quedó en proyecto/.git/config. Cada commit de este repositorio va a decir ese nombre y ese email.
Con --global valdría para todos tus repositorios (en ~/.gitconfig).
En GitHub, tu email de commits puede ser el 'noreply' que te dan, para no publicar el tuyo."
verificar_2() {
    [ -n "$(git -C proyecto config --local user.name 2>/dev/null)" ] && pass "el repositorio tiene user.name" || fail "el repositorio tiene user.name" "git config user.name (local)" "no está"
    [ -n "$(git -C proyecto config --local user.email 2>/dev/null)" ] && pass "el repositorio tiene user.email" || fail "el repositorio tiene user.email" "git config user.email (local)" "no está"
}

PASO_TXT[3]="Adentro de proyecto: creá leeme.txt con una línea (la que quieras) y hacé el primer commit, con el
mensaje: Agrega el leeme"
PASO_AYUDA[3]="Tres pasos: crear el archivo, prepararlo con add, y commit con -m."
PASO_AYUDA2[3]="echo \"…\" > leeme.txt; git add leeme.txt; git commit -m \"Agrega el leeme\". Antes y después,
git status: vas a ver cómo cambia."
PASO_SOL[3]="cd proyecto && echo 'Proyecto de práctica' > leeme.txt && git add leeme.txt && git commit -qm 'Agrega el leeme'"
PASO_OK[3]="Primer commit: git log --oneline lo muestra con su hash corto. git status: 'nothing to commit,
working tree clean' (todo igual a la última foto).
Sin el add, git commit decía 'nothing added to commit': el commit solo lleva lo preparado."
verificar_3() {
    check_eq "hay un commit" 1 "$(_g rev-list --count HEAD)"
    check_eq "con el mensaje pedido" "Agrega el leeme" "$(_g log -1 --format=%s)"
    check_eq "leeme.txt está en el commit" leeme.txt "$(_g ls-tree --name-only HEAD | grep -x leeme.txt)"
}

PASO_TIPO[4]=respuesta
PASO_TXT[4]="Agregá una línea al final de leeme.txt y mirá git diff. ¿Qué símbolo aparece adelante de la línea
nueva?"
PASO_RESP[4]='+|un +|mas|más'
PASO_AYUDA[4]="Es el mismo formato que en la lección de diff."
PASO_AYUDA2[4]="git diff (sin nada) compara tu carpeta con lo último commiteado. Las líneas que entraron van
con un símbolo; las que se fueron, con otro."
PASO_SOL[4]="cd proyecto && echo 'segunda línea' >> leeme.txt && echo +"
PASO_OK[4]="+: lo que entró. Con - verías lo que se fue, y @@ dice en qué línea.
Todavía no está preparado: git status lo muestra como 'modified' (en rojo).
Si ahora hicieras git add, git diff quedaría vacío y el cambio se vería con git diff --staged."

PASO_TXT[5]="Commiteá ese cambio (con un mensaje que diga qué hiciste), y dejá la carpeta limpia (git status
sin nada pendiente)."
PASO_AYUDA[5]="add + commit, o el atajo para lo que ya está en seguimiento."
PASO_AYUDA2[5]="git commit -am \"Suma una segunda línea al leeme\": -a prepara todo lo que YA estaba en
seguimiento (leeme.txt lo está) y commitea. Para archivos nuevos no sirve: ahí va git add."
PASO_SOL[5]="cd proyecto && git commit -qam 'Suma una segunda línea al leeme'"
PASO_OK[5]="Dos commits. git log -p leeme.txt muestra los dos cambios, uno por commit.
-a es cómodo, pero agarra TODO lo modificado: cuando quieras commitear solo una parte, git add
de lo que va y git commit sin -a."
verificar_5() {
    check_eq "hay dos commits" 2 "$(_g rev-list --count HEAD)"
    check_eq "no quedó nada pendiente" "" "$(_g status --porcelain)"
}

PASO_TXT[6]="Que git ignore los archivos .log de proyecto: creá debug.log (con algo adentro) y hacé que git
status siga diciendo que no hay nada pendiente (commiteá lo que haga falta)."
PASO_AYUDA[6]="Un archivo .gitignore con el patrón, y ese archivo sí se commitea."
PASO_AYUDA2[6]="echo '*.log' > .gitignore. Ahora git status muestra .gitignore (nuevo) pero no debug.log.
git add .gitignore y git commit. git check-ignore -v debug.log te dice qué regla lo ignora."
PASO_SOL[6]="cd proyecto && echo 'mensajes de prueba' > debug.log && echo '*.log' > .gitignore && git add .gitignore && git commit -qm 'Ignora los .log'"
PASO_OK[6]="debug.log existe, pero git no lo ve: lo ignora la regla *.log de .gitignore. Y .gitignore está
commiteado: así vale para cualquiera que clone el proyecto.
Así se dejan afuera logs, temporales y, sobre todo, contraseñas."
verificar_6() {
    check_existe "existe proyecto/debug.log" proyecto/debug.log f
    if _g check-ignore -q debug.log; then pass "git ignora debug.log"; else fail "git ignora debug.log" "una regla en .gitignore" "no lo ignora"; fi
    check_eq "no quedó nada pendiente" "" "$(_g status --porcelain)"
}

PASO_TXT[7]="Creá la rama arreglo, pasate a ella, y commiteá ahí un archivo nuevo app.sh (con una línea)."
PASO_AYUDA[7]="git switch -c crea la rama y te pasa. Después, como siempre: add y commit."
PASO_AYUDA2[7]="git switch -c arreglo; echo 'echo hola' > app.sh; git add app.sh; git commit -m \"Agrega app.sh\".
(git checkout -b arreglo es la forma vieja de lo mismo.)"
PASO_SOL[7]="cd proyecto && git switch -qc arreglo && echo 'echo hola' > app.sh && git add app.sh && git commit -qm 'Agrega app.sh'"
PASO_OK[7]="arreglo tiene un commit más que main. git switch main y vas a ver que app.sh DESAPARECE de la
carpeta (en main no existe); git switch arreglo y vuelve.
Las ramas sirven para probar sin tocar main: si sale mal, borrás la rama y listo."
verificar_7() {
    check_eq "la rama arreglo existe" arreglo "$(_g branch --format='%(refname:short)' | grep -x arreglo)"
    check_eq "arreglo tiene un commit más que main" 1 "$(_g rev-list --count main..arreglo)"
    check_eq "y en ese commit está app.sh" app.sh "$(_g ls-tree --name-only arreglo | grep -x app.sh)"
}

PASO_TXT[8]="Volvé a main y traé los cambios de arreglo (que app.sh quede en main)."
PASO_AYUDA[8]="Pasarte a main, y git merge con el nombre de la rama."
PASO_AYUDA2[8]="git switch main; git merge arreglo. Como main no avanzó desde que abriste arreglo, git
solo mueve main hasta el commit de arreglo (fast-forward)."
PASO_SOL[8]="cd proyecto && git switch -q main && git merge -q arreglo"
PASO_OK[8]="main tiene app.sh: el merge trajo el commit. Fue un fast-forward (no hizo falta un commit de merge).
Si main también hubiera cambiado, git habría hecho un commit de merge; y si los dos tocaban las
mismas líneas, un conflicto para resolver a mano.
git branch -d arreglo la borraría (ya está mezclada)."
verificar_8() {
    check_eq "estás en main" main "$(_g symbolic-ref --short HEAD)"
    check_eq "main tiene los commits de arreglo" 0 "$(_g rev-list --count main..arreglo)"
    check_existe "app.sh está en la carpeta" proyecto/app.sh f
}

PASO_TXT[9]="Rompé leeme.txt a propósito (echo basura >> leeme.txt) y después volvelo a como estaba en el
último commit, con git."
PASO_AYUDA[9]="Hay un comando para tirar los cambios no commiteados de un archivo."
PASO_AYUDA2[9]="git restore leeme.txt reemplaza el archivo por la versión del último commit. Ojo: los cambios
que tiraste no se pueden recuperar (nunca estuvieron en un commit)."
PASO_SOL[9]="cd proyecto && echo basura >> leeme.txt && git restore leeme.txt"
PASO_OK[9]="leeme.txt volvió a la versión del último commit y git status está limpio.
Si lo hubieras preparado con add, primero git restore --staged leeme.txt (lo saca de la
preparación) y después git restore leeme.txt.
Lo que SÍ está en un commit casi nunca se pierde: git log, git show, git reflog."
verificar_9() {
    if usado 'git( +-C +[^ ]+)? +(restore|checkout +--)'; then pass "lo volviste atrás con git"; else fail "lo volviste atrás con git" "git restore leeme.txt" "no lo veo en lo que tipeaste"; fi
    check_eq "leeme.txt está como en el último commit" "$(_g show HEAD:leeme.txt)" "$(cat proyecto/leeme.txt 2>/dev/null)"
    check_eq "no quedó nada pendiente" "" "$(_g status --porcelain)"
}

PASO_TXT[10]="Desde la carpeta del sandbox (afuera de proyecto), cloná proyecto en una carpeta copia."
PASO_AYUDA[10]="git clone ORIGEN DESTINO; el origen puede ser una ruta."
PASO_AYUDA2[10]="git clone proyecto copia. Con GitHub sería git clone https://github.com/USUARIO/REPO (o
git@github.com:… con tu clave de ssh): el mismo comando."
PASO_SOL[10]="git clone -q proyecto copia"
PASO_OK[10]="copia tiene la misma historia que proyecto (git -C copia log --oneline) y recuerda de dónde
vino: git -C copia remote -v → origin es proyecto.
Desde copia, git pull traería lo nuevo de proyecto, y git push mandaría lo tuyo."
verificar_10() {
    check_existe "existe copia/.git" copia/.git d
    check_eq "copia tiene la misma historia" "$(_g rev-parse HEAD)" "$(git -C copia rev-parse HEAD 2>/dev/null)"
}

PASO_TIPO[11]=respuesta
PASO_TXT[11]="Para cerrar: ¿qué subcomando de git muestra, línea por línea, en qué commit y quién cambió cada
línea de un archivo?"
PASO_RESP[11]='blame|git blame'
PASO_AYUDA[11]="El nombre en inglés es 'culpar'."
PASO_AYUDA2[11]="git help -a lista todos los subcomandos. Este se usa para preguntar '¿quién escribió esta línea,
y por qué?' (y después git show de ese commit)."
PASO_SOL[11]='echo blame'
PASO_OK[11]="git blame ARCHIVO: cada línea con su commit, su autor y su fecha. Con eso llegás al commit que
explica el porqué (git show HASH).
Con esto tenés el flujo completo: init o clone, add, commit, ramas, merge, deshacer y remotos."

cierre() {
    cat <<'EOF'
  1. ¿Cuáles son los tres lugares por los que pasa un cambio, y qué comando lo mueve de uno a otro?
  2. ¿Qué diferencia hay entre git diff y git diff --staged?
  3. ¿Para qué sirve una rama? ¿Qué hace git merge, y cuándo hay un conflicto?
  4. ¿Qué diferencia hay entre git restore, git revert y git reset --hard?
  5. ¿Para qué sirve .gitignore, y por qué no alcanza si el archivo ya estaba commiteado?
EOF
}
