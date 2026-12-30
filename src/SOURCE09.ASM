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
;; version 0.8 weno, la musica ya no se pone lenta con el fuego del silenci, pero
;; se ha de currar un temporizador o algo. yo tengo un super tunnel de la muerte y
;; un vortex, pero aun no tengo eshas las escenas, tendre que ponerme a ello. 
;; ah porcierto faltan 4 dias pa la party, y LA DRUMU NO ME HA PASADO LOS GRAFICOS
;; HAY QUE MATARLA, MUEERRTEEEEE, QUIERO SU SANGREEE!!!!! JIAJIAJIAAA!!!
;; version 0.81 esha la escena del vortex, va bien (increible!!!) aleluya
;; ara fare la del tunnel a ver que tal sale
;; version 0.82 cambio de titulo, aun no se ke poner, pero sera rollo jistory
;; offtopic. faltan dos dias para la party, son as 16-00
;; Humbert dice-ahora no..que me estoy pegando con lo de la pila...
;; Belial (15 secs done, 60 secs of effects) dice:
;; quien gana?
;; Humbert dice:
;; pos la pila...8000 a 0
;; mierdamierdamierda y 1000 veces mierda, si cargo en memoria salen esas rallas raras
;; en el winape salen, en el caprice no, pero no me carga una escena
;; putos emuladores! groarg
;; son las 5-37 tengo sueñoooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooo
;; son las 2 y 40, no hemos dormio na, tenemos sueño, y la puta demo se acaboooooooo!!


run maincode


;; memory management
.codplay equ &0100	;este lo cargamos en memoria baja
.muzak   equ &2000	;y aki la musica en low, acaba en 264f
.maincode equ &8000
.logomem  equ &c000
.gfxdrumu equ &4000
.cameron equ &4000
			;todo esto va en el banco2
.uptu	equ &4000	;tunnel hacia arriba, acaba en 4FA0
.dotu   equ &4fa0	;abajo  5f40
.letu	equ &5f40	;izquierda  6ee0
.ritu	equ &6ee0	;derecha 7e80

.vortexmem equ &4000	;ira en el ultimo banco 3




;; canales A,B y C del player, para comprobar volumenes
.vporta equ codplay+&70c
.vportb equ codplay+&75D
.vportc equ codplay+&7AE
.digidrums equ codplay+&B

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

call videobank0		;dios que guarradaaa!!!!

;; cargo el gfx1
ld b,&8
ld hl,gfx1
ld de,0
call cas_in_open
ld hl,logomem		;donde lo cargo
call cas_in_direct
call cas_in_close


call banco00
ld b,&8
ld hl,gfx2
ld de,0
call cas_in_open
ld hl,cameron		;donde lo cargo
call cas_in_direct
call cas_in_close

call banco01
ld b,&9
ld hl,drumu
ld de,0
call cas_in_open
ld hl,gfxdrumu		;donde lo cargo
call cas_in_direct
call cas_in_close

call banco02
;; cargo el cacho de arriba del tunnel
ld b,&8
ld hl,uptunnel
ld de,0
call cas_in_open
ld hl,uptu		;donde lo cargo
call cas_in_direct
call cas_in_close


;; cargo el cacho de abajo
ld b,&8
ld hl,dotunnel
ld de,0
call cas_in_open
ld hl,dotu		;donde lo cargo
call cas_in_direct
call cas_in_close


;; cargo el cacho de la IZQUIERDA
ld b,&8
ld hl,letunnel
ld de,0
call cas_in_open
ld hl,letu		;donde lo cargo
call cas_in_direct
call cas_in_close


;; cargo el cacho de la derecha
ld b,&8
ld hl,ritunnel
ld de,0
call cas_in_open
ld hl,ritu		;donde lo cargo
call cas_in_direct
call cas_in_close






call banco03
;; cargo el vortex
ld b,&A
ld hl,vortex
ld de,0
call cas_in_open
ld hl,vortexmem		;donde lo cargo
call cas_in_direct
call cas_in_close



