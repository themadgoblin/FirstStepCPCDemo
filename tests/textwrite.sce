;; PROTOTIPO DE ESCENA
;; INICIALIZACION DE PANTALLA,PALETAS Y MEMORIA DE VIDEO


.writetext
			;; VSYNC CHECK
ld b,&f5			
in a,(c)			
rra				
jr nc,writetext
			;; VSYNC END

call codplay+3		;suena!








			;; ACTUALIZACION TIMER
ld hl,frames
dec (hl)
jr nz,writetext		;; SI NO HAN PASADO 50 FRAMES COMIENZA OTRA VEZ
ld (hl),50
ld hl,seconds		;; PONGO A 50 LOS FRAMES Y AÑADO UN SEGUNDO AL TIMER
inc (hl)
jr writetext		;; COMIENZA OTRA VEZ
ret

