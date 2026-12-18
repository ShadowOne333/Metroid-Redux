;-------------------------------------
;	Samus crouching
;-------------------------------------
; Step 1: the crouching frame (sprite). A custom frame id ($70) gets its frame data from the RAM-executed code region instead of the per-bank frame tables, because those tables have no room left.

!CrouchFrame = $70
!CrouchTileA = $5B	; Leg tiles of the crouch pose (see code/gfx/crouch_gfx.asm)
!CrouchTileB = $5D
!CrouchTileC = $6D

; The object drawing routine ($DE4A) looks a frame up with:
;   lda $0303,x : asl : tax : lda $860B,x : sta $00 : lda $860C,x : sta $01   ($DE6F-$DE7D)
; Replace that with a jump to FrameLookupHook, which does the same for normal frames, and points $00/$01 at CrouchFrameData for the crouch frame. It then continues at $DE7E.
%org($DE6F,15)	; 0x3DE7F
	jmp FrameLookupHook
	nop #11		; (leftover original bytes, never executed)

; Lives in the RAM-executed code region (bank $0E, copied to $7Fxx), after BallAnimHook
%org($9A90,14)	; 0x39AA0
base $7F90
FrameLookupHook:
	lda $0303,x
	cmp #!CrouchFrame
	bcs .Custom
	asl a
	tax
	lda $860B,x
	sta $00
	lda $860C,x
	sta $01
	jmp $DE7E
.Custom:
	lda.b #(CrouchFrameData&$FF)
	sta $00
	lda.b #(CrouchFrameData>>8)
	sta $01
	jmp $DE7E

CrouchFrameData:
; Upper body: the standing frame's head ($0E,$0D), chest ($1E,$1D) and arm cannon ($17) tiles, one tile row lower than when standing (so 3 tiles tall in total), plus the new leg row ($5B,$5D,$6D).
; (Tile order is mirrored on purpose: frames are stored facing left and flipped by the flag byte, like the others.)
; Placement index 0, slots are (y,x) = (-16,-8) (-16,0) (-8,-16) (-8,-8) (-8,0) (0,-8) (0,0) (0,8) (8,-8) (8,0) (8,8) (-8,-12)
	db $40,$0B,$04			; flags, y radius (3 tiles tall), x radius
	db $FC,$FC,$00			; draw everything 4 px higher: Samus's center is 4 px lower than when standing
	db $FE,$FE,$FE			; skip the top row and the left arm slot
	db $FD,$20			; attribute for the head and chest
	db $0E,$0D			; head (slots 3-4, y=-8)
	db $1E,$1D			; chest (slots 5-6, y=0)
	db $FE				; skip slot 7
	db $FD,$60			; attribute for the legs and the arm cannon
	db !CrouchTileA,!CrouchTileB,!CrouchTileC	; legs (slots 8-10, y=8)
	db $FC,$08,$00			; the arm cannon slot is one tile row too high for this pose: move it down 8 px
	db $17				; arm cannon (slot 11)
	db $FF
base off


;-------------------------------------
; Step 2: the crouching state
;-------------------------------------
; The logic is the macro below: one copy per level bank at $A862 (free space left by the Mother patch).
!BankCodeAddress = $A862
!Crouching = $756B	; SaveFiles.Crouching (a plain number, so the namespaces below can use it)
assert SaveFiles.Crouching == !Crouching
!CrouchHold = $756C	; SaveFiles.CrouchHold
assert SaveFiles.CrouchHold == !CrouchHold

macro crouchbank(bank,ns)
	%org(!BankCodeAddress,<bank>)
	namespace <ns>

;-------------------------------------
;	Samus crouching: code that lives in the level banks
;-------------------------------------
; Included once per level bank (1-5) at the same address, each time inside its own namespace. Samus's code is in the fixed bank, which has no room, and only one level bank is ever mapped at a time, so every level bank carries an identical copy.
;
; State: SaveFiles.Crouching (!Crouching below)
;   0 = not crouching
;   2 = just started crouching, Samus's center has not been lowered yet
;   1 = crouching (center lowered by 4 px so her feet stay on the floor, 3 tiles tall)
; Crouching only happens on the ground. In the air (falling, bouncing) she goes straight between standing and the morph ball. Getting hit stands her up (see HitHook).
; !CrouchHold counts how many frames Left/Right has been held after she turned around while crouching.
!CrouchHoldFrames = 10		; Holding a direction this long (after turning) makes her stand up and walk

