# Lección del Aula · huellas e integridad (desbloquea el átomo "integridad-sha256")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
LECCION_ID=integridad-sha256
LECCION_VERSION=2
LECCION_TITULO="Huellas sha256: generar y verificar integridad"
LECCION_ATOMO=integridad-sha256
LECCION_MINUTOS=45
LECCION_COMANDOS="sha256sum md5sum cut"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: una huella digital del contenido"
teoria_1() {
    cat <<'EOF'
Una huella (hash) es un número de tamaño FIJO que se calcula a partir del CONTENIDO de
un archivo. Como una huella digital: no te dice nada del archivo, pero lo identifica.

   $ sha256sum descargas/ubuntu.iso
   9f2c…e41a  descargas/ubuntu.iso
   └── 64 caracteres hexadecimales ──┘  (256 bits, de ahí el nombre)

   Un archivo de 3 bytes y uno de 3 GB dan una huella del mismo largo: 64 caracteres.

Tres propiedades la hacen útil, y conviene entender cada una:

   1. DETERMINISTA: el mismo contenido da SIEMPRE la misma huella, en cualquier máquina
      y en cualquier momento. Por eso podés comparar tu copia con la del proveedor sin
      tener la del proveedor: solo su huella.

   2. SOLO el contenido: el nombre, la fecha, los permisos o la carpeta no entran en la
      cuenta. Una copia con otro nombre y otra fecha tiene la MISMA huella (demo 5).
      Pero los bytes, todos: un salto de línea extra (el de echo, lección de binarios)
      ya es otro contenido.

   3. EFECTO AVALANCHA: si cambia UN solo bit, la huella cambia por completo, sin
      parecido con la anterior. No hay "casi igual": o coincide entera, o no.
         echo hola | sha256sum   →  133e…
         echo Hola | sha256sum   →  otra cosa completamente distinta

Y una más, la que la hace segura: es de UN SOLO SENTIDO. Del archivo sale la huella,
pero de la huella no se puede volver al archivo, ni fabricar otro archivo con la misma
huella (con SHA-256, hoy, no se puede en un tiempo razonable).

Para qué se usa:

   · verificar una descarga: ¿la ISO que bajé es la que publicó el proveedor?
   · verificar una copia: ¿el respaldo quedó idéntico al original?
   · detectar cambios: ¿alguien tocó los archivos de /etc desde ayer? (si guardaste las
     huellas de ayer, lo sabés en un segundo)

¿Y cifrar? No: una huella no esconde nada ni se puede "descifrar". Es otra cosa
(lección de binarios: codificar, cifrar y resumir no son lo mismo).

Demos 1 y 5: el efecto avalancha, y la huella que no mira el nombre ni la fecha.
EOF
}

TEORIA_TIT[2]="Generar y verificar: la lista y la trampa de la ruta"
teoria_2() {
    cat <<'EOF'
   sha256sum ARCHIVO…            imprime  HUELLA  RUTA  por cada archivo
   sha256sum *.iso > lista       guarda esas líneas en una "lista de verificación"
   sha256sum -c lista            (check) lee la lista, recalcula cada huella y compara:
                                   ubuntu.iso: OK
                                   rescate.img: FAILED

La lista no tiene nada de mágico: es TEXTO, una línea por archivo.

   $ cat lista
   9f2c…e41a  ubuntu.iso
   7b1d…0c3f  rescate.img
   └ huella ┘  └ la RUTA, escrita tal cual se la pasaste ┘

⚠ La trampa: la ruta se guarda como TEXTO, y -c la lee desde donde estés AHORA

   Es la misma idea que el cartel del enlace simbólico (lección de enlaces): una ruta
   relativa se interpreta desde el lugar donde se usa.

   parado en el sandbox:           sha256sum descargas/ubuntu.iso > afuera.sha256
      la lista dice:  "descargas/ubuntu.iso"

   después, parado en descargas/:  sha256sum -c ../afuera.sha256
      -c busca "descargas/ubuntu.iso" desde descargas/  →  descargas/descargas/…
      ubuntu.iso: FAILED open or read          ← y el archivo está perfecto

   La regla: verificá desde el MISMO lugar donde calculaste. O calculá desde adentro
   de la carpeta, así la lista guarda solo los nombres:

      cd descargas
      sha256sum *.iso *.img > huellas.sha256      ← la lista: "ubuntu.iso", sin carpeta
      sha256sum -c huellas.sha256                 ← y se verifica desde ahí mismo

   ¿Y rutas absolutas (/home/alumno/descargas/…)? Funcionan desde cualquier lado, pero
   la lista deja de servir si movés la carpeta o se la mandás a otro. Las listas que
   publican los proyectos (SHA256SUMS) usan solo los nombres.

Para quedarte con la huella sola, sin la ruta (por ejemplo, para compararla):
   sha256sum x.iso | cut -d' ' -f1

Demos 2 y 3: generar y verificar una lista, y la trampa de la ruta.
EOF
}

