;; PROTOTIPO DE ESCENA
;; INICIALIZACION DE PANTALLA,PALETAS Y MEMORIA DE VIDEO

saltitos:
ld hl,seconds
ld (hl),0



.saltitosINIT


ld iy,pixelin
ld ix,pixelin
ld b,2
ld c,7		;numero del frame

				;; LA ESCENA PROPIAMENTE DICHA

.pintaframe3dS
ld b,2

;push ix
;push iy
;push hl
;push bc

;call vsync_check
;call codplay+3		;suena!


;pop bc
;pop hl
;pop iy
;pop ix


	.pintavertex3dS

	ld a,9		;color de los puntos
	ld h,(ix)
	ld l,(ix+1)

	push bc
	call putpixel
	pop bc

	inc ix
	inc ix

	dec b
	jp nz,pintavertex3dS

push ix
push iy
push hl
push bc

call vsync_check
call codplay+3		;suena!


call vsync_check
call codplay+3		;suena!

pop bc
pop hl
pop iy
pop ix


	ld b,2

	.borravertex3dS

	ld a,0		;color de los puntos
	ld h,(iy)
	ld l,(iy+1)

	push bc
	call putpixel
	pop bc

	inc iy
	inc iy

	dec b
	jp nz,borravertex3dS


			;; ACTUALIZACION TIMER
	push hl
	push af

	ld hl,frames
	dec (hl)
	jp nz,restaframeS		;; SI NO HAN PASADO 50 FRAMES COMIENZA OTRA VEZ
	ld (hl),50
	ld hl,seconds		;; PONGO A 50 LOS FRAMES Y AÑADO UN SEGUNDO AL TIMER
	inc (hl)
	ld a,3
	cp (hl)
	jp nz,restaframeS		;; COMIENZA OTRA VEZ
	;jp saltitosL

	pop af
	pop hl


	ret

.restaframeS
pop af
pop hl

dec c
jp nz,pintaframe3dS
jp saltitosINIT
ret

