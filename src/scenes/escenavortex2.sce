;; PROTOTIPO DE ESCENA
;; INICIALIZACION DE PANTALLA,PALETAS Y MEMORIA DE VIDEO

.escenavortex2


;call modo0
ld hl,frames
ld (hl),5


;call copyscreen01
;call whiteborder
;call videobank1

.escenavortex2L

	call vsync_check
	call codplay+3		

	call vsync_check
	call codplay+3		

	call vsync_check
	ld hl,frame12+&f
	call loadpal
	call codplay+3		
	call waitv

	call vsync_check
	call codplay+3		


	call vsync_check
	call codplay+3		

	call vsync_check
	ld hl,frame22+&f
	call loadpal
	call codplay+3		;suena!
	call waitv


	call vsync_check
	call codplay+3		

	call vsync_check
	call codplay+3		

	call vsync_check
	ld hl,frame32+&f
	call loadpal
	call codplay+3		;suena!
	call waitv


	call vsync_check
	call codplay+3		

	call vsync_check
	call codplay+3		

	call vsync_check
	ld hl,frame42+&f
	call loadpal
	call codplay+3		;suena!
	call waitv




			;; ACTUALIZACION TIMER
ld hl,frames
dec (hl)
jr nz,escenavortex2L		;; SI NO HAN PASADO 50 FRAMES COMIENZA OTRA VEZ
;ld (hl),20
;ld hl,seconds		;; PONGO A 50 LOS FRAMES Y AÑADO UN SEGUNDO AL TIMER
;inc (hl)
;ld a,1
;cp (hl)
;jr nz,escenavortex2L		;; COMIENZA OTRA VEZ
;jr escenavortex2L

ret


waitV2:
ld b,&ff
.esperaV2
djnz esperaV2
ret




.frame12
defb &4b,&4b,&4b,&4b
defb &4b,&4c,&4c,&4b
defb &4b,&4c,&4c,&4b
defb &4b,&4b,&4b,&4b

.frame22
defb &4c,&4c,&4b,&4b
defb &4c,&4c,&4b,&4b
defb &4b,&4b,&4b,&4b
defb &4b,&4b,&4b,&4b

.frame32
defb &4c,&4b,&4b,&4c
defb &4b,&4b,&4b,&4b
defb &4b,&4b,&4b,&4b
defb &4c,&4b,&4b,&4c

.frame42
defb &4b,&4b,&4b,&4b
defb &4b,&4b,&4b,&4b
defb &4b,&4b,&4c,&4c
defb &4b,&4b,&4c,&4c