TEORIA_TIT[3]="Leer el resultado: OK, FAILED y FAILED open or read"
teoria_3() {
    cat <<'EOF'
sha256sum -c te puede responder tres cosas por cada archivo, y no significan lo mismo:

   ubuntu.iso: OK
      Recalculó la huella y coincide. El contenido es exactamente el de la lista.

   c.bin: FAILED
      Leyó el archivo, recalculó, y la huella NO coincide. El contenido CAMBIÓ: se
      corrompió, se modificó, o es otro archivo con el mismo nombre. Es una prueba
      concreta de que algo pasó.

   d.bin: FAILED open or read
      NO PUDO LEER el archivo, así que ni siquiera calculó la huella. Puede ser que:
        · no exista (no llegó, lo borraron, lo renombraron)
        · la ruta de la lista no se lea bien desde donde estás (la trampa de la parte 2)
        · no tengas permiso de lectura (demo 6)
      No prueba que el contenido cambió: dice que NO SABE. Y eso tampoco es "todo bien".

   ¿Cuál es más grave? Los dos son fallas de integridad: ninguno te deja confirmar que
   tenés lo que esperabas. La diferencia es qué investigás: un FAILED pide averiguar
   qué cambió; un open or read pide averiguar por qué no se pudo leer.

Al final, sha256sum resume con un aviso por stderr:
   WARNING: 1 computed checksum did NOT match       (los FAILED)
   WARNING: 1 listed file could not be read         (los open or read)

Las opciones de -c, para no leerlo todo a ojo:

   --quiet            no muestra los OK: solo lo que falla. Con una lista de 2000
                      archivos, es la forma de ver los 3 que importan.
   --ignore-missing   no se queja por los archivos de la lista que no están. Útil
                      cuando bajaste SOLO algunos archivos de una lista grande (las
                      ISOs de una distribución), y querés verificar esos.
   --status           no muestra nada: la respuesta queda solo en el código de salida
                      (parte 4).

Demos 4 y 6: lo que se ve cuando algo está mal, y el open or read por permisos.
EOF
}

TEORIA_TIT[4]="Para scripts: --status y el código de salida"
teoria_4() {
    cat <<'EOF'
En un script no querés LEER "OK" y "FAILED": querés que el script DECIDA solo. Para
eso está el código de salida, que todo comando deja al terminar (lección de diff):

   0       todo bien: todos los archivos dieron OK
   ≠ 0     algo falló (1 con sha256sum)

   El shell lo guarda en $? , pero solo hasta el comando siguiente:
      sha256sum -c lista
      echo $?                   ← el código de sha256sum
      echo $?                   ← ahora es el del echo anterior (0)

--status: callado, que responda con el código

   --status hace que sha256sum NO imprima los resultados. No es para "ir más rápido":
   es para que la respuesta vaya directo a un if, sin texto en el medio.

      if sha256sum --status -c huellas.sha256; then
          echo "respaldo intacto"
      else
          echo "ALERTA: algo cambió o falta" >&2
          exit 1
      fi

   if ejecuta el comando y mira SOLO su código: 0 es "sí". Así, un cron puede
   verificar los respaldos cada noche y avisarte solo si algo anda mal.

   (En Ubuntu 26.04, sha256sum es la versión de uutils, y con --status igual te
   muestra el aviso de un archivo que falta. El código es el mismo. Si querés silencio
   total:  sha256sum --status -c lista > /dev/null 2>&1 ; el if funciona igual.)

Comparar una sola huella, en un script:

   esperada="9f2c…e41a"
   real=$(sha256sum ubuntu.iso | cut -d' ' -f1)
   [ "$real" = "$esperada" ] && echo "coincide" || echo "NO coincide"

   O con el formato de la lista, por stdin:
   echo "9f2c…e41a  ubuntu.iso" | sha256sum -c

Demo 7: --status y el código de salida.
EOF
}