;; *************************** END FILE LOADING PART (JUAS, YA NO DEBE DE QUEDAR)***********



;; *********************BETA CODE**************************
;; parece que esto parchea las INTS para que no duren tanto, o algo asi
;; en la practica es como desconectar las INTS, pero sin hacerlo
;di                     
;ld hl,&c9fb	;; FB=  EI , C9 = RET
;ld (&0038),hl	;; escribo en el vector de interrupciones
;ei
;; ********************BETA CODE OFF***********************
;; nota mental, lo de justo arriba de las INTS va, pero como no las uso para nada
;; mejor dejarlas disabled jeje
di


;; ***************************DEMO START (o algo)****************************

call modo0		;OJO , DESCONECTA LAS PUTAS ROMS ALTAS Y BAJAS
;; inicializo la musica
ld DE,muzak
call codplay


call escena0		;logo de zonan

;jp actual

;;****************************************************
call black		;borro la pantalla 1
ld a,0
call fillscreen1
;;****************************************************



;;****************************************************
ld h,8
ld l,10
ld iy,textito1		;ZONA
call putletrita
ld hl,palTexto+&f
call loadpal
call escenaWait		;primer texto
;;****************************************************

ld a,10
ld de,&0000
call els


;;****************************************************
ld h,7
ld l,10
ld iy,textito2		;NEUTRA
call putletrita
call escenaWait		;segundo texto
;;****************************************************

ld a,10
ld de,&0000
call els


;;****************************************************
ld h,6
ld l,10
ld iy,textito3		;pone PRESENTS
call putletrita
call escenaWait		;segundo texto
;;****************************************************


ld a,10
ld de,&0000
call els


;;****************************************************
ld h,3
ld l,10
ld iy,textito4		;pone A NEW DEMO
call putletrita
call escenaWait		;segundo texto
;;****************************************************


ld a,10
ld de,&0000
call els

;;****************************************************
ld h,6
ld l,10
ld iy,textito5		;pone codename
call putletrita
call escenaWait		;segundo texto
;;****************************************************


ld a,10
ld de,&0000
call els

;;****************************************************
ld h,4
ld l,10
ld iy,textito6		;pone titulo de la demo
call putletrita
call escenaWait		;segundo texto
;;****************************************************


ld a,10
ld de,&0000
call els


;;****************************************************
ld h,0
ld l,1
ld iy,textito7		;pone AL PRINCIPIO
call putletrita
call escenaWait		
;;****************************************************

ld a,10
ld de,&0000
call els

;;****************************************************
ld h,3
ld l,2
ld iy,textito8		;pone SOLO HABIA UN PUNTO
call putletrita
call escenaWait		
;;****************************************************

ld a,10
ld de,&0000
call els

;;****************************************************
ld h,80
ld l,101
ld a,9			;el PUNTAZO
call putpixel
ld h,80
ld l,102
ld a,9			;THE JUMPING DOT (TM)
call putpixel
call escenaWait		
;;****************************************************


ld a,10
ld de,&0000
call els


;;****************************************************
ld h,0
ld l,15
ld iy,textito9		;pone Y LO PODIAMOS MOVER
call putletrita
call saltitos		;Y ENCIMA SALTA!!!
;;****************************************************



;;****************************************************
call black
ld a,0
call fillscreen1

ld hl,palLogo+&f
call loadpal
call escenaStarfi	 ;; la escena del starfield de los webetes!!!
;;****************************************************

ld hl,&0000		;color del fillscreen
call fillscreenS


;;****************************************************

ld hl,palTexto+&f
call loadpal

ld h,0
ld l,7
ld iy,textito10		;pone QUEMADOS....
call putletrita

;; 	AKI ESTA EL BUG DE LA MUERTE
nop
nop
nop

ld h,0
ld l,11
ld iy,textito11		;pone QUEMADOS....
call putletrita

call escenaWait		
call escenaWait		
call escenaWait		
call escenaWait		

