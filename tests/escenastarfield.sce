;; PROTOTIPO DE ESCENA
;; INICIALIZACION DE PANTALLA,PALETAS Y MEMORIA DE VIDEO


escenastarfield:
			;; VSYNC CHECK
;call vsync_check
			;; VSYNC END

call codplay+3		;suena!


.ESTRELLAS equ 40

	ld a,&1			;el color
	ld e,ESTRELLAS		;en e ponemos la cantidad de estrellas que hay
	ld ix,stars		;le paso el comienzo del array
	call putdots



	call vsync_check

	ld a,&0
	ld e,ESTRELLAS		;en e ponemos por el numero de estrella actual
	ld ix,stars		;le paso el comienzo del array
	call putdots
	call movestars



			;; ACTUALIZACION TIMER
ld hl,frames
dec (hl)
jr nz,escenastarfield		;; SI NO HAN PASADO 50 FRAMES COMIENZA OTRA VEZ
ld (hl),50
ld hl,seconds		;; PONGO A 50 LOS FRAMES Y AÑADO UN SEGUNDO AL TIMER
inc (hl)
jr escenastarfield		;; COMIENZA OTRA VEZ
ret

