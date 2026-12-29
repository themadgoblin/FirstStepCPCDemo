;; ************** CAMBIO A MODO 0 ****************************
.modo0
;; esto no va, this sucks...
LD BC,&7F00                     ; pasamos a modo 0
LD A,%10000000+%00001100        ; y desconecto la rom alta y la baja 
                                ; no se porque hago estas cosas
OUT (C),A                       
RET