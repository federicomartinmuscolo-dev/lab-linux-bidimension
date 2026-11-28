# Lección del Aula · LXD: un Ubuntu adentro de tu Ubuntu (desbloquea "lxd")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
# Al terminarla queda armado el contenedor lab, con su snapshot "limpio": ahí se hacen las
# lecciones y los desafíos con root (Acto V). En las pruebas, el contenedor es otro ($LAB).
LECCION_ID=lxd
LECCION_VERSION=2
LECCION_TITULO="LXD: un Ubuntu adentro de tu Ubuntu (el laboratorio de root)"
LECCION_ATOMO=lxd
LECCION_MINUTOS=45
LECCION_COMANDOS="lxc"
LECCION_REQUIERE="lxc"
LECCION_INSTALAR="sudo snap install lxd && sudo usermod -aG lxd \$USER (salir y volver a entrar) && lxd init --auto --storage-backend=btrfs"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: contenedor, máquina virtual y contenedor de aplicación"
teoria_1() {
    cat <<'EOF'
Para practicar como root sin miedo a romper tu VM, hace falta OTRO Linux donde romper.
Hay tres maneras de tener 'otro Linux', y conviene no confundirlas:

   MÁQUINA VIRTUAL (tu VM feeder en VMware)
      una computadora entera simulada: su propio kernel, su BIOS, sus discos virtuales.
      Aislamiento total, pero pesada: GBs de disco, arranca en un minuto.

   CONTENEDOR DE SISTEMA (LXD)
      un Ubuntu completo —usuarios, systemd, sudo, apt, ssh— pero que USA EL KERNEL de la
      máquina donde corre. No simula hardware: el kernel le arma una 'burbuja' aparte.
      Liviano: arranca en un segundo y ocupa unos cientos de MB.

   CONTENEDOR DE APLICACIÓN (Docker, podman)
      UN programa (nginx, una base de datos) con lo justo para correr. No tiene usuarios
      ni systemd adentro: es para distribuir y correr servicios, no para 'vivir' adentro.

   ┌──────────── tu VM feeder (Ubuntu, kernel 6.x) ─────────────┐
   │  tus procesos        ┌── contenedor lab ──┐   ┌─ nginx ─┐   │
   │  bash, aula, rogue   │ su /, sus usuarios │   │ (podman)│   │
   │                      │ su systemd, su red │   └─────────┘   │
   │                      └────────────────────┘                 │
   └──────────────── UN solo kernel para todos ──────────────────┘

¿Cómo arma el kernel esa burbuja? Con dos herramientas que también usa Docker:

   · NAMESPACES (espacios de nombres): el contenedor ve SUS procesos (su propio PID 1), SU
     red, SUS usuarios, SU árbol de archivos. Para él, lo de afuera no existe.
   · CGROUPS: límites de CPU, memoria y disco para todo lo que corre adentro.

   Y un truco de usuarios: el root de adentro (UID 0) es, para el kernel, un usuario sin
   privilegios de afuera (UID 1000000 o similar). Si se escapara, no sería root en tu VM.

Por eso LXD es ideal para el Acto V: adentro sos root de verdad (useradd, visudo, apt,
mount de imágenes), y si rompés algo, volvés atrás en un segundo con un snapshot.

Demo 1: LXD en tu VM: la versión, el almacenamiento y la red de los contenedores.
EOF
}

TEORIA_TIT[2]="Instalar e inicializar, y el grupo lxd (cuidado)"
teoria_2() {
    cat <<'EOF'
En Ubuntu, LXD viene como snap (lección de paquetes: snap es aparte de apt):

   sudo snap install lxd                 instalarlo (en tu VM ya está)
   sudo usermod -aG lxd $USER            entrar al grupo lxd (y volver a entrar a la sesión)
   lxd init --auto --storage-backend=btrfs     inicializar (en tu VM ya está hecho)
   lxd init                              lo mismo, preguntando cada cosa

lxd init crea dos cosas que después usan todos los contenedores:

   un ALMACENAMIENTO (storage pool)   dónde se guardan sus discos   →  lxc storage list
      ⚠ el tipo importa. Con 'dir' (el que elige --auto si no le decís nada), cada
      contenedor y cada SNAPSHOT es una copia completa (~1 GB). Con btrfs (o zfs), copian
      solo lo que cambia (copy-on-write): una foto cuesta casi nada y se hace en un
      instante. En tu VM se usa un btrfs de 6 GB, guardado en un archivo (lab.img).
   una RED (lxdbr0)                   un puente interno, con DHCP y salida a internet por
                                      tu VM (NAT): los contenedores tienen IPs 10.x.x.x
                                                                    →  lxc network list

   (Y un PERFIL 'default' que dice qué disco y qué red recibe cada contenedor nuevo:
   lxc profile show default.)

LXD es un servicio (lxd, el demonio) y lxc es el CLIENTE con el que le hablás: todos los
comandos empiezan con lxc. (Hay otro proyecto llamado LXC, el 'abuelo' de LXD; no
confundir con el comando lxc.)

⚠ Lo más importante de esta parte: estar en el grupo lxd EQUIVALE A SER ROOT en tu VM.
   Cualquiera del grupo puede crear un contenedor que monte el disco de la VM y escribir lo
   que quiera. Por eso el grupo lxd (igual que el grupo docker) se trata como sudo: solo para
   quien ya tendría root. En una auditoría de seguridad es de lo primero que se mira:
   getent group lxd docker sudo

Demo 2: por dentro: el grupo lxd y el socket por el que lxc le habla al servicio.
EOF
}

