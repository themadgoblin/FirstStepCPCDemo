

.videobank0
;;**************** usa &4000-&8000 como memoria de video **************

ld bc,&bc00+12	;; ajuste standardout (c),c;;	call &bd19			;espera al retrazo  MC WAIT FLYBACK
;;	ld bc,&bd00+%00110000	;;usamos el rango de  1      1      &C000-&FFFF 
ld bc,&bd00+%00010000	;;usamos el rango de  0      1      &4000-8000
out (c),c
ret

.videobank1
;;**************** usa &C000-&FFFF  como memoria de video **************

ld bc,&bc00+12	;; ajuste standardout (c),c;;	call &bd19			;espera al retrazo  MC WAIT FLYBACK
	ld bc,&bd00+%00110000	;;usamos el rango de  1      1      &C000-&FFFF 
;;	ld bc,&bd00+%00010000	;;usamos el rango de  0      1      &4000-8000
out (c),c
ret
