;; PROTOTIPO DE ESCENA
;; INICIALIZACION DE PANTALLA,PALETAS Y MEMORIA DE VIDEO

.escenaWait

ld hl,seconds
ld (hl),0

.escenaWaitL

push hl
call vsync_check			;; VSYNC END
call codplay+3		;suena!
pop hl

			;; LA ESCENA PROPIAMENTE DICHA
call whiteborder
ld a,(digidrums)
cp 1
jp nz,timerescenawait

call blackborder

.timerescenawait


			;; ACTUALIZACION TIMER
ld hl,frames
dec (hl)
jr nz,escenaWaitL		;; SI NO HAN PASADO 50 FRAMES COMIENZA OTRA VEZ
ld (hl),50
ld hl,seconds		;; PONGO A 50 LOS FRAMES Y AÑADO UN SEGUNDO AL TIMER
inc (hl)
ld a,2
cp (hl)
jr nz,escenaWaitL		;; COMIENZA OTRA VEZ
;jr escenaWaitL

ret

