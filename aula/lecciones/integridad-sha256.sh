# Lección del Aula · huellas e integridad (desbloquea el átomo "integridad-sha256")
LECCION_ID=integridad-sha256
LECCION_TITULO="Huellas sha256: generar y verificar integridad"
LECCION_ATOMO=integridad-sha256
LECCION_MINUTOS=30
LECCION_COMANDOS="sha256sum md5sum cut"

teoria() {
    cat <<'EOF'
Una huella (hash) es un número de tamaño fijo calculado a partir del contenido de un
archivo. Si cambia UN solo bit del archivo, la huella cambia por completo. Sirve para
saber si un archivo llegó intacto (o si alguien lo modificó).

  sha256sum ARCHIVO…          imprime  HUELLA  RUTA   (64 caracteres hexadecimales)
  sha256sum *.iso > lista     guarda las huellas en una "lista de verificación"
  sha256sum -c lista          recalcula y compara: imprime  RUTA: OK  o  RUTA: FAILED
  md5sum ARCHIVO              lo mismo con MD5 (32 caracteres)

Opciones de -c (check):
  --quiet           solo muestra lo que falla
  --status          no muestra nada: la respuesta queda en el código de salida ($?)
                    0 = todo bien · 1 = algo falló
  --ignore-missing  no se queja por los archivos de la lista que no están

⚠ La RUTA queda escrita tal cual se la pasaste. Si calculaste parado afuera
   (sha256sum descargas/x.iso), la lista dice "descargas/x.iso" y hay que verificar
   desde afuera. Si calculaste adentro (cd descargas; sha256sum x.iso), desde adentro.

⚠ Un archivo que FALTA también es un fallo: "FAILED open or read".

Seguridad: MD5 y SHA-1 están rotos (se pueden fabricar dos archivos con la misma
huella). SHA-256 es el estándar actual. Cuando bajes una ISO, compará su sha256 con
el que publica el proveedor: es tu primera defensa contra un instalador alterado.

Para quedarte solo con la huella (sin la ruta):  sha256sum x | cut -d' ' -f1

Dónde leerlo:  man sha256sum  →  /-c,  /--status,  /--ignore-missing
EOF
}

preparar() {
    mkdir -p descargas entrega
    { echo "imagen de instalación"; seq 1 500; } > descargas/ubuntu.iso
    { echo "disco de rescate"; seq 1000 1300; } > descargas/rescate.img
    echo "notas de la descarga" > descargas/notas.txt
    echo "contenido A" > entrega/a.bin
    echo "contenido B" > entrega/b.bin
    echo "contenido C" > entrega/c.bin
    echo "contenido D" > entrega/d.bin
    ( cd entrega && sha256sum a.bin b.bin c.bin d.bin > SHA256SUMS )
    echo "contenido C alterado" > entrega/c.bin   # llegó corrupto
    rm entrega/d.bin                              # no llegó
}

DEMO_TIT[1]="un bit cambia toda la huella"
DEMO_CMD[1]='echo hola > a.txt
echo Hola > b.txt
sha256sum a.txt b.txt'
DEMO_TXT[1]="Una sola letra distinta y las dos huellas no se parecen en nada. Eso hace imposible
'retocar' un archivo sin que se note."

DEMO_TIT[2]="generar una lista y verificarla"
DEMO_CMD[2]='cd descargas && sha256sum ubuntu.iso rescate.img > lista.sha256 && cat lista.sha256
cd descargas && sha256sum -c lista.sha256'
DEMO_TXT[2]="La lista tiene el formato 'huella  nombre'. -c la lee, recalcula y compara cada línea."

DEMO_TIT[3]="la trampa de la ruta"
DEMO_CMD[3]='sha256sum descargas/ubuntu.iso > afuera.sha256 && cat afuera.sha256
cd descargas && sha256sum -c ../afuera.sha256'
DEMO_TXT[3]="La lista guardó 'descargas/ubuntu.iso'. Parado adentro de descargas, esa ruta no existe:
la verificación falla aunque el archivo esté perfecto."

DEMO_TIT[4]="lo que se ve cuando algo está mal"
DEMO_CMD[4]='cd entrega && sha256sum -c SHA256SUMS
cd entrega && sha256sum --quiet -c SHA256SUMS'
DEMO_TXT[4]="c.bin cambió (FAILED) y d.bin no está (FAILED open or read). --quiet deja solo los problemas."

