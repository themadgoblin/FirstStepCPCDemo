;; DEMO OF THE DEATH EX-SLIDESHOW DE LA MUERTE
;; BY MADGOBLIN / ZON@ NEUTR@
;; version 0.1 carga player, musica y comienza a sonar!!!!
;; version 0.2 ahora tb cargo un gfx en 4000, y esta mas limpio el tema de direcciones de memoria
;; version 0.3 ya hay funcion de cambio de paleta, y el beatcounter va + o - xD
;; version 0.31 parece que va CON ints si se parchea el vector de interrupciones
;; MIERDA, LA VERSION 0.32 SE HA PERDIDO, TENIA CONTADOR DE TIEMPO, DONDE POLLAS ESTARA?
;; version 0.33 las funciones tipo putpixel ahora se cargan desde archivos aparte con
;;		extension inc
;; version 0.33b reimplementado el timer, suerte que me acordaba como era 
;;		 hay la variable SECONDS que dice el tiempo actual, permite hasta 255s o 4 minutos y algo
;; version 0.4 implementadas secciones de la demo, y cambia de seccion con el tiempo
;; version 0.5 me toy dando cuenta que todo es una puta mierda, que asco joder
;; version 0.6 voy a intentar que escriba cosas por pantalla y no se muera
;; version 0.61 emmmm deberia de haberlo esho pero ta aun, restructuracion de la memoria
;;		ahora cargo el player y musica en &0000 &3fff, y el codigo en &8000
;;		nota mental- pasada la ifparty no codeare en cpc en un tiempo, toy petao!
;; offtopic , YA CONSIGO ESCRIBIR Y NO SE CUELGA, NI SE VEN COSAS RARAS UEUEUEUEUEUE!
;; version 0.7 silenci se esta peleando con el fuego a ver si va en una escena juajuas
;;	       yo de momento tengo implemented un putsprite con alpha channel (color 0)
;;	       un fakerisimo engine 3d y de paso unas curvas (fake tb) de lissejous o como pollas se llame
;;	       Silenci says.- hola mama
;;		pobrete, lo tengo debugeando el fuego y es superchungo pero no se lo voy
;;		a decir xDDDDDD

;run maincode,debug

;; memory management
;.codplay equ &8000
.codplay equ &0100	;este lo cargamos en memoria baja

;.muzak   equ &9000
.muzak   equ &2000	;y aki la musica en low, acaba en 264f

;.maincode equ &a000
.maincode equ &8000

.gfx1mem  equ &4000
;.algo  equ &0040   ;desde la 0040 hasta 4000 se pueden cargar cosas!!


;; canales A,B y C del player, para comprobar volumenes
.vporta equ codplay+&70c
.vportb equ codplay+&75D
.vportc equ codplay+&7AE

;; funciones de abrir leer y cerrar archivos
.cas_in_open equ &bc77
.cas_in_direct equ &bc83
.cas_in_close equ &bc7a


org maincode

;; *************************** FILE LOADING PART (o... vamos a gastar memoria!)***********

;; cargo el player de musica

ld b,&B		;; El nombre del archivo es de 11 chars asi que es &B
ld hl,playermus
ld de,0
call cas_in_open
ld hl,codplay 		;donde lo cargo
call cas_in_direct
call cas_in_close

;; cargo la musica
ld b,&9
ld hl,musica
ld de,0
call cas_in_open
ld hl,muzak		;donde lo cargo
call cas_in_direct
call cas_in_close

;; cargo el gfx1
ld b,&8
ld hl,gfx1
ld de,0
call cas_in_open
ld hl,gfx1mem		;donde lo cargo
call cas_in_direct
call cas_in_close

;; *************************** END FILE LOADING PART (JUAS, YA NO DEBE DE QUEDAR)***********



;; *********************BETA CODE**************************
;; parece que esto parchea las INTS para que no duren tanto, o algo asi
;; en la practica es como desconectar las INTS, pero sin hacerlo
di                     
ld hl,&c9fb	;; FB=  EI , C9 = RET
ld (&0038),hl	;; escribo en el vector de interrupciones
ei
;; ********************BETA CODE OFF***********************



;; ***************************DEMO START (o algo)****************************

call modo0		;OJO , DESCONECTA LAS PUTAS ROMS ALTAS Y BAJAS
;; inicializo la musica
ld DE,muzak
call codplay



