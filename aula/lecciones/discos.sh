# Lección del Aula · discos: particiones, sistemas de archivos y montaje (desbloquea "discos")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
# Sin root: se trabaja sobre ARCHIVOS de imagen (un archivo que hace de disco). Particionar,
# formatear, etiquetar y hasta escribir adentro se puede sin montar; montar y fstab se escriben
# y se revisan simulados.
LECCION_ID=discos
LECCION_VERSION=2
LECCION_TITULO="Discos: particiones, sistemas de archivos y montaje (sobre imágenes)"
LECCION_ATOMO=discos
LECCION_MINUTOS=55
LECCION_COMANDOS="lsblk df du findmnt truncate sfdisk mkfs.ext4 blkid tune2fs debugfs mount"
LECCION_REQUIERE="lsblk sfdisk mkfs.ext4 blkid debugfs jq"
LECCION_INSTALAR="sudo apt install util-linux e2fsprogs jq"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: disco, partición, sistema de archivos, punto de montaje"
teoria_1() {
    cat <<'EOF'
Entre un disco y 'ls /home' hay cuatro capas. Cada comando de esta lección trabaja en UNA:

   1. DISPOSITIVO DE BLOQUES   el disco entero, visto como una tira de bytes numerada en
                               SECTORES (de 512 bytes): /dev/sda, /dev/nvme0n1, /dev/vdb
   2. PARTICIONES              el disco cortado en pedazos, anotados en una TABLA al
                               principio: /dev/sda1, /dev/sda2 (/dev/nvme0n1p1 en NVMe).
                               Dos formatos de tabla: GPT (el moderno) y MBR o 'dos'
                               (el viejo: 4 primarias y discos de hasta 2 TB)
   3. SISTEMA DE ARCHIVOS      la estructura que ordena una partición en archivos y
                               carpetas: ext4 (lo común en Linux), xfs (Red Hat), vfat
                               (USB, EFI), y swap (no es de archivos: memoria de intercambio)
   4. PUNTO DE MONTAJE         una CARPETA donde 'aparece' ese sistema de archivos:
                               /dev/sda2 montado en /home → ls /home lee de sda2

   En Linux hay UN solo árbol que empieza en /. Los demás discos se 'cuelgan' de carpetas
   de ese árbol: no hay C: ni D:.

Cada sistema de archivos tiene un UUID (un identificador único que se genera al formatear) y,
si querés, una ETIQUETA. Los nombres /dev/sdb pueden cambiar de un arranque a otro (si
agregás un disco, el orden cambia); el UUID no. Por eso /etc/fstab usa UUID.

Un ARCHIVO también puede hacer de disco: una 'imagen'. Particionarla, formatearla y leerla
por dentro no pide root, porque es tu archivo. Montarla sí (con un dispositivo loop). Así
practicás todo sin riesgo de romper un disco de verdad.

Demo 1: lsblk, el árbol de dispositivos de esta máquina.
EOF
}

