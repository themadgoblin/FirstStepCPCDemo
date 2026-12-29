;; DEMO OF THE DEATH EX-SLIDESHOW DE LA MUERTE
;; BY MADGOBLIN / ZON@ NEUTR@
;; version 0.1 carga player, musica y comienza a sonar!!!!
;; version 0.2 ahora tb cargo un gfx en 4000, y esta mas limpio el tema de direcciones de memoria
;; version 0.3 ya hay funcion de cambio de paleta, y el beatcounter va + o - xD
;; version 0.31 parece que va CON ints si se parchea el vector de interrupciones
;; version 0.32 las funciones tipo putpixel ahora se cargan desde archivos aparte con
;;		extension inc

;; memory management
.codplay equ &8000
.muzak   equ &9000
.maincode equ &A000
.gfx1mem  equ &4000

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
ld b,&8		;; El nombre del archivo es de 11 chars asi que es &B
ld hl,playermus
ld de,0
call cas_in_open
ld hl,codplay 		;donde lo cargo
call cas_in_direct
call cas_in_close

;; cargo la musica
ld b,&A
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



;;call black	;paso a negro la paleta

call modo0
ld hl,palgfx1+&f
call loadpal
call whiteborder
call videobank0


;; inicializo la musica
ld DE,muzak
call codplay


;; espero al vsync
.vsync_check
ld b,&f5			
in a,(c)			
rra				
jr nc,vsync_check

call codplay+3		;suena!

ld hl,vportc		;que canal quiero usar para los beats?
ld a,&F			;paso a A=F, F es el pico de volumen
			;ojo con las putas canciones cabronas que alteran
			;el puto sonido
cp (hl)			;comparo el volumen del canal a (hl) con A
jr z,beat1		;en teoria el cmp si son distintos devuelve 1

call black
jr vsync_check
ret

.beat1
;;******** añade 1 al beat counter ********

;ld a,(beatcount)
;inc a
;ld (beatcount),a

ld hl,palgfx1+&f
call loadpal



jr vsync_check

;; ************** aki van las funciones **********************
read "black.inc"		;pasar a negro la paleta
read "modo0.inc"		;pasa a modo 0
read "vbank.inc"		;seleccion de banco de memoria de video
read "loadpal.inc"		;setea una paleta que esta en HL+&f (al final de la paleta)
read "whiteborder.inc"		;parida para poner el borde en blanco


;;************** NOMBRES DE LOS ARCHIVOS *******************

.playermus
defb "PLAY.BIN"
.musica
defb "KILLER.BIN"
.gfx1
defb "GFX1.BIN"

;; *************** VARIABLES DEL ENGENDRO *********************

.beatcount
defb 0

;; *************** PALETAS DE LOS GFX *************************
.palgfx1

DB	&54,&40,&4b,&4b,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54