;call videobank0		;como el logo esta en 4000 pasamos al banco 0
call escena0		;logo de zonan


ld a,0
call fillscreen1
call black		;paso toda la paleta a blanco
call videobank1

.debug
ld hl,palLogo+&f
call loadpal
call escena3d1

call fillscreen1

ld h,8
ld l,10
ld iy,textito1		;ZONA
call putletrita
ld hl,palTexto+&f
call loadpal
call escenaWait		;primer texto

ld a,0
call fillscreen1

ld h,7
ld l,10
ld iy,textito2		;NEUTRA
call putletrita
call escenaWait		;segundo texto

ld a,0
call fillscreen1

ld h,6
ld l,10
ld iy,textito3		;pone PRESENTS
call putletrita
call escenaWait		;segundo texto

ld a,0
call fillscreen1

ld h,3
ld l,10
ld iy,textito4		;pone A NEW DEMO
call putletrita
call escenaWait		;segundo texto

;aki comienza un bombo

ld a,0
call fillscreen1


ld h,6
ld l,10
ld iy,textito5		;pone codename
call putletrita
call escenaWait		;segundo texto

ld a,0
call fillscreen1

ld h,3
ld l,10
ld iy,textito6		;pone candleholding is my life
call putletrita
call escenaWait		;segundo texto




;; la escena del starfield de los webetes!!!
ld hl,palLogo+&f
call loadpal
call escenaStarfi

call fillscreen1


;; this is da shit

ld hl,paletadeloscojones+&f
call loadpal 

call escenacurva1

;call escena3d1

;;******************************************





;; NO DESCOMENTAR HASTA QUE EL CABRONASO DEL SILENCI HAGA QUE FUNSIONE!
;ld hl,palFuego+&f
;call loadpal

;call escenafire   


ret



;;************** NOMBRES DE LOS ARCHIVOS *******************

.playermus
;defb "PLAY.BIN"	;ESTE SE CARGA EN 8000
defb "PLAYLOW.BIN"	;ESTE SE CARGA EN 100

.musica
;defb "DEMO.BIN"	;esta se carga en 9000
defb "DEMO2.BIN"	;ESTA SE CARGA EN 2000
.gfx1
defb "GFX1.BIN"
;; ************** TEXTOS DE PRUEBA **************************

.textito1
defb "zona" 
defb &60	;esto acaba el texto

.textito2
defb "neutra" 
defb &60	;esto acaba el texto

.textito3
defb "presents" 
defb &60	;esto acaba el texto

.textito4
defb "a new cpc demo" 
defb &60	;esto acaba el texto


.textito5
defb "codename" 
defb &60	;esto acaba el texto


.textito6
defb "candleholding",&15,"        is",&15,"        my",&15,"       life" 
defb &60	;esto acaba el texto



;; ************** aki van las funciones **********************
read "black.inc"		;pasar a negro la paleta
read "modo0.inc"		;pasa a modo 0
read "vbank.inc"		;seleccion de banco de memoria de video
read "loadpal.inc"		;setea una paleta que esta en HL+&f (al final de la paleta)
read "whiteborder.inc"		;parida para poner el borde en blanco

read "starfield.inc"		;funciones del superduperstarfield

read "putpixel.inc"		;funcion del putpixel
read "vsync_check.inc"		;el vsync
read "putletrita.inc"		;uououo con esto puedo escribir flames a to dios
read "putsprite.inc"		;lo de poner un spite en pantalla
read "fillscreen.inc"		;rellena las pantallas 0,1 con el color 0, y copia pantallas tambien
read "putspritealpha.inc"	;como el putsprite pero lento de cojones, con alpha


;; *************** VARIABLES DEL ENGENDRO *********************

.beatcount
defb 0

.frames
defb 50

.seconds
defb 0


;; *************** PALETAS DE LOS GFX *************************
.palLogo
DB	&54,&40,&4b,&4b,&54,&54,&54,&54,&54,&4c,&54,&54,&54,&54,&54,&54,&54

.palTexto
DB	&4b,&4b,&4b,&4b,&4b,&4b,&4b,&4b,&4b,&54,&4b,&4b,&4b,&4b,&4b,&4b,&4b

