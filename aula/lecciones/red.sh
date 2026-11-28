# Lección del Aula · red: direcciones, rutas, nombres y puertos (desbloquea "red")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
# Sin root: se mira la configuración, se calculan redes, se levanta un servidor web de prueba en
# 127.0.0.1 y los cambios de configuración (ip addr add…) se escriben en un script simulado.
LECCION_ID=red
LECCION_VERSION=2
LECCION_TITULO="Red: direcciones, rutas, nombres y puertos (ip, ss, curl)"
LECCION_ATOMO=red
LECCION_MINUTOS=55
LECCION_COMANDOS="ip ss curl getent dig resolvectl"
LECCION_REQUIERE="ip ss curl python3"
LECCION_INSTALAR="sudo apt install iproute2 curl python3"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: interfaz, dirección, ruta, nombre y puerto"
teoria_1() {
    cat <<'EOF'
Para que un programa hable con otro por la red hacen falta cinco piezas. Casi todo problema
de red es UNA de ellas fallando, así que conviene revisarlas en orden:

   1. INTERFAZ     la 'placa' por donde sale: eth0, ens33, wlan0… y lo, la de loopback
                   (la máquina hablando consigo misma)
   2. DIRECCIÓN IP la de esta máquina en esa red: 192.168.40.131/24
                   (el /24 dice qué parte es la RED y qué parte es la máquina: parte 2)
   3. RUTA         por dónde mandar lo que no es de mi red: la PUERTA DE ENLACE (gateway,
                   el router). 'default via 192.168.40.2' = todo lo demás, por ahí
   4. NOMBRE       DNS traduce www.ejemplo.com → 93.184.216.34 (parte 3)
   5. PUERTO       en la máquina de destino, qué programa atiende: 22 ssh, 80 http, 443
                   https, 53 dns. Un programa ESCUCHA en un puerto (parte 4)

   Una conexión es: mi IP:un puerto cualquiera  →  su IP:su puerto
   Por ejemplo:     192.168.40.131:51734  →  140.82.112.3:443   (un navegador y GitHub)

127.0.0.1 (y todo 127.x.x.x) es loopback: nunca sale de la máquina. Un servidor que escucha
en 127.0.0.1 solo atiende conexiones de la misma máquina; uno que escucha en 0.0.0.0 atiende
en todas las interfaces.

TCP y UDP son las dos formas de mandar datos: TCP arma una conexión y garantiza que todo
llegue en orden (web, ssh); UDP manda paquetes sueltos, sin garantía (DNS, video).

Demo 1: las interfaces y sus direcciones, en corto y en largo.
EOF
}

TEORIA_TIT[2]="Direcciones y prefijos: qué es /24"
teoria_2() {
    cat <<'EOF'
Una IPv4 son 32 bits, escritos como cuatro números de 0 a 255. El PREFIJO (/24) dice cuántos
de esos bits, desde la izquierda, son la RED; el resto identifica a cada máquina en ella.

   192.168.40.131/24
   11000000.10101000.00101000.10000011
   └──────── 24 bits: la red ────────┘└ 8: la máquina ┘

   Con /24, las máquinas de la red son 192.168.40.X: 2^8 = 256 direcciones.
   · la primera (192.168.40.0) es la dirección DE LA RED
   · la última (192.168.40.255) es BROADCAST (a todos)
   · las del medio (1 a 254: 256 - 2 = 254) son para máquinas

   El prefijo también se escribe como MÁSCARA: los bits de red en 1.
      /8 = 255.0.0.0     /16 = 255.255.0.0     /24 = 255.255.255.0
      /25 = 255.255.255.128   /26 = .192   /27 = .224   /28 = .240   /30 = .252

Calcular la red con un prefijo que no es múltiplo de 8 (por ejemplo /26):

   32 - 26 = 6 bits de máquina → bloques de 2^6 = 64 direcciones
   las redes empiezan en .0, .64, .128, .192 (múltiplos de 64)
   10.1.1.77/26 → 77 cae en el bloque que empieza en 64:
      red 10.1.1.64 · broadcast 10.1.1.127 · máquinas .65 a .126 (62)

   Dos máquinas están en la MISMA red si su parte de red coincide: entonces se hablan
   directo. Si no, el paquete va a la puerta de enlace.

Rangos privados (no salen a internet tal cual; los traduce el router):
   10.0.0.0/8 · 172.16.0.0/12 · 192.168.0.0/16

Demo 2: ip route, la ruta por defecto, y qué ruta usaría para un destino.
EOF
}

