# Lección del Aula · comodines del shell (desbloquea el átomo "comodines")
LECCION_ID=comodines
LECCION_TITULO="Comodines del shell: * ? [ ]"
LECCION_ATOMO=comodines
LECCION_MINUTOS=25
LECCION_COMANDOS="echo ls mv cp mkdir touch"

teoria() {
    cat <<'EOF'
Cuando escribís  ls *.txt  el que entiende el asterisco NO es ls: es bash. Antes de
ejecutar nada, bash busca los archivos que coinciden con el patrón y reemplaza el
patrón por esa lista. ls recibe  a.txt b.txt c.txt  y nunca ve el *. Eso se llama
"expansión de nombres" (pathname expansion o globbing).

  *        cualquier cantidad de caracteres, también ninguno     img*  → img1.jpg img10.jpg
  ?        exactamente UN carácter                                img?.jpg → img1.jpg (no img10.jpg)
  [abc]    UN carácter de ese conjunto                            [ab].txt → a.txt b.txt
  [a-c]    UN carácter de ese rango                               app-0[1-3].log
  [!0-9]   UN carácter que NO esté en el conjunto ([^0-9] también)

Cuatro reglas que te van a salvar:
  1. Un [ ] es UN solo carácter. "del 10 al 12" es  1[0-2] , no [10-12].
  2. * y ? no coinciden con un punto al principio: los archivos ocultos quedan afuera.
     Para verlos tenés que escribir el punto:  .*.jpg
  3. Si nada coincide, bash deja el patrón tal cual y el comando recibe el texto "*.gif".
  4. Las comillas apagan la expansión:  echo '*'  imprime un asterisco.

Las llaves NO son comodines:  touch dia{1..3}.txt  genera tres nombres aunque no
existan. Los comodines solo encuentran lo que ya existe.

El truco para practicar sin miedo:  echo PATRÓN  te muestra en qué se convierte el
patrón ANTES de que lo uses con mv o rm.

Dónde leerlo:  man bash  →  /Pathname Expansion   y   /Pattern Matching
               man 7 glob (si está instalada)
EOF
}

preparar() {
    mkdir -p fotos logs docs
    touch fotos/img1.jpg fotos/img2.jpg fotos/img10.jpg fotos/img3.png fotos/img11.png \
          fotos/Retrato.PNG fotos/.oculta.jpg fotos/notas.txt
    local m
    for m in 01 02 03 04 05 06 07 08 09 10 11 12; do echo "log del mes $m" > "logs/app-$m.log"; done
    echo "log del sistema" > logs/sistema.log
    for m in a b Z 1 2; do echo "doc $m" > "docs/$m.txt"; done
    echo "# notas" > docs/notas.md
}

