# Papeles de trabajo · @ENCARGO@
Cliente: @CLIENTE@ · Fecha de la auditoría: @FECHA@

Un bloque por hallazgo: ## H1, ## H2, ## H3… (agregá los que necesites; los vacíos no cuentan).
Cada campo en su línea ("Campo: texto"); si es largo, seguí en las líneas de abajo.

- Control:       el número del Anexo A de ISO/IEC 27001:2022 (por ejemplo 8.13)
- Objeto:        QUÉ está mal, con su nombre exacto: el archivo, la fecha, la IP, el usuario
- Condición:     lo que encontraste (los hechos, sin opinar)
- Criterio:      lo que debería ser (la política del cliente, la norma, la ley)
- Evidencia:     el comando que corriste y lo que mostró
- Riesgo:        alto, medio o bajo, y por qué
- Recomendación: qué tiene que hacer el cliente

## Ejemplo (no cuenta: es para que veas la forma)
Control: 8.13
Objeto: /srv/respaldos/diarios/pacientes-2026-01-10.tar.gz
Condición: el respaldo del 10/01 no coincide con su huella registrada.
Criterio: Política de respaldos, punto 3: cada respaldo se verifica con su huella SHA-256.
Evidencia: sha256sum -c SHA256SUMS → "pacientes-2026-01-10.tar.gz: FAILED"
Riesgo: alto: si hoy hubiera que restaurar ese día, no se podría.
Recomendación: rehacer el respaldo, investigar la causa y verificar las huellas todos los días.

## H1
Control:
Objeto:
Condición:
Criterio:
Evidencia:
Riesgo:
Recomendación:

## H2
Control:
Objeto:
Condición:
Criterio:
Evidencia:
Riesgo:
Recomendación:

## H3
Control:
Objeto:
Condición:
Criterio:
Evidencia:
Riesgo:
Recomendación:
