# CLAUDE.md · lab-linux-bidimension · Aula + Desafíos + Despacho + Gimnasio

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

1. **El operador resuelve.** Nunca crees, modifiques ni borres nada en `~/rogue/sala`, `~/aula/sandbox` ni `~/gimnasio/sala`, ni en los servidores `aud-*` del Despacho (ni en sus papeles), y nunca ejecutes `resolver`/`mutante` de los átomos fuera de `pruebas/`.
2. **Los motores son la fuente de verdad.** `progreso/estado.json` solo lo escribe `bin/rogue`, `progreso/aula.json` solo `bin/aula`, `progreso/auditor.json` solo `bin/auditor` y `progreso/gimnasio.json` solo `bin/gim`. Nunca los edites a mano.
3. **Cero spoilers en los Desafíos** con la sala abierta: no cites `desafios/atomos/*.sh`; las pistas salen de `rogue pista`. En el Aula sí se explica (ver la skill `/aula`).
4. **Cada cambio** en un átomo se valida con `pruebas/autojuego.sh <átomo> 10`, y en una lección con `pruebas/aula.sh <lección>`, antes de darlo por bueno.

## Mapa

| Ruta | Qué es |
| :-- | :-- |
| `bin/aula` | motor del Aula: mapa, empezar, teoria, demo, paso, check, responder, pista, ver, reset, cerrar, salir, bitacora, pausa, historial, tutor |
| `bin/rogue` | motor de los Desafíos: kata, sala, check, pista, reiniciar, rendirse, siguiente, estado, banderas, historial, dm, y los modos extra cazar e inverso |
| `bin/auditor` | motor del Despacho: mapa, norma, control, practica, encargo [--campo], carta, guia, conectar, prueba, responder, check, pista, ver, papeles, cerrar, informe, reset, salir, historial, tutor |
| `bin/gim` | motor del Gimnasio (práctica a pedido): lista, empezar EJ… [-r RONDAS] [-n NIVEL], repaso [CUÁNTOS], consigna, check, pista, reiniciar, solucion, siguiente, salir, historial, dm. Carga `bin/rogue` como biblioteca y apunta `ATOMOS_DIR` a `gimnasio/ejercicios` |
| `gimnasio/ejercicios/<id>.sh` · `gimnasio/ejercicios/orden.txt` | los ejercicios del Gimnasio (contrato de átomo, `ATOMO_ACTO="gim"`): los escribe Claude cuando el operador pide practicar algo |
| `auditor/casos/<id>.sh` · `auditor/orden.txt` · `auditor/plantilla-hallazgos.md` | los encargos del Despacho, su orden y la plantilla de los papeles de trabajo |
| `auditor/norma/` | la norma: `capsulas.sh` (ISO 27001 en 4 cápsulas), `anexo-a.tsv` (los 93 controles, con nombres propios), `fichas.txt` (los controles de los encargos) y `practica.tsv` (situación → control) |
| `motor/lib.sh` | azar determinístico y helpers de verificación (`pass`, `fail`, `check_eq`, `check_contenido`, `check_conjunto`, `check_numero`, `check_existe`, `check_falta`); comandos de root simulados (`simular`, `leer_opciones`, `conjunto_lista`); procesos de práctica (`programa_practica`, `vivos_aqui`, `esperar_listos`, `limpiar_practica`) |
| `desafios/inverso.sh` | los retos del modo inverso (`inv_<id>`: arma archivos y define `INV_REF`, el comando de referencia) |
| `motor/hook.bash` | registra comandos en `~/.rogue/historial.log`, solo con una kata (`~/.rogue/activo`), una lección (`~/.rogue/aula-activa`) o una rutina del Gimnasio (`~/.rogue/gim-activo`) en curso |
| `aula/lecciones/<id>.sh` · `aula/orden.txt` | lecciones y su orden |
| `desafios/atomos/<id>.sh` · `desafios/atomos/orden.txt` | átomos y su orden de aparición |
| `banderas/catalogo.tsv` | banderas por comando para el mapa de cobertura (cuenta lo tipeado en las dos dimensiones) |
| `progreso/auditor.json` | el progreso del Despacho (encargos guiados aprobados y partidas de campo); solo lo escribe `bin/auditor` |
| `progreso/gimnasio.json` | el registro del Gimnasio (la rutina en curso y `.salas`: ejercicio, nivel, ronda, segundos, pistas, checks, resultado); no toca el repaso espaciado |
| `progreso/estado.json` · `progreso/aula.json` | progreso de los Desafíos y del Aula (se versionan). Cada sala guarda su hora de inicio y cada lección cerrada, en qué pasos hubo pista o solución: de ahí salen las preguntas de `aula bitacora` |
| `lab/rogue.sh` · `lab/aula.sh` · `lab/auditor.sh` · `lab/gim.sh` · `lab/destino.conf` | puente Windows → la VM por SSH (o WSL) |
| `pruebas/aula.sh` · `pruebas/e2e-aula.sh` · `pruebas/autojuego.sh` · `pruebas/e2e.sh` · `pruebas/modos.sh` · `pruebas/auditor.sh` · `pruebas/norma.sh` · `pruebas/gimnasio.sh` | control de calidad |
| `.claude/skills/aula/` · `.claude/skills/kata/` · `cazar/` · `inverso/` · `auditor/` · `gimnasio/` | el Tutor, el Custodio (kata y los modos extra), el Socio (el Despacho) y el Entrenador (el Gimnasio) |
| `docs/hoja-de-ruta.md` | la guía de uso diario |

## Cómo se ejecuta

- **Claude (Windows, Git Bash):** `bash lab/aula.sh <comando>` y `bash lab/rogue.sh <comando>` desde la raíz del repo. Hoy corren en la VM "feeder" (`lab/destino.conf`), donde vive el progreso real.
- **El operador (en la VM):** `aula <comando>`, `rogue <comando>`, `auditor <comando>` y `gim <comando>`, después de `bash install.sh` (que crea los lanzadores). Claude consulta el Gimnasio con `bash lab/gim.sh <comando>`.
- **Pruebas:** `wsl.exe -d Ubuntu --exec bash /mnt/d/Lab-linux-bidimension/pruebas/<prueba>.sh [args]`. Todas usan directorios temporales y no tocan el progreso real. `e2e.sh` corre con `ROGUE_LIBRE=1` (sin candado). En PowerShell no pases `""` como argumento: PowerShell 5.1 lo descarta. Desde Git Bash, anteponé `MSYS_NO_PATHCONV=1` (si no, convierte `/mnt/d/…` en una ruta de Windows y la prueba no arranca).
- **Pruebas en la VM** (las de LXD y Docker solo corren ahí): copiá el repo sin `.git` (`tar --exclude=.git -czf /tmp/lab.tgz .`), mandalo por `scp`, extraelo en un directorio temporal de la VM y corré `bash pruebas/<prueba>.sh` desde ahí. Nunca pruebes en `~/lab-linux-bidimension` de la VM: ahí está el progreso del operador. Una sala de un átomo LXD tarda 20–40 s (restaura el contenedor): `autojuego.sh <átomo> 10` lleva media hora, corrélo en segundo plano.
- **Actualizar la VM** (no tiene credenciales de GitHub): `git bundle create /tmp/lab.bundle <commit-de-la-VM>..main`, `scp`, y en la VM `git fetch /tmp/lab.bundle main && git merge --ff-only FETCH_HEAD && git update-ref refs/remotes/origin/main HEAD`. El commit de la VM sale de `git log -1` allá (si el bundle dice "lacks prerequisite", la VM está más atrás).
- **SSH a la VM:** `ssh -i ~/.ssh/technova_auditor -o IdentitiesOnly=yes -o BatchMode=yes feeder@IP` (la IP está en `lab/destino.conf`).
- **Pruebas del Despacho** (solo en la VM, con LXD y disco libre): en una copia del repo, como las de LXD, `bash pruebas/auditor.sh [encargo] [semillas]`. Usa los servidores `aud-qa-*` y un progreso temporal; cada partida tarda unos 20 s. Sin LXD, `armar` y `PRUEBA_CALC` se pueden probar en una carpeta (reemplazando `/srv` y `/var/log` por la carpeta).

## Contrato de una lección (`aula/lecciones/<id>.sh`)

Metadatos: `LECCION_ID`, `LECCION_TITULO`, `LECCION_ATOMO` (el átomo que desbloquea), `LECCION_MINUTOS`, `LECCION_COMANDOS` (los comandos que la lección ENSEÑA: de ahí sale el control de adelantos), `LECCION_VERSION` (2, 3 o 4, ver abajo) y, si hace falta, `LECCION_ADELANTA`. Si la lección necesita programas que pueden no estar instalados: `LECCION_REQUIERE="setfacl getfacl"` y `LECCION_INSTALAR="sudo apt install acl"` (`aula empezar` se niega con la indicación, `aula mapa` lo marca y las pruebas la omiten en esa máquina). Las de root declaran `LECCION_LXD=1` o `LECCION_NECESITA_LAB=1` (ver "Con root", más abajo).

**Las lecciones se citan por NOMBRE, nunca por número:** "(lección de enlaces)", "como en la lección de crear y copiar". El orden cambia cada vez que se agrega un acto (el Acto 0 y el II½ corrieron todos los números): el 2026-11-28 había 82 citas numéricas apuntando a la lección equivocada.

**Versión 2 (el estándar desde 2026-11-26; el piloto es `tee-entrada`).** Las lecciones v1 son un machete: dan la regla pero no construyen el porqué, y el operador falla justo en el mecanismo (quién expande, quién abre el archivo, en qué orden). Una lección v2 agrega:

| Pieza v2 | Regla |
| :-- | :-- |
| `TEORIA_TIT[k]` + `teoria_k` | La teoría **por partes** (3 a 6, de unas 20–45 líneas, ≤ 86 columnas), que se leen con `aula teoria`. El orden típico: **1)** el modelo mental, con una analogía y un dibujo ASCII · **2–4)** cada tema: el mecanismo (quién hace qué y en qué orden), las opciones con su **salida real** y el error típico explicado · **última)** errores típicos con su porqué, machete y "Dónde leerlo" en `man`. **Todo comando y toda bandera que pidan los pasos se explica en la teoría** (qué hace, sus banderas, y la confusión típica: `-T` contra `-t`), aunque se haya visto en otra lección: el operador no debería tener que adivinar con `--help` en la sala. Reemplaza a `teoria`. Cada parte remite a sus demos. |
| demos "por dentro" | Al menos uno que deje **ver** el mecanismo, no solo el resultado (`/proc/self/fd`, el prefijo de un mensaje de error, un archivo que se crea aunque el comando falle). Probados en la VM: Ubuntu 26.04 usa uutils y algunos mensajes cambian. |
| `PASO_AYUDA2[n]` | La pista nivel 2, **por dentro**: el mecanismo del paso, hasta la forma del comando con un hueco. `aula pista` da el nivel 1 la primera vez y el 2 después. |
| `PASO_OK[n]` | 3 a 6 líneas: **qué pasó**, **por qué**, y **qué habría pasado** con el error típico. |
| un paso del error típico | Si el tema tiene un error que "funciona" sin avisar, un paso `respuesta` que lo haga correr y pregunte qué salió. |

`pruebas/aula.sh` exige todo eso en las v2 (partes ≥ 3, teoría ≥ 100 líneas, `man` en la última parte, `PASO_AYUDA2` en cada paso, `PASO_OK` ≥ 3 líneas).

**Versión 3: la lección corta (el estándar desde 2026-11-29; las 45 lecciones son v3).** Las v2 de 45–55 minutos le pesaban al operador: fhs metía unas 20 carpetas y usaba `findmnt`, `tr`, `sort` y `for` antes de sus lecciones. Una v3 tiene todo lo de la v2, pero:

| Regla v3 | Qué exige `pruebas/aula.sh` |
| :-- | :-- |
| ~30 minutos | `LECCION_MINUTOS` ≤ 35 · 6 a 9 pasos · teoría de 3 a 5 partes y 60 a 130 líneas, ≤ 100 columnas |
| poca cosa nueva por vez | unos 5 comandos nuevos y 15 banderas como mucho; si no entra, se parte en dos lecciones, cada una con su átomo (fhs / fhs-sistema, grep / grep-regex, awk-campos / awk-cuentas) |
| **sin adelantos** | cada comando de `PASO_SOL` y `DEMO_CMD` ya se enseñó: el que se enseña es el de la primera lección (en orden) que lo tiene en `LECCION_COMANDOS`. Un adelanto inevitable se declara en `LECCION_ADELANTA="bash readlink"`, con un comentario arriba que diga dónde se explica, y se explica en el lugar (en la teoría o en el `DEMO_TXT`: "(chmod +x le da permiso de ejecución: lección de permisos)") |
| ejemplos sin datos del operador | el usuario de los ejemplos es `alumno` (`/home/alumno`, `alumno alumno` en `ls -l`) y la red, `192.168.1.50/24` con router `192.168.1.1`; nunca el usuario ni la IP de la VM real |

Un paso `respuesta` cuya respuesta se calcula con una tubería usa una función: `PASO_RESP` separa alternativas con `|`, así que `@head … | tail …` se rompe (`_linea42() { …; }` y `PASO_RESP[4]='@_linea42'`).

**Versión 4: la cápsula (el estándar desde la noche del 2026-11-29; 93 de las 98 lecciones).** El operador pidió ir "por partes": una v3 de 30 minutos todavía metía 3 o 4 temas (fhs: diez carpetas). Una cápsula es un solo tema:

| Regla v4 | Qué exige `pruebas/aula.sh` |
| :-- | :-- |
| ~20 minutos, un tema | `LECCION_MINUTOS` ≤ 25 · 4 a 7 pasos · teoría de 2 a 4 partes y 35 a 90 líneas (la última, con `man `), ≤ 100 columnas |
| cinco cosas nuevas como mucho | `LECCION_APRENDES='a; b; c'`: de 2 a 5 cosas, separadas por `;` (adentro de cada una no va ningún `;`). `aula empezar` las muestra como "Lo nuevo de esta lección". Entre comillas simples si tiene `$` |
| series | un tema grande es una serie de 2 o 3 cápsulas en `aula/orden.txt` (fhs-etc → fhs-usr → fhs-var). Solo la última tiene `LECCION_ATOMO`; las otras lo dejan vacío (`aula empezar` dice "es parte de una serie"). Cada desafío lo desbloquea alguna lección: `pruebas/aula.sh` lo controla |
| cada parte arranca sola | la parte 2 o 3 arma en `preparar` el estado que dejaban los pasos de la parte anterior (el repositorio con sus commits, la clave instalada en `lab`, el enlace duro…), y su teoría abre con un "Repaso de la parte 1" de una o dos líneas |
| títulos y citas | el título dice la serie: "La FHS 2/3: …". Se cita "(parte 2)" o "(lo viste en la parte 1)" dentro de la serie, y por nombre de lección afuera |