TEORIA_TIT[5]="Seguridad: MD5, SHA-256 y de dónde sacás la huella"
teoria_5() {
    cat <<'EOF'
Hay varios algoritmos, y no todos sirven para lo mismo:

   md5sum       MD5      32 caracteres     ROTO para seguridad
   sha1sum      SHA-1    40 caracteres     ROTO para seguridad
   sha256sum    SHA-256  64 caracteres     el estándar actual
   sha512sum    SHA-512  128 caracteres    más largo todavía

¿Qué quiere decir "roto"? Que se pueden fabricar COLISIONES: dos archivos distintos
con la misma huella. Un atacante arma un instalador limpio y otro con malware que dan
el mismo MD5. Te publica la huella del limpio, te hace bajar el otro, y la
verificación dice OK. La huella dejó de probar nada.

   MD5 todavía sirve para detectar errores de copia accidentales (un disco que falla,
   una descarga cortada): el azar no fabrica colisiones. Para seguridad, SHA-256.

La otra mitad de la seguridad: DE DÓNDE sacás la huella esperada

   Una huella solo vale si la conseguiste por un canal que el atacante NO controla.
   Si alguien puede cambiarte el instalador en la descarga, también puede cambiarte el
   archivo SHA256SUMS que está al lado. Comparar dos cosas que te dio el mismo
   atacante no prueba nada.

   Por eso:
   · la huella, de la web oficial del proyecto, por HTTPS
   · mejor todavía: el archivo de huellas FIRMADO (SHA256SUMS.gpg). La firma la
     verifica gpg con la clave pública del proyecto: eso sí prueba quién lo publicó.

En ciberseguridad, las huellas aparecen en todos lados:
   · los antivirus y las bases de malware identifican archivos por su sha256
   · en un análisis forense, se calcula la huella de la evidencia ANTES de tocarla,
     para poder probar después que nadie la modificó
   · las herramientas de integridad (AIDE, Tripwire) guardan las huellas de /etc y de
     los programas del sistema, y te avisan si alguno cambia

Demo 8: MD5 contra SHA-256 del mismo archivo.
EOF
}

TEORIA_TIT[6]="Errores típicos, machete y dónde leerlo"
teoria_6() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ sha256sum -c lista   y todo da "FAILED open or read", con los archivos perfectos
    La lista guardó las rutas desde otra carpeta, y -c las lee desde donde estás.
    → verificá desde donde calculaste, o calculá desde adentro de la carpeta

  ✘ un "open or read" tomado como algo menor
    No pudo leer: puede faltar, estar en otra ruta o sin permiso. No sabés si está bien.
    → investigá por qué (ls -l, la ruta de la lista)

  ✘ regenerar la lista para que "vuelva a dar OK"
    Solo vale si el cambio lo hiciste vos, a propósito. Si no, borraste la evidencia.

  ✘ echo $?  dos comandos después del sha256sum
    $? es el código del ÚLTIMO comando.
    → justo después, o directamente en un if

  ✘ confiar en MD5 para verificar un instalador
    Se pueden fabricar colisiones.   → sha256sum

  ✘ bajar el instalador y su SHA256SUMS del mismo espejo no oficial
    Si te cambiaron uno, te pudieron cambiar el otro.
    → la huella del sitio oficial, por HTTPS, o la lista firmada con gpg

  ✘ echo 'texto' | sha256sum   para la huella de un texto exacto
    echo agrega un salto de línea, que también entra en la cuenta.
    → printf 'texto' | sha256sum

