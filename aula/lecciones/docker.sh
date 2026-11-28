# Lección del Aula · Docker: contenedores de aplicación (desbloquea "docker")
# Versión 2. Docker corre adentro de un contenedor LXD propio, "docker" (con anidamiento), que se
# arma en los dos primeros pasos: así no se instala nada en tu VM ni se toca lab. En las pruebas,
# el contenedor es otro ($DOCKER).
LECCION_ID=docker
LECCION_VERSION=2
LECCION_TITULO="Docker: imágenes, contenedores, puertos, volúmenes y un Dockerfile"
LECCION_ATOMO=docker
LECCION_MINUTOS=55
LECCION_COMANDOS="docker lxc curl"
LECCION_REQUIERE="lxc"
LECCION_INSTALAR="hacé primero la lección lxd (aula empezar lxd)"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: imagen, contenedor y registro"
teoria_1() {
    cat <<'EOF'
En la lección de LXD viste contenedores de SISTEMA: un Ubuntu entero para 'vivir' adentro.
Docker hace contenedores de APLICACIÓN: un solo programa (nginx, una base de datos, tu app)
empaquetado con exactamente lo que necesita para correr, y nada más.

Tres palabras que hay que separar:

   IMAGEN       una plantilla de solo lectura: los archivos del programa y de lo que
                necesita (bibliotecas, una distro mínima). Ejemplo: nginx:alpine
                (nombre:etiqueta; la etiqueta suele ser la versión; latest si no ponés)
   CONTENEDOR   una imagen CORRIENDO: un proceso aislado (namespaces y cgroups, como LXD)
                con una capa de escritura propia encima de la imagen. De una imagen podés
                correr cien contenedores
   REGISTRO     de dónde se bajan las imágenes: Docker Hub (docker.io) por defecto

   imagen nginx:alpine ──docker run──▶ contenedor 'web'  (un nginx corriendo)
          (plantilla)   ──docker run──▶ contenedor 'web2' (otro, independiente)

¿Para qué sirve? Para que un programa corra IGUAL en tu máquina, en la del compañero y en el
servidor: todo lo que necesita viaja en la imagen. Por eso casi todo lo moderno se despliega
así (y Kubernetes orquesta miles de estos).

Un contenedor de Docker:
   · tiene UN proceso principal (el PID 1 de adentro es nginx, no systemd)
   · vive mientras vive ese proceso: si nginx termina, el contenedor se para
   · es DESCARTABLE: lo que escribió adentro se pierde al borrarlo (salvo en un volumen)
   · comparte el kernel (como LXD): en tu caso, VM → contenedor LXD docker → contenedor de
     Docker, los tres con el MISMO kernel

Lo vas a correr adentro de un contenedor LXD llamado docker (con anidamiento: un contenedor
que puede crear contenedores). Así Docker no se instala en tu VM.

Demo 1: el modelo, sin instalar nada: qué hay en tu VM y qué va a haber en docker.
EOF
}

TEORIA_TIT[2]="Correr contenedores: run, ps, logs, exec, stop, rm"
teoria_2() {
    cat <<'EOF'
   docker run hello-world             bajar la imagen (si no está), crear y correr un
                                      contenedor. hello-world imprime y termina
   docker run -d --name web -p 8080:80 nginx:alpine
      -d          en segundo plano (detached)
      --name web  un nombre (si no, Docker inventa uno: 'happy_turing')
      -p 8080:80  el puerto 8080 de AFUERA (de la máquina) → el 80 de ADENTRO
                  (nginx escucha en el 80 adentro; vos le llegás por el 8080)
      -e VAR=val  una variable de entorno (así se configuran casi todas las imágenes)
      --rm        borrar el contenedor apenas termine (para pruebas)
      -it         interactivo, con terminal: docker run -it alpine sh

   docker ps                 los contenedores corriendo     docker ps -a   también los parados
   docker logs web           lo que el programa escribió (como journalctl)   -f: en vivo
   docker exec web ls /      un comando ADENTRO de un contenedor que ya corre
   docker exec -it web sh    una shell adentro (alpine no trae bash: trae sh)
   docker stop web · docker start web · docker restart web
   docker rm web             borrarlo (parado; -f lo para y lo borra)
   docker inspect web        todo su detalle, en JSON (IP, volúmenes, variables…)

   Como en LXD: lo que escribís en el contenedor vive en SU capa. docker rm y desaparece.

Demo 2: el ciclo de un contenedor, mirado con docker ps -a.
EOF
}

