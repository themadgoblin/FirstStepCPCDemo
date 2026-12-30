;; include del putpixel



putpixel:

	push hl 	;como vamos a hacer guarradas , envio a la pila HL que tiene las coordenadas
	ld h,0		;ponemos el alto a 0

			;ojo ponia sla l
	
	sla l
	rl h

			;la multiplicamos por 2 pq queremos ir de word en word
	ld de,ypos	;la tabla la enviamos a...de
			;jarrll! el desplazamiento lo tenemos en HL!
	add hl,de 	;aqui sumo el inicio que esta en DE + HL que es el offset
	ld c,(hl)	;pillo el byte de la derecha del WORD que estamos leyendo
	inc hl
	ld b,(hl)	;pillo el byte de la izquierda del WORD que estamos leyendo
	;ahora calculamos la puta X, tenemos muchos registros y en BC la direccion de la Y




	;x calculating routine wonderfullosa
	pop hl		;recupero las coordenadas yeahh
	push hl		;envio a la pila las coordenadas pa recuperarlas luego
	srl h		;dividimos por 2 (ponia sra h)
	ld l,h		;lo movemos pa la derecha
	ld h,0		;y al principio le ponemos un 0
	add hl,bc
	;ntonces EN TEORIA en HL tenemos la PUTA DIRECCION DE MEMORIA DEL PUTO PAR DE PIXELS

	;ahora leemos de la tabla de colores el color que queremos
	ld de,colores
	add a,e		;le sumamos el registro a que tiene el color , al inicio de la tabla
	ld e,a		;asi que nos da la direccion de memoria en de andesta el PUTO COLOR
	ld a,(de)	;en a tenemos el color de marras yeahhh!!!
	pop de		;restauramos las coordenadas inicialessssss en DE
			;por lo tanto tenemos DE=coordenadas iniciales , HL=posicion de memoria y en A el color convertido preparado pa la suma!!!
	push af		;y guardo el color en la pila pq necesito A... vivan los malabares

	ld a,d		;paso la X que esta en D a A (pq si no no puedo hacer el and)
	ld c,1		;pongo la mascara en c (00000001b)
	and c		;y hago el AND para saber si es PAR o IMPAR
	jr z,par	;si es par salta a donde toca


impar:			;derecha , usa los bits 0,4,2,6, 
			;el maximo es 85d o 55h

	ld a,(hl)	;paso el byte de la memoria a A
	and %10101010	;reseteo los bits que voy a pintar
	pop bc		;recupero el color que quiero en C
	or b
	
;	and %01010101   ;imbecil se lo estas haciendo a A
;	or (hl)	;esta aki el bug???
	ld (hl),a

ret

par:			;izquierda, usa los bits 1,5,3,7
			;el maximo es 170d o AAh
	ld a,(hl)	;recupero el byte de la memoria de video
;	and %10101010	;y con esto queda reseteado en teoria
	and %01010101

	pop bc
	sla b
	or b

	ld (hl),a
ret		;al final en BC tiene que estar la direccion de memoria