Al partir una lección vieja, la primera cápsula conserva su id (si el operador ya la había aprobado, sigue aprobada: es la misma parte) y las otras son ids nuevos. Las lecciones que ya eran de un solo tema siguen en v3 (primeros-pasos, ver-archivos, grep, grep-regex, awk-cuentas).

| Pieza | Regla |
| :-- | :-- |
| `teoria` | (v1) El concepto, las 5 o 6 opciones clave con un ejemplo cada una, las trampas, y "Dónde leerlo" con la búsqueda exacta en `man`. Unas 30–40 líneas. |
| `preparar` | Crea el escenario FIJO en el directorio actual (sandbox o copia del demo). Determinístico, sin azar: lo variado está en los Desafíos. |
| `DEMO_TIT[n]` `DEMO_CMD[n]` `DEMO_TXT[n]` | Demos que el motor corre de verdad en `~/aula/demo` (una línea = un comando; `DEMO_UNO[n]=1` corre el bloque entero, para here-docs). Muestran la trampa, no solo el camino feliz. Mínimo 2. `DEMO_ERROR_OK[n]=1` si la demo muestra un error de sintaxis a propósito. `pruebas/aula.sh` marca la línea que falla sin mostrar nada (salvo que escriba a un archivo): el operador la copiaría y no vería nada. |
| `PASO_TXT[n]` | El enunciado. Puede nombrar el comando si es lo que se está enseñando; la sintaxis exacta la descubre el operador. |
| `PASO_TIPO[n]` | `estado` (por defecto: función `verificar_n` sobre el sandbox, puede usar `usado REGEX` para exigir un comando), `uso` (`PASO_USO[n]`: una regex ERE que tiene que aparecer en un comando tipeado sin error; `PASO_RC_LIBRE[n]=1` acepta errores) o `respuesta` (`PASO_RESP[n]`: alternativas con `\|`, o `@comando` para calcularla en el sandbox). |
| `PASO_AYUDA[n]` | La explicación de `aula pista`: el concepto y la pieza que falta, no la línea entera. |
| `PASO_SOL[n]` | Una solución. La muestra `aula ver`, la usa `aula reset` para reconstruir los pasos hechos y la usan las pruebas: tiene que ser ejecutable y, en los pasos `respuesta`, su salida es la respuesta. |
| `PASO_OK[n]` | Lo que se ve al superar el paso: qué pasó y por qué. Es la parte que más enseña. |
| `cierre` | 3 o 4 preguntas de "por qué" para cerrar la lección. |

Los pasos se encadenan sobre el mismo sandbox (6 a 12 por lección) y van de lo simple a la trampa principal del átomo que desbloquean. `pruebas/aula.sh` exige que cada paso falle antes de su solución y pase después.

## Contrato de un átomo (`desafios/atomos/<id>.sh`)

Metadatos: `ATOMO_ID`, `ATOMO_TITULO`, `ATOMO_ACTO`, `ATOMO_COMANDOS`, `ATOMO_TIEMPO_BASE` (segundos en nivel 0; el motor lo escala por nivel), y opcionales `ATOMO_REQUIERE` / `ATOMO_INSTALAR` (como en las lecciones: `armar_cola` saltea el átomo si falta algo y `rogue estado` lo marca).

| Función | Regla |
| :-- | :-- |
| `plan` | Usa `NIVEL` y el `RANDOM` sembrado. Define TODO el escenario y las respuestas en variables. Es el **único** lugar donde se usa `rnd`/`elegir`/`barajar`/`tomar`, nunca dentro de `$(…)`. No escribe en el disco (leer, sí: `id`, `[ -e ]`). Define `VARIANTE` (resumen para el DM) y `MUTANTE_APLICA` (0/1). |
| `limpiar` | (opcional) Saca lo que la sala deja FUERA de ella: unidades `rogue-*` de systemd, servidores, procesos. El motor lo llama sin `plan` (al pasar de sala, terminar o abandonar la kata) y autojuego al final de cada átomo: no puede depender de variables de `plan`. |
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

La dificultad crece con `NIVEL`: el nivel 0 es la versión base, y las trampas (bordes, ocultos, espacios, señuelos) se suman desde el nivel 1–3. Un átomo nuevo se agrega a `desafios/atomos/orden.txt` (y su lección a `aula/orden.txt`) y, si usa comandos nuevos, sus banderas van a `banderas/catalogo.tsv` (también subcomandos sin guion: `apt update`, `systemctl status`, `ps aux`).

