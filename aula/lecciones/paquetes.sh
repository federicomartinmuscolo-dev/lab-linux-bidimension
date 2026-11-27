# Lección del Aula · paquetes: dpkg y apt (desbloquea "paquetes")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
# Sin root: se consulta lo instalado y lo disponible, se arma y se abre un .deb de práctica, y
# los comandos que piden root (instalar, purgar, retener) se escriben en scripts simulados.
LECCION_ID=paquetes
LECCION_VERSION=2
LECCION_TITULO="Paquetes: dpkg y apt (qué hay, de dónde viene, cómo se instala)"
LECCION_ATOMO=paquetes
LECCION_MINUTOS=45
LECCION_COMANDOS="dpkg dpkg-query dpkg-deb apt apt-cache apt-mark"
LECCION_REQUIERE="dpkg apt-cache dpkg-deb"
LECCION_INSTALAR="(es una lección para Debian y Ubuntu)"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: un paquete es un archivo con programas y una ficha"
teoria_1() {
    cat <<'EOF'
En Linux casi nunca se instala bajando un programa suelto: se instalan PAQUETES. En Debian y
Ubuntu, un paquete es un archivo .deb que trae tres cosas:

   · los ARCHIVOS a copiar (/usr/bin/gzip, su página de man, su documentación…)
   · la FICHA (control): nombre, versión, arquitectura y de qué otros paquetes DEPENDE
   · SCRIPTS que corren al instalar o desinstalar (crear un usuario, arrancar un servicio)

Hay dos niveles de herramientas:

   dpkg      el de abajo: instala UN .deb que ya tenés, y lleva el registro de qué está
             instalado y qué archivo es de quién (/var/lib/dpkg/). No baja nada ni resuelve
             dependencias: si falta una, se queja y para.

   apt       el de arriba: sabe de dónde bajar paquetes (los REPOSITORIOS), elige versiones,
             resuelve dependencias (si pedís A y A necesita B y C, baja los tres) y al final
             le pasa los .deb a dpkg.

   Los repositorios: /etc/apt/sources.list.d/*.sources (antes, /etc/apt/sources.list).
   apt update baja la LISTA de lo que hay en cada uno (a /var/lib/apt/lists): no instala ni
   actualiza nada, solo refresca el catálogo.

Consultar no pide root (ni dpkg -l, ni apt show, ni apt-cache policy). Instalar, quitar y
actualizar, sí: cambian archivos de todo el sistema.

   (Ubuntu también usa snap, un sistema aparte, con sus propios comandos: snap list. Y en
   Red Hat, Fedora o Rocky, la misma idea se llama rpm (como dpkg) y dnf (como apt).)

Demo 1: la ficha de un paquete instalado, y de dónde vino un archivo.
EOF
}

TEORIA_TIT[2]="dpkg: lo que está instalado"
teoria_2() {
    cat <<'EOF'
dpkg sabe todo lo instalado: qué paquetes, qué versión, y qué archivo puso cada uno.

   dpkg -l                 la lista de paquetes (con estado, versión y descripción)
   dpkg -l 'lib*ssl*'      con un patrón (entre comillas: si no, lo expande la shell)
   dpkg -s gzip            la ficha de un paquete instalado (Status, Version, Depends)
   dpkg -L gzip            los archivos que instaló ese paquete
   dpkg -S /usr/bin/zgrep  ¿de qué paquete es este archivo?   (S de search)
   dpkg-query -W -f='${Package} ${Version}\n' bash      a medida, para scripts

   Las dos primeras letras de dpkg -l son el estado:
      ii   instalado y bien (lo normal)        rc   quitado, pero quedó su configuración
      iU / iF   a medio instalar (algo falló)  hi   retenido (hold): apt no lo actualiza

   Por eso, para contar los instalados de verdad:   dpkg -l | grep -c '^ii'

dpkg -S sirve para la pregunta de todos los días: '¿qué instaló este archivo?'. Ojo: busca
rutas EXACTAS como las guardó dpkg. Un enlace como /usr/bin/awk (que apunta a mawk o gawk
por el sistema de alternativas) no es de ningún paquete: preguntá por readlink -f del
archivo.

Demos 2 y 3: dpkg -l y su estado, y dpkg -L y -S.
EOF
}

TEORIA_TIT[3]="apt: lo que hay para instalar"
teoria_3() {
    cat <<'EOF'
apt consulta el CATÁLOGO de los repositorios (lo que bajó el último apt update):

   apt show nginx          la ficha del paquete en el repositorio (aunque no esté instalado)
   apt search 'servidor web'    buscar por nombre y descripción (lento: es todo el catálogo)
   apt list --installed    los instalados (otra forma de dpkg -l)
   apt list --upgradable   los que tienen una versión nueva esperando
   apt-cache policy bash   versión INSTALADA, versión CANDIDATA (la que instalaría apt) y de
                           qué repositorio viene cada una
   apt-cache depends nginx   de qué depende     apt-cache rdepends gzip   quién depende de él

   apt es para personas (colores, barras de progreso, y avisa que su salida puede cambiar);
   en scripts se usan apt-get y apt-cache, que tienen una salida estable. Para lo que vas a
   hacer a mano, apt.

La candidata casi siempre es la más nueva de todos los repositorios, salvo que haya una
preferencia (pin) o un paquete retenido. Si apt-cache policy muestra 'Candidate: (none)',
ese paquete no está en ningún repositorio que conozcas (o falta un apt update).

Demo 4: apt-cache policy y apt show.
EOF
}

TEORIA_TIT[4]="Cambiar el sistema (con root), y un .deb por dentro"
teoria_4() {
    cat <<'EOF'
Todo esto pide sudo. Hoy lo vas a escribir en scripts que el Aula revisa simulados:

   sudo apt update              refrescar el catálogo (SIEMPRE antes de instalar o subir)
   sudo apt upgrade             actualizar lo instalado (sin quitar nada)
   sudo apt full-upgrade        actualizar aunque haya que quitar o agregar paquetes
   sudo apt install tree        instalar (con sus dependencias). -y: no preguntar
   sudo apt remove nginx        quitar los programas, pero DEJAR su configuración (queda rc)
   sudo apt purge nginx         quitar los programas Y su configuración de /etc
   sudo apt autoremove          quitar dependencias que ya nadie necesita
   sudo apt install ./algo.deb  instalar un .deb local, resolviendo sus dependencias
   sudo dpkg -i algo.deb        lo mismo con dpkg (si falta una dependencia, falla)
   sudo apt-mark hold bash      RETENER: que apt no lo actualice (unhold para soltarlo)

Un .deb se puede abrir sin instalarlo (dpkg-deb, sin root):

   dpkg-deb -I hola.deb         la ficha (control): versión, dependencias, descripción
   dpkg-deb -f hola.deb Version Depends      campos sueltos
   dpkg-deb -c hola.deb         los archivos que instalaría (como tar tv: es un archivo
                                comprimido por dentro)
   dpkg-deb -x hola.deb dir/    extraerlos en una carpeta, sin instalar nada
   dpkg-deb --build carpeta/ x.deb    armar uno (carpeta con DEBIAN/control y los archivos)

   ¿Para qué abrir un .deb? Para saber qué te va a poner en el sistema ANTES de instalar
   algo que bajaste de una página: los archivos y, en DEBIAN/, los scripts que va a correr
   como root.

Demo 5: armar un .deb, mirarlo por dentro y extraerlo.
EOF
}

TEORIA_TIT[5]="Errores típicos, machete y dónde leerlo"
teoria_5() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ apt install x   y 'Unable to locate package'
    El catálogo es viejo o el paquete se llama distinto.   → apt update, y apt search

  ✘ apt upgrade   y 'no hay nada para actualizar', pero hay versiones nuevas
    Faltó apt update: upgrade usa el catálogo que ya tenías.

  ✘ dpkg -i x.deb   y 'dependency problems'
    dpkg no baja dependencias.   → apt install ./x.deb  (o después, apt -f install)

  ✘ apt remove nginx   y la configuración sigue en /etc/nginx
    remove la deja a propósito.   → apt purge nginx

  ✘ dpkg -l nginx   dice 'rc'
    Quitado, con su configuración todavía: un purge la borra.

  ✘ dpkg -S /usr/bin/awk   y 'no path found'
    Es un enlace de alternativas.   → dpkg -S "$(readlink -f /usr/bin/awk)"

  ✘ dpkg -l | wc -l   para contar los instalados
    Cuenta también las líneas de título y los rc.   → dpkg -l | grep -c '^ii'

Machete:

  dpkg -l [patrón] · dpkg -s PKG · dpkg -L PKG · dpkg -S /ruta      lo instalado
  dpkg-query -W -f='${Package} ${Version}\n' PKG                      a medida
  apt show PKG · apt search TEXTO · apt list --installed / --upgradable
  apt-cache policy PKG · apt-cache depends / rdepends PKG            lo disponible
  sudo apt update · upgrade · full-upgrade · install · remove · purge · autoremove
  sudo apt install ./x.deb · sudo dpkg -i x.deb · sudo apt-mark hold / unhold PKG
  dpkg-deb -I / -f / -c / -x / --build                                un .deb por dentro

Dónde leerlo:

  man dpkg       →  /-l, --list   /-S, --search   /-L, --listfiles
  man dpkg-query →  /--showformat   (los campos de -f)
  man apt        →  /update   /purge   /autoremove
  man apt-cache  →  /policy
  man dpkg-deb   →  /--contents   /--extract
  man apt-mark   →  /hold

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    local d; d=$(mktemp -d)
    mkdir -p "$d/hola/DEBIAN" "$d/hola/usr/local/bin" "$d/hola/usr/share/doc/hola"
    cat > "$d/hola/DEBIAN/control" <<'EOF'
Package: hola
Version: 1.0-2
Architecture: all
Maintainer: Aula de práctica <aula@example.com>
Depends: bash, coreutils
Description: saluda (paquete de práctica del Aula)
 Un paquete chico para mirar por dentro con dpkg-deb.
EOF
    printf '#!/bin/sh\necho "hola desde un paquete"\n' > "$d/hola/usr/local/bin/hola"
    printf 'Paquete de práctica: no hace falta instalarlo.\n' > "$d/hola/usr/share/doc/hola/LEEME"
    chmod 755 "$d/hola/usr/local/bin/hola"
    dpkg-deb --build --root-owner-group "$d/hola" hola_1.0-2_all.deb >/dev/null 2>&1
    rm -rf "$d"
}

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="la ficha de un paquete instalado, y de dónde vino un archivo"
DEMO_CMD[1]='dpkg -s gzip | grep -E "^(Package|Status|Version|Depends|Description)"
dpkg -S /usr/bin/gzip'
DEMO_TXT[1]="La ficha dice que gzip está instalado (install ok installed), su versión y de qué depende.
dpkg -S contestó la pregunta inversa: /usr/bin/gzip lo puso el paquete gzip."

DEMO_TIT[2]="dpkg -l y las dos letras del estado"
DEMO_CMD[2]='dpkg -l gzip bash | tail -3
dpkg -l | grep -c "^ii"
dpkg -l | grep -c .'
DEMO_TXT[2]="ii adelante: instalado y bien. Contar con grep '^ii' da los instalados de verdad; contar
todas las líneas suma los títulos y los que quedaron en rc (quitados con su configuración)."

DEMO_TIT[3]="dpkg -L: los archivos de un paquete; dpkg -S: el paquete de un archivo"
DEMO_CMD[3]='dpkg -L gzip | head -12
dpkg -S zgrep
dpkg -S /usr/bin/awk
dpkg -S "$(readlink -f /usr/bin/awk)"'
DEMO_TXT[3]="-L lista lo que instaló (carpetas incluidas). -S con un pedazo de nombre busca en todas las
rutas que conoce. /usr/bin/awk no es de nadie: es un enlace del sistema de alternativas;
siguiéndolo con readlink -f aparece el programa real y su paquete."

DEMO_TIT[4]="apt-cache policy y apt show"
DEMO_CMD[4]='LC_ALL=C apt-cache policy bash | head -6
apt show gzip 2>/dev/null | grep -E "^(Package|Version|Depends|Section|Download-Size)"'
DEMO_TXT[4]="policy separa la versión instalada de la candidata, y muestra de qué repositorio sale cada
una (la línea con *** es la instalada). apt show lee la ficha del catálogo, esté o no
instalado el paquete."

DEMO_TIT[5]="un .deb por dentro: armarlo, mirarlo, extraerlo"
DEMO_UNO[5]=1
DEMO_CMD[5]='mkdir -p demo/DEBIAN demo/usr/local/bin
printf "Package: demo\nVersion: 0.1\nArchitecture: all\nMaintainer: yo <yo@example.com>\nDescription: prueba\n" > demo/DEBIAN/control
printf "#!/bin/sh\necho demo\n" > demo/usr/local/bin/demo; chmod 755 demo/usr/local/bin/demo
dpkg-deb --build --root-owner-group demo demo.deb
dpkg-deb -f demo.deb Package Version
dpkg-deb -c demo.deb
dpkg-deb -x demo.deb abierto; find abierto -type f'
DEMO_TXT[5]="Un .deb es una carpeta con DEBIAN/control y los archivos en el lugar donde irían. dpkg-deb
--build lo empaquetó; -f leyó campos de la ficha; -c listó lo que instalaría (con dueño
root, aunque lo armaste vos); -x lo abrió en una carpeta sin instalar nada."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=respuesta
PASO_TXT[1]="¿Qué paquete instaló el programa /usr/bin/zgrep? (solo el nombre del paquete)"
PASO_RESP[1]='@r=$(dpkg -S /usr/bin/zgrep 2>/dev/null); echo ${r%%:*}'
PASO_AYUDA[1]="dpkg tiene una búsqueda de 'de quién es este archivo'."
PASO_AYUDA2[1]="dpkg -S RUTA busca en el registro de archivos instalados y responde 'paquete: ruta'.
Lo que va antes de los dos puntos es el paquete."
PASO_SOL[1]='r=$(dpkg -S /usr/bin/zgrep); echo ${r%%:*}'
PASO_OK[1]="gzip: zgrep viene con el compresor, no con grep.
Es la pregunta de todos los días: '¿qué instaló esto?'. Con eso sabés qué actualizar, qué
leer (apt show gzip) o qué quitar.
Si el archivo no es de ningún paquete (lo copió alguien a mano), dpkg -S lo dice."

PASO_TXT[2]="Guardá en archivos-gzip.txt la lista de TODOS los archivos que instaló el paquete gzip."
PASO_AYUDA[2]="dpkg tiene una opción para listar los archivos de un paquete."
PASO_AYUDA2[2]="-S va de archivo a paquete; -L (list files) va de paquete a archivos. La salida
incluye las carpetas también. dpkg -L gzip > archivos-gzip.txt"
PASO_SOL[2]='dpkg -L gzip > archivos-gzip.txt'
PASO_OK[2]="Ahí están: los programas en /usr/bin, sus páginas de man y la documentación.
Con grep encima, preguntas concretas: dpkg -L gzip | grep bin/  (los programas) o
| grep man/  (sus páginas de manual).
Antes de quitar un paquete, -L te dice qué va a desaparecer."
verificar_2() { check_conjunto "archivos-gzip.txt tiene los archivos de gzip" archivos-gzip.txt "$(dpkg -L gzip 2>/dev/null)"; }

PASO_TIPO[3]=respuesta
PASO_TXT[3]="¿Qué versión de bash está instalada?"
PASO_RESP[3]="@dpkg-query -W -f='\${Version}' bash"
PASO_AYUDA[3]="La ficha del paquete instalado la muestra, o dpkg -l."
PASO_AYUDA2[3]="dpkg -s bash muestra la ficha con una línea Version:. dpkg -l bash también, en la
tercera columna. Para scripts: dpkg-query -W -f='\${Version}' bash"
PASO_SOL[3]="dpkg-query -W -f='\${Version}' bash"
PASO_OK[3]="Esa es la versión de Debian/Ubuntu: la del programa (antes del guion) y la del
empaquetado (después: el ubuntu1 dice que Ubuntu le hizo cambios propios).
bash --version da solo la del programa; para comparar con un aviso de seguridad, sirve la
del paquete."

PASO_TXT[4]="Guardá en instalados.txt CUÁNTOS paquetes están instalados de verdad (estado ii)."
PASO_AYUDA[4]="dpkg -l, y contar solo las líneas que empiezan con el estado ii."
PASO_AYUDA2[4]="dpkg -l tiene líneas de título, y también muestra los rc (quitados con su
configuración). Las que importan empiezan con ii. grep -c '^ii' las cuenta."
PASO_SOL[4]="dpkg -l | grep -c '^ii' > instalados.txt"
PASO_OK[4]="Ese es el número real de paquetes instalados.
Con dpkg -l | wc -l te daba unos cuantos más: los títulos y los rc.
dpkg -l | grep '^rc' te muestra los que quedaron a medias: un sudo apt purge los limpia."
verificar_4() { check_numero "instalados.txt tiene la cantidad de paquetes ii" instalados.txt "$(dpkg -l 2>/dev/null | grep -c '^ii')"; }

PASO_TIPO[5]=uso
PASO_TXT[5]="Mirá la ficha de nginx en el catálogo de apt (seguramente no está instalado: no importa)."
PASO_USO[5]='apt(-cache)? +show|apt-cache +policy|apt +policy'
PASO_AYUDA[5]="apt tiene un subcomando para mostrar la ficha de un paquete del repositorio."
PASO_AYUDA2[5]="dpkg -s solo ve lo instalado. apt show (o apt-cache show) lee el catálogo de los
repositorios: sirve para mirar ANTES de instalar. apt show nginx"
PASO_SOL[5]='apt show nginx 2>/dev/null | head -5'
PASO_OK[5]="La ficha del repositorio: versión, de qué depende, cuánto pesa, qué es.
dpkg -s nginx, en cambio, te decía 'is not installed'. Antes de instalar algo, apt show te
dice qué vas a traer (y sus Depends, qué más va a venir)."

PASO_TIPO[6]=respuesta
PASO_TXT[6]="Según apt-cache policy, ¿cuál es la versión CANDIDATA de bash (la que instalaría apt)?"
PASO_RESP[6]='@mapfile -t a < <(LC_ALL=C apt-cache policy bash 2>/dev/null); x=${a[2]#*: }; echo $x'
PASO_AYUDA[6]="apt-cache policy muestra dos versiones arriba de todo."
PASO_AYUDA2[6]="Installed es la que tenés; Candidate, la que pondría un apt install o un upgrade (la
más nueva de tus repositorios, salvo preferencias). Si tu sistema está en español, dice
Instalados y Candidato."
PASO_SOL[6]="LC_ALL=C apt-cache policy bash | sed -n 's/^ *Candidate: //p'"
PASO_OK[6]="Si la candidata es igual a la instalada, bash está al día (según el último apt update).
Si fuera más nueva, apt list --upgradable la mostraría, y apt upgrade la instalaría.
'Candidate: (none)' querría decir que ningún repositorio tiene ese paquete."

PASO_TIPO[7]=respuesta
PASO_TXT[7]="En esta carpeta hay un paquete, hola_1.0-2_all.deb. Sin instalarlo: ¿de qué paquetes
DEPENDE? (los nombres, separados por coma)"
PASO_RESP[7]='bash, coreutils|bash,coreutils|coreutils, bash|coreutils,bash|bash y coreutils|bash coreutils'
PASO_AYUDA[7]="dpkg-deb lee la ficha de un .deb que no está instalado."
PASO_AYUDA2[7]="dpkg-deb -I ARCHIVO muestra la ficha completa (el control); dpkg-deb -f ARCHIVO
Depends muestra solo ese campo."
PASO_SOL[7]='dpkg-deb -f hola_1.0-2_all.deb Depends'
PASO_OK[7]="bash y coreutils: si los instalás con apt install ./hola_1.0-2_all.deb, apt se fija que
estén (y si no, los baja). Con dpkg -i, si faltara alguno, fallaría.
dpkg-deb -I muestra la ficha entera: versión, arquitectura, mantenedor, descripción."

PASO_TXT[8]="Guardá en contenido.txt la lista de los archivos que instalaría hola_1.0-2_all.deb."
PASO_AYUDA[8]="dpkg-deb también lista el contenido, como tar."
PASO_AYUDA2[8]="Un .deb tiene adentro un archivo comprimido con los archivos en su lugar final.
dpkg-deb -c (contents) lo lista con permisos, dueño y ruta, como tar tv."
PASO_SOL[8]='dpkg-deb -c hola_1.0-2_all.deb > contenido.txt'
PASO_OK[8]="Instalaría /usr/local/bin/hola y su documentación en /usr/share/doc/hola, todo de root.
Así se mira algo bajado de internet ANTES de instalarlo: qué archivos pone y dónde.
(Los scripts que correría como root se ven con dpkg-deb -e, que extrae DEBIAN/.)"
verificar_8() {
    [ -f contenido.txt ] || { fail "existe contenido.txt" "la lista" "no existe"; return; }
    if grep -q 'usr/local/bin/hola$' contenido.txt && grep -q 'usr/share/doc/hola/LEEME$' contenido.txt; then pass "contenido.txt tiene los archivos del paquete"
    else fail "contenido.txt tiene los archivos del paquete" "usr/local/bin/hola y su documentación" "no están"; fi
}

PASO_TXT[9]="Extraé los archivos de hola_1.0-2_all.deb en la carpeta abierto/, sin instalar nada."
PASO_AYUDA[9]="La x de dpkg-deb, como la de tar."
PASO_AYUDA2[9]="dpkg-deb -x ARCHIVO CARPETA saca los archivos con su estructura (usr/local/bin/…)
adentro de la carpeta. No corre scripts ni toca el registro de dpkg."
PASO_SOL[9]='dpkg-deb -x hola_1.0-2_all.deb abierto'
PASO_OK[9]="abierto/usr/local/bin/hola es el programa que instalaría: podés leerlo o correrlo desde ahí.
dpkg -l hola sigue diciendo que no está instalado: -x no pasa por el registro.
Es la forma de sacar un archivo de un paquete sin instalarlo."
verificar_9() {
    check_existe "abierto/usr/local/bin/hola existe" abierto/usr/local/bin/hola f
    if [ -x abierto/usr/local/bin/hola ]; then pass "y es ejecutable"; else fail "y es ejecutable" "permiso x" "sin x"; fi
}

PASO_TXT[10]="Para el día que tengas root: escribí en mantenimiento.sh (con sudo, en este orden) los
comandos para refrescar el catálogo, instalar tree sin que pregunte y quitar nginx JUNTO con
su configuración. (Se revisa simulado: no se ejecuta nada.)"
PASO_AYUDA[10]="Tres comandos de apt: el que refresca, el que instala (con -y) y el que quita con
configuración incluida."
PASO_AYUDA2[10]="apt update baja la lista de los repositorios; apt install -y tree instala sin preguntar;
remove deja la configuración, purge la borra. Uno por línea:
sudo apt update / sudo apt install -y tree / sudo apt purge nginx"
PASO_SOL[10]="printf 'sudo apt update\nsudo apt install -y tree\nsudo apt purge -y nginx\n' > mantenimiento.sh"
PASO_OK[10]="Ese es el orden de siempre: update primero, porque install y upgrade usan el catálogo que
ya tenés.
purge (o remove --purge) borra también /etc/nginx; remove la dejaba, y dpkg -l mostraría rc.
apt-get funciona igual y es lo que se usa en scripts."
verificar_10() {
    [ -f mantenimiento.sh ] || { fail "existe mantenimiento.sh" "el script" "no existe"; return; }
    local c r n=0 up=0 ins=0 pur=0 sub
    while IFS=$'\t' read -r c r; do
        n=$(( n + 1 ))
        leer_opciones "$r" "ocqt" "option config-file target-release"
        sub=${POS[0]-}
        case $sub in
            update) [ $up = 0 ] && up=$n ;;
            install) printf '%s\n' "${POS[@]:1}" | grep -qx tree && ins=$n ;;
            purge) printf '%s\n' "${POS[@]:1}" | grep -qx nginx && pur=$n ;;
            remove) [ -n "${OPT[purge]-}" ] && printf '%s\n' "${POS[@]:1}" | grep -qx nginx && pur=$n ;;
        esac
        [ "$sub" = install ] && [ $ins = $n ] && { [ -n "${OPT[y]-}${OPT[yes]-}${OPT[assume-yes]-}" ] || ins=-1; }
    done < <(simular mantenimiento.sh apt apt-get)
    [ $up -gt 0 ] && pass "refresca el catálogo" || fail "refresca el catálogo" "un update" "no está"
    if [ $ins = -1 ]; then fail "instala tree sin preguntar" "install con -y" "sin -y"; elif [ $ins -gt 0 ]; then pass "instala tree sin preguntar"; else fail "instala tree sin preguntar" "install tree" "no está"; fi
    [ $pur -gt 0 ] && pass "quita nginx con su configuración" || fail "quita nginx con su configuración" "purge nginx" "no está (remove solo la deja)"
    { [ $up -gt 0 ] && [ $up -lt "${ins#-}" ] 2>/dev/null; } && pass "el update va antes del install" || fail "el update va antes del install" "update primero" "otro orden"
}

PASO_TIPO[11]=respuesta
PASO_TXT[11]="Instalaste un programa que trajo dependencias, y después lo quitaste. Las dependencias
quedaron sin que nadie las use. ¿Qué subcomando de apt las quita?"
PASO_RESP[11]='autoremove|apt autoremove|sudo apt autoremove|apt-get autoremove'
PASO_AYUDA[11]="apt marca qué paquetes instalaste vos y cuáles vinieron 'de arrastre'."
PASO_AYUDA2[11]="Lo que vino como dependencia queda marcado como automático (apt-mark showauto). Cuando
ya nadie lo necesita, un subcomando de apt lo saca. Su nombre dice exactamente eso: quitar
lo automático."
PASO_SOL[11]='echo autoremove'
PASO_OK[11]="apt autoremove: quita lo que vino de arrastre y ya nadie usa (apt te avisa cuando hay).
apt-mark manual PKG marca uno como tuyo, para que autoremove no lo toque.
Ojo antes de confirmar: leé la lista que te muestra."

PASO_TXT[12]="Y en congelar.sh: el comando que hace que apt NO actualice bash, aunque salga una versión
nueva. (Simulado.)"
PASO_AYUDA[12]="Retener un paquete: apt-mark."
PASO_AYUDA2[12]="apt-mark hold PKG lo retiene (dpkg -l lo muestra con hi); apt-mark unhold lo suelta;
apt-mark showhold lista los retenidos. sudo apt-mark hold bash"
PASO_SOL[12]="echo 'sudo apt-mark hold bash' > congelar.sh"
PASO_OK[12]="Con hold, apt upgrade lo saltea (y lo avisa: 'kept back').
Se usa cuando una versión nueva rompe algo tuyo, o con el kernel en un servidor delicado.
Acordate de soltarlo después: un paquete retenido tampoco recibe arreglos de seguridad."
verificar_12() {
    [ -f congelar.sh ] || { fail "existe congelar.sh" "el script" "no existe"; return; }
    local c r ok=0
    while IFS=$'\t' read -r c r; do
        [ "$r" = $'hold\tbash' ] && ok=1
    done < <(simular congelar.sh apt-mark)
    [ $ok = 1 ] && pass "congelar.sh retiene bash" || fail "congelar.sh retiene bash" "apt-mark hold bash" "otra cosa"
}

cierre() {
    cat <<'EOF'
  1. ¿Qué diferencia hay entre dpkg y apt? ¿Qué hace cada uno que el otro no?
  2. ¿Qué hace apt update, y por qué va antes de install o upgrade?
  3. ¿Cómo averiguás de qué paquete es un archivo, y qué archivos puso un paquete?
  4. ¿Qué diferencia hay entre remove y purge? ¿Qué quiere decir rc en dpkg -l?
  5. ¿Cómo mirás un .deb por dentro antes de instalarlo?
EOF
}
