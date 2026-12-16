;-------------------------------------------------------------------
;	Samus crouching: new lower half (legs) tiles
;-------------------------------------------------------------------
; Three 8x8 tiles that make up the leg row of the crouching pose, drawn in the style of the jumping legs ($22 knee up, $07 knee down, $08 front foot). They go in tile slots $5B, $5D and $6D, which are blank in every Samus tile page.
; The suitless pages get the same tiles for now (they are shown with the suitless palette).
; This has to be included AFTER the graphics files, otherwise they overwrite it.

; (!CrouchTileA/B/C are defined in code/gameplay/crouch.asm)

macro crouchtiles(bank,pageoffset)
	%org($8000+<pageoffset>+!CrouchTileA*16,<bank>)
	db $3B,$3D,$1E,$1F,$0F,$0E,$76,$80,$17,$1B,$0C,$0E,$06,$3C,$FC,$7C
	%org($8000+<pageoffset>+!CrouchTileB*16,<bank>)
	db $F8,$F4,$EE,$1F,$1E,$0D,$07,$07,$F0,$E0,$08,$0C,$05,$02,$01,$06
	%org($8000+<pageoffset>+!CrouchTileC*16,<bank>)
	db $00,$00,$00,$C0,$F0,$E8,$EC,$84,$00,$00,$00,$30,$78,$FC,$9E,$0E
endmacro

; gfx01 (bank 16): suit = page 2, suitless = page 3
%crouchtiles(16,$2000)
%crouchtiles(16,$3000)
; gfx03 (bank 18): suit = page 0, suitless = page 1
%crouchtiles(18,$0000)
%crouchtiles(18,$1000)
; gfx04 (bank 19): suit = page 2, suitless = page 3
%crouchtiles(19,$2000)
%crouchtiles(19,$3000)
; gfx06 (bank 21): suit = page 0, suitless = page 1
%crouchtiles(21,$0000)
%crouchtiles(21,$1000)
; gfx07 (bank 22): suit = page 2, suitless = page 3
%crouchtiles(22,$2000)
%crouchtiles(22,$3000)
