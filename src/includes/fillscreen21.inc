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
	ld BC,&800
	ldir

call codplay+3		;suena!

	ld HL,&4800
	ld (hl),a
	ld DE,&4801
	ld BC,&800
	ldir

call codplay+3		;suena!

	ld HL,&5000
	ld (hl),a
	ld DE,&5001
	ld BC,&800
	ldir

call codplay+3		;suena!

	ld HL,&5800
	ld (hl),a
	ld DE,&5801
	ld BC,&800
	ldir

call codplay+3		;suena!

	ld HL,&6000
	ld (hl),a
	ld DE,&6001
	ld BC,&800
	ldir



call codplay+3		;suena!

	ld HL,&6800
	ld (hl),a
	ld DE,&6801
	ld BC,&800
	ldir


call codplay+3		;suena!

	ld HL,&7000
	ld (hl),a
	ld DE,&7001
	ld BC,&800
	ldir

call codplay+3		;suena!

	ld HL,&7800
	ld (hl),a
	ld DE,&7801
	ld BC,&800
	ldir



	RET




fillscreen1:
call vsync_check	
call codplay+3	
	ld HL,&C000
	ld (hl),a
	ld DE,&C001
	ld BC,&800
	ldir

call vsync_check
call codplay+3		;suena!

	ld HL,&C800
	ld (hl),a
	ld DE,&C801
	ld BC,&800
	ldir

call vsync_check
call codplay+3		;suena!

	ld HL,&D000
	ld (hl),a
	ld DE,&D001
	ld BC,&800
	ldir

call vsync_check
call codplay+3		;suena!

	ld HL,&D800
	ld (hl),a
	ld DE,&D801
	ld BC,&800
	ldir

call vsync_check
call codplay+3		;suena!

	ld HL,&E000
	ld (hl),a
	ld DE,&E001
	ld BC,&800
	ldir


call vsync_check
call codplay+3		;suena!

	ld HL,&E800
	ld (hl),a
	ld DE,&E801
	ld BC,&800
	ldir

call vsync_check
call codplay+3		;suena!

	ld HL,&F000
	ld (hl),a
	ld DE,&F001
	ld BC,&800
	ldir

call vsync_check
call codplay+3		;suena!

	ld HL,&F800
	ld (hl),a
	ld DE,&F801
	ld BC,&800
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