Machete:

  sha256sum f                   huella y nombre
  sha256sum f | cut -d' ' -f1   solo la huella
  sha256sum *.iso > lista       generar la lista (¡desde la carpeta correcta!)
  sha256sum -c lista            verificar: OK / FAILED / FAILED open or read
  sha256sum --quiet -c lista    solo lo que falla
  sha256sum --ignore-missing -c lista      solo los que tenés
  if sha256sum --status -c lista; then …   para scripts
  printf 'x' | sha256sum        la huella de un texto (el - es "stdin")
  md5sum · sha1sum · sha512sum  otros algoritmos (los dos primeros, rotos)

Dónde leerlo:

  man sha256sum  →  /-c     /--status     /--quiet     /--ignore-missing
  man md5sum     →  (las mismas opciones; el aviso de que MD5 no es seguro)
  info coreutils →  "sha2 utilities", con el formato de la lista

Con esto ya podés ir a los pasos: aula paso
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

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="un bit cambia toda la huella"
DEMO_CMD[1]='echo hola > a.txt
echo Hola > b.txt
sha256sum a.txt b.txt'
DEMO_TXT[1]="Una sola letra distinta (en bits, una h y una H difieren en uno solo) y las dos
huellas no se parecen en nada. Eso hace imposible 'retocar' un archivo sin que se
note."

DEMO_TIT[2]="generar una lista y verificarla"
DEMO_CMD[2]='cd descargas && sha256sum ubuntu.iso rescate.img > lista.sha256 && cat lista.sha256
cd descargas && sha256sum -c lista.sha256'
DEMO_TXT[2]="La lista es texto: 'huella  nombre', una línea por archivo. -c la lee, recalcula cada
huella y compara. Calculada y verificada desde el mismo lugar (adentro de descargas/):
todo OK."

DEMO_TIT[3]="por dentro: la trampa de la ruta"
DEMO_CMD[3]='sha256sum descargas/ubuntu.iso > afuera.sha256 && cat afuera.sha256
cd descargas && sha256sum -c ../afuera.sha256 2>/dev/null
sha256sum -c afuera.sha256'
DEMO_TXT[3]="La lista guardó el texto 'descargas/ubuntu.iso'. Parado adentro de descargas/, -c
busca descargas/ubuntu.iso desde ahí, o sea descargas/descargas/…: open or read, con
el archivo perfecto. Parado en el lugar donde se calculó (la última línea), OK."

DEMO_TIT[4]="lo que se ve cuando algo está mal"
DEMO_CMD[4]='cd entrega && sha256sum -c SHA256SUMS
cd entrega && sha256sum --quiet -c SHA256SUMS'
DEMO_TXT[4]="c.bin se leyó y su huella no coincide: FAILED (el contenido cambió). d.bin no se pudo
leer: FAILED open or read (no llegó). Al final, los avisos por stderr. --quiet deja
solo los problemas."

DEMO_TIT[5]="por dentro: la huella mira solo el contenido"
DEMO_CMD[5]='cp descargas/notas.txt otro-nombre.txt
touch -d 2001-01-01 otro-nombre.txt
sha256sum descargas/notas.txt otro-nombre.txt
printf "hola" | sha256sum
echo "hola" | sha256sum'
DEMO_TXT[5]="La copia tiene otro nombre, otra carpeta y una fecha de 2001, y la misma huella: solo
cuenta el contenido. En cambio 'hola' con y sin el salto de línea que agrega echo dan
huellas distintas: ese byte también es contenido. El - en vez de un nombre es 'lo que
llegó por stdin'."

DEMO_TIT[6]="por dentro: open or read no es solo 'falta'"
DEMO_CMD[6]='cd descargas && sha256sum notas.txt > l.sha256
cd descargas && chmod 000 notas.txt && sha256sum -c l.sha256
ls -l descargas/notas.txt'
DEMO_TXT[6]="notas.txt EXISTE (ls lo muestra), pero sin permiso de lectura sha256sum no puede
abrirlo: FAILED open or read, con 'Permission denied' en el aviso. open or read
significa 'no pude leer', por la razón que sea. (Como root sí lo leería: los permisos
son el tema del Acto III.)"

