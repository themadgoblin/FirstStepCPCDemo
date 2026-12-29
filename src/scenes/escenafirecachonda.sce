;; PROTOTIPO DE ESCENA
;; INICIALIZACION DE PANTALLA,PALETAS Y MEMORIA DE VIDEO

punts equ 20
linies equ 8
buffer equ &3000

.carandoms
ld iy,randoms
ld b,250

.inici 		;Aquesta es la rutina global del foc

push hl		;hem guardo la L no fos cas que...
push af		;i la A tambe la guardo.
push bc		;vale, el BC tambe! XDD
;push de
push ix
push iy
call vsync_check
call codplay+3
pop iy
pop ix
;pop de
pop bc
pop af
pop hl


ld l,10			;iteracions de la rutina "inici"
ld h,punts			;nombre de punts del random de la primera linia
ld ix,buffer		;posició origen del buffer del foc

.random		;Rutina de random de la primera linia
ld a,(iy)
inc a
ld (ix),a		;movem el color al buffer
inc ix
inc iy
dec b
jr z,carandoms
dec h
jr nz,random

ld h,punts			;nombre de punts de les iteracions
ld e,linies			;nombre de linies del foc
ld ix,buffer+&7f		;reset de ix a l'inici del buffer


.foc1		;Rutina per pintar les linies del foc
ld a,(ix)		;carreguem els valors de la primera linia
cp 0
jr z,salt
dec a			;fem les sumes corresponents
.salt
ld (ix+punts),a		;pintem al buffer
dec ix
dec h
jr nz,foc1

push hl		;hem guardo la L no fos cas que...
push af		;i la A tambe la guardo.
push bc		;vale, el BC tambe! XDD
;push de
push ix
push iy
call vsync_check
call codplay+3
pop iy
pop ix
;pop de
pop bc
pop af
pop hl


.foc2		;rutina de repetició de linia del foc
ld h,punts		;resetejem el nombre de punts de la linia de foc
dec e		;decrementem el nombre de linia
jr nz,foc1
dec l		;decrementem el nombre de iteració del foc

push hl		;hem guardo la L no fos cas que...
push af		;i la A tambe la guardo.
push bc		;vale, el BC tambe! XDD
push de

;============Aqui es pinta el foc!!=================================================



push hl		;hem guardo la L no fos cas que...
push af		;i la A tambe la guardo.
push bc		;vale, el BC tambe! XDD
;push de
push ix
push iy
call vsync_check
call codplay+3
pop iy
pop ix
;pop de
pop bc
pop af
pop hl

ld l,100		;posició de Y

ld b,2
.pintadoble	;rutina que pinta linies de foc
ld ix,buffer	;torno al rpincipi del buffer per llegir-lo
ld a,(ix)		;aqui hi ha el color del buffer
ld e,linies			;nombre de linies
.pintalinia
ld d,punts	;carrego el nombre de punts a pintar
ld h,20			;posició de X
.pintapunt	;Aquesta rutina hauria de pintar una linia 2 vegades.
push af
push hl
push de
push ix
push bc
call putpixel
pop bc
pop ix
pop de
pop hl
pop af
inc h			;incremento X
push af
push hl
push de
push ix
push bc
call putpixel
pop bc
pop ix
pop de
pop hl
pop af
inc h
inc h
inc ix			;incremento el offset del buffer
ld a,(ix)		;carrego el color següent
dec d
jr nz,pintapunt
dec l
dec l
dec l
dec e
jr nz,pintalinia
ld l,101

push hl		;hem guardo la L no fos cas que...
push af		;i la A tambe la guardo.
push bc		;vale, el BC tambe! XDD
;push de
push ix
push iy
call vsync_check
call codplay+3
pop iy
pop ix
;pop de
pop bc
pop af
pop hl

dec b
jr nz,pintadoble


push hl		;hem guardo la L no fos cas que...
push af		;i la A tambe la guardo.
push bc		;vale, el BC tambe! XDD
;push de
push ix
push iy
call vsync_check
call codplay+3
pop iy
pop ix
;pop de
pop bc
pop af
pop hl


pop de
pop bc
pop af
pop hl
jp nz,inici


ret