TEORIA_TIT[3]="Nombres: /etc/hosts, DNS y quién pregunta"
teoria_3() {
    cat <<'EOF'
Cuando un programa pide la IP de un nombre, el sistema busca en el orden que dice
/etc/nsswitch.conf (línea hosts:). En Ubuntu, normalmente:

   hosts: files dns        primero /etc/hosts, después DNS

   /etc/hosts        una tabla a mano: '127.0.0.1 localhost'. Gana sobre DNS
   /etc/resolv.conf  a qué servidor DNS preguntar (nameserver X). En Ubuntu suele decir
                     127.0.0.53: es systemd-resolved, un intermediario local que a su
                     vez pregunta a los DNS de verdad (resolvectl status los muestra)

Preguntar:

   getent hosts localhost     como pregunta el SISTEMA (hosts + DNS, en el orden de nsswitch)
   resolvectl query ejemplo.com   a través de systemd-resolved
   dig ejemplo.com            directo al DNS (no mira /etc/hosts). +short: solo la IP
   dig ejemplo.com MX         otros tipos de registro: MX (correo), NS, TXT, AAAA (IPv6)
   dig @1.1.1.1 ejemplo.com   a un servidor DNS elegido

   Si getent resuelve y dig no (o al revés), el nombre está en /etc/hosts. Si nada resuelve
   pero ping a la IP anda, el problema es DNS, no la red.

El nombre de esta máquina: hostname (o hostnamectl, que lo cambia con root).

Demo 3: /etc/hosts, resolv.conf y getent.
EOF
}

TEORIA_TIT[4]="Puertos: quién escucha, y probar un servicio"
teoria_4() {
    cat <<'EOF'
ss (socket statistics) muestra las conexiones y los puertos abiertos:

   ss -tln          TCP (-t), solo los que ESCUCHAN (-l), números sin traducir (-n)
   ss -uln          lo mismo en UDP
   ss -tlnp         + qué programa (-p). Los de otros usuarios solo los ves con root
   ss -tn           las conexiones TCP establecidas
   ss -tln sport = :22     filtrar por puerto
   ss -Htln         sin la línea de títulos (-H): mejor para pasarlo a awk o a sort

   Local Address:Port  dice dónde escucha:  0.0.0.0:22 en todas las IPv4 · [::]:22 en todas
   las IPv6 · 127.0.0.1:631 solo desde esta máquina.

   (netstat -tlnp es el viejo; hace lo mismo, y en muchos sistemas ya no viene.)

Los nombres de los puertos conocidos están en /etc/services (22 ssh, 80 http…). Los puertos
menores que 1024 solo los puede abrir root: por eso tus pruebas van en 8000, 8080, 8088…

Probar un servicio web:

   curl http://127.0.0.1:8088/          la página, en la terminal
   curl -o pagina.html URL              a un archivo  (-O: con el nombre de la URL)
   curl -I URL                          solo los encabezados de la respuesta
   curl -s -o /dev/null -w '%{http_code}\n' URL     solo el código: 200 bien, 404 no
                                        existe, 301/302 redirección, 500 error del servidor
   curl -v URL                          todo el diálogo (para diagnosticar)

Un servidor web de prueba, sin instalar nada:

   python3 -m http.server 8088 --bind 127.0.0.1     sirve la carpeta actual

Demo 4: un servidor de prueba, ss y curl.
EOF
}