DEMO_TIT[7]="--status y el código de salida"
DEMO_CMD[7]=$(cat <<'EOF'
cd descargas && sha256sum ubuntu.iso > l.sha256 && sha256sum --status -c l.sha256; echo "código: $?"
cd entrega && sha256sum --status -c SHA256SUMS > /dev/null 2>&1; echo "código: $?"
cd entrega && if sha256sum --status -c SHA256SUMS 2>/dev/null; then echo intacto; else echo "ALERTA"; fi
EOF
)
DEMO_TXT[7]="Con --status no hay OK ni FAILED en pantalla: la respuesta es el código. 0 en
descargas/ (todo bien), 1 en entrega/ (algo falló). El if usa ese código directamente:
así un script decide solo. La línea de d.bin que se coló en el último es la
particularidad de uutils: avisa el archivo que falta aun con --status (GNU no). Por
eso el segundo comando manda todo a /dev/null."

DEMO_TIT[8]="MD5 contra SHA-256"
DEMO_CMD[8]='md5sum descargas/ubuntu.iso
sha1sum descargas/ubuntu.iso
sha256sum descargas/ubuntu.iso'
DEMO_TXT[8]="Mismo archivo, tres algoritmos: 32, 40 y 64 caracteres. Más largo no es lo
importante: MD5 y SHA-1 están rotos (se fabrican colisiones). Para verificar algo que
importa, SHA-256."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=respuesta
PASO_TXT[1]="¿Cuál es la huella SHA-256 de descargas/ubuntu.iso? (los 64 caracteres)"
PASO_RESP[1]='@set -- $(sha256sum descargas/ubuntu.iso); echo $1'
PASO_AYUDA[1]="sha256sum ARCHIVO. La huella es la primera columna. Podés copiarla de la
pantalla."
PASO_AYUDA2[1]="sha256sum lee todos los bytes del archivo, los pasa por el algoritmo y te
imprime el resultado (64 caracteres hex) seguido de la ruta. Para quedarte solo con la
huella: cut -d' ' -f1, porque la separa de la ruta un espacio."
PASO_SOL[1]="sha256sum descargas/ubuntu.iso | cut -d' ' -f1"
PASO_OK[1]="Esa es la huella: 64 caracteres que identifican el contenido exacto de ubuntu.iso.
Cualquier copia idéntica, en cualquier máquina, con cualquier nombre o fecha, da lo
mismo (demo 5).
Si le cambiaras un solo byte, la huella sería otra completamente distinta."

PASO_TXT[2]="Creá descargas/huellas.sha256 con las huellas de los .iso y los .img de descargas/
(los .txt no), de modo que PARADO EN descargas/ la verificación automática funcione."
PASO_AYUDA[2]="Entrá a descargas/ y calculá las huellas desde ahí, con un patrón para cada
extensión, redirigiendo a huellas.sha256. Así la lista guarda solo los nombres (sin
descargas/). Después volvé a la raíz del sandbox (cd ..)."
PASO_AYUDA2[2]="La lista guarda cada ruta como TEXTO, tal cual se la pasaste a sha256sum. Si
calculás parado en descargas/, las rutas son solo 'ubuntu.iso' y 'rescate.img', y esas
se leen bien desde descargas/. Los dos patrones (*.iso *.img) los expande bash y dejan
afuera los .txt."
PASO_SOL[2]='cd descargas && sha256sum *.iso *.img > huellas.sha256'
PASO_OK[2]="La lista tiene 'huella  ubuntu.iso' y 'huella  rescate.img', sin carpeta.
Por eso se verifica desde adentro de descargas/: ahí esos nombres existen.
Si la hubieras generado desde el sandbox (sha256sum descargas/*.iso …), la lista diría
'descargas/ubuntu.iso', y desde adentro de descargas/ fallaría. Es el paso
siguiente."
verificar_2() {
    check_existe "existe descargas/huellas.sha256" descargas/huellas.sha256 f
    [ -f descargas/huellas.sha256 ] || return 0
    check_conjunto_txt "lista ubuntu.iso y rescate.img (y nada más)" "$(awk '{print $2}' descargas/huellas.sha256 | sed 's/^\*//')" $'ubuntu.iso\nrescate.img'
    if (cd descargas && sha256sum --status -c huellas.sha256 2>/dev/null); then pass "parado en descargas/, la verificación da OK"
    else fail "parado en descargas/, la verificación da OK" "todo OK" "algo falla (¿desde dónde calculaste?)"; fi
}