.palFuego			;o algo, si esto va sera la mofa!
DB	&54,&45,&45,&47,&4e,&43,&4a,&4b,&4b,&54,&54,&54,&54,&54,&54,&54,&54

.paletadeloscojones
DB	&4b,&54,&54,&4c,&54,&54,&54,&54,&54,&5c,&54,&4e,&54,&54,&54,&54,&54


;; **************** ESCENAS DE LOS COJONES  *********************

read "escena0.sce"
read "escenaWait.sce"

;read "escenaFire.sce"
read "escenastarfi.sce"

read "escenacurva1.sce"

read "escena3d1.sce"

;read "kk1.sce"
;read "escenastarfield.sce"

;; **************** TABLAS Y DEMAS ******************************


.ypos

defw &c000
defw &c800
defw &d000
defw &d800
defw &e000
defw &e800
defw &f000
defw &f800
defw &c050
defw &c850
defw &d050
defw &d850
defw &e050
defw &e850
defw &f050
defw &f850
defw &c0a0
defw &c8a0
defw &d0a0
defw &d8a0
defw &e0a0
defw &e8a0
defw &f0a0
defw &f8a0
defw &c0f0
defw &c8f0
defw &d0f0
defw &d8f0
defw &e0f0
defw &e8f0
defw &f0f0
defw &f8f0
defw &c140
defw &c940
defw &d140
defw &d940
defw &e140
defw &e940
defw &f140
defw &f940
defw &c190
defw &c990
defw &d190
defw &d990
defw &e190
defw &e990
defw &f190
defw &f990
defw &c1e0
defw &c9e0
defw &d1e0
defw &d9e0
defw &e1e0
defw &e9e0
defw &f1e0
defw &f9e0
defw &c230
defw &ca30
defw &d230
defw &da30
defw &e230
defw &ea30
defw &f230
defw &fa30
defw &c280
defw &ca80
defw &d280
defw &da80
defw &e280
defw &ea80
defw &f280
defw &fa80
defw &c2d0
defw &cad0
defw &d2d0
defw &dad0
defw &e2d0
defw &ead0
defw &f2d0
defw &fad0
defw &c320
defw &cb20
defw &d320
defw &db20
defw &e320
defw &eb20
defw &f320
defw &fb20
defw &c370
defw &cb70
defw &d370
defw &db70
defw &e370
defw &eb70
defw &f370
defw &fb70
defw &c3c0
defw &cbc0
defw &d3c0
defw &dbc0
defw &e3c0
defw &ebc0
defw &f3c0
defw &fbc0
defw &c410
defw &cc10
defw &d410
defw &dc10
defw &e410
defw &ec10
defw &f410
defw &fc10
defw &c460
defw &cc60
defw &d460
defw &dc60
defw &e460
defw &ec60
defw &f460
defw &fc60
defw &c4b0
defw &ccb0
defw &d4b0
defw &dcb0
defw &e4b0
defw &ecb0
defw &f4b0
defw &fcb0
defw &c500
defw &cd00
defw &d500
defw &dd00
defw &e500
defw &ed00
defw &f500
defw &fd00
defw &c550
defw &cd50
defw &d550
defw &dd50
defw &e550
defw &ed50
defw &f550
defw &fd50
defw &c5a0
defw &cda0
defw &d5a0
defw &dda0
defw &e5a0
defw &eda0
defw &f5a0
defw &fda0
defw &c5f0
defw &cdf0
defw &d5f0
defw &ddf0
defw &e5f0
defw &edf0
defw &f5f0
defw &fdf0
defw &c640
defw &ce40
defw &d640
defw &de40
defw &e640
defw &ee40
defw &f640
defw &fe40
defw &c690
defw &ce90
defw &d690
defw &de90
defw &e690
defw &ee90
defw &f690
defw &fe90
defw &c6e0
defw &cee0
defw &d6e0
defw &dee0
defw &e6e0
defw &eee0
defw &f6e0
defw &fee0
defw &c730
defw &cf30
defw &d730
defw &df30
defw &e730
defw &ef30
defw &f730
defw &ff30
defw &c780
defw &cf80
defw &d780
defw &df80
defw &e780
defw &ef80
defw &f780
defw &ff80



.colores

