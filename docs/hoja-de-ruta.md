# Hoja de ruta · cómo usar el lab todos los días

## Tus primeras dos semanas

Esta tabla es la del arranque (noviembre de 2026), por nombre de lección: el número de cada una lo da `aula mapa`. Desde el 2026-11-29 las lecciones son **cápsulas**: un solo tema, de 20 a 25 minutos, con como mucho cinco cosas nuevas. Los temas grandes van en series de 2 o 3 cápsulas (por ejemplo fhs-etc → fhs-usr → fhs-var), y el desafío del tema se desbloquea con la última de la serie.

Si ya habías aprobado una lección vieja, su primera cápsula aparece aprobada (es esa misma parte) y las otras, pendientes: hacelas, son lo que te faltaba fijar. La FHS se rehace entera, en tres cápsulas. Comodines, crear-copiar y enlaces ya los jugaste: están en nivel 1 y vuelven a la kata.

| Día | Kata (primero) | Aula (después) |
| :-- | :-- | :-- |
| 1 | lo que venza | primeros pasos y ver archivos (repaso corto), y secciones e info-doc (las partes 2 de buscar ayuda y más ayuda) |
| 2 | lo que venza | la FHS: fhs-etc, fhs-usr y fhs-var, una atrás de otra (o dos hoy y una mañana) |
| 3 | … + fhs | comodines-reglas y mover-borrar |
| 4 | … | enlaces-simbolicos y find-acciones |
| 5 | … | pipes y entrada |
| 6 | … | tar-extraer e integridad-leer |
| 7 | día liviano: solo la kata y releer la bitácora de la semana | — |
| 8–14 | lo que venza + lo desbloqueado | las series de diff (diff, patch, cmp), grep y regex, sort (sort, sort-columnas, uniq), cut y tr, sed, awk y binarios: dos cápsulas por día |

Si un día la kata te dice que un tema no lo entendiste (te rendiste o pediste la pista 3), al día siguiente, en vez de una lección nueva, repetí esa: `aula empezar <tema>`.

## El armado

```
┌─ Windows Terminal ─────────────────────┐   ┌─ App de Claude · pestaña Code ──────────┐
│ ssh feeder@192.168.40.131              │   │ carpeta D:\Lab-linux-bidimension        │
│ ~/aula/sandbox$   ← acá estudiás       │   │ /aula · /kata · "listo" · "no entiendo" │
│ ~/rogue/sala$     ← acá te desafían    │   │                                         │
└────────────────────────────────────────┘   └─────────────────────────────────────────┘
      la VM "feeder" (VMware, Ubuntu 26.04) corre los dos motores y guarda tu progreso
```

## Arranque diario (2 minutos)

1. **Encendé la VM** en VMware. Después del arranque podés minimizarla.
2. **Abrí Windows Terminal** y conectate:
   ```powershell
   ssh feeder@192.168.40.131
   ```
3. **Abrí la app de Claude** → pestaña Code → **sesión nueva** con la carpeta `D:\Lab-linux-bidimension`.
   - Una sesión por día: cada mensaje sale más barato que en una conversación larga.
   - Modelo: Sonnet con razonamiento medio alcanza para estudiar y jugar. Para escribir lecciones o átomos nuevos, usá el modelo más fuerte.
4. Escribí **`/kata`** y después **`/aula`** (ver la rutina).

> Si `ssh` no conecta, puede que la IP haya cambiado (VMware la asigna por DHCP). En la consola de la VM corré `ip -br a`, buscá la IP de `ens33` y cambiala en `lab/destino.conf` (`SSH_HOST=feeder@IP_NUEVA`).

## La rutina (más de 1 hora)

