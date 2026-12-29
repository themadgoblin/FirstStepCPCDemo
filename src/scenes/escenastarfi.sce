;; PROTOTIPO DE ESCENA
;; INICIALIZACION DE PANTALLA,PALETAS Y MEMORIA DE VIDEO



.escenaStarfi

ld hl,seconds
ld (hl),0


.escenaStarfiL
			;; VSYNC CHECK
ld b,&f5			
in a,(c)			
rra				
jr nc,escenaStarfiL
			;; VSYNC END

call codplay+3		;suena!

			;; LA ESCENA PROPIAMENTE DICHA


	ld a,&3			;el color
	ld e,ESTRELLAS		;en e ponemos la cantidad de estrellas que hay
	ld ix,stars		;le paso el comienzo del array
	call putdots



	call codplay+3		;suena!
;	call vsync_check

	ld a,&0
	ld e,ESTRELLAS		;en e ponemos por el numero de estrella actual
	ld ix,stars		;le paso el comienzo del array
	call putdots
	call movestars






			;; ACTUALIZACION TIMER
ld hl,frames
dec (hl)
jr nz,escenaStarfiL		;; SI NO HAN PASADO 50 FRAMES COMIENZA OTRA VEZ
ld (hl),50
ld hl,seconds		;; PONGO A 50 LOS FRAMES Y AÑADO UN SEGUNDO AL TIMER
inc (hl)
ld a,5
cp (hl)
jr nz,escenaStarfiL		;; COMIENZA OTRA VEZ
;jr escenaStarfiL

ret

