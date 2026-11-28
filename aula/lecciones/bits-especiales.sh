# Lección del Aula · bits especiales: setuid, setgid y sticky (desbloquea "bits-especiales")
# Versión 2: teoría por partes, demos "por dentro", pista en dos niveles y "qué pasó" completo.
LECCION_ID=bits-especiales
LECCION_VERSION=2
LECCION_TITULO="Bits especiales: setuid, setgid y sticky"
LECCION_ATOMO=bits-especiales
LECCION_MINUTOS=45
LECCION_COMANDOS="chmod stat find ls"

# ── teoría ──────────────────────────────────────────────────────────────────
TEORIA_TIT[1]="El modelo: el cuarto dígito, y qué hace cada bit"
teoria_1() {
    cat <<'EOF'
Además de los nueve permisos rwx, cada archivo tiene tres bits más. Son el dígito que
va ADELANTE en el octal (el que la umask mostraba como 0):

   chmod 2775 carpeta          2   775
                               └── bits especiales · después los rwx de siempre

   4   setuid    (set user ID)
   2   setgid    (set group ID)
   1   sticky

   Se suman como los demás: 6 = setuid + setgid, 3 = setgid + sticky.

No tienen columna propia en ls -l: se muestran EN EL LUGAR DE LA x de una clase.

   setuid → en la x del dueño     -rwsr-xr-x      s  (con x)    S  (sin x)
   setgid → en la x del grupo     drwxrwsr-x      s  (con x)    S  (sin x)
   sticky → en la x de otros      drwxrwxrwt      t  (con x)    T  (sin x)

   La minúscula dice "el bit está Y también la x". La MAYÚSCULA dice "el bit está,
   pero la x no": casi siempre es un error, porque el bit no sirve sin la x.

Qué hace cada uno depende de si está en un programa o en una carpeta:

               en un PROGRAMA                        en una CARPETA
   setuid      corre con la identidad del DUEÑO      (Linux lo ignora)
               del programa, no la tuya
   setgid      corre con el GRUPO del programa       lo que se crea adentro
                                                     hereda el GRUPO de la carpeta
   sticky      (ya no se usa en archivos)            cada uno solo puede borrar
                                                     SUS archivos (como /tmp)

Los tres resuelven el mismo tipo de problema: los permisos rwx no alcanzan para
expresar algo que hace falta en la vida real.

   · "Cualquiera tiene que poder cambiar SU contraseña, que está en un archivo que
     solo root puede escribir" → setuid en passwd (parte 2)
   · "Todo lo que el equipo cree en esta carpeta tiene que ser del grupo del equipo"
     → setgid en la carpeta (parte 3)
   · "Todos pueden escribir en /tmp, pero nadie puede borrar lo de otro"
     → sticky en /tmp (parte 4)

Demo 1: los tres, en archivos reales del sistema.
EOF
}

