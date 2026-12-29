;; estas rellenan la pantalla y copian de una a otra
;; OJO EL COLOR SE LE PASA POR A, SERA COLOR COMO LA TABLA DEL PUTPIXEL
;; fillscreen 1.0 tarda un cojon en pintar
;; fillscreen 1.5 tarda ESPERO QUE MENOS
;; lo de poner los calls codplays es para que no se pare tanto el audio al pintar


fillscreen0:

call vsync_check
call codplay+3	
	ld HL,&4000
	ld (hl),a
	ld DE,&4001
	ld BC,&1000
	ldir

call vsync_check
call codplay+3		;suena!

	ld HL,&5000
	ld (hl),a
	ld DE,&5001
	ld BC,&1000
	ldir

call vsync_check
call codplay+3		;suena!

	ld HL,&6000
	ld (hl),a
	ld DE,&6001
	ld BC,&1000
	ldir

call vsync_check
call codplay+3		;suena!

	ld HL,&7000
	ld (hl),a
	ld DE,&7001
	ld BC,&1000
	ldir

	RET




fillscreen1:
push af
call vsync_check	
call codplay+3	
pop af
	ld HL,&c000
	ld (hl),a
	ld DE,&c001
	ld BC,&1000
	ldir

;call vsync_check
push af
call codplay+3		;suena!
pop af

	ld HL,&d000
	ld (hl),a
	ld DE,&d001
	ld BC,&1000
	ldir

push af
call vsync_check
call codplay+3		;suena!
pop af

	ld HL,&e000
	ld (hl),a
	ld DE,&e001
	ld BC,&1000
	ldir

push af
call codplay+3		;suena!
pop af

	ld HL,&f000
	ld (hl),a
	ld DE,&f001
	ld BC,&ffe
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


fillscreenS:

;ld hl,&ffff	;color de rellenado
ld c,32
ld b,&00
ld (backup),sp
ld sp,&0000

.fillerloop
push hl
djnz fillerloop
ld b,&00
dec c
jp nz,fillerloop 
ld sp,(backup)
ret
