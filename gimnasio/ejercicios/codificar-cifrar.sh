# Ejercicio del Gimnasio: codificar, ofuscar y cifrar: deshacer ROT13 y un corrimiento cualquiera (tr),
# leer la credencial de una cabecera Basic, sacar dos capas en el orden correcto y reconocer cuál es el
# único archivo protegido de verdad.
# De la lección cifrar (45). Pedido el 2026-12-27. Spoiler: contiene la solución.

ATOMO_ID="codificar-cifrar"
ATOMO_TITULO="binarios 3/3: codificado, ofuscado o cifrado"
ATOMO_ACTO="gim"
ATOMO_COMANDOS="tr base64 file xxd"
ATOMO_TIEMPO_BASE=480

# Archivos cifrados de verdad, con una clave que no está en ningún lado (hechos con gpg -c y openssl enc)
_GPG_B64="jA0ECQMKuVRqCp1ndKj/0loBJK85DFhABqZ7Z2a+GEDZzITLPZKlhloMrZvfENDn+yTI41sl2z6PvVcSxGuJ20hw/JE26et0slJvH1fF1Du+lfyobCgtoplCdIeMuaUAUX0IT/7DKPKSlhg="
_SSL_B64="U2FsdGVkX19YKJUgewcwoC03TFXXxoa6hWAjirBls/WL7RppzH+Tzj4E+rhpBL8SRT/UtA/W7++s3WVxRa0gmA=="
_GPG_ASC='-----BEGIN PGP MESSAGE-----

jA0ECQMKheBAptNWeZ7/0loBlAMOMuNoFCLSeq3ZsooYT7C/flH78VhJWYDcvcYG
TtcN4Ni8WwOqMimd6HODtDCaQCAag7kCgFSpOKzP2X+XlyB00PZu+OEepO6w1v4G
SuPIh1rsxSLi/dM=
=N27s
-----END PGP MESSAGE-----'

# _tabla N → DE = el abecedario corrido N lugares, para tr (N=3: D-ZA-Cd-za-c)
_tabla() {
    local M=ABCDEFGHIJKLMNOPQRSTUVWXYZ m=abcdefghijklmnopqrstuvwxyz
    DE="${M:$1:1}-ZA-${M:$(( $1 - 1 )):1}${m:$1:1}-za-${m:$(( $1 - 1 )):1}"
}
_rot() { tr 'A-Za-z' "$1"; }

plan() {
    local -a pool=(rot13 basic protegido cesar capas)
    case $NIVEL in
        0) TAREAS=(rot13 basic) ;;
        1) TAREAS=(basic protegido) ;;
        2) TAREAS=(cesar capas) ;;
        3) TAREAS=(protegido cesar capas) ;;
        *) tomar pool 3 TAREAS ;;
    esac
    ordenar_tareas rot13 basic protegido cesar capas

    local -a frase=("Nos vemos en el Puerto 8080" "La copia esta en el sotano, caja 14" "El turno noche no revisa los registros"
                    "Cambiar la clave del router antes del Lunes" "El pendrive quedo en el cajon 3")
    local -a f; tomar frase 3 f
    F_ROT=${f[0]}; F_CES=${f[1]}; F_CAP=${f[2]}

    # captura.txt: pedidos HTTP con Basic; desde el nivel 1 hay varios, y se pide el de una ruta
    local -a usu=(admin soporte backup lectura) pal=(Lince Dragon Kernel Tango Faro) ruta=(/admin /informes /estado /respaldos)
    local -a u p; tomar usu 3 u; tomar pal 3 p; barajar ruta
    local n i x; n=$(( NIVEL >= 1 ? 3 : 1 )); rnd "$n"; x=$R
    CAPT=""; CRED=""; RUTA=${ruta[x]}
    for (( i = 0; i < n; i++ )); do
        rnd_entre 100 999
        CAPT+="GET ${ruta[i]} HTTP/1.1"$'\n'"Host: intranet.ejemplo.test"$'\n'
        CAPT+="Authorization: Basic $(printf '%s:%s' "${u[i]}" "${p[i]}$R" | base64 -w0)"$'\n'"Accept: text/html"$'\n\n'
        (( i == x )) && CRED="${u[i]}:${p[i]}$R"
    done

    # secretos/: uno solo cifrado. Nombres neutros. Desde el nivel 3, un gzip (ilegible, pero sin clave) y el
    # cifrado puede venir como texto (PGP con cabecera)
    local -a nom=(uno dos tres cuatro) k
    if (( NIVEL >= 3 )); then elegir gpg ssl asc; k=("$E" b64 hex gz); else elegir gpg ssl; k=("$E" b64 rot hex); fi
    CIFR=$E; barajar k; CLASES=("${k[@]}")
    for i in 0 1 2 3; do [ "${CLASES[i]}" = "$CIFR" ] && PROT="${nom[i]}.dat"; done

    # mensaje.cesar: corrimiento N (3 en el nivel 2)
    if (( NIVEL >= 3 )); then rnd_entre 4 11; else R=3; fi; NCES=$R; _tabla "$NCES"; TCES=$DE
    local M=ABCDEFGHIJKLMNOPQRSTUVWXYZ; EJCES="la A pasó a ser ${M:NCES:1}, la B pasó a ser ${M:NCES+1:1}"

    # capas.txt: dos capas; desde el nivel 4 el orden no se dice
    ORDENC=b64rot; (( NIVEL >= 4 )) && { elegir b64rot rotb64; ORDENC=$E; }

    MUTANTE_APLICA=1
    VARIANTE="tareas: ${TAREAS[*]}"
    tiene protegido && VARIANTE+=" · el cifrado es $PROT ($CIFR)"
    tiene cesar && VARIANTE+=" · corrimiento $NCES"
    tiene capas && VARIANTE+=" · capas $ORDENC"
    return 0
}

