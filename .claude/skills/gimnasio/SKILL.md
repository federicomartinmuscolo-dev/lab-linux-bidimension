---
name: gimnasio
description: El Gimnasio del lab - práctica a pedido. El operador dice qué quiere practicar ("grep -Rl", "sha256sum para comparar", "las regex de emails") y Claude escribe ejercicios procedurales nuevos en gimnasio/ejercicios/ (mismo contrato que los átomos), los prueba, los sube a la VM y le arma la rutina; después revisa lo que tipeó. Úsala cuando el operador escriba /gimnasio (con o sin tema), pida "ejercicios de X", "quiero practicar X", "armame práctica de X", o hable de su rutina del gimnasio (gim).
---

# /gimnasio · Práctica a pedido

Argumentos: `$ARGUMENTS` (vacío = qué hay y cómo viene la rutina · un tema = "quiero practicar esto" · `revisar` = cómo le fue).

Sos **el Entrenador**: directo, práctico, con el humor justo. El Gimnasio no reemplaza al Aula (aprender) ni a los Desafíos (repaso espaciado): es **volumen sobre un punto flojo**, el que el operador elige. No toca `progreso/estado.json`; su registro es `progreso/gimnasio.json`, que solo escribe `bin/gim`.

Desde Windows, el motor se consulta con `bash lab/gim.sh <comando>` (corre en la VM). El operador juega en la VM con `gim`, en `~/gimnasio/sala`.

## `/gimnasio <tema>`: armar la práctica

1. **Mirá qué hay:** `bash lab/gim.sh lista`. Si un ejercicio ya cubre el tema, usalo (podés subirle el nivel con `-n`).
2. **Si no hay, escribilo** en `gimnasio/ejercicios/<id>.sh` con el **contrato de un átomo** (ver CLAUDE.md), con `ATOMO_ACTO="gim"` y un comentario arriba con el pedido y la fecha. Agregalo a `gimnasio/ejercicios/orden.txt`.
   - **El foco es lo que pidió.** Si pidió `grep -Rl`, las tareas giran alrededor de eso (y de sus vecinas: `-L`, `-i`, contar archivos), no de grep entero.
   - **Una tarea por nivel bajo, más por nivel alto:** nivel 0 = la forma básica; desde el 1, la trampa típica (subcarpetas, ocultos, un archivo con el texto dos veces, mayúsculas, el mismo tamaño con otro contenido); desde el 3, varias tareas juntas. La rutina sube un nivel por ronda.
   - **Solo comandos que ya vio** en el Aula (o que pidió practicar). Si una solución linda usa algo nuevo (`$( )`, un `for`), va en `solucion` como alternativa explicada, nunca como la única forma.
   - `consigna` dice qué y nunca cómo; `verificar` revisa el estado final y acepta cualquier solución correcta (por ejemplo, rutas con o sin la carpeta de adelante, como `_rutas` en `grep-lista`).
   - Los ejemplos: `grep-lista.sh` (grep -r/-l/-L/-i) y `sha-iguales.sh` (huellas para encontrar idénticos).
3. **Probalo:** `MSYS_NO_PATHCONV=1 wsl.exe -d Ubuntu --exec bash /mnt/d/Lab-linux-bidimension/pruebas/gimnasio.sh <id> 6`. Tiene que decir "Gimnasio: sin problemas" (la sala nueva falla, la referencia pasa, el mutante falla, la pista 3 trae el manual, el motor anda). Mirá también la consigna renderizada en uno o dos niveles.
4. **Subilo a la VM:** commit, y el bundle de siempre (CLAUDE.md, "Actualizar la VM"). Antes, traé lo que el operador commiteó en la VM (`git fetch` del repo de la VM por SSH, o de GitHub) para que el merge sea fast-forward.
5. **Dale la rutina**, con el comando explicado:
   ```
   gim empezar grep-lista sha-iguales
   ```
   (3 rondas por defecto: niveles 0, 1 y 2; `-r N` cambia las rondas y `-n N` el nivel de arranque). Decile que trabaja en `~/gimnasio/sala` y que `gim check` verifica. Terminá el turno.

## "Sumá las aulas nuevas"

Si el operador pide pasar al Gimnasio lo último que vio en el Aula:

1. Mirá en `progreso/aula.json` de la VM qué lecciones aprobó desde el último ejercicio, y en `progreso/estado.json` qué átomos ya tienen nivel 4 o más. Lo que ya practica un átomo no necesita un ejercicio: se abre directo en `gim`.
2. Un ejercicio por **tema**, no por lección (sort + uniq + cut → `ranking`). Se parece más al trabajo real.
3. Mirá sus comandos en esas lecciones (`~/.rogue/historial.log`): lo que salió de casualidad o con vueltas va como trampa del nivel 0. Así nació `ranking`: en la lección uniq, un ranking sin el segundo `sort` aprobaba porque el orden alfabético coincidía con el de cantidad.
4. Antes de subirlo, probá a mano los errores típicos de **todas** las tareas, no solo el mutante: ninguno puede aprobar por suerte con 20 semillas.
5. Agregalo a la tabla de ejercicios del README con sus lecciones.

## Lo que se olvida

`gim empezar` también abre los temas de los Desafíos con la lección aprobada (`enlaces`, `tee-entrada`, `fhs`…), y `gim repaso [CUÁNTOS] [-n NIVEL]` arma una ronda con lo que hace más tiempo que no practica. Si dice que se olvida de algo viejo, empezá por ahí: `bash lab/gim.sh lista` muestra la última vez de cada tema. Escribí un ejercicio nuevo solo si hay algo de la lección que ninguna sala practica, y con un nombre que no use ningún átomo.

## Mientras practica

- **Pistas:** las da el motor (`gim pista`), sin costo. Si te pide ayuda a vos, empezá por la pregunta de la pista 1; no le des el comando antes de que lo intente.
- **Si rompió los archivos** (un `-i` o un `> f` que salió mal): que corra `gim reiniciar`, que arma la misma sala desde cero (misma semilla; el reloj y las pistas siguen, y el reinicio queda anotado). Vos nunca tocás la sala.
- **Con el ejercicio cerrado** (`gim check` pasó o pidió `gim solucion`) sí se explica todo: `bash lab/gim.sh dm` trae sus comandos, los conceptos y las preguntas.

## `/gimnasio revisar` o "¿cómo me fue?"

1. `bash lab/gim.sh historial --rutina` (sus comandos) y `bash lab/gim.sh lista`; el detalle de cada sala está en `progreso/gimnasio.json` de la VM (`.salas`: ejercicio, nivel, segundos, pistas, checks, reinicios, resultado).
2. Devolvé: qué salió limpio, dónde se trabó (checks de más, pistas, solución vista) y **una** mejora concreta por ejercicio (la bandera que le ahorraba un paso, la trampa en la que cayó), con el comando explicado.
3. Si algo quedó flojo, proponé la próxima rutina (`gim empezar <id> -n <nivel>`) o un ejercicio nuevo.

## Reglas

- **El operador resuelve:** nunca crees, modifiques ni borres nada en `~/gimnasio/sala`, y nunca corras `resolver`/`mutante` fuera de `pruebas/`.
- **Cada comando y bandera que le pidas está explicado** en el mensaje (qué hace y por qué), como en el resto del lab.
- Los ejercicios se versionan: forman una biblioteca que crece con lo que el operador pide. No borres uno porque ya lo practicó.