TEORIA_TIT[3]="Imágenes y contenedores: launch, list, exec, stop, delete"
teoria_3() {
    cat <<'EOF'
Un contenedor nace de una IMAGEN, que se baja de un REMOTO (un servidor de imágenes):

   lxc remote list                     los remotos: ubuntu: (las oficiales de Ubuntu),
                                       images: (otras distros: debian, alpine, rocky…)
   lxc image list ubuntu: 26.04        imágenes disponibles   ·  lxc image list   las bajadas

   lxc launch ubuntu:26.04 lab         bajar la imagen (la primera vez), CREAR y ARRANCAR
   lxc launch images:debian/13 deb     otra distro, el mismo kernel
   lxc list                            los contenedores, su estado y su IP
   lxc info lab                        detalle: estado, PID, memoria, snapshots

Hablar con un contenedor sin 'entrar':

   lxc exec lab -- hostname            un comando adentro, como root (el -- separa: lo que
                                       sigue es el comando de adentro, no opciones de lxc)
   lxc exec lab -- bash                una shell de root adentro (exit para salir)
   lxc exec lab -- su - ubuntu         una shell como el usuario ubuntu (que tiene sudo)
   lxc shell lab                       atajo de 'entrar como root'

Copiar archivos entre tu VM y el contenedor:

   lxc file push nota.txt lab/root/    de la VM hacia adentro (lab/RUTA de adentro)
   lxc file pull lab/etc/hostname .    de adentro hacia la VM
   lxc file edit lab/etc/hosts         editar un archivo de adentro con tu editor

Ciclo de vida:

   lxc stop lab · lxc start lab · lxc restart lab
   lxc delete lab        borrarlo (tiene que estar parado; -f lo para y lo borra)

Demo 3: las imágenes que ya bajaste, y qué hay en un remoto.
EOF
}

