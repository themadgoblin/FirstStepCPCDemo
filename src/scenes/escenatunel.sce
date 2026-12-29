;; PROTOTIPO DE ESCENA
;; INICIALIZACION DE PANTALLA,PALETAS Y MEMORIA DE VIDEO

.escenatunel


;call modo0
ld hl,frames
ld (hl),28


;call copyscreen01
;call whiteborder
;call videobank1

.escenatunelL

	call vsync_check
	call codplay+3
	ld hl,tunel1+&f
	call loadpal

	call vsync_check
	call codplay+3
	ld hl,tunel2+&f
	call loadpal

	call vsync_check
	call codplay+3
	ld hl,tunel3+&f
	call loadpal

			;; ACTUALIZACION TIMER
ld hl,frames
dec (hl)
jr nz,escenatunelL		;; SI NO HAN PASADO 50 FRAMES COMIENZA OTRA VEZ
;ld (hl),20
;ld hl,seconds		;; PONGO A 50 LOS FRAMES Y AÑADO UN SEGUNDO AL TIMER
;inc (hl)
;ld a,2
;cp (hl)
;jr nz,escenatunelL		;; COMIENZA OTRA VEZ
;jr escenatunelL

ret




