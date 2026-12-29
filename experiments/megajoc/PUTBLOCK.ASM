;******************************** Erase_Line_Stack *********************************

org &8000
run main

;-=Parametres=-
;A  -> Linia a esborrar
;C -> El color en exadecimal. El mateix (o different rollo gay effect XD)
;H  -> Offset de començament de linia
;L  -> Els caracters que vull pintar

;-=Exemple=-
.main
ld a,10			; Quina linia de les 25 vull pintar
ld c,&ff		; El color per pintar
ld h,40
ld l,1
;call els

.pb


ret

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