TEORIA_TIT[3]="Imágenes y capas: pull, images, rmi, y un Dockerfile"
teoria_3() {
    cat <<'EOF'
   docker pull nginx:alpine     bajar una imagen sin correrla
   docker images                las imágenes que tenés (docker image ls)
   docker rmi nginx:alpine      borrar una imagen (si ningún contenedor la usa)
   docker image prune           borrar las que no usa nadie

Una imagen está hecha de CAPAS, una encima de otra: la distro base, después lo que se
instaló, después tus archivos. Las capas se comparten: diez imágenes basadas en alpine
guardan alpine UNA vez.

Hacer tu propia imagen, con un Dockerfile (una receta, una instrucción por línea):

   FROM alpine:3.21                        partir de esta imagen
   RUN apk add --no-cache curl             correr algo al CONSTRUIR (cada RUN, una capa)
   COPY saludo.txt /saludo.txt             copiar un archivo de tu carpeta a la imagen
   ENV MODO=prueba                         una variable de entorno
   EXPOSE 8080                             documentar un puerto (no lo publica: eso es -p)
   CMD ["cat", "/saludo.txt"]              qué correr al ARRANCAR el contenedor

   docker build -t saludo:1.0 .            construir, con nombre:etiqueta, desde la carpeta
                                           actual (donde está el Dockerfile)
   docker run --rm saludo:1.0              correrla

   RUN corre una vez, al construir. CMD corre cada vez que arranca un contenedor. Es el
   error más común: poner en RUN lo que tenía que pasar al arrancar.

Demo 3: las capas de una imagen (docker history), si ya tenés Docker armado.
EOF
}

TEORIA_TIT[4]="Datos que sobreviven: volúmenes"
teoria_4() {
    cat <<'EOF'
Un contenedor es descartable: si una base de datos guarda sus datos adentro, docker rm se
los lleva. Para que algo sobreviva, se MONTA desde afuera:

   docker run -d --name sitio -p 8081:80 -v /srv/sitio:/usr/share/nginx/html:ro nginx:alpine
      -v ORIGEN:DESTINO[:ro]
         ORIGEN    una carpeta de la máquina (bind mount): lo que edites ahí, lo ve el
                   contenedor al instante
         DESTINO   dónde aparece adentro (nginx sirve /usr/share/nginx/html)
         :ro       solo lectura adentro (el contenedor no puede cambiar tus archivos)

   docker volume create datos          un volumen 'con nombre', que maneja Docker
   docker run -v datos:/var/lib/mysql …   (vive en /var/lib/docker/volumes/datos)
   docker volume ls · docker volume rm datos

   La regla: código y configuración en la imagen; DATOS en volúmenes. Así podés borrar y
   recrear el contenedor (para actualizar la imagen) sin perder nada.

Docker Compose (docker compose up) describe varios contenedores, sus puertos y volúmenes en un
archivo YAML: es como systemd para un grupo de contenedores. Va más allá de esta lección.

Demo 4: un bind mount: cambiar un archivo afuera y verlo adentro, sin reiniciar nada.
EOF
}