TEORIA_TIT[5]="Configurar (con root): ip, netplan y hostnamectl"
teoria_5() {
    cat <<'EOF'
Cambiar la red pide root. Hay dos maneras, y conviene no confundirlas:

TEMPORAL, con ip (se pierde al reiniciar o al reconfigurar la interfaz):

   sudo ip addr add 10.20.30.40/24 dev eth1       agregar una dirección
   sudo ip addr del 10.20.30.40/24 dev eth1       sacarla
   sudo ip link set eth1 up    (o down)           levantar o bajar la interfaz
   sudo ip route add 10.9.0.0/16 via 10.20.30.1   una ruta a otra red
   sudo ip route add default via 10.20.30.1       la puerta de enlace

PERMANENTE, en Ubuntu con netplan (archivos YAML en /etc/netplan/):

   network:
     version: 2
     ethernets:
       eth1:
         addresses: [10.20.30.40/24]
         routes:
           - to: default
             via: 10.20.30.1
         nameservers:
           addresses: [1.1.1.1, 8.8.8.8]

   sudo netplan try      probarlo: si en 120 segundos no confirmás, vuelve atrás (salva
                         de quedarte sin conexión a un servidor remoto)
   sudo netplan apply    aplicarlo

   (En Red Hat y en escritorios se usa NetworkManager: nmcli. La idea es la misma.)

   sudo hostnamectl set-hostname servidor1    cambiar el nombre de la máquina

Demo 5: lo que diría el simulador con unos comandos de ip.
EOF
}

TEORIA_TIT[6]="Errores típicos, machete y dónde leerlo"
teoria_6() {
    cat <<'EOF'
Diagnosticar, en orden (el modelo de la parte 1):

   1. ip -br a              ¿la interfaz está UP y tiene dirección?
   2. ip r                  ¿hay ruta por defecto?   ping -c1 LA_PUERTA_DE_ENLACE
   3. ping -c1 1.1.1.1      ¿salgo a internet por IP?
   4. getent hosts NOMBRE   ¿resuelve el nombre?  (si 3 anda y 4 no: es DNS)
   5. ss -tln · curl -v     ¿el servicio escucha en el puerto? ¿responde?

Los errores que más aparecen, y POR QUÉ pasan:

  ✘ 'Connection refused'
    Llegaste a la máquina pero nadie escucha en ese puerto.   → ss -tln en el destino

  ✘ el servidor anda en la máquina pero no desde afuera
    Escucha en 127.0.0.1.   → que escuche en 0.0.0.0 (o en su IP), y el firewall

  ✘ 'Temporary failure in name resolution'
    DNS.   → resolvectl status, /etc/resolv.conf

  ✘ 'Permission denied' al abrir el puerto 80
    Los menores que 1024 son de root.   → otro puerto, o sudo

  ✘ ip addr add …   y después de reiniciar no está
    ip es temporal.   → netplan

  ✘ 10.1.1.77/26 y 10.1.1.130/26 'no se ven'
    Están en redes distintas (.64 y .128): hace falta un router.

Machete:

  ip -br a · ip a show dev X · ip -4 -o addr · ip link · ip r · ip r get 1.1.1.1 · ip neigh
  ss -tln · ss -uln · ss -tlnp · ss -tn
  getent hosts N · resolvectl status / query N · dig N [+short] [MX] [@servidor]
  curl URL · curl -o f URL · curl -I · curl -s -o /dev/null -w '%{http_code}' · curl -v
  /etc/hosts · /etc/resolv.conf · /etc/nsswitch.conf · /etc/services · /etc/netplan/
  sudo ip addr add/del IP/P dev X · ip link set X up · ip route add … via …
  sudo netplan try / apply · sudo hostnamectl set-hostname N

Dónde leerlo:

  man ip-address · man ip-route · man ip-link    (man ip, para el resumen)
  man ss          →  /-l   /-t   /-p
  man curl        →  /-o, --output   /-w, --write-out   /-I, --head
  man dig · man resolvectl · man 5 hosts · man 5 resolv.conf · man netplan

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    printf '<h1>Servidor de práctica del Aula</h1>\n' > index.html
    printf 'clave-del-aula-7731\n' > clave.txt
}

_dev_def() { ip -4 route show default 2>/dev/null | awk '{for (i = 1; i < NF; i++) if ($i == "dev") {print $(i+1); exit}}'; }
_ip_def() { ip -4 -o addr show dev "$(_dev_def)" 2>/dev/null | awk '{print $4}' | cut -d/ -f1 | head -n1; }
_escucha() { ss -Htln 2>/dev/null | awk '{print $4}' | grep -qE "[:.]$1\$"; }

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="las interfaces y sus direcciones, en corto y en largo"
DEMO_CMD[1]='ip -br a
ip -4 -o addr
ip link show lo'
DEMO_TXT[1]="ip -br a: una línea por interfaz, con su estado (UP, DOWN, UNKNOWN para lo) y sus
direcciones con prefijo. ip -4 -o addr: solo IPv4, una por línea (cómodo para awk). ip link:
la interfaz misma, sin direcciones (su dirección física, MAC, y si está up)."