Defb	0
Defb	64
Defb	4
Defb	68
Defb	16
Defb	80
Defb	20
Defb	84
Defb	1
Defb	65
Defb	5
Defb	69
Defb	17
Defb	81
Defb	21
Defb	85

.randoms
defb &3
defb &4
defb &2
defb &0
defb &6
defb &3
defb &7
defb &2
defb &7
defb &3
defb &7
defb &2
defb &3
defb &7
defb &7
defb &2
defb &6
defb &5
defb &6
defb &3
defb &1
defb &6
defb &0
defb &4
defb &2
defb &5
defb &4
defb &5
defb &3
defb &5
defb &3
defb &2
defb &1
defb &2
defb &4
defb &7
defb &2
defb &4
defb &5
defb &0
defb &6
defb &5
defb &3
defb &2
defb &1
defb &3
defb &4
defb &6
defb &7
defb &5
defb &0
defb &1
defb &7
defb &7
defb &6
defb &7
defb &4
defb &2
defb &3
defb &6
defb &7
defb &5
defb &6
defb &1
defb &7
defb &4
defb &3
defb &7
defb &0
defb &7
defb &6
defb &1
defb &3
defb &4
defb &3
defb &6
defb &7
defb &2
defb &6
defb &2
defb &7
defb &5
defb &1
defb &2
defb &7
defb &4
defb &5
defb &1
defb &2
defb &2
defb &7
defb &2
defb &2
defb &4
defb &3
defb &7
defb &5
defb &7
defb &0
defb &1
defb &3
defb &7
defb &1
defb &3
defb &6
defb &5
defb &7
defb &4
defb &1
defb &5
defb &6
defb &7
defb &4
defb &7
defb &2
defb &3
defb &1
defb &7
defb &5
defb &6
defb &0
defb &2
defb &3
defb &6
defb &4
defb &0
defb &7
defb &0
defb &3
defb &6
defb &7
defb &7
defb &6
defb &3
defb &4
defb &5
defb &2
defb &5
defb &0
defb &4
defb &3
defb &1
defb &2
defb &7
defb &3
defb &7
defb &7
defb &5
defb &4
defb &0
defb &4
defb &7
defb &5
defb &5
defb &2
defb &7
defb &1
defb &5
defb &7
defb &7
defb &6
defb &5
defb &3
defb &5
defb &3
defb &1
defb &4
defb &6
defb &6
defb &5
defb &7
defb &3
defb &5
defb &5
defb &6
defb &4
defb &6
defb &3
defb &7
defb &6
defb &3
defb &7
defb &4
defb &0
defb &4
defb &4
defb &1
defb &2
defb &7
defb &3
defb &6
defb &1
defb &7
defb &4
defb &7
defb &5
defb &3
defb &4
defb &2
defb &1
defb &5
defb &5
defb &2
defb &5
defb &3
defb &5
defb &4
defb &6
defb &7
defb &6
defb &5
defb &2
defb &4
defb &6
defb &2
defb &7
defb &1
defb &6
defb &7
defb &3
defb &4
defb &3
defb &7
defb &5
defb &1
defb &7
defb &3
defb &7
defb &6
defb &7
defb &2
defb &2
defb &5
defb &7
defb &1
defb &5
defb &5
defb &7
defb &7
defb &5
defb &4
defb &1
defb &3
defb &1
defb &3
defb &6
defb &3
defb &1
defb &2
defb &4
defb &6
defb &5
defb &2
defb &7
defb &2
defb &5	

;;end demo


.sprite
defb &00,&00,&03,&03,&03,&03,&00,&00
defb &00,&03,&03,&03,&03,&03,&03,&00
defb &03,&03,&0b,&0b,&03,&03,&03,&03
defb &03,&03,&0b,&0b,&03,&03,&03,&03
defb &03,&03,&03,&03,&03,&03,&03,&09
defb &03,&03,&03,&03,&03,&03,&03,&09
defb &00,&03,&03,&03,&03,&03,&09,&00
defb &00,&00,&03,&09,&09,&09,&00,&00