TEORIA_TIT[5]="Seguridad, podman, errores y dónde leerlo"
teoria_5() {
    cat <<'EOF'
⚠ El grupo docker EQUIVALE A ROOT (como el grupo lxd): docker run -v /:/host … deja escribir
  cualquier archivo de la máquina. Darle el grupo docker a alguien es darle root.

podman hace lo mismo que Docker, con los MISMOS comandos (podman run, podman ps…: hasta se
puede hacer alias docker=podman), pero sin un servicio corriendo como root, y puede correr
contenedores sin ser root (rootless). Red Hat lo trae en vez de Docker; la LFCS pide manejar
contenedores en general, y lo que aprendiste acá vale igual.

Los errores que más aparecen, y POR QUÉ pasan:

  ✘ docker run nginx   y la terminal queda tomada
    Falta -d (segundo plano).   → Ctrl+C, y docker run -d …

  ✘ 'port is already allocated'
    Otro contenedor ya usa ese puerto de afuera.   → docker ps, u otro puerto

  ✘ curl localhost:80   y nada, aunque nginx corre
    No publicaste el puerto, o elegiste otro de afuera.   → -p 8080:80 y curl :8080

  ✘ 'Conflict. The container name "/web" is already in use'
    Ya hay uno (aunque esté parado).   → docker rm -f web, o otro nombre

  ✘ borraste el contenedor y se perdieron los datos
    Estaban en su capa, no en un volumen.   → -v

  ✘ exec: "bash": executable file not found
    La imagen (alpine) no trae bash.   → sh

Machete:

  docker run [-d] [--name N] [-p AFUERA:ADENTRO] [-e V=x] [-v ORIG:DEST[:ro]] [--rm] IMAGEN
  docker ps [-a] · logs [-f] N · exec [-it] N CMD · stop / start / rm [-f] N · inspect N
  docker pull / images / rmi IMG · docker build -t NOMBRE:TAG . · docker history IMG
  docker volume create / ls / rm · Dockerfile: FROM RUN COPY ENV EXPOSE CMD

Dónde leerlo:

  docker --help · docker run --help   (la ayuda de cada subcomando)
  man docker-run · man docker-build · man Dockerfile   (adentro de docker, si están)
  la referencia de Dockerfile en docs.docker.com (no hay internet en el examen: --help)

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    printf 'hola docker\n' > index.html
    # si el contenedor docker ya existe (rehacés la lección), se limpia lo de la lección anterior
    if lxc info "$DOCKER" >/dev/null 2>&1; then
        en_docker 'command -v docker >/dev/null && { docker rm -f web sitio >/dev/null 2>&1; docker rmi -f saludo:1.0 >/dev/null 2>&1; }; rm -rf /srv/sitio /root/saludo' >/dev/null 2>&1
    fi
    return 0
}

_dk() { en_docker "$*" 2>/dev/null; }

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="el modelo, sin instalar nada"
DEMO_CMD[1]='command -v docker || echo "en tu VM no hay docker (y está bien)"
lxc list -c ns -f csv'
DEMO_TXT[1]="Docker no está en tu VM: lo vas a instalar adentro de un contenedor LXD, docker, que
creás en el paso 1. lxc list muestra los contenedores LXD que ya tenés (lab, y los lab-qa de
las pruebas del lab)."

DEMO_TIT[2]="el ciclo de un contenedor, mirado con docker ps -a (si ya armaste docker)"
DEMO_UNO[2]=1
DEMO_CMD[2]='if ! lxc exec $DOCKER -- bash -c "command -v docker" >/dev/null 2>&1; then echo "(todavía no armaste el contenedor docker: hacé los pasos 1 y 2 y volvé a mirar esta demo)"; exit 0; fi
lxc exec $DOCKER -- docker run --name demo-ciclo alpine echo "hola desde alpine"
lxc exec $DOCKER -- docker ps -a --filter name=demo-ciclo --format "{{.Names}}  {{.Image}}  {{.Status}}"
lxc exec $DOCKER -- docker rm demo-ciclo'
DEMO_TXT[2]="El contenedor corrió echo, imprimió y TERMINÓ: docker ps -a lo muestra Exited (0). Sigue
existiendo (parado) hasta docker rm. Con --rm se habría borrado solo."

