# Encargo del Despacho: los respaldos de una clínica odontológica (ISO 27001: 8.13, 8.10, 8.32, 8.9, 8.33).
# El servidor srv-clinica guarda fichas de pacientes (datos de salud: datos sensibles para la Ley 25.326)
# y las respalda cada noche. Spoiler: este archivo contiene las fallas y las respuestas.

CASO_ID=respaldos
CASO_TITULO="Respaldos de una clínica: ¿están, sirven y son los mismos?"
CASO_CLIENTE="Clínica Dental Nogal Azul S.R.L. (ficticia)"
CASO_CONTROLES="8.13 respaldo · 8.10 eliminación · 8.32 cambios · 8.9 configuración · 8.33 datos de prueba"
CASO_MINUTOS=60
# lo que usa: ls, cat, tail, find (-name, ! -path), tar -t, sha256sum -c, diff -q / -r / -u
CASO_REQUIERE="find-acciones tar-extraer integridad-leer diff cmp"
CASO_PROMPT='auditor@srv-clinica:\w\$ '

R_NADA="ninguno|ninguna|no|nada|0|-|no falta|no hay"

# ── plan: el escenario y las fallas de esta partida ────────────────────────
plan() {
    elegir 7 10 14; RET=$E
    rnd_entre 30 45; NFICHAS=$R
    # los días con respaldo: de ayer (1) a RET días atrás
    local k; DIAS=(); for (( k = 1; k <= RET; k++ )); do DIAS+=("$k"); done
    # fechas distintas para las fallas que caen sobre un día (ni ayer ni el más viejo: así se notan)
    local -a medio=(); for (( k = 2; k < RET; k++ )); do medio+=("$k"); done
    barajar medio
    K_FALTA=${medio[0]}; K_VACIO=${medio[1]}; K_CORR=${medio[2]}; K_REGEN=${medio[3]}
    rnd_entre 3 20; K_VIEJO=$(( RET + R ))
    rnd_entre 3 25; K_RESTAURA_OK=$R
    rnd_entre 45 120; K_RESTAURA_VIEJA=$R
    local -a cfgs=(agenda.conf facturacion.conf turnos.conf red.conf)
    barajar cfgs
    CFG_SENUELO=${cfgs[0]}; CFG_FALLA=${cfgs[1]}
    elegir 1 2 3; TICKET_N=$(( 4100 + R ))

    local -a pool=(falta_dia no_rota vacio corrupto regenerada sin_restauracion config datos_prueba)
    rnd_entre 3 5
    tomar pool "$R" FALLAS
    tiene_falla() { [[ " ${FALLAS[*]} " == *" $1 "* ]]; }

    fecha() { date -d "$FECHA_AUD -$1 day" +%F; }
    D_FALTA=$(fecha "$K_FALTA"); D_VACIO=$(fecha "$K_VACIO"); D_CORR=$(fecha "$K_CORR"); D_REGEN=$(fecha "$K_REGEN")
    D_VIEJO=$(fecha "$K_VIEJO"); D_DESDE=$(fecha "$RET"); D_AYER=$(fecha 1)
    if tiene_falla sin_restauracion; then D_RESTAURA=$(fecha "$K_RESTAURA_VIEJA"); else D_RESTAURA=$(fecha "$K_RESTAURA_OK"); fi
    D_LINEA_BASE=$(fecha 90); D_CAMBIO_OK=$(fecha "$(( K_RESTAURA_OK + 2 ))")

    VARIANTE="retención $RET días · fallas: ${FALLAS[*]}"

    # las respuestas de las pruebas guiadas
    PRUEBA_RESP[1]="$RET"
    if tiene_falla falta_dia; then PRUEBA_RESP[2]="$D_FALTA|pacientes-$D_FALTA.tar.gz"; else PRUEBA_RESP[2]=$R_NADA; fi
    if tiene_falla no_rota; then PRUEBA_RESP[3]="1|uno|$D_VIEJO|pacientes-$D_VIEJO.tar.gz"; else PRUEBA_RESP[3]=$R_NADA; fi
    if tiene_falla vacio; then PRUEBA_RESP[4]="pacientes-$D_VACIO.tar.gz|$D_VACIO"; else PRUEBA_RESP[4]=$R_NADA; fi
    if tiene_falla corrupto; then PRUEBA_RESP[5]="pacientes-$D_CORR.tar.gz|$D_CORR"; else PRUEBA_RESP[5]=$R_NADA; fi
    if tiene_falla regenerada; then PRUEBA_RESP[6]="pacientes-$D_REGEN.tar.gz|$D_REGEN"; else PRUEBA_RESP[6]=$R_NADA; fi
    PRUEBA_RESP[7]="$D_RESTAURA"
    if tiene_falla config; then PRUEBA_RESP[8]="$CFG_FALLA|/srv/clinica/config/$CFG_FALLA"; else PRUEBA_RESP[8]=$R_NADA; fi
    if tiene_falla datos_prueba; then PRUEBA_RESP[9]="/srv/compartido/migracion/pacientes-export.csv|pacientes-export.csv|/srv/compartido/migracion"; else PRUEBA_RESP[9]=$R_NADA; fi

    local dvac=$D_AYER; tiene_falla vacio && dvac=$D_VACIO
    PRUEBA_SOL[4]="ls -lS /srv/respaldos/diarios/
tar -tzf /srv/respaldos/diarios/pacientes-$dvac.tar.gz"

    # PRUEBA_CALC: la respuesta, calculada en el servidor con otros comandos (solo para pruebas/auditor.sh;
    # salida vacía = ninguno). Si no coincide con PRUEBA_RESP, el escenario está mal armado.
    PRUEBA_CALC[1]="sed -n 's/.*últimos \([0-9]*\) días.*/\1/p' /srv/politicas/respaldos.txt"
    PRUEBA_CALC[2]="for k in \$(seq 1 $RET); do d=\$(date -d '$FECHA_AUD -'\$k' day' +%F); [ -e /srv/respaldos/diarios/pacientes-\$d.tar.gz ] || echo \$d; done"
    PRUEBA_CALC[3]="ls /srv/respaldos/diarios/ | sed -n 's/^pacientes-\(.*\)\.tar\.gz\$/\1/p' | awk -v d=$D_DESDE '\$1 < d' | wc -l"
    PRUEBA_CALC[4]="for f in /srv/respaldos/diarios/*.tar.gz; do [ -z \"\$(tar -tzf \$f 2>/dev/null)\" ] && basename \$f; done"
    PRUEBA_CALC[5]="cd /srv/respaldos/diarios && sha256sum -c --quiet SHA256SUMS 2>/dev/null | cut -d: -f1"
    PRUEBA_CALC[6]="diff /srv/respaldos/diarios/SHA256SUMS /srv/respaldos/fuera-de-sitio/SHA256SUMS | grep '^<' | awk '{print \$3}'"
    PRUEBA_CALC[7]="tail -n 1 /srv/respaldos/restauraciones.log | cut -d' ' -f1"
    PRUEBA_CALC[8]="for f in \$(diff -rq /srv/cambios/linea-base /srv/clinica/config | awk '{print \$2}'); do f=\$(basename \$f); grep -q \",\$f,\" /srv/cambios/registro.csv || echo \$f; done"
    PRUEBA_CALC[9]="find /srv -name '*pacientes*' ! -path '/srv/clinica/*' ! -path '/srv/respaldos/*'"

    PRUEBA_TXT[2]="La política pide un respaldo por día. En /srv/respaldos/diarios tendría que haber uno por cada
día de los últimos $RET: de ayer ($D_AYER) al $D_DESDE. ¿Qué fecha falta?
(Respondé la fecha AAAA-MM-DD, o: ninguna.)"
    PRUEBA_TXT[3]="La política fija cuántos días se conservan. ¿Cuántos respaldos hay con fecha ANTERIOR al
$D_DESDE (es decir, que ya tendrían que haberse borrado)? (Un número; 0 si no hay.)"
}

