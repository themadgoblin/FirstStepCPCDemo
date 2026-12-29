;; PROTOTIPO DE ESCENA
;; INICIALIZACION DE PANTALLA,PALETAS Y MEMORIA DE VIDEO

.escenaSync

ld hl,seconds
ld (hl),0

.escenaSyncL

call vsync_check			;; VSYNC END
call codplay+3		;suena!
call whiteborder
			;; LA ESCENA PROPIAMENTE DICHA
.debug2
ld a,(digidrums)		;la direccion de los digi
cp 0			;comparo a para ver si vale 0
jr z,timerSync

call blackborder



.timerSync
			;; ACTUALIZACION TIMER
ld hl,frames
dec (hl)
jr nz,escenaSyncL		;; SI NO HAN PASADO 50 FRAMES COMIENZA OTRA VEZ
ld (hl),50
ld hl,seconds		;; PONGO A 50 LOS FRAMES Y AÑADO UN SEGUNDO AL TIMER
inc (hl)
ld a,1
cp (hl)
jr nz,escenaSyncL		;; COMIENZA OTRA VEZ
;jr escenaSyncL

ret