DEMO_TIT[3]="por dentro: las capas de una imagen"
DEMO_UNO[3]=1
DEMO_CMD[3]='if ! lxc exec $DOCKER -- bash -c "command -v docker" >/dev/null 2>&1; then echo "(todavía no armaste el contenedor docker: hacé los pasos 1 y 2)"; exit 0; fi
lxc exec $DOCKER -- docker pull -q nginx:alpine
lxc exec $DOCKER -- docker history --format "{{.Size}}  {{.CreatedBy}}" nginx:alpine | cut -c1-90 | head -8'
DEMO_TXT[3]="Cada línea es una capa: la de abajo es alpine, y encima las instrucciones que la armaron
(instalar nginx, copiar su configuración, el CMD). Las que pesan 0B solo cambian metadatos."

DEMO_TIT[4]="un bind mount: cambiar afuera y verlo adentro"
DEMO_UNO[4]=1
DEMO_CMD[4]='if ! lxc exec $DOCKER -- bash -c "command -v docker" >/dev/null 2>&1; then echo "(todavía no armaste el contenedor docker: hacé los pasos 1 y 2)"; exit 0; fi
lxc exec $DOCKER -- bash -c "mkdir -p /tmp/demo-vol; echo version 1 > /tmp/demo-vol/index.html; docker run -d --name demo-vol -p 8099:80 -v /tmp/demo-vol:/usr/share/nginx/html:ro nginx:alpine >/dev/null; sleep 2; curl -s localhost:8099"
lxc exec $DOCKER -- bash -c "echo version 2 > /tmp/demo-vol/index.html; curl -s localhost:8099; docker rm -f demo-vol >/dev/null; rm -rf /tmp/demo-vol"'
DEMO_TXT[4]="La página la sirve nginx desde adentro, pero el archivo vive AFUERA (en el contenedor LXD):
al cambiarlo, el siguiente curl ya muestra la versión 2, sin tocar el contenedor de Docker."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TXT[1]="Desde tu VM: creá el contenedor LXD docker, con Ubuntu 26.04 y con anidamiento activado
(security.nesting=true), para que adentro pueda correr Docker."
PASO_AYUDA[1]="lxc launch, con una opción de configuración."
PASO_AYUDA2[1]="lxc launch acepta -c CLAVE=VALOR para configurar el contenedor al crearlo. Docker crea
contenedores, y para eso el contenedor LXD tiene que permitir 'contenedores adentro':
lxc launch ubuntu:26.04 docker -c security.nesting=true"
PASO_SOL[1]='lxc launch ubuntu:26.04 $DOCKER -c security.nesting=true >/dev/null 2>&1; lxc exec $DOCKER -- cloud-init status --wait >/dev/null'
PASO_OK[1]="docker está corriendo, con security.nesting=true (lxc config show docker lo muestra).
Sin anidamiento, Docker se instalaría pero no podría crear sus contenedores.
Es la misma imagen que lab: ya estaba bajada, por eso tardó poco."
verificar_1() {
    check_eq "el contenedor docker está corriendo" RUNNING "$(lxc list "$DOCKER" -c s -f csv 2>/dev/null)"
    check_eq "con anidamiento" true "$(lxc config get "$DOCKER" security.nesting 2>/dev/null)"
}

PASO_TXT[2]="Instalá Docker adentro de docker: el paquete docker.io (como root, con apt)."
PASO_AYUDA[2]="Entrá con lxc exec docker -- bash, o corré apt desde afuera con lxc exec."
PASO_AYUDA2[2]="Adentro sos root: apt update y después apt install -y docker.io. Desde la VM, en una línea:
lxc exec docker -- bash -c 'apt update && apt install -y docker.io'   (tarda un minuto)"
PASO_SOL[2]="lxc exec \$DOCKER -- bash -c 'DEBIAN_FRONTEND=noninteractive apt-get -qq update && DEBIAN_FRONTEND=noninteractive apt-get -qq install -y docker.io' >/dev/null 2>&1"
PASO_OK[2]="Docker está instalado y su servicio (dockerd) corriendo adentro de docker: lxc exec docker --
systemctl status docker. Desde ahora, todos los comandos docker van adentro.
Docker es un servicio que corre como root; el comando docker solo le pide cosas."
verificar_2() {
    if en_docker 'command -v docker' >/dev/null 2>&1; then pass "docker está instalado adentro"; else fail "docker está instalado adentro" "el comando docker" "no está"; fi
    check_eq "el servicio docker corre" active "$(_dk 'systemctl is-active docker')"
}

