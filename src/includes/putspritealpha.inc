
; ld h,0			;coordenada x
; ld l,0		;coordenada y
; ld ix,sprite		;puntero del sprite


putspriteA:

ld b,8			;pixels de ancho
ld c,8			;pixels de altoooo

.putspriteLOOP

	ld a,(ix)		;cojo un color del sprite

	cp 0
	jr z,putspriteNO	;si es color 0 no pinta nada i pasa al siguiente

	push bc
	push hl
	call putpixel
	pop hl
	pop bc

	.putspriteNO

	inc h			;paso al pixel de la derecha
	inc ix

	djnz putspriteLOOP

dec h
dec h
dec h
dec h
dec h
dec h
dec h
dec h




inc l
ld b,8			;pixels de ancho
dec c
jr nz ,putspriteLOOP


ret

