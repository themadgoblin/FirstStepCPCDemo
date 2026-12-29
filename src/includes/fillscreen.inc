;; estas rellenan la pantalla y copian de una a otra
;; OJO EL COLOR SE LE PASA POR A, SERA COLOR COMO LA TABLA DEL PUTPIXEL
;; fillscreen 1.0 tarda un cojon en pintar
;; fillscreen 1.5 tarda ESPERO QUE MENOS
;; lo de poner los calls codplays es para que no se pare tanto el audio al pintar


fillscreen0:

call codplay+3	
	ld HL,&4000
	ld (hl),a
	ld DE,&4001
	ld BC,8167
	ldir

call codplay+3		;suena!

	ld HL,&5fe7
	ld (hl),a
	ld DE,&5fe8
	ld BC,8168
	ldir
call codplay+3
	RET




fillscreen1:
	
call codplay+3	
	ld HL,&c000
	ld (hl),a
	ld DE,&c001
	ld BC,8167
	ldir

call codplay+3		;suena!

	ld HL,&dfe7
	ld (hl),a
	ld DE,&dfe8
	ld BC,8168
	ldir
call codplay+3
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