PASO_TIPO[3]=respuesta
PASO_TXT[3]="El error típico. Desde la raíz del sandbox, corré:
    sha256sum descargas/ubuntu.iso > afuera.sha256
    cd descargas
    sha256sum -c ../afuera.sha256
    cd ..
¿Qué te dijo sobre ubuntu.iso: OK, FAILED o FAILED open or read?"
PASO_RESP[3]='failed open or read|open or read'
PASO_AYUDA[3]="Corrélos y leé la línea del resultado. Después mirá qué ruta guardó la lista:
cat afuera.sha256"
PASO_AYUDA2[3]="La lista guardó el texto 'descargas/ubuntu.iso', porque así se lo pasaste. Al
verificar parado en descargas/, -c busca esa ruta DESDE AHÍ: descargas/descargas/
ubuntu.iso, que no existe. No puede abrir el archivo, así que ni calcula la huella."
PASO_SOL[3]="sha256sum descargas/ubuntu.iso > afuera.sha256; cd descargas && sha256sum -c ../afuera.sha256 2>/dev/null | grep -o 'FAILED open or read'"
PASO_OK[3]="FAILED open or read, y el archivo está perfecto.
La lista guardó la ruta 'descargas/ubuntu.iso' como texto, y -c la leyó desde
descargas/: buscó descargas/descargas/ubuntu.iso. Es el cartel del enlace simbólico
otra vez (lección de enlaces): una ruta relativa se lee desde donde se usa.
La regla: verificá desde el mismo lugar donde calculaste."

PASO_TIPO[4]=uso
PASO_TXT[4]="Verificá descargas/huellas.sha256 con sha256sum, parado en descargas/."
PASO_USO[4]='sha256sum .*(-c|--check).*huellas\.sha256'
PASO_AYUDA[4]="La opción de check lee la lista y compara."
PASO_AYUDA2[4]="Con -c, sha256sum no calcula huellas de los archivos que le nombrás: lee la LISTA,
y para cada línea abre la ruta que dice, recalcula su huella y la compara con la
anotada. Parado donde se generó (descargas/), las rutas se leen bien."
PASO_SOL[4]='cd descargas && sha256sum -c huellas.sha256'
PASO_OK[4]="Dos OK: las huellas recalculadas coinciden con las de la lista.
Esta vez funcionó porque la lista guarda solo nombres y la verificaste desde la misma
carpeta donde la generaste.
En un script, preguntarías el código de salida en vez de leer la pantalla (paso 6)."

PASO_TXT[5]="A entrega/ llegaron archivos con su lista SHA256SUMS. Escribí en corruptos.txt (en
la raíz del sandbox) el NOMBRE de cada archivo que no pasa la verificación, por el
motivo que sea, uno por línea."
PASO_AYUDA[5]="Verificá parado en entrega/ y mirá qué líneas no dicen OK. Podés escribir los
nombres a mano, o filtrar: grep -v ': OK\$' deja las fallas y cut -d: -f1 corta el
nombre."
PASO_AYUDA2[5]="Cada línea del resultado es 'nombre: veredicto'. Las que no terminan en ': OK'
son las fallas, sea FAILED o FAILED open or read: las dos cuentan. grep -v las deja
pasar, cut -d: -f1 se queda con lo que está antes de los dos puntos, y el 2>/dev/null
tira los avisos de stderr. El archivo va a la raíz: ../corruptos.txt."
PASO_SOL[5]="cd entrega && sha256sum -c SHA256SUMS 2>/dev/null | grep -v ': OK\$' | cut -d: -f1 > ../corruptos.txt"
PASO_OK[5]="c.bin y d.bin.
c.bin dio FAILED: se leyó y su contenido cambió. d.bin dio FAILED open or read: no se
pudo leer porque no llegó.
Los dos son fallas de integridad: con ninguno de los dos podés confirmar que tenés lo
que te mandaron. Si contabas solo los FAILED, te quedaba d.bin afuera."
verificar_5() { check_conjunto "corruptos.txt tiene los archivos que fallan" corruptos.txt $'c.bin\nd.bin'; }