generar() {
    local i; local -a nom=(uno dos tres cuatro)
    tiene rot13 && printf '%s\n' "$F_ROT" | _rot 'N-ZA-Mn-za-m' > secreto.rot13
    tiene basic && printf '%s' "$CAPT" > captura.txt
    if tiene protegido; then
        mkdir -p secretos
        for i in 0 1 2 3; do
            case ${CLASES[i]} in
                gpg) base64 -d <<< "$_GPG_B64" ;;
                ssl) base64 -d <<< "$_SSL_B64" ;;
                asc) printf '%s\n' "$_GPG_ASC" ;;
                b64) printf 'lista de claves viejas: pedirla en mesa de ayuda, interno 204\n' | base64 ;;
                hex) printf 'el informe final esta en la carpeta de auditoria\n' | xxd -p ;;
                rot) printf 'La clave del wifi esta pegada en la heladera\n' | _rot 'N-ZA-Mn-za-m' ;;
                gz)  printf 'sueldos de diciembre: ver planilla\n' | gzip -n ;;
            esac > "secretos/${nom[i]}.dat"
        done
    fi
    tiene cesar && printf '%s\n' "$F_CES" | _rot "$TCES" > mensaje.cesar
    if tiene capas; then
        if [ "$ORDENC" = b64rot ]; then printf '%s\n' "$F_CAP" | base64 | _rot 'N-ZA-Mn-za-m' > capas.txt
        else printf '%s\n' "$F_CAP" | _rot 'N-ZA-Mn-za-m' | base64 > capas.txt; fi
    fi
    return 0
}

consigna() {
    local t k=1
    for t in "${TAREAS[@]}"; do
        case $t in
            rot13)   echo "$k. secreto.rot13 tiene cada letra corrida 13 lugares. Guardá el texto original en secreto.txt." ;;
            basic)   echo "$k. captura.txt es tráfico HTTP sin cifrar. Escribí en credencial.txt el usuario y la contraseña que"
                     if (( NIVEL >= 1 )); then echo "   viajaron en el pedido a $RUTA, así: usuario:contraseña"
                     else echo "   viajaron, así: usuario:contraseña"; fi ;;
            protegido) echo "$k. En secretos/ hay cuatro archivos que no se leen a simple vista, pero uno SOLO está protegido con una"
                     echo "   clave. Escribí su nombre en protegido.txt." ;;
            cesar)   echo "$k. mensaje.cesar tiene cada letra corrida $NCES lugares hacia adelante: $EJCES…"
                     echo "   (después de la Z sigue la A; las minúsculas, igual). Guardá el texto original en cesar.txt." ;;
            capas)   if [ "$NIVEL" -ge 4 ]; then
                         echo "$k. capas.txt es un texto al que le pusieron dos capas, base64 y ROT13, en un orden que no sabemos."
                         echo "   Sacalas y guardá el texto original en original.txt."
                     else
                         echo "$k. A capas.txt lo codificaron en base64, y al resultado le aplicaron ROT13. Guardá el texto original en"
                         echo "   original.txt."
                     fi ;;
        esac
        k=$(( k + 1 ))
    done
}

_hay() { [ -f "$2" ] || { fail "$1" "existe el archivo $2" "no existe"; return 1; }; }
_visible() { LC_ALL=C tr -cd ' -~\n' < "$1" | head -n 1 | cut -c1-60; }
_frase() {   # descripción archivo frase esperada
    _hay "$1" "$2" || return 0
    if [ "$(tr -d '\0\r' < "$2")" = "$3" ]; then pass "$1"
    else fail "$1" "una frase que se lee, entera" "$(_visible "$2")"; fi
}

