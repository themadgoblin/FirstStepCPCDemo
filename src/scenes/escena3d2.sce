;; PROTOTIPO DE ESCENA
;; INICIALIZACION DE PANTALLA,PALETAS Y MEMORIA DE VIDEO

escena3d2:
ld hl,seconds
ld (hl),0



.escena3d2INIT


ld iy,objeto3d2
ld ix,objeto3d2
ld b,61
ld c,9		;numero del frame

				;; LA ESCENA PROPIAMENTE DICHA

.pintaframe3d2
ld b,61

push ix
push iy
push hl
push bc

call vsync_check
call codplay+3		;suena!

pop bc
pop hl
pop iy
pop ix


	.pintavertex3d2

	ld a,3		;color de los puntos
	ld h,(ix)
	ld l,(ix+1)

	push bc
	call putpixel
	pop bc

	inc ix
	inc ix

	dec b
	jr nz,pintavertex3d2

push ix
push iy
push hl
push bc

call vsync_check
call codplay+3		;suena!

pop bc
pop hl
pop iy
pop ix


	ld b,61

	.borravertex3d2

	ld a,0		;color de los puntos
	ld h,(iy)
	ld l,(iy+1)

	push bc
	call putpixel
	pop bc

	inc iy
	inc iy

	dec b
	jr nz,borravertex3d2


			;; ACTUALIZACION TIMER
	push hl
	push af

	ld hl,frames
	dec (hl)
	jr nz,restaframe3d2		;; SI NO HAN PASADO 50 FRAMES COMIENZA OTRA VEZ
	ld (hl),50
	ld hl,seconds		;; PONGO A 50 LOS FRAMES Y AÑADO UN SEGUNDO AL TIMER
	inc (hl)
	ld a,4
	cp (hl)
	jr nz,restaframe3d2		;; COMIENZA OTRA VEZ
	;jr escena3d2L

	pop af
	pop hl


	ret

.restaframe3d2
pop af
pop hl

dec c
jr nz,pintaframe3d2
jr escena3d2INIT
ret

