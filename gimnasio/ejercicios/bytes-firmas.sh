# Ejercicio del Gimnasio: mirar los bytes de un archivo sospechoso: qué es de verdad (file), la firma
# (xxd -p -l 4), el texto escondido (strings), en qué posición está algo (la primera columna de xxd,
# -s) y volver de hexadecimal a bytes (xxd -r -p).
# De la lección bytes (43): en la bitácora la primera columna de xxd quedó como "valores nulos", y es
# la posición. Pedido el 2026-12-27. Spoiler: contiene la solución.

ATOMO_ID="bytes-firmas"
ATOMO_TITULO="binarios 1/3: qué es de verdad un archivo, byte por byte"
ATOMO_ACTO="gim"
ATOMO_COMANDOS="file xxd strings"
ATOMO_TIEMPO_BASE=480

_PNG_B64="iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg=="

# _ruido N → RU = N bytes que no son texto, escritos como escapes \xHH (nada imprimible, ni tab ni \n).
# Va con una tabla y RANDOM directo (solo desde plan): son más de mil bytes, y rnd uno por uno tardaba.
_TAB=(); for (( _i = 1; _i < 255; _i++ )); do
    (( _i <= 8 || _i >= 128 )) || continue
    printf -v _h '\\x%02x' "$_i"; _TAB+=("$_h")
done
_ruido() { local i; RU=""; for (( i = 0; i < $1; i++ )); do RU+=${_TAB[RANDOM % ${#_TAB[@]}]}; done; }

plan() {
    local -a pool=(tipo firma texto fila desde volver mienten)
    case $NIVEL in
        0) TAREAS=(tipo firma) ;;
        1) TAREAS=(texto fila) ;;
        2) TAREAS=(desde volver) ;;
        3) TAREAS=(mienten texto desde) ;;
        *) tomar pool 3 TAREAS ;;
    esac
    ordenar_tareas tipo mienten firma texto fila desde volver

    # adjuntos/: un tipo real por archivo. Uno solo es un programa, y su nombre siempre miente.
    # Desde el nivel 3 hay un .txt honesto que se llama ELF-…: un grep sobre la salida de file cae ahí.
    local -a base=(factura informe foto logo recibo contrato planilla) ext=(pdf png jpg gz) b
    tomar base 6 b; barajar ext
    local -a honestos=(png jpg pdf gz); barajar honestos
    ARCH=(); TIPOS=(); MIENTEN=""
    local i x h
    ARCH+=("${b[0]}.${ext[0]}"); TIPOS+=(elf)
    ARCH+=("${b[1]}.${honestos[0]}"); TIPOS+=("${honestos[0]}")
    ARCH+=("${b[2]}.${honestos[1]}"); TIPOS+=("${honestos[1]}")
    ARCH+=("${b[3]}.${honestos[2]}"); TIPOS+=("${honestos[3]}")        # miente
    ARCH+=("${b[4]}.txt"); elegir png gz pdf; TIPOS+=("$E")              # miente
    if (( NIVEL >= 3 )); then ARCH+=("ELF-notas.txt"); else ARCH+=("${b[5]}.txt"); fi; TIPOS+=(txt)
    EJEC=${ARCH[0]}
    for i in "${!ARCH[@]}"; do
        x=${ARCH[i]##*.}; [ "$x" = "${TIPOS[i]}" ] || MIENTEN+="${ARCH[i]}"$'\n'
    done
    rnd_entre 1 4; FIRMA_DE=${ARCH[$R]}
    case ${TIPOS[$R]} in png) FIRMA=89504e47 ;; jpg) FIRMA=ffd8ffe0 ;; pdf) FIRMA=25504446 ;; gz) FIRMA=1f8b0800 ;; esac

    # muestra.bin: un binario con la dirección a la que se conecta (desde el nivel 3, con otra inocente)
    elegir gate.php panel/in.php up/x.php; local ruta=$E
    rnd_entre 2 250; URL="http://203.0.113.$R/$ruta"   # 203.0.113.0/24: IPs de documentación, de nadie
    rnd_entre 1 9; VER="version 2.$R"
    _ruido 180; M1=$RU; _ruido 90; M2=$RU; _ruido 120; M3=$RU; _ruido 60; M4=$RU

    # disco.bin: una marca de texto que arranca justo al principio de una fila de xxd
    elegir CASO-NORTE CASO-LINCE CASO-PUMA CASO-FARO; MARCA=$E
    rnd_entre 18 60; POS=$(( R * 16 )); printf -v POSHEX '%x' "$POS"
    _ruido "$POS"; D1=$RU; _ruido 200; D2=$RU

    # volcado.bin: 4 bytes en una posición que NO es el principio de una fila
    VOL=(); for (( i = 0; i < 160; i++ )); do VOL+=($(( RANDOM % 240 + 16 ))); done
    rnd_entre 2 7; x=$R; rnd_entre 3 12; DESDE=$(( x * 16 + R ))
    VOL[DESDE-1]=17; VOL[DESDE]=222; rnd_entre 160 199; VOL[DESDE+1]=$R; VOL[DESDE+2]=190; VOL[DESDE+3]=239; VOL[DESDE+4]=34
    MARCA4=""; for i in 0 1 2 3; do printf -v h '%02x' "${VOL[DESDE+i]}"; MARCA4+=$h; done
    DESDE_H=$DESDE; DESDETXT="$DESDE (en decimal)"
    (( NIVEL >= 3 )) && { printf -v DESDE_H '0x%x' "$DESDE"; DESDETXT="$DESDE_H (el 0x avisa que está en hexadecimal)"; }

    # evidencia.hex: un texto pasado a hexadecimal; desde el nivel 4, además comprimido
    elegir "El técnico cambió la clave el viernes a la noche." "La copia salió por la impresora de recepción." \
           "El acceso lo pidió alguien que ya no trabaja acá."
    rnd_entre 1000 9999; EVID="Acta $R"$'\n'"$E"$'\n'"Firma: el auditor de turno."
    COMPR=$(( NIVEL >= 4 ? 1 : 0 ))

    MUTANTE_APLICA=1
    VARIANTE="tareas: ${TAREAS[*]}"
    { tiene tipo || tiene mienten; } && VARIANTE+=" · el programa es $EJEC"
    tiene desde && VARIANTE+=" · posición $DESDE_H"
    tiene volver && (( COMPR )) && VARIANTE+=" · evidencia comprimida"
    return 0
}

