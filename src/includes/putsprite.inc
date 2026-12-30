
putsprite:
	ld a,100		;tamaño de y... o algo cuantas lineas
	ld (sproffset),de ; paso a sproffset la direccion de memoria donde comienza el sprite
.drwspr
	call putline
	inc l
	dec a
	jr nz,drwspr
	ret

.putline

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
	ld hl,(sproffset) ;en hl pongo desde donde quiero comenzar a copiar
	ld c,40		;y en bc cuantos pixels quiero copiar!!!!!  dividido por dos cenutrio
	ld b,0
	ldir	
	ld (sproffset),hl ;guardo de sproffset la ultima posicion copiada, para seguir luego
	pop hl 		;pa que cierre bien

	ret		;al final en BC tiene que estar la direccion de memoria



.sproffset

defw &0000