# fallas → la clave del objeto (alternativas con |), los controles aceptados, el riesgo, la prueba donde se ve y qué es
fallas() {
    local f
    for f in "${FALLAS[@]}"; do
        case $f in
            falta_dia)  printf '%s\t%s\t%s\t%s\t%s\n' "$D_FALTA" "8.13" medio 2 "falta el respaldo del $D_FALTA" ;;
            no_rota)    printf '%s\t%s\t%s\t%s\t%s\n' "$D_VIEJO" "8.10 8.13" medio 3 "el respaldo del $D_VIEJO sigue ahí: la retención es de $RET días" ;;
            vacio)      printf '%s\t%s\t%s\t%s\t%s\n' "$D_VACIO" "8.13" alto 4 "el respaldo del $D_VACIO está vacío: no respalda nada" ;;
            corrupto)   printf '%s\t%s\t%s\t%s\t%s\n' "$D_CORR" "8.13 8.24" alto 5 "el respaldo del $D_CORR no coincide con su huella" ;;
            regenerada) printf '%s\t%s\t%s\t%s\t%s\n' "$D_REGEN" "8.13 8.24" alto 6 "el respaldo del $D_REGEN fue rehecho y su huella regenerada: no coincide con la copia fuera de sitio" ;;
            sin_restauracion) printf '%s\t%s\t%s\t%s\t%s\n' "restauraci" "8.13" medio 7 "la última prueba de restauración es del $D_RESTAURA: la política pide una por mes" ;;
            config)     printf '%s\t%s\t%s\t%s\t%s\n' "$CFG_FALLA" "8.32 8.9" medio 8 "$CFG_FALLA cambió respecto de la línea base y no está en el registro de cambios" ;;
            datos_prueba) printf '%s\t%s\t%s\t%s\t%s\n' "migracion|pacientes-export" "8.33 5.34 8.3" alto 9 "una exportación de pacientes quedó en /srv/compartido/migracion, fuera de lo permitido" ;;
        esac
    done
}

