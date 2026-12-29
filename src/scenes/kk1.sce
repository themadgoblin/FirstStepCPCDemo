;; PROTOTIPO DE ESCENA
;; INICIALIZACION DE PANTALLA,PALETAS Y MEMORIA DE VIDEO

.escena1

ld hl,palgfx1+&f
call loadpal
call whiteborder

.escena1L
			;; VSYNC CHECK
ld b,&f5			
in a,(c)			
rra				
jr nc,escena1L
			;; VSYNC END

call codplay+3		;suena!

			;; LA ESCENA PROPIAMENTE DICHA




			;; ACTUALIZACION TIMER
ld hl,frames
dec (hl)
jr nz,escena1L		;; SI NO HAN PASADO 50 FRAMES COMIENZA OTRA VEZ
ld (hl),50
ld hl,seconds		;; PONGO A 50 LOS FRAMES Y AÑADO UN SEGUNDO AL TIMER
inc (hl)
;ld a,4
;cp (hl)
;jr nz,escena1L		;; COMIENZA OTRA VEZ
jr escena1L
ret



.beat2

;;******** añade 1 al beat counter ********
;ld a,(beatcount)
;inc a
;ld (beatcount),a
ld hl,palgfx1+&f
call loadpal
jr escena1L