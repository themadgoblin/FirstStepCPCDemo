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
	ld BC,&1000
	ldir

call codplay+3		;suena!

	ld HL,&5000
	ld (hl),a
	ld DE,&5001
	ld BC,&1000
	ldir

call codplay+3		;suena!

	ld HL,&6000
	ld (hl),a
	ld DE,&6001
	ld BC,&1000
	ldir

call codplay+3		;suena!

	ld HL,&7000
	ld (hl),a
	ld DE,&7001
	ld BC,&1000
	ldir

	RET




fillscreen1:

ld hl,&ffff		;esto llena con el color 1 de la paleta 2 bytes
ld b,&00
ld (backup),sp		;guarda la pila en backup
ld sp,&0000		;la pila apunta al final de la memoria de video

;ld a,4			;los cachos en que se parte
;.cachos
;	call vsync_check
;	call codplay+3
	ld c,8			;la cantidad de repeticiones de pushing

	.pushing1
	ld hl,&ffff		;esto llena con el color 1 de la paleta 2 bytes
	push hl
	djnz pushing1
	ld b,&00
	dec c
	jr nz,pushing1

;	call vsync_check
;	call codplay+3
	ld c,8			;la cantidad de repeticiones de pushing

	.pushing2
	ld hl,&ffff		;esto llena con el color 1 de la paleta 2 bytes
	push hl
	djnz pushing2
	ld b,&00
	dec c
	jr nz,pushing2

	call vsync_check
	call codplay+3
	ld c,8			;la cantidad de repeticiones de pushing

	.pushing3
	ld hl,&ffff		;esto llena con el color 1 de la paleta 2 bytes
	push hl
	djnz pushing3
	ld b,&00
	dec c
	jr nz,pushing3

;	call vsync_check
;	call codplay+3
	ld c,8			;la cantidad de repeticiones de pushing

	.pushing4
	ld hl,&ffff		;esto llena con el color 1 de la paleta 2 bytes
	push hl
	djnz pushing4
	ld b,&00
	dec c
	jr nz,pushing4





.fi
ld sp,(backup)		;recupera la pila
ret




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



.backup
defw &0