TEORIA_TIT[2]="Mirar: lsblk, findmnt, df y du"
teoria_2() {
    cat <<'EOF'
   lsblk                     discos y particiones en árbol: tamaño, tipo y dónde están montados
   lsblk -f                  + sistema de archivos, etiqueta y UUID de cada uno
   lsblk -dn -o NAME,TYPE    solo los dispositivos (sin particiones), columnas a elección
   findmnt                   lo montado, en árbol         findmnt /home   ¿qué hay montado ahí?
   findmnt -n -o FSTYPE /    el tipo de sistema de archivos de /
   mount                     lo montado, en lista (el viejo; findmnt es más claro)
   blkid                     UUID, LABEL y TYPE (de los discos, con root; de tus imágenes, no)

ESPACIO: dos preguntas distintas con dos comandos distintos.

   df -h                     ¿cuánto lugar queda en cada sistema de archivos? (disk free)
   df -h /home               el del sistema de archivos donde está /home
   df -i                     lo mismo, en INODOS (un disco se puede 'llenar' de archivos
                             chicos aunque queden bytes: se acaban los inodos)

   du -sh carpeta            ¿cuánto ocupa esta carpeta? (disk usage: suma lo de adentro)
   du -sh carpeta/*          cuánto ocupa cada cosa adentro
   du -s carpeta/* | sort -n      ordenadas de menor a mayor (en KB, sin -h, para que sort
                                  compare números)
   du -sh --apparent-size    el tamaño 'que dice ls' en vez de los bloques que ocupa

   df mira la partición desde afuera; du suma archivos. Si df dice 'lleno' y du no
   encuentra quién: un archivo borrado que un proceso todavía tiene abierto (lsof +L1).

Demos 2 y 3: findmnt y df, y du para encontrar lo que más pesa.
EOF
}

TEORIA_TIT[3]="Particionar: una imagen y sfdisk"
teoria_3() {
    cat <<'EOF'
Un archivo de imagen, de un tamaño exacto:

   truncate -s 64M disco.img      lo crea 'vacío' (disperso: no ocupa lugar hasta que se usa)
   fallocate -l 64M disco.img     lo reserva de verdad
   dd if=/dev/zero of=disco.img bs=1M count=64      la forma clásica (escribe ceros)

   M es MiB (1024 × 1024 bytes). 64M = 67108864 bytes = 131072 sectores de 512.

sfdisk escribe la tabla de particiones a partir de un GUION (ideal para scripts y examen):

   printf 'label: gpt\n,20M\n,\n' | sfdisk disco.img
      label: gpt   el tipo de tabla (o dos, para MBR)
      ,20M         una partición: empieza donde toque, mide 20 MiB
      ,            otra: empieza donde toque, hasta el final

   sfdisk -l disco.img           ver la tabla (inicio, fin, sectores, tamaño, tipo)
   sfdisk -d disco.img           la tabla como guion (sirve de respaldo: sfdisk x < respaldo)
   sfdisk -J disco.img           en JSON (con jq, para scripts)

   Por qué la primera partición empieza en el sector 2048: la ALINEACIÓN. 2048 × 512 = 1 MiB.
   Los discos modernos trabajan en bloques grandes; empezar en un múltiplo de 1 MiB evita que
   cada escritura toque dos bloques físicos. Las herramientas lo hacen solas.

   (fdisk hace lo mismo con un menú interactivo: n nueva, p ver, w guardar. Para discos de
   verdad: sudo fdisk /dev/sdb. gdisk y parted son alternativas.)

Demo 4: una imagen, una tabla GPT y cómo verla.
EOF
}

TEORIA_TIT[4]="Formatear, etiquetar y mirar adentro sin montar"
teoria_4() {
    cat <<'EOF'
Formatear es CREAR un sistema de archivos (borra lo que hubiera: no hay 'deshacer'):

   mkfs.ext4 -L DATOS fs.img       ext4, con etiqueta DATOS (-F: en un archivo, sin preguntar)
   mkfs.xfs · mkfs.vfat            otros (si están instalados: xfsprogs, dosfstools)
   mkswap swap.img                 un área de intercambio (después: swapon, con root)

   En un disco de verdad sería sobre la PARTICIÓN: sudo mkfs.ext4 /dev/sdb1 (¡no /dev/sdb!).

Mirar y ajustar (en tus imágenes, sin root):

   blkid fs.img                    TYPE, LABEL y UUID
   blkid -o value -s UUID fs.img   solo el UUID (para scripts y fstab)
   dumpe2fs -h fs.img              la ficha de un ext4: inodos, tamaño de bloque, UUID, cuándo
                                   se montó por última vez, cada cuánto pide revisión
   tune2fs -L RESPALDO fs.img      cambiar la etiqueta   (e2label fs.img NOMBRE: lo mismo)
   tune2fs -c 30 fs.img            revisar (fsck) cada 30 montajes
   e2fsck -f fs.img                revisar y reparar (¡nunca sobre algo montado!)

debugfs: entrar a un ext4 SIN montarlo (para inspeccionar y rescatar):

   debugfs -R 'ls -l' fs.img                 listar la raíz de adentro
   debugfs -R 'cat nota.txt' fs.img          leer un archivo de adentro
   debugfs -w -R 'write local.txt nota.txt' fs.img    copiar un archivo ADENTRO (-w: escribir)

   Un ext4 recién formateado ya trae lost+found/: ahí deja fsck los pedazos que recupera.

Demo 5: formatear una imagen, su ficha y su contenido con debugfs.
EOF
}

TEORIA_TIT[5]="Montar y fstab (con root); y LVM en una página"
teoria_5() {
    cat <<'EOF'
Montar pide root:

   sudo mkdir -p /mnt/datos
   sudo mount /dev/sdb1 /mnt/datos          una partición
   sudo mount -o loop fs.img /mnt/datos     una imagen (loop: un dispositivo que lee el
                                            archivo; mount lo arma solo si le das uno)
   sudo mount -o ro,noexec /dev/sdb1 /mnt   con opciones: solo lectura, sin ejecutar
   sudo umount /mnt/datos                   desmontar ('target is busy': alguien está
                                            adentro; fuser -m /mnt/datos te dice quién)

Para que se monte en CADA arranque: una línea en /etc/fstab, con seis campos:

   UUID=9cd6…-fcc7ec8df63b  /srv/datos  ext4  defaults  0  2
   └ qué (por UUID)         └ dónde     └ tipo └ opciones │  └ orden de fsck al arrancar
                                                         └ dump (casi siempre 0)
      (1 para /, 2 para el resto, 0 = nunca)

   sudo mount -a          montar todo lo de fstab que falte: PROBALO antes de reiniciar.
                          Un error en fstab puede dejar la máquina sin arrancar (opción
                          nofail: si falta ese disco, arrancar igual)
   swap en fstab:  UUID=…  none  swap  sw  0  0      y   sudo swapon -a

LVM (el examen lo pide): una capa entre las particiones y los sistemas de archivos, para
juntar discos y agrandar volúmenes sin reparticionar.

   PV (volumen físico)   una partición o disco entregado a LVM
                            sudo pvcreate /dev/sdb1
   VG (grupo)            varios PV juntos: un 'disco grande'
                            sudo vgcreate datos /dev/sdb1
   LV (volumen lógico)   un pedazo del VG, que aparece como /dev/datos/web y se formatea
                            sudo lvcreate -n web -L 5G datos && sudo mkfs.ext4 /dev/datos/web
   agrandar en caliente     sudo lvextend -r -L +2G /dev/datos/web   (-r: también el ext4)
   mirar                    pvs · vgs · lvs   (y pvdisplay, vgdisplay, lvdisplay)

Demo 6: lo que diría el simulador con un mount.
EOF
}

TEORIA_TIT[6]="Errores típicos, machete y dónde leerlo"
teoria_6() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ mkfs.ext4 /dev/sdb   (el disco entero en vez de /dev/sdb1)
    Pisó la tabla de particiones.   → formateá la PARTICIÓN

  ✘ el disco era /dev/sdb y después del reinicio es /dev/sdc
    Los nombres dependen del orden de detección.   → UUID en fstab

  ✘ una línea mal en fstab y la máquina no arranca
    → sudo mount -a antes de reiniciar; nofail en discos que pueden faltar

  ✘ umount: target is busy
    Hay un proceso (o tu shell) adentro.   → cd /; fuser -m PUNTO

  ✘ df dice 100% y du no suma tanto
    Un archivo borrado sigue abierto.   → lsof +L1, y reiniciar ese proceso

  ✘ 'No space left on device' con espacio libre en df -h
    Se acabaron los inodos.   → df -i

  ✘ du -sh * | sort -n   ordena mal (2G antes que 900M)
    sort -n no entiende las unidades.   → sort -h, o du sin -h

Machete:

  lsblk · lsblk -f · findmnt [PUNTO] · findmnt -n -o FSTYPE / · blkid
  df -h · df -i · du -sh X · du -s X/* | sort -n · du -sh X/* | sort -h
  truncate -s 64M x.img · fallocate -l 64M x.img
  printf 'label: gpt\n,20M\n,\n' | sfdisk x.img · sfdisk -l / -d / -J x.img
  mkfs.ext4 -L ETIQ x · mkswap x · blkid -o value -s UUID x · dumpe2fs -h x
  tune2fs -L ETIQ x · e2label x · e2fsck -f x · debugfs [-w] -R 'ls|cat|write' x
  sudo mount [-o loop,ro] X PUNTO · sudo umount PUNTO · sudo mount -a · swapon
  /etc/fstab: QUÉ DÓNDE TIPO OPCIONES 0 PASO
  pvcreate · vgcreate · lvcreate -n -L · lvextend -r · pvs vgs lvs

Dónde leerlo:

  man lsblk · man findmnt · man df · man du (→ /-s, --summarize)
  man sfdisk  →  /INPUT FORMATS   (el guion: label, ,20M…)
  man mkfs.ext4 → /-L · man tune2fs → /-L · man debugfs → /write · man blkid
  man mount  →  /-o, --options · man 5 fstab · man lvm (y man lvcreate, lvextend)

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    local c t
    for c in "docs:120" "fotos:350" "videos:900" "musica:500"; do
        mkdir -p "datos/${c%%:*}"
        for t in 1 2 3; do head -c $(( ${c#*:} * 1024 / 3 )) /dev/zero > "datos/${c%%:*}/archivo$t"; done
    done
    printf 'nota guardada adentro de una imagen\n' > nota.txt
}

_dk() { sfdisk -J "$1" 2>/dev/null; }

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="lsblk: el árbol de dispositivos de esta máquina"
DEMO_CMD[1]='lsblk
lsblk -dn -o NAME,SIZE,TYPE'
DEMO_TXT[1]="Cada disco (TYPE disk) con sus particiones (part) colgando, su tamaño y dónde está
montado (MOUNTPOINTS). Los loop son imágenes montadas (en Ubuntu, los snaps). Con -d solo
los dispositivos, sin las particiones; con -o elegís las columnas."

DEMO_TIT[2]="findmnt y df: qué está montado, y cuánto lugar queda"
DEMO_CMD[2]='findmnt -n -o TARGET,SOURCE,FSTYPE /
df -h / /tmp
df -i / | tail -1'
DEMO_TXT[2]="findmnt dice qué sistema de archivos está montado en / y de qué tipo. df -h muestra el
espacio de cada uno (Size, Used, Avail, Use%). df -i, los inodos: otra forma de llenarse."

DEMO_TIT[3]="por dentro: du para encontrar lo que más pesa"
DEMO_CMD[3]='du -sh datos
du -sh datos/*
du -s datos/* | sort -n | tail -1'
DEMO_TXT[3]="du -s suma todo lo de adentro (-h en K, M, G). Con datos/* sale una línea por carpeta.
Para ordenar: sin -h (en KB) y sort -n; la última línea es la más pesada. (Con -h hace falta
sort -h, que entiende las unidades.)"

DEMO_TIT[4]="una imagen, una tabla GPT, y cómo verla"
DEMO_UNO[4]=1
DEMO_CMD[4]='truncate -s 32M demo.img
ls -l demo.img; du -h demo.img
printf "label: gpt\n,10M\n,\n" | sfdisk -q demo.img
sfdisk -l demo.img | tail -4
sfdisk -d demo.img | tail -2'
DEMO_TXT[4]="truncate creó un archivo de 32 MiB que casi no ocupa (ls dice 32M, du casi nada: es
disperso). sfdisk le escribió una tabla GPT con dos particiones: la primera empieza en el
sector 2048 (1 MiB, por alineación) y mide 10 MiB; la segunda, hasta el final. -d da la
tabla como guion: sirve de respaldo."

DEMO_TIT[5]="formatear una imagen, su ficha, y su contenido con debugfs"
DEMO_UNO[5]=1
DEMO_CMD[5]='truncate -s 16M demo-fs.img
mkfs.ext4 -q -F -L PRUEBA demo-fs.img
blkid demo-fs.img
dumpe2fs -h demo-fs.img 2>/dev/null | grep -E "^(Filesystem volume name|Inode count|Block size)"
debugfs -R "ls -l" demo-fs.img 2>/dev/null'
DEMO_TXT[5]="mkfs.ext4 creó un sistema de archivos adentro del archivo. blkid lo reconoce: TYPE ext4,
LABEL PRUEBA y un UUID nuevo. dumpe2fs muestra la ficha (cuántos inodos, tamaño de bloque).
debugfs listó la raíz SIN montar: ., .. y lost+found."

DEMO_TIT[6]="lo que diría el simulador con un mount"
DEMO_UNO[6]=1
DEMO_CMD[6]='printf "sudo mkdir -p /mnt/prueba\nsudo mount -o loop demo-fs.img /mnt/prueba\n" > montar-demo.sh
cat montar-demo.sh
mount() { echo "  mount recibió: $*"; }; mkdir() { echo "  mkdir recibió: $*"; }; sudo() { "$@"; }; source montar-demo.sh'
DEMO_TXT[6]="Con mount, mkdir y sudo reemplazados por grabadoras, no se montó nada: solo se anotaron
los argumentos. Así revisa el Aula el último paso. Con root de verdad, eso dejaría el
contenido de la imagen visible en /mnt/prueba."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=respuesta
PASO_TXT[1]="¿Cuántos DISCOS (dispositivos de tipo disk, sin contar particiones ni loop) ve esta
máquina?"
PASO_RESP[1]='@n=0; while read -r t; do [ "$t" = disk ] && n=$((n+1)); done < <(lsblk -dn -o TYPE); echo $n'
PASO_AYUDA[1]="lsblk los muestra; hay una columna TYPE."
PASO_AYUDA2[1]="lsblk -d muestra solo los dispositivos (sin las particiones). Con -o NAME,TYPE elegís
columnas; contá los que dicen disk (los loop son imágenes, no discos)."
PASO_SOL[1]="lsblk -dn -o TYPE | grep -cx disk"
PASO_OK[1]="Esos son los discos que ve el kernel (en una VM, los discos virtuales; en WSL, los que
arma Windows).
Las particiones de cada uno se ven con lsblk sin -d, colgando de su disco.
Los loop no son discos: son imágenes montadas (los snaps de Ubuntu, por ejemplo)."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="¿Qué tipo de sistema de archivos tiene / (la raíz)?"
PASO_RESP[2]='@findmnt -n -o FSTYPE /'
PASO_AYUDA[2]="findmnt dice qué está montado en un lugar."
PASO_AYUDA2[2]="findmnt / muestra qué está montado en la raíz: de qué dispositivo (SOURCE), de qué tipo
(FSTYPE) y con qué opciones. Con -n -o FSTYPE, solo el tipo."
PASO_SOL[2]='findmnt -n -o FSTYPE /'
PASO_OK[2]="ext4 es lo más común en Ubuntu (Red Hat usa xfs).
lsblk -f también lo muestra, junto con la etiqueta y el UUID de cada partición.
El tipo decide qué herramientas sirven: tune2fs y dumpe2fs son de la familia ext."

PASO_TIPO[3]=uso
PASO_TXT[3]="Mirá cuánto lugar queda en cada sistema de archivos montado, en unidades legibles."
PASO_USO[3]='(^|[ ;|&(])df( |$)'
PASO_AYUDA[3]="disk free."
PASO_AYUDA2[3]="df muestra, para cada sistema de archivos montado, el tamaño, lo usado y lo libre. Con -h
en K, M y G. Para uno solo: df -h /home."
PASO_SOL[3]='df -h'
PASO_OK[3]="Size, Used, Avail y Use% de cada uno. Cuando Use% pasa de 90%, empiezan los problemas
(logs que no se escriben, bases de datos que paran).
df mira desde AFUERA; para saber QUIÉN ocupa, du (el próximo paso)."

PASO_TXT[4]="Guardá en pesada.txt el nombre de la carpeta de datos/ que más ocupa."
PASO_AYUDA[4]="du suma lo que ocupa cada carpeta; después, ordenar."
PASO_AYUDA2[4]="du -s datos/* da una línea por carpeta (KB y nombre). sort -n ordena por el número; la
última es la más grande. Te queda 'NÚMERO datos/X': quedate con el nombre."
PASO_SOL[4]="du -s datos/* | sort -n | tail -1 | awk '{print \$2}' | xargs basename > pesada.txt"
PASO_OK[4]="videos: la que más ocupa.
Es la búsqueda de siempre cuando un disco se llena: du -sh /var/* | sort -h, y bajar por la
más grande. Con -h, ordená con sort -h (sort -n no entiende 'M' y 'G')."
verificar_4() { local r; r=$(head -n1 pesada.txt 2>/dev/null | tr -d '\r '); r=${r%/}; check_eq "pesada.txt tiene la carpeta más pesada" videos "${r##*/}"; }

