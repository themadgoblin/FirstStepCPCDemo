
banco00:
;; bits 100

LD BC,&7F00                     ;Gate array port
LD A,%11000000+%00000100        ;El %1100... es para configurar la memoria
				;y el resto cambia la memoria de c000 en teoria
                                ;
OUT (C),A                       ;Send it
ret

banco01:
;;bits 101
LD BC,&7F00                     ;Gate array port
LD A,%11000000+%00000101        ;El %1100... es para configurar la memoria
				;y el resto cambia la memoria de c000 en teoria
                                ;
OUT (C),A                       ;Send it
ret

banco02:
;; bits 110

LD BC,&7F00                     ;Gate array port
LD A,%11000000+%00000110        ;El %1100... es para configurar la memoria
				;y el resto cambia la memoria de c000 en teoria
                                ;
OUT (C),A                       ;Send it
ret

banco03:
;;bits 111

LD BC,&7F00                     ;Gate array port
LD A,%11000000+%00000111        ;El %1100... es para configurar la memoria
				;y el resto cambia la memoria de c000 en teoria
                                ;
OUT (C),A                       ;Send it
ret