TEORIA_TIT[2]="setuid y setgid en programas: correr como otro"
teoria_2() {
    cat <<'EOF'
El problema: tu contraseña está guardada en /etc/shadow, y /etc/shadow es de root con
permisos 640 (lo lee el grupo shadow, lo escribe solo root). Si los permisos
mandaran siempre, nunca podrías cambiarla.

   $ ls -l /usr/bin/passwd /etc/shadow
   -rwsr-xr-x 1 root root   … /usr/bin/passwd     ← s en la x del dueño: setuid
   -rw-r----- 1 root shadow … /etc/shadow

La solución: passwd tiene setuid y es de root. Cuando lo ejecutás, el proceso NO corre
con tu identidad sino con la del DUEÑO del programa: root. Ese proceso sí puede
escribir /etc/shadow. Y el programa mismo se encarga de dejarte cambiar solo TU
contraseña.

   Por dentro, un proceso tiene dos identidades:
      real        quién lo lanzó (vos)
      efectiva    con quién se revisan los permisos (con setuid: el dueño del archivo)

setgid en un programa es lo mismo, con el grupo: el proceso corre con el grupo del
programa. Por ejemplo, chage o ssh-agent.

Dos cosas que hay que saber:

   1. Linux IGNORA el setuid en los scripts (#!/bin/bash…). Sería demasiado fácil de
      abusar: alguien podría cambiar variables de entorno y hacer que el script haga
      otra cosa como root. Solo funciona en programas compilados (demo 8).

   2. Un programa setuid de root es un PELIGRO si tiene un error: cualquier usuario
      que lo engañe ejecuta código como root. Por eso es de lo primero que se revisa
      en una auditoría de seguridad (y lo primero que busca un atacante):

         find / -perm -4000 -type f 2>/dev/null      todos los setuid del sistema

      Si aparece uno que no debería estar (en /home, en /tmp, un bash con setuid),
      es una alarma. En ciberseguridad se llama escalada de privilegios.

   Poner setuid a un programa tuyo no te da nada: correría con TU identidad, que es la
   del dueño. El peligro es el setuid de root.

Demos 1, 2 y 8: los setuid del sistema, passwd por dentro, y el script que lo ignora.
EOF
}

TEORIA_TIT[3]="setgid en carpetas: la carpeta del equipo"
teoria_3() {
    cat <<'EOF'
Este es el que más vas a usar como sysadmin.

El problema: un equipo comparte /srv/proyecto. Cada uno crea archivos, y cada archivo
nace con el grupo PRIMARIO de quien lo crea (lección anterior). Al rato, la carpeta
es un mosaico de grupos y nadie puede editar lo de los demás.

La solución: setgid en la carpeta. Todo lo que se cree ADENTRO nace con el GRUPO DE
LA CARPETA, no con el de quien lo crea. Y las subcarpetas que se creen heredan
también el bit, así que funciona en todo el árbol.

   La receta completa de una carpeta de equipo:

   mkdir proyecto
   chgrp equipo proyecto        1. la carpeta es del grupo del equipo
   chmod 2775 proyecto          2. setgid (2) + rwx para el grupo
                                3. y cada miembro con umask 002, para que lo que
                                   cree nazca con g+w (664 / 775)

   $ ls -ld proyecto
   drwxrwsr-x 2 feeder equipo … proyecto     ← la s en la x del grupo

⚠ Lo que setgid NO hace:

   · no cambia el grupo de lo que ya estaba adentro (para eso, chgrp -R)
   · mv NO cambia el grupo: mover es cambiar el nombre de lugar (lección de crear y
     copiar), el inodo es el mismo, con su grupo de siempre. Un archivo que traés con
     mv conserva su grupo viejo. cp crea uno nuevo, que sí hereda el grupo de la carpeta (demo 4).
   · no da permisos: si alguien crea un archivo 644, el grupo igual no lo puede
     escribir. Por eso la umask 002 es parte de la receta.

Demos 3 y 4: la herencia del grupo, y mv contra cp.
EOF
}

TEORIA_TIT[4]="El sticky bit: /tmp, donde todos escriben"
teoria_4() {
    cat <<'EOF'
El problema, de la lección de permisos: borrar un archivo depende de la w de la
CARPETA, no del archivo. En una carpeta donde todos tienen w, cualquiera podría borrar
lo de cualquiera.

/tmp es justamente así: todos tienen que poder crear archivos temporales ahí.

   $ ls -ld /tmp
   drwxrwxrwt 18 root root … /tmp       ← la t en la x de otros: sticky   (1777)

Con el sticky bit, en esa carpeta un archivo solo lo pueden BORRAR o RENOMBRAR:
   · su dueño
   · el dueño de la carpeta
   · root

Los demás pueden crear archivos propios, y leer o escribir los ajenos si los permisos
de ESOS archivos lo dejan, pero no borrarlos ni cambiarles el nombre.

   La receta de una carpeta pública:
   mkdir publica
   chmod 1777 publica           sticky (1) + rwx para todos

   O una carpeta de entregas, donde un grupo deja archivos y nadie borra los de otro:
   chgrp alumnos entregas
   chmod 3770 entregas          setgid (2) + sticky (1) = 3, y rwx para el grupo

El nombre viene de cuando se usaba en programas, para que quedaran "pegados" en la
memoria. Hoy en archivos no hace nada: solo importa en carpetas.

Demo 7: una carpeta pública, y /tmp.
EOF
}

TEORIA_TIT[5]="Poner, sacar y buscar los bits"
teoria_5() {
    cat <<'EOF'
Con letras:

   chmod u+s programa       setuid             chmod u-s    sacarlo
   chmod g+s carpeta        setgid             chmod g-s    sacarlo
   chmod +t carpeta         sticky (= o+t)     chmod -t     sacarlo

Con números, el cuarto dígito adelante:

   chmod 4755 programa      setuid + rwxr-xr-x
   chmod 2775 carpeta       setgid + rwxrwxr-x
   chmod 1777 carpeta       sticky + rwxrwxrwx
   chmod 3770 carpeta       setgid + sticky + rwxrwx---

   stat -c %a te da los cuatro dígitos cuando hay bits (2775); si no hay, tres (755).

⚠ La trampa: en una CARPETA, chmod con tres dígitos NO saca el setgid.

   $ chmod 2775 equipo
   $ chmod 755 equipo
   $ stat -c %a equipo
   2755                        ← el setgid sigue ahí

   Para las carpetas, chmod respeta el setgid que no nombraste (es a propósito: así
   un chmod de rutina no rompe una carpeta de equipo). Para sacarlo, hay que decirlo:
   chmod g-s equipo   (o con cinco dígitos: chmod 00755 equipo). En un ARCHIVO, en
   cambio, chmod 755 sí saca el setuid y el setgid.

Buscar archivos por sus bits, con find -perm:

   find / -perm -4000 -type f      los que tienen setuid
   find / -perm -2000 -type d      las carpetas con setgid
   find . -perm /6000              los que tienen setuid O setgid (cualquiera)
   find . -perm -6000              los que tienen los DOS

   -perm -MODO   tiene TODOS esos bits (y puede tener más)
   -perm /MODO   tiene ALGUNO de esos bits
   -perm MODO    tiene EXACTAMENTE esos permisos, ni uno más

   El 2>/dev/null en find / es para tirar los "Permission denied" de las carpetas
   que no podés leer (lección de redirecciones).

Demos 5, 6 y 9: la S mayúscula, el chmod que no saca el setgid, y find -perm.
EOF
}

TEORIA_TIT[6]="Errores típicos, machete y dónde leerlo"
teoria_6() {
    cat <<'EOF'
Los errores que más aparecen, y POR QUÉ pasan:

  ✘ chmod 755 equipo   para "limpiar" una carpeta, y el setgid sigue
    En carpetas, chmod conserva el setgid que no nombrás.
    → chmod g-s equipo   (o chmod 00755 equipo)

  ✘ drwxrwSr-x   (S mayúscula) en una carpeta de equipo
    Tiene el setgid pero el grupo no tiene x: los del grupo no pueden entrar.
    → chmod g+x carpeta

  ✘ chmod u+s mi-script.sh   esperando que corra como otro
    Linux ignora el setuid en los scripts.

  ✘ traer archivos a la carpeta de equipo con mv, y quedan con el grupo viejo
    mv no crea un archivo nuevo: conserva su grupo.
    → cp (y borrar el original), o chgrp después

  ✘ setgid en la carpeta, pero el grupo igual no puede editar lo que se crea
    El grupo se hereda; los permisos no.   → umask 002 en los miembros

  ✘ carpeta pública con 777 sin sticky, y alguien borró todo
    Con w en la carpeta, cualquiera borra cualquier cosa.   → chmod 1777

  ✘ find / -perm 4000   y no encuentra nada
    Sin - ni /, es "exactamente 4000" (setuid y ningún otro permiso).
    → find / -perm -4000

Machete:

  4 setuid · 2 setgid · 1 sticky       el cuarto dígito, adelante
  s/S en la x del dueño                 setuid (S: sin x)
  s/S en la x del grupo                 setgid (S: sin x)
  t/T en la x de otros                  sticky (T: sin x)
  chmod u+s · g+s · +t                  poner      chmod u-s · g-s · -t    sacar
  chmod 2775 d                          carpeta de equipo (con chgrp y umask 002)
  chmod 1777 d                          carpeta pública (como /tmp)
  stat -c %a                            los 4 dígitos
  find / -perm -4000 -type f 2>/dev/null     auditar los setuid
  find . -perm /6000                    setuid o setgid

Dónde leerlo:

  man gnuchmod  →  /SETUID AND SETGID   ·   /RESTRICTED DELETION
  info coreutils 'Mode Structure'       (los 12 bits, explicados)
  man find      →  /-perm mode          (la diferencia entre -, / y nada)

Con esto ya podés ir a los pasos: aula paso
EOF
}

preparar() {
    printf '#!/bin/bash\necho "corro como el UID $(id -u)"\n' > script.sh; chmod 755 script.sh
    printf 'apuntes\n' > traido.txt; chmod 664 traido.txt
}

# ── demos ───────────────────────────────────────────────────────────────────
DEMO_TIT[1]="los tres bits, en el sistema"
DEMO_CMD[1]='ls -l /usr/bin/passwd
ls -ld /tmp
stat -c "%a %A %n" /usr/bin/passwd /tmp
find /usr/bin -perm -2000 -type f 2>/dev/null'
DEMO_TXT[1]="passwd tiene la s en la x del dueño (setuid): 4755. /tmp tiene la t en la x de otros
(sticky): 1777. Y el find lista los programas con setgid: corren con el grupo del
programa (chage, por ejemplo, con el grupo shadow)."

DEMO_TIT[2]="por dentro: por qué passwd necesita setuid"
DEMO_CMD[2]='stat -c "%U %G %a %n" /usr/bin/passwd /etc/shadow
cat /etc/shadow
find /usr/bin -perm -4000 -type f 2>/dev/null'
DEMO_TXT[2]="/etc/shadow es de root, 640: vos no lo podés ni leer (cat falla). passwd es de root y
tiene setuid: cuando lo ejecutás, el proceso corre como root y puede escribir
/etc/shadow. La lista del final son todos los setuid de /usr/bin: cada uno es un
programa que corre como su dueño. Por eso se auditan."

DEMO_TIT[3]="setgid en una carpeta: lo de adentro hereda el grupo"
DEMO_CMD[3]='mkdir equipo; chgrp users equipo; chmod 2775 equipo
ls -ld equipo
touch fuera.txt equipo/dentro.txt; mkdir equipo/sub
stat -c "%G %a %n" fuera.txt equipo/dentro.txt equipo/sub'
DEMO_TXT[3]="fuera.txt nació con tu grupo primario. equipo/dentro.txt, con users: el grupo de la
carpeta. Y la subcarpeta nació con users Y con el setgid (2775): el bit se hereda, así
que funciona en todo el árbol."

DEMO_TIT[4]="por dentro: mv conserva el grupo, cp no"
DEMO_CMD[4]='mkdir eq; chgrp users eq; chmod 2775 eq
touch a.txt b.txt; stat -c "%G %n" a.txt b.txt
mv a.txt eq/; cp b.txt eq/
stat -c "%G %n" eq/a.txt eq/b.txt'
DEMO_TXT[4]="a.txt llegó con mv y siguió con tu grupo: mv no crea un archivo, solo cambia el nombre
de lugar (mismo inodo, mismo grupo). b.txt llegó con cp: la copia es un archivo NUEVO,
creado adentro de la carpeta, y heredó users."

DEMO_TIT[5]="la S y la T mayúsculas: el bit sin la x"
DEMO_CMD[5]='mkdir s1; chmod 2770 s1; ls -ld s1
chmod g-x s1; ls -ld s1
mkdir t1; chmod 1777 t1; ls -ld t1
chmod o-x t1; ls -ld t1'
DEMO_TXT[5]="Con la x, el bit se ve en minúscula (s, t). Al sacarle la x, en MAYÚSCULA (S, T): el
bit sigue, pero sin la x no sirve (los del grupo no pueden ni entrar a s1). Una
mayúscula en ls -l casi siempre es un error."

DEMO_TIT[6]="por dentro: chmod 755 no le saca el setgid a una carpeta"
DEMO_CMD[6]='mkdir d; chmod 2775 d; stat -c "%a %n" d
chmod 755 d; stat -c "%a %n" d
chmod g-s d; stat -c "%a %n" d
touch f; chmod 4755 f; chmod 755 f; stat -c "%a %n" f'
DEMO_TXT[6]="En la carpeta, chmod 755 dejó 2755: chmod respeta el setgid de las carpetas si no lo
nombrás. g-s lo sacó. En el archivo, en cambio, chmod 755 sí sacó el setuid (4755 →
755). La diferencia es a propósito: un chmod de rutina no rompe una carpeta de equipo."

DEMO_TIT[7]="el sticky bit: la carpeta pública"
DEMO_CMD[7]='mkdir publica; chmod 1777 publica
ls -ld publica /tmp
touch publica/mio.txt; rm publica/mio.txt && echo "lo mío lo borro"'
DEMO_TXT[7]="publica/ quedó como /tmp: drwxrwxrwt. Cualquiera crea archivos ahí, y cada uno borra lo
suyo. Lo que no puede es borrar el de OTRO usuario (no lo podemos mostrar con un solo
usuario: probalo en /tmp con un archivo de root, solo mirando)."

DEMO_TIT[8]="por dentro: el setuid en un script se ignora"
DEMO_CMD[8]='chmod u+s script.sh; ls -l script.sh
./script.sh
id -u'
DEMO_TXT[8]="script.sh tiene la s, pero corre con TU UID: Linux ignora el setuid en los scripts,
por seguridad. Y aunque no lo ignorara, el dueño sos vos: correría como vos. El
setuid peligroso es el de un programa de ROOT."

DEMO_TIT[9]="find -perm: -, / y nada"
DEMO_CMD[9]='touch u g ug; chmod 4755 u; chmod 2755 g; chmod 6755 ug
find . -maxdepth 1 -type f -perm -4000
find . -maxdepth 1 -type f -perm /6000
find . -maxdepth 1 -type f -perm -6000
find . -maxdepth 1 -type f -perm 4000'
DEMO_TXT[9]="-4000: los que tienen setuid (u y ug). /6000: los que tienen setuid O setgid (los
tres). -6000: los que tienen LOS DOS (ug). Y 4000 sin signo: exactamente 4000, o sea
setuid sin ningún permiso más. Ninguno."

