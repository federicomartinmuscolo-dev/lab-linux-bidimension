# Lección del Aula · diff y patch (desbloquea el átomo "diff-parche")
LECCION_ID=diff-parche
LECCION_TITULO="diff, patch y comparar archivos"
LECCION_ATOMO=diff-parche
LECCION_MINUTOS=30
LECCION_COMANDOS="diff patch cmp"

ORIG='# configuración de la app
host=localhost
puerto=8080
modo=desarrollo
log=/var/log/app.log
usuarios_max=50'
NUEVO='# configuración de la app
host=localhost
puerto=443
modo=produccion
log=/var/log/app.log
usuarios_max=50
tls=activado'
SERV='ServerName ejemplo.local
Listen 80
DocumentRoot /var/www/html
Timeout 300
KeepAlive Off'
SERV_OK='ServerName ejemplo.local
Listen 8080
DocumentRoot /var/www/html
Timeout 300
KeepAlive On'
BASE='[red]
ip=10.0.0.5
mascara=255.255.255.0
puerta=10.0.0.1'

teoria() {
    cat <<'EOF'
diff compara dos archivos línea por línea y describe cómo convertir el PRIMERO en el
SEGUNDO. El orden importa: diff VIEJO NUEVO.

  diff a b          formato "normal": 3c3 (cambiar), 7a8 (agregar), 5d4 (borrar),
                    < líneas de a, > líneas de b
  diff -u a b       formato UNIFICADO, el que se usa para mandar cambios:
                      --- a                 el archivo viejo
                      +++ b                 el nuevo
                      @@ -3,4 +3,5 @@       desde dónde y cuántas líneas
                       contexto             (empieza con espacio)
                      -línea que sale
                      +línea que entra
  diff -q a b       solo dice SI difieren
  diff -y a b       lado a lado
  diff -w a b       ignora diferencias de espacios
  diff -r dir1 dir2 compara carpetas enteras

El código de salida es la respuesta para los scripts:  0 iguales · 1 distintos · 2 error.
cmp -s a b  no imprime nada y solo devuelve ese código: la forma más rápida de
preguntar "¿son idénticos?".

Un parche es la salida de diff -u guardada en un archivo. patch lo aplica:
  diff -u viejo nuevo > cambios.patch       crear
  patch archivo < cambios.patch             aplicar
  patch --dry-run archivo < cambios.patch   simular, sin tocar nada
  patch -R archivo < cambios.patch          revertir (deshacer)
  patch -p1 < cambios.patch                 parches de git (a/ruta b/ruta): saca 1 nivel

Dónde leerlo:  man diff → /-u,  /-q,  /-w    man patch → /-R,  /--dry-run,  /-p
               man cmp  → /-s
EOF
}

preparar() {
    mkdir -p versiones
    printf '%s\n' "$ORIG" > app.conf.orig
    printf '%s\n' "$NUEVO" > app.conf.nuevo
    printf '%s\n' "$SERV" > servidor.conf
    printf '%s\n' "$SERV_OK" > .arreglado
    diff -u --label a/servidor.conf --label b/servidor.conf servidor.conf .arreglado > arreglo.patch
    rm .arreglado
    printf '%s\n' "$BASE" > base.conf
    sed 's/10.0.0.5/10.0.0.9/' base.conf > versiones/v1.conf
    cp base.conf versiones/v2.conf
    sed 's/^ip=10.0.0.5$/ip=10.0.0.5   /' base.conf > versiones/v3.conf
    cp base.conf versiones/v4.conf
}

DEMO_TIT[1]="el formato normal"
DEMO_CMD[1]='diff app.conf.orig app.conf.nuevo'
DEMO_TXT[1]="3,4c3,4 = las líneas 3 y 4 cambian; 6a7 = después de la 6 se agrega la 7. < es el viejo, > el nuevo."

DEMO_TIT[2]="el formato unificado"
DEMO_CMD[2]='diff -u app.conf.orig app.conf.nuevo'
DEMO_TXT[2]="Las líneas con - salen, las con + entran, las demás son contexto. Es lo que ves en GitHub."

