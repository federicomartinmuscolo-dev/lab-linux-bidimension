# CLAUDE.md · lab-linux-bidimension · Aula + Desafíos

Laboratorio para **aprender y después automatizar** Linux. El objetivo es la LFCS y, después, sysadmin y ciberseguridad. El operador es principiante: entiende bien cuando lee, pero le cuesta recordar los comandos, y aprender un tema nuevo "a ciegas" no le sirve. Por eso el lab tiene **dos dimensiones**:

| | **Aula** (estudio y práctica guiada) | **Desafíos** (la mazmorra procedural) |
| :-- | :-- | :-- |
| Para qué | aprender un tema que todavía no sabés | fijarlo hasta que salga sin pensar |
| Motor | `bin/aula` · lecciones en `aula/lecciones/` | `bin/rogue` · átomos en `desafios/atomos/` |
| Cómo | teoría → demos que corren de verdad → pasos cortos verificados al instante, en `~/aula/sandbox` | salas al azar, verificador del estado final, repaso espaciado (niveles 0–5, intervalos 1/1/3/7/21/60 días) |
| Ayuda | toda: explicación (`aula pista`), solución (`aula ver`), preguntas libres | pistas que terminan en `man`, y cuestan nivel |
| Claude | **el Tutor** (`/aula`): explica, guía y corrige sobre lo que tipeó | **el Custodio** (`/kata`): no explica hasta que la sala se resuelve |

**El candado:** un átomo nuevo entra en la kata recién cuando su lección del Aula está aprobada (`progreso/aula.json`, campo `desbloquea`). Los átomos que ya se jugaron siguen en el repaso aunque no tengan lección aprobada.

Idioma: español rioplatense, voseo. Predecesores: `D:\Linux-lab-v3` (la mazmorra sola, de donde vienen los Desafíos y el progreso), `D:\Linux-labs` (la Ciudadela) y `D:\LinuxLab-v2` (TechNova).

## Reglas inviolables

1. **El operador resuelve.** Nunca crees, modifiques ni borres nada en `~/rogue/sala` ni en `~/aula/sandbox`, y nunca ejecutes `resolver`/`mutante` de los átomos fuera de `pruebas/`.
2. **Los motores son la fuente de verdad.** `progreso/estado.json` solo lo escribe `bin/rogue` y `progreso/aula.json` solo lo escribe `bin/aula`. Nunca los edites a mano.
3. **Cero spoilers en los Desafíos** con la sala abierta: no cites `desafios/atomos/*.sh`; las pistas salen de `rogue pista`. En el Aula sí se explica (ver la skill `/aula`).
4. **Cada cambio** en un átomo se valida con `pruebas/autojuego.sh <átomo> 10`, y en una lección con `pruebas/aula.sh <lección>`, antes de darlo por bueno.

## Mapa

| Ruta | Qué es |
| :-- | :-- |
| `bin/aula` | motor del Aula: mapa, empezar, teoria, demo, paso, check, responder, pista, ver, reset, cerrar, salir, bitacora, pausa, historial, tutor |
| `bin/rogue` | motor de los Desafíos: kata, sala, check, pista, rendirse, siguiente, estado, banderas, historial, dm |
| `motor/lib.sh` | azar determinístico y helpers de verificación (`pass`, `fail`, `check_eq`, `check_contenido`, `check_conjunto`, `check_numero`, `check_existe`, `check_falta`) |
| `motor/hook.bash` | registra comandos en `~/.rogue/historial.log`, solo con una kata (`~/.rogue/activo`) o una lección (`~/.rogue/aula-activa`) en curso |
| `aula/lecciones/<id>.sh` · `aula/orden.txt` | lecciones y su orden |
| `desafios/atomos/<id>.sh` · `desafios/atomos/orden.txt` | átomos y su orden de aparición |
| `banderas/catalogo.tsv` | banderas por comando para el mapa de cobertura (cuenta lo tipeado en las dos dimensiones) |
| `progreso/estado.json` · `progreso/aula.json` | progreso de los Desafíos y del Aula (se versionan). Cada sala guarda su hora de inicio y cada lección cerrada, en qué pasos hubo pista o solución: de ahí salen las preguntas de `aula bitacora` |
| `lab/rogue.sh` · `lab/aula.sh` · `lab/destino.conf` | puente Windows → la VM por SSH (o WSL) |
| `pruebas/aula.sh` · `pruebas/e2e-aula.sh` · `pruebas/autojuego.sh` · `pruebas/e2e.sh` | control de calidad |
| `.claude/skills/aula/` · `.claude/skills/kata/` | el Tutor y el Custodio |
| `docs/hoja-de-ruta.md` | la guía de uso diario |