# ── pasos ───────────────────────────────────────────────────────────────────
PASO_TIPO[1]=respuesta
PASO_TXT[1]="Mirá ls -l /usr/bin/passwd. ¿Qué letra aparece en el lugar de la x del DUEÑO?"
PASO_RESP[1]='s'
PASO_AYUDA[1]="Las tres primeras letras de los permisos son las del dueño. La tercera, donde
suele estar la x, es otra cosa."
PASO_AYUDA2[1]="Los bits especiales no tienen columna propia: el setuid se muestra en el lugar
de la x del dueño. Si está con x, en minúscula; sin x, en mayúscula."
PASO_SOL[1]='echo s'
PASO_OK[1]="s: el setuid, con la x (minúscula). passwd corre con la identidad de su dueño, root,
no con la tuya.
Si fuera S mayúscula, tendría el setuid pero no la x: no se podría ejecutar.
En octal es 4755: el 4 de adelante es el setuid."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="¿Qué archivo tiene que modificar passwd, que solo root puede escribir, y por el que
necesita el setuid? (la ruta completa)"
PASO_RESP[2]='/etc/shadow|etc/shadow|shadow'
PASO_AYUDA[2]="Es donde están las contraseñas (cifradas). Probá ls -l en /etc y buscá uno de root
que vos no puedas ni leer."
PASO_AYUDA2[2]="En la lección del Acto 0 viste que /etc/passwd tiene una x en el campo de la
contraseña: la contraseña de verdad está en otro archivo, que solo root lee y
escribe. man 5 passwd lo nombra. Es el que passwd tiene que cambiar."
PASO_SOL[2]='echo /etc/shadow'
PASO_OK[2]="/etc/shadow: es de root, con 640. Vos no lo podés ni leer.
passwd es de root y tiene setuid: cuando lo corrés, el proceso corre como root y puede
escribir /etc/shadow, y el programa se encarga de que solo cambies TU contraseña.
Un programa setuid de root con un error es una puerta a root: por eso se auditan."