DEMO_TIT[3]="lado a lado"
DEMO_CMD[3]='diff -y -W 70 app.conf.orig app.conf.nuevo'
DEMO_TXT[3]="| marca una línea cambiada, > una agregada. Cómodo para mirar a ojo."

DEMO_TIT[4]="el código de salida"
DEMO_CMD[4]='diff -q base.conf versiones/v1.conf; echo "código de diff: $?"
cmp -s base.conf versiones/v2.conf; echo "código de cmp: $?"'
DEMO_TXT[4]="1 = distintos, 0 = idénticos. cmp -s no imprime nada: solo el código."

DEMO_TIT[5]="simular, aplicar y comprobar"
DEMO_CMD[5]='cp servidor.conf prueba.conf
patch --dry-run prueba.conf < arreglo.patch
patch prueba.conf < arreglo.patch
diff servidor.conf prueba.conf'
DEMO_TXT[5]="--dry-run dijo que entraba sin tocar nada; después se aplicó de verdad y diff muestra lo que cambió."

PASO_TIPO[1]=uso
PASO_RC_LIBRE[1]=1
PASO_TXT[1]="Mirá las diferencias entre app.conf.orig y app.conf.nuevo con diff (en el formato que quieras)."
PASO_USO[1]='diff +(-[a-zA-Z]+ +)*app\.conf\.orig +app\.conf\.nuevo'
PASO_AYUDA[1]="diff VIEJO NUEVO. diff termina con código 1 cuando hay diferencias: no es un error."
PASO_SOL[1]='diff app.conf.orig app.conf.nuevo'
PASO_OK[1]="Cambian el puerto y el modo, y se agrega tls. Si los dabas vuelta (nuevo orig), diff describía el camino inverso."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="En formato UNIFICADO, ¿cuántas líneas ENTRAN (empiezan con + , sin contar la cabecera +++)?"
PASO_RESP[2]='3'
PASO_AYUDA[2]="diff -u y contá las líneas con + a mano, o con grep -c '^+[^+]'."
PASO_SOL[2]="diff -u app.conf.orig app.conf.nuevo | grep -c '^+[^+]'"
PASO_OK[2]="puerto=443, modo=produccion y tls=activado. Un cambio de línea es 'sale la vieja, entra la nueva'."

PASO_TXT[3]="Generá cambios.patch: un diff en formato UNIFICADO que convierta app.conf.orig en
app.conf.nuevo. No modifiques esos dos archivos."
PASO_AYUDA[3]="diff con la opción de unificado, viejo primero, y la salida redirigida al archivo."
PASO_SOL[3]='diff -u app.conf.orig app.conf.nuevo > cambios.patch'
PASO_OK[3]="Ese archivo es un parche: se lo podés mandar a otro y con patch replica tus cambios."
verificar_3() {
    check_existe "existe cambios.patch" cambios.patch f
    [ -f cambios.patch ] || return 0
    if grep -q '^@@ ' cambios.patch && grep -q '^--- ' cambios.patch; then pass "está en formato unificado"
    else fail "está en formato unificado" "cabeceras --- / +++ y bloques @@" "otro formato"; fi
    local t; t=$(mktemp /tmp/aula-patch.XXXXXX)
    if patch -s -f -o "$t" app.conf.orig cambios.patch < /dev/null >/dev/null 2>&1 && cmp -s "$t" app.conf.nuevo; then
        pass "aplicado a app.conf.orig da app.conf.nuevo"
    else
        fail "aplicado a app.conf.orig da app.conf.nuevo" "el contenido de app.conf.nuevo" "otra cosa (¿el orden viejo/nuevo?)"
    fi
    rm -f "$t" "$t.rej" "$t.orig"
    check_eq "app.conf.orig sigue intacto" "$ORIG" "$(cat app.conf.orig)"
}

