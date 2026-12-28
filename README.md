# lab-linux-bidimension · Aula + Desafíos + Gimnasio + Despacho

Un laboratorio de terminal para aprender Linux **y** que los comandos te salgan sin pensar, rumbo a la LFCS y a auditar servidores sabiendo lo que mirás. Nació con dos dimensiones, el Aula y los Desafíos, que siguen siendo el corazón:

```
        AULA  (estudiar)                           DESAFÍOS  (formalizar)
  teoría → demos → pasos guiados            salas al azar, sin ayuda, con repaso espaciado
  ~/aula/sandbox · se puede romper           ~/rogue/sala · nunca dos salas iguales
  Claude explica: /aula                      Claude no explica hasta que resolvés: /kata
                 │                                          ▲
                 └──── aprobar la lección DESBLOQUEA ───────┘
                       su átomo en los Desafíos
```

**¿Por qué dos?** Para un tema nuevo, lo que más rinde es ver ejemplos resueltos y practicar con ayuda inmediata. Una vez que el tema se entiende, lo que lo fija es recuperarlo sin ayuda, en variantes distintas y espaciado en el tiempo. El Aula hace lo primero y los Desafíos lo segundo. Y el candado garantiza que nunca te toque en un desafío algo que no estudiaste.

Después se sumaron dos partes más. Cada una responde a una pregunta distinta:

| Parte | Para qué | En la terminal | En Claude |
| :-- | :-- | :-- | :-- |
| [El Aula](#el-aula--estudio-y-práctica-guiada) | **aprender** un tema nuevo, con guía | `aula` | `/aula` (el Tutor) |
| [Los Desafíos](#los-desafíos--la-mazmorra-procedural) | **que no se te olvide**: repaso espaciado, sin ayuda | `rogue` | `/kata` (el Custodio), `/cazar`, `/inverso` |
| [El Gimnasio](#el-gimnasio--práctica-a-pedido) | **repetir lo que no te sale**, cuando vos quieras | `gim` | `/gimnasio` (el Entrenador) |
| [El Despacho](#el-despacho--auditar-con-lo-que-sabés) | **aplicarlo** a una auditoría de verdad | `auditor` | `/auditor` (el Socio) |

¿Es tu primera vez? Instalalo, corré `aula mapa` y seguí la [hoja de ruta](docs/hoja-de-ruta.md).

## Instalación (una vez)

Hace falta un Linux: una VM con Ubuntu o WSL2. Para casi todo alcanza con `jq` y las páginas de `man`:

```bash
sudo apt install jq man-db manpages xz-utils
```

El Acto V del Aula y el Despacho necesitan además **LXD** (`snap list lxd` te dice si está) y unos GB libres de disco. No hace falta para empezar.

Con el repo clonado:

```bash
cd ~/lab-linux-bidimension
bash install.sh
```

Después **abrí una terminal nueva** (para que cargue el registro de comandos) y probá `aula mapa`.

El instalador crea `~/.local/bin/aula`, `rogue`, `auditor` y `gim`, las carpetas `~/aula/sandbox`, `~/rogue/sala`, `~/auditoria` y `~/gimnasio/sala`, y una línea en tu `~/.bashrc`. Esa línea guarda los comandos que tipeás **solo mientras hay una lección, una kata o una rutina del Gimnasio activa**, en `~/.rogue/historial.log`, dentro de tu Linux: no se sube a ningún lado.

## El Aula · estudio y práctica guiada

Cada lección es una **cápsula**: un solo tema, de 20 a 25 minutos, con como mucho cinco cosas nuevas (el Aula te las dice al empezar). Los temas grandes van en series de 2 o 3 cápsulas, y el desafío se desbloquea con la última. Cada cápsula tiene cuatro partes:

1. **Teoría:** en 2 a 4 partes cortas que se leen de a una (`aula teoria`): el modelo mental con un dibujo, cómo funciona por dentro, las opciones con su salida real, los errores típicos con su porqué y dónde leerlo en `man`.
2. **Demos:** `aula demo 3` corre los comandos de verdad, en una copia aparte, y te explica qué mirar.
3. **Pasos:** de 4 a 7 ejercicios cortos en `~/aula/sandbox`, cada uno verificado en el momento. Al superarlo, el motor te dice qué pasó y por qué.
4. **Cierre:** preguntas de "por qué" y, al aprobar, el desafío desbloqueado.

| Le decís a Claude | Pasa |
| :-- | :-- |
| `/aula` | retoma tu lección o te muestra el mapa |
| `/aula empezar` | arranca la próxima lección (`/aula empezar enlaces` o `/aula empezar 3`: una en particular, también para rehacerla) |
| "seguí" | la próxima parte de la teoría (las lecciones nuevas se leen por partes) |
| `/aula demo 2` | corre el demo 2 y te lo explica |
| "listo" | verifica el paso (si es una pregunta, decile tu respuesta) |
| "no entiendo…" | te explica con ejemplos, sobre lo que tipeaste |
| `/aula pista` · `/aula ver` | la explicación del paso (pedila otra vez y te muestra cómo funciona por dentro) · una solución (después la tipeás vos) |
| `/aula reset` | regenera el sandbox si lo rompiste |
| `/aula cerrar` | aprueba la lección y desbloquea su desafío |
| `/aula salir` | deja la lección sin aprobarla, hayas hecho los pasos o no (no cambia su estado) |
| `/aula bitacora` | en la VM: `aula bitacora` crea la bitácora del día con preguntas de lo que hiciste y la abre en nano · con Claude: "revisá mi bitácora" |

Sin Claude, directo en la terminal: `aula mapa`, `aula empezar`, `aula teoria [N]`, `aula demo N`, `aula check`, `aula responder X`, `aula pista`, `aula ver`, `aula reset`, `aula cerrar`, `aula salir`, `aula bitacora`.

## Los Desafíos · la mazmorra procedural

Cada sala se genera al azar a partir de un "átomo" (una habilidad chica). Un verificador revisa el estado final y el repaso espaciado decide qué te toca cada día. Claude hace de Dungeon Master: las pistas terminan en `man`, no en la respuesta, y recién después de que resolvés te muestra lo que tipeaste, te hace una pregunta de "por qué" y te enseña banderas nuevas.

```
nuevo ○○○○○ → resuelto ●○○○○ → sin ayuda ●●○○○ → en tiempo ●●●○○ → … → dominado ●●●●●
   repaso:      mañana           en 3 días          en 7 días           21 · 60 días
```

| Le decís a Claude | Pasa |
| :-- | :-- |
| `/kata` | arma la kata de hoy y te presenta la sala |
| "listo" | verifica. Si pasa: tus comandos, una pregunta de por qué y banderas nuevas |
| `/kata pista` | pista 1 (pregunta) → 2 (dónde leer en `man`) → 3 (el párrafo de `man`) |
| `/kata reiniciar` | si rompiste los archivos: la misma sala desde cero (no cuesta nivel; el reloj sigue) |
| `/kata rendirse` | la solución; el átomo vuelve a nivel 0 |
| `/kata estado` · `/kata banderas find` | tu mapa de átomos · qué banderas de `find` usaste de verdad |

| Cómo resolviste la sala | Nivel | Próximo repaso |
| :-- | :-- | :-- |
| sin pistas y dentro del tiempo objetivo | +1 | según el nivel nuevo: 1 · 1 · 3 · 7 · 21 · 60 días |
| sin pistas, fuera de tiempo | +1 hasta el nivel 2; después se queda | mañana |
| pista 1 | se queda (mínimo 1) | mañana |
| pista 2 | −1 (mínimo 1) | mañana |
| pista 3 | −2 | mañana |
| te rendiste | 0 | mañana |

Cada kata tiene 5 salas: primero lo que vence hoy y hasta 3 átomos nuevos (desbloqueados) por día; el resto es **práctica** intercalada, que no sube tu nivel. Sin internet durante la sala: `man`, `--help` y `apropos`, como en el examen LFCS.

Sin Claude, directo en la terminal: `rogue kata`, `rogue consigna`, `rogue check`, `rogue pista [1-3]`, `rogue reiniciar`, `rogue rendirse`, `rogue siguiente`, `rogue abandonar`, `rogue estado`, `rogue banderas [cmd]`, `rogue historial`.

## El Despacho · auditar con lo que sabés

Cuando un tema ya salió del Aula y se fijó en los Desafíos, el Despacho lo pone a trabajar: **encargos de auditoría** a clientes ficticios, sobre servidores de verdad.

```
   AULA (aprender) ──▶ DESAFÍOS (automatizar) ──▶ DESPACHO (aplicar a un trabajo real)
                                                  auditor encargo · Claude es el Socio: /auditor
```

- El motor **levanta el servidor del cliente** en un contenedor LXD (`aud-<encargo>`), con fallas plantadas al azar: nunca dos auditorías iguales.
- Entrás con una cuenta de **solo lectura** (`auditor conectar`), leés la política del cliente (el criterio) y juntás evidencia con los comandos que ya aprendiste.
- Escribís tus **hallazgos** en `~/papeles/hallazgos.md` (adentro del servidor), como en una auditoría de verdad: control del Anexo A de ISO/IEC 27001:2022, objeto, condición, criterio, evidencia, riesgo y recomendación. El motor los cruza con las fallas (cobertura y falsos positivos); el Socio revisa la redacción.
- Cada encargo se hace primero **guiado** (una guía del método por partes y pruebas una por una) y después **de campo** (solo la carta: otras fallas cada vez, y en el informe ves lo que se te pasó). Los informes quedan en `~/auditoria/` de tu VM.
- Un encargo se abre cuando aprobaste en el Aula las lecciones que usa (`auditor mapa` lo muestra).
- **La norma, sin saber nada de ISO 27001.** Antes del primer encargo, `auditor norma` explica en 4 cápsulas qué es la norma, cómo se lee y se cita el Anexo A, cómo se elige el control de un hallazgo y cómo se escribe y se califica. Después, `auditor control` es la consulta: los 93 controles por tema, la ficha de cada uno de los que aparecen en los encargos (qué pide, qué evidencia lo prueba, hallazgos típicos) y una búsqueda por palabra (`auditor control cuenta`). Para fijarlo está `auditor practica`: una situación al azar, respondés con el número del control y las que fallás vuelven antes.

| Encargo | Cliente (ficticio) | Lo que se audita | Se abre con |
| :-- | :-- | :-- | :-- |
| `respaldos` | una clínica odontológica (datos de salud) | respaldos completos, íntegros y restaurables; cambios contra la línea base; datos fuera de lugar (8.13, 8.10, 8.32, 8.9, 8.33 · Ley 25.326) | find, tar, huellas, diff y cmp |
| `registros` | un estudio contable | registros de acceso: huecos, fuerza bruta, ingresos indebidos, horario, cuentas compartidas, bajas y root (8.15, 8.16, 5.15–5.18, 5.25, 6.5, 8.2) | grep, sort, uniq, cut y awk |

Todos los comandos: `auditor ayuda`. Necesita LXD en la VM (`snap list lxd`) y unos GB libres de disco. La primera vez, cada servidor tarda 1 o 2 minutos en armarse; después, segundos.

## El Gimnasio · práctica a pedido

¿Algo no te sale de memoria (el `-Rl` de grep, comparar huellas)? Pedíselo a Claude: "quiero practicar esto". Claude escribe ejercicios nuevos que se generan al azar, como las salas de la kata, pero enfocados en lo que pediste, y vos los jugás en tu VM:

```bash
gim empezar grep-lista sha-iguales     # 3 rondas: cada una con otra semilla y un nivel más difícil
gim check                              # verifica · gim pista (sin costo) · gim reiniciar (si rompiste los archivos) · gim solucion · gim siguiente
```

- **¿Se te olvida lo viejo?** `gim repaso` arma una ronda de 5 salas con lo que hace más tiempo que no practicás, en el Gimnasio o en una kata (`gim repaso 3` = tres temas; `-n 1` = más fácil; por defecto, nivel 2).
- **Todos los temas del Aula están acá.** Además de los ejercicios de la tabla, `gim empezar` abre las salas de los Desafíos cuya lección ya aprobaste (`gim empezar enlaces tee-entrada fhs`), y los que vayas aprobando se suman solos.
- Trabajás en `~/gimnasio/sala`. `gim lista` muestra los temas que hay, cuántas veces los hiciste y cuándo fue la última; `-r N` cambia las rondas y `-n N` el nivel de arranque.
- No toca tu repaso espaciado: es volumen sobre lo que elegís. Al terminar, pedile a Claude que revise cómo te fue (`/gimnasio revisar`).
- `gim reiniciar` arma la misma sala desde cero. El reloj y las pistas siguen.
- Ejercicios por ahora (cada pedido suma a la biblioteca):

  | Ejercicio | Qué practicás | Lecciones |
  | :-- | :-- | :-- |
  | `grep-lista` | en qué archivos está un texto: `-r`, `-l`, `-L`, `-i`, contar archivos | grep |
  | `sha-iguales` | qué copias son idénticas a un original, con huellas | integridad-sha256, integridad-leer |
  | `regex-grupos` | grupos en las regex: emails ("parte y punto", y la terminación con su propia regla), IPs y "esto o aquello"; desde el nivel 3, dominios con guion o número en el medio y terminaciones falsas | grep-regex |
  | `ranking` | quién aparece más: `sort`, `uniq -c`, `sort -rn`, `head`; repetidas (`-d`) y únicas (`-u`) | sort, uniq, cut |
  | `sort-claves` | ordenar por columnas: `-t`, `-k2,2`, `-n`, `-r`, dos claves, en el mismo archivo (`-o`) | sort, sort-columnas |
  | `cortar-limpiar` | elegir columnas con `cut` y limpiar con `tr` (`-s`, `-d`, `-c`, coma a renglón) | cut, tr |
  | `finales-linea` | archivos de Windows: encontrar el `\r` (`file`, `cat -A`, `od -c`), sacarlo con `tr -d`, sin vaciar el archivo, y el `\r` escondido en un CSV | finales-linea |
  | `sed-sustituir` | `sed s///` sin `-i`: la primera o todas (`g`), otro separador, anclar, la trampa del "adentro de" (httpss) y grupos `\1 \2` (invertir nombres, fechas a ISO, enmascarar IPs) | sed |
  | `sed-direcciones` | elegir líneas con sed: `-n` y `p`, `d`, rangos por número, patrones anclados y con `\[ \]`, el bloque de un `.ini` (`/a/,/b/`), de un patrón hasta el final (`$`) y `s` solo dentro de una sección | sed-direcciones |
  | `sed-en-el-lugar` | editar en el lugar con `sed -i`: anclar antes, `-i.bak` (y la trampa de correrlo dos veces), borrar líneas, varios archivos de una, una sección con un rango, y el enlace duro que `-i` separa | sed-en-el-lugar |
  | `awk-columnas` | awk por columnas: el separador (`-F,`, `-F:` o los espacios), saltear la cabecera, reordenar, `$NF` frente a `NF`, líneas rotas y sumar | awk |
  | `awk-condiciones` | filtrar el registro de un firewall: un texto exacto en una columna, números con la trampa de N/A, `&&`, una regex sobre un campo (`~`) y `-v` | awk-filtros |
  | `awk-agrupar` | contar y sumar por IP, el ranking de bloqueadas, el promedio sin los datos que faltan y el máximo | awk-cuentas |
  | `bytes-firmas` | qué es de verdad un archivo: `file`, la firma con `xxd -p -l 4`, el texto escondido con `strings`, la posición (la primera columna de `xxd` y `-s`) y volver de hexadecimal a bytes (`xxd -r -p`) | bytes |
  | `base64-ida-vuelta` | decodificar, codificar un texto exacto (el `\n` de más de `echo`), una sola línea (`-w0`), un adjunto binario, el byte de más que no se ve y una orden escondida en un log (con awk) | base64 |
  | `codificar-cifrar` | ROT13 y otros corrimientos con `tr`, la credencial de una cabecera Basic, dos capas en el orden correcto y cuál es el único archivo cifrado de verdad | cifrar |
  | `patrones` | comodines y llaves: generar nombres con `{a,b}-{1,2}`, mayúsculas y minúsculas (`[pP]`), ocultos, dos terminaciones de una, rangos que cruzan de 09 a 10 y un nombre con corchetes de verdad | comodines, comodines-reglas |
  | `find-preguntas` | `find` por nombre, `-iname`, fecha (`-mtime`), tamaño exacto (`-size +Nc`), carpetas vacías, todo menos algo (`!`) y tres condiciones juntas | find-tamano |
  | `find-actuar` | que `find` haga algo: mover, copiar, borrar con la lista probada antes, `xargs -0` con espacios en los nombres y "esto o aquello" con paréntesis | find-acciones |
  | `enlaces-arreglar` | adónde lleva un enlace, crearlo desde otra carpeta, listar los rotos, reparar uno, contar los nombres de un archivo y cambiar la versión activa | enlaces, enlaces-simbolicos |
  | `tar-sacar` | extraer con cuidado: aparte (`-C`), un solo archivo, contar, leer sin extraer (`-O`), sin la carpeta de adelante (`--strip-components`) y recuperar sin pisar | tar-empaquetar, tar-extraer |
  | `parches` | deshacer un parche (`-R`), probarlo sin tocar (`--dry-run`), contar lo que entra, el primer byte distinto (`cmp`) y comparar carpetas (`diff -rq`) | diff, patch, cmp |

## Rutina diaria (más de 1 hora)

| Bloque | Tiempo | Qué |
| :-- | :-- | :-- |
| 1 · **Kata** | 20–30 min | `/kata`: los repasos que vencen hoy, sin ayuda |
| 2 · **Aula** | 20–40 min | `/aula`: una o dos cápsulas nuevas (o terminar la de ayer) |
| 3 · **Bitácora** | 5–10 min | `aula bitacora` en la VM: respondé sin mirar las preguntas de lo que hiciste hoy |
| 4 · **Respaldo** | 1 min | commit y push de `progreso/` y `bitacora/`, desde el repo de la VM |
| + · **Gimnasio** | 10–20 min, cuando algo no sale | `/gimnasio <tema>`: Claude arma ejercicios de eso y los jugás con `gim` |
| + · **lab-server** | 20–30 min, los días sin lección nueva | un reto adentro de un servidor, con `/mentor` (es otro repo: ver abajo) |
| + · **Despacho** | 45–75 min, una vez por semana | `/auditor`: un encargo de auditoría (guiado la primera vez, de campo después) |

La guía completa, con el arranque paso a paso y qué hacer si algo falla, está en [docs/hoja-de-ruta.md](docs/hoja-de-ruta.md).

## El camino completo

Este repo es el tronco. Para trabajar **adentro** de un servidor hay otros dos laboratorios, en repos aparte, que usan lo que aprendés acá:

```
Aula + Desafíos + Gimnasio     →  lab-server           →  La guardia            →  Despacho
aprender y automatizar            soltura en un           incidentes: algo se       auditar un
cada comando                      servidor: ssh, logs,    rompió y hay que          servidor y escribir
                                  sudo, respaldos, scp    encontrar por qué         los hallazgos
(este repo)                       (repo lab-server)       (repo lab-linux-on)       (este repo)
```

El Despacho se abre solo, cuando aprobás las lecciones que usa cada encargo. Pero si todavía no te sentís cómodo entrando a un servidor, hacé antes los primeros módulos de `lab-server`: auditar es mucho más fácil cuando moverte ya no te cuesta.

## Contenido

| # | Tema | Lecciones del Aula, en orden | Desafío |
| :-- | :-- | :-- | :-- |
| 1 | Primeros pasos: `pwd`, `cd`, `ls`, rutas absolutas y relativas, y `>` | `primeros-pasos` | `primeros-pasos` |
| 2 | Ver archivos: `cat`, `less`, `head`, `tail`, `wc` y la tubería | `ver-archivos` | `ver-archivos` |
| 3 | Buscar ayuda: `--help`, `man`, `whatis` y `apropos` | `buscar-ayuda` · `secciones` | `buscar-ayuda` |
| 4 | Más allá de man: `type`, `help`, `info` y `/usr/share/doc` | `mas-ayuda` · `info-doc` | `mas-ayuda` |
| 5 | La FHS de todos los días: `/etc`, `/usr`, `/var/log`, `/tmp`, `/home` | `fhs-etc` · `fhs-usr` · `fhs-var` | `fhs` |
| 6 | Comodines `*` `?` `[ ]` | `comodines` · `comodines-reglas` | `comodines` |
| 7 | Crear, mover, copiar y borrar | `crear-copiar` · `mover-borrar` | `crear-copiar` |
| 8 | Inodos y enlaces | `enlaces` · `enlaces-simbolicos` | `enlaces` |
| 9 | `find`: tipo, nombre, tamaño, `-exec` | `find-tamano` · `find-acciones` | `find-tamano` |
| 10 | Redirecciones y pipes | `flujos-redireccion` · `pipes` | `flujos-redireccion` |
| 11 | `tee` y la entrada estándar | `tee-entrada` · `entrada` | `tee-entrada` |
| 12 | `tar` | `tar-empaquetar` · `tar-extraer` | `tar-empaquetar` |
| 13 | Integridad con `sha256sum` | `integridad-sha256` · `integridad-leer` | `integridad-sha256` |
| 14 | `diff` y `patch` | `diff` · `patch` · `cmp` | `diff-parche` |
| 15 | `grep`: buscar líneas, contarlas, `-i -v -w -n -r -l` y anclar a la estructura | `grep` | `grep` |
| 16 | Expresiones regulares: `. [ ] * + ? { } ^ $`, `-E` y `-o` | `grep-regex` | `grep-regex` |
| 17 | `sort` y `uniq` | `sort` · `sort-columnas` · `uniq` | `sort-uniq` |
| 18 | `cut` y `tr` | `cut` · `tr` · `finales-linea` | `cut-tr` |
| 19 | `sed` | `sed` · `sed-direcciones` · `sed-en-el-lugar` | `sed-edicion` |
| 20 | `awk`: campos, condiciones, sumas y texto contra número | `awk` · `awk-filtros` | `awk-campos` |
| 21 | `awk` con cuentas: agrupar por clave, promediar y el máximo | `awk-cuentas` | `awk-cuentas` |
| 22 | Binarios y codificación | `bytes` · `base64` · `cifrar` | `binarios` |
| **Acto II½** | **Automatizar** (sin root) | | |
| 23 | El entorno: variables, `export`, `PATH`, alias, funciones, `.bashrc` | `variables` · `path` · `alias-bashrc` | `entorno` |
| 24 | Scripts I: shebang, argumentos, comillas, `$?`, `if` y `test` | `scripts` · `scripts-if` | `scripts` |
| 25 | Scripts II: `for`, `while read`, `case`, funciones, `set -euo pipefail` | `bucles` · `funciones` | `bucles` |
| 26 | cron: `crontab`, los cinco campos y el entorno de cron | `cron` · `cron-entorno` | `cron` |
| 27 | git: init, commit, log, diff, ramas, merge, deshacer, clone | `git` · `git-ramas` | `git` |
| 28 | vim: modos, moverse, editar, buscar, reemplazar y salir | `vim` · `vim-comandos` | `vim` |
| **Acto III** | **Identidad y permisos** (sin root) | | |
| 29 | Permisos: rwx, octal y simbólico | `permisos` · `permisos-carpetas` · `chmod-letras` | `permisos` |
| 30 | umask y grupos (`sg`) | `identidad` · `umask` | `umask-grupos` |
| 31 | Bits especiales: setuid, setgid y sticky | `setuid` · `setgid-sticky` | `bits-especiales` |
| 32 | ACL: `getfacl` y `setfacl` (pide el paquete `acl`) | `acl` · `acl-mascara` | `acl` |
| 33 | Cuentas: passwd, shadow, group, `useradd`/`usermod` (simulados) | `usuarios` · `usuarios-cambios` | `usuarios-grupos` |
| **Acto IV** | **El sistema** (sin root) | | |
| 34 | El mapa del sistema: `/proc`, `/dev`, `/boot`, `/var/lib` y `findmnt` | `fhs-datos` · `fhs-virtual` · `fhs-montajes` | `fhs-sistema` |
| 35 | Procesos y señales: `ps`, `pgrep`, `kill`, trabajos, `nice` | `procesos` · `trabajos` · `senales` | `procesos` |
| 36 | systemd: servicios, timers y el journal (`systemctl --user`) | `systemd` · `servicio` · `timers` | `systemd` |
| 37 | Paquetes: `dpkg`, `apt` y un `.deb` por dentro | `paquetes` · `apt` | `paquetes` |
| 38 | Red: direcciones y prefijos, rutas, DNS, puertos, `curl` | `red` · `nombres` · `puertos` | `red` |
| 39 | Discos sobre imágenes: `sfdisk`, `mkfs`, `debugfs`, fstab | `discos` · `particiones` · `formatear` | `discos` |
| **Acto V** | **Con root, en un contenedor LXD** (`lab`) | | |
| 40 | LXD: un Ubuntu adentro de tu Ubuntu (arma el contenedor `lab`) | `lxd` · `snapshots` | `lxd` |
| 41 | Cuentas con root: `useradd`, `usermod -aG`, `passwd`, `chage`, `userdel -r` | `cuentas` · `grupos-root` | `cuentas` |
| 42 | Dueños con root: `chown`, `chgrp`, `-R`, enlaces y huérfanos | `duenos` · `huerfanos` | `duenos` |
| 43 | sudo y sudoers: `visudo`, `sudoers.d`, reglas por comando, `NOPASSWD` | `sudoers` · `visudo` | `sudoers` |
| 44 | Docker: imágenes, contenedores, puertos, volúmenes, Dockerfile | `docker` · `docker-imagenes` | `docker` |
| 45 | ssh con claves: `ssh-keygen`, `authorized_keys`, config, `scp` (pide `lab`) | `ssh` · `ssh-config` | `ssh` |

Cada desafío se desbloquea cuando aprobás la última lección de su serie: 98 lecciones (470 pasos guiados) y 45 desafíos procedurales. Los cinco primeros temas (el Acto 0) son para orientarte: moverte por carpetas, mirar archivos, buscar en la documentación del sistema (es lo único que vas a tener en el examen) y saber dónde va cada cosa. Casi todas son cápsulas (versión 4: de 20 a 25 minutos, 4 a 7 pasos, hasta cinco cosas nuevas); las que quedan en versión 3 (unos 30 minutos) ya eran de un solo tema. Ninguna usa algo que no se haya enseñado antes.

Los actos II½, III y IV se practican **sin root**: lo que en un servidor pide `sudo` (crear cuentas, instalar paquetes, configurar la red, montar) se escribe en un script y el motor lo revisa **simulado**, con esos comandos reemplazados por grabadoras: nada se ejecuta de verdad. systemd se practica con tu instancia de usuario (`systemctl --user`), que tiene las mismas reglas que la del sistema.

El **Acto V** es con root de verdad, adentro de un contenedor LXD llamado `lab` (lo armás en la lección de LXD): ahí sos root, y cada lección y cada sala empiezan volviendo a su snapshot `limpio`, así que podés romper sin miedo. Docker va en otro contenedor LXD, `docker`, con anidamiento. Ojo: Ubuntu 26.04 trae `sudo-rs` y el `chown` de uutils; las lecciones muestran dónde se comportan distinto del clásico.

## Modos extra de los Desafíos (no cambian tu repaso)

| Le decís a Claude | Pasa |
| :-- | :-- |
| `/cazar` | una bandera que nunca usaste, de un comando que ya conocés: 3 minutos para leerla en `man` y usarla |
| `/inverso` | ves unos archivos y una salida; escribís en `respuesta.sh` un comando que la produzca (vale cualquiera) |

## Para desarrolladores

| Prueba | Qué controla |
| :-- | :-- |
| `bash pruebas/aula.sh [lección]` | cada paso falla antes de su solución y pasa después; los demos y la teoría corren sin errores |
| `bash pruebas/e2e-aula.sh` | estudia una lección completa con el motor real y prueba el candado |
| `bash pruebas/autojuego.sh [átomo] [semillas]` | juega cada átomo en los 6 niveles: la sala nueva falla, la referencia pasa, el error típico se detecta |
| `bash pruebas/e2e.sh` | juega una kata completa, con su reinicio |
| `bash pruebas/modos.sh` | los modos cazar e inverso: cada reto se resuelve con su referencia y una respuesta mala falla |
| `bash pruebas/gimnasio.sh [ejercicio] [semillas]` | los ejercicios del Gimnasio, en los 6 niveles, y el motor `gim` de punta a punta |
| `bash pruebas/norma.sh` | la norma del Despacho: los 93 controles, sus fichas y la práctica |
| `bash pruebas/auditor.sh [encargo] [semillas]` | en la VM, con LXD: cada encargo se levanta, las respuestas coinciden con el servidor, los papeles perfectos pasan y el mutante (una falla sin reportar y un falso positivo) no |

Todas usan carpetas temporales: no tocan tu progreso.

| Carpeta | Qué hay |
| :-- | :-- |
| `bin/` · `motor/` | los cuatro motores (bash + jq) y sus funciones comunes |
| `aula/` · `desafios/` · `gimnasio/` · `auditor/` | las lecciones, los átomos, los ejercicios y los encargos |
| `progreso/` · `bitacora/` | tu avance (lo escriben los motores, no se edita a mano) y tus bitácoras |
| `.claude/skills/` · `lab/` | las skills de Claude y el puente desde Windows a la VM |
| `pruebas/` · `docs/` | el control de calidad y la hoja de ruta |

Los contratos de las lecciones, de los átomos, de los ejercicios y de los encargos están en [CLAUDE.md](CLAUDE.md).
