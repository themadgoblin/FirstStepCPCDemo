
;;**************** cambia paleta ****************************************
;;**************** en HL hay que poner el final de la paleta ( +&f)******
.loadpal
ld bc,&7f00+0           ;Gate array function (set pen) and pen number
ld c,&f		;quiero setear 17 colores (f)16+border!
		;asi que empezare desde el ultimo e ire restando
;; ld hl,paleta+&f	;me pongo AL FINAL de la paleta, osea a paleta+17 posiciones
.cambiapal
out (c),c		;le digo que quiero empezar por el ultimo color (el f)
push bc			;guardo bc para no joderlo ahora

ld c,(hl)		;i muevo el valor donde apunta (hl) a c
out (c),c		;y se lo envio

pop bc			;restauro bc , ahora vuelvo a tener el numero de paleta en bc
dec hl
dec c			

jr nz,cambiapal
			;apaño cutre by silenci , cuando c vale 0 tb se ejecuta xDDD
out (c),c		;le digo que quiero empezar por el ultimo color (el f)
push bc			;guardo bc para no joderlo ahora

ld c,(hl)		;i muevo el valor donde apunta (hl) a c
out (c),c		;y se lo envio
pop bc			;restauro bc

ret