PASO_TIPO[6]=respuesta
PASO_TXT[6]="Verificá entrega/ otra vez, ahora con --status (no muestra los OK ni los FAILED).
¿Qué valor tiene \$? justo después? (echo \$?)"
PASO_RESP[6]='1'
PASO_AYUDA[6]="sha256sum --status -c SHA256SUMS y, en el comando siguiente, echo \$? ."
PASO_AYUDA2[6]="Con --status, sha256sum no imprime los resultados: la respuesta queda SOLO en su
código de salida, que el shell guarda en \$?. 0 es 'todo bien' y cualquier otro número
es 'algo falló'. Tiene que ser el comando inmediatamente siguiente: si no, \$? ya es
el código de otro."
PASO_SOL[6]='cd entrega && sha256sum --status -c SHA256SUMS > /dev/null 2>&1; echo $?'
PASO_OK[6]="1 = algo falló (c.bin y d.bin).
--status no imprimió los OK ni los FAILED: la respuesta fue el código. No es para ir
más rápido, es para que un script decida solo:
if sha256sum --status -c lista; then echo intacto; else echo ALERTA; fi
(En Ubuntu 26.04, uutils igual avisa del archivo que falta; el código es el mismo.)"

PASO_TXT[7]="Escribí en huella-md5.txt SOLO el hash MD5 (32 caracteres, sin el nombre) de
descargas/notas.txt"
PASO_AYUDA[7]="md5sum funciona igual que sha256sum. Para quedarte con la primera columna: cut
con separador espacio y campo 1."
PASO_AYUDA2[7]="md5sum imprime 'huella  nombre', igual que sha256sum pero con 32 caracteres.
cut -d' ' -f1 corta en el primer espacio y se queda con lo de antes: la huella. Y > la
manda al archivo."
PASO_SOL[7]="md5sum descargas/notas.txt | cut -d' ' -f1 > huella-md5.txt"
PASO_OK[7]="huella-md5.txt tiene los 32 caracteres del MD5.
MD5 sirve para detectar errores de copia accidentales, pero no para seguridad: se
pueden fabricar dos archivos distintos con el mismo MD5 (parte 5).
Para verificar un instalador o una evidencia, siempre SHA-256."
verificar_7() {
    [ -f huella-md5.txt ] || { fail "existe huella-md5.txt" "un archivo" "no existe"; return; }
    local esp; set -- $(md5sum descargas/notas.txt); esp=$1
    check_eq "huella-md5.txt tiene solo el hash" "$esp" "$(tr -d ' \t\r\n' < huella-md5.txt)"
}

PASO_TIPO[8]=respuesta
PASO_TXT[8]="Agregale una línea cualquiera a descargas/rescate.img y volvé a verificar
huellas.sha256. ¿Qué archivo falla ahora?"
PASO_RESP[8]='rescate.img|descargas/rescate.img'
PASO_AYUDA[8]="echo algo >> descargas/rescate.img, y después la misma verificación del paso 4."
PASO_AYUDA2[8]="Con >> agregás bytes al final de rescate.img: su contenido cambia. Al verificar,
sha256sum recalcula la huella de cada archivo de la lista. La de rescate.img ya no va
a coincidir con la anotada, y por el efecto avalancha no va a ser ni parecida."
PASO_SOL[8]="echo extra >> descargas/rescate.img && cd descargas && sha256sum -c huellas.sha256 2>/dev/null | grep -v ': OK\$' | cut -d: -f1"
PASO_OK[8]="rescate.img: FAILED. Una línea de más y la huella no coincide.
Así se detecta un archivo manipulado o corrupto, aunque el cambio sea mínimo y
el tamaño casi el mismo.
ubuntu.iso siguió dando OK: cada huella depende solo de su archivo."