PASO_TXT[5]="Creá el archivo de imagen disco.img de exactamente 64 MiB."
PASO_AYUDA[5]="Hay un comando que crea (o corta) un archivo de un tamaño exacto."
PASO_AYUDA2[5]="truncate -s TAMAÑO archivo lo deja de ese tamaño (64M = 64 MiB). También fallocate -l 64M,
o dd con bs=1M count=64."
PASO_SOL[5]='truncate -s 64M disco.img'
PASO_OK[5]="disco.img mide 67108864 bytes (64 × 1024 × 1024): un disco de juguete.
Con truncate es disperso: ls -l dice 64M pero du casi nada, hasta que se escriba.
Para el sistema, ahora es solo un archivo; las herramientas de discos lo aceptan igual."
verificar_5() { check_eq "disco.img mide 64 MiB" 67108864 "$(stat -c %s disco.img 2>/dev/null)"; }

PASO_TXT[6]="Escribile a disco.img una tabla de particiones GPT con dos particiones: la primera de 20
MiB y la segunda con todo el resto."
PASO_AYUDA[6]="sfdisk lee un guion: el tipo de tabla y una línea por partición."
PASO_AYUDA2[6]="El guion de sfdisk: 'label: gpt' y después una línea por partición con inicio,tamaño
(vacío = 'donde toque' y 'hasta el final'):
printf 'label: gpt\\n,20M\\n,\\n' | sfdisk disco.img"
PASO_SOL[6]="printf 'label: gpt\n,20M\n,\n' | sfdisk -q disco.img"
PASO_OK[6]="disco.img tiene una tabla GPT con dos particiones. sfdisk -l disco.img las muestra.
En un disco de verdad aparecerían /dev/sdb1 y /dev/sdb2.
sfdisk -d disco.img > tabla.txt es el respaldo de la tabla: sfdisk disco.img < tabla.txt la
vuelve a escribir igual."
verificar_6() {
    local j; j=$(_dk disco.img)
    check_eq "la tabla es GPT" gpt "$(jq -r '.partitiontable.label // empty' <<< "$j" 2>/dev/null)"
    check_eq "tiene dos particiones" 2 "$(jq -r '.partitiontable.partitions | length' <<< "$j" 2>/dev/null)"
    check_eq "la primera mide 20 MiB" 40960 "$(jq -r '.partitiontable.partitions[0].size // empty' <<< "$j" 2>/dev/null)"
}

