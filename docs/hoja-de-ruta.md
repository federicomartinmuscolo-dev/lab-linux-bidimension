# Hoja de ruta · cómo usar el lab todos los días

## Tus primeras dos semanas

Esta tabla es la del arranque (noviembre de 2026), por nombre de lección: el número de cada una lo da `aula mapa`, y cambia cuando se agregan actos. Hoy el mapa empieza con el Acto 0 (primeros pasos, ver archivos, buscar ayuda, más ayuda y la FHS de todos los días). Si ya hiciste las del Acto 0 antes de 2026-11-29, te quedan pendientes primeros pasos y ver archivos: son cortas, hacelas como repaso. La parte de /proc, /dev, /boot y findmnt se mudó a la lección del mapa del sistema, al principio del Acto IV.

Comodines, crear-copiar y enlaces ya los jugaste en v3: están en nivel 1 y vuelven a la kata. Sus lecciones van a ir rápido, pero hacelas igual, porque llenan los huecos que te dejó haberlos aprendido "a ciegas".

| Día | Kata (primero) | Aula (después) |
| :-- | :-- | :-- |
| 1 | repaso de comodines, crear-copiar y enlaces | comodines (rápida) y crear y copiar |
| 2 | lo que venza | enlaces y find |
| 3 | lo que venza + **find** (desbloqueado ayer) | redirecciones |
| 4 | … + redirecciones | tee y stdin |
| 5 | … + tee | tar |
| 6 | … + tar | sha256 |
| 7 | día liviano: solo la kata y releer la bitácora de la semana | — |
| 8–14 | lo que venza + lo desbloqueado | diff, grep, regex, sort, cut y tr, sed, awk y awk con cuentas, binarios: una por día (son de unos 30 minutos) |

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

¿Trabado más de 5 minutos? `/kata pista`: 1 es una pregunta, 2 te dice dónde leer en `man`, 3 te muestra el párrafo. Cuesta nivel, pero mucho menos que rendirse. Y si una sala te muestra que no entendiste el tema, volvé a su lección: `aula empezar <tema>`.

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
| **0 · Acto 0: orientarse** | ya | lecciones 1–5: primeros pasos (cd, ls, rutas), ver archivos (cat, less, head, tail, wc), --help, man, apropos, type, help, info, y la FHS de todos los días | sus cinco desafíos en nivel ≥ 3: te movés sin pensar y encontrás cualquier opción y cualquier archivo en un minuto |
| **1 · Acto I: archivos y flujos** | semanas 1–3 | lecciones 6–14 y sus desafíos | las 9 lecciones aprobadas y sus desafíos en nivel ≥ 3 |
| **2 · Acto II: texto y datos** | semanas 3–6 | lecciones 15–22: grep, regex, sort/uniq, cut/tr, sed, awk (campos y cuentas), binarios | todo en nivel ≥ 3 |
| **2½ · Acto II½: automatizar** | semanas 6–8 | lecciones 23–28: el entorno, scripts I y II, cron, git, vim | sus desafíos en nivel ≥ 3 |
| **3 · Acto III: identidad y permisos** | semanas 8–11 | lecciones 29–33: permisos, umask y grupos, bits especiales, ACL, cuentas | sus desafíos en nivel ≥ 3 |
| **4 · Acto IV: el sistema** | semanas 11–14 | lecciones 34–39: el mapa del sistema (/proc, /dev, /boot, findmnt), procesos, systemd, paquetes, red, discos | ídem |
| **5 · Acto V: con root** | semanas 14–17 | lecciones 40–45: LXD, cuentas, dueños, sudoers, Docker y ssh con claves (en el contenedor `lab`). Después: mount y fstab, LVM, firewall, sshd | sus desafíos en nivel ≥ 3 |
| **6 · Simulacros LFCS** | semanas 17–19 | 2 simulacros por semana | aprobar 3 seguidos con ≥ 75 % |
| **7 · Hacia ciberseguridad** | después | hardening, logs y forense, OverTheWire Bandit | — |

Las etapas 0 a 5 tienen 45 lecciones y 45 desafíos, todas de unos 30 minutos (6 a 9 pasos). Las 0 a 4, sin root. Lo que en un servidor pide `sudo` (useradd, apt install, ip addr add, mount) lo escribís en un script y el motor lo revisa simulado; systemd lo practicás con tu instancia de usuario (`systemctl --user`), que tiene las mismas reglas que la del sistema. La etapa 5 es con root de verdad, adentro de un contenedor LXD (`lab`) que armás en la lección de LXD: cada lección y cada sala empiezan volviendo a su snapshot `limpio`, así que romper no cuesta nada.

**Antes del Acto III**, en la VM: `sudo apt install acl` (la lección de ACL lo pide). En WSL, si querés usar `sg` en la lección de grupos: `sudo apt install util-linux-extra`.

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