DEMO_TIT[2]="por dentro: ip route, la ruta por defecto, y qué ruta usaría para un destino"
DEMO_CMD[2]='ip route
ip route get 1.1.1.1
ip route get 127.0.0.1'
DEMO_TXT[2]="La línea default via X es la puerta de enlace: todo lo que no es de una red conocida va
ahí. Las otras líneas son las redes 'pegadas' a cada interfaz. ip route get responde qué
haría el kernel con un destino: por qué interfaz, por qué router y con qué IP de origen."

DEMO_TIT[3]="/etc/hosts, resolv.conf y getent"
DEMO_CMD[3]='grep -v "^#" /etc/hosts | grep .
grep -E "^(nameserver|search)" /etc/resolv.conf
grep "^hosts:" /etc/nsswitch.conf
getent hosts localhost'
DEMO_TXT[3]="/etc/hosts tiene la tabla a mano (localhost, el nombre de la máquina). resolv.conf dice a
qué DNS preguntar. nsswitch.conf, en qué orden: 'files dns' es primero /etc/hosts. getent
siguió ese camino y resolvió localhost desde el archivo, sin tocar la red."

DEMO_TIT[4]="por dentro: un servidor de prueba, ss y curl"
DEMO_UNO[4]=1
DEMO_CMD[4]='python3 -m http.server 8099 --bind 127.0.0.1 >/dev/null 2>&1 & s=$!
sleep 1
ss -tln | grep -E "State|:8099"
curl -s http://127.0.0.1:8099/clave.txt
curl -s -o /dev/null -w "código: %{http_code}\n" http://127.0.0.1:8099/no-existe
kill $s'
DEMO_TXT[4]="python3 levantó un servidor web que sirve esta carpeta en 127.0.0.1:8099. ss lo mostró
escuchando (LISTEN). curl bajó un archivo, y para una ruta que no existe el servidor
contestó 404. Al terminar el proceso, el puerto se cerró."

DEMO_TIT[5]="lo que diría el simulador con unos comandos de ip"
DEMO_UNO[5]=1
DEMO_CMD[5]='printf "sudo ip addr add 10.20.30.40/24 dev eth9\nsudo ip link set eth9 up\n" > prueba.sh
cat prueba.sh
ip() { echo "  ip recibió: $*"; }; sudo() { "$@"; }; source prueba.sh'
DEMO_TXT[5]="Con ip y sudo reemplazados por grabadoras, no se tocó la red: solo se anotaron los
argumentos. Así revisa el Aula el último paso. En una máquina de verdad (con root), eso le
pondría una dirección a eth9 hasta el próximo reinicio."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=respuesta
PASO_TXT[1]="¿Qué dirección IPv4 tiene la interfaz de loopback (lo)?"
PASO_RESP[1]='127.0.0.1|127.0.0.1/8'
PASO_AYUDA[1]="ip te muestra las direcciones de cada interfaz."
PASO_AYUDA2[1]="ip -br a da una línea por interfaz: nombre, estado y direcciones con su prefijo. La de
lo es la de la máquina hablando consigo misma."
PASO_SOL[1]='echo 127.0.0.1'
PASO_OK[1]="127.0.0.1 (con /8: todo 127.x.x.x es loopback). Nunca sale de la máquina.
Un servicio que escucha solo ahí no se ve desde la red: es lo que querés para una base de
datos que solo usa esta misma máquina."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="¿Cuál es la puerta de enlace (el router por defecto) de esta máquina?"
PASO_RESP[2]='@r=($(ip -4 route show default)); echo ${r[2]}'
PASO_AYUDA[2]="Es la ruta 'por defecto'."
PASO_AYUDA2[2]="ip route muestra la tabla de rutas. La línea que empieza con default dice 'default via
IP dev INTERFAZ': esa IP es la puerta de enlace."
PASO_SOL[2]="ip -4 route show default | awk '{print \$3}'"
PASO_OK[2]="Todo lo que no es de tu red va a esa IP, y ella lo reenvía.
Si no hay línea default, solo te podés hablar con tu propia red: es el primer sospechoso
cuando 'no hay internet'. ping -c1 a esa IP prueba el primer salto."