PASO_TIPO[7]=respuesta
PASO_TXT[7]="¿En qué sector empieza la partición 1?"
PASO_RESP[7]='2048'
PASO_AYUDA[7]="sfdisk -l muestra Start de cada una."
PASO_AYUDA2[7]="sfdisk -l disco.img lista las particiones con su sector de inicio (Start), de fin y
cuántos sectores mide. No empieza en 0 ni en 1: hay una razón."
PASO_SOL[7]='echo 2048'
PASO_OK[7]="2048: 2048 × 512 bytes = 1 MiB. Antes hay lugar para la tabla GPT, y además es la
ALINEACIÓN: empezar en un múltiplo de 1 MiB evita que cada escritura toque dos bloques
físicos del disco. sfdisk y fdisk lo hacen solos."

PASO_TXT[8]="Creá fs.img de 32 MiB y formatealo como ext4 con la etiqueta DATOS."
PASO_AYUDA[8]="Primero el archivo (como el paso 5), después mkfs del tipo pedido, con la opción de
etiqueta."
PASO_AYUDA2[8]="mkfs.ext4 -L ETIQUETA ARCHIVO crea el sistema de archivos. Sobre un archivo pregunta si
estás seguro: -F no pregunta, -q no muestra el detalle.
truncate -s 32M fs.img && mkfs.ext4 -q -F -L DATOS fs.img"
PASO_SOL[8]='truncate -s 32M fs.img && mkfs.ext4 -q -F -L DATOS fs.img'
PASO_OK[8]="fs.img es ahora un ext4: blkid fs.img lo muestra con TYPE, LABEL y un UUID nuevo.
En un disco de verdad sería sudo mkfs.ext4 -L DATOS /dev/sdb1 (la PARTICIÓN).
Formatear borra lo que hubiera: no hay deshacer."
verificar_8() {
    check_eq "fs.img es ext4" ext4 "$(blkid -o value -s TYPE fs.img 2>/dev/null)"
    check_eq "con la etiqueta DATOS" DATOS "$(blkid -o value -s LABEL fs.img 2>/dev/null)"
}