;ld a,10
;ld de,&0000
;call els



;;****************************************************
ld hl,&0000		;color del fillscreen
call fillscreenS

ld hl,palLogo+&f
call loadpal
call escena3d1			;el cubitu



ld a,0
call fillscreen1
call escena3d2			;la esfera


ld a,&ff
call fillscreen1
call banco02

ld l,0
ld h,0
ld de,dotu
call putsprite
call escenatunel

ld l,0
ld h,79
ld de,uptu
call putsprite
call escenatunel


ld l,99
ld h,0
ld de,letu
call putsprite
call escenatunel


ld l,99
ld h,79
ld de,ritu
call putsprite
call escenatunel


call banco03
call black
call copyscreen01	;copio el vortex desde la memoria a la vram
call whiteborder



call escenavortex
call escenavortex2
call escenavortex
call escenavortex2

ld hl,&0000		;color del fillscreen
call fillscreenS

;call black
;ld a,0				;;emmm OJO, SI DESCOMENTO ESTO, PETA POR ALGUNA RAZON OSCURA DEL SUBMUNDO
;call fillscreen1
;call vsync_check


;; this is da shit
ld hl,paletasprites+&f
call loadpal 

call escenacurva1

ld hl,&0000		;color del fillscreen
call fillscreenS

call escenacurva2

ld hl,&0000		;color del fillscreen
call fillscreenS

call escenacurva3

ld hl,&0000		;color del fillscreen
call fillscreenS
;; (el tick manual que habia aqui sobra: fillscreenS ya alimenta al
;; reproductor entre bloque y bloque - ver fillscreen22.inc)



;ld a,0
;call fillscreen1

;;******************************************


; NO DESCOMENTAR HASTA QUE EL CABRONASO DEL SILENCI HAGA QUE FUNSIONE!
ld hl,palFuego+&f
call loadpal

;; (el tick manual que habia aqui sobra: fillscreenS ya alimenta al
;; reproductor - ver fillscreen22.inc)
ld h,0
ld l,2
ld iy,textito12		;pone QUEMADOS....
call putletrita

ld hl,seconds
ld (hl),&ed 	;TIEMPO QUE DURA EL FUEGO
call carandoms ;esto es el fuego de los cojones   

ld hl,palTexto+&f
call loadpal


ld hl,&0000		;color del fillscreen
call fillscreenS

ld h,0
ld l,12
ld iy,credits1		;pone los supercreditos
call putletrita
call escenaWait		

ld hl,&0000		;color del fillscreen
call fillscreenS

ld h,0
ld l,12
ld iy,credits2		;pone los supercreditos
call putletrita
call escenaWait		

ld hl,&0000		;color del fillscreen
call fillscreenS

ld h,0
ld l,12
ld iy,credits3		;pone los supercreditos
call putletrita
call escenaWait		

ld hl,&0000		;color del fillscreen
call fillscreenS

ld h,0
ld l,10
ld iy,credits4		;pone los supercreditos
call putletrita
call escenaWait		

call black 
call banco01
call copyscreen01
ld hl,paletagfx+&f
call loadpal
call escenaWait
call escenaWait

call black 
call banco00
call copyscreen01
ld hl,paletagfx2+&f
call loadpal
call escenaWait
call escenaWait


ld h,0
ld l,3
ld iy,greets1		;pone los supercreditos
call putletrita
call escenaWait		
call escenaWait		
call escenaWait		

call copyscreen01


ld h,0
ld l,3
ld iy,greets2		;pone los supercreditos
call putletrita
call escenaWait		
call escenaWait		
call escenaWait		

call copyscreen01

ld h,0
ld l,3
ld iy,greets3		;pone los supercreditos
call putletrita
call escenaWait		
call escenaWait		
call escenaWait		

call copyscreen01


ld h,0
ld l,3
ld iy,greets4		;pone los supercreditos
call putletrita
call escenaWait		
call escenaWait		
call escenaWait		

call copyscreen01