**Sin root (actos III y IV).** Lo que pide `sudo` se escribe en un script y se revisa con `simular SCRIPT CMD…`: corre el script con esos comandos (y `sudo`) reemplazados por grabadoras y sin `PATH`, y devuelve una línea por llamada (`cmd<TAB>arg1<TAB>…`); `leer_opciones` entiende `-abc`, `-sVALOR`, `--larga VALOR` y `--larga=VALOR`. systemd se practica con `systemctl --user` (unidades `aula-*` y `rogue-*`). Los procesos de una sala se crean con `programa_practica NOMBRE MINUTOS [CUERPO]`: cada uno lleva un guardia que lo termina con KILL si pasa el tiempo o cambia la sala, aunque esté detenido. Todo lo que se lance en segundo plano desde `generar` o una demo tiene que soltar la terminal y los pipes (`( … ) </dev/null >/dev/null 2>&1 &`, con `exec` adentro): si no, el que lo llamó con `$( )` espera para siempre.

**Con root (Acto V): el contenedor `lab`.** `LECCION_LXD=1` / `ATOMO_LXD=1`: los pasos se hacen adentro del contenedor LXD `$LAB` (`lab`; en las pruebas, `lab-qa` y `lab-qa-aula`, nunca `lab`). `preparar` y `generar` empiezan con `lab_restaurar` (vuelve al snapshot `limpio` y espera a cloud-init) y arman el escenario con `en_lab "…"`; los verificadores leen el estado con `en_lab` (`getent`, `stat`, `sudo -l -U`). Las soluciones de referencia son lo que se tipea ADENTRO: `aula reset` y las pruebas las corren con `lxc exec`. En una lección LXD no hay pasos `uso` (el historial de adentro no se registra). En las soluciones y demos se escribe `$LAB` sin comillas: `aula ver` lo muestra como `lab`. Docker va en otro contenedor, `$DOCKER` (`docker`, con `security.nesting=true`), con `en_docker` y `ATOMO_DOCKER=1`. Una lección o un átomo que trabaja desde la VM pero necesita `lab` (ssh) declara `LECCION_NECESITA_LAB=1` / `ATOMO_NECESITA_LAB=1`. El almacenamiento de LXD es btrfs (`lab`, 6 GB): con `dir`, cada snapshot copia el sistema entero y llena el disco de la VM. Ubuntu 26.04: sudo es `sudo-rs` (el clásico, `sudo.ws`) y `chown` es de uutils (`gnuchown`, el de GNU); probá cada comportamiento en el contenedor antes de enseñarlo. `lxc launch` (y `lxc init`) leen una configuración YAML de la entrada estándar cuando no es una terminal: `aula reset` y las pruebas corren las soluciones con `</dev/null`, y cualquier script que lance contenedores dentro de un `while read` tiene que hacer lo mismo (la lección lxd falló así cuando dejó de ser la última del orden).

## El Despacho: la tercera dimensión (`bin/auditor`, `/auditor`)

Pedido del operador (2026-12-08): "un aula de nivel 2 o 3, modo auditor, con todo lo aprendido puesto en marcha". Es abogado y va por un puesto GRC (ISO 27001): aprende Linux para ver lo que audita. El Despacho son **encargos de auditoría** a clientes ficticios:
- El motor levanta el servidor del cliente en un contenedor LXD `aud-<id>`, a partir de su snapshot `limpio`, con la cuenta `auditor` de solo lectura y fallas plantadas al azar.
- El operador entra con `auditor conectar`, junta evidencia con los comandos que ya aprendió y escribe sus hallazgos en `~/papeles/hallazgos.md`, adentro del servidor.
- El motor cruza cada hallazgo con las fallas: un hallazgo apunta a una falla si su `Objeto` nombra la clave de la falla y su `Control` está entre los aceptados. Lo que no apunta a ninguna es un falso positivo.
- El informe queda en `~/auditoria/<id>/<fecha>-<modo>/` de la VM.
- Hay dos modos. El **guiado** trae una guía por partes y pruebas una por una; es la primera vez y es obligatorio. El **de campo** trae solo la carta: otras fallas cada vez, y se califica al entregar.
- Claude es **el Socio**: guía el método y exige la redacción. En el modo de campo no revela las fallas.

**Contrato de un encargo (`auditor/casos/<id>.sh`).**

Metadatos:
- `CASO_ID`, `CASO_TITULO`, `CASO_CLIENTE` (ficticio), `CASO_CONTROLES`, `CASO_MINUTOS`.
- `CASO_REQUIERE`: las lecciones del Aula que lo abren (el candado).
- `CASO_PROMPT`: el prompt de la cuenta auditor.

