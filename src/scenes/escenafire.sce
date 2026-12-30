;; PROTOTIPO DE ESCENA
;; INICIALIZACION DE PANTALLA,PALETAS Y MEMORIA DE VIDEO

punts equ 20
linies equ 8
buffer equ &3500

.carandoms
ld iy,randoms
ld b,250
ld l,3			;iteracions de la rutina "inici"

.inici 		;Aquesta es la rutina global del foc




ld h,punts			;nombre de punts del random de la primera linia
ld ix,buffer		;posició origen del buffer del foc


.random		;Rutina de random de la primera linia
ld a,(iy)
inc a
ld (ix),a		;movem el color al buffer
inc ix
inc iy
dec b
jp z,carandoms
dec h
jp nz,random

push hl		;hem guardo la L no fos cas que...
push af		;i la A tambe la guardo.
push bc		;vale, el BC tambe! XDD
push de
push ix
push iy
call vsync_check
call codplay+3
pop iy
pop ix
pop de
pop bc
pop af
pop hl

ld h,punts			;nombre de punts de les iteracions
ld e,linies			;nombre de linies del foc
ld ix,buffer+&7f		;reset de ix a l'inici del buffer



.foc1		;Rutina per pintar les linies del foc
ld a,(ix)		;carreguem els valors de la primera linia
cp 0
jp z,salt
dec a			;fem les sumes corresponents
.salt
ld (ix+punts),a		;pintem al buffer
dec ix
dec h
jp nz,foc1



.foc2		;rutina de repetició de linia del foc
ld h,punts		;resetejem el nombre de punts de la linia de foc
dec e		;decrementem el nombre de linia
jp nz,foc1
dec l		;decrementem el nombre de iteració del foc

push hl		;hem guardo la L no fos cas que...
push af		;i la A tambe la guardo.
push bc		;vale, el BC tambe! XDD
push de
push ix
push iy

call codplay+3
pop iy
pop ix
pop de
pop bc
pop af
pop hl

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

push iy		;deso la IY del caller (punter de randoms)
ld iy,150	;passada 0: Y base = 150
call fdraw	;blitter de foc: dibuixa 8 linies
push hl
push af
push bc
push de
push ix
push iy
call codplay+3
pop iy
pop ix
pop de
pop bc
pop af
pop hl
ld iy,151	;passada 1: Y base = 151
call fdraw	;blitter de foc: dibuixa 8 linies
push hl
push af
push bc
push de
push ix
push iy
call codplay+3
pop iy
pop ix
pop de
pop bc
pop af
pop hl
pop iy		;recupero la IY del caller

push hl		;hem guardo la L no fos cas que...
push af		;i la A tambe la guardo.
push bc		;vale, el BC tambe! XDD
push de
push ix
push iy

call codplay+3
pop iy
pop ix
pop de
pop bc
pop af
pop hl

pop de
pop bc
pop af
pop hl



ld hl,seconds
dec (hl)
jp nz,inici


ret


.fdraw		;blitter de foc: una passada de 8 linies (mateix resultat que putpixel)
ld ix,buffer	;punter al buffer de foc
ld a,linies	;8 linies per passada
push af		;comptador de linies
.fline
push iy
pop hl		;HL = Y actual
add hl,hl	;HL = Y*2
ld de,ypos
add hl,de	;HL = &ypos[Y*2]
ld a,(hl)	;byte baix de la base de la linia
ld e,a
inc hl
ld b,(hl)	;byte alt de la base de la linia
ld h,b
ld l,e		;HL = base de la linia
ld a,l
add a,25	;+25: el foc comenca a X=50 (byte 25)
ld l,a
ld a,h
adc a,0
ld h,a		;HL = base + 25 (primer byte a pintar)
ld c,10		;10 parells de punts per linia (20 punts / 2)
.fpair
ld a,(ix)	;Ce = buffer[2j]: X=50+6j (par), pintem el byte complet 25+3j
ld de,colores
add a,e
ld e,a
ld a,(de)	;colores[Ce]
ld b,a
sla b
or b		;A = spread[Ce] = colores[Ce] | (colores[Ce]<<1)
ld (hl),a	;pinta el byte 25+3j complet (els dos pixels)
inc hl
ld a,(ix+1)	;Co = buffer[2j+1]: X=53+6j (impar)
ld de,colores
add a,e
ld e,a
ld a,(de)	;colores[Co]
ld b,a
ld a,(hl)	;byte de pantalla actual (26+3j)
and %10101010	;RMW: conservem el pixel 0 (bits 7,5,3,1)
or b		;escrivim el pixel 1 (bits 6,4,2,0)
ld (hl),a
inc hl
sla b		;colores[Co]<<1 (encoding del pixel 0)
ld a,(hl)	;byte de pantalla actual (27+3j)
and %01010101	;RMW: conservem el pixel 1 (bits 6,4,2,0)
or b		;escrivim el pixel 0 (bits 7,5,3,1)
ld (hl),a
inc hl
inc ix
inc ix		;avansem 2 bytes de buffer
dec c
jp nz,fpair	;seguent parell
dec iy
dec iy
dec iy		;la linia seguent puja 3 files (Y -= 3)
pop af
dec a
push af
jp nz,fline	;seguent linia
pop af		;netejem el comptador de linies
ret