TEORIA_TIT[4]="Snapshots: la red de seguridad del laboratorio"
teoria_4() {
    cat <<'EOF'
Un SNAPSHOT es una foto del contenedor completo en un momento: archivos, usuarios,
configuración. Volver a él deshace TODO lo que pasó después.

   lxc snapshot lab limpio         sacar la foto (con nombre)
   lxc info lab                    la lista de snapshots, al final
   lxc restore lab limpio          volver a esa foto (lo de después se pierde)
   lxc delete lab/limpio           borrar un snapshot
   lxc copy lab/limpio otro        un contenedor nuevo a partir de un snapshot

El laboratorio del Acto V funciona así:

   1. al terminar esta lección, lab tiene un snapshot 'limpio'
   2. cada lección y cada sala con root empieza con lxc restore lab limpio
   3. adentro hacés lo que pida (useradd, visudo, chown…) y el motor lo revisa desde afuera
   4. si rompés algo, no importa: la próxima vez arranca de 'limpio' otra vez

   Si un día querés empezar de cero:  lxc restore lab limpio  (y listo).

Compará con tu VM: un snapshot de VMware hace lo mismo, pero tarda y pesa GBs. En LXD es
instantáneo, y por eso se puede usar en cada sala.

Demo 4: un snapshot por dentro: cuánto pesa y cómo se ve en lxc info (si ya tenés lab).
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ 'permission denied' en el socket de lxd
    No estás en el grupo lxd (o no volviste a entrar después de agregarte).   → id

  ✘ lxc launch   y 'No storage pool found'
    Falta inicializar.   → lxd init --auto

  ✘ lxc exec lab bash -c 'ls -l'   y lxc se queja de la opción -l
    Faltó el --: lxc creyó que -c y -l eran para él.   → lxc exec lab -- bash -c 'ls -l'

  ✘ el contenedor no tiene IP (lxc list vacío en IPV4)
    Todavía está arrancando (DHCP).   → esperá unos segundos

  ✘ lxc delete lab   y 'The instance is currently running'
    Primero pararlo.   → lxc stop lab, o lxc delete -f lab

  ✘ hiciste lxc restore y desapareció lo que habías hecho
    Es exactamente lo que hace: vuelve a la foto.

  ✘ dar el grupo lxd (o docker) a cualquiera
    Equivale a darle root.

Machete:

  lxd init --auto · lxc storage list · lxc network list · lxc profile show default
  lxc remote list · lxc image list [ubuntu: 26.04] · lxc launch IMAGEN NOMBRE
  lxc list · lxc info NOMBRE · lxc stop/start/restart · lxc delete [-f] NOMBRE
  lxc exec NOMBRE -- COMANDO · lxc exec NOMBRE -- bash · lxc exec NOMBRE -- su - ubuntu
  lxc file push ARCH NOMBRE/RUTA/ · lxc file pull NOMBRE/RUTA . · lxc file edit
  lxc snapshot NOMBRE FOTO · lxc restore NOMBRE FOTO · lxc delete NOMBRE/FOTO

Dónde leerlo:

  lxc no trae página de man: man lxc no existe. La ayuda está en el mismo comando:
     lxc --help · lxc launch --help · lxc help snapshot
  Y en la documentación oficial, documentation.ubuntu.com/lxd (no hay internet en el
  examen: lo que vale es --help).

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    printf 'nota que viene de la VM\n' > nota.txt
}

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="LXD en tu VM: la versión, el almacenamiento y la red"
DEMO_CMD[1]='lxc version
lxc storage list
lxc network list | grep -E "NAME|lxdbr0"'
DEMO_TXT[1]="lxc version muestra el cliente y el servidor (el demonio lxd). El almacenamiento 'default'
y la red lxdbr0 los creó lxd init: todos los contenedores van a usar esos dos. La red tiene
su propia IP (10.x.x.1): es la puerta de enlace de los contenedores."

DEMO_TIT[2]="por dentro: el grupo lxd y el socket del servicio"
DEMO_CMD[2]='id -nG
getent group lxd
ls -l /var/snap/lxd/common/lxd/unix.socket'
DEMO_TXT[2]="lxc le habla al servicio por un socket de Unix, que es de root y del grupo lxd (srw-rw----).
Estar en ese grupo es lo que te deja usar lxc sin sudo, y por eso es como tener root: el
servicio corre como root y hace lo que el grupo le pida."

DEMO_TIT[3]="las imágenes que ya bajaste, y los remotos"
DEMO_CMD[3]='lxc image list -c lfsu
lxc remote list -c nu | head -6'
DEMO_TXT[3]="lxc image list muestra las imágenes en tu caché (la de Ubuntu que se bajó la primera vez):
la próxima vez que lances un contenedor de esa imagen, no baja nada. Los remotos son de dónde
salen: ubuntu: para Ubuntu, images: para el resto de las distribuciones."

DEMO_TIT[4]="los contenedores y sus snapshots"
DEMO_CMD[4]='lxc list -c ns4S
lxc storage info default | grep -E "space used|total space"'
DEMO_TXT[4]="lxc list con columnas a elección: nombre, estado, IPv4 y cuántos snapshots tiene. El
almacenamiento muestra cuánto ocupan todos los contenedores juntos: un Ubuntu entero cabe
en unos cientos de MB porque no trae kernel ni drivers."

# ── pasos ───────────────────────────────────────────────────────────────────
_ip_lab() { local r; r=$(lxc list "$LAB" -c 4 -f csv 2>/dev/null); echo "${r%% *}"; }

PASO_TIPO[1]=uso
PASO_TXT[1]="Mirá qué contenedores hay en tu VM (todavía no debería haber ninguno tuyo)."
PASO_USO[1]='lxc +(list|ls)'
PASO_AYUDA[1]="El cliente de LXD es lxc, y tiene un subcomando para listar."
PASO_AYUDA2[1]="Todos los comandos de LXD empiezan con lxc. Para listar los contenedores (con su
estado y su IP): lxc list"
PASO_SOL[1]='lxc list'
PASO_OK[1]="La tabla tiene nombre, estado (RUNNING, STOPPED), IPs, tipo y cuántos snapshots tiene cada
uno. Si ves lab-qa, es el contenedor que usa el lab para probarse a sí mismo: no lo toques.
Con -c elegís columnas (lxc list -c ns4) y con -f csv sale en un formato para scripts."