_bytes_de() {   # tipo → los bytes de un archivo de ese tipo
    case $1 in
        elf) printf '\x7fELF\x02\x01\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x02\x00\x3e\x00\x01\x00\x00\x00'; head -c 100 /dev/zero ;;
        png) base64 -d <<< "$_PNG_B64" ;;
        jpg) printf '\xff\xd8\xff\xe0\x00\x10JFIF\x00\x01\x01\x00\x00\x01\x00\x01\x00\x00\xff\xd9' ;;
        pdf) printf '%%PDF-1.4\n%% documento de una hoja\n' ;;
        gz)  printf 'planilla de turnos\n' | gzip -n ;;
        txt) printf 'pendiente: preguntar por el programa nuevo\n' ;;
    esac
}

generar() {
    local i v
    if tiene tipo || tiene mienten || tiene firma; then
        mkdir -p adjuntos
        for i in "${!ARCH[@]}"; do _bytes_de "${TIPOS[i]}" > "adjuntos/${ARCH[i]}"; done
    fi
    if tiene texto; then
        { printf "$M1"; printf '\0%s\0' "$VER"; printf "$M2"
          (( NIVEL >= 3 )) && printf '\0http://www.w3.org/2000/svg\0'
          printf "$M3"; printf '\0%s\0' "$URL"; printf "$M4"; } > muestra.bin
    fi
    tiene fila && { printf "$D1"; printf '%s\0' "$MARCA"; printf "$D2"; } > disco.bin
    tiene desde && { for v in "${VOL[@]}"; do printf -v i '\\x%02x' "$v"; printf "$i"; done; } > volcado.bin
    if tiene volver; then
        if (( COMPR )); then printf '%s\n' "$EVID" | gzip -n | xxd -p > evidencia.hex
        else printf '%s\n' "$EVID" | xxd -p > evidencia.hex; fi
    fi
    return 0
}

