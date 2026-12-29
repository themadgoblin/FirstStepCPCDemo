;; PROTOTIPO DE ESCENA
;; INICIALIZACION DE PANTALLA,PALETAS Y MEMORIA DE VIDEO

.escenavortex


;call modo0
ld hl,frames
ld (hl),10


;call copyscreen01
;call whiteborder
;call videobank1

.escenavortexL

	call vsync_check
	call codplay+3		

	call vsync_check
	call codplay+3		

	call vsync_check
	ld hl,frame4+&f
	call loadpal
	call codplay+3		
	call waitv

	call vsync_check
	call codplay+3		


	call vsync_check
	call codplay+3		

	call vsync_check
	ld hl,frame3+&f
	call loadpal
	call codplay+3		;suena!
	call waitv


	call vsync_check
	call codplay+3		

	call vsync_check
	call codplay+3		

	call vsync_check
	ld hl,frame2+&f
	call loadpal
	call codplay+3		;suena!
	call waitv


	call vsync_check
	call codplay+3		

	call vsync_check
	call codplay+3		

	call vsync_check
	ld hl,frame1+&f
	call loadpal
	call codplay+3		;suena!
	call waitv




			;; ACTUALIZACION TIMER
ld hl,frames
dec (hl)
jr nz,escenavortexL		;; SI NO HAN PASADO 50 FRAMES COMIENZA OTRA VEZ
;ld (hl),20
;ld hl,seconds		;; PONGO A 50 LOS FRAMES Y AÑADO UN SEGUNDO AL TIMER
;inc (hl)
;ld a,2
;cp (hl)
;jr nz,escenavortexL		;; COMIENZA OTRA VEZ
;jr escenavortexL

ret


waitV:
ld b,&ff
.esperaV
djnz esperaV
ret




.frame1
defb &4b,&4b,&4b,&4b
defb &4b,&54,&54,&4b
defb &4b,&54,&54,&4b
defb &4b,&4b,&4b,&4b

.frame2
defb &54,&54,&4b,&4b
defb &54,&54,&4b,&4b
defb &4b,&4b,&4b,&4b
defb &4b,&4b,&4b,&4b

.frame3
defb &54,&4b,&4b,&54
defb &4b,&4b,&4b,&4b
defb &4b,&4b,&4b,&4b
defb &54,&4b,&4b,&54

.frame4
defb &4b,&4b,&4b,&4b
defb &4b,&4b,&4b,&4b
defb &4b,&4b,&54,&54
defb &4b,&4b,&54,&54