## Cómo se ejecuta

- **Claude (Windows, Git Bash):** `bash lab/aula.sh <comando>` y `bash lab/rogue.sh <comando>` desde la raíz del repo. Hoy corren en la VM "feeder" (`lab/destino.conf`), donde vive el progreso real.
- **El operador (en la VM):** `aula <comando>` y `rogue <comando>`, después de `bash install.sh`.
- **Pruebas:** `wsl.exe -d Ubuntu --exec bash /mnt/d/Lab-linux-bidimension/pruebas/<prueba>.sh [args]`. Todas usan directorios temporales y no tocan el progreso real. `e2e.sh` corre con `ROGUE_LIBRE=1` (sin candado). En PowerShell no pases `""` como argumento: PowerShell 5.1 lo descarta.

## Contrato de una lección (`aula/lecciones/<id>.sh`)

Metadatos: `LECCION_ID`, `LECCION_TITULO`, `LECCION_ATOMO` (el átomo que desbloquea), `LECCION_MINUTOS`, `LECCION_COMANDOS` y `LECCION_VERSION=2` en las lecciones del estándar completo.

**Versión 2 (el estándar desde 2026-11-26; el piloto es `tee-entrada`).** Las lecciones v1 son un machete: dan la regla pero no construyen el porqué, y el operador falla justo en el mecanismo (quién expande, quién abre el archivo, en qué orden). Una lección v2 agrega:

| Pieza v2 | Regla |
| :-- | :-- |
| `TEORIA_TIT[k]` + `teoria_k` | La teoría **por partes** (3 a 6, de unas 20–45 líneas, ≤ 86 columnas), que se leen con `aula teoria`. El orden típico: **1)** el modelo mental, con una analogía y un dibujo ASCII · **2–4)** cada tema: el mecanismo (quién hace qué y en qué orden), las opciones con su **salida real** y el error típico explicado · **última)** errores típicos con su porqué, machete y "Dónde leerlo" en `man`. Reemplaza a `teoria`. Cada parte remite a sus demos. |
| demos "por dentro" | Al menos uno que deje **ver** el mecanismo, no solo el resultado (`/proc/self/fd`, el prefijo de un mensaje de error, un archivo que se crea aunque el comando falle). Probados en la VM: Ubuntu 26.04 usa uutils y algunos mensajes cambian. |
| `PASO_AYUDA2[n]` | La pista nivel 2, **por dentro**: el mecanismo del paso, hasta la forma del comando con un hueco. `aula pista` da el nivel 1 la primera vez y el 2 después. |
| `PASO_OK[n]` | 3 a 6 líneas: **qué pasó**, **por qué**, y **qué habría pasado** con el error típico. |
| un paso del error típico | Si el tema tiene un error que "funciona" sin avisar, un paso `respuesta` que lo haga correr y pregunte qué salió. |

`pruebas/aula.sh` exige todo eso en las v2 (partes ≥ 3, teoría ≥ 100 líneas, `man` en la última parte, `PASO_AYUDA2` en cada paso, `PASO_OK` ≥ 3 líneas).

| Pieza | Regla |
| :-- | :-- |
| `teoria` | (v1) El concepto, las 5 o 6 opciones clave con un ejemplo cada una, las trampas, y "Dónde leerlo" con la búsqueda exacta en `man`. Unas 30–40 líneas. |
| `preparar` | Crea el escenario FIJO en el directorio actual (sandbox o copia del demo). Determinístico, sin azar: lo variado está en los Desafíos. |
| `DEMO_TIT[n]` `DEMO_CMD[n]` `DEMO_TXT[n]` | Demos que el motor corre de verdad en `~/aula/demo` (una línea = un comando; `DEMO_UNO[n]=1` corre el bloque entero, para here-docs). Muestran la trampa, no solo el camino feliz. Mínimo 2. |
| `PASO_TXT[n]` | El enunciado. Puede nombrar el comando si es lo que se está enseñando; la sintaxis exacta la descubre el operador. |
| `PASO_TIPO[n]` | `estado` (por defecto: función `verificar_n` sobre el sandbox, puede usar `usado REGEX` para exigir un comando), `uso` (`PASO_USO[n]`: una regex ERE que tiene que aparecer en un comando tipeado sin error; `PASO_RC_LIBRE[n]=1` acepta errores) o `respuesta` (`PASO_RESP[n]`: alternativas con `\|`, o `@comando` para calcularla en el sandbox). |
| `PASO_AYUDA[n]` | La explicación de `aula pista`: el concepto y la pieza que falta, no la línea entera. |
| `PASO_SOL[n]` | Una solución. La muestra `aula ver`, la usa `aula reset` para reconstruir los pasos hechos y la usan las pruebas: tiene que ser ejecutable y, en los pasos `respuesta`, su salida es la respuesta. |
| `PASO_OK[n]` | Lo que se ve al superar el paso: qué pasó y por qué. Es la parte que más enseña. |
| `cierre` | 3 o 4 preguntas de "por qué" para cerrar la lección. |