PASO_TIPO[9]=respuesta
PASO_TXT[9]="¿Cuántos inodos tiene fs.img? (o sea, cuántos archivos puede llegar a tener)"
PASO_RESP[9]='@mapfile -t a < <(dumpe2fs -h fs.img 2>/dev/null); for l in "${a[@]}"; do [[ $l == "Inode count:"* ]] && echo ${l##* }; done'
PASO_AYUDA[9]="La ficha de un ext4 tiene una línea para eso."
PASO_AYUDA2[9]="dumpe2fs -h fs.img muestra el superbloque (la ficha): Inode count, Block count, Block
size, UUID… Buscá la línea Inode count."
PASO_SOL[9]="dumpe2fs -h fs.img 2>/dev/null | awk '/^Inode count:/ {print \$3}'"
PASO_OK[9]="Ese es el máximo de archivos y carpetas que entra, aunque sobren bytes. Se fija al
formatear (mkfs.ext4 -N o -i para cambiarlo).
Un disco lleno de archivos chiquitos puede quedarse sin inodos: df -i lo muestra."

PASO_TXT[10]="Cambiale la etiqueta a fs.img: que ahora se llame RESPALDO (sin formatear de nuevo)."
PASO_AYUDA[10]="tune2fs ajusta un ext4 ya creado."
PASO_AYUDA2[10]="tune2fs -L NUEVA fs.img cambia la etiqueta sin tocar los datos. e2label fs.img NUEVA hace
lo mismo."
PASO_SOL[10]='tune2fs -L RESPALDO fs.img >/dev/null 2>&1'
PASO_OK[10]="La etiqueta ahora es RESPALDO, y el UUID es el mismo de antes: tune2fs no formatea.
Con etiqueta, en fstab se puede poner LABEL=RESPALDO en vez del UUID (más legible, pero
tiene que ser única)."
verificar_10() { check_eq "la etiqueta de fs.img es RESPALDO" RESPALDO "$(blkid -o value -s LABEL fs.img 2>/dev/null)"; }

PASO_TXT[11]="Copiá nota.txt ADENTRO de fs.img (a su raíz, con el mismo nombre) sin montarlo."
PASO_AYUDA[11]="debugfs entra a un ext4 sin montarlo; para escribir hay que abrirlo con -w."
PASO_AYUDA2[11]="debugfs -w -R 'write ORIGEN DESTINO' fs.img copia un archivo tuyo adentro de la imagen.
Para comprobarlo: debugfs -R 'cat nota.txt' fs.img"
PASO_SOL[11]="debugfs -w -R 'write nota.txt nota.txt' fs.img >/dev/null 2>&1"
PASO_OK[11]="nota.txt está adentro de fs.img: debugfs -R 'ls -l' fs.img la muestra, y montada se vería
en la raíz.
debugfs sirve para rescatar archivos de un ext4 que no monta (cat, dump) y para
inspeccionarlo. Escribir con -w en algo montado lo corrompe: solo con imágenes sueltas."
verificar_11() { check_eq "fs.img tiene nota.txt adentro" "nota guardada adentro de una imagen" "$(debugfs -R 'cat nota.txt' fs.img 2>/dev/null)"; }

PASO_TXT[12]="Escribí en fstab.txt la línea de /etc/fstab que montaría fs.img (por su UUID) en
/srv/datos, como ext4, con las opciones por defecto, sin dump y revisado después de /."
PASO_AYUDA[12]="Seis campos: QUÉ (UUID=…), DÓNDE, TIPO, OPCIONES, DUMP y PASO."
PASO_AYUDA2[12]="El UUID: blkid -o value -s UUID fs.img. Opciones por defecto: defaults. Dump: 0. El paso
de fsck: 1 es para /, 2 para el resto. Algo así:
echo \"UUID=\$(blkid -o value -s UUID fs.img) /srv/datos ext4 defaults 0 2\" > fstab.txt"
PASO_SOL[12]='echo "UUID=$(blkid -o value -s UUID fs.img) /srv/datos ext4 defaults 0 2" > fstab.txt'
PASO_OK[12]="Esa línea en /etc/fstab montaría la imagen (si fuera un disco) en cada arranque.
Con UUID no importa si mañana el disco aparece como sdb o sdc.
Antes de reiniciar: sudo mount -a. Si da error, se arregla ahora, no con la máquina sin
arrancar. Para discos que pueden faltar, agregá nofail."
verificar_12() {
    [ -f fstab.txt ] || { fail "existe fstab.txt" "la línea" "no existe"; return; }
    local -a c; read -r -a c < <(grep -v '^[[:space:]]*#' fstab.txt | grep . | head -n1)
    check_eq "QUÉ: el UUID de fs.img" "UUID=$(blkid -o value -s UUID fs.img 2>/dev/null)" "${c[0]-}"
    check_eq "DÓNDE: /srv/datos" /srv/datos "${c[1]-}"
    check_eq "TIPO: ext4" ext4 "${c[2]-}"
    check_eq "OPCIONES: por defecto" defaults "${c[3]-}"
    check_eq "dump y paso: 0 2" "0 2" "${c[4]-} ${c[5]-}"
}