ld h,0
ld l,5
ld iy,alamierda		;pone los supercreditos
call putletrita
call escenaWait		
call escenaWait		

ld h,0
ld l,7
ld iy,alamierdamas		;pone los supercreditos
call putletrita
call escenaWait

call codplay+6
.final
call escenaWait		
jr final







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

.gfx2
defb "GFX2.BIN"


.uptunnel		;las partes del tunnel
defb "UPTU.BIN"
.dotunnel
defb "DOTU.BIN"
.letunnel
defb "LETU.BIN"
.ritunnel
defb "RITU.BIN"

.drumu
defb "DRUMU.BIN"

.vortex
defb "VORTEX.BIN"

;; ************** aki van las funciones **********************
read "includes/black.inc"		;pasar a negro la paleta
read "includes/modo0.inc"		;pasa a modo 0
read "includes/vbank.inc"		;seleccion de banco de memoria de video
read "includes/loadpal.inc"		;setea una paleta que esta en HL+&f (al final de la paleta)
read "includes/whiteborder.inc"		;parida para poner el borde en blanco
read "includes/starfield.inc"		;funciones del superduperstarfield
read "includes/putpixel.inc"		;funcion del putpixel
read "includes/vsync_check.inc"		;el vsync
read "includes/putletrita2.inc"		;uououo con esto puedo escribir flames a to dios
read "includes/putsprite.inc"		;lo de poner un spite en pantalla
read "includes/fillscreen22.inc"		;rellena las pantallas 0,1 con el color 0, y copia pantallas tambien
read "includes/putspritealpha.inc"	;como el putsprite pero lento de cojones, con alpha
read "includes/memory.inc"		;para controlar los bancos de memoria
read "includes/els.inc"			;superrutina de borrado de lineas


;; ************** TEXTOS DE PRUEBA (faltan dos dias, ya no son de prueba)****
;;enter = &15
;;defb "i can write",&7b,&7c,&7d,&7e		;son {=.  |=, }=dos puntos
;;defb &60	;esto acaba el texto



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
defb "first  step"
defb &60	;esto acaba el texto

.textito7
defb "at the beginning",&7b,&7b,&7b
defb &60	;esto acaba el texto

.textito8
defb "only existed",&15
defb "     a single dot"
defb &60	;esto acaba el texto

.textito9
defb "  and his name was",&15
;defb &15
defb "  the bouncing dot"     
defb &60

.textito10
defb "then we joined some",&15,&15
defb " of those nice dots",&15
defb &60

.textito11
defb "  and we got some",&15,&15
defb "  impressive stuff",&15
defb &60
;;nota no poner un &15 y despues un &60

.textito12
defb "     aijoooo",&7b,&7b,&7b,&15
defb "     aijoooo",&7b,&7b,&7b,&15
defb &60

.credits1
defb "       code",&15,&15
defb "     madgoblin",&15
defb "      silenci",&15
defb &60

.credits2
defb "       music",&15,&15
defb "      silenci",&15
defb &60

.credits3
defb "      graphics",&15,&15
defb "       drumu",&15
defb &60

.credits4
defb "  additional code",&15
defb "    and support",&15,&15
defb "     astharoth",&15
defb "      xphere",&15
defb "       sole",&15
defb &60

.greets1
defb "greetings",&7b,&7b,&7b,&15,&15
defb "spontz",&15
defb "ppg",&15
defb "tlotb",&15
defb "fuzzion",&15
defb "three pixels",&15
defb &60


.greets2
defb "greetings",&7b,&7b,&7b,&15,&15
defb "xplsv",&15
defb "rgba",&15
defb "tpm",&15
defb "tdr",&15
defb "collapse",&15
defb &60


.greets3
defb "respect",&7b,&7b,&7b,&15,&15
defb "dirty minds",&15
defb "mfx",&15
defb "farbrausch",&15
defb "kewlers",&15
defb "future crew",&15
defb &60


