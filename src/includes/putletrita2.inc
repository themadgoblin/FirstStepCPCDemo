
;ld l,10 	;Y
;ld h,0		;X

;ld iy,textstring	;donde esta mi textitoooo???!!!




putletrita:
	ld a,(iy)		;las letras comienzan a partir de &61 de ascii

	sub &15
	jr z,enter		;si hay un 15 hace un salto de linea

	sub &b			;si hay un 20 hace un espacio
	jr z,espacio
	
	sub &40
	jr z,endtext	
;	dec a
	

	push iy
	push hl
	call putblockF		;si no, pues ya toy escribiendo donde toca
	pop hl
	pop iy

	inc iy			;ahora apunto al siguiente caracter
	inc h
	jr putletrita


.espacio
	inc iy			;ahora apunto al siguiente caracter
	inc h
	jr putletrita

.endtext
ret

.enter
	inc iy
	ld h,0
	inc l
	jr putletrita



putblockF:
	ld bc,32
	ld ix,fuente-32


.buscablockF		;con esto dependiendo del color que venga en A pinto un sprite o otro
	add ix,bc
	dec a
	jr nz,buscablockF
	push ix
	pop de

			;aki calculamos y
	ld a,0
	cp l
	jr z,bloque_xF
.calc_yF
	add a,8
	dec l
	jr nz,calc_yF
	ld l,a
			;aki calculamos la x
.bloque_xF

	ld a,0
	cp h
	jp z,putchar

.calc_xF
	add a,8
	dec h
	jr nz,calc_xF
	ld h,a
	jp putchar
		








putchar:
	ld a,8
	ld (charoffset),de ; paso a charoffset la direccion de memoria donde comienza el sprite
.drwchr
	call putlchar
	inc l
	dec a
	jr nz,drwchr
	ret

.putlchar

	push hl 	;como vamos a hacer guarradas , envio a la pila HL que tiene las coordenadas
			;y me quedo con y
	ld h,0		;ponemos el alto a 0
			;ojo ponia sla l
	sla l		;muevo los bits de l a la izquierda para multiplicarlo por 2
	rl h		;y roto el h... (sera por si hay un bit de mas?)
			;la multiplicamos por 2 pq queremos ir de word en word
	ld de,ypos	;en DE ponemos el puntero a la tabla de desplazamientos en Y
			;jarrll! el offset para la tabla lo tenemos en HL!
	add hl,de 	;aqui sumo el inicio que esta en DE + HL que es el offset
	ld c,(hl)	;pillo el byte de la derecha del WORD que estamos leyendo
	inc hl
	ld b,(hl)	;pillo el byte de la izquierda del WORD que estamos leyendo
			;ahora calculamos la puta X, tenemos muchos registros y en BC la direccion de memoria de Y
			;x calculating routine wonderfullosa
	pop hl		;recupero las coordenadas yeahh
	push hl		;envio a la pila las coordenadas pa recuperarlas luego
	srl h		;dividimos por 2 haciendo Shift register r right logical
	ld l,h		;lo movemos pa la derecha
	ld h,0		;y al principio le ponemos un 0
	add hl,bc
	;ntonces EN TEORIA en HL tenemos la PUTA DIRECCION DE MEMORIA DEL PUTO PAR DE PIXELS
	; ojo new code!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
	ld d,h
	ld e,l		;ahora tengo la direccion de video en DE
	ld hl,(charoffset) ;en hl pongo desde donde quiero comenzar a copiar
	ld c,&4		;y en bc cuantos pixels quiero copiar!!!!! 
	ld b,0
	ldir	
	ld (charoffset),hl ;guardo de charoffset la ultima posicion copiada, para seguir luego
	pop hl 		;pa que cierre bien

	ret		;al final en BC tiene que estar la direccion de memoria



.charoffset

defw &0000