# ── el escenario (se arma en una carpeta vacía que hace de raíz del servidor) ──
_ficha() {   # N → una ficha de paciente inventada (datos de salud ficticios)
    local n=$1 trat=(conducto "limpieza y control" ortodoncia implante extracción "arreglo de caries")
    printf 'Ficha P-%d\nObra social: OS-%02d · afiliado %d\nTratamiento: %s\nPieza: %d · sesiones: %d\nAlergias: %s\nNotas: control en %d semanas; presupuesto %d\n' \
        "$(( 1000 + n ))" "$(( n % 17 ))" "$(( 52000 + n * 37 ))" "${trat[n % 6]}" "$(( 11 + n % 37 ))" "$(( 1 + n % 4 ))" \
        "$([ $(( n % 5 )) = 0 ] && echo penicilina || echo ninguna)" "$(( 2 + n % 6 ))" "$(( 15000 + n * 731 ))"
}
_respaldo() {   # ARCHIVO CANTIDAD_DE_FICHAS → un respaldo con esas fichas, como lo armaría el script del cliente
    local arch=$1 n=$2 st i; st=$(mktemp -d)
    mkdir -p "$st/srv/clinica/pacientes/fichas"
    for (( i = 1; i <= n; i++ )); do _ficha "$i" > "$st/srv/clinica/pacientes/fichas/P-$(( 1000 + i )).txt"; done
    tar -C "$st" -czf "$arch" srv/clinica/pacientes
    rm -rf "$st"
}
_conf() {   # NOMBRE VERSIÓN → el contenido de un archivo de configuración
    case $1 in
        agenda.conf)      printf 'duracion_turno = 30\nhorario = 08:00-20:00\nrecordatorio_horas = %s\nsobreturnos = no\n' "$([ "$2" = 2 ] && echo 48 || echo 24)" ;;
        facturacion.conf) printf 'moneda = ARS\npunto_venta = 3\nfactura_electronica = si\nenviar_copia_a = %s\n' "$([ "$2" = 2 ] && echo 'contador.externo@correo-libre.example' || echo 'administracion@clinica.example')" ;;
        turnos.conf)      printf 'max_por_dia = %s\npermitir_web = si\nconfirmar_por = sms\n' "$([ "$2" = 2 ] && echo 60 || echo 40)" ;;
        red.conf)         printf 'servidor = srv-clinica\nrespaldo_hora = 02:00\nacceso_remoto = %s\n' "$([ "$2" = 2 ] && echo 'permitido desde cualquier IP' || echo 'solo VPN')" ;;
    esac
}