PASO_TXT[3]="Guardá en mi-ip.txt tu dirección IPv4 principal (la de la interfaz de la ruta por
defecto), sin el /prefijo."
PASO_AYUDA[3]="Primero, qué interfaz usa la ruta por defecto; después, la dirección de esa interfaz."
PASO_AYUDA2[3]="La ruta default dice dev INTERFAZ. ip -4 -o addr show dev INTERFAZ da una línea con
'inet IP/PREFIJO'. Con awk tomás ese campo y con cut -d/ -f1 sacás el prefijo."
PASO_SOL[3]="ip -4 -o addr show dev \$(ip -4 route show default | awk '{print \$5}') | awk '{print \$4}' | cut -d/ -f1 > mi-ip.txt"
PASO_OK[3]="Esa es la dirección con la que esta máquina habla en su red.
ip route get 1.1.1.1 también la muestra (después de src): es la que usaría para salir.
Si es privada (10.x, 172.16-31.x, 192.168.x), en internet te ven con la del router."
verificar_3() { check_eq "mi-ip.txt tiene tu IPv4 principal" "$(_ip_def)" "$(head -n1 mi-ip.txt 2>/dev/null | tr -d ' \r')"; }

PASO_TIPO[4]=respuesta
PASO_TXT[4]="Pensalo: con la dirección 192.168.40.131/24, ¿cuál es la dirección de la RED?"
PASO_RESP[4]='192.168.40.0|192.168.40.0/24'
PASO_AYUDA[4]="/24: los primeros 24 bits (tres números) son la red."
PASO_AYUDA2[4]="Con /24 los tres primeros números son la red y el último, la máquina. La dirección de la
red es la que tiene la parte de máquina en cero."
PASO_SOL[4]='echo 192.168.40.0'
PASO_OK[4]="192.168.40.0: la red. Las máquinas van de .1 a .254, y .255 es broadcast.
Todas las que empiezan con 192.168.40 se hablan directo; para el resto, el router.
ip route lo muestra: la línea '192.168.40.0/24 dev …' es tu red."

PASO_TIPO[5]=respuesta
PASO_TXT[5]="Y con 10.1.1.77/26: ¿cuál es la dirección de la red? (pista: /26 deja 6 bits de máquina)"
PASO_RESP[5]='10.1.1.64|10.1.1.64/26'
PASO_AYUDA[5]="6 bits de máquina = bloques de 64 direcciones. ¿En qué bloque cae el 77?"
PASO_AYUDA2[5]="Con /26, las redes empiezan en múltiplos de 64: .0, .64, .128, .192. El 77 está entre 64
y 127, así que su red empieza en…"
PASO_SOL[5]='echo 10.1.1.64'
PASO_OK[5]="10.1.1.64: va de .64 a .127 (broadcast) y las máquinas son .65 a .126 (62).
La cuenta siempre es la misma: 2^(32 - prefijo) direcciones por bloque; la red es el
múltiplo del bloque que queda justo abajo.
10.1.1.130/26 estaría en OTRA red (.128): para hablarse necesitarían un router."

PASO_TIPO[6]=respuesta
PASO_TXT[6]="¿Qué servidor DNS usa este sistema según /etc/resolv.conf?"
PASO_RESP[6]='@mapfile -t a < <(grep -m1 "^nameserver" /etc/resolv.conf); x=${a[0]#nameserver}; echo $x'
PASO_AYUDA[6]="Es la línea nameserver."
PASO_AYUDA2[6]="resolv.conf dice a qué servidor preguntar los nombres. En Ubuntu suele ser 127.0.0.53
(systemd-resolved, un intermediario local); en WSL, uno que arma Windows."
PASO_SOL[6]="grep -m1 '^nameserver' /etc/resolv.conf | awk '{print \$2}'"
PASO_OK[6]="Si es 127.0.0.53, es systemd-resolved: los DNS de verdad los ves con resolvectl status.
Si los nombres no resuelven pero la red anda, mirá esto primero.
/etc/hosts gana sobre DNS: una línea ahí 'tapa' lo que diga el DNS."

