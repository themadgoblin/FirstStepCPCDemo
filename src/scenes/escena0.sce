;; PROTOTIPO DE ESCENA
;; INICIALIZACION DE PANTALLA,PALETAS Y MEMORIA DE VIDEO

.escena0


;call modo0

ld hl,palLogo+&f
call loadpal
call whiteborder
call videobank1

.escena0L
			;; VSYNC CHECK
ld b,&f5			
in a,(c)			
rra				
jr nc,escena0L
			;; VSYNC END

call codplay+3		;suena!

			;; LA ESCENA PROPIAMENTE DICHA




			;; ACTUALIZACION TIMER
ld hl,frames
dec (hl)
jr nz,escena0L		;; SI NO HAN PASADO 50 FRAMES COMIENZA OTRA VEZ
ld (hl),50
ld hl,seconds		;; PONGO A 50 LOS FRAMES Y AÑADO UN SEGUNDO AL TIMER
inc (hl)
ld a,4
cp (hl)
jr nz,escena0L		;; COMIENZA OTRA VEZ
;jr escena0L

ret

