;; funciones del starfield

.ESTRELLAS equ 80


putdots:	;aki se supone que se pintan las putas estrellas de los webos

	ld l,(ix+1)	;aki ponemos la posicion de Y
	ld h,(ix)	;aki ponemos la posicion de X
	
	push af
	push de


	call putpixel	;pinto el pixel (juas , en teoria!)

		
	pop de
	pop af

	inc ix		;paso el indice
	inc ix
	
	dec e		;ya he pintado la ultima?????
	jr nz,putdots	;si no, pos sigo pim pam

	ret

movestars:
				;aqui vamos a updatear las coordenadas de cada punto
	ld e,ESTRELLAS		;en e ponemos la cantidad de estrellas que hay
	ld ix,stars		;le paso el comienzo del array

.moving
	ld h,(ix)	;aki ponemos la posicion de X
	dec h
	jr nz,guarda
	ld h,159
.guarda
	ld (ix),h

	inc ix		;paso el indice
	inc ix
	
	dec e		;ya he pintado la ultima?????
	jr nz,moving	;si no, pos sigo pim pam

	ret



.starnum
defb 0

.starsoff
defw 0

.stars

defb	118,1
defb	73,100
defb	42,46
defb	132,77
defb	20,133
defb	133,157
defb	128,178
defb	70,175
defb	23,86
defb	152,136
defb	128,76
defb	53,156
defb	100,117
defb	116,79
defb	9,77
defb	137,22
defb	71,112
defb	102,177
defb	30,183
defb	42,27
defb	158,136
defb	91,38
defb	115,54
defb	123,147
defb	118,33
defb	133,67
defb	44,5
defb	102,120
defb	74,142
defb	76,96
defb	81,49
defb	35,141
defb	43,98
defb	127,136
defb	4,27
defb	5,82
defb	129,86
defb	51,141
defb	81,0
defb	8,176
defb	40,36
defb	156,129
defb	31,81
defb	18,194
defb	130,27
defb	103,54
defb	20,129
defb	64,72
defb	50,191
defb	7,84
defb	93,119
defb	30,36
defb	78,47
defb	106,80
defb	34,121
defb	43,198
defb	119,43
defb	106,183
defb	49,8
defb	78,184
defb	147,15
defb	33,192
defb	76,160
defb	69,20
defb	19,28
defb	40,54
defb	26,47
defb	87,12
defb	38,12
defb	66,147
defb	153,119
defb	11,167
defb	30,26
defb	0,48
defb	77,128
defb	105,77
defb	95,96
defb	106,4
defb	153,134
defb	95,164
defb	82,125
defb	81,102
defb	157,6
defb	110,16
defb	36,178
defb	151,53
defb	151,10
defb	135,182
defb	74,23
defb	142,17
defb	8,20
defb	149,83
defb	79,145
defb	36,15
defb	70,61
defb	128,152
defb	89,4
defb	62,127
defb	142,65
defb	152,88




