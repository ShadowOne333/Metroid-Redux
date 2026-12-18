;-------------------------------------
;	Unused left-facing chest/arm cannon tiles
;-------------------------------------
; The logic is the macro below: one copy per level bank (same idea as the crouch code, right after it,
; in the space the Mother patch left free).
!LeftBankCodeAddress = $AA80

macro leftarmbank(bank,ns)
	%org(!LeftBankCodeAddress,<bank>)
	namespace <ns>

;-------------------------------------
;	Unused left-facing chest/arm cannon tiles
;-------------------------------------
; Included once per level bank, each time inside its own namespace (see left_arm_cannon.asm).
;
; The game only has art for Samus's chest/arm cannon aiming one way, and draws it horizontally flipped when she
; faces the other way. The tile set also has hand-drawn versions for the left side that were never used. When
; Samus faces left, every tile in the table below that the game is about to draw flipped is swapped for its
; left-facing tile, drawn unflipped.
;
; To add more tile pairs later, just add "right tile, left tile" pairs to LeftTiles.
;
; Standing still and crouching have no unused left tiles in the tile set (nothing was ever drawn for them), but they
; do have their own forearm tile for each side now, see "Standing and crouching" at the end of this file.
; Their other tiles are still the same for both sides (flipped for facing left): head $0D,$0E, chest $1D,$1E and
; waist $2D,$2E (standing only). The arm cannon $17 and the feet $3B,$3C are already stored facing left and get
; flipped for facing right. To give any of them its own left version, put the left tile in a free slot of every
; Samus tile page (as done for $BE) and add a pair for it to LeftTiles.

LeftArmCannonHook:
; Replaces the "sta $0202,x" that writes a sprite's attribute byte in the object drawing routine ($DF04)
;   a = attribute (bit 6 = horizontal flip)    x = index into sprite RAM (the tile was just written to $0201,x)
; x must be kept. y and a are free to change, the drawing routine does not need them afterwards.
	sta $0202,x			; Displaced instruction
	ldy $4B				; Only Samus (object slot 0)
	bne .Done
	ldy $4D				; Only when she faces left
	beq .Done
	and #$40			; Only tiles that are going to be drawn flipped
	beq .Done
	ldy #$00
.Next:
	lda LeftTiles,y			; End of the table?
	beq .Done
	cmp $0201,x			; Is this the tile we are drawing?
	beq .Swap
	iny
	iny
	bne .Next
.Done:
	rts
.Swap:
	iny
	lda LeftTiles,y			; Use the left-facing tile...
	sta $0201,x
	lda $0202,x			; ...and don't flip it
	eor #$40
	sta $0202,x
	rts

LeftTiles:
; right-facing tile (the one the game flips), left-facing tile (unused until now)
	db $40,$11			; Jump / standing-still chest        (frames 0-3, 15-18)
	db $41,$10
	db $42,$13			; Running chest                      (frame 4)
	db $43,$12
	db $44,$16			; Running chest                      (frame 5)
	db $45,$15
	db $49,$48			; Running and shooting chest + arm   (frames 9-14)
	db $4A,$47
	db $4B,$46
	db $39,$4D			; (front view of Samus, frames 6-7)
	db $1E,$BE			; Standing / crouching forearm, see "Standing and crouching" below
	db $00
EndLeftBankCode:

	namespace off
endmacro
%leftarmbank(1,l1)
%leftarmbank(2,l2)
%leftarmbank(3,l3)
%leftarmbank(4,l4)
%leftarmbank(5,l5)

; The crouch code must not run into this one
assert b1_EndBankCode <= !LeftBankCodeAddress
; and this one must stay inside the free space (up to $AC23)
assert l1_EndLeftBankCode <= $AC23

; In the object drawing routine, where the attribute byte of every sprite is written
%org($DF04,15)	; 0x3DF14
	jsr l1_LeftArmCannonHook	; Originally: sta $0202,x

;-------------------------------------
;	Standing and crouching
;-------------------------------------
; Standing still and crouching have no unused left tiles, but their forearm tile ($1E, the tile between the chest
; and the arm cannon) now has a separate art for each side:
;   facing right: the new art, in $1E itself (only a few pixels differ from the old one)
;   facing left:  the old $1E, kept in the free tile slot $BE (drawn mirrored, because the game draws it flipped
;                 for facing left, so the tile is stored already mirrored: LeftArmCannonHook then draws it unflipped)
; Both the standing frames ($08, $1F-$22) and the crouching frame use $1E, so both get it.
; The power suit pages get the new $1E and the $BE copy; the suitless pages keep their own $1E and just get $BE.
; The tile graphics are one-tile .chr files so they can be opened and edited with a tile editor:
;   code/gfx/stand_forearm_right.chr         power suit, facing right (stored in $1E)
;   code/gfx/stand_forearm_left.chr          power suit, facing left  (stored in $BE)
;   code/gfx/stand_forearm_left_suitless.chr suitless,   facing left  (stored in $BE)
; This file is included AFTER the graphics files (see main.asm),
; otherwise they would overwrite these.

!StandForearm = $1E
!StandForearmLeft = $BE

macro standforearm_suit(bank,pageoffset)
	%org($8000+<pageoffset>+!StandForearm*16,<bank>)
	incbin "code/gfx/stand_forearm_right.chr"		; the new forearm for facing right
	%org($8000+<pageoffset>+!StandForearmLeft*16,<bank>)
	incbin "code/gfx/stand_forearm_left.chr"		; the forearm for facing left
endmacro

macro standforearm_suitless(bank,pageoffset)
	%org($8000+<pageoffset>+!StandForearmLeft*16,<bank>)
	incbin "code/gfx/stand_forearm_left_suitless.chr"	; the forearm for facing left (suitless)
endmacro

; gfx01 (bank 16): suit = page 2, suitless = page 3
%standforearm_suit(16,$2000)
%standforearm_suitless(16,$3000)
; gfx03 (bank 18): suit = page 0, suitless = page 1
%standforearm_suit(18,$0000)
%standforearm_suitless(18,$1000)
; gfx04 (bank 19): suit = page 2, suitless = page 3
%standforearm_suit(19,$2000)
%standforearm_suitless(19,$3000)
; gfx06 (bank 21): suit = page 0, suitless = page 1
%standforearm_suit(21,$0000)
%standforearm_suitless(21,$1000)
; gfx07 (bank 22): suit = page 2, suitless = page 3
%standforearm_suit(22,$2000)
%standforearm_suitless(22,$3000)