PASO_TIPO[1]=respuesta
PASO_TXT[1]="¿Cuál es la huella SHA-256 de descargas/ubuntu.iso? (los 64 caracteres)"
PASO_RESP[1]='@set -- $(sha256sum descargas/ubuntu.iso); echo $1'
PASO_AYUDA[1]="sha256sum ARCHIVO. La huella es la primera columna. Podés copiarla de la pantalla."
PASO_SOL[1]="sha256sum descargas/ubuntu.iso | cut -d' ' -f1"
PASO_OK[1]="Ese número identifica el contenido exacto. Cualquier copia idéntica, en cualquier máquina, da lo mismo."

PASO_TXT[2]="Creá descargas/huellas.sha256 con las huellas de los .iso y los .img de descargas/ (los
.txt no), de modo que PARADO EN descargas/ la verificación automática funcione."
PASO_AYUDA[2]="Entrá a descargas/ y calculá las huellas desde ahí, con un patrón para cada extensión,
redirigiendo a huellas.sha256. Así la lista guarda solo los nombres (sin descargas/).
Después volvé a la raíz del sandbox (cd ..)."
PASO_SOL[2]='cd descargas && sha256sum *.iso *.img > huellas.sha256'
PASO_OK[2]="La lista tiene 'huella  ubuntu.iso', sin carpeta. Por eso se verifica desde adentro de descargas/."
verificar_2() {
    check_existe "existe descargas/huellas.sha256" descargas/huellas.sha256 f
    [ -f descargas/huellas.sha256 ] || return 0
    check_conjunto_txt "lista ubuntu.iso y rescate.img (y nada más)" "$(awk '{print $2}' descargas/huellas.sha256 | sed 's/^\*//')" $'ubuntu.iso\nrescate.img'
    if (cd descargas && sha256sum --status -c huellas.sha256 2>/dev/null); then pass "parado en descargas/, la verificación da OK"
    else fail "parado en descargas/, la verificación da OK" "todo OK" "algo falla (¿desde dónde calculaste?)"; fi
}

PASO_TIPO[3]=uso
PASO_TXT[3]="Verificá descargas/huellas.sha256 con sha256sum, parado en descargas/."
PASO_USO[3]='sha256sum .*(-c|--check)'
PASO_AYUDA[3]="La opción de check lee la lista y compara."
PASO_SOL[3]='cd descargas && sha256sum -c huellas.sha256'
PASO_OK[3]="Dos OK. En un script, preguntarías el código de salida en vez de leer la pantalla (lo vemos en el paso 5)."

PASO_TXT[4]="A entrega/ llegaron archivos con su lista SHA256SUMS. Escribí en corruptos.txt (en la raíz
del sandbox) el NOMBRE de cada archivo que no pasa la verificación, por el motivo que sea,
uno por línea."
PASO_AYUDA[4]="Verificá parado en entrega/ y mirá qué líneas no dicen OK. Podés escribir los nombres a
mano, o filtrar: grep -v ': OK\$' deja las fallas y cut -d: -f1 corta el nombre."
PASO_SOL[4]="cd entrega && sha256sum -c SHA256SUMS 2>/dev/null | grep -v ': OK\$' | cut -d: -f1 > ../corruptos.txt"
PASO_OK[4]="c.bin cambió y d.bin directamente no llegó: los dos son fallas de integridad."
verificar_4() { check_conjunto "corruptos.txt tiene los archivos que fallan" corruptos.txt $'c.bin\nd.bin'; }

PASO_TIPO[5]=respuesta
PASO_TXT[5]="Verificá entrega/ otra vez, ahora con --status (no muestra los OK ni los FAILED). ¿Qué valor tiene \$?
justo después? (echo \$?)"
PASO_RESP[5]='1'
PASO_AYUDA[5]="sha256sum --status -c SHA256SUMS y, en el comando siguiente, echo \$? ."
PASO_SOL[5]='cd entrega && sha256sum --status -c SHA256SUMS > /dev/null 2>&1; echo $?'
PASO_OK[5]="1 = algo falló. En un script:  if sha256sum --status -c lista; then … fi
(El archivo que falta igual se avisa: --status calla los resultados, no los errores de lectura.)"