PASO_TXT[7]="Levantá un servidor web de prueba que sirva ESTA carpeta en 127.0.0.1, puerto 8088, en
segundo plano."
PASO_AYUDA[7]="python3 trae un servidor web en el módulo http.server; con & queda en segundo plano."
PASO_AYUDA2[7]="python3 -m http.server PUERTO sirve la carpeta actual. Con --bind 127.0.0.1 escucha solo
en loopback (nadie de afuera lo ve). Redirigí su salida para que no te llene la terminal:
python3 -m http.server 8088 --bind 127.0.0.1 >/dev/null 2>&1 &"
PASO_SOL[7]='python3 -m http.server 8088 --bind 127.0.0.1 >/dev/null 2>&1 & sleep 1'
PASO_RC_LIBRE[7]=1
PASO_OK[7]="Hay un programa escuchando en 127.0.0.1:8088 (TCP).
Es un servicio como cualquier otro: un proceso con un puerto abierto. Con --bind 0.0.0.0
se vería desde otras máquinas (si el firewall deja).
Si el puerto estaba ocupado, python3 dice 'Address already in use': elegí otro."
verificar_7() { if _escucha 8088; then pass "algo escucha en el puerto 8088"; else fail "algo escucha en el puerto 8088" "un servidor en 127.0.0.1:8088" "nadie escucha ahí"; fi; }

PASO_TXT[8]="Guardá en puertos.txt los números de puerto TCP que están escuchando en esta máquina (solo
los números, sin repetir, ordenados de menor a mayor)."
PASO_AYUDA[8]="ss muestra los que escuchan; después hay que recortar el número y ordenar."
PASO_AYUDA2[8]="ss -tln: TCP, escuchando, en números. La cuarta columna es DIRECCIÓN:PUERTO (también
[::]:22). Con -H no imprime el título; con awk tomás la columna; con sed 's/.*://' te quedás
con el puerto; sort -un ordena como números y saca repetidos."
PASO_SOL[8]="ss -Htln | awk '{print \$4}' | sed 's/.*://' | sort -un > puertos.txt"
PASO_OK[8]="Ahí está el 8088 de tu servidor, y los de los servicios de la máquina (53 de DNS local,
22 si hay ssh…).
Con ss -tlnp verías también qué programa tiene cada uno (los de otros usuarios, con sudo).
Un puerto que no esperabas escuchando es lo primero que mira una auditoría de seguridad."
verificar_8() { check_conjunto "puertos.txt tiene los puertos TCP que escuchan" puertos.txt "$(ss -Htln 2>/dev/null | awk '{print $4}' | sed 's/.*://' | sort -un)"; }

PASO_TXT[9]="Con curl, bajá el archivo clave.txt de tu servidor a la carpeta descargas/ (creala), con
el mismo nombre."
PASO_AYUDA[9]="curl con una URL de tu servidor, y una opción para guardar en un archivo."
PASO_AYUDA2[9]="La URL es http://127.0.0.1:8088/clave.txt. curl -o RUTA guarda en ese archivo (-O lo
guardaría con el nombre de la URL, en la carpeta actual). Algo así:
mkdir -p descargas && curl -s -o descargas/clave.txt http://127.0.0.1:8088/clave.txt"
PASO_SOL[9]='mkdir -p descargas && curl -s -o descargas/clave.txt http://127.0.0.1:8088/clave.txt'
PASO_OK[9]="descargas/clave.txt llegó por la red (aunque sea la misma máquina): pasó por TCP, por el
puerto 8088, y el servidor lo leyó de esta carpeta.
Con curl -s no muestra la barra de progreso; con -v ves todo el diálogo HTTP.
Es la forma de probar un servicio web desde la terminal, sin navegador."
verificar_9() { check_eq "descargas/clave.txt es el archivo del servidor" "clave-del-aula-7731" "$(head -n1 descargas/clave.txt 2>/dev/null)"; }

