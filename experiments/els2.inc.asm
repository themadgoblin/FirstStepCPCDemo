;******************************** Erase_Line_Stack *********************************

org &8000
run main

;-=Parametres=-
;A  -> Linia a esborrar
;DE -> El color en exadecimal. El mateix (o different rollo gay effect XD)
;H  -> Offset de començament de linia
;L  -> Els caracters que vull esborrar

;-=Exemple=-
.main
ld a,10			; Quina linia de les 25 vull pintar
ld de,&ff0f		; El color (o colors) per pintar
ld h,40
ld l,40
;call els


;-=Cuzetes=-
;Pos...es veu que si faig servir els registres alternatius al firmware no li mola
;Em carrego els registres A,BC,DE,HL,IY

.els
;di				; Per provar si de cas...
;exx				; Per provar si de cas tambe...
ld b,0			; Poso B a zero
ld c,a			; Carrego la linia a C
add a,c			; Sumo A i C que tenen el mateix valor ja que son dos bytes
			; i necessito avançar el doble a la taula de posicions.
ld c,a			; Carrego C amb el resultat de la suma
ld iy,charpos		; Carrego la taula de posicions
add iy,bc		; Sumo a IY el offset (BC) per pintar la linia correcte

ld (backup),sp		; Guardo la posició actual de SP

ld a,l
ld (color),de		; Guardo el color pq despres farem marranades amb DE
ld de,0
ld e,h
ld l,(iy)		; Carrego HL amb IY per treballar amb la linia
ld h,(iy+&1)		; La rao es pq no es pot fer un "ld sp,(iy)"
sbc hl,de

srl a
ld sp,hl		; Carrego SP amb HL que ara te la posició origen per pintar
ld b,a
ld c,8			; Carrego el nombre de linies a pintar
ld de,(color)
.pushing
push de			; Pinto 2 bytes a pantalla
djnz pushing		; Decremento B i salto fins que sigui zero (40 vegades)
ld b,a			; Refresco B amb 40 més...
ld de,&0800		; Això es el offset per pintar la linia de dalt.
add hl,de		; Li sumo el offset a HL que te la posicio anterior
ld de,(color)		; Torno a carregar el color a DE
ld sp,hl		; Carrego a SP la nova posició
dec c			; Decremento el nombre de linies (8 en total)
jr nz,pushing 		; El bucle que es fara 8 vegades (una per linia)

ld sp,(backup)		; Restauro SP amb el valor original
;exx				; Per fer proves si cal...
;ei				; El mateix d'abans...
ret

.backup			; El backup de SP
defw &0000

.color			; El backup de DE (color)
defw &0000

.charpos		; La taula de posicions (25 lnies de 8 linies)
defw &C050
defw &C0A0
defw &C0F0
defw &C140
defw &C190
defw &C1E0
defw &C230
defw &C280
defw &C2D0
defw &C320
defw &C370
defw &C3C0
defw &C410
defw &C460
defw &C4B0
defw &C500
defw &C550
defw &C5A0
defw &C5F0
defw &C640
defw &C690
defw &C6E0
defw &C730
defw &C780
defw &C7D0