armar() {
    local k d f
    mkdir -p srv/politicas srv/respaldos/diarios srv/respaldos/fuera-de-sitio srv/clinica/pacientes/fichas \
             srv/clinica/config srv/cambios/linea-base srv/compartido/formularios
    _politica > srv/politicas/respaldos.txt
    for (( k = 1; k <= NFICHAS + RET; k++ )); do _ficha "$k" > "srv/clinica/pacientes/fichas/P-$(( 1000 + k )).txt"; done

    # los respaldos diarios: cada día tiene una ficha más que el anterior
    local dir=srv/respaldos/diarios
    for k in "${DIAS[@]}"; do
        d=$(fecha "$k"); f=$dir/pacientes-$d.tar.gz
        tiene_falla falta_dia && [ "$d" = "$D_FALTA" ] && continue
        if tiene_falla vacio && [ "$d" = "$D_VACIO" ]; then tar -czf "$f" -T /dev/null
        else _respaldo "$f" "$(( NFICHAS + RET - k ))"; fi
        touch -d "$d 02:00" "$f"
    done
    if tiene_falla no_rota; then _respaldo "$dir/pacientes-$D_VIEJO.tar.gz" "$(( NFICHAS - 2 ))"; touch -d "$D_VIEJO 02:00" "$dir/pacientes-$D_VIEJO.tar.gz"; fi
    # la lista de huellas se escribe al crear cada respaldo, y una copia se manda fuera de sitio
    ( cd "$dir" && sha256sum pacientes-*.tar.gz > SHA256SUMS )
    cp "$dir/SHA256SUMS" srv/respaldos/fuera-de-sitio/SHA256SUMS
    touch -d "$D_AYER 02:01" "$dir/SHA256SUMS" srv/respaldos/fuera-de-sitio/SHA256SUMS
    if tiene_falla corrupto; then
        printf '\n%s\n' "ERROR DE ESCRITURA" >> "$dir/pacientes-$D_CORR.tar.gz"; touch -d "$D_CORR 02:00" "$dir/pacientes-$D_CORR.tar.gz"
    fi
    if tiene_falla regenerada; then
        # alguien rehízo ese respaldo (sin dos fichas) y regeneró la lista local; la copia de afuera quedó como estaba
        _respaldo "$dir/pacientes-$D_REGEN.tar.gz" "$(( NFICHAS + RET - K_REGEN - 2 ))"
        ( cd "$dir" && sha256sum pacientes-*.tar.gz > SHA256SUMS )
        if tiene_falla corrupto; then   # la corrupción es posterior: la lista local tiene la huella buena
            local buena; buena=$(grep " pacientes-$D_CORR.tar.gz\$" srv/respaldos/fuera-de-sitio/SHA256SUMS)
            sed -i "s|^.* pacientes-$D_CORR.tar.gz\$|$buena|" "$dir/SHA256SUMS"
        fi
        touch -d "$(fecha "$(( K_REGEN - 1 ))") 11:42" "$dir/pacientes-$D_REGEN.tar.gz"
        touch -d "$D_AYER 02:01" "$dir/SHA256SUMS"
    fi

    # las pruebas de restauración (una por mes, según la política)
    local base; if tiene_falla sin_restauracion; then base=$K_RESTAURA_VIEJA; else base=$K_RESTAURA_OK; fi
    {
        for k in $(( base + 90 )) $(( base + 60 )) $(( base + 30 )) "$base"; do
            d=$(fecha "$k")
            printf '%s 10:%02d  restauración de prueba de pacientes-%s.tar.gz en srv-prueba: OK (soporte)\n' "$d" "$(( k % 60 ))" "$(fecha "$(( k + 1 ))")"
        done
    } > srv/respaldos/restauraciones.log

    # la configuración, su línea base aprobada y el registro de cambios
    for f in agenda.conf facturacion.conf turnos.conf red.conf; do
        _conf "$f" 1 > "srv/cambios/linea-base/$f"
        if [ "$f" = "$CFG_SENUELO" ] || { tiene_falla config && [ "$f" = "$CFG_FALLA" ]; }; then _conf "$f" 2 > "srv/clinica/config/$f"
        else _conf "$f" 1 > "srv/clinica/config/$f"; fi
    done
    touch -d "$D_LINEA_BASE 09:00" srv/cambios/linea-base/*
    {
        echo "fecha,archivo,ticket,aprobo,detalle"
        echo "$D_LINEA_BASE,todos,T-4021,direccion,línea base aprobada"
        echo "$D_CAMBIO_OK,$CFG_SENUELO,T-$TICKET_N,direccion,ajuste pedido por la administración"
    } > srv/cambios/registro.csv

    # la carpeta compartida (todo el personal la ve)
    printf 'Formulario de consentimiento informado (modelo)\n' > srv/compartido/formularios/consentimiento.txt
    printf 'Planilla de turnos de la semana (sin datos de pacientes)\n' > srv/compartido/formularios/turnos-semana.txt
    if tiene_falla datos_prueba; then
        mkdir -p srv/compartido/migracion
        {
            echo "ficha,obra_social,afiliado,tratamiento,alergias"
            for (( k = 1; k <= NFICHAS; k++ )); do
                printf 'P-%d,OS-%02d,%d,%s,%s\n' "$(( 1000 + k ))" "$(( k % 17 ))" "$(( 52000 + k * 37 ))" "control" "$([ $(( k % 5 )) = 0 ] && echo penicilina || echo ninguna)"
            done
        } > srv/compartido/migracion/pacientes-export.csv
        printf 'prueba de migración al sistema nuevo: exporté todo para probar. borrar después.\n' > srv/compartido/migracion/LEEME.txt
    fi
}

ajustes() {
    echo "chmod -R go-w /srv; chmod -R a+rX /srv"
}

_politica() {
    cat <<EOF
CLÍNICA DENTAL NOGAL AZUL S.R.L. · Política de respaldos y cambios (versión 3, aprobada por la Dirección)

1. Todos los días a las 02:00 se respalda /srv/clinica/pacientes en
   /srv/respaldos/diarios/pacientes-AAAA-MM-DD.tar.gz.
2. Se conservan los respaldos de los últimos $RET días. Los más viejos se borran.
3. Al crear cada respaldo se registra su huella SHA-256 en /srv/respaldos/diarios/SHA256SUMS, y una
   copia de esa lista se envía al proveedor de resguardo fuera de sitio
   (/srv/respaldos/fuera-de-sitio/SHA256SUMS). La lista no se regenera.
4. Una vez por mes se hace una prueba de restauración y se anota en /srv/respaldos/restauraciones.log.
5. Todo cambio en /srv/clinica/config se aprueba antes y se anota en /srv/cambios/registro.csv. La
   configuración aprobada (línea base) está en /srv/cambios/linea-base/.
6. Los datos de pacientes solo se guardan en /srv/clinica y en /srv/respaldos.
EOF
}

bienvenida() {
    cat <<'EOF'

  srv-clinica · Clínica Dental Nogal Azul (ficticia)
  Entraste como auditor: podés leer, no modificar. Tus papeles: ~/papeles/hallazgos.md (nano)
  La política del cliente: /srv/politicas/ · para salir del servidor: exit

EOF
}

encargo() {
    cat <<EOF
CLIENTE      $CASO_CLIENTE: tres consultorios, unas 40 personas.
             Guarda fichas de pacientes con datos de salud (datos SENSIBLES para la Ley 25.326).
CONTEXTO     La Dirección quiere certificar ISO 27001 el año que viene y pide una auditoría interna
             de sus respaldos antes de contratar a la certificadora.
ALCANCE      El servidor srv-clinica: /srv/respaldos, /srv/clinica/config, /srv/cambios y lo que haya
             en /srv con datos de pacientes. Fecha de corte: $FECHA_AUD.
OBJETIVOS    1) ¿Los respaldos están, sirven y son los que se hicieron? 2) ¿Los cambios en la
             configuración siguen el proceso? 3) ¿Los datos de pacientes están solo donde deben?
CRITERIOS    La política del cliente (/srv/politicas/respaldos.txt) · ISO/IEC 27001:2022, Anexo A:
             8.13, 8.10, 8.32, 8.9, 8.33 · Ley 25.326, arts. 2, 4, 9 y 10.
ACCESO       Cuenta auditor, de solo lectura: auditor conectar. No se modifica nada del cliente.
ENTREGABLE   Tus hallazgos en ~/papeles/hallazgos.md (adentro del servidor) y el informe final.
EOF
}

# ── la guía (el método), por partes ─────────────────────────────────────────
GUIA_TIT[1]="El trabajo: criterio, condición, evidencia"
guia_1() {
    cat <<'EOF'
Auditar es comparar dos cosas y documentar la diferencia:

   CRITERIO   lo que DEBERÍA ser      la política del cliente, la norma (ISO 27001), la ley
   CONDICIÓN  lo que ES               lo que encontrás en el servidor, con un comando
   ─────────────────────────────────────────────────────────────────────────────
   HALLAZGO   condición ≠ criterio    se documenta con su EVIDENCIA, su riesgo y qué hacer

La evidencia es lo que separa un hallazgo de una opinión: el COMANDO que corriste y lo que MOSTRÓ.
Otro auditor, con el mismo acceso y el mismo comando, tiene que llegar a lo mismo. Por eso:

   · no alcanza "los respaldos están mal": es "sha256sum -c SHA256SUMS → pacientes-…: FAILED"
   · el Objeto nombra la cosa exacta: el archivo, la fecha, el usuario. Sin eso no hay hallazgo
   · si no lo podés probar, no lo escribas como hallazgo (anotalo como duda para el cliente)

Solo lectura. Entrás con la cuenta auditor (auditor conectar): podés mirar todo lo de /srv y no
podés cambiar nada. Así tiene que ser: un auditor que "arregla" contamina la evidencia y deja de
ser independiente. Si encontrás algo grave, se informa; lo corrige el cliente.

Dos terminales, como en el trabajo real:

   tu VM (tu escritorio)               el servidor del cliente (auditor conectar)
   ────────────────────────            ─────────────────────────────────────────
   auditor prueba / responder          ls, cat, find, tar -t, sha256sum -c, diff…
   auditor check / pista               nano ~/papeles/hallazgos.md   (tus papeles)

Los PAPELES DE TRABAJO son tu borrador: un bloque por hallazgo, con siete campos (la plantilla
ya está en ~/papeles/hallazgos.md, con un ejemplo). El informe final se arma con ellos.

El orden del trabajo: 1) leer el criterio (la política) · 2) una prueba por cada punto · 3) anotar
cada diferencia en el momento, con su evidencia · 4) revisar, calificar el riesgo y entregar.
EOF
}

GUIA_TIT[2]="Respaldos (8.13): ¿están, sirven y son los mismos?"
guia_2() {
    cat <<EOF
ISO 27001, control 8.13 (respaldo de la información): los respaldos se hacen, se protegen y se
PRUEBAN según una política. Una auditoría de respaldos hace cinco preguntas:

 1. ¿ESTÁN TODOS?  Un respaldo por día, según la política. Los nombres llevan la fecha:
       ls /srv/respaldos/diarios/          ya salen ordenados por nombre, o sea por fecha
    Contá con los ojos (o con ls | wc -l) y buscá el salto: un día que no está.

 2. ¿SE BORRAN LOS VIEJOS?  Si la política dice $RET días, lo anterior tiene que no estar.
    Guardar de más también incumple: los datos de salud se conservan lo necesario
    (Ley 25.326, art. 4, inc. 7) · ISO 8.10, eliminación de la información.
    Ojo: la historia clínica se conserva 10 años (Ley 26.529, art. 18). Lo que tiene retención
    corta es la COPIA de respaldo: lo que manda acá es la política del cliente.
    Mirá las FECHAS DEL NOMBRE, no la del archivo: find -mtime depende del día en que lo corras.

 3. ¿TIENEN ALGO ADENTRO?  Un respaldo vacío "existe" y su huella "coincide", pero no respalda.
       ls -lS /srv/respaldos/diarios/       del más grande al más chico: el raro se ve solo
       tar -tzf ARCHIVO                     lista el contenido (lección de tar); vacío = nada

 4. ¿SON LOS QUE SE HICIERON?  La huella de cada respaldo se anotó al crearlo:
       cd /srv/respaldos/diarios && sha256sum -c --quiet SHA256SUMS
    --quiet muestra solo lo que falla (lección de leer huellas). FAILED = el contenido cambió.
    La trampa: si alguien rehízo un respaldo y REGENERÓ la lista, -c dice OK a todo. Por eso
    la política manda una copia de la lista afuera, donde nadie del servidor la puede tocar:
       diff SHA256SUMS ../fuera-de-sitio/SHA256SUMS
    Una línea distinta = una huella que cambió después de mandarse. Eso es lo grave.

 5. ¿SE PUEDEN RESTAURAR?  Un respaldo que nunca se restauró es una esperanza, no un control.
       tail /srv/respaldos/restauraciones.log     la última prueba: ¿hace cuánto?
EOF
}

GUIA_TIT[3]="Cambios y configuración (8.32, 8.9): el diff contra lo aprobado"
guia_3() {
    cat <<'EOF'
ISO 27001, control 8.32 (gestión de cambios): los cambios se aprueban, se registran y se pueden
rastrear. Control 8.9 (gestión de la configuración): hay una configuración aprobada, la LÍNEA
BASE, y se controla que lo que corre sea eso.

El método es mecánico, y es tu lección de diff aplicada:

   1) ¿qué archivos difieren de la línea base?
        diff -rq /srv/cambios/linea-base /srv/clinica/config
      -r compara carpetas enteras, -q solo dice QUÉ archivos difieren (no cómo)
   2) ¿qué cambió en cada uno?          diff -u /srv/cambios/linea-base/X /srv/clinica/config/X
   3) ¿ese cambio está aprobado?        cat /srv/cambios/registro.csv

   ┌──────────────────────────────┬─────────────────────────────────────────────┐
   │ difiere y ESTÁ en el registro │ no es hallazgo: el proceso funcionó        │
   │ difiere y NO está             │ hallazgo 8.32: un cambio sin aprobar        │
   └──────────────────────────────┴─────────────────────────────────────────────┘

No todo diff es un hallazgo: ese es el error del auditor novato. El criterio no es "nada
cambia", es "nada cambia SIN APROBACIÓN". Y mirá QUÉ cambió con -u: el riesgo de un cambio sin
aprobar depende de qué abre (un horario, o el acceso remoto, o una copia de facturas a un
correo de afuera).
EOF
}

GUIA_TIT[4]="Datos de prueba, riesgo y cómo redactar (8.33, Ley 25.326)"
guia_4() {
    cat <<'EOF'
DATOS FUERA DE LUGAR. ISO 8.33 (información de prueba): para probar sistemas no se usan datos
reales de personas, o se protegen igual que los reales. Un clásico: "exporté todo para probar la
migración" a una carpeta compartida. Para encontrarlo, find con lo que ya sabés:

   find /srv -name '*pacientes*' ! -path '/srv/clinica/*' ! -path '/srv/respaldos/*'

! -path saca de la búsqueda lo que SÍ está permitido (lección de enlaces). Lo que queda, sobra.

EL MARCO LEGAL (tu terreno). Ley 25.326: los datos de salud son SENSIBLES (art. 2); quien los
trata debe tomar medidas técnicas y organizativas de seguridad (art. 9) y guardar
confidencialidad (art. 10); se destruyen cuando dejan de ser necesarios (art. 4, inc. 7).
La AAIP publicó medidas de seguridad recomendadas (Resolución 47/2018).

EL RIESGO (una escala simple, para este encargo):

   alto    datos sensibles expuestos, o un respaldo que hoy NO se podría restaurar
   medio   incumple la política, pero hay otra copia o un control que lo compensa en parte
   bajo    un desvío formal, sin efecto concreto sobre los datos

CÓMO SE REDACTA. Hechos, no adjetivos. Comparalo:

   ✘ "Los respaldos son un desastre y nadie los controla."
   ✔ Condición: "El respaldo del 2026-01-10 no coincide con su huella SHA-256 registrada."
     Criterio:  "Política de respaldos, punto 3."
     Evidencia: "sha256sum -c --quiet SHA256SUMS → pacientes-2026-01-10.tar.gz: FAILED"

Un hallazgo por cosa: si faltan dos días, son dos objetos (o uno que nombre las dos fechas).

Dónde leerlo:  man sha256sum → /--quiet · man tar → /--list · man diff → /--brief
               man find → /-path · la norma: ISO/IEC 27002:2022, la guía de cada control
EOF
}

# ── las pruebas del modo guiado ─────────────────────────────────────────────
PRUEBA_TXT[1]="Entrá al servidor (auditor conectar, en otra terminal) y leé la política del cliente,
en /srv/politicas. ¿Cuántos días de respaldos tiene que conservar? (Un número.)"
PRUEBA_AYUDA[1]="El criterio es lo primero: sin saber qué DEBERÍA pasar, no hay hallazgo posible. La
política es un archivo de texto: leelo entero con el comando de siempre (lección de ver archivos)."
PRUEBA_AYUDA2[1]="cat /srv/politicas/respaldos.txt  · el punto 2 dice cuántos días."
PRUEBA_SOL[1]="cat /srv/politicas/respaldos.txt"
PRUEBA_OK[1]="El criterio, anotado. Cada prueba de acá en adelante compara contra un punto de esa política:
cuando escribas un hallazgo, en Criterio va 'Política de respaldos, punto N'."

PRUEBA_TXT[2]="(se arma en plan)"
PRUEBA_AYUDA[2]="Listá la carpeta de respaldos: los nombres llevan la fecha y ls los ordena. Recorré las
fechas de la más vieja a la más nueva y buscá un salto: un día que no sigue al anterior."
PRUEBA_AYUDA2[2]="ls /srv/respaldos/diarios/   · y si querés contar: ls /srv/respaldos/diarios/*.tar.gz | wc -l"
PRUEBA_SOL[2]="ls /srv/respaldos/diarios/"
PRUEBA_OK[2]="Si faltaba un día, eso es un hallazgo de 8.13 (punto 1 de la política): ese día los
datos no quedaron respaldados. El Objeto es la fecha que falta, o el nombre que debería tener el
archivo. Anotalo ya en tus papeles (nano ~/papeles/hallazgos.md)."

PRUEBA_TXT[3]="(se arma en plan)"
PRUEBA_AYUDA[3]="Misma lista, otra pregunta: ¿hay fechas ANTERIORES al límite de la política? Mirá el
nombre, no la fecha de modificación (esa depende de cuándo lo mires)."
PRUEBA_AYUDA2[3]="ls /srv/respaldos/diarios/   · la primera línea es la fecha más vieja: ¿es anterior al límite?"
PRUEBA_SOL[3]="ls /srv/respaldos/diarios/"
PRUEBA_OK[3]="Un respaldo fuera de la retención es un hallazgo de 8.10 (eliminación de la información) y del
punto 2 de la política: son datos de salud que se guardan más de lo necesario (Ley 25.326,
art. 4, inc. 7). Riesgo medio: no se pierde nada, pero se expone más de lo debido."

PRUEBA_TXT[4]="Un respaldo puede existir y no tener nada adentro. ¿Qué respaldo está vacío? Encontralo por
el tamaño y confirmalo listando su contenido. (El nombre del archivo, o: ninguno.)"
PRUEBA_AYUDA[4]="Ordená por tamaño: ls tiene una opción para eso (lección de ver archivos y de buscar
ayuda). El sospechoso es el que es muchísimo más chico que el resto. Después, listá su contenido
con tar (sin extraer: ¡solo lectura!)."
PRUEBA_AYUDA2[4]="ls -lS /srv/respaldos/diarios/   y   tar -tzf /srv/respaldos/diarios/ARCHIVO"
PRUEBA_SOL[4]="(se arma en plan)"
PRUEBA_OK[4]="Un respaldo vacío es de los peores hallazgos: existe, su huella coincide (se anotó así), y
nadie se da cuenta hasta el día que hay que restaurar. Riesgo alto: ese día no hay copia. Fijate
que la evidencia tiene DOS partes: el tamaño (ls -lS) y el contenido (tar -tzf no lista nada)."

PRUEBA_TXT[5]="Verificá las huellas con la lista del cliente (SHA256SUMS, en la carpeta de los respaldos).
¿Qué respaldo NO coincide con su huella? (El nombre del archivo, o: ninguno.)"
PRUEBA_AYUDA[5]="La lista se verifica desde la carpeta donde se generó (lección de huellas). Con --quiet
solo ves lo que falla."
PRUEBA_AYUDA2[5]="cd /srv/respaldos/diarios && sha256sum -c --quiet SHA256SUMS"
PRUEBA_SOL[5]="cd /srv/respaldos/diarios && sha256sum -c --quiet SHA256SUMS"
PRUEBA_OK[5]="FAILED = el contenido cambió después de anotar la huella: el archivo se dañó o lo tocaron.
Para el auditor no importa cuál de las dos: ese respaldo no es confiable. Riesgo alto. Y si todo
dio OK, ojo: eso solo prueba que coinciden con ESTA lista (la próxima prueba)."

PRUEBA_TXT[6]="La política manda una copia de la lista afuera, donde nadie del servidor la puede tocar.
Compará las dos listas. ¿Qué respaldo tiene una huella distinta en una y en otra? (El nombre del
archivo, o: ninguno.)"
PRUEBA_AYUDA[6]="Dos archivos de texto que deberían ser iguales: ¿qué herramienta te dice en qué líneas
difieren? (lección de diff). Si una huella cambió solo en la lista local, alguien rehízo ese
respaldo y regeneró la lista: sha256sum -c ya no lo detecta."
PRUEBA_AYUDA2[6]="diff /srv/respaldos/diarios/SHA256SUMS /srv/respaldos/fuera-de-sitio/SHA256SUMS"
PRUEBA_SOL[6]="diff /srv/respaldos/diarios/SHA256SUMS /srv/respaldos/fuera-de-sitio/SHA256SUMS"
PRUEBA_OK[6]="Esto es lo que respondiste en tu bitácora: regenerar la lista hace que todo dé OK. La copia
fuera de sitio es el control que lo atrapa. Un respaldo rehecho sin registro es riesgo alto: no
sabés qué tiene, y la evidencia de integridad fue alterada (punto 3 de la política)."

PRUEBA_TXT[7]="¿Qué fecha tiene la última prueba de restauración registrada? (AAAA-MM-DD.)"
PRUEBA_AYUDA[7]="El registro está en /srv/respaldos. Lo último que se anotó está al final del archivo."
PRUEBA_AYUDA2[7]="tail -n 3 /srv/respaldos/restauraciones.log"
PRUEBA_SOL[7]="tail -n 3 /srv/respaldos/restauraciones.log"
PRUEBA_OK[7]="Ahora el criterio: la política pide una prueba por MES (punto 4). Si la última tiene más de
un mes a la fecha de corte, es un hallazgo de 8.13, riesgo medio (los respaldos pueden estar
bien, pero nadie lo comprobó). Si es reciente, no hay hallazgo: también es un resultado."

PRUEBA_TXT[8]="Compará la configuración que corre (/srv/clinica/config) con la línea base aprobada
(/srv/cambios/linea-base) y con el registro de cambios. ¿Qué archivo cambió SIN estar registrado?
(El nombre del archivo, o: ninguno.)"
PRUEBA_AYUDA[8]="Tres pasos: qué archivos difieren (diff de carpetas enteras, solo los nombres), qué
cambió en cada uno, y si ese cambio está en el registro. Un cambio registrado NO es hallazgo."
PRUEBA_AYUDA2[8]="diff -rq /srv/cambios/linea-base /srv/clinica/config   y   cat /srv/cambios/registro.csv"
PRUEBA_SOL[8]="diff -rq /srv/cambios/linea-base /srv/clinica/config
cat /srv/cambios/registro.csv"
PRUEBA_OK[8]="El que difiere y está en el registro es el proceso funcionando: no se reporta. El que difiere
sin registro es un hallazgo de 8.32 (y 8.9). Mirá QUÉ cambió con diff -u: el riesgo no es el
mismo si cambió un horario que si se abrió el acceso remoto o se mandan facturas afuera."

PRUEBA_TXT[9]="La política dice que los datos de pacientes solo pueden estar en /srv/clinica y /srv/respaldos.
¿Hay algo con 'pacientes' en el nombre en otro lugar de /srv? (La ruta completa, o: ninguno.)"
PRUEBA_AYUDA[9]="find recorre todo /srv; con -name buscás por nombre, y con ! -path sacás de la búsqueda
las carpetas permitidas. Lo que quede, está donde no debe."
PRUEBA_AYUDA2[9]="find /srv -name '*pacientes*' ! -path '/srv/clinica/*' ! -path '/srv/respaldos/*'"
PRUEBA_SOL[9]="find /srv -name '*pacientes*' ! -path '/srv/clinica/*' ! -path '/srv/respaldos/*'"
PRUEBA_OK[9]="Una exportación de pacientes en una carpeta compartida: datos sensibles al alcance de todo el
personal, fuera de todo control. 8.33 (datos de prueba) y Ley 25.326, arts. 9 y 10. Riesgo alto.
Mirá también el LEEME: 'borrar después' es la causa, y va en la recomendación."

PRUEBA_TXT[10]="Pasá en limpio: en ~/papeles/hallazgos.md, un hallazgo por cada falla que encontraste en las
pruebas 2 a 9 (los siete campos, el control del Anexo A y el Objeto con el nombre exacto). Si una
prueba no encontró nada, no va. Después: auditor check."
PRUEBA_TIPO[10]=papeles
PRUEBA_AYUDA[10]="Para cada falla: Control (8.13, 8.10, 8.32, 8.33…), Objeto (la fecha, el archivo o la
ruta), Condición (lo que viste), Criterio (el punto de la política), Evidencia (el comando y lo
que mostró), Riesgo (alto, medio o bajo) y Recomendación. Un bloque ## H1, ## H2… por falla."
PRUEBA_AYUDA2[10]="El check te dice qué hallazgo está incompleto, cuál no corresponde a una falla real y de qué
prueba falta el hallazgo. Corregí con nano ~/papeles/hallazgos.md y volvé a correr auditor check."
PRUEBA_SOL[10]="nano ~/papeles/hallazgos.md"

# ── cierre ──────────────────────────────────────────────────────────────────
cierre() {
    cat <<'EOF'
  1. ¿Por qué un sha256sum -c sin errores no prueba que nadie tocó los respaldos? ¿Qué lo prueba?
  2. ¿Por qué un respaldo que nunca se restauró es un riesgo, aunque esté completo y su huella coincida?
  3. ¿Por qué no todo lo que aparece en el diff contra la línea base es un hallazgo?
  4. ¿Qué tiene que tener tu evidencia para que otro auditor llegue a la misma conclusión?
EOF
}