PASO_TXT[2]="Creá y arrancá el contenedor lab, con Ubuntu 26.04."
PASO_AYUDA[2]="Hay un subcomando que baja la imagen, crea el contenedor y lo arranca, todo junto."
PASO_AYUDA2[2]="lxc launch REMOTO:IMAGEN NOMBRE. La imagen de Ubuntu 26.04 en el remoto ubuntu: se
llama ubuntu:26.04. La primera vez la baja (unos cientos de MB): esperá. La forma:
lxc launch ubuntu:26.04 lab"
PASO_SOL[2]='lxc launch ubuntu:26.04 $LAB >/dev/null 2>&1; sleep 3'
PASO_OK[2]="lab está RUNNING: un Ubuntu completo, con su systemd como PID 1, corriendo sobre el kernel
de tu VM. Tardó un par de segundos en arrancar (después de bajar la imagen, si fue la primera).
lxc launch = lxc init (crear) + lxc start (arrancar)."
verificar_2() { check_eq "lab existe y está corriendo" RUNNING "$(lxc list "$LAB" -c s -f csv 2>/dev/null)"; }

PASO_TIPO[3]=respuesta
PASO_TXT[3]="¿Qué dirección IPv4 tiene lab?"
PASO_RESP[3]='@_ip_lab'
PASO_AYUDA[3]="lxc list te la muestra (si está vacía, esperá unos segundos: está pidiendo IP)."
PASO_AYUDA2[3]="La columna IPV4 de lxc list dice 'IP (interfaz)'. Es de la red lxdbr0 que armó lxd init,
la misma 10.x.x.x de la demo 1. Respondé solo la IP."
PASO_SOL[3]='for i in $(seq 30); do r=$(lxc list $LAB -c 4 -f csv); [ -n "$r" ] && break; sleep 1; done; echo "${r%% *}"'
PASO_OK[3]="Esa IP la dio el DHCP de lxdbr0. Desde tu VM le llegás (ping, ssh); desde afuera de tu VM,
no: está detrás de la VM, como una red de casa detrás del router (NAT).
Adentro, ip -br a mostraría eth0 con esa misma dirección."

PASO_TXT[4]="Sin entrar al contenedor, creá adentro el archivo /root/hola.txt con el texto
'hola desde afuera'."
PASO_AYUDA[4]="lxc exec corre un comando adentro. Para una redirección, el comando de adentro tiene que
ser una shell."
PASO_AYUDA2[4]="lxc exec lab -- COMANDO lo corre adentro como root. Pero si escribís lxc exec lab -- echo
hola > /root/hola.txt, el > lo procesa TU shell, afuera (lección de redirecciones). Hay que
pasarle todo a una shell de adentro: lxc exec lab -- bash -c 'echo ... > /root/hola.txt'"
PASO_SOL[4]="lxc exec \$LAB -- bash -c 'echo \"hola desde afuera\" > /root/hola.txt'"
PASO_OK[4]="El archivo está ADENTRO del contenedor: en tu VM no hay ningún /root/hola.txt nuevo.
Si hubieras puesto el > sin bash -c, el archivo se habría intentado crear en tu VM (y como
/root de tu VM no es tuyo, habría dado Permission denied). El -- separa lo de lxc de lo
de adentro."
verificar_4() { check_eq "adentro de lab, /root/hola.txt dice lo pedido" "hola desde afuera" "$(en_lab 'cat /root/hola.txt' 2>/dev/null)"; }

PASO_TIPO[5]=respuesta
PASO_TXT[5]="Pensalo, y comprobalo: ¿qué versión de kernel dice uname -r ADENTRO de lab?"
PASO_RESP[5]='@uname -r'
PASO_AYUDA[5]="Corré uname -r adentro (con lxc exec) y también en tu VM. Compará."
PASO_AYUDA2[5]="Un contenedor no trae kernel: usa el de la máquina donde corre. Lo que cambia adentro es
todo lo demás (los programas, los usuarios, la red)."
PASO_SOL[5]='lxc exec $LAB -- uname -r'
PASO_OK[5]="La MISMA que tu VM: el contenedor no tiene kernel propio. Por eso no se puede, por ejemplo,
cargar módulos del kernel desde adentro, ni correr Windows en un contenedor.
Una VM sí tiene su propio kernel: es la diferencia de fondo entre las dos."

