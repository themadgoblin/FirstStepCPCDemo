.whiteborder
;; ************ GUARRADA PARA CAMBIAR EL BORDE A BLANCO!!! ********************
ld bc,&7f00+0           ;Gate array function (set pen) and pen number
ld c,&10			;quiero setear 17 colores (f)16+border!
out (c),c		;le digo que quiero empezar por el ultimo color (el f)
push bc			;guardo bc para no joderlo ahora
ld bc,&7f00+&4b         ;Le digo que color quiero &54 en c
out (c),c		;y se lo envio
pop bc
ret

.blackborder
;; ************ GUARRADA PARA CAMBIAR EL BORDE A NEGRO!!! ********************
ld bc,&7f00+0           ;Gate array function (set pen) and pen number
ld c,&10			;quiero setear 17 colores (f)16+border!
out (c),c		;le digo que quiero empezar por el ultimo color (el f)
push bc			;guardo bc para no joderlo ahora
ld bc,&7f00+&54         ;Le digo que color quiero &54 en c
out (c),c		;y se lo envio
pop bc
ret