| Orden | Bloque | Tiempo | Qué hacés |
| :-- | :-- | :-- | :-- |
| 1 | **Kata** | 20–30 min | `/kata`: los repasos que vencen hoy. Arrancás con esto porque recordar en frío es lo que fija |
| 2 | **Aula** | 30–40 min | `/aula`: una lección nueva, o terminar la de ayer |
| 3 | **Bitácora** | 5–10 min | `aula bitacora` en la VM: crea `bitacora/AAAA-MM-DD.md` con hasta 5 preguntas armadas con **tu** día (las salas donde te trabaste, con los comandos que te fallaron, y los pasos del Aula donde pediste ayuda) y la abre en nano. Respondelas **sin mirar nada**. Después, si querés, "revisá mi bitácora" en Claude |
| 4 | **Respaldo** | 1 min | `git add progreso bitacora && git commit -m "día AAAA-MM-DD" && git push` desde el repo de la VM |

¿Por qué ese orden? Si hacés la lección primero, la kata te encuentra con todo fresco y deja de ser un repaso de verdad.

**Una lección por día alcanza.** Al aprobarla se desbloquea su desafío, que va a aparecer en la kata de los días siguientes, cada vez con otra forma y menos tiempo.

## El ciclo de una lección (Aula)

| Paso | Dónde | Qué hacés |
| :-- | :-- | :-- |
| 1 | Claude | `/aula empezar`: leés la teoría por partes, con calma. "seguí" para la próxima; preguntá entre parte y parte |
| 2 | Claude | corrés 1 o 2 demos (`/aula demo 3`): ves la trampa funcionando de verdad |
| 3 | VM | `cd ~/aula/sandbox` y resolvés el paso. Acá **sí** podés preguntar todo |
| 4 | Claude | "listo" (si el paso es una pregunta, decile tu respuesta). Si pasa, leé el "qué pasó" |
| 5 | Claude | si te trabás: preguntá, `/aula pista` (la explicación; pedila otra vez y te muestra cómo funciona por dentro) o `/aula ver` (la solución, que después **tipeás vos**) |
| 6 | Claude | al terminar los pasos: `/aula cerrar` y respondés dos preguntas de "por qué" |

Si rompiste el sandbox: `/aula reset`. Lo regenera con los pasos que ya hiciste.

Si querés dejar una lección sin terminarla (para cambiar de tema, o porque la abriste solo para repasar la teoría): `/aula salir`. No la aprueba ni le quita la aprobación: queda como estaba.

## El ciclo de una sala (Desafíos)

| Paso | Dónde | Qué hacés |
| :-- | :-- | :-- |
| 1 | Claude | `/kata`: leés la consigna |
| 2 | VM | `cd ~/rogue/sala` y resolvés **solo con `man`, `--help` y `apropos`**, como en el examen |
| 3 | Claude | "listo". Si falla, te digo qué criterio no se cumple (nunca cómo arreglarlo) |
| 4 | Claude | si pasa, el **después**: tus comandos, una pregunta de "por qué", banderas nuevas |
| 5 | Claude | yo paso a la sala siguiente. **Vos nunca corras `rogue siguiente`** |

¿Trabado más de 5 minutos? `/kata pista`: 1 es una pregunta, 2 te dice dónde leer en `man`, 3 te muestra el párrafo. Cuesta nivel, pero mucho menos que rendirse. ¿Rompiste los archivos con un `-i` o un `>`? `/kata reiniciar` (o `rogue reiniciar`) te devuelve la misma sala desde cero, sin costo de nivel. Y si una sala te muestra que no entendiste el tema, volvé a su lección: `aula empezar <tema>`.

## Qué significa tu progreso

```
Aula:      ○ pendiente   ▶ en curso (paso 4/10)   ✔ aprobada → desbloquea el desafío

Desafíos:  nivel 0 ○○○○○ nuevo        → lo ves mañana
           nivel 1 ●○○○○ resuelto     → con ayuda o lento
           nivel 2 ●●○○○ sin ayuda    → desde acá el tiempo objetivo empieza a contar
           nivel 3 ●●●○○ en tiempo    → vuelve en 7 días
           nivel 4 ●●●●○ retenido     → vuelve en 21 días
           nivel 5 ●●●●● dominado     → vuelve en 60 días
```

Un tema está **automatizado** cuando su desafío llega a 3 o más sin pistas: lo resolvés en tiempo, con trampas, una semana después de la última vez.