| Función o array | Regla |
| :-- | :-- |
| `plan` | Como en los átomos: el único lugar con azar (`rnd`, `elegir`, `barajar`, `tomar`), con `FECHA_AUD` (la fecha del encargo) para las fechas. Elige de 3 a 5 fallas de un repertorio de 7 u 8 (`FALLAS`) y define las respuestas (`PRUEBA_RESP`), los textos que dependen del escenario y `PRUEBA_CALC`. |
| `fallas` | Una línea por falla plantada: `clave<TAB>controles aceptados<TAB>riesgo<TAB>prueba<TAB>descripción`. La clave puede tener alternativas con `\|` y se busca adentro del Objeto, sin distinguir mayúsculas: tiene que ser inconfundible (una fecha, una IP con el último octeto de 3 cifras, un usuario que no esté contenido en otro). |
| `armar` | Crea el escenario en una carpeta vacía que hace de raíz del servidor (`srv/…`, `var/log/…`). Sin azar: lo "variado" sale de `plan` o de un hash fijo, como `_h` en registros. El motor lo copia con tar (`--no-overwrite-dir`, dueño root). |
| `ajustes` | Imprime los comandos que corren como root adentro del servidor después de copiar: permisos, grupos (el auditor en `adm` para leer los logs), servicios que hay que apagar (rsyslog y logrotate, para que no toquen los registros). |
| `encargo` · `bienvenida` · `cierre` | La carta (cliente, contexto, alcance, objetivos, criterios, acceso, entregable), el cartel al entrar y 3 o 4 preguntas de "por qué". |
| `GUIA_TIT[k]` + `guia_k` | El método por partes (3 o 4), ≤ 100 columnas: qué exige el control, qué evidencia lo prueba, con qué comandos YA aprendidos, cómo se redacta y el marco legal. La última, con "Dónde leerlo". |
| `PRUEBA_TXT/AYUDA/AYUDA2/SOL/OK[n]` | Las pruebas del modo guiado. `PRUEBA_TIPO[n]=papeles` es la última: pasar los hallazgos en limpio; se aprueba con todas las fallas, cada una con su control, y ningún falso positivo. Las demás son preguntas: la respuesta es "ninguno" si esa falla no salió en la partida. `PRUEBA_TXT` se declara arriba (de ahí sale la cantidad de pruebas); `plan` puede reescribir el texto. |
| `PRUEBA_CALC[n]` | Solo para las pruebas: la respuesta calculada **en el servidor, por otro camino**. Una salida vacía vale "ninguno". Si no coincide con `PRUEBA_RESP`, el escenario está mal armado. |

**Reglas del Despacho:**
- Nunca toques los servidores `aud-*` ni los papeles del operador.
- Las pruebas usan `aud-qa-*`, con `AUDITOR_CT=aud-qa`.
- Un encargo usa solo comandos ya enseñados antes de su candado; `pruebas/auditor.sh` lo controla sobre `PRUEBA_SOL`.
- Los clientes son ficticios y lo dicen. Las citas legales son las que están verificadas en los encargos (Ley 25.326, arts. 2, 4 inc. 7, 9 y 10; Ley 26.529, art. 18; Res. AAIP 47/2018) y los controles del Anexo A de ISO/IEC 27001:2022.
- La norma (`auditor/norma/`) está escrita con palabras propias: nunca copies texto de ISO/IEC 27001 o 27002. Todo control que un encargo acepte en `fallas` necesita su ficha en `fichas.txt`; `bash pruebas/norma.sh` lo controla (con 30 semillas por encargo), junto con la numeración de los 93, la práctica y el ancho de 100 columnas. Corre en WSL o en la VM, sin LXD.
- El operador no sabía nada de ISO 27001 (2026-12-08): por eso existen `auditor norma` (antes del primer encargo), `auditor control` (consulta) y `auditor practica` (repaso). Cuando un encargo sume controles nuevos, sumá sus fichas y dos o tres situaciones a la práctica.

## El Gimnasio: práctica a pedido (`bin/gim`, `/gimnasio`)

Pedido del operador (2026-12-09): "un lugar de práctica donde te pueda pedir ejercicios que se generen como la kata, para practicar lo que te pida, como el -Rl de grep y lo de sha256sum". El Gimnasio es **volumen sobre un punto flojo que elige el operador**: no enseña (eso es el Aula) ni lleva repaso espaciado (eso son los Desafíos).

