;;************* PASO A BLANCO LA PALETA  ******************

.black


ld bc,&7f00+0           ;Gate array function (set pen) and pen number
ld c,&10			;quiero setear 17 colores (f)16+border!
.fade_out
out (c),c		;le digo que quiero empezar por el ultimo color (el f)
push bc			;guardo bc para no joderlo ahora
ld bc,&7f00+&4b         ;Le digo que color quiero &54 en c
out (c),c		;y se lo envio
pop bc			;restauro bc
dec c			
jr nz,fade_out		
			;apaño cutre by silenci , cuando c vale 0 tb se ejecuta xDDD
out (c),c		;le digo que quiero empezar por el ultimo color (el f)
push bc			;guardo bc para no joderlo ahora
ld bc,&7f00+&4b         ;Le digo que color quiero &54 en c
out (c),c		;y se lo envio
pop bc			;restauro bc
ret
