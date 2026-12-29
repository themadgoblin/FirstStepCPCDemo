;;son las 5 00  de la mañana, el tunel ha funcionado! ueueeueueueueueue
;; ahora hago el mas dificil todavia! el vortex, que girara y bajara (espero)


run tunnel

org  &8000
tunnel:
di


.tunnelLOOP
	call wait
	call vsync_check
	call wait
	call vsync_check
	ld hl,frame4+&f
	call loadpal

	call wait
	call vsync_check
	call wait
	call vsync_check
	ld hl,frame3+&f
	call loadpal

	call wait
	call vsync_check
	call wait
	call vsync_check
	ld hl,frame2+&f
	call loadpal

	call wait
	call vsync_check
	call wait
	call vsync_check
	ld hl,frame1+&f
	call loadpal

jr tunnelLOOP

ret


wait:
ld b,&ff
.espera
djnz espera
ret





read "vsync_check.inc"
read "loadpal.inc"


.frame1
defb &4b,&4b,&4b,&4b
defb &4b,&54,&54,&4b
defb &4b,&54,&54,&4b
defb &4b,&4b,&4b,&4b

.frame2
defb &54,&54,&4b,&4b
defb &54,&54,&4b,&4b
defb &4b,&4b,&4b,&4b
defb &4b,&4b,&4b,&4b

.frame3
defb &54,&4b,&4b,&54
defb &4b,&4b,&4b,&4b
defb &4b,&4b,&4b,&4b
defb &54,&4b,&4b,&54

.frame4
defb &4b,&4b,&4b,&4b
defb &4b,&4b,&4b,&4b
defb &4b,&4b,&54,&54
defb &4b,&4b,&54,&54