consigna() {
    echo "Te pasaron unos archivos sospechosos para mirar. No confíes en los nombres."
    echo
    local t k=1
    for t in "${TAREAS[@]}"; do
        case $t in
            tipo)    echo "$k. Uno de los archivos de adjuntos/ es en realidad un PROGRAMA de Linux. Escribí su nombre en"
                     echo "   programa.txt (solo el nombre)." ;;
            mienten) echo "$k. Guardá en mienten.txt los archivos de adjuntos/ cuya extensión NO coincide con lo que son, un"
                     echo "   nombre por línea. (Extensiones: pdf, png, jpg, txt, y gz para gzip.)" ;;
            firma)   echo "$k. Escribí en firma.txt los primeros 4 bytes de adjuntos/$FIRMA_DE en hexadecimal: 8 caracteres,"
                     echo "   en minúsculas y sin espacios (como 0a1b2c3d)." ;;
            texto)   if (( NIVEL >= 3 )); then
                         echo "$k. muestra.bin es un binario con dos direcciones http escondidas. Escribí en url.txt la que apunta"
                         echo "   a una IP (la dirección completa y nada más)."
                     else
                         echo "$k. muestra.bin es un binario con una dirección http escondida. Escribila en url.txt (la dirección"
                         echo "   completa y nada más)."
                     fi ;;
            fila)    echo "$k. En disco.bin está el texto $MARCA. ¿En qué posición del archivo empieza? Escribila en"
                     echo "   posicion.txt, en hexadecimal." ;;
            desde)   echo "$k. Escribí en marca.txt los 4 bytes de volcado.bin que empiezan en la posición"
                     echo "   $DESDETXT, en hexadecimal, en minúsculas y sin espacios."
                     echo "   (El primer byte del archivo es la posición 0.)" ;;
            volver)  if (( COMPR )); then
                         echo "$k. evidencia.hex es un archivo que alguien pasó a hexadecimal. El original estaba comprimido."
                         echo "   Guardá en evidencia.txt el texto que tenía adentro."
                     else
                         echo "$k. evidencia.hex es un archivo de texto que alguien pasó a hexadecimal. Reconstruí el original en"
                         echo "   evidencia.txt."
                     fi ;;
        esac
        k=$(( k + 1 ))
    done
}

_una() { tr -d ' \t\r\n\0' < "$1" 2>/dev/null; }
_visible() { LC_ALL=C tr -cd ' -~\n' < "$1" | head -n 1 | cut -c1-60; }
_hay() { [ -f "$2" ] || { fail "$1" "existe el archivo $2" "no existe"; return 1; }; }

verificar() {
    local t x d
    for t in "${TAREAS[@]}"; do
        case $t in
            tipo)    d="programa.txt tiene el nombre del programa"; inciso "programa.txt"; _hay "$d" programa.txt || continue
                     x=$(_una programa.txt); x=${x#./}
                     if [ "${x#adjuntos/}" = "$EJEC" ]; then pass "$d"
                     else fail "$d" "un solo nombre: el del programa" "$(grep -ac '' programa.txt) línea(s): $(_visible programa.txt)"; fi ;;
            mienten) d="mienten.txt tiene los que mienten"; inciso "mienten.txt"; _hay "$d" mienten.txt || continue
                     check_conjunto_txt "$d" "$(sed 's#^[[:space:]]*##; s#^\./##; s#^adjuntos/##' mienten.txt)" "$MIENTEN" ;;
            firma)   d="firma.txt tiene los 4 primeros bytes"; inciso "firma.txt"; _hay "$d" firma.txt || continue
                     x=$(_una firma.txt)
                     if [ "$x" = "$FIRMA" ]; then pass "$d"
                     else fail "$d" "8 caracteres hexadecimales, y nada más" "${#x} caracteres: ${x:0:40}"; fi ;;
            texto)   d="url.txt tiene la dirección"; inciso "url.txt"; _hay "$d" url.txt || continue
                     if [ "$(_una url.txt)" = "$URL" ]; then pass "$d"
                     else fail "$d" "una sola dirección, completa" "$(grep -ac '' url.txt) línea(s): $(_visible url.txt)"; fi ;;
            fila)    d="posicion.txt tiene la posición de $MARCA"; inciso "posicion.txt"; _hay "$d" posicion.txt || continue
                     x=$(_una posicion.txt | tr 'A-F' 'a-f' | sed -E 's/:$//; s/^0x//; s/^0+//')
                     if [ "$x" = "$POSHEX" ]; then pass "$d"
                     elif [ "$x" = "$POS" ]; then fail "$d" "la posición en hexadecimal" "$x: es la posición, pero en decimal"
                     else fail "$d" "un número hexadecimal: la posición donde empieza" "${x:0:50}"; fi ;;
            desde)   d="marca.txt tiene los 4 bytes de esa posición"; inciso "marca.txt"; _hay "$d" marca.txt || continue
                     x=$(_una marca.txt)
                     if [ "$x" = "$MARCA4" ]; then pass "$d"
                     else fail "$d" "8 caracteres hexadecimales: los de la posición pedida" "${#x} caracteres: ${x:0:40}"; fi ;;
            volver)  d="evidencia.txt tiene el texto original"; inciso "evidencia.txt"; _hay "$d" evidencia.txt || continue
                     if grep -aq '^Acta ' evidencia.txt; then check_contenido "$d" evidencia.txt "$EVID"$'\n'
                     else fail "$d" "un texto que se lee" "$(file -b evidencia.txt | cut -c1-60)"; fi ;;
        esac
    done
}