PASO_TIPO[10]=respuesta
PASO_TXT[10]="¿Qué código HTTP devuelve tu servidor si le pedís /no-existe.txt?"
PASO_RESP[10]='404|404 not found|not found'
PASO_AYUDA[10]="curl puede mostrarte solo el código, o los encabezados."
PASO_AYUDA2[10]="curl -I URL muestra solo los encabezados (la primera línea tiene el código). curl -s -o
/dev/null -w '%{http_code}' URL imprime solo el número."
PASO_SOL[10]="curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8088/no-existe.txt"
PASO_OK[10]="404: el servidor anda y te contestó, pero ese archivo no existe.
Distinto de 'Connection refused' (no hay nadie en el puerto) o de un timeout (no llegás).
200 es bien, 301/302 te manda a otro lado, 403 prohibido, 500 el servidor falló."

PASO_TXT[11]="Apagá tu servidor de prueba (que el puerto 8088 deje de escuchar)."
PASO_AYUDA[11]="Es un proceso: terminalo como en la lección de procesos."
PASO_AYUDA2[11]="Si sigue siendo un trabajo de esta terminal: kill %1 (o el número que diga jobs).
Si no: pkill -f 'http.server 8088' busca en la línea de comando (-f) y le manda TERM."
PASO_SOL[11]="pkill -f 'http.server 8088'; sleep 0.5"
PASO_OK[11]="El proceso terminó y el puerto se cerró: ss -tln ya no lo muestra.
Un curl a esa dirección ahora daría 'Connection refused': nadie escucha.
Apagar un servicio es eso: que su proceso suelte el puerto."
verificar_11() { if _escucha 8088; then fail "nadie escucha en el 8088" "el puerto cerrado" "sigue abierto"; else pass "nadie escucha en el 8088"; fi; }

PASO_TXT[12]="Para el día que tengas root: escribí en red.sh (con sudo) los comandos TEMPORALES para
ponerle la dirección 10.20.30.40/24 a la interfaz eth1 y levantarla. (Se revisa simulado.)"
PASO_AYUDA[12]="Dos comandos de ip: uno de address y uno de link."
PASO_AYUDA2[12]="ip addr add IP/PREFIJO dev INTERFAZ agrega la dirección; ip link set INTERFAZ up la
levanta. Uno por línea:
sudo ip addr add 10.20.30.40/24 dev eth1  /  sudo ip link set eth1 up"
PASO_SOL[12]="printf 'sudo ip addr add 10.20.30.40/24 dev eth1\nsudo ip link set eth1 up\n' > red.sh"
PASO_OK[12]="Con root, eso le pondría la dirección a eth1 hasta el próximo reinicio.
Para que quede, va en /etc/netplan/*.yaml (addresses: [10.20.30.40/24]) y sudo netplan try.
Sacarla: sudo ip addr del 10.20.30.40/24 dev eth1."
verificar_12() {
    [ -f red.sh ] || { fail "existe red.sh" "el script" "no existe"; return; }
    local c r dir=0 lev=0 l
    while IFS=$'\t' read -r c r; do
        l=" ${r//$'\t'/ } "
        [[ $l =~ \ (a|addr|address)\ add\ 10\.20\.30\.40/24\ .*dev\ eth1\  ]] && dir=1
        [[ $l =~ \ (l|link)\ set\ (dev\ )?eth1\ .*up\  ]] && lev=1
    done < <(simular red.sh ip)
    [ $dir = 1 ] && pass "le pone 10.20.30.40/24 a eth1" || fail "le pone 10.20.30.40/24 a eth1" "ip addr add 10.20.30.40/24 dev eth1" "no está"
    [ $lev = 1 ] && pass "levanta eth1" || fail "levanta eth1" "ip link set eth1 up" "no está"
}

cierre() {
    cat <<'EOF'
  1. ¿Cuáles son las cinco piezas para que un programa hable con otro? ¿En qué orden revisás?
  2. ¿Qué dice el /24 de 192.168.40.131/24? ¿Cómo calculás la red con un /26?
  3. ¿En qué orden se busca un nombre? ¿Por qué getent y dig pueden dar distinto?
  4. ¿Qué diferencia hay entre escuchar en 127.0.0.1 y en 0.0.0.0?
  5. ¿Qué diferencia hay entre ip addr add y netplan?
EOF
}