StandHook:
; Replaces the "standing" routine in Samus's action table
	lda !Crouching
	bne .Crouched
	jmp $CC36			; Original standing routine

.Crouched:
	cmp #$02
	bne .Shifted
	jsr LowerCenter			; Lower the center by 4 px
	lda #$01
	sta !Crouching

.Shifted:
	lda $12
	and #$08
	bne .StandUp
	lda $12
	bmi .StandUp			; Jump (A) pressed
	lda $12
	and #$04
	beq .NotDown
	lda $6878			; Down again: morph ball, but only if Samus has it
	and #$10			; (Maru Mari)
	beq .NotDown
	jsr RaiseCenter			; Back up 4 px, the morph code expects the standing center
	lda #$00
	sta !Crouching
	lda #$03
	sta $0300
	jmp $D0B5			; Original "start morph ball" routine

.NotDown:
	lda $14				; Left/Right: tapping the opposite direction only turns her around.
	and #$03			; Pressing the direction she is facing, or holding one, makes her stand up and walk.
	beq .Released
	lda $12
	and #$03
	beq .Held			; (already held, not a new press)
	lda $14
	and #$03
	jsr $E1E1			; 0 = right, 1 = left
	cmp #$02
	bcs .Held
	cmp $4D
	beq .Walk			; Pressed the direction she is already facing: walk
	sta $4D				; Otherwise turn around and stay crouched
	lda #$00
	sta !CrouchHold
	beq .Shoot
.Held:
	inc !CrouchHold
	lda !CrouchHold
	cmp #!CrouchHoldFrames
	bcc .Shoot
.Walk:
	jsr $E7A2			; Room to stand up? (otherwise stay crouched)
	bcc .Shoot
	jsr RaiseCenter
	lda #$00
	sta !Crouching
	sta !CrouchHold
	jmp $CC36			; The standing routine takes it from here (starts walking)
.Released:
	lda #$00
	sta !CrouchHold
.Shoot:
	lda $12				; B: shoot (same check the standing routine makes)
	ora $16
	asl a
	bpl .NoFire
	jsr $D1EE
.NoFire:
	lda #$70			; Show the crouching frame
	sta $0303
	jmp $CD70			; Rest of the usual animation/drawing routine, without stepping the animation

.StandUp:
	jsr $E7A2			; Is there room above for her to stand? (carry set = yes)
	bcc .NotDown
	jsr RaiseCenter
	lda #$00
	sta !Crouching
	jsr $CF81			; Standing animation (not the aim-up one, even if Up is held)
	sty $0300
	jsr $CF69
	lda #$04
	jmp $CD6D

EnterCrouch:
; Samus was standing and the standing routine picked "morph ball" (Down held): crouch instead, but only on the ground. In the air she goes straight to the morph ball like she always did.
	lda $0314			; Airborne? ($0314 is only non-zero in the air: falling, knocked back...)
	ora $0308
	beq .OnGround
	jmp $D0B5			; (the action is already "morph ball")
.OnGround:
	lda #$00
	sta $0300			; Still "standing"
	sta !CrouchHold
	lda #$02
	sta !Crouching
	rts

UnmorphToCrouch:
; Replaces the JSR $CF55 (back to standing) of the unmorph code: leave the ball into a crouch, but only if the ball was on the ground. A falling or bouncing ball just becomes a standing Samus.
	lda $0314			; Airborne? (the ball falls with $0314 non-zero, resting it is 0)
	ora $0308
	pha
	jsr $CF55
	pla
	bne .InAir
	lda #$00
	sta $0300			; (not the aim-up action, even if Up was used to unmorph)
	sta !CrouchHold
	jsr $CF69
	lda #$02
	sta !Crouching
.InAir:
	rts

LowerCenter:
; Start crouching: center 4 px lower and the 3-tile-tall hitbox, with the ground state reset
	lda #$04
	jsr ShiftY
	lda #$0B			; y radius of the crouching frame
	bne SetGrounded			; (always)

RaiseCenter:
; Stop crouching (on the ground): center back up and the standing hitbox, with the ground state reset
	lda #$FC
	jsr ShiftY
	lda #$0F			; y radius of the standing frames