PASO_TXT[3]="Adentro de docker (lxc exec docker -- bash): corré la imagen hello-world."
PASO_AYUDA[3]="docker run, con el nombre de la imagen."
PASO_AYUDA2[3]="docker run IMAGEN baja la imagen de Docker Hub (si no la tenés), crea un contenedor y lo
corre. hello-world imprime un mensaje y termina. La forma: docker run hello-world"
PASO_SOL[3]='lxc exec $DOCKER -- docker run hello-world >/dev/null 2>&1'
PASO_OK[3]="'Hello from Docker!': bajó la imagen (unos KB), creó un contenedor, corrió su programa, y el
contenedor terminó.
docker ps no lo muestra (ya no corre); docker ps -a sí: Exited (0).
El mensaje mismo explica los cuatro pasos que hizo Docker: leelo."
verificar_3() { if _dk "docker ps -a --format '{{.Image}}'" | grep -qx 'hello-world'; then pass "hay un contenedor de hello-world"; else fail "hay un contenedor de hello-world" "docker ps -a lo muestra" "no está"; fi; }

PASO_TXT[4]="Corré nginx:alpine en segundo plano, con el nombre web, publicando el puerto 8080 de docker
hacia el 80 del contenedor. Probalo con curl localhost:8080."
PASO_AYUDA[4]="docker run con tres opciones: segundo plano, nombre y puerto."
PASO_AYUDA2[4]="-d (segundo plano), --name web, -p AFUERA:ADENTRO (nginx escucha en el 80 adentro):
docker run -d --name web -p 8080:80 nginx:alpine   y después   curl localhost:8080"
PASO_SOL[4]='lxc exec $DOCKER -- docker run -d --name web -p 8080:80 nginx:alpine >/dev/null 2>&1; sleep 2'
PASO_OK[4]="docker ps muestra web Up, con 0.0.0.0:8080->80/tcp. curl localhost:8080 da la página de
bienvenida de nginx.
Sin -p, nginx corre igual pero no le llegás desde afuera. Sin -d, la terminal quedaba tomada
por el contenedor."
verificar_4() {
    check_eq "web está corriendo" running "$(_dk "docker inspect -f '{{.State.Status}}' web")"
    if _dk 'curl -s localhost:8080' | grep -q 'Welcome to nginx'; then pass "localhost:8080 responde nginx"; else fail "localhost:8080 responde nginx" "la página de nginx" "nada (¿el -p?)"; fi
}

PASO_TIPO[5]=respuesta
PASO_TXT[5]="Con docker exec, mirá /etc/os-release ADENTRO de web. ¿Qué distribución es? (una palabra)"
PASO_RESP[5]='alpine|alpine linux'
PASO_AYUDA[5]="docker exec corre un comando adentro de un contenedor que ya está corriendo."
PASO_AYUDA2[5]="docker exec web cat /etc/os-release. La imagen nginx:alpine está construida sobre una
distribución muy chica; la etiqueta ya te lo adelanta."
PASO_SOL[5]='lxc exec $DOCKER -- docker exec web cat /etc/os-release | grep -m1 -oi alpine | tr A-Z a-z'
PASO_OK[5]="Alpine: una distro mínima (unos 8 MB) muy usada como base de imágenes. Por eso no trae bash
(trae sh) ni casi nada: lo justo para nginx.
Afuera (en docker) es Ubuntu; adentro de web, Alpine. Mismo kernel, otra distribución."