.greets4
defb "we love",&7b,&7b,&7b,&15,&15
defb "amb",&15
defb "merlucin",&15
defb "sardu",&15
defb "sole",&15
defb "zonan members",&15
defb &60


.alamierda
defb "    the end",&15
defb &60

.alamierdamas
defb "  zona neutra",&15
defb &60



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
DB	&54,&5c,&4c,&4c,&4e,&4a,&4a,&4b,&4b,&4b,&54,&54,&54,&54,&54,&54,&54

.paletadeloscojones
DB	&4b,&54,&54,&4c,&54,&54,&54,&54,&54,&5c,&54,&4e,&54,&54,&54,&54,&54

.paletasprites
DB	&4b,&54,&54,&4c,&55,&5b,&5a,&4a,&54,&5c,&54,&4e,&54,&54,&54,&54,&54

.tunel1
defb    &4b,&54,&54,&4b,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54

.tunel2
defb    &54,&4b,&54,&4b,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54

.tunel3
defb    &54,&54,&4b,&4b,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54

.paletagfx
DB	&54,&5b,&40,&4b,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54

.paletagfx2
defb	&4b,&40,&47,&43,&54,&46,&42,&56,&5c,&4f,&58,&59,&44,&5f,&4e,&57,&40

;; **************** ESCENAS DE LOS COJONES  *********************

read "scenes/escena0.sce"
read "scenes/escenawait.sce"

read "scenes/escenastarfi.sce"


read "scenes/escenacurva1.sce"
read "scenes/escenacurva2.sce"
read "scenes/escenacurva3.sce"

read "scenes/escena3d1.sce"
read "scenes/escena3d2.sce"


read "scenes/escenavortex.sce"
read "scenes/escenavortex2.sce"
read "scenes/saltitos.sce"
read "scenes/escenafire.sce"
read "scenes/escenatunel.sce"

;;read "scenes/escenasync.sce"


;; **************** TABLAS Y DEMAS ******************************

nop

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


.sprite2
defb &00,&00,&04,&04,&04,&04,&00,&00
defb &00,&04,&04,&04,&04,&04,&04,&00
defb &04,&04,&05,&05,&04,&04,&04,&04
defb &04,&04,&05,&05,&04,&04,&04,&04
defb &04,&04,&04,&04,&04,&04,&04,&09
defb &04,&04,&04,&04,&04,&04,&04,&09
defb &00,&04,&04,&04,&04,&04,&09,&00
defb &00,&00,&04,&09,&09,&09,&00,&00

.sprite3
defb &00,&00,&06,&06,&06,&06,&00,&00
defb &00,&06,&06,&06,&06,&06,&06,&00
defb &06,&06,&07,&07,&06,&06,&06,&06
defb &06,&06,&07,&07,&06,&06,&06,&06
defb &06,&06,&06,&06,&06,&06,&06,&09
defb &06,&06,&06,&06,&06,&06,&06,&09
defb &00,&06,&06,&06,&06,&06,&09,&00
defb &00,&00,&06,&09,&09,&09,&00,&00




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

.curva2
defb 80,129
defb 82,129
defb 84,128
defb 86,126
defb 88,124
defb 89,121
defb 91,118
defb 92,114
defb 93,110
defb 94,106
defb 94,102
defb 94,98
defb 94,93
defb 94,89
defb 93,85
defb 92,82
defb 91,78
defb 89,76
defb 87,73
defb 85,71
defb 83,70
defb 81,70
defb 79,70
defb 77,70
defb 75,71
defb 73,73
defb 71,76
defb 69,79
defb 68,82
defb 67,85
defb 66,89
defb 65,94
defb 65,98
defb 65,102
defb 65,106
defb 65,111
defb 66,114
defb 67,118
defb 69,121
defb 70,124
defb 72,126
defb 74,128
defb 76,129
defb 78,129
defb 80,129
defb 82,129