verificar() {
    local t x d
    for t in "${TAREAS[@]}"; do
        case $t in
            rot13)   inciso "secreto.txt"; _frase "secreto.txt tiene el texto original" secreto.txt "$F_ROT" ;;
            cesar)   inciso "cesar.txt"; _frase "cesar.txt tiene el texto original" cesar.txt "$F_CES" ;;
            capas)   inciso "original.txt"; _frase "original.txt tiene el texto original" original.txt "$F_CAP" ;;
            basic)   d="credencial.txt tiene usuario:contraseña"; inciso "credencial.txt"; _hay "$d" credencial.txt || continue
                     if [ "$(tr -d ' \t\r\n\0' < credencial.txt)" = "$CRED" ]; then pass "$d"
                     else fail "$d" "una sola credencial legible, la del pedido" "$(_visible credencial.txt)"; fi ;;
            protegido) d="protegido.txt tiene el único cifrado"; inciso "protegido.txt"; _hay "$d" protegido.txt || continue
                     x=$(tr -d ' \t\r\n' < protegido.txt); x=${x#./}; x=${x#secretos/}
                     if [ "${x%.dat}" = "${PROT%.dat}" ]; then pass "$d"
                     else fail "$d" "un solo nombre: el que necesita una clave" "$(_visible protegido.txt)"; fi ;;
        esac
    done
}

_resolver_impl() {
    local roto=$1 t i; local -a nom=(uno dos tres cuatro)
    for t in "${TAREAS[@]}"; do
        if [ "$t" = "$roto" ]; then
            case $t.$(( SEMILLA % 2 )) in      # los errores típicos; la semilla elige cuál
                rot13.*)     tr 'a-z' 'n-za-m' < secreto.rot13 > secreto.txt ;;            # sin las mayúsculas
                basic.*)     grep Basic captura.txt > credencial.txt ;;                    # sin decodificar
                protegido.*) for i in 0 1 2 3; do [ "${CLASES[i]}" = b64 ] && echo "${nom[i]}.dat" > protegido.txt; done ;;
                cesar.*)     tr 'A-Za-z' "$TCES" < mensaje.cesar > cesar.txt ;;            # para el mismo lado
                capas.*)     tr 'A-Za-z' 'N-ZA-Mn-za-m' < capas.txt > original.txt ;;      # una sola capa
            esac
            continue
        fi
        case $t in
            rot13)     tr 'A-Za-z' 'N-ZA-Mn-za-m' < secreto.rot13 > secreto.txt ;;
            basic)     if (( NIVEL >= 1 )); then grep -A2 "^GET $RUTA " captura.txt; else cat captura.txt; fi \
                           | grep Basic | cut -d' ' -f3 | base64 -d > credencial.txt ;;
            protegido) echo "$PROT" > protegido.txt ;;
            cesar)     tr "$TCES" 'A-Za-z' < mensaje.cesar > cesar.txt ;;
            capas)     if [ "$ORDENC" = b64rot ]; then tr 'A-Za-z' 'N-ZA-Mn-za-m' < capas.txt | base64 -d > original.txt
                       else base64 -d capas.txt | tr 'A-Za-z' 'N-ZA-Mn-za-m' > original.txt; fi ;;
        esac
    done
    return 0
}
resolver() { _resolver_impl ""; }
mutante() { _resolver_impl "${TAREAS[0]}"; }

pista1() {
    echo "La pregunta de siempre: para volver atrás, ¿hace falta una CLAVE, o alcanza con conocer la regla?"
    tiene rot13 && echo "26 letras, corridas 13. ¿Qué pasa si las corrés otras 13? ¿Y te acordaste de las mayúsculas?"
    tiene basic && echo "¿En qué está escrita una credencial Basic? ¿Es una protección, o solo otra forma de escribirla?"
    tiene protegido && echo "Probá volver atrás cada uno. Si se abre sin pedirte nada, no estaba protegido. Y ojo: ilegible no es cifrado."
    tiene cesar && echo "13 es especial porque 13 + 13 = 26. Con otro número, repetirlo no vuelve: ¿para qué lado hay que ir?"
    tiene capas && echo "Es como sacarse ropa: ¿cuál fue la ÚLTIMA capa que pusieron? ¿Cuál se saca primero?"
    return 0
}

pista2() {
    echo "Dónde leer:"
    { tiene rot13 || tiene cesar || tiene capas; } && echo "  man tr       →  arriba de todo: dos conjuntos; cada carácter del primero pasa a ser el del segundo"
    { tiene basic || tiene capas || tiene protegido; } && echo "  man base64   →  /-d"
    tiene basic && (( NIVEL >= 1 )) && echo "  man grep     →  /-A        (las líneas que siguen a la que encontró)"
    tiene protegido && echo "  man file     →  y probalo con secretos/*; para los que son solo dígitos, man xxd → /-r"
    echo "  y la parte 3 de la serie: aula empezar cifrar"
    return 0
}