## Mapa del viaje

| Etapa | Duración aprox. | Meta | Cómo sabés que terminaste |
| :-- | :-- | :-- | :-- |
| **0 · Acto 0: orientarse** | ya | lecciones 1–9: primeros pasos (cd, ls, rutas), ver archivos (cat, less, head, tail, wc), --help, man, apropos, type, help, info, y la FHS de todos los días | sus cinco desafíos en nivel ≥ 3: te movés sin pensar y encontrás cualquier opción y cualquier archivo en un minuto |
| **1 · Acto I: archivos y flujos** | semanas 1–3 | lecciones 10–28 y sus desafíos | las 19 cápsulas aprobadas y sus 9 desafíos en nivel ≥ 3 |
| **2 · Acto II: texto y datos** | semanas 3–6 | lecciones 29–45: grep, regex, sort/uniq, cut/tr, sed, awk (campos y cuentas), binarios | todo en nivel ≥ 3 |
| **2½ · Acto II½: automatizar** | semanas 6–8 | lecciones 46–58: el entorno, scripts I y II, cron, git, vim | sus desafíos en nivel ≥ 3 |
| **3 · Acto III: identidad y permisos** | semanas 8–11 | lecciones 59–69: permisos, umask y grupos, bits especiales, ACL, cuentas | sus desafíos en nivel ≥ 3 |
| **4 · Acto IV: el sistema** | semanas 11–14 | lecciones 70–86: el mapa del sistema (/proc, /dev, /boot, findmnt), procesos, systemd, paquetes, red, discos | ídem |
| **5 · Acto V: con root** | semanas 14–17 | lecciones 87–98: LXD, cuentas, dueños, sudoers, Docker y ssh con claves (en el contenedor `lab`). Después: mount y fstab, LVM, firewall, sshd | sus desafíos en nivel ≥ 3 |
| **6 · Simulacros LFCS** | semanas 17–19 | 2 simulacros por semana | aprobar 3 seguidos con ≥ 75 % |
| **7 · Hacia ciberseguridad y GRC** | en paralelo, desde ya | el Despacho: un encargo de auditoría por cada tema aprendido (respaldos, registros; después cuentas y accesos, un servidor web expuesto, seguimiento) · hardening, logs y forense | cada encargo aprobado en modo de campo, con todo encontrado y sin falsos positivos |

Las etapas 0 a 5 tienen 98 lecciones y 45 desafíos. Casi todas son cápsulas de 20 a 25 minutos (4 a 7 pasos); unas pocas, de un solo tema, siguen siendo de unos 30. Las 0 a 4, sin root. Lo que en un servidor pide `sudo` (useradd, apt install, ip addr add, mount) lo escribís en un script y el motor lo revisa simulado; systemd lo practicás con tu instancia de usuario (`systemctl --user`), que tiene las mismas reglas que la del sistema. La etapa 5 es con root de verdad, adentro de un contenedor LXD (`lab`) que armás en la lección de LXD: cada lección y cada sala empiezan volviendo a su snapshot `limpio`, así que romper no cuesta nada.

**Antes del Acto III**, en la VM: `sudo apt install acl` (la lección de ACL lo pide). En WSL, si querés usar `sg` en la lección de grupos: `sudo apt install util-linux-extra`.

## La ruta SOC (mientras estudiás Cisco CyberOps y Security+)

Desde diciembre de 2026 tu foco está en SOC y en Security+. La kata sigue todos los días (15 a 20 minutos), porque mantiene lo que ya sabés. Pero en el Aula **no hace falta seguir el orden del mapa**: con `aula empezar <tema>` tomás la lección que quieras. Esta es la que más te sirve para lo que estás estudiando, en este orden:

| # | Lecciones (en orden) | Lo que te da para SOC y Security+ | Además abre |
| :-- | :-- | :-- | :-- |
| 1 | `awk` · `awk-filtros` · `awk-cuentas` | **análisis de logs**: contar por IP, por usuario o por hora; filtrar por un campo; quedarte con el máximo. Lo que hace un analista todo el día | los desafíos `awk-campos` y `awk-cuentas`, y el encargo **registros** del Despacho (auditar los registros de acceso de un estudio contable) |
| 2 | `bytes` · `base64` · `cifrar` | codificar no es cifrar; los números mágicos (la extensión miente); base64 en payloads y adjuntos; hash frente a cifrado | el desafío `binarios` |
| 3 | `permisos` · `permisos-carpetas` · `chmod-letras` | rwx y octal: leer un `ls -l` y decir quién puede qué. La base del mínimo privilegio | el desafío `permisos` |
| 4 | `identidad` · `umask` · `setuid` · `setgid-sticky` | con qué identidad corre cada proceso; SUID como camino de escalada de privilegios; las carpetas compartidas | `umask-grupos` y `bits-especiales` |
| 5 | `usuarios` · `usuarios-cambios` | `/etc/passwd`, `/etc/shadow` y `/etc/group`: revisar cuentas (UID 0 de más, cuentas sin contraseña, bajas que siguen activas) | `usuarios-grupos` |
| 6 | `procesos` · `trabajos` · `senales` · `fhs-virtual` | qué corre, quién lo lanzó y desde dónde (`ps`, `/proc/PID`); cómo frenarlo | `procesos` (`fhs-sistema` se abre después, con `fhs-montajes`) |
| 7 | `red` · `nombres` · `puertos` | qué escucha y hacia dónde habla la máquina (`ip`, `ss -tln`, DNS, `curl`): lo primero que se mira en un equipo comprometido | `red` |
| 8 | `cron` · `cron-entorno` · `systemd` · `servicio` · `timers` | **persistencia**: dónde se esconde algo que vuelve a arrancar (cron, servicios, timers) y dónde quedan sus huellas (el journal) | `cron` y `systemd` |

- **Una lección por día alcanza.** Si un día hay poco tiempo, la kata sola está bien.
- Cada lección supone las anteriores del mapa. Si al saltar aparece algo que no viste (una variable, un `if`), pedile al Tutor que te lo explique antes de seguir.
- Lo que queda afuera por ahora (scripts, git, vim, ACL, discos, el Acto V) no se pierde: lo retomás después de Security+.
- **En lab-server**, los retos que acompañan esta ruta son `quien-entro` (fuerza bruta contra root en `auth.log`) y `leer-logs`. Son trabajo de SOC adentro de un servidor.

## lab-server (antes del Despacho)

Para sentirte cómodo **adentro** de un servidor antes de auditar uno, está `D:\lab-server`. Es otro repo, en la misma VM: entrás por `ssh srv` a un servidor de práctica con sudo, y vas reto por reto, primero guiado y después solo. Se usa abriendo una conversación nueva en `D:\lab-server` con **`/mentor`**, uno o dos retos por sesión, los días que no hay lección nueva. Los módulos 0 a 2 están abiertos. Los siguientes se escriben cuando apruebes en el Aula las lecciones de cada tema.

## El Despacho (una vez por semana)

Cuando `auditor mapa` muestra un encargo abierto (sin 🔒), reservá una sesión de 45 a 75 minutos, **después** de la kata:

0. **La primera vez, la norma** (unos 20 minutos, una sola vez): `/auditor norma`, las 4 cápsulas de ISO 27001. Después, 3 a 5 situaciones de `/auditor practica` al empezar cada sesión del Despacho, y `auditor control <palabra>` cada vez que dudes qué número citar.
1. En Claude: **`/auditor`** → el Socio te muestra el mapa y te da la carta de encargo. La primera vez, el servidor del cliente tarda 1 o 2 minutos en armarse.
2. Leé la guía (el método) por partes: "seguí".
3. **Dos terminales**: en una, `auditor conectar` (entrás al servidor del cliente, solo lectura); en la otra, la VM, para `auditor responder` y `auditor check`.
4. Cada prueba te pide una evidencia. Si encontrás una falla, anotala **en el momento** en `~/papeles/hallazgos.md` (adentro del servidor, con nano).
5. La última prueba es pasar los papeles en limpio; `auditor cerrar` arma tu informe en `~/auditoria/` de la VM. Después, pedile al Socio que revise la redacción.

