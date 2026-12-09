# La norma en cápsulas: lo mínimo de ISO/IEC 27001 para poder escribir un hallazgo.
# Se leen con: auditor norma [n]. Cada cápsula: un tema, cinco cosas nuevas como mucho.
# Las palabras son propias: el texto oficial está en ISO/IEC 27001:2022 y en su guía, ISO/IEC 27002:2022.

NORMA_TIT[1]="Qué es ISO 27001 (y qué hace un auditor con ella)"
norma_1() {
    cat <<'EOF'
ISO/IEC 27001 no es una lista técnica: es una norma de GESTIÓN. Pide que la organización tenga un
SGSI (sistema de gestión de seguridad de la información): conocer sus riesgos, elegir controles
para tratarlos, medir si funcionan y mejorar. Cinco ideas, nada más:

 1. Dos partes.
      · Las cláusulas 4 a 10: el sistema de gestión (contexto, liderazgo, planificación, apoyo,
        operación, evaluación, mejora). Son obligatorias para certificar.
      · El Anexo A: un catálogo de 93 CONTROLES (medidas concretas). Es lo que vas a citar casi
        siempre en el Despacho: "8.13", "5.18"…

 2. 27001 dice QUÉ; 27002 dice CÓMO. ISO/IEC 27002 es la guía que explica cada control del
    Anexo A (para qué sirve, cómo se implementa). Para un abogado: 27001 es la ley; 27002, la
    reglamentación y la doctrina que la explican.

 3. La Declaración de Aplicabilidad (SoA, en inglés). El cliente dice cuáles de los 93 controles
    aplica y por qué excluye los otros. Es su "estatuto": lo que se comprometió a cumplir.

 4. Las políticas del cliente bajan todo eso a su realidad: "respaldo diario, 14 días de
    retención". Son tu primer CRITERIO; la norma es el marco que las respalda.

 5. Auditoría interna (cláusula 9.2) vs. certificación. La interna la hace la organización (o
    alguien contratado) para saber cómo está; la certificación la hace un organismo acreditado.
    En el Despacho hacés auditorías internas: encontrás, probás y recomendás.

El hallazgo, para un abogado, es una subsunción:

   hechos           → CONDICIÓN       lo que encontraste en el servidor
   norma aplicable  → CRITERIO        la política del cliente + el control del Anexo A (+ la ley)
   prueba           → EVIDENCIA       el comando y lo que mostró (prueba documental reproducible)
   consecuencia     → RIESGO          qué puede pasar y qué tan grave
   pretensión       → RECOMENDACIÓN   qué tiene que hacer el cliente

La diferencia con un expediente: acá la prueba la producís vos, con la terminal.
EOF
}

NORMA_TIT[2]="El Anexo A: cómo se lee y se cita un número"
norma_2() {
    cat <<'EOF'
 1. Cuatro temas. El primer número del control dice de qué tema es:

      5.x  ORGANIZACIONALES   37 controles   reglas, procesos, proveedores, incidentes, leyes
      6.x  PERSONAS            8 controles   contratación, capacitación, bajas, confidencialidad
      7.x  FÍSICOS            14 controles   edificios, puertas, equipos, discos, pantallas
      8.x  TECNOLÓGICOS       34 controles   accesos técnicos, logs, respaldos, redes, cambios
                                             ─────
                                               93

 2. El número es tema.control y no tiene incisos: 8.13 es "tema 8 (tecnológico), control 13
    (respaldo de la información)". No existe un "8.13.2" en la versión 2022.

 3. Cómo se cita en un informe:
        ISO/IEC 27001:2022, Anexo A, control 8.13 (Respaldo de la información)
    En los papeles del Despacho alcanza con el número: Control: 8.13

 4. Si en un documento viejo del cliente ves "A.12.3.1", es la versión 2013: tenía 114 controles
    con otra numeración. Es la misma idea (respaldo); citá la versión 2022 y, si ayuda, aclarás
    la equivalencia.

 5. Un hallazgo puede tocar varios controles. Se cita el PRINCIPAL: el que más directamente
    falla. Si hace falta, los relacionados van en el texto ("…y afecta además 8.24").

Primera pregunta para elegir el tema: ¿lo que falló es una REGLA o un proceso (5), una PERSONA
(6), un LUGAR u objeto físico (7) o un SISTEMA (8)?

Tus herramientas desde ahora, en tu VM:

   auditor control              los 93, por tema (★ = tiene ficha)
   auditor control 8.13         la ficha: qué pide, qué evidencia lo prueba, hallazgos típicos
   auditor control respaldo     busca por palabra: "¿qué control habla de esto?"
EOF
}