PASO_TIPO[6]=respuesta
PASO_TXT[6]="Y adentro de web: ¿qué versión de kernel dice uname -r?"
PASO_RESP[6]='@uname -r'
PASO_AYUDA[6]="docker exec web uname -r, y comparalo con el de tu VM."
PASO_AYUDA2[6]="Ni LXD ni Docker traen kernel. Tu VM, el contenedor docker y el contenedor web usan uno
solo: el de la VM."
PASO_SOL[6]='lxc exec $DOCKER -- docker exec web uname -r'
PASO_OK[6]="El de tu VM: tres niveles (VM, contenedor LXD, contenedor de Docker) y un solo kernel.
Por eso un contenedor no puede correr otro sistema operativo (Windows): solo otra distro de
Linux. Y por eso son tan livianos."

PASO_TXT[7]="Ahora tu propia web: copiá index.html (está en tu sandbox) a /srv/sitio/ adentro de docker, y
corré otro nginx:alpine llamado sitio, en el puerto 8081, que sirva esa carpeta en solo lectura."
PASO_AYUDA[7]="lxc file push para el archivo; y docker run con -v ORIGEN:DESTINO:ro."
PASO_AYUDA2[7]="lxc exec docker -- mkdir -p /srv/sitio  y  lxc file push index.html docker/srv/sitio/
nginx sirve /usr/share/nginx/html. Adentro de docker:
docker run -d --name sitio -p 8081:80 -v /srv/sitio:/usr/share/nginx/html:ro nginx:alpine"
PASO_SOL[7]='lxc exec $DOCKER -- mkdir -p /srv/sitio && lxc file push index.html $DOCKER/srv/sitio/ && lxc exec $DOCKER -- docker run -d --name sitio -p 8081:80 -v /srv/sitio:/usr/share/nginx/html:ro nginx:alpine >/dev/null; sleep 2'
PASO_OK[7]="curl localhost:8081 (adentro de docker) da 'hola docker': tu archivo, servido por nginx.
El archivo vive en /srv/sitio, afuera del contenedor: podés borrar y recrear sitio, y la página
sigue. Con :ro, nginx no puede modificarlo. Así se separan los datos del programa."
verificar_7() {
    if _dk 'curl -s localhost:8081' | grep -q 'hola docker'; then pass "localhost:8081 sirve tu página"; else fail "localhost:8081 sirve tu página" "hola docker" "otra cosa o nada"; fi
    check_eq "el volumen es de solo lectura" false "$(_dk "docker inspect -f '{{range .Mounts}}{{.RW}}{{end}}' sitio")"
}

PASO_TXT[8]="Hacé tu imagen: en /root/saludo (adentro de docker) un Dockerfile que parta de alpine y, al
arrancar, imprima 'hola desde mi imagen'. Construila como saludo:1.0."
PASO_AYUDA[8]="Dos instrucciones alcanzan: FROM y CMD. Después docker build con -t."
PASO_AYUDA2[8]="El Dockerfile:   FROM alpine   y   CMD [\"echo\", \"hola desde mi imagen\"]
En /root/saludo: docker build -t saludo:1.0 .   (el punto: el Dockerfile está acá).
Probala: docker run --rm saludo:1.0"
PASO_SOL[8]="lxc exec \$DOCKER -- bash -c 'mkdir -p /root/saludo && printf \"FROM alpine\nCMD [\\\"echo\\\", \\\"hola desde mi imagen\\\"]\n\" > /root/saludo/Dockerfile && docker build -q -t saludo:1.0 /root/saludo' >/dev/null 2>&1"
PASO_OK[8]="docker images muestra saludo:1.0, y docker run --rm saludo:1.0 imprime tu mensaje.
FROM: de qué imagen partís. CMD: qué corre al arrancar. Si hubieras puesto RUN echo …, se
imprimía una vez al CONSTRUIR, y el contenedor no haría nada al arrancar.
Pesa casi lo mismo que alpine: comparte sus capas.
Si viste 'DEPRECATED: The legacy builder': el constructor nuevo (BuildKit) viene aparte,
en el paquete docker-buildx (apt install docker-buildx). Con el viejo también funciona."
verificar_8() { check_eq "saludo:1.0 imprime lo pedido" "hola desde mi imagen" "$(_dk 'docker run --rm saludo:1.0')"; }