.curva1
defb 80,100
defb 83,105
defb 86,111
defb 89,116
defb 92,121
defb 95,126
defb 98,130
defb 100,133
defb 102,136
defb 104,138
defb 106,139
defb 107,139
defb 108,139
defb 109,138
defb 109,136
defb 109,133
defb 109,129
defb 108,125
defb 107,120
defb 106,115
defb 104,110
defb 102,104
defb 100,98
defb 98,93
defb 95,87
defb 92,82
defb 89,77
defb 86,72
defb 83,68
defb 80,65
defb 77,63
defb 73,61
defb 70,60
defb 67,60
defb 64,60
defb 62,62
defb 59,64
defb 57,67
defb 55,70
defb 53,75
defb 52,80
defb 51,85
defb 50,90
defb 50,96
defb 50,102
defb 50,107
defb 50,113
defb 51,118
defb 53,123
defb 54,127
defb 56,131
defb 59,134
defb 61,137
defb 64,139
defb 66,139
defb 69,139
defb 73,139
defb 76,137
defb 79,135
defb 82,132
defb 85,128
defb 89,123
defb 92,119
defb 94,113
defb 97,108
defb 100,102
defb 102,96
defb 104,91
defb 106,85
defb 107,80
defb 108,75
defb 109,71
defb 109,67
defb 109,64
defb 109,62
defb 109,60
defb 108,60
defb 106,60
defb 105,61
defb 103,62
defb 101,65
defb 98,68
defb 96,72
defb 93,76
defb 90,81
defb 87,87
defb 84,92
defb 80,98
defb 77,104
defb 74,109
defb 71,115
defb 68,120
defb 65,125
defb 62,129
defb 60,132
defb 57,135
defb 55,138
defb 53,139
defb 52,139
defb 51,139
defb 50,138
defb 50,136
defb 50,134
defb 50,130
defb 50,126
defb 51,122
defb 53,117
defb 54,111
defb 56,106
defb 58,100
defb 60,94
defb 63,89
defb 66,83
defb 69,78
defb 72,73
defb 75,69
defb 78,66
defb 82,63
defb 85,61
defb 88,60
defb 91,60
defb 94,60
defb 97,61
defb 99,63
defb 102,66
defb 104,69
defb 105,74
defb 107,78
defb 108,83
defb 109,89
defb 109,94
defb 109,100
defb 109,106
defb 109,111
defb 108,117
defb 107,122
defb 105,126
defb 103,130
defb 101,134
defb 99,136
defb 96,138
defb 93,139
defb 90,139
defb 87,139
defb 84,138
defb 81,135
defb 78,132
defb 74,129
defb 71,125
defb 68,120
defb 65,115
defb 63,109
defb 60,104
defb 58,98
defb 56,92
defb 54,87
defb 52,81
defb 51,76
defb 50,72
defb 50,68
defb 50,65
defb 50,62
defb 50,61
defb 51,60
defb 52,60
defb 54,60
defb 56,62
defb 58,64
defb 60,67
defb 63,71
defb 65,75
defb 68,80
defb 71,85
defb 75,91
defb 78,96
defb 81,102
defb 84,108
defb 87,113
defb 90,119
defb 93,123
defb 96,128

;;END OF FILE

objeto3d:

defb 89,121
defb 64,122
defb 89,78
defb 64,77
defb 97,126
defb 67,127
defb 97,73
defb 67,72
;;NEXT FRAME
defb 86,121
defb 62,122
defb 86,78
defb 62,77
defb 99,125
defb 71,127
defb 99,74
defb 71,72
;;NEXT FRAME
defb 83,121
defb 61,123
defb 83,78
defb 61,76
defb 99,124
defb 75,127
defb 99,75
defb 75,72
;;NEXT FRAME
defb 80,121
defb 60,123
defb 80,78
defb 60,76
defb 99,124
defb 79,127
defb 99,75
defb 79,72
;;NEXT FRAME
defb 77,121
defb 60,124
defb 77,78
defb 60,75
defb 99,123
defb 83,127
defb 99,76
defb 83,72
;;NEXT FRAME
defb 73,121
defb 60,125
defb 73,78
defb 60,74
defb 97,122
defb 87,127
defb 97,77
defb 87,72
;;NEXT FRAME
defb 70,121
defb 61,125
defb 70,78
defb 61,74
defb 95,122
defb 91,127
defb 95,77
defb 91,72
;;NEXT FRAME
defb 67,121
defb 63,126
defb 67,78
defb 63,73
defb 93,121
defb 94,126
defb 93,78
defb 94,73
;;NEXT FRAME