Aprobado el guiado, el mismo encargo se repite **de campo** (`/auditor encargo <id> --campo`): otras fallas, sin pruebas guiadas. Al entregar (`auditor informe`) ves qué había y qué se te pasó. Una partida de campo por semana mantiene el método fresco.

## El Gimnasio (cuando algo no te sale)

Si en una kata o en el Aula notás que un comando no te sale de memoria, no esperes a que el repaso lo traiga: pedíselo a Claude.

1. En Claude: **`/gimnasio grep -Rl`** (o "quiero practicar comparar archivos con sha256sum"). Claude busca si ya hay un ejercicio de eso; si no, lo escribe, lo prueba y lo sube a tu VM. También podés pedirle que sume las lecciones que cerraste ("sumá las aulas nuevas al gim").
2. En la VM: **`gim empezar <ejercicio>…`** (Claude te dice cuál). Son 3 rondas: la misma práctica con otro escenario y un nivel más difícil cada vez. Trabajás en `~/gimnasio/sala`.
3. `gim check` verifica · `gim pista` ayuda sin costo · `gim reiniciar` vuelve a armar la sala si rompiste los archivos · `gim solucion` muestra la solución · `gim siguiente` pasa al próximo.
4. Al terminar, en Claude: **`/gimnasio revisar`**: qué salió limpio, dónde te trabaste y la bandera que te ahorraba un paso.

**Para lo que se va olvidando:** `gim repaso` elige solo los 5 temas que hace más tiempo que no tocás (en el Gimnasio o en una kata) y arma una sala de cada uno. Una o dos veces por semana, en lugar de una rutina, alcanza. `gim lista` muestra todos los temas aprobados del Aula con la última vez que los hiciste, y cualquiera se abre con `gim empezar <tema>`.

No cambia tu repaso espaciado. 10 a 20 minutos alcanzan; buen momento: después de la kata en la que algo se trabó.

## Modos extra (cuando te sobra un rato)

| Le decís a Claude | Qué es | Para qué |
| :-- | :-- | :-- |
| `/cazar` | una bandera que nunca usaste, de un comando que ya conocés: 3 minutos para leerla en `man` y usarla | leer man rápido, que es lo que vas a tener en el examen |
| `/inverso` | ves unos archivos y una salida; escribís en `~/rogue/inverso/respuesta.sh` un comando que la produzca | recordar el comando a partir de lo que tiene que salir |

No cambian tu repaso: son práctica libre. Buen momento: después de la bitácora, o un día liviano.

## Si algo falla

| Síntoma | Qué hacer |
| :-- | :-- |
| "sin acceso SSH" | ¿VM encendida? ¿cambió la IP? (ver arriba) |
| Un paso "de uso" dice que tu historial está vacío | abrí una terminal SSH nueva: el registro se carga al iniciar la terminal |
| `/kata` dice "Todavía no hay desafíos para vos" | todavía no aprobaste ninguna lección: arrancá con `/aula` |
| Rompiste el sandbox del Aula | `/aula reset` |
| La sala quedó rara o vacía | `cd ~/rogue/sala` otra vez (cada sala nueva vacía la carpeta) |
| Creés que un check se equivoca | decilo: Claude lo revisa y, si es un falso negativo, corrige el verificador |
| Después de actualizar el lab en Windows | en la VM: `cd ~/lab-linux-bidimension && git pull` |
| `auditor` dice "no pude crear el servidor" | falta espacio: `df -h /`. Si el disco tiene lugar sin asignar en el LVM: `sudo lvextend -r -l +100%FREE /dev/ubuntu-vg/ubuntu-lv` |
| `auditor: command not found` o `gim: command not found` | corré otra vez `bash install.sh` en el repo de la VM (crea los lanzadores) y abrí una terminal nueva |