PASO_TXT[13]="Para el día que tengas root: escribí en montar.sh (con sudo) los comandos para crear
/mnt/datos y montar ahí fs.img. (Se revisa simulado.)"
PASO_AYUDA[13]="mkdir para el punto de montaje, y mount con la imagen y la carpeta."
PASO_AYUDA2[13]="El punto de montaje es una carpeta común: mkdir -p. Una imagen se monta con un
dispositivo loop: mount -o loop IMAGEN PUNTO (mount lo arma solo si le das un archivo).
sudo mkdir -p /mnt/datos  /  sudo mount -o loop fs.img /mnt/datos"
PASO_SOL[13]="printf 'sudo mkdir -p /mnt/datos\nsudo mount -o loop fs.img /mnt/datos\n' > montar.sh"
PASO_OK[13]="Con root, el contenido de fs.img (lost+found y tu nota) aparecería en /mnt/datos.
findmnt /mnt/datos lo mostraría montado desde /dev/loopN.
Para desmontar: sudo umount /mnt/datos (y si dice busy: cd / primero)."
verificar_13() {
    [ -f montar.sh ] || { fail "existe montar.sh" "el script" "no existe"; return; }
    local c r ok=0 mk=0
    while IFS=$'\t' read -r c r; do
        case $c in
            mkdir) [[ $'\t'"$r"$'\t' == *$'\t'/mnt/datos$'\t'* ]] && mk=1 ;;
            mount) leer_opciones "$r" "otTLU" "options types label uuid"
                   [ "${POS[0]-}" = fs.img ] || [ "${POS[0]-}" = ./fs.img ] || [[ ${POS[0]-} == */fs.img ]] && [ "${POS[1]-}" = /mnt/datos ] && ok=1 ;;
        esac
    done < <(simular montar.sh mount mkdir)
    [ $mk = 1 ] && pass "crea /mnt/datos" || fail "crea /mnt/datos" "mkdir -p /mnt/datos" "no está"
    [ $ok = 1 ] && pass "monta fs.img en /mnt/datos" || fail "monta fs.img en /mnt/datos" "mount [-o loop] fs.img /mnt/datos" "no está"
}

cierre() {
    cat <<'EOF'
  1. ¿Cuáles son las cuatro capas entre un disco y 'ls /home'? ¿Qué comando trabaja en cada una?
  2. ¿Qué diferencia hay entre df y du? ¿Cuándo uno dice lleno y el otro no?
  3. ¿Por qué la primera partición empieza en el sector 2048?
  4. ¿Por qué fstab usa UUID y no /dev/sdb1? ¿Qué es cada uno de los seis campos?
  5. ¿Qué es un PV, un VG y un LV en LVM?
EOF
}
