;; PROTOTIPO DE ESCENA
;; INICIALIZACION DE PANTALLA,PALETAS Y MEMORIA DE VIDEO

call modo0
ld hl,palgfx1+&f
call loadpal
call whiteborder
call videobank0


.escena0
			;; VSYNC CHECK
ld b,&f5			
in a,(c)			
rra				
jr nc,escena0
			;; VSYNC END

call codplay+3		;suena!

			;; LA ESCENA PROPIAMENTE DICHA

ld hl,vportc		;que canal quiero usar para los beats?
ld a,&F			;paso a A=F, F es el pico de volumen
			;ojo con las putas canciones cabronas que alteran
			;el puto sonido
cp (hl)			;comparo el volumen del canal a (hl) con A
jr z,beat1		;en teoria el cmp si son distintos devuelve 1

call black


			;; ACTUALIZACION TIMER
ld hl,frames
dec (hl)
jr nz,escena0		;; SI NO HAN PASADO 50 FRAMES COMIENZA OTRA VEZ
ld (hl),50
ld hl,seconds		;; PONGO A 50 LOS FRAMES Y AÑADO UN SEGUNDO AL TIMER
inc (hl)
jr escena0		;; COMIENZA OTRA VEZ
ret



.beat1

;;******** añade 1 al beat counter ********
;ld a,(beatcount)
;inc a
;ld (beatcount),a
ld hl,palgfx1+&f
call loadpal
jr escena0