PASO_TXT[6]="Escribí en huella-md5.txt SOLO el hash MD5 (32 caracteres, sin el nombre) de descargas/notas.txt"
PASO_AYUDA[6]="md5sum funciona igual que sha256sum. Para quedarte con la primera columna: cut con
separador espacio y campo 1."
PASO_SOL[6]="md5sum descargas/notas.txt | cut -d' ' -f1 > huella-md5.txt"
PASO_OK[6]="MD5 sirve para detectar errores de copia, pero no para seguridad: se pueden fabricar colisiones."
verificar_6() {
    [ -f huella-md5.txt ] || { fail "existe huella-md5.txt" "un archivo" "no existe"; return; }
    local esp; set -- $(md5sum descargas/notas.txt); esp=$1
    check_eq "huella-md5.txt tiene solo el hash" "$esp" "$(tr -d ' \t\r\n' < huella-md5.txt)"
}

PASO_TIPO[7]=respuesta
PASO_TXT[7]="Agregale una línea cualquiera a descargas/rescate.img y volvé a verificar huellas.sha256.
¿Qué archivo falla ahora?"
PASO_RESP[7]='rescate.img|descargas/rescate.img'
PASO_AYUDA[7]="echo algo >> descargas/rescate.img, y después la misma verificación del paso 3."
PASO_SOL[7]="echo extra >> descargas/rescate.img && cd descargas && sha256sum -c huellas.sha256 2>/dev/null | grep -v ': OK\$' | cut -d: -f1"
PASO_OK[7]="Una línea de más y la huella no coincide. Así se detecta un archivo manipulado."

PASO_TXT[8]="Regenerá descargas/huellas.sha256 para que vuelva a dar todo OK con el rescate.img nuevo."
PASO_AYUDA[8]="Es el mismo comando del paso 2: > pisa la lista vieja."
PASO_SOL[8]='cd descargas && sha256sum *.iso *.img > huellas.sha256'
PASO_OK[8]="Ojo en la vida real: regenerar la lista 'para que pase' solo vale si el cambio fue tuyo y a propósito."
verificar_8() {
    if (cd descargas && sha256sum --status -c huellas.sha256 2>/dev/null); then pass "huellas.sha256 vuelve a dar OK"
    else fail "huellas.sha256 vuelve a dar OK" "todo OK" "algo falla"; fi
    check_eq "sigue teniendo 2 archivos" 2 "$(grep -c . descargas/huellas.sha256 2>/dev/null)"
}

PASO_RC_LIBRE[9]=1
PASO_TXT[9]="Verificá entrega/ IGNORANDO los archivos que faltan, y guardá la salida en verificacion.txt
(en la raíz del sandbox)."
PASO_AYUDA[9]="Hay una opción de -c para no quejarse por los que no están (mirá la teoría)."
PASO_SOL[9]='cd entrega && sha256sum -c --ignore-missing SHA256SUMS > ../verificacion.txt'
PASO_OK[9]="Útil cuando bajaste solo algunos archivos de una lista grande (como las ISOs de una distro)."
verificar_9() {
    if grep -q 'c.bin: FAILED' verificacion.txt 2>/dev/null; then pass "verificacion.txt muestra que c.bin falla"
    else fail "verificacion.txt muestra que c.bin falla" "una línea c.bin: FAILED" "$( [ -f verificacion.txt ] && echo 'no está' || echo 'no existe el archivo')"; fi
    check_eq "verificacion.txt no menciona d.bin" 0 "$(grep -c 'd.bin' verificacion.txt 2>/dev/null)"
    check_eq "verificacion.txt tiene a.bin y b.bin OK" 2 "$(grep -cE '^[ab].bin: OK' verificacion.txt 2>/dev/null)"
}

cierre() {
    cat <<'EOF'
  1. ¿Por qué falla  sha256sum -c lista  si calculaste parado en otra carpeta?
  2. ¿Qué te dice un "FAILED open or read"? ¿Es menos grave que un FAILED?
  3. ¿Para qué sirve --status en un script?
  4. ¿Por qué no se usa MD5 para verificar un instalador descargado?
EOF
}