Los pasos se encadenan sobre el mismo sandbox (6 a 12 por lección) y van de lo simple a la trampa principal del átomo que desbloquean. `pruebas/aula.sh` exige que cada paso falle antes de su solución y pase después.

## Contrato de un átomo (`desafios/atomos/<id>.sh`)

Metadatos: `ATOMO_ID`, `ATOMO_TITULO`, `ATOMO_ACTO`, `ATOMO_COMANDOS`, `ATOMO_TIEMPO_BASE` (segundos en nivel 0; el motor lo escala por nivel).

| Función | Regla |
| :-- | :-- |
| `plan` | Usa `NIVEL` y el `RANDOM` sembrado. Define TODO el escenario y las respuestas en variables. Es el **único** lugar donde se usa `rnd`/`elegir`/`barajar`/`tomar`, nunca dentro de `$(…)`. No toca el disco. Define `VARIANTE` (resumen para el DM) y `MUTANTE_APLICA` (0/1). |
| `generar` | Crea el escenario en el directorio actual (la sala, ya vacía). |
| `consigna` | El enunciado: qué y nunca cómo. Sin nombres de comandos. |
| `verificar` | Revisa el **estado final**, no el comando. Usa `inciso`, `pass`, `fail`, `check_eq` y `check_contenido`. Cualquier solución correcta tiene que pasar. Mensajes con esperado/encontrado que no regalen la solución (conteos antes que nombres; `detalle` solo se ve con `ROGUE_DETALLE=1`). |
| `pista1` | Pregunta socrática, sin comandos. |
| `pista2` | Dónde leer: `man X` y la búsqueda exacta (`/-size`). |
| `pista3` | El párrafo de man: `man_opcion PÁGINA -x` para una opción (sirve para GNU y uutils) o `man_extracto PÁGINA REGEX_INICIO REGEX_FIN [MÁX]` para secciones. Ubuntu 26.04 usa coreutils en Rust (uutils), con páginas man de otro formato: autojuego exige que la pista 3 traiga texto real. |
| `solucion` | Una solución comentada y la trampa principal de esa variante. |
| `resolver` | La solución de referencia ejecutable (la usan las pruebas). |
| `mutante` | Un error típico que el verificador tiene que detectar (si `MUTANTE_APLICA=1`). |
| `despues` | Conceptos, banderas para explorar y trampas: el material del "después" del DM. |
| `preguntas` | 3 o 4 preguntas de "por qué". |

La dificultad crece con `NIVEL`: el nivel 0 es la versión base, y las trampas (bordes, ocultos, espacios, señuelos) se suman desde el nivel 1–3. Un átomo nuevo se agrega a `desafios/atomos/orden.txt` (y su lección a `aula/orden.txt`) y, si usa comandos nuevos, sus banderas van a `banderas/catalogo.tsv`.

## Próximos pasos

1. ✅ Acto 0 (la documentación: buscar-ayuda y mas-ayuda) y Acto I–II completos en las dos dimensiones: 17 lecciones del Aula (183 pasos) y 17 átomos de Desafíos.
1b. ✅ Las 15 lecciones en la versión 2 (2026-11-26). Toda lección nueva (Acto III en adelante) se escribe directamente en v2.
2. Modos extra de Desafíos: `/partida` (8 salas, 3 vidas, jefe que combina átomos), `/cazar` (bandera nunca vista, 3 minutos con `man`), `/inverso` (salida → comando).
3. Acto III en adelante (usuarios, permisos, ACL, sudoers, procesos, systemd, discos/LVM, red): lección + átomo con root en la VM feeder, con un snapshot de VMware antes de cada sesión.

## Convenciones

- Todos los `.sh` en LF (ver `.gitattributes`) y UTF-8 **sin BOM**: no edites archivos del repo con `Set-Content`/`Out-File` de PowerShell 5.1 (agregan BOM y rompen los `orden.txt`); usá Bash o las herramientas de edición. Fechas de los motores en hora de Argentina.
- No hagas commits por tu cuenta salvo que el operador lo pida; sugerí commitear `progreso/` y `bitacora/` al terminar el día.