PASO_TXT[6]="Copiá nota.txt (está en tu sandbox de la VM) a /root/ adentro de lab."
PASO_AYUDA[6]="lxc file tiene un subcomando para mandar archivos hacia adentro."
PASO_AYUDA2[6]="lxc file push ARCHIVO_DE_LA_VM CONTENEDOR/RUTA_DE_ADENTRO. La ruta de adentro va pegada
al nombre del contenedor: lab/root/ (con la barra final, a esa carpeta)."
PASO_SOL[6]='lxc file push nota.txt $LAB/root/'
PASO_OK[6]="nota.txt está en /root/ adentro de lab: lxc exec lab -- cat /root/nota.txt
El al revés es lxc file pull. Sirve para pasar scripts, configuraciones o logs entre la VM y
el contenedor sin montar nada."
verificar_6() { check_eq "adentro de lab está /root/nota.txt" "nota que viene de la VM" "$(en_lab 'cat /root/nota.txt' 2>/dev/null)"; }

PASO_TXT[7]="Traé a tu sandbox el os-release de ADENTRO de lab (el que dice qué distribución es), con el
nombre os-release-lab. Tiene que quedar un ARCHIVO común, no un enlace."
PASO_AYUDA[7]="El opuesto del paso anterior. Y mirá con ls -l qué trajiste: en Ubuntu, /etc/os-release
es un enlace."
PASO_AYUDA2[7]="lxc file pull CONTENEDOR/RUTA DESTINO. Si traés /etc/os-release, pull copia el ENLACE (que
apunta a /usr/lib/os-release), y en tu VM ese enlace lee el os-release DE LA VM, no el de
adentro. Traé el archivo real: lxc file pull lab/usr/lib/os-release os-release-lab"
PASO_SOL[7]='lxc file pull $LAB/usr/lib/os-release os-release-lab'
PASO_OK[7]="os-release-lab es el archivo de adentro. Si hubieras traído /etc/os-release, te quedaba un
enlace que, en tu VM, apunta al os-release de la VM: como las dos son Ubuntu, ni lo notabas
(con un contenedor Debian, habría dicho Ubuntu). Lección de enlaces, en vivo: un enlace
simbólico es una ruta, y se resuelve en la máquina donde lo leés."
verificar_7() {
    [ -e os-release-lab ] || [ -L os-release-lab ] || { fail "existe os-release-lab" "el archivo traído del contenedor" "no existe"; return; }
    if [ -L os-release-lab ]; then fail "os-release-lab es un archivo común" "un archivo con el contenido de adentro" "un enlace (a $(readlink os-release-lab))"; return; fi
    if grep -q '^NAME=' os-release-lab; then pass "os-release-lab es el os-release del contenedor"
    else fail "os-release-lab es el os-release del contenedor" "líneas NAME=…, VERSION=…" "otra cosa"; fi
}

PASO_TIPO[8]=respuesta
PASO_TXT[8]="Entrá a lab como el usuario ubuntu (no como root) y corré sudo whoami. ¿Qué responde?"
PASO_RESP[8]='root'
PASO_AYUDA[8]="lxc exec entra como root; para ser otro usuario, adentro se usa su."
PASO_AYUDA2[8]="lxc exec lab -- su - ubuntu te da una shell de login como ubuntu (el - carga su entorno).
Adentro, whoami dice ubuntu; con sudo adelante, el comando corre como root. exit para salir."
PASO_SOL[8]="lxc exec \$LAB -- su - ubuntu -c 'sudo whoami'"
PASO_OK[8]="root: el usuario ubuntu tiene sudo (en las imágenes de Ubuntu, sin contraseña, por un
archivo en /etc/sudoers.d/). En el Acto V vas a usar las dos entradas: como root directo
para administrar, y como un usuario con sudo para practicar sudo y visudo de verdad."