PASO_TXT[3]="Armá la carpeta de equipo: creá equipo/, que sea del grupo users, con setgid, y con
rwx para el dueño y el grupo y r-x para otros."
PASO_AYUDA[3]="Tres pasos: mkdir, chgrp y un chmod con cuatro dígitos (el primero es el de los
bits especiales)."
PASO_AYUDA2[3]="El setgid vale 2 en el dígito de adelante. Los permisos que te piden son rwx (7),
rwx (7), r-x (5). Juntos: 2 y 775. El chgrp va porque lo de adentro va a heredar el
grupo de la CARPETA: tiene que ser el del equipo."
PASO_SOL[3]='mkdir equipo
chgrp users equipo
chmod 2775 equipo'
PASO_OK[3]="equipo/ quedó drwxrwsr-x, del grupo users: la s en la x del grupo es el setgid.
Todo lo que se cree adentro va a nacer con el grupo users, lo cree quien lo cree.
Es la receta de una carpeta compartida: chgrp + 2775 (+ umask 002 en los miembros)."
verificar_3() {
    check_existe "existe equipo/" equipo d
    check_eq "equipo/ es del grupo users" users "$(stat -c %G equipo 2>/dev/null)"
    check_eq "equipo/ tiene 2775" 2775 "$(stat -c %a equipo 2>/dev/null)"
}