.fuente

	defb 0,0,0,0,0,0,0,0,0,0,0,0,0,65,195,0,0,0,65,0,0
	defb 65,195,0,0,130,65,0,0,195,195,0,0,0,0,0,0,130,0,0,0,130
	defb 0,0,0,195,130,0,0,130,65,0,0,130,65,0,0,130,65,0,0,195,130
	defb 0,0,0,0,0,0,0,0,0,0,0,0,0,0,65,130,0,0,130,65,0
	defb 0,130,0,0,0,130,65,0,0,65,130,0,0,0,0,0,0,0,65,0,0
	defb 0,65,0,0,65,195,0,0,130,65,0,0,130,65,0,0,130,65,0,0,65
	defb 195,0,0,0,0,0,0,0,0,0,0,0,0,0,0,65,130,0,0,130,65
	defb 0,0,195,195,0,0,130,0,0,0,65,195,0,0,0,0,0,0,0,130,0
	defb 0,65,0,0,0,195,130,0,0,65,0,0,0,65,0,0,0,65,0,0,0
	defb 65,0,0,0,0,0,0,0,65,195,0,0,130,65,0,0,130,65,0,0,130
	defb 65,0,0,65,195,0,0,0,65,0,0,65,130,0,0,130,0,0,0,130,0
	defb 0,0,130,0,0,0,195,130,0,0,130,65,0,0,130,65,0,0,130,65,0
	defb 0,130,65,0,0,0,0,0,0,65,0,0,0,0,0,0,0,65,0,0,0
	defb 65,0,0,0,65,0,0,0,65,0,0,0,65,0,0,0,0,0,0,0,65
	defb 0,0,0,0,0,0,0,65,0,0,0,65,0,0,65,65,0,0,65,65,0
	defb 0,0,195,0,0,0,0,0,0,0,130,0,0,0,130,0,0,0,130,65,0
	defb 0,130,130,0,0,195,130,0,0,130,130,0,0,130,65,0,0,0,0,0,0
	defb 65,0,0,0,65,0,0,0,65,0,0,0,65,0,0,0,65,0,0,0,65
	defb 0,0,0,65,0,0,0,0,0,0,0,0,0,0,0,0,0,0,195,195,195
	defb 0,130,65,0,130,130,65,0,130,130,65,0,130,130,65,0,130,0,0,0,0
	defb 0,0,0,0,0,0,0,0,0,195,130,0,0,130,65,0,0,130,65,0,0
	defb 130,65,0,0,130,65,0,0,0,0,0,0,0,0,0,0,0,0,0,0,65
	defb 130,0,0,130,65,0,0,130,65,0,0,130,65,0,0,65,130,0,0,0,0
	defb 0,0,195,130,0,0,130,65,0,0,130,65,0,0,130,65,0,0,195,130,0
	defb 0,130,0,0,0,130,0,0,0,0,0,0,0,65,195,0,0,130,65,0,0
	defb 130,65,0,0,130,65,0,0,65,195,0,0,0,65,0,0,0,65,0,0,0
	defb 0,0,0,0,0,0,0,0,0,0,0,65,130,0,0,65,0,0,0,65,0
	defb 0,0,65,0,0,0,65,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	defb 0,65,195,0,0,130,0,0,0,65,130,0,0,0,65,0,0,195,130,0,0
	defb 0,0,0,0,65,0,0,0,65,0,0,0,195,130,0,0,65,0,0,0,65
	defb 0,0,0,65,0,0,0,65,130,0,0,0,0,0,0,0,0,0,0,0,0
	defb 0,0,130,65,0,0,130,65,0,0,130,65,0,0,130,65,0,0,65,195,0
	defb 0,0,0,0,0,0,0,0,0,0,0,0,65,0,65,0,0,130,130,0,0
	defb 130,130,0,0,130,130,0,0,65,0,0,0,0,0,0,0,0,0,0,0,0
	defb 0,0,130,65,0,130,130,130,130,130,130,130,130,130,130,130,130,130,65,0,65
	defb 0,0,0,0,0,0,0,0,0,0,0,0,0,65,0,65,0,0,130,130,0
	defb 0,65,0,0,0,130,130,0,65,0,65,0,0,0,0,0,65,0,65,0,0
	defb 130,130,0,0,130,130,0,0,130,130,0,0,65,0,0,0,65,0,0,0,130
	defb 0,0,0,0,0,0,0,0,0,0,0,0,0,0,65,195,195,0,0,0,130
	defb 0,0,65,0,0,0,130,0,0,65,195,195,0,0,0,0,0,0,0,0,0
	defb 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,65,130,0,0
	defb 65,130,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	defb 0,0,0,0,0,0,0,65,0,0,0,130,0,0,0,0,0,0,0,0,0
	defb 0,0,0,0,0,0,65,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	defb 0,65,0,0,0,0,0,0,0,0,0,0,0,65,0,0,0,65,0,0,65
	defb 195,195,0,0,65,0,0,0,65,0,0,0,0,0,0

