;-------------------------------------
; 	Original NES graphics
;-------------------------------------
; Include the original graphics files in different order for Mother
%org($C000,7)	; 0x1C010
	incbin "original_gfx/ogfx01.bin"
	incbin "original_gfx/ogfx02.bin"
	incbin "original_gfx/ogfx03.bin"
	incbin "original_gfx/ogfx04.bin"
	incbin "original_gfx/ogfx05.bin"
	incbin "original_gfx/ogfx06.bin"
	incbin "original_gfx/ogfx07.bin"
	incbin "original_gfx/ogfx08.bin"

%org($9000,8)	; 0x21010
	incbin "original_gfx/ogfx09.bin"
	incbin "original_gfx/ogfx10.bin"
	incbin "original_gfx/ogfx11.bin"
	incbin "original_gfx/ogfx12.bin"
	incbin "original_gfx/ogfx13.bin"
	incbin "original_gfx/ogfx14.bin"