PASO_TIPO[9]=respuesta
PASO_TXT[9]="Mirá los logs de web (docker logs web). ¿Qué código HTTP devolvió nginx a los pedidos de curl?"
PASO_RESP[9]='200'
PASO_AYUDA[9]="Cada línea del log de acceso de nginx tiene el pedido y el código de respuesta."
PASO_AYUDA2[9]="docker logs web muestra lo que nginx escribe en su salida: arriba, lo del arranque; abajo,
una línea por pedido: IP, fecha, \"GET / HTTP/1.1\", el CÓDIGO y los bytes."
PASO_SOL[9]='echo 200'
PASO_OK[9]="200: bien. En Docker, los programas escriben sus logs en la salida, y docker logs los junta
(como journalctl con los servicios de systemd).
docker logs -f web los sigue en vivo; docker logs --since 5m, solo los últimos minutos."

PASO_TXT[10]="Limpieza: pará y borrá los contenedores web y sitio (la imagen saludo:1.0 se queda)."
PASO_AYUDA[10]="docker rm, con la opción que los para antes."
PASO_AYUDA2[10]="docker rm borra contenedores parados; con -f, los para y los borra. Acepta varios nombres:
docker rm -f web sitio"
PASO_SOL[10]='lxc exec $DOCKER -- docker rm -f web sitio >/dev/null'
PASO_OK[10]="docker ps -a ya no muestra web ni sitio. Las imágenes siguen (docker images): borrar un
contenedor no borra su imagen. /srv/sitio también sigue: era un volumen.
Para borrar imágenes sin uso: docker image prune."
verificar_10() {
    local n; n=$(_dk "docker ps -a --format '{{.Names}}'" | grep -cxE 'web|sitio')
    check_eq "web y sitio ya no existen" 0 "$n"
    if _dk "docker images --format '{{.Repository}}:{{.Tag}}'" | grep -qx 'saludo:1.0'; then pass "la imagen saludo:1.0 sigue"; else fail "la imagen saludo:1.0 sigue" "saludo:1.0" "no está"; fi
}

PASO_TIPO[11]=respuesta
PASO_TXT[11]="Para cerrar: estar en el grupo docker es, en la práctica, como tener qué permiso?"
PASO_RESP[11]='root|sudo|ser root|administrador|admin'
PASO_AYUDA[11]="El servicio de Docker corre como root, y docker run -v puede montar cualquier carpeta."
PASO_AYUDA2[11]="Con docker run -v /:/host alpine, el contenedor ve TODO el disco de la máquina como root.
Cualquiera que pueda hablarle a Docker puede hacer eso."
PASO_SOL[11]='echo root'
PASO_OK[11]="Root, igual que el grupo lxd. Por eso el grupo docker se da solo a quien ya tendría sudo, y
por eso podman sin root (rootless) es más seguro para el día a día.
El contenedor docker se queda armado: lo usa el desafío docker."

cierre() {
    cat <<'EOF'
  1. ¿Qué diferencia hay entre una imagen y un contenedor? ¿Y entre un contenedor de Docker y uno de LXD?
  2. ¿Qué hace cada parte de -p 8080:80? ¿Qué pasa si no publicás el puerto?
  3. ¿Por qué los datos van en volúmenes y no adentro del contenedor?
  4. En un Dockerfile, ¿qué diferencia hay entre RUN y CMD?
  5. ¿Por qué el grupo docker equivale a root?
EOF
}