pista3() {
    echo "Del manual:"
    echo
    { tiene rot13 || tiene cesar || tiene capas; } && { man_extracto tr '^NAME' '^OPTIONS' 10; echo; }
    { tiene basic || tiene capas || tiene protegido; } && man_opcion base64 -d 3
    tiene basic && (( NIVEL >= 1 )) && man_opcion grep -A 5
    tiene protegido && man_opcion xxd -r 5
    { tiene rot13 || tiene capas; } && echo "  ROT13:   A-Z → N-ZA-M     a-z → n-za-m        (los dos juntos, en cada conjunto)"
    tiene cesar && echo "  Para correr 1 lugar:  tr 'A-Za-z' 'B-ZA-Ab-za-a'     y para volver:  tr 'B-ZA-Ab-za-a' 'A-Za-z'"
    tiene capas && echo "  Una capa por programa, y un pipe entre los dos. Si el orden está mal, base64 se queja o sale basura."
    return 0
}

solucion() {
    echo "Una solución (hay otras):"
    echo
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            rot13)   echo "  tr 'A-Za-z' 'N-ZA-Mn-za-m' < secreto.rot13 > secreto.txt"
                     echo "      # 13 + 13 = 26: la misma tabla ofusca y desofusca" ;;
            basic)   if (( NIVEL >= 1 )); then echo "  grep -A2 '^GET $RUTA ' captura.txt        # ese pedido y las 2 líneas que siguen"
                     else echo "  cat captura.txt                          # la línea Authorization: Basic …"; fi
                     echo "  printf '$(printf '%s' "$CRED" | base64 -w0)' | base64 -d > credencial.txt"
                     echo "      # Basic es base64 de usuario:contraseña. Sin HTTPS, la lee cualquiera que vea el tráfico" ;;
            protegido) echo "  file secretos/*                          # $PROT: el único que habla de PGP u openssl"
                     echo "  echo $PROT > protegido.txt"
                     echo "      # los otros se abren sin clave: base64 -d · xxd -r -p · $( (( NIVEL >= 3 )) && echo 'zcat o gunzip <' || echo "tr de ROT13")" ;;
            cesar)   echo "  tr '$TCES' 'A-Za-z' < mensaje.cesar > cesar.txt"
                     echo "      # los conjuntos al revés: ${TCES:0:1} vuelve a ser A. Con $NCES, repetir el mismo tr te aleja más" ;;
            capas)   if [ "$ORDENC" = b64rot ]; then
                         echo "  tr 'A-Za-z' 'N-ZA-Mn-za-m' < capas.txt | base64 -d > original.txt"
                         echo "      # la última capa fue ROT13: se saca primero"
                     else
                         echo "  base64 -d capas.txt | tr 'A-Za-z' 'N-ZA-Mn-za-m' > original.txt"
                         echo "      # la última capa fue base64: se saca primero"
                     fi ;;
        esac
    done
}

despues() {
    cat <<EOF
- Codificar (base64, hex): otra forma de escribir los mismos bytes. Regla pública, sin clave.
- Ofuscar (ROT13, corrimientos): una regla fija para que no se lea de un vistazo. Tampoco hay clave.
- Cifrar (gpg -c, openssl, HTTPS): hace falta una CLAVE para volver atrás. Es lo único que protege.
- Ilegible no quiere decir cifrado: un gzip tampoco se lee, y se abre sin pedir nada.
- tr 'A-Za-z' 'TABLA' corre las letras; para deshacerlo, los dos conjuntos al revés. Solo con 13 da lo mismo.
- Las capas se sacan al revés de como se pusieron.
- Basic NO viaja "en texto plano": viaja en base64, que para el que mira el tráfico es lo mismo.
- En una auditoría: "las claves están en base64" es un hallazgo (Anexo A 8.24, uso de criptografía), no un control.
Para explorar: man gpg → /--symmetric  (gpg -c archivo cifra con una contraseña; gpg -d lo abre)
  · un archivo de openssl empieza con Salted__ (en base64: U2FsdGVkX1…): miralo con xxd -l 16.
Variante: $VARIANTE
EOF
}

preguntas() {
    cat <<'EOF'
¿Por qué ROT13 se deshace con el mismo comando y un corrimiento de 3 no?
Un proveedor te dice que las contraseñas están "protegidas en base64". ¿Qué le contestás?
¿Por qué un .gz no está cifrado, aunque no se pueda leer?
¿Qué cambia con HTTPS en una autenticación Basic?
EOF
}