DEMO_TIT[1]="bash expande el patrón antes que el comando"
DEMO_CMD[1]='echo fotos/*
echo "fotos/*"
ls fotos/*.jpg'
DEMO_TXT[1]="El primer echo recibió la lista de nombres (sin .oculta.jpg: el * no ve ocultos).
Con comillas, bash no expande y echo imprime el texto literal. ls hace lo mismo:
recibe los tres nombres ya expandidos."

DEMO_TIT[2]="? es un solo carácter, * es cualquier cantidad"
DEMO_CMD[2]='echo fotos/img?.*
echo fotos/img*'
DEMO_TXT[2]="img?.* no incluye img10.jpg ni img11.png: después de 'img' hay DOS caracteres
antes del punto. img* sí los incluye."

DEMO_TIT[3]="los corchetes son UN carácter (la trampa del 10-12)"
DEMO_CMD[3]='echo logs/app-1[0-2].log
echo logs/app-[10-12].log'
DEMO_TXT[3]="[10-12] no es 'del 10 al 12': es UN carácter del conjunto {1, 0-1, 2}. Como ningún
archivo tiene un solo carácter ahí, no hubo coincidencias y bash dejó el patrón literal."

DEMO_TIT[4]="ocultos y el punto explícito"
DEMO_CMD[4]='echo fotos/*.jpg
echo fotos/.*.jpg
echo fotos/*.jpg fotos/.*.jpg'
DEMO_TXT[4]="Para incluir ocultos hay que escribir el punto inicial. Podés combinar varios
patrones en el mismo comando."

PASO_TIPO[1]=uso
PASO_TXT[1]="Mostrá en pantalla, con echo, en qué convierte bash el patrón fotos/*"
PASO_USO[1]='echo .*\*'
PASO_AYUDA[1]="echo imprime sus argumentos. Si le pasás un patrón sin comillas, lo que imprime
es la lista que armó bash. Es la forma más segura de probar un patrón."
PASO_SOL[1]='echo fotos/*'
PASO_OK[1]="Fijate que no aparece fotos/.oculta.jpg: el * no ve archivos ocultos."

PASO_TIPO[2]=respuesta
PASO_TXT[2]="¿Cuántos archivos .jpg (sin contar ocultos) hay en fotos/?"
PASO_RESP[2]='3'
PASO_AYUDA[2]="Un patrón que termine en .jpg, dentro de fotos/. Podés listarlos con ls y
contarlos a mano, o pasarle la lista a wc -l con un pipe (|)."
PASO_SOL[2]='ls fotos/*.jpg | wc -l'
PASO_OK[2]="img1.jpg, img2.jpg e img10.jpg. Ojo: .oculta.jpg también es un .jpg, pero el * no lo ve."

PASO_TIPO[3]=respuesta
PASO_TXT[3]="¿Cuántos archivos de fotos/ coinciden con el patrón img?.*  ?"
PASO_RESP[3]='3'
PASO_AYUDA[3]="? vale exactamente un carácter. Probá el patrón con echo o con ls -d y contá."
PASO_SOL[3]='ls -d fotos/img?.* | wc -l'
PASO_OK[3]="img1.jpg, img2.jpg e img3.png. img10.jpg e img11.png quedan afuera: tienen dos caracteres entre 'img' y el punto."

PASO_TXT[4]="Creá la carpeta fotos/png y mové ahí TODOS los PNG de fotos/, estén en minúsculas o
en mayúsculas (.png o .PNG). El resto de los archivos no se mueve."
PASO_AYUDA[4]="Los comodines distinguen mayúsculas: *.png no encuentra Retrato.PNG. Con corchetes
podés aceptar las dos formas de cada letra: [pP] es 'p o P'. mkdir crea la carpeta y
mv ARCHIVOS… CARPETA/ mueve varios archivos de una vez."
PASO_SOL[4]='mkdir fotos/png
mv fotos/*.[pP][nN][gG] fotos/png/'
PASO_OK[4]="Con [pP][nN][gG] cubriste png, PNG y cualquier mezcla. Otra opción válida: dos patrones, *.png *.PNG."
verificar_4() {
    check_existe "existe la carpeta fotos/png" fotos/png d
    check_conjunto_txt "fotos/png tiene los PNG" "$(ls -A fotos/png 2>/dev/null)" $'img3.png\nimg11.png\nRetrato.PNG'
    check_eq "no quedan PNG sueltos en fotos/" 0 "$(find fotos -maxdepth 1 -type f -iname '*.png' | wc -l)"
    check_eq "los otros archivos siguen en fotos/" 5 "$(find fotos -maxdepth 1 -type f | wc -l)"
}

PASO_TIPO[5]=respuesta
PASO_TXT[5]="Ahora contá TODOS los .jpg de fotos/, ocultos incluidos. ¿Cuántos son?"
PASO_RESP[5]='4'
PASO_AYUDA[5]="Para que un patrón encuentre ocultos, el punto inicial tiene que estar escrito en el
patrón: .*.jpg . Podés poner dos patrones en el mismo comando."
PASO_SOL[5]='ls -d fotos/*.jpg fotos/.*.jpg | wc -l'
PASO_OK[5]="Los 3 visibles más .oculta.jpg. Ese punto inicial es la trampa número uno de los respaldos con *."

PASO_TXT[6]="Creá logs/q4 y mové ahí los logs del cuarto trimestre: app-10.log, app-11.log y
app-12.log, con UN solo patrón (sin escribir los tres nombres)."
PASO_AYUDA[6]="Los tres empiezan con 'app-1' y después tienen un carácter entre 0 y 2. Un [ ] es un
solo carácter, así que el rango va solo sobre la última cifra. Probalo antes con echo."
PASO_SOL[6]='mkdir logs/q4
mv logs/app-1[0-2].log logs/q4/'
PASO_OK[6]="app-1[0-2].log: el 1 es fijo y el corchete cubre la segunda cifra."
verificar_6() {
    check_existe "existe la carpeta logs/q4" logs/q4 d
    check_conjunto_txt "logs/q4 tiene los meses 10, 11 y 12" "$(ls -A logs/q4 2>/dev/null)" $'app-10.log\napp-11.log\napp-12.log'
    check_eq "en logs/ quedan los meses 01 a 09" 9 "$(find logs -maxdepth 1 -name 'app-0*.log' | wc -l)"
    check_existe "logs/sistema.log sigue en su lugar" logs/sistema.log f
}

PASO_TXT[7]="Creá logs/q1 y mové ahí los logs de enero, febrero y marzo (app-01.log a app-03.log),
otra vez con un solo patrón."
PASO_AYUDA[7]="Ahora la cifra fija es el 0 y la que cambia va del 1 al 3."
PASO_SOL[7]='mkdir logs/q1
mv logs/app-0[1-3].log logs/q1/'
PASO_OK[7]="Mismo truco, otro rango. Si hubieras puesto app-0*.log te llevabas todo el año hasta septiembre."
verificar_7() {
    check_existe "existe la carpeta logs/q1" logs/q1 d
    check_conjunto_txt "logs/q1 tiene los meses 01, 02 y 03" "$(ls -A logs/q1 2>/dev/null)" $'app-01.log\napp-02.log\napp-03.log'
    check_eq "en logs/ quedan los meses 04 a 09" 6 "$(find logs -maxdepth 1 -name 'app-0*.log' | wc -l)"
}

PASO_TXT[8]="Creá docs/backup y COPIÁ ahí (sin moverlos) todos los .txt de docs/ cuyo nombre NO
empiece con un número."
PASO_AYUDA[8]="[!0-9] es 'un carácter que no sea un dígito'. Ponelo al principio del patrón y seguí
con *.txt. Para copiar en vez de mover: cp."
PASO_SOL[8]='mkdir docs/backup
cp docs/[!0-9]*.txt docs/backup/'
PASO_OK[8]="[!0-9] y [^0-9] son lo mismo en bash. Fijate que notas.md no entró: no termina en .txt."
verificar_8() {
    check_existe "existe la carpeta docs/backup" docs/backup d
    check_conjunto_txt "docs/backup tiene los .txt que no empiezan con número" "$(ls -A docs/backup 2>/dev/null)" $'a.txt\nb.txt\nZ.txt'
    check_eq "los originales siguen en docs/ (era copiar)" 5 "$(find docs -maxdepth 1 -name '*.txt' | wc -l)"
}

PASO_TIPO[9]=uso
PASO_RC_LIBRE[9]=1
PASO_TXT[9]="Probá qué pasa cuando un patrón no coincide con nada: listá con ls los .gif de fotos/
(no hay ninguno). Leé bien el mensaje de error."
PASO_USO[9]='ls .*\*\.gif'
PASO_AYUDA[9]="Es un comando normal de ls con un patrón *.gif. Va a fallar: el objetivo es leer el error."
PASO_SOL[9]='ls fotos/*.gif'
PASO_OK[9]="ls se quejó de 'fotos/*.gif', con el asterisco: como no hubo coincidencias, bash le pasó el patrón
literal. Con un mv o un rm eso puede dar resultados raros. (Para explorar: shopt -s nullglob)."

PASO_TXT[10]="Creá en docs/ los archivos vacíos dia1.txt, dia2.txt, dia3.txt, dia4.txt y dia5.txt
con un solo comando corto (sin escribir los cinco nombres)."
PASO_AYUDA[10]="Un comodín no sirve: solo encuentra archivos que YA existen. Lo que genera nombres
nuevos son las llaves: {1..5} se convierte en 1 2 3 4 5. touch crea archivos vacíos."
PASO_SOL[10]='touch docs/dia{1..5}.txt'
PASO_OK[10]="Las llaves generan texto aunque no exista nada; los comodines filtran lo que existe. Probá: echo dia{1..5}.txt"
verificar_10() {
    local k
    for k in 1 2 3 4 5; do check_existe "existe docs/dia$k.txt" "docs/dia$k.txt" f; done
}

cierre() {
    cat <<'EOF'
  1. ¿Quién expande el *: bash o ls? ¿Cómo lo podés comprobar?
  2. ¿Por qué [10-12] no sirve para los meses 10 a 12? ¿Cuál es el patrón correcto?
  3. Vas a hacer un respaldo con  cp -r carpeta/* destino/ . ¿Qué archivos se pierden y por qué?
  4. ¿Qué diferencia hay entre  touch dia{1..3}.txt  y  touch dia[1-3].txt  si los archivos no existen?
EOF
}