PASO_TXT[4]="Creá adentro de equipo/ el archivo plan.txt y la subcarpeta docs/. Después mirá su
grupo (stat -c '%G %a %n')."
PASO_AYUDA[4]="touch y mkdir, como siempre. Lo interesante es lo que muestra stat después."
PASO_AYUDA2[4]="No hace falta ningún chgrp: el setgid de equipo/ hace que todo lo que se cree
adentro nazca con el grupo de la carpeta. Fijate también los permisos de docs/: el bit
se hereda a las subcarpetas."
PASO_SOL[4]='touch equipo/plan.txt
mkdir equipo/docs'
PASO_OK[4]="plan.txt y docs/ nacieron con el grupo users, sin ningún chgrp. Y docs/ nació con el
setgid (2775): el bit se hereda, así que funciona en todo el árbol.
Afuera de equipo/, el mismo touch daba tu grupo primario.
Ojo: si traés un archivo con mv, conserva su grupo viejo (paso que sigue)."
verificar_4() {
    check_eq "equipo/plan.txt nació con el grupo users" users "$(stat -c %G equipo/plan.txt 2>/dev/null)"
    check_eq "equipo/docs/ nació con el grupo users" users "$(stat -c %G equipo/docs 2>/dev/null)"
    if [ $(( 8#$(stat -c %a equipo/docs 2>/dev/null || echo 0) & 8#2000 )) != 0 ]; then pass "equipo/docs/ heredó el setgid"
    else fail "equipo/docs/ heredó el setgid" "una s en la x del grupo" "$(stat -c %A equipo/docs 2>/dev/null)"; fi
}

PASO_TIPO[5]=respuesta
PASO_TXT[5]="El error típico. Mové traido.txt adentro de equipo/ con mv, y mirá su grupo. ¿Es
users? (si o no)"
PASO_RESP[5]='no'
PASO_AYUDA[5]="mv traido.txt equipo/ y después stat -c %G equipo/traido.txt. ¿Qué hace mv por
dentro (lección de crear y copiar)?"
PASO_AYUDA2[5]="El setgid de la carpeta actúa cuando se CREA algo adentro. mv, en el mismo disco,
no crea nada: cambia el nombre de lugar y el inodo es el mismo, con el grupo que ya
tenía. cp sí crearía un archivo nuevo."
PASO_SOL[5]='mv traido.txt equipo/; [ "$(stat -c %G equipo/traido.txt)" = users ] && echo si || echo no'
PASO_OK[5]="No: traido.txt conservó tu grupo. mv no creó un archivo nuevo, así que el setgid no
tuvo nada que hacer.
Con cp sí se heredaba el grupo: la copia es un archivo nuevo, creado adentro.
Para arreglar lo que ya está:  chgrp users equipo/traido.txt  (o chgrp -R para todo)."

PASO_TIPO[6]=respuesta
PASO_TXT[6]="Otra trampa. Corré  chmod 755 equipo  y mirá stat -c %a equipo. ¿Se fue el setgid?
(si o no)"
PASO_RESP[6]='no'
PASO_AYUDA[6]="Corrélo y fijate cuántos dígitos muestra stat."
PASO_AYUDA2[6]="En las CARPETAS, chmod conserva el setgid que no nombrás explícitamente: un
chmod con tres dígitos solo toca los rwx. Si quedan cuatro dígitos con un 2 adelante,
el setgid sigue ahí."
PASO_SOL[6]='chmod 755 equipo; [ "$(stat -c %a equipo)" = 755 ] && echo si || echo no'
PASO_OK[6]="No: quedó 2755. En las carpetas, chmod respeta el setgid que no nombraste.
Es a propósito: así un chmod de rutina no rompe una carpeta de equipo. Pero sorprende
cuando querés sacarlo.
En un ARCHIVO es distinto: chmod 755 sí le saca el setuid (demo 6)."

PASO_TXT[7]="Ahora sí: sacale el setgid a equipo/ y dejala exactamente en 755."
PASO_AYUDA[7]="Hay que nombrar el bit para sacarlo: con letras, al grupo (g) sacale (-) la s."
PASO_AYUDA2[7]="Como chmod 755 no alcanza en una carpeta, la forma clara es la simbólica: g-s
saca solo el setgid y deja los rwx como estaban. (Con números también se puede, con
cinco dígitos: 00755.)"
PASO_SOL[7]='chmod g-s equipo'
PASO_OK[7]="equipo/ quedó en 755, sin setgid.
g-s nombró el bit: así chmod lo saca. La otra forma era chmod 00755 equipo (con
cinco dígitos).
Lo que ya estaba adentro conserva el grupo users; lo que se cree de ahora en más va a
nacer con el grupo primario de quien lo cree."
verificar_7() { check_eq "equipo/ quedó en 755 (sin setgid)" 755 "$(stat -c %a equipo 2>/dev/null)"; }

PASO_TXT[8]="Creá la carpeta publica/ como /tmp: que todos puedan crear archivos, pero que cada uno
solo pueda borrar los suyos."
PASO_AYUDA[8]="rwx para todos, más el bit que protege el borrado: el sticky (1, adelante)."
PASO_AYUDA2[8]="Si todos tienen w en una carpeta, cualquiera puede borrar cualquier cosa (borrar
es escribir en la carpeta). El sticky bit cambia esa regla: solo el dueño del archivo
(o de la carpeta, o root) lo puede borrar. rwx para todos es 777; el sticky es el 1
de adelante."
PASO_SOL[8]='mkdir publica
chmod 1777 publica'
PASO_OK[8]="publica/ quedó drwxrwxrwt (1777), como /tmp. La t en la x de otros es el sticky.
Todos crean archivos ahí, y nadie borra ni renombra los de otro.
Para una carpeta de entregas de un grupo: setgid + sticky = 3770."
verificar_8() { check_eq "publica/ tiene 1777" 1777 "$(stat -c %a publica 2>/dev/null)"; }

PASO_TXT[9]="Auditoría: guardá en con-setuid.txt la lista de los programas de /usr/bin que tienen
setuid, uno por línea (con la ruta completa)."
PASO_AYUDA[9]="find, con la opción que busca por permisos, el tipo archivo, y los errores a
/dev/null."
PASO_AYUDA2[9]="find -perm -4000 encuentra lo que tiene el bit setuid (y cualquier otro permiso
además). El - es importante: sin él sería 'exactamente 4000'. Buscá en /usr/bin, solo
archivos (-type f), y mandá el resultado a con-setuid.txt."
PASO_SOL[9]='find /usr/bin -perm -4000 -type f 2>/dev/null > con-setuid.txt'
PASO_OK[9]="Esa es la lista de programas que corren como su dueño (casi todos, como root).
En una auditoría se compara con una lista conocida: uno de más (en /home, en /tmp, un
bash con setuid) es una alarma de escalada de privilegios.
Para todo el sistema:  find / -perm -4000 -type f 2>/dev/null"
verificar_9() {
    [ -f con-setuid.txt ] || { fail "existe con-setuid.txt" "un archivo" "no existe"; return; }
    check_conjunto "con-setuid.txt tiene los setuid de /usr/bin" con-setuid.txt "$(find /usr/bin -perm -4000 -type f 2>/dev/null)"
}

PASO_TIPO[10]=respuesta
PASO_TXT[10]="Ponele setuid a script.sh (chmod u+s script.sh) y ejecutalo. ¿Corre con TU UID? (si
o no)"
PASO_RESP[10]='si|sí'
PASO_AYUDA[10]="El script imprime el UID con el que corre. Comparalo con id -u."
PASO_AYUDA2[10]="Dos razones se juntan: Linux ignora el setuid en los scripts (por seguridad), y
además el dueño del script sos vos, así que aunque no lo ignorara, 'correr como el
dueño' sería correr como vos."
PASO_SOL[10]='chmod u+s script.sh; [ "$(./script.sh | grep -o "[0-9]*$")" = "$(id -u)" ] && echo si || echo no'
PASO_OK[10]="Sí: corrió con tu UID. Linux ignora el setuid en los scripts.
Si no lo ignorara, alguien podría cambiar el entorno (variables, el PATH) y hacer que
un script setuid de root ejecute otra cosa como root.
El setuid solo funciona en programas compilados, y solo es peligroso si el dueño es
root."

cierre() {
    cat <<'EOF'
  1. ¿Por qué passwd necesita setuid? ¿Con qué identidad corre?
  2. ¿Qué hace el setgid en una carpeta? ¿Por qué un archivo traído con mv no hereda
     el grupo?
  3. ¿Qué problema resuelve el sticky bit en /tmp?
  4. ¿Por qué  chmod 755  no le saca el setgid a una carpeta? ¿Cómo se saca?
  5. ¿Por qué se auditan los programas con setuid? ¿Cómo los buscás?
EOF
}