PASO_TXT[9]="Sacale a lab un snapshot llamado limpio. (Es el que van a usar las lecciones con root.) Antes,
asegurate de que terminó su primer arranque: lxc exec lab -- cloud-init status --wait"
PASO_AYUDA[9]="lxc tiene un subcomando para sacar la foto, con nombre."
PASO_AYUDA2[9]="lxc snapshot CONTENEDOR NOMBRE. Después, lxc info lab lo muestra al final, en Snapshots.
La forma: lxc snapshot lab limpio. (cloud-init status --wait espera a que cloud-init, el que
arma la máquina en el primer arranque, termine: crea el usuario ubuntu, entre otras cosas.)"
PASO_SOL[9]='lxc exec $LAB -- cloud-init status --wait >/dev/null; lxc snapshot $LAB limpio'
PASO_OK[9]="lab tiene su snapshot limpio: una foto con hola.txt y nota.txt adentro.
Cada lección y cada sala del Acto V empiezan volviendo a esta foto, así que lo que hagas
adentro nunca se acumula. Si alguna vez lo querés rehacer: lxc delete lab/limpio y otra vez.
¿Por qué esperar a cloud-init? Si la foto se saca antes de que cree al usuario ubuntu, lo
crea de nuevo en CADA restauración, con el primer UID libre: los UID cambian solos."
verificar_9() { if [ -z "$(lab_falta)" ]; then pass "lab tiene el snapshot limpio"; else fail "lab tiene el snapshot limpio" "un snapshot llamado limpio" "$(lab_falta)"; fi; }

PASO_TXT[10]="Ahora rompé algo a propósito: borrá /root/hola.txt adentro de lab."
PASO_AYUDA[10]="Un rm adentro, con lxc exec."
PASO_AYUDA2[10]="lxc exec lab -- rm /root/hola.txt (no hace falta bash -c: no hay redirecciones ni
comodines que tenga que procesar la shell de adentro)."
PASO_SOL[10]='lxc exec $LAB -- rm -f /root/hola.txt'
PASO_OK[10]="hola.txt ya no está adentro. En una máquina de verdad, sin respaldo, eso sería para
siempre.
En tu VM no cambió nada: el rm corrió en el árbol de archivos del contenedor.
Ahora vas a ver para qué sacaste la foto."
verificar_10() { if en_lab 'test -e /root/hola.txt' 2>/dev/null; then fail "/root/hola.txt ya no está" "borrado" "sigue ahí"; else pass "/root/hola.txt ya no está"; fi; }

PASO_TXT[11]="Volvé lab a su snapshot limpio, y comprobá que hola.txt volvió."
PASO_AYUDA[11]="El subcomando para volver a una foto."
PASO_AYUDA2[11]="lxc restore CONTENEDOR FOTO. Deshace TODO lo que pasó después de la foto (no solo el
borrado). La forma: lxc restore lab limpio"
PASO_SOL[11]='lxc restore $LAB limpio; sleep 2'
PASO_OK[11]="hola.txt está de vuelta: el contenedor quedó exactamente como en la foto.
Así funciona el laboratorio del Acto V: rompés tranquilo, y la próxima lección empieza de
cero sola. (lxc restore lab limpio también te sirve a vos, cuando quieras.)"
verificar_11() {
    check_eq "hola.txt volvió" "hola desde afuera" "$(en_lab 'cat /root/hola.txt' 2>/dev/null)"
    check_eq "lab sigue corriendo" RUNNING "$(lxc list "$LAB" -c s -f csv 2>/dev/null)"
}

PASO_TIPO[12]=respuesta
PASO_TXT[12]="Para cerrar: ¿estar en el grupo lxd es más o menos como tener qué permiso en la VM?"
PASO_RESP[12]='root|sudo|ser root|el de root|administrador|admin'
PASO_AYUDA[12]="Pensá en qué puede hacer el servicio lxd, y quién le da las órdenes."
PASO_AYUDA2[12]="El demonio lxd corre como root. Cualquiera del grupo lxd le puede pedir, por ejemplo, un
contenedor que monte el disco de la VM: y entonces escribir donde quiera."
PASO_SOL[12]='echo root'
PASO_OK[12]="Root. Por eso el grupo lxd (igual que docker) se da solo a quien ya tendría sudo, y por
eso una auditoría de seguridad lo revisa: getent group lxd docker sudo.
Con esto terminaste: lab y su snapshot limpio están listos para el Acto V."

cierre() {
    cat <<'EOF'
  1. ¿Qué diferencia hay entre una VM, un contenedor LXD y un contenedor de Docker?
  2. ¿Por qué el contenedor tiene la misma versión de kernel que tu VM?
  3. ¿Para qué sirve el -- en lxc exec lab -- bash -c '…'?
  4. ¿Qué hace lxc restore, y por qué el Acto V se apoya en eso?
  5. ¿Por qué estar en el grupo lxd es como tener root?
EOF
}