PASO_TXT[9]="Regenerá descargas/huellas.sha256 para que vuelva a dar todo OK con el rescate.img
nuevo."
PASO_AYUDA[9]="Es el mismo comando del paso 2: > pisa la lista vieja."
PASO_AYUDA2[9]="Regenerar es volver a calcular las huellas de los archivos como están AHORA y
reemplazar la lista. Desde descargas/, el mismo comando del paso 2: > vacía la lista
vieja y escribe la nueva."
PASO_SOL[9]='cd descargas && sha256sum *.iso *.img > huellas.sha256'
PASO_OK[9]="huellas.sha256 vuelve a dar todo OK: ahora tiene la huella del rescate.img nuevo.
Ojo en la vida real: regenerar la lista 'para que pase' solo vale si el cambio fue
tuyo y a propósito.
Si no sabés por qué cambió un archivo, regenerar la lista es borrar la evidencia."
verificar_9() {
    if (cd descargas && sha256sum --status -c huellas.sha256 2>/dev/null); then pass "huellas.sha256 vuelve a dar OK"
    else fail "huellas.sha256 vuelve a dar OK" "todo OK" "algo falla"; fi
    check_eq "sigue teniendo 2 archivos" 2 "$(grep -c . descargas/huellas.sha256 2>/dev/null)"
}

PASO_RC_LIBRE[10]=1
PASO_TXT[10]="Verificá entrega/ IGNORANDO los archivos que faltan, y guardá la salida en
verificacion.txt (en la raíz del sandbox)."
PASO_AYUDA[10]="Hay una opción de -c para no quejarse por los que no están (mirá la teoría,
parte 3)."
PASO_AYUDA2[10]="--ignore-missing hace que -c saltee las líneas de la lista cuyo archivo no
existe: no las marca como open or read. Los que sí están se verifican igual. La salida
normal (los OK y FAILED) va a ../verificacion.txt con >."
PASO_SOL[10]='cd entrega && sha256sum -c --ignore-missing SHA256SUMS > ../verificacion.txt'
PASO_OK[10]="verificacion.txt tiene a.bin y b.bin OK, c.bin FAILED, y d.bin ni aparece.
--ignore-missing salteó d.bin, que no estaba. c.bin, que sí estaba, se verificó igual
y falló.
Útil cuando bajaste solo algunos archivos de una lista grande (como las ISOs de una
distribución). No lo uses para 'callar' un archivo que tenía que estar."
verificar_10() {
    if grep -q 'c.bin: FAILED' verificacion.txt 2>/dev/null; then pass "verificacion.txt muestra que c.bin falla"
    else fail "verificacion.txt muestra que c.bin falla" "una línea c.bin: FAILED" "$( [ -f verificacion.txt ] && echo 'no está' || echo 'no existe el archivo')"; fi
    check_eq "verificacion.txt no menciona d.bin" 0 "$(grep -c 'd.bin' verificacion.txt 2>/dev/null)"
    check_eq "verificacion.txt tiene a.bin y b.bin OK" 2 "$(grep -cE '^[ab].bin: OK' verificacion.txt 2>/dev/null)"
}

cierre() {
    cat <<'EOF'
  1. ¿Por qué falla  sha256sum -c lista  si calculaste parado en otra carpeta? ¿Qué
     guarda la lista, exactamente?
  2. ¿Qué te dice un "FAILED open or read"? ¿En qué se diferencia de un FAILED?
  3. ¿Para qué sirve --status en un script, y dónde queda la respuesta?
  4. ¿Por qué no se usa MD5 para verificar un instalador descargado? ¿Y de dónde tiene
     que salir la huella con la que comparás?
EOF
}