PASO_TXT[4]="Un compañero te mandó arreglo.patch para servidor.conf. Aplicalo."
PASO_AYUDA[4]="patch ARCHIVO < PARCHE. Podés mirar antes el parche con cat: ¿qué líneas cambia?"
PASO_SOL[4]='patch servidor.conf < arreglo.patch'
PASO_OK[4]="Listen pasó a 8080 y KeepAlive a On. patch encontró dónde aplicar gracias a las líneas de contexto."
verificar_4() { check_contenido "servidor.conf tiene el arreglo aplicado" servidor.conf "$SERV_OK"$'\n'; }

PASO_TXT[5]="Deshacé el parche: dejá servidor.conf como estaba antes del paso 4."
PASO_AYUDA[5]="patch tiene una opción para aplicar un parche al revés (Reverse)."
PASO_SOL[5]='patch -R servidor.conf < arreglo.patch'
PASO_OK[5]="patch -R es tu botón de deshacer cuando un cambio salió mal."
verificar_5() { check_contenido "servidor.conf volvió al original" servidor.conf "$SERV"$'\n'; }

PASO_TIPO[6]=uso
PASO_TXT[6]="Probá aplicar arreglo.patch a servidor.conf otra vez, pero SIN modificar nada: solo simulando."
PASO_USO[6]='patch .*--dry-run|--dry-run.*patch|patch +.*-C'
PASO_AYUDA[6]="patch tiene una opción para hacer una 'corrida en seco' (mirá man patch)."
PASO_SOL[6]='patch --dry-run servidor.conf < arreglo.patch'
PASO_OK[6]="--dry-run te dice si el parche entra limpio antes de tocar un archivo de producción."

PASO_TIPO[7]=respuesta
PASO_TXT[7]="¿Qué código de salida (\$?) da diff al comparar base.conf con versiones/v2.conf?"
PASO_RESP[7]='0'
PASO_AYUDA[7]="Corré el diff y, en el comando siguiente, echo \$? ."
PASO_SOL[7]='diff -q base.conf versiones/v2.conf > /dev/null; echo $?'
PASO_OK[7]="0 = idénticos. Por eso  if diff -q a b > /dev/null; then …  funciona en un script."

PASO_TXT[8]="Escribí en iguales.txt los nombres de los archivos de versiones/ que son IDÉNTICOS a
base.conf (solo el nombre, como v2.conf, uno por línea)."
PASO_AYUDA[8]="Compará base.conf contra cada uno (diff -q o cmp -s) y anotá los iguales; podés escribir
iguales.txt a mano. Otra vía: sha256sum de todos, y mirás qué huellas coinciden."
PASO_SOL[8]='for f in versiones/*.conf; do cmp -s "$f" base.conf && basename "$f"; done > iguales.txt'
PASO_OK[8]="v2 y v4. v3 PARECE igual, pero tiene espacios al final de una línea: para cmp eso ya es otro archivo."
verificar_8() { check_conjunto "iguales.txt tiene los archivos idénticos a base.conf" iguales.txt $'v2.conf\nv4.conf'; }

PASO_TIPO[9]=respuesta
PASO_TXT[9]="versiones/v3.conf difiere de base.conf solo en espacios. Si comparás IGNORANDO los
espacios, ¿diff dice que son iguales? (si o no)"
PASO_RESP[9]='si|sí'
PASO_AYUDA[9]="diff tiene una opción para ignorar los espacios (mirá la teoría). Fijate qué imprime y el código."
PASO_SOL[9]='diff -w -q base.conf versiones/v3.conf > /dev/null && echo si || echo no'
PASO_OK[9]="-w ignora espacios y tabulaciones. Para ver los invisibles: cat -A versiones/v3.conf (los $ marcan el fin de línea)."

cierre() {
    cat <<'EOF'
  1. ¿Por qué importa el orden en  diff viejo nuevo ?
  2. ¿Qué significan las líneas con -, con + y con espacio en un diff -u?
  3. ¿Cómo deshacés un parche que ya aplicaste? ¿Y cómo probás uno sin aplicarlo?
  4. ¿Qué te devuelve cmp -s y por qué es útil en un script?
EOF
}
