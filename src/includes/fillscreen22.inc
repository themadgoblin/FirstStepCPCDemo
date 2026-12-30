;; estas rellenan la pantalla y copian de una a otra
;; OJO EL COLOR SE LE PASA POR A, SERA COLOR COMO LA TABLA DEL PUTPIXEL
;; fillscreen 1.0 tarda un cojon en pintar
;; fillscreen 1.5 tarda ESPERO QUE MENOS
;; lo de poner los calls codplays es para que no se pare tanto el audio al pintar


fillscreen0:

call vsync_check
call codplay+3	
	ld HL,&4000
	ld (hl),a
	ld DE,&4001
	ld BC,&1000
	ldir

call vsync_check
call codplay+3		;suena!

	ld HL,&5000
	ld (hl),a
	ld DE,&5001
	ld BC,&1000
	ldir

call vsync_check
call codplay+3		;suena!

	ld HL,&6000
	ld (hl),a
	ld DE,&6001
	ld BC,&1000
	ldir

call vsync_check
call codplay+3		;suena!

	ld HL,&7000
	ld (hl),a
	ld DE,&7001
	ld BC,&1000
	ldir

	RET




fillscreen1:
push af
call vsync_check	
call codplay+3	
pop af
	ld HL,&c000
	ld (hl),a
	ld DE,&c001
	ld BC,&1000
	ldir

;call vsync_check
push af
call codplay+3		;suena!
pop af

	ld HL,&d000
	ld (hl),a
	ld DE,&d001
	ld BC,&1000
	ldir

push af
call vsync_check
call codplay+3		;suena!
pop af

	ld HL,&e000
	ld (hl),a
	ld DE,&e001
	ld BC,&1000
	ldir

push af
call codplay+3		;suena!
pop af

	ld HL,&f000
	ld (hl),a
	ld DE,&f001
	ld BC,&ffe
	ldir

	RET




copyscreen10:
	
	ld HL,&c000
;	ld (hl),0
	ld DE,&4000
	ld BC,16335
	ldir
	RET


copyscreen01:
	
;; OPCIO: copia troceada en 5 x 3267 bytes (mismo total: 16335), con
;; vsync_check y codplay+3 entre trozo y trozo: un LDIR de 16335 son
;; ~4.3 frames sin dar un solo tick y la musica se retrasaba al cambiar
;; a las escenas de vortex/tunel
	push af			;protegemos A al entrar (es el contador del bucle y
			;	la devolvemos intacta al salir - OJO: el pop af
			;	del final necesita este push, si no nos comemos
			;	la direccion de retorno)
	ld HL,&4000
;	ld (hl),0
	ld DE,&c000
	ld a,5

.cpbucle
	push af		;protegemos A para devolverla igual que al entrar
	push bc
	push de
	push hl
	call vsync_check
	call codplay+3
	pop hl
	pop de
	pop bc
	pop af

	ld BC,&0cc3		;3267 bytes por trozo (5 x 3267 = 16335)
	;; OJO: BC se recarga en CADA trozo - el ldir anterior deja BC a cero,
	;; y un ldir con BC=0 copia 64KB dandole vueltas a toda la memoria
	ldir			;copiamos el trozo
	dec a
	jp nz,cpbucle
	pop af			;A intacta, como en la version original
	RET


fillscreenS:

;ld hl,&ffff	;color de rellenado
push de			;1) guardamos DE (pila real aun valida)
ld (backup),sp		;2) backup = pila apuntando al DE guardado (si se toma
			;	antes, al restaurar nos comemos la direccion de
			;	retorno y el RET salta a lo que haya -> cold start)
ld sp,&0000		;3) puntero de borrado arriba del todo
ld d,4			;4 bloques de 2048 pushes (mismo total que antes)

.fsbloque
ld c,8			;8 x 256 pushes por bloque
.fssub
ld b,&00
.fillerloop
push hl
djnz fillerloop
dec c
jp nz,fssub

;; pausa: alimentamos al reproductor con la pila real, para que la
;; musica no se pare mientras borramos. La posicion del borrado se
;; guarda en fsspsav para CONTINUAR el barrido (si se resetea SP a 0
;; cada bloque, los 4 bloques borrian el mismo cuarto de pantalla)
ld (fsspsav),sp
ld sp,(backup)
push af
push bc
push de			;D = contador de bloques: el reproductor lo machaca
push hl			;HL = valor del borrado: el reproductor tambien lo machaca
call vsync_check
call codplay+3
pop hl
pop de
pop bc
pop af
ld sp,(fsspsav)		;seguimos el borrado donde lo dejamos

dec d
jp nz,fsbloque

ld sp,(backup)
pop de			;DE igual que al entrar
ret

.fsspsav
defw &0000