_resolver_impl() {
    local roto=$1 t
    for t in "${TAREAS[@]}"; do
        if [ "$t" = "$roto" ]; then
            case $t.$(( SEMILLA % 2 )) in      # los errores típicos; la semilla elige cuál
                tipo.*)     echo "${ARCH[1]}" > programa.txt ;;
                mienten.*)  echo "$EJEC" > mienten.txt ;;                              # solo el programa
                firma.0)    xxd -l 4 "adjuntos/$FIRMA_DE" > firma.txt ;;               # sin -p
                firma.1)    xxd -p "adjuntos/$FIRMA_DE" > firma.txt ;;                 # sin -l
                texto.*)    strings muestra.bin > url.txt ;;                           # todo el texto
                fila.*)     xxd disco.bin | grep "$MARCA" > posicion.txt ;;            # la fila entera
                desde.0)    xxd -p -l 4 volcado.bin > marca.txt ;;                     # desde el principio
                desde.1)    xxd -p -s $(( DESDE + 1 )) -l 4 volcado.bin > marca.txt ;; # corrido uno
                volver.0)   xxd -r evidencia.hex 2>/dev/null > evidencia.txt ;;        # sin -p
                volver.1)   xxd -p evidencia.hex > evidencia.txt ;;                    # una vuelta más
            esac
            continue
        fi
        case $t in
            tipo)    file adjuntos/* | grep ': *ELF' | cut -d: -f1 | cut -d/ -f2 > programa.txt ;;
            mienten) printf '%s' "$MIENTEN" > mienten.txt ;;
            firma)   xxd -p -l 4 "adjuntos/$FIRMA_DE" > firma.txt ;;
            texto)   strings muestra.bin | grep -E '^http://[0-9]' > url.txt ;;
            fila)    xxd disco.bin | grep "$MARCA" | cut -d: -f1 > posicion.txt ;;
            desde)   xxd -p -s "$DESDE" -l 4 volcado.bin > marca.txt ;;
            volver)  if (( COMPR )); then xxd -r -p evidencia.hex | gunzip > evidencia.txt
                     else xxd -r -p evidencia.hex > evidencia.txt; fi ;;
        esac
    done
    return 0
}
resolver() { _resolver_impl ""; }
mutante() { _resolver_impl "${TAREAS[0]}"; }

pista1() {
    echo "El nombre lo escribe cualquiera. Lo que un archivo ES está en sus bytes."
    { tiene tipo || tiene mienten; } && echo "¿Qué herramienta mira los primeros bytes y te dice qué es? ¿Puede mirar varios archivos de una vez?"
    tiene mienten && echo "Compará dos cosas por renglón: lo que dice el nombre y lo que dicen los bytes."
    tiene firma && echo "Querés solo los dígitos: sin la posición de adelante ni el texto de atrás. ¿Y cuántos bytes?"
    tiene texto && echo "¿Cómo sacás solo lo legible de un binario? De eso, ¿qué renglón te interesa?"
    tiene fila && echo "Cuando ves los bytes en filas, hay tres columnas. ¿Qué te dice la PRIMERA?"
    tiene desde && echo "En lugar de mirar desde el principio, ¿se puede saltear una cantidad de bytes?"
    tiene volver && echo "Hay camino de vuelta. Mirá evidencia.hex: ¿trae posiciones adelante, o son solo dígitos?"
    return 0
}

pista2() {
    echo "Dónde leer:"
    { tiene tipo || tiene mienten; } && echo "  man file     →  /-b        (y probalo con adjuntos/*)"
    { tiene firma || tiene desde; } && echo "  man xxd      →  /-p   y  /-l      (solo los dígitos · cuántos bytes)"
    tiene desde && echo "  man xxd      →  /-s        (seek: desde dónde)"
    tiene volver && echo "  man xxd      →  /-r        (y leé qué dice de combinarla con -p)"
    tiene texto && echo "  man strings  →  /-n        (y un filtro después)"
    tiene fila && echo "  la salida de xxd sin opciones: posición, bytes, texto"
    echo "  y la parte 1 de la serie: aula empezar bytes (la teoría 2 dibuja las columnas de xxd)."
    return 0
}

pista3() {
    echo "Del manual:"
    echo
    { tiene tipo || tiene mienten; } && { man_extracto file '^DESCRIPTION' '^ {5,7}The second test' 8; echo; }
    { tiene firma || tiene desde; } && { man_opcion xxd -p 4; man_opcion xxd -l 4; }
    tiene desde && man_opcion xxd -s 5
    tiene volver && man_opcion xxd -r 5
    tiene texto && { man_extracto strings '^DESCRIPTION' '^OPTIONS' 10; echo; }
    { tiene fila || tiene desde; } && echo "  Las columnas de xxd:   posición (hex): los bytes, de a 16   los mismos bytes como texto"
    tiene desde && echo "  La forma:  xxd -p -s DESDE -l CUÁNTOS archivo      (DESDE puede ir en decimal o como 0x…)"
    tiene volver && (( COMPR )) && echo "  Lo que sale de xxd -r -p son bytes comprimidos: pueden seguir por un pipe a otro programa."
    return 0
}

solucion() {
    echo "Una solución (hay otras):"
    echo
    local t
    for t in "${TAREAS[@]}"; do
        case $t in
            tipo)    echo "  file adjuntos/*                 # mirás cuál dice ELF"
                     echo "  echo $EJEC > programa.txt"
                     (( NIVEL >= 3 )) && echo "      # ojo con  file adjuntos/* | grep ELF : también trae ELF-notas.txt, por el NOMBRE" ;;
            mienten) echo "  file adjuntos/*                 # comparás cada extensión con lo que dice file"
                     echo "  printf '%s\\n' $(tr '\n' ' ' <<< "${MIENTEN%$'\n'}")> mienten.txt" ;;
            firma)   echo "  xxd -p -l 4 adjuntos/$FIRMA_DE > firma.txt"
                     echo "      # -l 4: solo 4 bytes · -p (plano): solo los dígitos, sin posición ni texto" ;;
            texto)   if (( NIVEL >= 3 )); then echo "  strings muestra.bin | grep -E '^http://[0-9]' > url.txt"
                         echo "      # strings saca lo legible; grep se queda con la que sigue con un número (una IP)"
                     else echo "  strings muestra.bin | grep http > url.txt"
                         echo "      # strings saca lo legible del binario; grep elige el renglón"; fi ;;
            fila)    echo "  xxd disco.bin | grep $MARCA | cut -d: -f1 > posicion.txt"
                     echo "      # la primera columna de xxd es la POSICIÓN (en hex) del primer byte de esa fila" ;;
            desde)   echo "  xxd -p -s $DESDE_H -l 4 volcado.bin > marca.txt"
                     echo "      # -s saltea esa cantidad de bytes; como se cuenta desde 0, caés justo en la posición" ;;
            volver)  if (( COMPR )); then
                         echo "  xxd -r -p evidencia.hex | gunzip > evidencia.txt"
                         echo "      # -r -p vuelve a los bytes originales (un gzip); gunzip los descomprime"
                     else
                         echo "  xxd -r -p evidencia.hex > evidencia.txt"
                         echo "      # -r: al revés · -p: lo que entra son solo dígitos. Sin -p, xxd espera la posición adelante"
                     fi ;;
        esac
    done
}

despues() {
    cat <<EOF
- file compara los bytes con un catálogo de firmas. La extensión es parte del nombre y puede mentir.
- Firmas: PNG 89504e47 · JPEG ffd8ff · PDF 25504446 (%PDF) · gzip 1f8b · ELF 7f454c46 · zip 504b.
- Las tres columnas de xxd: la POSICIÓN del primer byte de la fila (en hex), 16 bytes, y esos mismos bytes
  como texto (un punto es "no se puede mostrar"). La fila 00000010 empieza en el byte 16.
- -s desde dónde · -l cuántos · -p solo los dígitos · -r -p el camino de vuelta.
- Se cuenta desde 0: la posición 4 es el quinto byte.
- file sobre muchos archivos y después grep: el patrón también puede coincidir con el NOMBRE. ': *ELF' lo evita.
- En un SOC es el primer vistazo a una muestra: qué es (file), qué huella tiene (sha256sum), qué dice (strings).
  La IP que aparece adentro se busca después en el log del firewall.
Para explorar: man strings → /-t (strings -t x muestra la posición de cada texto) · man file → /--mime
  · hexdump -C f, que muestra casi lo mismo que xxd.
Variante: $VARIANTE
EOF
}

preguntas() {
    cat <<'EOF'
En la salida de xxd, ¿qué es 00000040, la primera columna?
¿Por qué grep http muestra.bin no te muestra la línea, y strings muestra.bin | grep http sí?
¿Qué diferencia hay entre los primeros 4 bytes y los 4 que empiezan en la posición 4?
Encontrás una IP dentro de una muestra: ¿en qué otro lado la buscarías, y con qué comando?
EOF
}