- El operador le dice a Claude qué quiere practicar. Claude busca en `gim lista`; si no hay un ejercicio que lo cubra, lo escribe en `gimnasio/ejercicios/<id>.sh` con el **contrato de un átomo** (`ATOMO_ACTO="gim"`, un comentario arriba con el pedido y la fecha), lo suma a `gimnasio/ejercicios/orden.txt`, lo prueba con `pruebas/gimnasio.sh <id> 6`, lo commitea y actualiza la VM.
- El operador juega con `gim empezar EJ… [-r RONDAS] [-n NIVEL]` en `~/gimnasio/sala`: cada ronda repite todos los ejercicios en otro orden, con otra semilla y un nivel más (por defecto 3 rondas: niveles 0, 1 y 2). Las pistas no cuestan nada; `gim reiniciar` arma la misma sala desde cero (misma semilla, el reloj sigue y queda anotado en `reinicios`); `gim solucion` cierra el ejercicio con la solución a la vista.
- `bin/gim` carga `bin/rogue` como biblioteca (`en_atomo`, `preparar_sala`, `atomo_meta`) y cambia `ATOMOS_DIR`, `SALA` y `ESTADO`: nunca escribe `progreso/estado.json`. Las pruebas usan `GIM_SALA`, `ROGUE_DATA` y `ROGUE_HOME` temporales.
- **Temas de los Desafíos en el Gimnasio** (2026-12-28, pedido del operador: "si no los repito en gimnasio, algunos se me olvidan"): `bin/gim` reemplaza `atomo_archivo` y encuentra primero `gimnasio/ejercicios/<id>.sh` y después `desafios/atomos/<id>.sh`. Un átomo se abre solo si su lección está aprobada en `aula.json`, así que los temas nuevos entran sin tocar nada. Por eso un ejercicio propio **no puede llamarse igual que un átomo** (`pruebas/gimnasio.sh` lo controla). Si el tema tiene `limpiar()`, `gim` lo corre al cerrar la sala.
- `gim repaso [CUÁNTOS] [-n NIVEL]` arma una ronda (5 temas, nivel 2) con lo que hace más tiempo que no se practica: compara la última fecha en `gimnasio.json` y en `estado.json` (que solo lee).
- Un ejercicio se enfoca en lo pedido y en sus vecinas (si pidió `grep -Rl`: `-r`, `-l`, `-L`, `-i`, contar archivos), usa solo comandos ya vistos en el Aula (una alternativa con algo nuevo, como `$( )`, va explicada en `solucion`) y su verificador acepta cualquier solución correcta (rutas con o sin la carpeta de adelante).
- Los ejercicios se versionan: son una biblioteca que crece con lo que el operador pide.

## Próximos pasos

1. ✅ Acto 0 (la documentación: buscar-ayuda y mas-ayuda) y Acto I–II completos en las dos dimensiones.
1b. ✅ Las 15 lecciones en la versión 2 (2026-11-26). Toda lección nueva se escribe directamente en v2.
1c. ✅ Acto III (permisos, umask-grupos, bits-especiales, acl, usuarios-grupos) y Acto IV (procesos, systemd, paquetes, red, discos), sin root (2026-11-27). En total: 28 lecciones (311 pasos) y 28 átomos (con fhs, agregada al Acto 0 el 2026-11-28).
2. ✅ Modos `/cazar` (bandera nunca vista, 3 minutos con `man`) e `/inverso` (salida → comando). Falta `/partida` (8 salas, 3 vidas, jefe que combina átomos).
3. ✅ Acto V (2026-11-28), con root en el contenedor LXD `lab`: lxd, cuentas, duenos, sudoers, docker y ssh. Acto II½ (entorno, scripts, bucles, cron, git, vim). En total: 40 lecciones (437 pasos) y 40 átomos. Falta: mount/fstab, LVM, firewall, sshd_config, systemd del sistema.
4. ✅ Auditoría de las 40 lecciones (2026-11-28), después de que el operador se trabó en fhs por no tener explicado `findmnt` (`-T` contra `-t`) y por una demo que no mostraba nada: teoría de fhs completada, las citas entre lecciones pasaron a nombres, la regla "todo comando y bandera de los pasos está en la teoría" y la detección de líneas mudas en las demos.
5. Lecciones progresivas y de ~30 minutos (pedido del operador, 2026-11-29: "no comerme todos los directorios en una sola aula").
   - ✅ **Etapa 1:** versión 3 y control de adelantos en `pruebas/aula.sh`; Acto 0 nuevo con `primeros-pasos` (pwd, cd, ls, rutas, `>`) y `ver-archivos` (cat, less, head, tail, wc, `|`, `>>`), cada una con su átomo; fhs partida en `fhs` (las carpetas de todos los días, Acto 0) y `fhs-sistema` (/proc, /dev, /boot, /var/lib, findmnt; al principio del Acto IV), con sus dos átomos; buscar-ayuda y mas-ayuda sin `sed`, `col`, `tar`, `zcat` ni `cut`; el usuario y la IP de la VM fuera de las lecciones. En total: 43 lecciones (458 pasos) y 43 átomos.
   - ✅ **Etapas 2 y 3** (la noche del 2026-11-29, con el operador durmiendo): las 45 lecciones en v3. Partidas en dos, cada una con su átomo nuevo: grep-regex → `grep` (opciones y anclar a la estructura) + `grep-regex` (el lenguaje), y awk-campos → `awk-campos` (campos, condiciones, sumas) + `awk-cuentas` (arrays, promedio, máximo). Las demás se recortaron a 9 pasos (se sacaron los que repetían una demo o una lección anterior) y a ≤ 130 líneas de teoría (la última parte, "errores típicos, machete y dónde leerlo", quedó en unas 15–25 líneas). Los adelantos que quedaban se reemplazaron o se declararon en `LECCION_ADELANTA` con su explicación. En total: 45 lecciones (393 pasos) y 45 átomos.
   - ✅ **Etapa 4: las cápsulas** (2026-11-29, a pedido del operador: "partirla en partes para afianzarla mejor"). La versión 4 (un tema, ~20 minutos, hasta cinco cosas nuevas en `LECCION_APRENDES`) y las series: 40 lecciones partidas en 2 o 3 cápsulas (fhs en fhs-etc, fhs-usr y fhs-var; fhs-sistema en fhs-datos, fhs-virtual y fhs-montajes; y así con todas las que mezclaban temas). El desafío de cada tema lo desbloquea la última cápsula de su serie. En total: 98 lecciones (470 pasos) y los mismos 45 átomos.

