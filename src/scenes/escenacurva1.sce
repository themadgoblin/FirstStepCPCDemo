;; PROTOTIPO DE ESCENA
;; INICIALIZACION DE PANTALLA,PALETAS Y MEMORIA DE VIDEO

escenacurva1:
ld hl,seconds
ld (hl),0
ld hl,frames
ld (hl),50




.escenacurva1INIT
;ld hl,palLogo+&f
;call loadpal
;ld iy,curva1

ld ix,curva1
ld b,2
ld c,89		;numero del frame

				;; LA ESCENA PROPIAMENTE DICHA
.escenacurva1L


dec c			;decrementa el numero de frame
jp z,escenacurva1INIT	;si ya ha esho todos los frames vuelve a pintaframe


.pintaframe
ld b,2
	.pintavertex

	ld a,1		;color de los puntos
	ld h,(ix)
	ld l,(ix+1)
	
	push ix
	push hl
	push bc
	ld ix,sprite
	call putspriteA
	pop bc
	pop hl
	pop ix

	inc ix
	inc ix

	dec b			;decrementa la cantidad de puntos 
	jp nz,pintavertex	;si no se han acabado vuelve al principio


	push bc
	push ix	
	call vsync_check
	call codplay+3		;suena!
	pop ix
	pop bc

			;; ACTUALIZACION TIMER
ld hl,frames
dec (hl)
jp nz,escenacurva1L
ld (hl),50
ld hl,seconds		;; PONGO A 50 LOS FRAMES Y AÑADO UN SEGUNDO AL TIMER
inc (hl)
ld a,4
cp (hl)
jp nz,escenacurva1L		;; COMIENZA OTRA VEZ
;jp escenacurva1L

ret

