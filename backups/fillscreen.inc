;; estas rellenan la pantalla y copian de una a otra
;; OJO EL COLOR SE LE PASA POR A, SERA COLOR COMO LA TABLA DEL PUTPIXEL
;; fillscreen 1.0 tarda un cojon en pintar


fillscreen0:
	
	ld HL,&4000
	ld (hl),a
	ld DE,&4001
	ld BC,16335
	ldir
	RET

fillscreen1:
	
	ld HL,&c000
	ld (hl),a
	ld DE,&c001
	ld BC,16335
	ldir
	RET



copyscreen10:
	
	ld HL,&c000
;	ld (hl),0
	ld DE,&4000
	ld BC,16335
	ldir
	RET


copyscreen01:
	
	ld HL,&4000
;	ld (hl),0
	ld DE,&c000
	ld BC,16335
	ldir
	RET