NORMA_TIT[3]="Del hallazgo al número: cómo se elige el control"
norma_3() {
    cat <<'EOF'
Tres preguntas, en orden:

 1. ¿Qué COSA concreta falló?  un respaldo · un log · una cuenta · una configuración · un archivo
 2. ¿Qué control protege esa cosa?   auditor control <palabra>   (cuenta, respaldo, log, cambio…)
 3. Entre los vecinos, ¿cuál es el que FALLA? Leé las fichas: suelen venir en familias.

Las familias que más vas a usar (las dos primeras confunden a todos):

   ¿El log no existe o tiene huecos?        8.15  registro       (que el registro EXISTA)
   ¿El log existe pero nadie lo miró?       8.16  monitoreo      (que alguien lo MIRE)

   ¿Una cuenta la usan varias personas?     5.16  identidad      (una persona = una cuenta)
   ¿La contraseña está a la vista?          5.17  autenticación  (el secreto)
   ¿Alguien tiene acceso que no debería?    5.18  derechos       (otorgar, revisar, quitar)
   ¿Es root o administrador?                8.2   privilegios
   ¿Cómo se entra (SSH, intentos, 2FA)?     8.5   autenticación segura

   ¿Falta o no sirve un respaldo?           8.13  respaldo
   ¿Se guarda más de lo debido?             8.10  eliminación
   ¿Cambió algo sin aprobación?             8.32  cambios   (y 8.9 si se apartó de la línea base)
   ¿Datos reales usados para probar?        8.33  datos de prueba  (y 5.34: datos personales)

El CRITERIO, entonces, se escribe así: primero la política del cliente (lo que se comprometió),
después el control del Anexo A y, si hay datos personales, la ley:

   Criterio:  Política de respaldos, punto 2 (retención de 14 días); ISO/IEC 27001:2022,
              A 8.10; Ley 25.326, art. 4 inc. 7.

En el campo "Control:" de los papeles va UN número: el principal.

Para fijarlo, practicá con situaciones al azar: auditor practica
EOF
}

NORMA_TIT[4]="El hallazgo bien escrito y cuánto pesa"
norma_4() {
    cat <<'EOF'
 1. Hechos, no adjetivos. "Los respaldos son un desastre" no es un hallazgo. Esto sí:
       Condición: falta el respaldo del 2026-12-03; los demás días de la retención están.
    Otro auditor, con el mismo acceso, tiene que poder verlo igual.

 2. El Objeto exacto. El archivo, la fecha, la IP, el usuario. Es lo que lo hace verificable
    (y lo que el Despacho usa para saber a qué falla te referís).

 3. La evidencia es reproducible: el comando y lo que mostró.
       Evidencia: ls /srv/respaldos → 13 archivos para 14 días; no está pacientes-2026-12-03.

 4. El riesgo se calibra: IMPACTO (qué se pierde, cuánto, de quién) × PROBABILIDAD (qué tan
    fácil es que pase). Datos de salud = datos sensibles (Ley 25.326, art. 2): sube el impacto.
       alto   pérdida o exposición de datos probable, o ya ocurrida (un ingreso indebido)
       medio  un control falla, pero hay otra barrera o el daño es acotado
       bajo   formal o documental, sin exposición directa
    En una certificación se habla de "no conformidad mayor" (falla un control o el sistema),
    "no conformidad menor" (un incumplimiento puntual) y "observación / oportunidad de mejora".

 5. La recomendación ataca la CAUSA, no el síntoma:
       síntoma   "rehacer el respaldo del 3"
       causa     "alertar cuando el respaldo diario falla y revisar el registro cada mañana"

Un hallazgo completo, en los papeles:

   ## H1
   Control: 8.13
   Objeto: pacientes-2026-12-03
   Condición: falta el respaldo del 2026-12-03; el resto de la retención está completo.
   Criterio: Política de respaldos, punto 1 (respaldo diario); ISO/IEC 27001:2022, A 8.13.
   Evidencia: ls /srv/respaldos → no hay pacientes-2026-12-03.tar.gz (13 de 14 días).
   Riesgo: medio — un día de historias clínicas sin copia; si falla el disco, se pierden.
   Recomendación: alerta automática ante un respaldo fallido y revisión diaria del registro.

Ya podés trabajar: auditor mapa → auditor encargo. Y cuando dudes de un número: auditor control.
EOF
}