6. **El Despacho** (2026-12-08, pedido del operador: "modo auditor", trabajo real con lo aprendido). ✅ Motor `bin/auditor`, el Socio (`/auditor`), `pruebas/auditor.sh` y dos encargos: `respaldos` (clínica: 8.13, 8.10, 8.32, 8.9, 8.33; se abre con find, tar, huellas, diff y cmp) y `registros` (estudio contable: 8.15, 8.16, 5.15–5.18, 5.25, 6.5, 8.2; se abre con grep, sort, uniq, cut y awk). Faltan, a medida que el operador llegue a esas lecciones: `cuentas` (Acto III: altas y bajas, UID 0, permisos 777, setuid, ACL; 5.15–5.18, 8.2, 8.3), `servidor-web` (Actos IV y V: puertos y servicios de más, paquetes sin actualizar, sshd con root y contraseña, timers de respaldo apagados; 8.8, 8.9, 8.20, 8.5) y `seguimiento` (con root: remediar lo hallado y volver a probar).
7. **El Gimnasio** (2026-12-09, pedido del operador: practicar a pedido lo que se le traba). ✅ Motor `bin/gim`, el Entrenador (`/gimnasio`), `pruebas/gimnasio.sh` y los dos primeros ejercicios: `grep-lista` (grep -r/-l/-L/-i, contar archivos) y `sha-iguales` (huellas para encontrar copias idénticas, con trampas de mismo tamaño, espacio final y CRLF). Después, `regex-grupos` (grep -oE con `( )+`, `( ){3}` y `(a|b)`: emails con dominios de varias partes, IPs entre versiones y precios, métodos a /api/). El 2026-12-10, a pedido del operador ("sumar las nuevas aulas al gim"), tres más con lo de sort, uniq, cut y tr: `ranking`, `sort-claves` y `cortar-limpiar`. El 2026-12-11, `finales-linea` (lección 36: CRLF, el `\r` en scripts y CSV). El 2026-12-12, `sed-sustituir` (lección 37: `s///`, `g`, anclar, grupos) , `sed-direcciones` (lección 38: `-n`/`p`, `d`, direcciones y rangos) y `sed-en-el-lugar` (lección 39: `-i`, `-i.bak`, varios archivos y el enlace duro). El 2026-12-26, la serie de awk con datos de un firewall: `awk-columnas` (lección 40), `awk-condiciones` (41) y `awk-agrupar` (42), con los errores que tuvo en las lecciones como casos del barrido. El 2026-12-27, la serie de binarios: `bytes-firmas` (lección 43, con la posición de `xxd`, que en la bitácora quedó confundida), `base64-ida-vuelta` (44) y `codificar-cifrar` (45). Los textos cifrados son fijos, hechos con una clave que no se guardó. El 2026-12-28, a pedido del operador ("todas las temáticas aprendidas en aula"), los temas de los Desafíos abiertos en `gim`, `gim repaso` y seis ejercicios con lo que ninguna sala practicaba: `patrones`, `find-preguntas`, `find-actuar`, `enlaces-arreglar`, `tar-sacar` y `parches`. La tabla ejercicio → lecciones está en el README.

## Convenciones

- Todos los `.sh` en LF (ver `.gitattributes`) y UTF-8 **sin BOM**: no edites archivos del repo con `Set-Content`/`Out-File` de PowerShell 5.1 (agregan BOM y rompen los `orden.txt`); usá Bash o las herramientas de edición. Fechas de los motores en hora de Argentina.
- No hagas commits por tu cuenta salvo que el operador lo pida; sugerí commitear `progreso/` y `bitacora/` al terminar el día.
- **Cambios de texto en muchas lecciones a la vez** (con sed, perl o un script): después corré `bash -n` en cada una, comprobá que todas siguen teniendo `^LECCION_ID=` y que la cantidad de asignaciones de primer nivel (`^[A-Z_]*=` o `^[A-Z_]*\[`) es la misma que en `HEAD`, y mirá en `git diff` que no cambió ninguna línea de código (`PASO_SOL`, `DEMO_CMD`, `verificar_n`) ni de comentario. Un reacomodo de renglones automático ya metió un `LECCION_ID` adentro de un comentario sin que `bash -n` se quejara.
- **Al terminar un cambio, actualizá los documentos base**: este CLAUDE.md (contrato, mapa, próximos pasos), las skills que cambien de comportamiento (`.claude/skills/*/SKILL.md`), el README y `docs/hoja-de-ruta.md` (conteos y números de lección) y la memoria del proyecto.