.curva3
defb 80,100
defb 84,108
defb 88,116
defb 92,124
defb 96,130
defb 99,135
defb 102,138
defb 105,139
defb 107,139
defb 108,137
defb 109,133
defb 109,127
defb 109,120
defb 108,113
defb 107,104
defb 104,96
defb 102,87
defb 99,79
defb 95,72
defb 91,67
defb 87,63
defb 83,60
defb 79,60
defb 74,61
defb 70,64
defb 66,69
defb 63,75
defb 59,82
defb 56,90
defb 54,99
defb 52,107
defb 50,116
defb 50,123
defb 50,129
defb 50,134
defb 51,138
defb 53,139
defb 55,139
defb 58,137
defb 61,133
defb 65,128
defb 68,121
defb 73,113
defb 77,105
defb 81,96
defb 85,88
defb 90,80
defb 93,73
defb 97,67
defb 100,63
defb 103,60
defb 106,60
defb 108,61
defb 109,64
defb 109,68
defb 109,74
defb 109,81
defb 108,89
defb 106,98
defb 104,107
defb 101,115
defb 97,122
defb 94,129
defb 90,134
defb 86,138
defb 81,139
defb 77,139
defb 73,137
defb 69,134
defb 65,128
defb 61,122
defb 58,114
defb 55,106
defb 53,97
defb 51,89
defb 50,81
defb 50,73
defb 50,68
defb 50,63
defb 52,60
defb 54,60
defb 56,60
defb 59,63
defb 62,68
defb 66,74
defb 70,81
defb 74,89
defb 78,97
defb 83,106
defb 87,114
defb 91,122




;;END OF FILE

pixelin:

defb 80,100
defb 80,101

defb 80,94
defb 80,95

defb 80,92
defb 80,93

defb 80,91
defb 80,92

defb 80,92
defb 80,93

defb 80,94
defb 80,95

defb 80,100
defb 80,101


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

objeto3d2:

