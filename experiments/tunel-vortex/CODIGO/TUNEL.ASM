;;son las 3 y 28 de la madrugada, en un momento de lucidez en el lavabo, he entendido
;; como hacer este efecto de la muerte, si me sale, sere la polla, O MAS!

run tunnel

org  &8000
tunnel:
di


.tunnelLOOP

	call vsync_check
	ld hl,frame1+&f
	call loadpal

	call vsync_check
	ld hl,frame2+&f
	call loadpal

	call vsync_check
	ld hl,frame3+&f
	call loadpal

jr tunnelLOOP

ret





read "vsync_check.inc"
read "loadpal.inc"


.frame1
defb &42,&54,&54,&42,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54

.frame2
defb &54,&42,&54,&42,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54

.frame3
defb &54,&54,&42,&42,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54,&54