SetGrounded:
; The hitbox size is normally updated when the frame is drawn, which is after the game's physics ran for this frame. With the old size and the new position the game decided Samus was in the air (a falling state starts:
; $0314/$0312), pulled her down a pixel and, if you crouched and stood quickly enough, sank her into the floor.
; So set the new size right away, and clear the falling state, since she is on the ground.
	sta $0301
	lda #$00
	sta $0314
	sta $0312
	rts

RaiseCenterHit:
; Same as RaiseCenter, but for getting hit: she is knocked back, so the falling state stays as it is
	lda #$FC
	jsr ShiftY
	lda #$0F
	sta $0301
	rts

ShiftY:
; Moves Samus up/down by a signed amount (a), using the same routines the game uses when she unmorphs
	pha
	ldx #$00
	jsr $E8BE
	stx $05
	pla
	sta $04
	jsr $FD8F
	jmp $D638
HitHook:
; Replaces the first instructions of the damage routine (lda $6E : ora $6F), $6E/$6F = damage taken.
; Getting hit makes a crouching Samus stand up again.
	lda $6E
	ora $6F
	beq .NoDamage
	lda !Crouching
	beq .NoDamage
	txa				; (the damage code needs x and y)
	pha
	tya
	pha
	lda !Crouching
	cmp #$01
	bne .NotLowered
	jsr RaiseCenterHit		; Lowered: bring the center back up
.NotLowered:
	lda #$00
	sta !Crouching
	sta !CrouchHold
	pla
	tay
	pla
	tax
.NoDamage:
	lda $6E				; Redo the displaced instructions so the flags are right
	ora $6F
	jmp $CE96

BulletYOffset:
; Replaces: lda #$FA : sta $04 (vertical offset, relative to Samus's center, where a horizontal shot appears).
; Crouching, the cannon is lower relative to the center, so the shot has to come out lower too (this is what lets it hit enemies that are only 2 tiles tall). x and y must be left alone, the code that follows needs them.
	lda !Crouching
	beq .Standing
	lda #$FE			; -2 (crouching): the standing cannon is 6 px above the standing center, and this
					; pose has the cannon 8 px lower with the center 4 px lower, so 4 px lower relative to it
	sta $04
	rts
.Standing:
	lda #$FA			; -6 (standing)
	sta $04
	rts
EndBankCode:

	namespace off
endmacro
%crouchbank(1,b1)
%crouchbank(2,b2)
%crouchbank(3,b3)
%crouchbank(4,b4)
%crouchbank(5,b5)

; Samus's action table: action 0 (standing) now goes through StandHook
%org($CC22,15)	; 0x3CC32
	dw b1_StandHook

; Table used right after the standing routine picked its next action: entry 3 (morph ball) now enters a crouch
%org($CC83,15)	; 0x3CC93
	dw b1_EnterCrouch

; Unmorphing: leave the ball into a crouch instead of standing
%org($D110,15)	; 0x3D120
	jsr b1_UnmorphToCrouch

; Where the shot appears: lower while crouching
%org($D24A,15)	; 0x3D25A
	jsr b1_BulletYOffset	; Originally: lda #$FA : sta $04
	nop

; Getting hit: stand up (the damage routine starts here)
%org($CE92,15)	; 0x3CEA2
	jmp b1_HitHook		; Originally: lda $6E : ora $6F
	nop

;-------------------------------------
; Step 3: the leg tiles themselves
;-------------------------------------
; Three 8x8 tiles that make up the leg row of the crouching pose, drawn in the style of the jumping legs ($22 knee up, $07 knee down, $08 front foot). They go in tile slots $5B, $5D and $6D (see !CrouchTileA/B/C above), which are blank in every Samus tile page. The suitless pages get the same tiles for now (they are shown with the suitless palette).
; The tile graphics are in code/gfx/crouch_leg_a.chr, _b.chr and _c.chr (one tile each, so they can be opened and edited with a tile editor). This file is included AFTER the graphics files (see main.asm), otherwise they would overwrite these.

macro crouchtiles(bank,pageoffset)
	%org($8000+<pageoffset>+!CrouchTileA*16,<bank>)
	incbin "code/gfx/crouch_leg_a.chr"
	%org($8000+<pageoffset>+!CrouchTileB*16,<bank>)
	incbin "code/gfx/crouch_leg_b.chr"
	%org($8000+<pageoffset>+!CrouchTileC*16,<bank>)
	incbin "code/gfx/crouch_leg_c.chr"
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
