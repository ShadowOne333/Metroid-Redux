;-------------------------------------
;	Morph Ball changes
;-------------------------------------

; Modify the Break out of "Ball mode" routine
; How high a ceiling above morphball can exist to trigger unmorphing (Morphball ceiling fix)
%org($D0F5,15)	; 0x3D105
	adc #$00	; #$08 -> #$00

; The morph ball only rolls while it is actually moving (D-Pad left/right held, still coasting, or falling).
; The end of SamusRoll used to always run the animation stepper ($CD6D). It now goes through BallAnimHook.
%org($D144,15)	; 0x3D154
	jmp BallAnimHook	; Originally: jmp $CD6D

; Lives in the RAM-executed code region (bank $0E, copied to $7Fxx), next to Walljump
%org($9A60,14)	; 0x39A70
base $7F60
BallAnimHook:
; a = animation delay SamusRoll wants to use (2 = rolling, anything else = a transition animation)
; (a has to reach $CD6D untouched, so it is parked in x while we look at the inputs. $CD6D reloads x itself)
	cmp #$02
	bne .Animate
	tax
	lda Joy1Status		; D-Pad left/right held?
	and #Joy_Left|Joy_Right
	bne .AnimateX
	lda ObjHorzSpeed	; Still coasting horizontally?
	ora ObjVertSpeed	; Falling or rising?
	bne .AnimateX
	lda $0303		; Only freeze once the animation is already showing a ball frame ($1B-$1E),
	sec			; otherwise the first frames after morphing would never get loaded
	sbc #$1B
	cmp #$04
	bcs .AnimateX
		jmp $CD70	; Stationary: do the rest of the routine, but skip the animation step
.AnimateX:
	txa
.Animate:
	jmp $CD6D
base off
