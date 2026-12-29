.vsync_check
			;; VSYNC CHECK
ld b,&f5			
in a,(c)			
rra				
jr nc,vsync_check
ret