defb 80,148
defb 77,137
defb 71,138
defb 66,140
defb 64,142
defb 67,144
defb 74,145
defb 82,146
defb 90,144
defb 94,143
defb 94,140
defb 91,139
defb 84,137
defb 76,120
defb 65,121
defb 56,122
defb 53,124
defb 57,127
defb 68,128
defb 84,128
defb 99,127
defb 105,125
defb 105,123
defb 98,121
defb 88,120
defb 76,100
defb 63,100
defb 53,100
defb 48,100
defb 52,100
defb 66,100
defb 85,100
defb 102,100
defb 110,100
defb 108,100
defb 100,100
defb 89,100
defb 76,79
defb 65,78
defb 56,77
defb 53,75
defb 57,72
defb 68,71
defb 84,71
defb 99,72
defb 105,74
defb 105,76
defb 98,78
defb 88,79
defb 77,62
defb 71,61
defb 66,59
defb 64,57
defb 67,55
defb 74,54
defb 82,53
defb 90,55
defb 94,56
defb 94,59
defb 91,60
defb 84,62
defb 80,51
;;NEXT FRAME
defb 80,148
defb 75,137
defb 69,139
defb 65,140
defb 65,143
defb 69,145
defb 76,146
defb 85,145
defb 91,144
defb 94,142
defb 93,140
defb 89,138
defb 82,137
defb 73,120
defb 62,121
defb 55,123
defb 53,125
defb 59,127
defb 73,129
defb 89,128
defb 101,126
defb 106,124
defb 103,122
defb 95,121
defb 84,120
defb 72,100
defb 60,100
defb 51,100
defb 49,100
defb 56,100
defb 72,100
defb 91,100
defb 105,100
defb 110,100
defb 106,100
defb 97,100
defb 85,100
defb 73,79
defb 62,78
defb 55,76
defb 53,74
defb 59,72
defb 73,70
defb 89,71
defb 101,73
defb 106,75
defb 103,77
defb 95,78
defb 84,79
defb 75,62
defb 69,60
defb 65,59
defb 65,56
defb 69,54
defb 76,53
defb 85,54
defb 91,55
defb 94,57
defb 93,59
defb 89,61
defb 82,62
defb 80,51
;;NEXT FRAME
defb 80,148
defb 73,138
defb 68,139
defb 65,141
defb 66,143
defb 71,145
defb 79,146
defb 87,145
defb 93,143
defb 94,141
defb 92,139
defb 87,138
defb 80,137
defb 69,120
defb 59,122
defb 54,124
defb 54,126
defb 63,128
defb 78,129
defb 93,128
defb 103,126
defb 105,123
defb 101,121
defb 92,120
defb 81,120
defb 68,100
defb 57,100
defb 50,100
defb 50,100
defb 60,100
defb 78,100
defb 96,100
defb 107,100
defb 109,100
defb 103,100
defb 93,100
defb 81,100
defb 69,79
defb 59,77
defb 54,75
defb 54,73
defb 63,71
defb 78,70
defb 93,71
defb 103,73
defb 105,76
defb 101,78
defb 92,79
defb 81,79
defb 73,61
defb 68,60
defb 65,58
defb 66,56
defb 71,54
defb 79,53
defb 87,54
defb 93,56
defb 94,58
defb 92,60
defb 87,61
defb 80,62
defb 80,51
;;NEXT FRAME
defb 80,148
defb 71,138
defb 66,140
defb 65,142
defb 67,144
defb 73,146
defb 81,146
defb 89,145
defb 93,142
defb 94,140
defb 91,138
defb 85,137
defb 78,137
defb 66,121
defb 57,122
defb 53,124
defb 56,127
defb 67,128
defb 83,129
defb 97,127
defb 104,125
defb 104,123
defb 98,121
defb 88,120
defb 77,120
defb 64,100
defb 54,100
defb 49,100
defb 52,100
defb 65,100
defb 84,100
defb 100,100
defb 108,100
defb 108,100
defb 100,100
defb 89,100
defb 77,100
defb 66,78
defb 57,77
defb 53,75
defb 56,72
defb 67,71
defb 83,70
defb 97,72
defb 104,74
defb 104,76
defb 98,78
defb 88,79
defb 77,79
defb 71,61
defb 66,59
defb 65,57
defb 67,55
defb 73,53
defb 81,53
defb 89,54
defb 93,57
defb 94,59
defb 91,61
defb 85,62
defb 78,62
defb 80,51
;;NEXT FRAME
defb 80,148
defb 70,138
defb 66,140
defb 65,143
defb 69,145
defb 76,146
defb 84,146
defb 91,144
defb 94,142
defb 93,140
defb 89,138
defb 83,137
defb 76,137
defb 63,121
defb 56,123
defb 54,125
defb 59,127
defb 72,129
defb 88,128
defb 100,127
defb 105,124
defb 102,122
defb 95,121
defb 85,120
defb 73,120
defb 61,100
defb 52,100
defb 49,100
defb 56,100
defb 71,100
defb 90,100
defb 104,100
defb 109,100
defb 105,100
defb 97,100
defb 85,100
defb 73,100
defb 63,78
defb 56,76
defb 54,74
defb 59,72
defb 72,70
defb 88,71
defb 100,72
defb 105,75
defb 102,77
defb 95,78
defb 85,79
defb 73,79
defb 70,61
defb 66,59
defb 65,56
defb 69,54
defb 76,53
defb 84,53
defb 91,55
defb 94,57
defb 93,59
defb 89,61
defb 83,62
defb 76,62
defb 80,51
;;NEXT FRAME
defb 80,148
defb 68,139
defb 65,141
defb 66,143
defb 71,145
defb 78,146
defb 87,145
defb 92,143
defb 94,141
defb 92,139
defb 87,138
defb 80,137
defb 74,138
defb 61,122
defb 55,124
defb 55,126
defb 63,128
defb 78,129
defb 93,128
defb 102,126
defb 104,123
defb 100,121
defb 91,120
defb 81,120
defb 70,120
defb 58,100
defb 51,100
defb 51,100
defb 60,100
defb 77,100
defb 95,100
defb 106,100
defb 108,100
defb 103,100
defb 93,100
defb 81,100
defb 69,100
defb 61,77
defb 55,75
defb 55,73
defb 63,71
defb 78,70
defb 93,71
defb 102,73
defb 104,76
defb 100,78
defb 91,79
defb 81,79
defb 70,79
defb 68,60
defb 65,58
defb 66,56
defb 71,54
defb 78,53
defb 87,54
defb 92,56
defb 94,58
defb 92,60
defb 87,61
defb 80,62
defb 74,61
defb 80,51
;;NEXT FRAME
defb 80,148
defb 67,140
defb 65,142
defb 67,144
defb 73,146
defb 81,146
defb 89,145
defb 93,143
defb 93,140
defb 90,138
defb 85,137
defb 78,137
defb 72,138
defb 58,122
defb 54,124
defb 57,127
defb 68,129
defb 83,129
defb 97,128
defb 104,125
defb 103,123
defb 97,121
defb 88,120
defb 77,120
defb 67,120
defb 55,100
defb 50,100
defb 53,100
defb 65,100
defb 84,100
defb 100,100
defb 108,100
defb 107,100
defb 100,100
defb 89,100
defb 77,100
defb 65,100
defb 58,77
defb 54,75
defb 57,72
defb 68,70
defb 83,70
defb 97,71
defb 104,74
defb 103,76
defb 97,78
defb 88,79
defb 77,79
defb 67,79
defb 67,59
defb 65,57
defb 67,55
defb 73,53
defb 81,53
defb 89,54
defb 93,56
defb 93,59
defb 90,61
defb 85,62
defb 78,62
defb 72,61
defb 80,51
;;NEXT FRAME
defb 80,148
defb 66,140
defb 66,143
defb 69,145
defb 76,146
defb 84,146
defb 91,144
defb 93,142
defb 92,140
defb 88,138
defb 82,137
defb 76,137
defb 70,138
defb 57,123
defb 55,125
defb 60,127
defb 73,129
defb 88,129
defb 100,127
defb 104,124
defb 101,122
defb 94,121
defb 84,120
defb 73,120
defb 64,121
defb 53,100
defb 51,100
defb 57,100
defb 71,100
defb 90,100
defb 103,100
defb 108,100
defb 105,100
defb 96,100
defb 85,100
defb 73,100
defb 62,100
defb 57,76
defb 55,74
defb 60,72
defb 73,70
defb 88,70
defb 100,72
defb 104,75
defb 101,77
defb 94,78
defb 84,79
defb 73,79
defb 64,78
defb 66,59
defb 66,56
defb 69,54
defb 76,53
defb 84,53
defb 91,55
defb 93,57
defb 92,59
defb 88,61
defb 82,62
defb 76,62
defb 70,61
defb 80,51
;;NEXT FRAME
defb 80,148
defb 66,141
defb 66,143
defb 71,145
defb 79,146
defb 87,145
defb 92,144
defb 94,141
defb 91,139
defb 86,138
defb 80,137
defb 74,137
defb 68,139
defb 55,123
defb 56,126
defb 64,128
defb 78,129
defb 93,128
defb 102,126
defb 104,124
defb 99,122
defb 91,120
defb 80,120
defb 70,120
defb 61,121
defb 52,100
defb 52,100
defb 61,100
defb 78,100
defb 95,100
defb 106,100
defb 108,100
defb 102,100
defb 92,100
defb 81,100
defb 69,100
defb 58,100
defb 55,76
defb 56,73
defb 64,71
defb 78,70
defb 93,71
defb 102,73
defb 104,75
defb 99,77
defb 91,79
defb 80,79
defb 70,79
defb 61,78
defb 66,58
defb 66,56
defb 71,54
defb 79,53
defb 87,54
defb 92,55
defb 94,58
defb 91,60
defb 86,61
defb 80,62
defb 74,62
defb 68,60
defb 80,51
;;NEXT FRAME
;;END OF FILE
