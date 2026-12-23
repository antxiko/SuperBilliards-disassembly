; ==========================================================================
; Super Billiards - ROM de 8 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ----------------------------------------------------------------------
; Etiquetas que no caen en ninguna posicion emitida del listado
; (destinos fuera del binario o dentro de una instruccion).
; ----------------------------------------------------------------------
L_82A0:	equ 0x082a0
L_82B3:	equ 0x082b3
L_82BC:	equ 0x082bc
L_82CF:	equ 0x082cf
L_9052:	equ 0x09052
L_907B:	equ 0x0907b
L_916F:	equ 0x0916f
L_9195:	equ 0x09195
L_919F:	equ 0x0919f

; ----------------------------------------------------------------------
; DATOS cabecera: "AB", sin INIT (0000), la rutina de los CALL (0x8010), sin
;   DEVICE y el programa en BASIC (0x954A)
;   0x8000..0x8010  (16 bytes)
DATA_cabecera:
	defb 041h,042h	; 8000
	defw 00000h,08010h,00000h,0954ah	; 8002  -> 0x0000 llamada 0x0000 DATA_antes_del_basic
	defb 000h,000h,000h,000h,000h,000h	; 800a

; ======================================================================
; CODIGO 0x8010..0x8054  (68 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS ORDENES NUEVAS DEL BASIC =====
; ----------------------------------------------------------------------
llamada:		; STATEMENT: el BASIC viene aqui con cada CALL (o _). Busca el nombre, recoge los parametros y salta a su rutina
	push hl			;8010   ; por donde va el programa
	ld c,01ch		;8011   ; catorce nombres, a dos bytes cada uno en la tabla
	ld hl,08091h		;8013   ; los nombres
busca_nombre:
	ld de,0fd89h		;8016   ; PROCNM: el nombre que ha encontrado el BASIC
busca_letra:
	ld a,(de)			;8019   ; la letra que ha escrito el programa
	cp (hl)			;801a   ; es la misma letra?
	jr nz,busca_siguiente		;801b   ; este no es
	and a			;801d   ; y el 0 del final?
	jr z,encontrada		;801e   ; es esta
	inc de			;8020
	inc hl			;8021
	jr busca_letra		;8022   ; la siguiente
busca_siguiente:
	ld a,(hl)			;8024   ; hasta el 0 de este nombre
	and a			;8025
	inc hl			;8026
	jr nz,busca_siguiente		;8027   ; aun no
	dec c			;8029   ; dos menos
	dec c			;802a
	jr nz,busca_nombre		;802b   ; quedan nombres
	pop hl			;802d   ; no es de las nuestras
	scf			;802e   ; acarreo: el BASIC sigue buscando, y dara el error
	ret			;802f
encontrada:
	ld hl,080feh		;8030   ; el final de la tabla de direcciones
	and a			;8033
	sbc hl,bc		;8034   ; menos lo que faltaba: la suya
	ld a,(hl)			;8036   ; su direccion
	inc hl			;8037
	ld h,(hl)			;8038   ; el byte alto
	ld l,a			;8039
	ex (sp),hl			;803a   ; a la pila, y el puntero del programa de vuelta
	call recoge_parametros		;803b   ; los parametros, a 0xE800
	ex (sp),hl			;803e   ; el puntero, a la pila otra vez
	ld de,vuelve_al_basic		;803f   ; por donde vuelve
	push de			;8042
	push hl			;8043   ; y encima, la rutina
	ld hl,0e800h		;8044   ; HL = los parametros
	ei			;8047   ; las interrupciones, por si acaso
	ret			;8048   ; a la rutina
vuelve_al_basic:
	pop hl			;8049   ; por donde sigue el programa
	and a			;804a   ; sin acarreo: atendida
	ret			;804b
recoge_parametros:		; Lo que va entre parentesis: valores hasta el punto y coma, y desde ahi las variables donde dejar los resultados. Dos bytes cada uno, en 0xE800
	dec hl			;804c   ; un caracter atras
	rst 10h			;804d   ; CHRGTR: el siguiente que no sea un espacio
	ret z			;804e   ; no lleva parametros
	ld ix,0e800h		;804f   ; ahi se dejan
	rst 8			;8053   ; SYNCHR: tiene que venir un "("

; ----------------------------------------------------------------------
; DATOS parentesis: La letra "(" que comprueba el rst 8 de 0x8053
;   0x8054..0x8055  (1 bytes)
DATA_parentesis:
	defb 028h	; 8054

; ======================================================================
; CODIGO 0x8055..0x8091  (60 bytes)
; ======================================================================


parametro:
	cp 03bh		;8055   ; un ";"?
	jr z,parametro_variables		;8057
	cp 029h		;8059   ; o el final?
	jr z,parametros_fin		;805b
parametro_valor:
	call 0542fh		;805d   ; FRMQNT de la ROM del BASIC: calcula la expresion, y la da entera en DE
	ld (ix+000h),e		;8060   ; guardada
	ld (ix+001h),d		;8063   ; y el byte alto
	inc ix		;8066
	inc ix		;8068
	ld a,(hl)			;806a
	cp 02ch		;806b   ; otro mas?
	jr nz,parametro		;806d   ; no: a ver que hay
	rst 10h			;806f   ; se salta la coma
	jr parametro_valor		;8070   ; al siguiente
parametro_variables:
	rst 10h			;8072   ; se salta el punto y coma
parametro_variable:
	cp 029h		;8073   ; el final?
	jr z,parametros_fin		;8075
parametro_direccion:
	call 05ea4h		;8077   ; PTRGET de la ROM del BASIC: donde esta la variable
	ld (ix+000h),e		;807a   ; su direccion
	ld (ix+001h),d		;807d   ; y el byte alto
	inc ix		;8080
	inc ix		;8082
	ld a,(hl)			;8084
	cp 02ch		;8085   ; otra mas?
	jr nz,parametro_variable		;8087   ; no: a ver que hay
	rst 10h			;8089   ; se salta la coma
	jr parametro_direccion		;808a   ; a la siguiente
parametros_fin:
	rst 10h			;808c   ; lo que hay detras del ")"
	ret z			;808d   ; nada mas: bien
	jp 04055h		;808e   ; sobra algo: "Syntax error"

; ----------------------------------------------------------------------
; DATOS n_ordenes: Los catorce nombres, acabados en 0: SYSI, FIELDI, SHOT,
;   TARGET, PLACEQ, SCRTCH, POCKET, CLRBL, SCRI, STRSET, JOY, TRIG, SOFF y RES
;   0x8091..0x80e2  (81 bytes)
DATA_n_ordenes:
	defb 053h,059h,053h,049h,000h,046h,049h,045h,04ch,044h,049h,000h,053h,048h,04fh,054h	; 8091  SYSI.FIELDI.SHOT
	defb 000h,054h,041h,052h,047h,045h,054h,000h,050h,04ch,041h,043h,045h,051h,000h,053h	; 80a1  .TARGET.PLACEQ.S
	defb 043h,052h,054h,043h,048h,000h,050h,04fh,043h,04bh,045h,054h,000h,043h,04ch,052h	; 80b1  CRTCH.POCKET.CLR
	defb 042h,04ch,000h,053h,043h,052h,049h,000h,053h,054h,052h,053h,045h,054h,000h,04ah	; 80c1  BL.SCRI.STRSET.J
	defb 04fh,059h,000h,054h,052h,049h,047h,000h,053h,04fh,046h,046h,000h,052h,045h,053h	; 80d1  OY.TRIG.SOFF.RES
	defb 000h	; 80e1

; ----------------------------------------------------------------------
; DATOS t_ordenes: Y sus rutinas, en el mismo orden. La de RES es 0000:
;   reiniciar el ordenador
;   0x80e2..0x80fe  (28 bytes)
DATA_t_ordenes:
	defw 0867bh,0873bh,0811bh,08152h,08176h,084b5h,080feh	; 80e2
	defw 081a9h,0877ah,08104h,08188h,08199h,0866fh,00000h	; 80f0

; ======================================================================
; CODIGO 0x80fe..0x83a3  (677 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA PUERTA DE CADA ORDEN: de los parametros a las variables, y vuelta =====
; ----------------------------------------------------------------------
c_pocket:		; _POCKET(n): marca la tronera de la suerte, de 1 a 6; con 0, la quita
	ld a,(0e800h)		;80fe   ; el numero
	jp marca_tronera		;8101
c_strset:		; _STRSET(mando, demostracion; fuerza)
	ld a,(0e800h)		;8104   ; el mando que juega
	ld (0e822h),a		;8107   ; 0xE822
	ld a,(0e802h)		;810a   ; juega solo?
	ld (0e821h),a		;810d   ; 0xE821
	call elige_fuerza		;8110   ; hasta que se pulsa
	ld hl,(0e804h)		;8113   ; la variable
	ld (hl),c			;8116   ; la fuerza
	inc hl			;8117   ; el byte alto
	ld (hl),000h		;8118   ; un entero de dos bytes
	ret			;811a
c_shot:		; _SHOT(vx, vy, rozamiento, demostracion; B(0), mando): el tiro entero. Vuelve cuando se paran todas, y en B(0)-B(6) deja como ha quedado cada bola
	ld a,(0e800h)		;811b   ; la velocidad de la blanca, a lo ancho
	ld (0e849h),a		;811e   ; 0xE849: a lo ancho, un byte con signo
	ld a,(0e802h)		;8121   ; y a lo alto
	ld (0e851h),a		;8124   ; 0xE851: a lo alto
	ld a,(0e804h)		;8127   ; el rozamiento
	ld (0e866h),a		;812a   ; 0xE866
	ld a,(0e806h)		;812d   ; juega solo?
	ld (0e821h),a		;8130   ; 0xE821
	call tira		;8133   ; el tiro
	ld hl,(0e808h)		;8136   ; B(0)
	ld de,0e859h		;8139   ; como han quedado
	ld b,007h		;813c   ; siete bolas
c_shot_bola:
	ld a,(de)			;813e   ; una
	ld (hl),a			;813f   ; 255 en la mesa, o la tronera
	inc de			;8140
	inc hl			;8141   ; de dos bytes
	ld (hl),000h		;8142   ; el byte alto
	inc hl			;8144
	djnz c_shot_bola		;8145   ; hasta la 6
	ld hl,(0e80ah)		;8147   ; la ultima variable
	ld a,(0e822h)		;814a   ; en la demostracion, el mando que se ha pulsado; o 255
	ld (hl),a			;814d
	inc hl			;814e
	ld (hl),000h		;814f   ; el byte alto
	ret			;8151
c_target:		; _TARGET(mando, demostracion; dx, dy): la mira. Devuelve cuanto hay de la blanca a la mira
	ld a,(0e800h)		;8152   ; el mando que juega
	ld (0e822h),a		;8155   ; 0xE822
	ld a,(0e802h)		;8158   ; juega solo?
	ld (0e821h),a		;815b   ; 0xE821
	call apunta		;815e   ; hasta que se pulsa
	ld de,(0e868h)		;8161   ; a lo ancho
	ld hl,(0e804h)		;8165   ; su variable
	ld (hl),e			;8168
	inc hl			;8169
	ld (hl),d			;816a
	ld de,(0e86ah)		;816b   ; y a lo alto
	ld hl,(0e806h)		;816f   ; la suya
	ld (hl),e			;8172
	inc hl			;8173
	ld (hl),d			;8174
	ret			;8175
c_placeq:		; _PLACEQ(x, y; vale): pone la blanca. Con x = 0, y es el mando y la pone el que juega
	ld de,0e868h		;8176   ; los dos parametros, a la posicion
	ld bc,00004h		;8179   ; cuatro bytes
	ldir		;817c   ; de 0xE800 a 0xE868
	call pon_blanca		;817e   ; la pone
	ld hl,(0e804h)		;8181   ; -1 si vale, 0 si estorba
	ld (hl),e			;8184
	inc hl			;8185
	ld (hl),d			;8186
	ret			;8187
c_joy:		; _JOY(mando; direccion): solo cuando cambia
	ld a,(0e800h)		;8188   ; el mando
	ld (0e822h),a		;818b   ; 0xE822
	call lee_rumbo_una_vez		;818e   ; de 0 a 8
	ld hl,(0e802h)		;8191   ; la variable
	ld (hl),a			;8194
	inc hl			;8195
	ld (hl),000h		;8196   ; el byte alto
	ret			;8198
c_trig:		; _TRIG(mando; pulsado): solo cuando se acaba de pulsar
	ld a,(0e800h)		;8199   ; el mando
	ld (0e822h),a		;819c   ; 0xE822
	call lee_boton		;819f   ; 0 o 255
	ld hl,(0e802h)		;81a2   ; la variable
	ld (hl),a			;81a5
	inc hl			;81a6
	ld (hl),a			;81a7   ; repetido en los dos bytes: 0 o -1
	ret			;81a8
c_clrbl:		; _CLRBL(; quedan): olvida las que han caido en este tiro. -1 si aun quedan bolas en la mesa
	call olvida_caidas		;81a9   ; las caidas en este tiro
	ld hl,(0e800h)		;81ac   ; la variable
	ld (hl),c			;81af
	inc hl			;81b0
	ld (hl),c			;81b1   ; los dos bytes
	ret			;81b2

; ----------------------------------------------------------------------
; ===== EL TIRO =====
; ----------------------------------------------------------------------
tira:
	call espera_dos		;81b3   ; dos cuadros
	ld hl,(0f3c3h)		;81b6   ; T32ATR: los sprites
	ld de,00025h		;81b9   ; la x del taco, el plano 9
	add hl,de			;81bc   ; a la x del plano 9
	push hl			;81bd
	call 0004ah		;81be   ; BIOS RDVRM - Reads the content of VRAM | RDVRM: hasta donde se ha echado atras
	ld e,a			;81c1
	sub 035h		;81c2   ; lo que lo separa de la bola
	srl a		;81c4   ; un cuarto por paso
	srl a		;81c6   ; entre cuatro
	jr nz,tira_paso		;81c8   ; y si no llega a uno
	inc a			;81ca   ; uno al menos
tira_paso:
	ld d,a			;81cb   ; lo que anda por paso
tira_taco:
	call espera_cuadro		;81cc   ; un cuadro
	ld a,e			;81cf
	sub d			;81d0   ; mas cerca
	cp 035h		;81d1   ; ha llegado a la bola?
	jr nc,tira_dibuja		;81d3   ; todavia no
	ld a,035h		;81d5   ; no la pasa
tira_dibuja:
	ld e,a			;81d7
	pop hl			;81d8
	push hl			;81d9
	call 0004dh		;81da   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM: la mitad de la punta
	inc hl			;81dd
	inc hl			;81de
	inc hl			;81df
	inc hl			;81e0
	add a,010h		;81e1   ; 16 puntos mas alla
	call 0004dh		;81e3   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM: la otra
	ld a,e			;81e6
	cp 035h		;81e7   ; ha dado?
	jr nz,tira_taco		;81e9   ; no: otro paso
	ld c,000h		;81eb   ; la mira
	call quita_sprite		;81ed   ; fuera
	call suena_taco		;81f0   ; el golpe
tira_cuadro:		; Un paso de la fisica por cuadro, mientras se mueva alguna
	xor a			;81f3   ; cero
	ld (0e820h),a		;81f4   ; ninguna se mueve, de momento
	call fisica		;81f7   ; las siete bolas
	call espera_cuadro		;81fa   ; el cuadro siguiente
	call pon_bolas		;81fd   ; y a sus sprites
	ld a,(0fc9bh)		;8200   ; INTFLG
	cp 003h		;8203   ; CTRL+STOP?
	jr z,tira_fin		;8205   ; si: fuera
	ld a,(0e820h)		;8207   ; se mueve alguna?
	and a			;820a
	jr z,tira_fin		;820b   ; ninguna: se acabo el tiro
	ld a,(0e821h)		;820d   ; juega solo?
	and a			;8210
	jr z,tira_cuadro		;8211   ; no: otro cuadro
	ld hl,0e822h		;8213   ; si: mira los cuatro mandos
	ld (hl),003h		;8216   ; del 3 al 0
tira_mira_boton:
	ld a,(hl)			;8218   ; el mando que toca
	call lee_boton		;8219   ; su boton?
	and a			;821c
	jr nz,tira_fin		;821d   ; si: se acaba
	ld hl,0e822h		;821f
	dec (hl)			;8222   ; del 3 al 0
	jp p,tira_mira_boton		;8223   ; el anterior
	jr tira_cuadro		;8226   ; ninguno: 0xE822 se queda en 255
tira_fin:
	call espera_dos		;8228   ; dos cuadros
	pop hl			;822b   ; el taco
	dec hl			;822c   ; a la y del plano 9
	ld bc,00009h		;822d   ; nueve bytes: dos sprites y la y del tercero
	ld a,0c0h		;8230   ; fuera de la pantalla
	call 00056h		;8232   ; BIOS FILVRM - Fills VRAM with value | FILVRM
pon_bolas:		; Las siete, de su posicion a su sprite
	ld c,007h		;8235   ; de la 7 a la 1
pon_bola:
	push bc			;8237
	ld a,c			;8238
	dec a			;8239   ; las bolas van de 0 a 6
	call pos1		;823a   ; donde esta
	call a_puntos_1		;823d   ; en puntos
	pop bc			;8240
	ld b,000h		;8241
	ld hl,0e858h		;8243   ; como esta
	add hl,bc			;8246
	ld a,(hl)			;8247
	and a			;8248
	jp p,pon_bola_otra		;8249   ; en la mesa: se dibuja
	call pon_sprite		;824c   ; el plano es uno mas
pon_bola_otra:
	dec c			;824f
	jr nz,pon_bola		;8250   ; hasta la blanca
	ret			;8252

; ----------------------------------------------------------------------
; ===== LA MIRA =====
; ----------------------------------------------------------------------
apunta:		; Mueve la mira hasta que se pulsa
	ld a,(0e821h)		;8253   ; juega solo?
	and a			;8256
	jr nz,apunta_solo		;8257   ; si
	xor a			;8259   ; desde la blanca
	ld c,000h		;825a   ; el plano de la mira
	ld de,0845eh		;825c   ; hasta donde puede ir
	call mueve		;825f   ; la mueve quien juega
	jr apunta_fin		;8262   ; y a restar
apunta_solo:		; La demostracion apunta siempre a la bola de numero mas bajo que quede
	xor a			;8264   ; la blanca
	call pos1		;8265   ; la blanca
	call a_puntos_1		;8268   ; en puntos
	call guarda_pareja1		;826b   ; guardada
	xor a			;826e
	ld c,a			;826f
	call pon_dibujo_sprite		;8270   ; la mira, otra vez el dibujo 0
	ld e,006h		;8273   ; desde la 6: la primera que se mira es la 1
	call bola_en_mesa		;8275   ; una que este en la mesa
	ld a,e			;8278   ; cual
	call pos2		;8279   ; donde esta
	call a_puntos_2		;827c   ; y en puntos
apunta_solo_paso:		; La lleva punto a punto
	ld c,000h		;827f   ; el plano 0
	call pon_sprite		;8281   ; la mira, dibujada
	ld hl,(0e86ch)		;8284   ; la bola
	ld de,(0e868h)		;8287   ; la mira
	and a			;828b
	sbc hl,de		;828c   ; cuanto falta a lo ancho
	push de			;828e
	push af			;828f
	ld hl,(0e86eh)		;8290   ; y a lo alto
	ld de,(0e86ah)		;8293
	and a			;8297
	sbc hl,de		;8298   ; ya esta a su altura
	jr z,apunta_solo_x		;829a   ; clavada
	jr c,$+4		;829c   ; el salto cae en medio de una instruccion: ahi hay un `dec de`
	inc de			;829e   ; un punto arriba
	jr c,$+29		;829f   ; nunca salta: su segundo byte es el `dec de`
	ld (0e86ah),de		;82a1   ; un punto abajo o arriba
	pop af			;82a5
	pop de			;82a6
	jr z,apunta_solo_pon		;82a7   ; a lo ancho ya esta
	jr apunta_solo_x_paso		;82a9   ; y a lo ancho
apunta_solo_x:
	pop af			;82ab
	pop de			;82ac
	jr z,apunta_solo_ya		;82ad   ; ya esta en la bola
apunta_solo_x_paso:
	jr c,$+4		;82af   ; lo mismo: a un `dec de` escondido
	inc de			;82b1   ; un punto a la derecha
	jr c,$+29		;82b2   ; nunca salta
apunta_solo_pon:
	ld (0e868h),de		;82b4   ; su sitio nuevo
	ld hl,0845eh		;82b8   ; los limites de la mira
	call sin_salirse		;82bb   ; sin salirse
	call espera_cuadro		;82be   ; un punto por cuadro
	jr apunta_solo_paso		;82c1   ; otro punto
apunta_solo_ya:
	inc de			;82c3   ; dos puntos a la derecha
	inc de			;82c4
	ld (0e868h),de		;82c5   ; asi la distancia no sale cero
	ld hl,(0e86ah)		;82c9
	inc hl			;82cc   ; y dos arriba
	inc hl			;82cd
	ld (0e86ah),hl		;82ce
	ld c,000h		;82d1   ; el plano 0
	call pon_sprite		;82d3   ; dibujada
	call pareja2_de_guardada		;82d6   ; la blanca, para restar
apunta_fin:
	jp resta		;82d9   ; de la blanca a la mira

; ----------------------------------------------------------------------
; ===== PONER LA BLANCA =====
; ----------------------------------------------------------------------
pon_blanca:
	ld a,(0e868h)		;82dc   ; x = 0: la pone el que juega
	and a			;82df
	jr nz,pon_blanca_mira		;82e0   ; no: ya viene dada
	ld a,(0e86ah)		;82e2   ; y el segundo parametro es su mando
	ld (0e822h),a		;82e5   ; 0xE822
	ld a,(0e829h)		;82e8   ; ya estaba en algun sitio?
	and a			;82eb
	jr nz,pon_blanca_mueve		;82ec   ; si: desde ahi
	ld hl,059c0h		;82ee   ; no: en x = 179
	ld (0e829h),hl		;82f1   ; la x de la blanca
	ld hl,039c0h		;82f4   ; y = 115
	ld (0e839h),hl		;82f7   ; y su y
pon_blanca_mueve:
	xor a			;82fa   ; desde donde este la blanca
	ld c,004h		;82fb   ; con el dibujo de una bola
	ld de,08466h		;82fd   ; solo en su zona
	call mueve		;8300   ; hasta que se pulsa
pon_blanca_mira:
	call pareja2_de_1		;8303   ; donde se quiere poner
	ld b,006h		;8306   ; contra las otras seis
pon_blanca_choca:
	push bc			;8308
	ld a,b			;8309
	call pos1		;830a   ; su posicion
	call se_tocan		;830d   ; se tocan?
	pop bc			;8310
	jr c,pon_blanca_no		;8311   ; si: no vale
	djnz pon_blanca_choca		;8313   ; otra
	call pareja1_de_2		;8315   ; no toca ninguna
	ld c,000h		;8318   ; el plano 0
	call quita_sprite		;831a   ; la mira, fuera
	ld c,001h		;831d   ; el 1
	call pon_sprite		;831f   ; la blanca, en su sprite
	call a_medida		;8322   ; de puntos a su medida
	xor a			;8325   ; la bola 0
	call guarda_pos1		;8326   ; guardada
	ld a,0ffh		;8329   ; en la mesa
	ld (0e859h),a		;832b   ; 0xE859
	ld e,a			;832e   ; -1: vale
	ld d,a			;832f
	ret			;8330
pon_blanca_no:
	call pareja1_de_2		;8331   ; lo que se queria
	call a_medida		;8334   ; a su medida
	xor a			;8337   ; la bola 0
	call guarda_pos1		;8338   ; se guarda igual, para empezar desde ahi la vez siguiente
	ld de,00000h		;833b   ; 0: no vale
	ret			;833e
bola_en_mesa:		; La siguiente a E que este en la mesa
	inc e			;833f
	ld a,e			;8340   ; de 1 a 6
	cp 007h		;8341   ; hay seis
	jr c,bola_en_mesa_mira		;8343   ; cabe
	ld e,001h		;8345   ; y vuelve a la 1
bola_en_mesa_mira:
	ld d,000h		;8347
	ld hl,0e859h		;8349   ; como han quedado
	add hl,de			;834c
	ld a,(hl)			;834d   ; la suya
	and a			;834e   ; esta
	ret m			;834f   ; no esta: otra
	jr bola_en_mesa		;8350   ; a por otra

; ----------------------------------------------------------------------
; ===== LA FUERZA =====
; ----------------------------------------------------------------------
elige_fuerza:		; El taco va y viene hasta que se pulsa. En C, de 15 a 127
	call espera_dos		;8352   ; dos cuadros
	ld hl,(0f3c3h)		;8355   ; T32ATR
	ld de,00024h		;8358   ; el plano 9
	add hl,de			;835b
	push hl			;835c
	ex de,hl			;835d
	ld hl,083a3h		;835e   ; el taco y la bola
	ld bc,0000ch		;8361   ; doce bytes: tres sprites
	call 0005ch		;8364   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop hl			;8367
	inc hl			;8368
	push hl			;8369   ; de cuatro en cuatro, desde 15
	ld bc,0040fh		;836a   ; B = 4, C = 15
elige_fuerza_paso:
	call espera_dos		;836d   ; dos cuadros
	ld a,c			;8370
	add a,b			;8371   ; mas o menos
	ld c,a			;8372   ; la fuerza
	srl a		;8373   ; un punto por cada cuatro
	srl a		;8375   ; entre cuatro
	add a,035h		;8377   ; pegado a la bola
	pop hl			;8379
	push hl			;837a
	call 0004dh		;837b   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM
	inc hl			;837e
	inc hl			;837f
	inc hl			;8380
	inc hl			;8381
	add a,010h		;8382   ; la otra mitad
	call 0004dh		;8384   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM
	ld a,c			;8387
	cp 010h		;8388   ; ha llegado abajo?
	jr c,elige_fuerza_vuelve		;838a   ; si
	cp 07fh		;838c   ; o arriba?
	jr c,elige_fuerza_boton		;838e   ; no
	ld a,(0e821h)		;8390   ; juega solo?
	and a			;8393
	jr nz,elige_fuerza_fin		;8394   ; si: al primer tope, con toda la fuerza
elige_fuerza_vuelve:
	xor a			;8396
	sub b			;8397   ; al reves
	ld b,a			;8398   ; a restar en vez de sumar, o al reves
elige_fuerza_boton:
	push bc			;8399
	call lee_boton		;839a   ; pulsado?
	pop bc			;839d
	and a			;839e
	jr z,elige_fuerza_paso		;839f   ; no: sigue
elige_fuerza_fin:
	pop hl			;83a1
	ret			;83a2

; ----------------------------------------------------------------------
; DATOS s_taco: Los tres sprites de abajo: las dos mitades del taco, rojo
;   oscuro, y la bola
;   0x83a3..0x83af  (12 bytes)
DATA_s_taco:
	defb 098h,038h,008h,006h	; 83a3
	defb 098h,048h,00ch,006h	; 83a7
	defb 098h,02ah,004h,00eh	; 83ab

; ======================================================================
; CODIGO 0x83af..0x844c  (157 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== MOVER ALGO POR LA MESA =====
; ----------------------------------------------------------------------
mueve:		; La mira o la blanca: el dibujo C, desde donde estuviera la bola A y sin salirse de DE, hasta que se pulsa
	push de			;83af
	push bc			;83b0
	call pos1		;83b1   ; donde esta
	call a_puntos_1		;83b4   ; en puntos
	call pareja2_de_1		;83b7   ; guardado
	pop bc			;83ba
	ld a,c			;83bb   ; el dibujo
	ld c,000h		;83bc   ; el plano 0
	call pon_dibujo_sprite		;83be   ; su dibujo, en el plano 0
mueve_paso:
	ld c,000h		;83c1   ; el plano 0
	call pon_sprite		;83c3   ; en su sitio
	call lee_boton		;83c6   ; el boton?
	and a			;83c9   ; no
	jr z,mueve_lee		;83ca
	pop hl			;83cc   ; si: ahi se queda
	ret			;83cd
mueve_lee:
	ld a,(0e822h)		;83ce   ; el mando 3 es la bola del puerto 2
	cp 003h		;83d1
	jr z,mueve_lee_bola		;83d3   ; la bola
	call lee_rumbo		;83d5   ; de 0 a 8
	add a,a			;83d8   ; dos bytes
	ld e,a			;83d9
	ld d,000h		;83da
	ld hl,0844ch		;83dc   ; cuanto se mueve
	add hl,de			;83df   ; su pareja
	ld c,(hl)			;83e0   ; a lo ancho
	inc hl			;83e1
	ld e,(hl)			;83e2   ; a lo alto
	jr mueve_suma		;83e3   ; a sumar
mueve_lee_bola:
	call lee_bola		;83e5   ; lo que ha rodado
mueve_suma:
	ld hl,(0e868h)		;83e8   ; la x
	ld a,c			;83eb
	rlca			;83ec   ; con signo
	sbc a,a			;83ed   ; 00 o FF
	ld b,a			;83ee
	add hl,bc			;83ef   ; sumada
	ld (0e868h),hl		;83f0   ; a lo ancho
	ld hl,(0e86ah)		;83f3   ; la y
	ld a,e			;83f6
	rlca			;83f7   ; con signo
	sbc a,a			;83f8
	ld d,a			;83f9
	add hl,de			;83fa   ; sumada
	ld (0e86ah),hl		;83fb   ; y a lo alto
	pop hl			;83fe
	push hl			;83ff
	call sin_salirse		;8400   ; sin salirse
	jr mueve_paso		;8403   ; otra vez
sin_salirse:		; La tabla HL: x mas grande y mas pequena, y mas grande y mas pequena
	ld c,(hl)			;8405
	inc hl			;8406
	ld b,(hl)			;8407
	inc hl			;8408
	ex de,hl			;8409
	ld hl,(0e868h)		;840a   ; la x
	and a			;840d
	sbc hl,bc		;840e   ; se pasa por la derecha?
	jr c,sin_salirse_izquierda		;8410   ; no
	ld (0e868h),bc		;8412   ; en el borde
sin_salirse_izquierda:
	ex de,hl			;8416
	ld c,(hl)			;8417
	inc hl			;8418
	ld b,(hl)			;8419
	inc hl			;841a
	ex de,hl			;841b
	ld hl,(0e868h)		;841c   ; la x
	and a			;841f   ; o por la izquierda?
	sbc hl,bc		;8420   ; menos el borde
	jr nc,sin_salirse_arriba		;8422   ; no
	ld (0e868h),bc		;8424   ; en el borde
sin_salirse_arriba:
	ex de,hl			;8428
	ld c,(hl)			;8429
	inc hl			;842a
	ld b,(hl)			;842b
	inc hl			;842c
	ex de,hl			;842d
	ld hl,(0e86ah)		;842e   ; la y
	and a			;8431   ; o por arriba?
	sbc hl,bc		;8432   ; menos el borde
	jr c,sin_salirse_abajo		;8434   ; no
	ld (0e86ah),bc		;8436   ; en el borde
sin_salirse_abajo:
	ex de,hl			;843a
	ld c,(hl)			;843b
	inc hl			;843c
	ld b,(hl)			;843d
	inc hl			;843e
	ex de,hl			;843f
	ld hl,(0e86ah)		;8440   ; la y
	and a			;8443   ; o por abajo?
	sbc hl,bc		;8444   ; menos el borde
	ret nc			;8446   ; no
	ld (0e86ah),bc		;8447   ; en el borde
	ret			;844b

; ----------------------------------------------------------------------
; DATOS t_rumbos: Por cada direccion de GTSTCK, x e y: un punto. La y crece
;   hacia arriba
;   0x844c..0x845e  (18 bytes)
DATA_t_rumbos:
	defb 000h,000h	; 844c
	defb 000h,001h	; 844e
	defb 001h,001h	; 8450
	defb 001h,000h	; 8452
	defb 001h,0ffh	; 8454
	defb 000h,0ffh	; 8456
	defb 0ffh,0ffh	; 8458
	defb 0ffh,000h	; 845a
	defb 0ffh,001h	; 845c

; ----------------------------------------------------------------------
; DATOS limites_mira: Hasta donde llega la mira: x de 23 a 232, y de 55 a 176
;   0x845e..0x8466  (8 bytes)
DATA_limites_mira:
	defw 000e8h,00017h,000b0h,00037h	; 845e

; ----------------------------------------------------------------------
; DATOS limites_blanca: Y la blanca al ponerla: x de 179 a 226, y de 61 a 170
;   0x8466..0x846e  (8 bytes)
DATA_limites_blanca:
	defw 000e2h,000b3h,000aah,0003dh	; 8466

; ======================================================================
; CODIGO 0x846e..0x854c  (222 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA BOLA DEL PUERTO 2 (el mando) =====
; ----------------------------------------------------------------------
lee_bola:		; Lo que ha rodado: C a lo ancho, E a lo alto
	push af			;846e
	ld a,00fh		;846f   ; registro 15 del PSG
	ld e,0cfh		;8471   ; puerto 2, con la patilla 8 a cero
	call 00093h		;8473   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	call lee_bola_eje		;8476   ; el primer eje
	ld c,a			;8479   ; a lo ancho
	ld a,00fh		;847a
	ld e,0efh		;847c   ; y a uno
	call 00093h		;847e   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	call lee_bola_eje		;8481   ; el otro
	neg		;8484   ; la y crece hacia arriba
	ld e,a			;8486   ; a lo alto
	push de			;8487
	ld a,00fh		;8488   ; registro 15
	ld e,0cfh		;848a   ; la patilla 8 a cero
	call 00093h		;848c   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG: otra vez a cero
	pop de			;848f
	pop af			;8490
	ret			;8491
lee_bola_eje:		; De -8 a 7
	ld a,00eh		;8492   ; registro 14
	call 00096h		;8494   ; BIOS RDPSG - Reads value from PSG-register | RDPSG
	and 00fh		;8497   ; las cuatro lineas de direccion
	xor 008h		;8499   ; viene con 8 de mas
	bit 3,a		;849b   ; negativo?
	ret z			;849d   ; no
	or 0f0h		;849e   ; con signo
	ret			;84a0

; ----------------------------------------------------------------------
; ===== LAS BOLAS CAIDAS =====
; ----------------------------------------------------------------------
olvida_caidas:		; C = FF si queda alguna de las seis en la mesa
	ld hl,0e85ah		;84a1   ; la bola 1
	ld b,006h		;84a4   ; seis
	ld c,000h		;84a6   ; ninguna, de momento
olvida_caida:
	ld a,(hl)			;84a8
	and a			;84a9
	jp m,olvida_caida_otra		;84aa   ; esta en la mesa
	xor a			;84ad
	ld (hl),a			;84ae   ; caida, y ya contada: 0
olvida_caida_otra:
	inc hl			;84af
	or c			;84b0   ; se juntan todas
	ld c,a			;84b1
	djnz olvida_caida		;84b2
	ret			;84b4
c_scrtch:		; _SCRTCH: se ha colado la blanca. Las que han caido en este mismo tiro vuelven a la mesa
	ld hl,0004bh		;84b5   ; a su punto: x = 75
	ld (0e86ch),hl		;84b8   ; 0xE86C
	ld hl,00073h		;84bb   ; y = 115
	ld (0e86eh),hl		;84be   ; 0xE86E
	ld hl,0e85ah		;84c1   ; desde la bola 1
	ld b,001h		;84c4   ; su numero
repone:
	ld a,(hl)			;84c6   ; como esta
	and a			;84c7
	jr z,repone_siguiente		;84c8   ; cayo antes: no vuelve
	jp m,repone_siguiente		;84ca   ; esta en la mesa
	push hl			;84cd
repone_mira:
	ld c,006h		;84ce   ; contra todas las demas
repone_choca:
	ld a,c			;84d0
	cp b			;84d1   ; consigo misma, no
	jr z,repone_otra		;84d2   ; si
	push bc			;84d4
	call pos1		;84d5   ; donde esta la otra
	call se_tocan		;84d8   ; se tocan?
	jr nc,repone_no_choca		;84db   ; no
	ld hl,(0e86ch)		;84dd   ; si: un punto a la izquierda
	dec hl			;84e0
	pop bc			;84e1
	call repone_fila		;84e2   ; o mas arriba, si no cabe
	jr repone_mira		;84e5   ; y otra vez contra todas
repone_no_choca:
	pop bc			;84e7
repone_otra:
	dec c			;84e8
	jp p,repone_choca		;84e9   ; hasta la blanca
	call pareja1_de_2		;84ec   ; a la primera pareja
	push bc			;84ef   ; su plano es uno mas
	ld c,b			;84f0
	inc c			;84f1
	call pon_sprite		;84f2   ; dibujada
	call a_medida		;84f5   ; de puntos a su medida
	pop bc			;84f8
	pop hl			;84f9
	push hl			;84fa
	push bc			;84fb
	ld (hl),0ffh		;84fc   ; en la mesa
	ld a,b			;84fe   ; su numero
	call guarda_pos1		;84ff   ; guardada
	ld hl,(0e86ch)		;8502   ; la x
	ld de,0fff4h		;8505   ; la siguiente, 12 puntos a la izquierda
	add hl,de			;8508   ; menos 12
	call repone_fila		;8509   ; si cabe
	pop bc			;850c
	pop hl			;850d
repone_siguiente:
	inc hl			;850e
	inc b			;850f
	ld a,b			;8510
	cp 007h		;8511   ; las seis
	jr nz,repone		;8513   ; falta alguna
	ret			;8515
repone_fila:
	ld (0e86ch),hl		;8516   ; la x que se quiere
	ld de,0001dh		;8519   ; x menor que 29?
	ex de,hl			;851c
	and a			;851d
	sbc hl,de		;851e   ; 29 menos la x
	ret c			;8520   ; cabe
	ld hl,0004bh		;8521   ; no: vuelve a 75
	ld (0e86ch),hl		;8524   ; otra vez a la derecha
	ld hl,(0e86eh)		;8527   ; la y
	ld de,0fff4h		;852a   ; y 12 puntos mas abajo
	add hl,de			;852d   ; menos 12
	ld (0e86eh),hl		;852e
	ret			;8531
marca_tronera:		; La tronera A, en el plano 12
	add a,a			;8532   ; cuatro bytes
	add a,a			;8533
	ld c,a			;8534   ; el numero, por cuatro
	ld b,000h		;8535
	call espera_dos		;8537   ; dos cuadros
	ld de,00030h		;853a   ; el plano 12
	ld hl,(0f3c3h)		;853d   ; T32ATR
	add hl,de			;8540
	ex de,hl			;8541
	ld hl,0854ch		;8542
	add hl,bc			;8545   ; la suya
	ld bc,00004h		;8546   ; un sprite
	jp 0005ch		;8549   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM

; ----------------------------------------------------------------------
; DATOS s_troneras: La mano que senala cada tronera: y, x, dibujo y color. La
;   0 es "ninguna"
;   0x854c..0x8568  (28 bytes)
DATA_s_troneras:
	defb 0c0h,000h,000h,000h	; 854c
	defb 000h,010h,010h,00fh	; 8550
	defb 000h,078h,010h,00fh	; 8554
	defb 000h,0e0h,010h,00fh	; 8558
	defb 088h,010h,014h,00fh	; 855c
	defb 088h,078h,014h,00fh	; 8560
	defb 088h,0e0h,014h,00fh	; 8564

; ======================================================================
; CODIGO 0x8568..0x8820  (696 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL CUADRO =====
; ----------------------------------------------------------------------
espera_dos:		; Dos cuadros
	call espera_cuadro		;8568   ; uno
espera_cuadro:
	ei			;856b   ; y otro
	ld a,(0fd9fh)		;856c   ; H.TIMI
	cp 0c9h		;856f   ; un ret? entonces no hay quien avise
	ret z			;8571
	ld hl,0ed29h		;8572   ; lo pone la interrupcion
espera_cuadro_mira:
	ld a,(hl)			;8575   ; 0xED29
	and a			;8576
	jr z,espera_cuadro_mira		;8577   ; aun no
	ld (hl),000h		;8579   ; gastado
	ret			;857b
vdp_mio:		; Apaga la interrupcion del VDP
	push af			;857c
	push bc			;857d
	ld a,(0f3e0h)		;857e   ; RG1SAV
	and 0dfh		;8581   ; sin el bit 5
	ld b,a			;8583
	ld c,001h		;8584   ; registro 1
	call 00047h		;8586   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	pop bc			;8589
	pop af			;858a
	di			;858b   ; y las del Z80
	ret			;858c   ; y no entra nadie
vdp_suelto:		; Y la vuelve a encender
	push af			;858d
	push bc			;858e
	ld a,(0f3e0h)		;858f
	or 020h		;8592   ; con el bit 5
	ld b,a			;8594
	ld c,001h		;8595   ; registro 1
	call 00047h		;8597   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	pop bc			;859a
	pop af			;859b
	ei			;859c   ; ya puede entrar
	ret			;859d
letra:		; H.CHPU: cada letra que escribe el BASIC, con la interrupcion cortada para que no le pise la direccion de la VRAM
	push af			;859e
	ld a,(0e828h)		;859f   ; esta rutina llama a CHPUT, que vuelve a pasar por aqui
	xor 001h		;85a2   ; una vez si y otra no
	ld (0e828h),a		;85a4   ; 0xE828
	jr z,letra_segunda		;85a7   ; la segunda: nada
	pop af			;85a9
	call vdp_mio		;85aa   ; cortada
	call 000a2h		;85ad   ; BIOS CHPUT - Displays one character | CHPUT
	call vdp_suelto		;85b0   ; suelta
	pop hl			;85b3   ; lo que habia guardado CHPUT la primera vez
	pop af			;85b4
	pop bc			;85b5
	pop de			;85b6
	pop hl			;85b7
	ret			;85b8   ; y no vuelve a el: la letra ya esta escrita
letra_segunda:
	pop af			;85b9
	ret			;85ba

; ----------------------------------------------------------------------
; ===== LOS MANDOS =====
; ----------------------------------------------------------------------
lee_rumbo:		; De 0 a 8. La primera vez que cambia, y desde 30 cuadros despues, en todos
	call espera_cuadro		;85bb   ; un cuadro
	ld a,(0e822h)		;85be   ; el que juega
	call rumbo_mando		;85c1   ; su palanca
	ld hl,0e823h		;85c4   ; el tiempo de repeticion
	and a			;85c7
	jr nz,lee_rumbo_pulsado		;85c8   ; pulsado?
	ld (hl),0ffh		;85ca   ; suelto: la proxima es nueva
	ret			;85cc
lee_rumbo_pulsado:
	ld c,a			;85cd
	ld a,(hl)			;85ce
	and a			;85cf
	jr z,lee_rumbo_vale		;85d0   ; ya ha pasado la espera
	jp m,lee_rumbo_nuevo		;85d2   ; acaba de pulsarse
	dec (hl)			;85d5   ; un cuadro menos
	xor a			;85d6   ; mientras tanto, nada
	ret			;85d7
lee_rumbo_nuevo:
	ld (hl),01eh		;85d8   ; 30 cuadros
lee_rumbo_vale:
	ld a,c			;85da   ; el rumbo
	ret			;85db
lee_rumbo_una_vez:		; Lo mismo, sin repetir
	ld a,(0e822h)		;85dc   ; el que juega
	call rumbo_mando		;85df   ; su palanca
	ld hl,0e823h		;85e2
	and a			;85e5
	jr nz,lee_rumbo_una_vez_pulsado		;85e6   ; pulsado
	ld (hl),0ffh		;85e8   ; suelto
	ret			;85ea
lee_rumbo_una_vez_pulsado:
	inc (hl)			;85eb   ; era nuevo?
	dec (hl)			;85ec
	ld (hl),000h		;85ed
	ret nz			;85ef   ; si: vale
	xor a			;85f0   ; no: 0
	ret			;85f1
rumbo_mando:
	cp 003h		;85f2   ; el 3 es la bola del puerto 2
	jr nz,rumbo_mando_normal		;85f4   ; los demas, normales
	ld a,(0e825h)		;85f6   ; hay bola?
	rra			;85f9
	ret nc			;85fa   ; no
	call 000d5h		;85fb   ; BIOS GTSTCK - Returns the joystick status | GTSTCK(0): con la bola, el rumbo lo dan los cursores
	push af			;85fe
	ld a,004h		;85ff   ; 4: el segundo boton del mando 2
	call 000d8h		;8601   ; BIOS GTTRIG - Returns current trigger status | GTTRIG: su segundo boton
	pop bc			;8604
	and a			;8605
	jr z,rumbo_mando_fin		;8606   ; suelto: el de los cursores
	ld b,003h		;8608   ; pulsado: 3, a la derecha
rumbo_mando_fin:
	ld a,b			;860a
	ret			;860b
rumbo_mando_normal:
	jp 000d5h		;860c   ; BIOS GTSTCK - Returns the joystick status | GTSTCK
lee_boton:		; Solo cuando se acaba de pulsar
	ld a,(0e822h)		;860f   ; el que juega
	call boton_mando		;8612   ; el que toque
	ld hl,0e824h		;8615   ; estaba ya pulsado?
	and a			;8618
	jr nz,lee_boton_pulsado		;8619   ; si
	ld (hl),0ffh		;861b   ; suelto: el proximo es nuevo
	ret			;861d
lee_boton_pulsado:
	inc (hl)			;861e   ; era nuevo?
	dec (hl)			;861f
	ld (hl),000h		;8620
	ret nz			;8622   ; si: vale
	xor a			;8623   ; no: 0
	ret			;8624
boton_mando:
	cp 002h		;8625   ; el teclado y el mando 1
	jr c,boton_mando_lee		;8627   ; si: tal cual
	ld c,a			;8629
	ld a,(0e825h)		;862a   ; hay bola?
	rra			;862d   ; el acarreo
	ld a,c			;862e
	dec a			;862f   ; mando 2?
	dec a			;8630
	jr z,boton_mando_2		;8631   ; si
	jr c,boton_mando_bola		;8633   ; el 3, con la bola enchufada
	xor a			;8635   ; el 3, sin bola: nadie
	ret			;8636
boton_mando_2:
	ret c			;8637   ; con bola, el mando 2 no contesta
boton_mando_bola:
	ld a,002h		;8638   ; el boton del puerto 2
boton_mando_lee:
	jp 000d8h		;863a   ; BIOS GTTRIG - Returns current trigger status | GTTRIG

; ----------------------------------------------------------------------
; ===== LOS SPRITES =====
; ----------------------------------------------------------------------
sitio_sprite:		; HL = 0xEC00 + 4 C
	ld l,c			;863d
	sla l		;863e   ; por cuatro
	sla l		;8640
	ld h,0ech		;8642   ; 0xEC00
	ret			;8644
pon_dibujo_sprite:		; A, el dibujo del plano C
	call sitio_sprite		;8645   ; donde esta
	inc hl			;8648
	inc hl			;8649
	ld (hl),a			;864a   ; el tercer byte
	ret			;864b
pon_sprite:		; El plano C, en la posicion de puntos
	call sitio_sprite		;864c   ; donde esta
	ld a,(0e86ah)		;864f   ; la y
	sub 0b9h		;8652   ; la y crece hacia arriba
	neg		;8654
	ld (hl),a			;8656   ; 185 menos y
	inc hl			;8657
	ld a,(0e868h)		;8658   ; la x
	sub 005h		;865b   ; el centro de la bola
	ld (hl),a			;865d
	ret			;865e
quita_sprite:		; El plano C, fuera
	call sitio_sprite		;865f   ; donde esta
	ld (hl),0c0h		;8662   ; y = 192
	ret			;8664
quita_sprites:		; Los ocho
	ld c,007h		;8665   ; del 7 al 0
quita_sprites_uno:
	call quita_sprite		;8667   ; fuera
	dec c			;866a
	jp p,quita_sprites_uno		;866b
	ret			;866e
c_soff:		; _SOFF: ni sprites ni interrupcion
	call quita_sprites		;866f   ; los ocho, fuera
	call espera_dos		;8672   ; que se vean fuera
	call espera_cuadro		;8675
	jp quita_ganchos		;8678   ; los dos ganchos

; ----------------------------------------------------------------------
; ===== PREPARAR LA MAQUINA =====
; ----------------------------------------------------------------------
c_sysi:		; _SYSI: SCREEN 1, sprites, casillas, colores y las tablas de cuentas
	call vdp_mio		;867b   ; que no le interrumpan
	xor a			;867e   ; un cero
	ld (0e823h),a		;867f   ; ningun mando pulsado
	ld (0e824h),a		;8682
	inc a			;8685
	ld (0f3eah),a		;8686   ; BAKCLR: fondo negro
	ld (0f3ebh),a		;8689   ; BDRCLR: borde negro
	ld a,00fh		;868c
	ld (0f3e9h),a		;868e   ; FORCLR: blanco
	call 0006fh		;8691   ; BIOS INIT32 - Switches to SCREEN 1 (text screen with 32*24 characters) | INIT32
	ld hl,0f3e0h		;8694   ; RG1SAV
	ld a,(hl)			;8697
	or 002h		;8698   ; sprites de 16x16
	ld (hl),a			;869a
	call 00069h		;869b   ; BIOS CLRSPR - Initialises all sprites | CLRSPR
	xor a			;869e   ; el dibujo 0
	call 00084h		;869f   ; BIOS CALPAT - Returns the address of the sprite pattern table | CALPAT: donde van los dibujos
	ex de,hl			;86a2
	ld hl,0884eh		;86a3   ; seis de 32 bytes
	ld bc,000c0h		;86a6   ; 192 bytes
	call 0005ch		;86a9   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	call quita_sprites		;86ac   ; los ocho, fuera
	ld hl,0ec00h		;86af   ; los ocho de las bolas
	ld de,08840h		;86b2   ; sus colores
	ld b,008h		;86b5   ; ocho
	ld c,004h		;86b7   ; cuatro casillas por dibujo
sysi_sprite:
	inc hl			;86b9
	inc hl			;86ba
	ld (hl),c			;86bb   ; el dibujo 1: una bola
	inc hl			;86bc
	ld a,(de)			;86bd
	ld (hl),a			;86be   ; su color
	inc hl			;86bf
	inc de			;86c0
	djnz sysi_sprite		;86c1
	ld hl,0890eh		;86c3   ; las casillas
sysi_casillas:
	ld a,(hl)			;86c6
	and a			;86c7   ; un 0: se acabo
	jr z,sysi_colores		;86c8   ; a los colores
	push hl			;86ca
	ld l,a			;86cb   ; cuantas
	ld h,000h		;86cc
	add hl,hl			;86ce   ; por ocho
	add hl,hl			;86cf
	add hl,hl			;86d0
	ld c,l			;86d1
	ld b,h			;86d2
	pop hl			;86d3
	inc hl			;86d4
	push hl			;86d5
	add hl,bc			;86d6   ; donde empieza el grupo siguiente
	inc hl			;86d7
	ex (sp),hl			;86d8
	ld a,(hl)			;86d9   ; la primera
	push hl			;86da
	ld l,a			;86db
	ld h,000h		;86dc
	add hl,hl			;86de
	add hl,hl			;86df
	add hl,hl			;86e0
	ld de,(0f3c1h)		;86e1   ; T32CGP: los dibujos
	add hl,de			;86e5
	ex de,hl			;86e6
	pop hl			;86e7
	inc hl			;86e8
	call 0005ch		;86e9   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop hl			;86ec
	jr sysi_casillas		;86ed   ; otro grupo
sysi_colores:
	ld hl,(0f3bfh)		;86ef   ; T32COL
	ld de,00010h		;86f2   ; desde la casilla 80
	add hl,de			;86f5
	ld de,08848h		;86f6   ; los colores
	ld b,006h		;86f9   ; seis grupos de ocho
sysi_color:
	ld a,(de)			;86fb
	call 0004dh		;86fc   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM
	inc de			;86ff
	inc hl			;8700
	djnz sysi_color		;8701
	call busca_bola		;8703   ; hay bola en el puerto 2?
	sbc a,a			;8706   ; 1 si la hay
	inc a			;8707
	ld (0e825h),a		;8708   ; 0xE825
	ld c,000h		;870b   ; los cuadrados de 0 a 255
	ld ix,0e876h		;870d   ; 0xE876
sysi_cuadrado:
	ld a,c			;8711   ; el numero
	ld d,000h		;8712
	ld e,c			;8714
	call multiplica_a		;8715   ; n por n
	ld (ix+000h),a		;8718   ; el byte bajo
	ld a,l			;871b
	ld (ix+001h),a		;871c   ; y el alto
	inc ix		;871f
	inc ix		;8721
	inc c			;8723
	jr nz,sysi_cuadrado		;8724   ; y vuelta a cero
	ld de,0ea76h		;8726   ; la tabla de angulos
	ld hl,092e9h		;8729   ; comprimida
sysi_angulos:
	ld a,(hl)			;872c
	cp 0ffh		;872d   ; el final
	jp z,vdp_suelto		;872f   ; la interrupcion, suelta
	inc hl			;8732
	ld b,(hl)			;8733   ; cuantas veces
	inc hl			;8734
sysi_angulo:
	ld (de),a			;8735
	inc de			;8736
	djnz sysi_angulo		;8737   ; otra vez el mismo
	jr sysi_angulos		;8739   ; el siguiente
c_fieldi:		; _FIELDI: la mesa y las siete bolas en su sitio
	call c_scri		;873b   ; la mesa
	call quita_sprites		;873e   ; las bolas, fuera
	ld a,(0e866h)		;8741   ; el rozamiento
	sub 081h		;8744   ; 129 menos el rozamiento
	neg		;8746
	ld (0e867h),a		;8748   ; cada cuantos cuadros frena
	ld hl,08820h		;874b   ; las posiciones
	ld de,0e829h		;874e   ; 0xE829
	ld bc,00020h		;8751   ; siete bolas y un hueco
	ldir		;8754   ; y se copian
	ld bc,01810h		;8756   ; 16 ceros y ocho FF
	xor a			;8759
fieldi_llena:
	ld (de),a			;875a   ; 0 o FF
	dec c			;875b
	jr nz,fieldi_llena_otra		;875c   ; aun ceros
	dec a			;875e   ; desde aqui, FF: en la mesa
fieldi_llena_otra:
	inc de			;875f
	djnz fieldi_llena		;8760
	ld c,007h		;8762   ; las siete, dibujadas
fieldi_bola:
	push bc			;8764
	ld a,c			;8765
	dec a			;8766
	call pos1		;8767   ; donde esta
	call a_puntos_1		;876a   ; en puntos
	pop bc			;876d
	call pon_sprite		;876e   ; a su sprite
	dec c			;8771
	ld a,c			;8772
	cp 001h		;8773   ; menos la blanca
	jr nz,fieldi_bola		;8775   ; y las demas
	jp pon_ganchos		;8777   ; y los dos ganchos
c_scri:		; _SCRI: la mesa, sin bolas
	call vdp_mio		;877a   ; que no le interrumpan
	ld de,08a05h		;877d   ; cuantas veces y que casilla
	ld hl,(0f3bdh)		;8780   ; T32NAM
scri_tramo:
	ld a,(de)			;8783
	and a			;8784   ; un 0: se acabo
	jr z,scri_fin		;8785   ; si
	ld b,a			;8787   ; cuantas
	inc de			;8788
	ld a,(de)			;8789
scri_casilla:
	call 0004dh		;878a   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM
	inc hl			;878d
	djnz scri_casilla		;878e   ; todas las que diga
	inc de			;8790
	jr scri_tramo		;8791   ; el tramo siguiente
scri_fin:
	call vdp_suelto		;8793
	ret			;8796
busca_bola:		; Sin acarreo si el puerto 2 contesta un 8, lo que da la bola quieta
	push de			;8797
	ld a,00fh		;8798   ; registro 15 del PSG
	ld e,0efh		;879a   ; puerto 2, con la patilla 8 a uno
	call 00093h		;879c   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld e,0cfh		;879f   ; y a cero
	call 00093h		;87a1   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld a,00eh		;87a4   ; registro 14
	call 00096h		;87a6   ; BIOS RDPSG - Reads value from PSG-register | RDPSG
	and 00fh		;87a9
	cp 008h		;87ab   ; la bola quieta
	pop de			;87ad
	ret z			;87ae
	scf			;87af   ; no hay bola
	ret			;87b0

; ----------------------------------------------------------------------
; ===== LOS RUIDOS =====
; ----------------------------------------------------------------------
suena_taco:		; El taco. Con todos los que manden mas que el
	ld a,(0e826h)		;87b1   ; que suena
	or 004h		;87b4   ; el bit 2
	ld (0e826h),a		;87b6   ; apuntado
	ld a,012h		;87b9   ; 18 cuadros
	ld (0e827h),a		;87bb
	ld hl,08b49h		;87be   ; sus registros
	jr suena		;87c1
suena_bolas:		; Dos bolas que chocan
	ld a,(0e826h)		;87c3   ; que suena
	cp 004h		;87c6   ; suena uno que manda mas?
	ret nc			;87c8   ; si: nada
	or 002h		;87c9   ; el bit 1
	ld (0e826h),a		;87cb   ; apuntado
	ld a,001h		;87ce   ; un cuadro
	ld (0e827h),a		;87d0
	ld hl,08b51h		;87d3   ; sus registros
	jr suena		;87d6
suena_tronera:		; Una bola que cae
	ld a,(0e826h)		;87d8   ; que suena
	cp 010h		;87db   ; solo la calla la blanca
	ret nc			;87dd   ; si: nada
	or 008h		;87de   ; el bit 3
	ld (0e826h),a		;87e0   ; apuntado
	ld a,008h		;87e3   ; ocho cuadros
	ld (0e827h),a		;87e5
	ld hl,08b59h		;87e8   ; sus registros
	jr suena		;87eb
suena_colada:		; Cae la blanca. Manda sobre todos
	ld a,(0e826h)		;87ed   ; que suena
	or 010h		;87f0   ; el bit 4
	ld (0e826h),a		;87f2   ; apuntado
	ld a,03bh		;87f5   ; 59 cuadros
	ld (0e827h),a		;87f7
	ld hl,08b61h		;87fa   ; sus registros
	jr suena		;87fd
suena_banda:		; Un rebote en la banda, o en el pico de una tronera
	ld a,(0e826h)		;87ff   ; que suena
	cp 002h		;8802   ; cualquier otro manda mas
	ret nc			;8804   ; si: nada
	or 001h		;8805   ; el bit 0
	ld (0e826h),a		;8807   ; apuntado
	ld a,001h		;880a   ; un cuadro
	ld (0e827h),a		;880c
	ld hl,08b69h		;880f   ; sus registros
suena:
	ld bc,08b40h		;8812   ; a que registros
suena_registro:
	ld a,(bc)			;8815   ; que registro
	and a			;8816   ; el FF del final
	ret m			;8817
	ld e,(hl)			;8818   ; lo que se le pone
	call 00093h		;8819   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	inc hl			;881c
	inc bc			;881d
	jr suena_registro		;881e   ; el siguiente

; ----------------------------------------------------------------------
; DATOS posiciones: Donde empieza cada bola: ocho x y ocho y, en 128 partes de
;   punto. La primera es la blanca, sin poner
;   0x8820..0x8840  (32 bytes)
DATA_posiciones:
	defw 00000h,025c0h,018c0h,01f40h,018c0h,018c0h,01f40h,00000h	; 8820
	defw 00000h,039c0h,039c0h,03dc0h,031c0h,041c0h,035c0h,00000h	; 8830

; ----------------------------------------------------------------------
; DATOS colores_bolas: La mira, la blanca (gris) y las seis bolas
;   0x8840..0x8848  (8 bytes)
DATA_colores_bolas:
	defb 004h,00eh,00ah,005h,008h,007h,002h,00dh	; 8840  ........

; ----------------------------------------------------------------------
; DATOS colores_casillas: Seis grupos de ocho, desde la casilla 80
;   0x8848..0x884e  (6 bytes)
DATA_colores_casillas:
	defb 061h,061h,061h,061h,0cfh,0f1h	; 8848

; ----------------------------------------------------------------------
; DATOS sprites: Seis dibujos: la mira, la bola, la punta y el mango del taco,
;   y la mano que senala la tronera, hacia abajo y hacia arriba
;   0x884e..0x890e  (192 bytes)
DATA_sprites:
	defb 004h,004h,004h,004h,000h,0f1h,000h,004h,004h,004h,004h,000h,000h,000h,000h,000h	; 884e  ................
	defb 000h,000h,000h,000h,000h,0e0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 885e  ................
	defb 00eh,03fh,07fh,07fh,0ffh,0ffh,0ffh,07fh,07fh,03fh,00eh,000h,000h,000h,000h,000h	; 886e  .?.......?......
	defb 000h,080h,0c0h,0c0h,0e0h,0e0h,0e0h,0c0h,0c0h,080h,000h,000h,000h,000h,000h,000h	; 887e  ................
	defb 000h,000h,000h,000h,0dfh,0dfh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 888e  ................
	defb 000h,000h,000h,03fh,0ffh,0ffh,03fh,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 889e  ...?..?.........
	defb 000h,000h,00fh,0ffh,0ffh,0ffh,0ffh,00fh,000h,000h,000h,000h,000h,000h,000h,000h	; 88ae  ................
	defb 000h,000h,0feh,0ffh,0ffh,0ffh,0ffh,0feh,000h,000h,000h,000h,000h,000h,000h,000h	; 88be  ................
	defb 007h,00fh,00fh,01eh,01dh,01ch,00fh,000h,006h,006h,006h,006h,006h,006h,006h,004h	; 88ce  ................
	defb 0f8h,07ch,07ch,048h,0b6h,036h,0b6h,030h,0c0h,000h,000h,000h,000h,000h,000h,000h	; 88de  .||H.6.0........
	defb 004h,006h,006h,006h,006h,006h,006h,006h,000h,00fh,01ch,01dh,01eh,00fh,00fh,007h	; 88ee  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0c0h,030h,0b6h,036h,0b6h,048h,07ch,07ch,0f8h	; 88fe  ........0.6.H||.

; ----------------------------------------------------------------------
; DATOS casillas: 25 casillas desde la 80, tres desde la A0 y dos desde la A8,
;   con su cuenta delante
;   0x890e..0x8a05  (247 bytes)
DATA_casillas:
	defb 019h,080h	; 890e
	defb 0feh,0f8h,0e0h,0c0h,0c0h,080h,080h,000h	; 8910  ........
	defb 07fh,01fh,007h,003h,003h,001h,001h,000h	; 8918  ........
	defb 000h,001h,001h,003h,003h,007h,01fh,07fh	; 8920  ........
	defb 000h,080h,080h,0c0h,0c0h,0e0h,0f8h,0feh	; 8928  ........
	defb 000h,000h,080h,0c0h,0feh,0ffh,0ffh,0ffh	; 8930  ........
	defb 03fh,01fh,00fh,00fh,00fh,00fh,00fh,007h	; 8938  ?.......
	defb 0fch,0f8h,0f0h,0f0h,0f0h,0f0h,0f0h,0e0h	; 8940  ........
	defb 000h,000h,001h,003h,07fh,0ffh,0ffh,0ffh	; 8948  ........
	defb 0ffh,0ffh,0ffh,07fh,003h,001h,000h,000h	; 8950  ........
	defb 0e0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f8h,0fch	; 8958  ........
	defb 007h,00fh,00fh,00fh,00fh,00fh,01fh,03fh	; 8960  .......?
	defb 0ffh,0ffh,0ffh,0feh,0c0h,080h,000h,000h	; 8968  ........
	defb 0ffh,0ffh,0ffh,0f8h,0e0h,0c0h,080h,080h	; 8970  ........
	defb 0ffh,0ffh,0ffh,01fh,007h,003h,001h,001h	; 8978  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh	; 8980  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh	; 8988  ........
	defb 0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 8990  ........
	defb 07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 8998  ........
	defb 080h,080h,0c0h,0e0h,0f8h,0ffh,0ffh,0ffh	; 89a0  ........
	defb 001h,001h,003h,007h,01fh,0ffh,0ffh,0ffh	; 89a8  ........
	defb 00fh,03fh,07fh,07fh,0ffh,0ffh,0ffh,0ffh	; 89b0  .?......
	defb 0f0h,0fch,0feh,0feh,0ffh,0ffh,0ffh,0ffh	; 89b8  ........
	defb 0ffh,0ffh,0ffh,0ffh,0feh,0feh,0fch,0f0h	; 89c0  ........
	defb 0ffh,0ffh,0ffh,0ffh,07fh,07fh,03fh,00fh	; 89c8  ......?.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 89d0  ........
	defb 003h,0a0h	; 89d8
	defb 0ffh,0efh,0c7h,0c7h,0c7h,0c7h,0efh,0ffh	; 89da  ........
	defb 0ffh,0ffh,0c7h,083h,083h,0c7h,0ffh,0ffh	; 89e2  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 89ea  ........
	defb 002h,0a8h	; 89f2
	defb 000h,000h,000h,010h,038h,010h,000h,000h	; 89f4  ....8...
	defb 000h,000h,000h,010h,038h,010h,000h,000h	; 89fc  ....8...
	defb 000h	; 8a04

; ----------------------------------------------------------------------
; DATOS mesa: La pantalla entera: cuantas veces y que casilla
;   0x8a05..0x8b40  (315 bytes)
DATA_mesa:
	defb 001h,020h,001h,094h,00dh,098h,001h,08ch,001h,08dh,00dh,098h,001h,095h,002h,020h	; 8a05  . ............. 
	defb 001h,098h,001h,080h,001h,020h,001h,085h,001h,0a2h,001h,0a0h,002h,0a2h,001h,0a0h	; 8a15  ..... ..........
	defb 002h,0a2h,001h,0a0h,001h,0a2h,001h,08eh,002h,020h,001h,08fh,001h,0a2h,001h,0a0h	; 8a25  ......... ......
	defb 002h,0a2h,001h,0a0h,002h,0a2h,001h,0a0h,001h,0a2h,001h,086h,001h,020h,001h,081h	; 8a35  ............. ..
	defb 001h,098h,002h,020h,001h,098h,01ch,020h,001h,098h,002h,020h,001h,098h,001h,084h	; 8a45  ... ... ... ....
	defb 01ah,020h,001h,087h,001h,098h,002h,020h,001h,098h,001h,0a2h,01ah,020h,001h,0a2h	; 8a55  . ..... ..... ..
	defb 001h,098h,002h,020h,001h,098h,001h,0a1h,01ah,020h,001h,0a1h,001h,098h,002h,020h	; 8a65  ... ..... ..... 
	defb 001h,098h,001h,0a2h,01ah,020h,001h,0a2h,001h,098h,002h,020h,001h,098h,001h,0a2h	; 8a75  ..... ..... ....
	defb 01ah,020h,001h,0a2h,001h,098h,002h,020h,001h,098h,001h,0a2h,01ah,020h,001h,0a2h	; 8a85  . ..... ..... ..
	defb 001h,098h,002h,020h,001h,098h,001h,0a1h,006h,020h,001h,0a9h,00ch,020h,001h,0a8h	; 8a95  ... ..... ... ..
	defb 006h,020h,001h,0a1h,001h,098h,002h,020h,001h,098h,001h,0a2h,01ah,020h,001h,0a2h	; 8aa5  . ..... ..... ..
	defb 001h,098h,002h,020h,001h,098h,001h,0a2h,01ah,020h,001h,0a2h,001h,098h,002h,020h	; 8ab5  ... ..... ..... 
	defb 001h,098h,001h,0a2h,01ah,020h,001h,0a2h,001h,098h,002h,020h,001h,098h,001h,0a1h	; 8ac5  ..... ..... ....
	defb 01ah,020h,001h,0a1h,001h,098h,002h,020h,001h,098h,001h,0a2h,01ah,020h,001h,0a2h	; 8ad5  . ..... ..... ..
	defb 001h,098h,002h,020h,001h,098h,001h,08bh,01ah,020h,001h,088h,001h,098h,002h,020h	; 8ae5  ... ..... ..... 
	defb 001h,098h,01ch,020h,001h,098h,002h,020h,001h,098h,001h,083h,001h,020h,001h,08ah	; 8af5  ... ... ..... ..
	defb 001h,0a2h,001h,0a0h,002h,0a2h,001h,0a0h,002h,0a2h,001h,0a0h,001h,0a2h,001h,090h	; 8b05  ................
	defb 002h,020h,001h,091h,001h,0a2h,001h,0a0h,002h,0a2h,001h,0a0h,002h,0a2h,001h,0a0h	; 8b15  . ..............
	defb 001h,0a2h,001h,089h,001h,020h,001h,082h,001h,098h,002h,020h,001h,097h,00dh,098h	; 8b25  ..... ..... ....
	defb 001h,092h,001h,093h,00dh,098h,001h,096h,001h,020h,000h	; 8b35  ......... .

; ----------------------------------------------------------------------
; DATOS r_ruidos: Los registros del PSG que se escriben, hasta FF
;   0x8b40..0x8b49  (9 bytes)
DATA_r_ruidos:
	defb 000h,001h,006h,007h,008h,00bh,00ch,00dh,0ffh	; 8b40  .........

; ----------------------------------------------------------------------
; DATOS ruido_taco: Tono, ruido, mezcla, volumen, envolvente (dos) y su forma
;   0x8b49..0x8b51  (8 bytes)
DATA_ruido_taco:
	defb 000h,000h,008h,0b7h,010h,000h,009h,009h	; 8b49  ........

; ----------------------------------------------------------------------
; DATOS ruido_bolas: Dos bolas
;   0x8b51..0x8b59  (8 bytes)
DATA_ruido_bolas:
	defb 023h,000h,000h,0beh,010h,019h,000h,009h	; 8b51  #.......

; ----------------------------------------------------------------------
; DATOS ruido_tronera: Una bola que cae
;   0x8b59..0x8b61  (8 bytes)
DATA_ruido_tronera:
	defb 000h,00ch,000h,0beh,010h,000h,014h,009h	; 8b59  ........

; ----------------------------------------------------------------------
; DATOS ruido_colada: La blanca que cae
;   0x8b61..0x8b69  (8 bytes)
DATA_ruido_colada:
	defb 000h,00fh,014h,0b6h,010h,000h,01eh,009h	; 8b61  ........

; ----------------------------------------------------------------------
; DATOS ruido_banda: La banda
;   0x8b69..0x8b71  (8 bytes)
DATA_ruido_banda:
	defb 000h,009h,000h,0beh,010h,063h,000h,009h	; 8b69  .....c..

; ======================================================================
; CODIGO 0x8b71..0x8efa  (905 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA FISICA: un paso de las siete bolas =====
; ----------------------------------------------------------------------
fisica:		; Mueve las siete, frena, y mira choques, bandas y troneras
	ld hl,0e867h		;8b71   ; cada cuantos cuadros se frena
	dec (hl)			;8b74   ; uno menos
	jp p,fisica_mueve		;8b75   ; todavia no
	ld a,(0e866h)		;8b78   ; otra vuelta: 129 menos el rozamiento
	sub 081h		;8b7b
	neg		;8b7d   ; 129 menos el
	ld (hl),a			;8b7f
fisica_mueve:
	ld a,006h		;8b80   ; de la 6 a la 0
	ld (0e861h),a		;8b82   ; 0xE861: que bola
fisica_bola:
	call vel1_de_i		;8b85   ; su velocidad
	ld a,(0e868h)		;8b88   ; a lo ancho
	ld hl,0e86ah		;8b8b
	or (hl)			;8b8e   ; las dos a cero?
	jr z,fisica_otra		;8b8f   ; parada
	call signo_1		;8b91   ; con signo, a 16 bits
	call guarda_pareja1		;8b94   ; guardada
	call por_4		;8b97   ; por cuatro
	call pos2_de_i		;8b9a   ; donde estaba
	call suma		;8b9d   ; sumadas
	call guarda_pos1_i		;8ba0   ; y guardada
	ld hl,0e820h		;8ba3   ; algo se mueve
	inc (hl)			;8ba6   ; 0xE820

; ----------------------------------------------------------------------
; -- El rozamiento: quita siempre lo mismo, vaya a la velocidad que vaya
; ----------------------------------------------------------------------
	call pareja1_de_guardada		;8ba7   ; la velocidad
	call sin_signo		;8baa   ; sin signo
	call cuadrados		;8bad   ; al cuadrado
	call suma_xy		;8bb0   ; y sumadas
	ld hl,(0e868h)		;8bb3
	ld de,00024h		;8bb6   ; menos de 36?
	xor a			;8bb9
	sbc hl,de		;8bba
	jr nc,fisica_frena		;8bbc   ; no: sigue
	ld (0e868h),a		;8bbe   ; casi parada: del todo
	ld (0e86ah),a		;8bc1
	jr fisica_guarda		;8bc4   ; parada
fisica_frena:
	ld a,(0e867h)		;8bc6   ; toca frenar?
	and a			;8bc9
	jr nz,fisica_otra		;8bca   ; no
	call pareja1_de_guardada		;8bcc   ; la velocidad
	call angulo		;8bcf   ; hacia donde va
	ld (0e864h),a		;8bd2   ; guardado
	call coseno		;8bd5   ; su coseno
	call x2_de_y1		;8bd8   ; a lo ancho
	ld a,(0e864h)		;8bdb   ; el angulo
	call seno		;8bde   ; su seno
	call y2_de_y1		;8be1   ; y a lo alto
	ld b,006h		;8be4   ; entre 64: hasta tres unidades
	call entre_2		;8be6   ; seis veces entre dos
	call pareja1_de_guardada		;8be9   ; la velocidad
	call resta		;8bec   ; menos eso
fisica_guarda:
	call guarda_vel1_i		;8bef   ; la nueva
fisica_otra:
	ld hl,0e861h		;8bf2
	dec (hl)			;8bf5
	jp p,fisica_bola		;8bf6   ; otra bola

; ----------------------------------------------------------------------
; -- Los choques entre bolas: cada una con las de numero menor
; ----------------------------------------------------------------------
	ld a,006h		;8bf9   ; desde la 6
	ld (0e861h),a		;8bfb
choques:
	ld a,(0e861h)		;8bfe
	ld e,a			;8c01
	ld d,000h		;8c02   ; como esta
	ld hl,0e859h		;8c04
	add hl,de			;8c07
	ld a,(hl)			;8c08
	and a			;8c09   ; caida
	jp p,bandas_otra		;8c0a   ; no choca con nadie
	dec e			;8c0d   ; desde la anterior
	ld a,e			;8c0e
	ld (0e862h),a		;8c0f   ; 0xE862: la otra
	call pos1_de_i		;8c12   ; donde esta
	call a_puntos_1		;8c15   ; en puntos
	call guarda_pareja1		;8c18   ; guardado
choques_pareja:
	ld a,(0e862h)		;8c1b
	ld e,a			;8c1e
	ld d,000h		;8c1f   ; como esta la otra
	ld hl,0e859h		;8c21
	add hl,de			;8c24
	ld a,(hl)			;8c25
	and a			;8c26   ; caida
	jp p,choques_otra		;8c27   ; otra
	call pareja1_de_guardada		;8c2a   ; la primera
	call pos2_de_j		;8c2d   ; la segunda
	call a_puntos_2		;8c30   ; en puntos
	call resta		;8c33   ; lo que las separa
	call sin_signo		;8c36   ; sin signo
	ld hl,(0e868h)		;8c39
	ld de,0000bh		;8c3c   ; 11 puntos
	and a			;8c3f
	sbc hl,de		;8c40   ; menos once
	jp nc,choques_otra		;8c42   ; lejos, a lo ancho
	ld hl,(0e86ah)		;8c45
	and a			;8c48
	sbc hl,de		;8c49   ; menos once
	jp nc,choques_otra		;8c4b   ; lejos, a lo alto
	call mas_cerca_de_12		;8c4e   ; y de verdad, en diagonal?
	jp nc,choques_otra		;8c51   ; no llegan a tocarse
	call pos1_de_j		;8c54   ; si: otra vez las dos posiciones, enteras
	call pos2_de_i		;8c57   ; la posicion de la primera
	call L_907B		;8c5a   ; en puntos y su fraccion
	call rebote		;8c5d   ; chocan
	jp choques_otra		;8c60   ; hecho
rebote:		; Dos bolas iguales que chocan se cambian la parte de la velocidad que va en la linea de sus centros
	call resta		;8c63   ; la linea de los centros
	call angulo		;8c66   ; su angulo
	ld (0e864h),a		;8c69   ; 0xE864: el de los centros
	call vel1_de_j		;8c6c   ; la velocidad de la segunda
	call vel2_de_i		;8c6f   ; y la de la primera
	call L_9052		;8c72   ; con signo, las cuatro
	call resta		;8c75   ; una respecto a la otra
	call angulo		;8c78   ; hacia donde
	ld (0e865h),a		;8c7b   ; 0xE865: el de la velocidad
	ld hl,0e864h		;8c7e
	sub (hl)			;8c81   ; contra la linea de los centros
	sub 040h		;8c82   ; un cuarto de vuelta
	cp 080h		;8c84   ; mas de media: ya se separan
	ret nc			;8c86   ; no hay choque
	call vel1_de_j		;8c87   ; la de la segunda
	call vel2_de_i		;8c8a   ; y la de la primera
	call L_9052		;8c8d   ; con signo, las cuatro
	call resta		;8c90   ; otra vez la diferencia
	call modulo		;8c93   ; cuanto vale
	ld a,(0e864h)		;8c96
	ld hl,0e865h		;8c99   ; el angulo entre las dos
	sub (hl)			;8c9c   ; la diferencia
	call coseno		;8c9d   ; su coseno
	call sin_signo		;8ca0   ; sin signo
	call multiplica		;8ca3   ; la parte que va en la linea
	call y2_de_x1		;8ca6   ; guardada
	ld a,(0e864h)		;8ca9   ; el de los centros
	add a,080h		;8cac   ; media vuelta mas
	push af			;8cae
	call coseno		;8caf   ; su coseno
	call multiplica		;8cb2   ; por esa parte
	call x2_de_x1		;8cb5   ; a lo ancho
	call x1_de_y2		;8cb8   ; la parte
	pop af			;8cbb
	call seno		;8cbc   ; su seno
	call multiplica		;8cbf   ; por esa parte
	call y2_de_x1		;8cc2   ; y a lo alto
	call vel1_de_i		;8cc5   ; la primera
	call signo_1		;8cc8   ; con signo
	call suma		;8ccb   ; la gana
	call guarda_vel1_i		;8cce   ; guardada
	call vel1_de_j		;8cd1   ; la segunda
	call resta		;8cd4   ; la pierde
	call guarda_vel1_j		;8cd7   ; guardada
	call vel2_de_i		;8cda   ; la que tenia la primera
	ld hl,0e868h		;8cdd   ; ha cambiado algo?
	xor a			;8ce0
	ld b,004h		;8ce1   ; las dos parejas
rebote_mira:
	or (hl)			;8ce3
	inc hl			;8ce4
	inc hl			;8ce5
	djnz rebote_mira		;8ce6   ; las cuatro
	ret z			;8ce8   ; nada: ni suena
	ld a,(0e862h)		;8ce9
	cp 007h		;8cec   ; contra un pico de tronera?
	jp nz,suena_bolas		;8cee   ; no: dos bolas
	jp suena_banda		;8cf1   ; si: como la banda
choques_otra:
	ld hl,0e862h		;8cf4
	dec (hl)			;8cf7
	jp p,choques_pareja		;8cf8   ; la siguiente

; ----------------------------------------------------------------------
; -- Las bandas y las troneras
; ----------------------------------------------------------------------
bandas:
	call pos1_de_i		;8cfb   ; la bola
	call a_puntos_1		;8cfe   ; en puntos
	call guarda_pareja1		;8d01   ; guardado
	call vel2_de_i		;8d04   ; y su velocidad
	ld hl,(0e868h)		;8d07
	ld de,000e2h		;8d0a   ; x = 226
	and a			;8d0d
	sbc hl,de		;8d0e   ; menos 226
	jr c,bandas_izquierda		;8d10   ; no llega a la banda derecha
	ld a,(0e86ah)		;8d12   ; a que altura
	cp 043h		;8d15   ; 67: por debajo esta la tronera de la esquina
	jr c,bandas_derecha_hueco		;8d17   ; en la tronera de abajo
	cp 0a4h		;8d19   ; 164: y por encima, la otra
	jr nc,bandas_derecha_hueco		;8d1b   ; en la de arriba
	ld a,(0e86ch)		;8d1d   ; a donde va
	and a			;8d20
	jp p,bandas_rebota_x		;8d21   ; va hacia la derecha: rebota
	jr bandas_y		;8d24   ; ya vuelve
bandas_derecha_hueco:
	ld hl,(0e868h)		;8d26
	ld de,000e8h		;8d29   ; x = 232
	and a			;8d2c
	sbc hl,de		;8d2d   ; menos 232
	jp nc,dentro		;8d2f   ; ha pasado el hueco: dentro
	xor a			;8d32   ; desde el principio de la tabla
	call picos		;8d33   ; choca con sus picos?
	jr bandas_y		;8d36   ; a lo alto
bandas_izquierda:
	ld hl,(0e868h)		;8d38
	ld de,0001dh		;8d3b   ; x = 29
	and a			;8d3e
	sbc hl,de		;8d3f   ; menos 29
	jr nc,bandas_y		;8d41   ; no llega
	ld a,(0e86ah)		;8d43
	cp 043h		;8d46   ; 67
	jr c,bandas_izquierda_hueco		;8d48   ; en la tronera de abajo
	cp 0a4h		;8d4a   ; 164
	jr nc,bandas_izquierda_hueco		;8d4c   ; en la de arriba
	ld a,(0e86ch)		;8d4e   ; a donde va
	and a			;8d51
	jp p,bandas_y		;8d52   ; ya vuelve
bandas_rebota_x:
	ld a,(0e86ch)		;8d55
	neg		;8d58   ; al reves, a lo ancho
	ld (0e86ch),a		;8d5a   ; cambiada
	call nz,suena_banda		;8d5d   ; si se movia, suena
	call guarda_vel2_i		;8d60   ; guardada
	jr bandas_y		;8d63   ; a lo alto
bandas_izquierda_hueco:
	ld hl,(0e868h)		;8d65
	ld de,00017h		;8d68   ; x = 23
	and a			;8d6b
	sbc hl,de		;8d6c   ; menos 23
	jp c,dentro		;8d6e   ; dentro
	ld a,00ah		;8d71   ; los picos de la izquierda
	call picos		;8d73
bandas_y:
	call pareja1_de_guardada		;8d76   ; la posicion
	ld a,(0e86ah)		;8d79
	cp 0aah		;8d7c   ; y = 170
	jr c,bandas_abajo		;8d7e   ; no llega a la banda de arriba
	ld hl,(0e868h)		;8d80   ; y la x
	ld b,h			;8d83
	ld c,l			;8d84
	ld de,00023h		;8d85   ; x = 35: la tronera de la esquina
	and a			;8d88
	sbc hl,de		;8d89
	jr c,bandas_arriba_hueco		;8d8b   ; en ella
	ld h,b			;8d8d
	ld l,c			;8d8e
	ld de,000dch		;8d8f   ; x = 220: la otra
	sbc hl,de		;8d92
	jr nc,bandas_arriba_hueco		;8d94   ; en ella
	ld h,b			;8d96
	ld l,c			;8d97
	ld de,00077h		;8d98   ; x = 119
	and a			;8d9b
	sbc hl,de		;8d9c
	jr c,bandas_arriba		;8d9e   ; antes de la del medio
	ld h,b			;8da0
	ld l,c			;8da1
	ld de,00088h		;8da2   ; x = 136
	sbc hl,de		;8da5   ; menos 136
	jr c,bandas_arriba_hueco		;8da7   ; en la del medio
bandas_arriba:
	ld a,(0e86eh)		;8da9   ; a donde va
	and a			;8dac
	jp p,bandas_rebota_y		;8dad   ; sube: rebota
	jr bandas_sigue		;8db0
bandas_arriba_hueco:
	ld a,(0e86ah)		;8db2
	cp 0b0h		;8db5   ; y = 176: dentro
	jr nc,dentro		;8db7   ; dentro
	ld a,014h		;8db9   ; los picos de arriba
	call picos		;8dbb   ; si choca, rebota
	jr bandas_sigue		;8dbe
bandas_abajo:
	cp 03dh		;8dc0   ; y = 61
	jr nc,bandas_sigue		;8dc2   ; no llega a la de abajo
	ld hl,(0e868h)		;8dc4
	ld b,h			;8dc7
	ld c,l			;8dc8
	ld de,00023h		;8dc9   ; las mismas tres troneras
	and a			;8dcc
	sbc hl,de		;8dcd
	jr c,bandas_abajo_hueco		;8dcf   ; en ella
	ld h,b			;8dd1
	ld l,c			;8dd2
	ld de,000dch		;8dd3   ; x = 220
	sbc hl,de		;8dd6
	jr nc,bandas_abajo_hueco		;8dd8   ; en ella
	ld h,b			;8dda
	ld l,c			;8ddb
	ld de,00077h		;8ddc   ; x = 119
	and a			;8ddf
	sbc hl,de		;8de0
	jr c,bandas_abajo_rebota		;8de2   ; antes
	ld h,b			;8de4
	ld l,c			;8de5
	ld de,00088h		;8de6   ; x = 136
	sbc hl,de		;8de9
	jr c,bandas_abajo_hueco		;8deb   ; en ella
bandas_abajo_rebota:
	ld a,(0e86eh)		;8ded   ; a donde va
	and a			;8df0
	jp p,bandas_otra		;8df1   ; ya sube
bandas_rebota_y:
	neg		;8df4   ; al reves, a lo alto
	ld (0e86eh),a		;8df6   ; cambiada
	call nz,suena_banda		;8df9   ; si se movia, suena
	call guarda_vel2_i		;8dfc   ; guardada
bandas_sigue:
	jr bandas_otra		;8dff
bandas_abajo_hueco:
	ld a,(0e86ah)		;8e01
	cp 037h		;8e04   ; y = 55: dentro
	jr c,dentro		;8e06   ; dentro
	ld a,026h		;8e08   ; los picos de abajo
	call picos		;8e0a   ; si choca, rebota
	jr bandas_otra		;8e0d
dentro:		; La bola cae en una tronera
	ld a,001h		;8e0f   ; la 1, la de la izquierda
	ld bc,(0e868h)		;8e11   ; la x
	ld hl,08f37h		;8e15   ; hasta donde llega cada una: 75, 179 y lo demas
dentro_columna:
	ld d,(hl)			;8e18
	dec hl			;8e19
	ld e,(hl)			;8e1a
	ex de,hl			;8e1b
	sbc hl,bc		;8e1c   ; es de esta
	jr nc,dentro_fila		;8e1e   ; esta
	inc a			;8e20   ; la siguiente, a la derecha
	ex de,hl			;8e21
	dec hl			;8e22
	jr dentro_columna		;8e23   ; a mirarla
dentro_fila:
	ld b,a			;8e25
	ld a,(0e86ah)		;8e26
	cp 073h		;8e29   ; y = 115: la mitad de la mesa
	ld a,b			;8e2b
	jr nc,dentro_apunta		;8e2c   ; arriba: de la 1 a la 3
	add a,003h		;8e2e   ; abajo: de la 4 a la 6
dentro_apunta:
	ld hl,0e861h		;8e30   ; que bola
	ld c,(hl)			;8e33
	push bc			;8e34
	ld b,000h		;8e35
	ld hl,0e859h		;8e37
	add hl,bc			;8e3a   ; la suya
	ld (hl),a			;8e3b   ; en que tronera ha caido
	ld l,b			;8e3c
	ld h,b			;8e3d
	ld (0e86ch),hl		;8e3e   ; parada
	ld (0e86eh),hl		;8e41   ; las dos velocidades
	call guarda_pos2_i		;8e44   ; en el sitio de siempre
	call guarda_vel2_i		;8e47   ; y su velocidad
	pop bc			;8e4a
	inc c			;8e4b
	call quita_sprite		;8e4c   ; su sprite, fuera
	dec c			;8e4f
	jr nz,dentro_suena		;8e50   ; es la blanca?
	call suena_colada		;8e52   ; si: su ruido
	jr bandas_otra		;8e55
dentro_suena:
	call suena_tronera		;8e57   ; su ruido
bandas_otra:
	ld hl,0e861h		;8e5a
	dec (hl)			;8e5d
	ret m			;8e5e   ; ya estan todas
	jp nz,choques		;8e5f   ; otra vez choques y bandas
	ld a,(0e859h)		;8e62   ; y la blanca, solo con las bandas
	and a			;8e65
	ret p			;8e66   ; si no ha caido
	jp bandas		;8e67   ; a sus bandas
picos:		; Los dos (o cuatro) picos de la tronera, uno a uno, como si fueran bolas quietas
	ld (0e863h),a		;8e6a   ; cual es la primera de la tabla
	ld a,007h		;8e6d   ; el hueco 7 hace de segunda bola
	ld (0e862h),a		;8e6f   ; 0xE862
picos_otro:
	ld hl,08efah		;8e72
	ld d,000h		;8e75   ; la tabla
	ld a,(0e863h)		;8e77
	ld e,a			;8e7a
	add hl,de			;8e7b   ; el que toca
	ld c,(hl)			;8e7c
	inc hl			;8e7d
	ld b,(hl)			;8e7e
	inc hl			;8e7f
	ld e,(hl)			;8e80
	inc hl			;8e81
	ld d,(hl)			;8e82
	ld (0e86ch),bc		;8e83   ; su x
	ld (0e86eh),de		;8e87   ; y su y
	ld a,0ffh		;8e8b
	cp c			;8e8d   ; FF: ya no hay mas
	ret z			;8e8e   ; hecho
	call pareja1_de_guardada		;8e8f   ; la bola
	call resta		;8e92   ; lo que las separa
	call sin_signo		;8e95   ; sin signo
	ld hl,(0e868h)		;8e98
	ld de,00006h		;8e9b   ; seis puntos: el pico no tiene grosor
	and a			;8e9e
	sbc hl,de		;8e9f   ; menos seis
	jr nc,picos_siguiente		;8ea1   ; lejos
	ld hl,(0e86ah)		;8ea3
	and a			;8ea6
	sbc hl,de		;8ea7   ; menos seis
	jr nc,picos_siguiente		;8ea9   ; lejos
	call cuadrados		;8eab   ; en diagonal
	call suma_xy		;8eae   ; sumados
	jr c,picos_siguiente		;8eb1   ; no cabe: lejos
	ld hl,(0e868h)		;8eb3
	ld de,0001ah		;8eb6   ; mas de 26: lejos
	sbc hl,de		;8eb9
	jr nc,picos_siguiente		;8ebb
	call pareja1_de_2		;8ebd   ; el pico
	call suma		;8ec0   ; y otra vez el pico: el centro de la bola imaginaria, detras de el
	call pareja2_de_guardada		;8ec3   ; menos la bola
	call resta		;8ec6   ; restada
	call guarda_pos1_j		;8ec9   ; es la posicion de la segunda
	call vel1_de_i		;8ecc   ; la velocidad de la bola
	ld a,(0e868h)		;8ecf
	neg		;8ed2   ; la mitad, al reves
	sra a		;8ed4   ; entre dos
	ld (0e868h),a		;8ed6
	ld a,(0e86ah)		;8ed9
	neg		;8edc
	sra a		;8ede   ; entre dos
	ld (0e86ah),a		;8ee0
	call guarda_vel1_j		;8ee3   ; es la de la segunda: asi rebota sin moverla
	call pos1_de_j		;8ee6   ; las dos posiciones
	call pareja2_de_guardada		;8ee9
	call rebote		;8eec   ; chocan
picos_siguiente:
	ld a,(0e863h)		;8eef
	add a,004h		;8ef2   ; cuatro bytes por pico
	ld (0e863h),a		;8ef4
	jp picos_otro		;8ef7   ; a por el

; ----------------------------------------------------------------------
; DATOS t_picos: Los picos de las troneras, x e y, y FFFF al final de cada
;   grupo: derecha, izquierda, arriba y abajo
;   0x8efa..0x8f34  (58 bytes)
DATA_t_picos:
	defw 000e8h,00043h	; 8efa
	defw 000e8h,000a4h	; 8efe
	defw 0ffffh	; 8f02
	defw 00017h,00043h	; 8f04
	defw 00017h,000a4h	; 8f08
	defw 0ffffh	; 8f0c
	defw 00023h,000b0h,00077h,000b0h	; 8f0e
	defw 00088h,000b0h,000dch,000b0h	; 8f16
	defw 0ffffh	; 8f1e
	defw 00023h,00037h,00077h,00037h	; 8f20
	defw 00088h,00037h,000dch,00037h	; 8f28
	defw 0ffffh	; 8f30
	defw 0ffffh	; 8f32

; ----------------------------------------------------------------------
; DATOS t_columnas: Hasta que x llega cada columna de troneras, leido hacia
;   atras: 75, 179 y todo lo demas (el FFFF de antes)
;   0x8f34..0x8f38  (4 bytes)
DATA_t_columnas:
	defw 000b3h,0004bh	; 8f34

; ======================================================================
; CODIGO 0x8f38..0x92e9  (945 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== COGER Y GUARDAR =====
; ----------------------------------------------------------------------
pos1_de_i:		; La posicion de la primera bola, a la primera pareja
	ld a,(0e861h)		;8f38
	jr pos1		;8f3b
pos1_de_j:		; La de la segunda, a la primera
	ld a,(0e862h)		;8f3d
	jr pos1		;8f40   ; el destino cae dentro de la rutina que empieza con otro indice
pos2_de_i:		; A la segunda pareja
	ld a,(0e861h)		;8f42
	jr pos2		;8f45
pos2_de_j:
	ld a,(0e862h)		;8f47
	jr pos2		;8f4a
guarda_pos1_i:		; La primera pareja, a la posicion de la primera bola
	ld a,(0e861h)		;8f4c
	jr guarda_pos1		;8f4f
guarda_pos1_j:
	ld a,(0e862h)		;8f51
	jr guarda_pos1		;8f54
guarda_pos2_i:		; La segunda pareja
	ld a,(0e861h)		;8f56
	jr guarda_pos2		;8f59
guarda_pos2_j:		; No la llama nadie
	ld a,(0e862h)		;8f5b
	jr guarda_pos2		;8f5e
pos1:		; La posicion de la bola A, a 0xE868 y 0xE86A
	ld l,a			;8f60
	ld h,000h		;8f61
	add hl,hl			;8f63   ; dos bytes por bola
	ex de,hl			;8f64
	ld hl,0e829h		;8f65   ; las x
	add hl,de			;8f68   ; la suya
	ld c,(hl)			;8f69
	inc hl			;8f6a
	ld b,(hl)			;8f6b
	ld (0e868h),bc		;8f6c   ; guardada
	ld hl,0e839h		;8f70   ; y las y
	add hl,de			;8f73
	ld c,(hl)			;8f74
	inc hl			;8f75
	ld b,(hl)			;8f76
	ld (0e86ah),bc		;8f77   ; guardada
	ret			;8f7b
pos2:		; A 0xE86C y 0xE86E
	ld l,a			;8f7c
	ld h,000h		;8f7d
	add hl,hl			;8f7f   ; dos bytes por bola
	ex de,hl			;8f80
	ld hl,0e829h		;8f81   ; las x
	add hl,de			;8f84
	ld c,(hl)			;8f85
	inc hl			;8f86
	ld b,(hl)			;8f87
	ld (0e86ch),bc		;8f88   ; guardada
	ld hl,0e839h		;8f8c   ; y las y
	add hl,de			;8f8f
	ld c,(hl)			;8f90
	inc hl			;8f91
	ld b,(hl)			;8f92
	ld (0e86eh),bc		;8f93   ; guardada
	ret			;8f97
guarda_pos1:		; De 0xE868 y 0xE86A, a la posicion de la bola A
	ld l,a			;8f98
	ld h,000h		;8f99
	add hl,hl			;8f9b   ; dos bytes por bola
	ex de,hl			;8f9c
	ld bc,(0e868h)		;8f9d   ; la x
	ld hl,0e829h		;8fa1   ; su sitio
	add hl,de			;8fa4
	ld (hl),c			;8fa5
	inc hl			;8fa6
	ld (hl),b			;8fa7
	ld bc,(0e86ah)		;8fa8   ; la y
	ld hl,0e839h		;8fac   ; su sitio
	add hl,de			;8faf
	ld (hl),c			;8fb0
	inc hl			;8fb1
	ld (hl),b			;8fb2
	ret			;8fb3
guarda_pos2:		; De 0xE86C y 0xE86E
	ld l,a			;8fb4
	ld h,000h		;8fb5
	add hl,hl			;8fb7   ; dos bytes por bola
	ex de,hl			;8fb8
	ld bc,(0e86ch)		;8fb9   ; la x
	ld hl,0e829h		;8fbd   ; su sitio
	add hl,de			;8fc0
	ld (hl),c			;8fc1
	inc hl			;8fc2
	ld (hl),b			;8fc3
	ld bc,(0e86eh)		;8fc4   ; la y
	ld hl,0e839h		;8fc8   ; su sitio
	add hl,de			;8fcb
	ld (hl),c			;8fcc
	inc hl			;8fcd
	ld (hl),b			;8fce
	ret			;8fcf
vel1_de_i:		; La velocidad de la primera bola, a la primera pareja
	ld a,(0e861h)		;8fd0
	jr vel1		;8fd3
vel1_de_j:
	ld a,(0e862h)		;8fd5
	jr vel1		;8fd8
vel2_de_i:
	ld a,(0e861h)		;8fda
	jr vel2		;8fdd
vel2_de_j:		; No la llama nadie
	ld a,(0e862h)		;8fdf
	jr vel2		;8fe2
guarda_vel1_i:
	ld a,(0e861h)		;8fe4
	jr guarda_vel1		;8fe7
guarda_vel1_j:
	ld a,(0e862h)		;8fe9
	jr guarda_vel1		;8fec
guarda_vel2_i:
	ld a,(0e861h)		;8fee
	jr guarda_vel2		;8ff1
guarda_vel2_j:		; No la llama nadie
	ld a,(0e862h)		;8ff3
	jr guarda_vel2		;8ff6
vel1:		; La velocidad de la bola A: un byte con signo en cada eje
	ld e,a			;8ff8
	ld d,000h		;8ff9
	ld hl,0e849h		;8ffb   ; a lo ancho
	add hl,de			;8ffe
	ld a,(hl)			;8fff
	ld (0e868h),a		;9000   ; el byte bajo; el signo, aparte
	ld hl,0e851h		;9003   ; y a lo alto
	add hl,de			;9006
	ld a,(hl)			;9007
	ld (0e86ah),a		;9008   ; lo mismo
	ret			;900b
vel2:
	ld e,a			;900c
	ld d,000h		;900d
	ld hl,0e849h		;900f   ; a lo ancho
	add hl,de			;9012
	ld a,(hl)			;9013
	ld (0e86ch),a		;9014   ; guardada
	ld hl,0e851h		;9017   ; y a lo alto
	add hl,de			;901a
	ld a,(hl)			;901b
	ld (0e86eh),a		;901c   ; guardada
	ret			;901f
guarda_vel1:
	ld e,a			;9020
	ld d,000h		;9021
	ld hl,0e849h		;9023   ; a lo ancho
	add hl,de			;9026
	ld a,(0e868h)		;9027   ; el byte bajo
	ld (hl),a			;902a
	ld hl,0e851h		;902b   ; y a lo alto
	add hl,de			;902e
	ld a,(0e86ah)		;902f   ; el byte bajo
	ld (hl),a			;9032
	ret			;9033
guarda_vel2:
	ld e,a			;9034
	ld d,000h		;9035
	ld hl,0e849h		;9037   ; a lo ancho
	add hl,de			;903a
	ld a,(0e86ch)		;903b   ; el byte bajo
	ld (hl),a			;903e
	ld hl,0e851h		;903f   ; y a lo alto
	add hl,de			;9042
	ld a,(0e86eh)		;9043   ; el byte bajo
	ld (hl),a			;9046
	ret			;9047

; ----------------------------------------------------------------------
; ===== CUENTAS =====
; ----------------------------------------------------------------------
signo_2:		; Pone el signo a los bytes altos de la segunda pareja. No la llama nadie
	ld hl,0e86ch		;9048
	ld b,002h		;904b   ; dos
	jr signo_uno		;904d
signo_1:		; A los de la primera
	ld b,002h		;904f   ; dos
	ld de,00406h		;9051   ; el que quiera las cuatro entra por 0x9052: el `ld de` esconde un `ld b,4`
	ld hl,0e868h		;9054
signo_uno:
	ld a,(hl)			;9057
	rla			;9058   ; el bit del signo
	sbc a,a			;9059   ; 00 o FF
	inc hl			;905a
	ld (hl),a			;905b   ; el byte alto
	inc hl			;905c
	djnz signo_uno		;905d
	ret			;905f
por_4:		; La primera pareja, por cuatro
	ld hl,(0e868h)		;9060   ; la x
	add hl,hl			;9063   ; por dos
	add hl,hl			;9064   ; y por dos
	ld (0e868h),hl		;9065
	ld hl,(0e86ah)		;9068   ; la y
	add hl,hl			;906b   ; por dos
	add hl,hl			;906c   ; y por dos
	ld (0e86ah),hl		;906d
	ret			;9070
a_puntos_2:		; De la medida de las posiciones a puntos enteros y fraccion: la segunda pareja
	ld hl,0e86dh		;9071
	ld b,002h		;9074   ; dos numeros
	jr a_puntos_uno		;9076
a_puntos_1:		; La primera
	ld b,002h		;9078
	ld de,00406h		;907a   ; y por 0x907B, las dos: otro `ld b,4` escondido
	ld hl,0e869h		;907d
a_puntos_uno:
	ld a,(hl)			;9080   ; el byte alto son puntos, sin el ultimo bit
	dec hl			;9081
	rl (hl)		;9082   ; que es el de arriba del bajo
	ld (hl),a			;9084   ; los puntos, al bajo
	ld a,000h		;9085
	rl (hl)		;9087   ; y el noveno bit
	rla			;9089
	inc hl			;908a
	ld (hl),a			;908b   ; y el noveno bit, al alto
	inc hl			;908c
	inc hl			;908d
	djnz a_puntos_uno		;908e
	ret			;9090
sin_signo:		; El valor absoluto de la primera pareja
	ld hl,(0e868h)		;9091
	ld a,h			;9094
	and a			;9095   ; positiva
	jp p,sin_signo_y		;9096
	ld de,00000h		;9099   ; cero menos ella
	ex de,hl			;909c
	sbc hl,de		;909d   ; cambiada de signo
	ld (0e868h),hl		;909f
sin_signo_y:
	ld hl,(0e86ah)		;90a2
	ld a,h			;90a5
	and a			;90a6   ; positiva
	ret p			;90a7
	ld de,00000h		;90a8   ; cero menos ella
	ex de,hl			;90ab
	sbc hl,de		;90ac   ; cambiada de signo
	ld (0e86ah),hl		;90ae
	ret			;90b1
cuadrados:		; La primera pareja, al cuadrado, con la tabla de 0xE876
	ld hl,(0e868h)		;90b2
	ld a,h			;90b5
	and a			;90b6
	jr z,cuadrados_x		;90b7   ; cabe en la tabla
	ld hl,0ffffh		;90b9   ; no: lo mas grande que hay
	ld (0e868h),hl		;90bc   ; FFFF
	jr cuadrados_y		;90bf
cuadrados_x:
	ld de,0e876h		;90c1
	add hl,hl			;90c4   ; dos bytes por numero
	add hl,de			;90c5
	ld a,(hl)			;90c6
	ld (0e868h),a		;90c7   ; el cuadrado
	inc hl			;90ca
	ld a,(hl)			;90cb
	ld (0e869h),a		;90cc
cuadrados_y:
	ld hl,(0e86ah)		;90cf
	ld a,h			;90d2
	and a			;90d3
	jr z,cuadrados_y_tabla		;90d4   ; cabe en la tabla
	ld hl,0ffffh		;90d6   ; no: lo mas grande que hay
	ld (0e86ah),hl		;90d9   ; FFFF
	ret			;90dc
cuadrados_y_tabla:
	ld de,0e876h		;90dd
	add hl,hl			;90e0   ; dos bytes por numero
	add hl,de			;90e1
	ld a,(hl)			;90e2
	ld (0e86ah),a		;90e3   ; el cuadrado
	inc hl			;90e6
	ld a,(hl)			;90e7
	ld (0e86bh),a		;90e8
	ret			;90eb
raiz:		; La raiz de 0xE868: busca en la misma tabla, partiendo por la mitad
	ld bc,(0e868h)		;90ec
	ld hl,00080h		;90f0   ; desde 128
	ld a,l			;90f3
raiz_paso:
	ex de,hl			;90f4
	srl a		;90f5   ; la mitad del salto
	ld (0e874h),a		;90f7
	ld hl,0e876h		;90fa   ; su cuadrado
	add hl,de			;90fd
	add hl,de			;90fe   ; dos bytes por numero
	ld a,(hl)			;90ff
	inc hl			;9100
	ld h,(hl)			;9101
	ld l,a			;9102
	xor a			;9103
	sbc hl,bc		;9104   ; menos lo que se busca
	ld h,a			;9106
	jr z,raiz_fin		;9107   ; justo
	ld a,(0e874h)		;9109
	ld l,a			;910c
	jr c,raiz_mas		;910d   ; se queda corto
	and a			;910f
	jr z,raiz_uno_menos		;9110   ; ya no hay salto
	ex de,hl			;9112
	sbc hl,de		;9113   ; menos
	jr raiz_paso		;9115   ; otra vez
raiz_mas:
	and a			;9117   ; ya no hay salto
	jr z,raiz_fin		;9118
	add hl,de			;911a   ; mas
	jr raiz_paso		;911b   ; otra vez
raiz_uno_menos:
	dec de			;911d
raiz_fin:
	ld (0e868h),de		;911e   ; de 0 a 255
	ret			;9122
angulo:		; El angulo de la primera pareja: 256 en la vuelta entera
	ld b,000h		;9123   ; los dos signos, en B
	ld a,(0e869h)		;9125
	rla			;9128
	rl b		;9129   ; el de la x
	ld a,(0e86bh)		;912b
	rla			;912e
	rl b		;912f   ; y el de la y
	ld a,b			;9131
	ex af,af'			;9132
	call sin_signo		;9133   ; y sin ellos
	ld hl,(0e868h)		;9136
	ld de,(0e86ah)		;9139
	xor a			;913d
	sbc hl,de		;913e   ; cual es mas grande
	ld hl,(0e868h)		;9140
	jr c,angulo_mitades		;9143   ; la y
	ex de,hl			;9145   ; la x: cambiadas
	dec a			;9146   ; apuntado
angulo_mitades:
	ld (0e875h),a		;9147
	ld a,d			;914a
	and a			;914b
	jr z,angulo_divide		;914c   ; caben en un byte
	srl h		;914e   ; no: la mitad de las dos
	rr l		;9150   ; y la y
	srl d		;9152
	rr e		;9154
angulo_divide:
	ld a,e			;9156
	and a			;9157
	jr z,angulo_tabla		;9158   ; cero: angulo 0
	cp l			;915a
	jr nz,angulo_cociente		;915b   ; no son iguales
	ld a,020h		;915d   ; iguales: 32, media diagonal
	jr angulo_cuadrante		;915f   ; hecho
angulo_cociente:		; La pequena, entre la grande y por 256
	xor a			;9161
	ld d,a			;9162
	ld c,a			;9163
	ld a,l			;9164
	ld b,008h		;9165   ; ocho bits
angulo_bit:
	add a,a			;9167   ; el siguiente
	jr c,$+7		;9168   ; cae en medio de una instruccion: un `sub e / scf` escondido
	cp e			;916a   ; cabe?
	jr nc,$+4		;916b   ; lo mismo
	and a			;916d   ; no cabe: un cero
	ld hl,03793h		;916e   ; no se usa: tapa el `sub e / scf`
	rl c		;9171   ; al cociente
	djnz angulo_bit		;9173   ; los ocho
	ld e,c			;9175
angulo_tabla:
	ld hl,0ea76h		;9176
	add hl,de			;9179   ; el que toca
	ld a,(0e875h)		;917a
	and a			;917d
	ld a,(hl)			;917e   ; de 0 a 32
	jr nz,angulo_cuadrante		;917f   ; la de siempre
	sub 040h		;9181   ; del otro lado de la diagonal
	neg		;9183
angulo_cuadrante:
	ex af,af'			;9185   ; los dos signos
	cp 000h		;9186   ; ninguno: tal cual
	jr z,$+23		;9188   ; cae en un `ld b,0` escondido
	cp 002h		;918a   ; la x negativa
	jr z,$+9		;918c   ; cae en un `ld b,80` escondido
	cp 003h		;918e   ; las dos
	jr z,angulo_media_vuelta		;9190   ; media vuelta mas
	ld b,000h		;9192   ; solo la y
	ld de,08006h		;9194
	ex af,af'			;9197
	sub b			;9198   ; al reves
	neg		;9199   ; y cambiado
	ret			;919b
angulo_media_vuelta:
	ld b,080h		;919c
	ld de,00006h		;919e
	ex af,af'			;91a1
	add a,b			;91a2   ; y media vuelta mas, si toca
	ret			;91a3
modulo:		; Cuanto vale la velocidad: la raiz de la suma de los cuadrados
	call sin_signo		;91a4   ; sin signo
	call cuadrados		;91a7   ; al cuadrado
	call suma_xy		;91aa   ; sumados
	jp nc,raiz		;91ad   ; cabe
	ld hl,000ffh		;91b0   ; no: 255
	ld (0e868h),hl		;91b3   ; guardado
	ret			;91b6
entre_2:		; La segunda pareja, entre dos B veces, con su signo
	ld hl,0e86dh		;91b7
	sra (hl)		;91ba   ; sin perder el signo
	dec hl			;91bc
	rr (hl)		;91bd   ; y el bajo
	ld hl,0e86fh		;91bf
	sra (hl)		;91c2   ; lo mismo con la y
	dec hl			;91c4
	rr (hl)		;91c5
	djnz entre_2		;91c7   ; otra vez
	ret			;91c9
a_medida:		; Al reves que a_puntos_1: de puntos a la medida de las posiciones
	ld b,002h		;91ca
	ld hl,0e869h		;91cc
a_medida_uno:
	ld a,(hl)			;91cf   ; el noveno bit
	dec hl			;91d0
	rra			;91d1
	ld a,(hl)			;91d2
	ld (hl),080h		;91d3   ; medio punto de mas
	rra			;91d5
	rr (hl)		;91d6   ; siete bits a la izquierda
	inc hl			;91d8
	ld (hl),a			;91d9
	inc hl			;91da
	inc hl			;91db
	djnz a_medida_uno		;91dc
	ret			;91de
suma:		; La segunda pareja, a la primera
	ld hl,(0e868h)		;91df   ; las x
	ld de,(0e86ch)		;91e2
	add hl,de			;91e6   ; sumadas
	ld (0e868h),hl		;91e7
	ld hl,(0e86ah)		;91ea   ; las y
	ld de,(0e86eh)		;91ed
	add hl,de			;91f1   ; sumadas
	ld (0e86ah),hl		;91f2
	ret			;91f5
resta:		; La primera menos la segunda
	ld hl,(0e868h)		;91f6   ; las x
	ld de,(0e86ch)		;91f9
	and a			;91fd
	sbc hl,de		;91fe   ; restadas
	ld (0e868h),hl		;9200
	ld hl,(0e86ah)		;9203   ; las y
	ld de,(0e86eh)		;9206
	and a			;920a
	sbc hl,de		;920b   ; restadas
	ld (0e86ah),hl		;920d
	ret			;9210
suma_xy:		; Las dos de la primera pareja, sumadas
	ld hl,(0e868h)		;9211
	ld de,(0e86ah)		;9214
	add hl,de			;9218   ; una mas otra
	ld (0e868h),hl		;9219
	ret			;921c
multiplica:		; Los bytes bajos de la primera pareja
	ld a,(0e868h)		;921d
	ld de,(0e86ah)		;9220
multiplica_a:		; HL = A por E. Se queda tambien en 0xE868
	ld hl,00000h		;9224
	ld b,008h		;9227   ; ocho bits
multiplica_bit:
	rra			;9229
	jr nc,multiplica_sigue		;922a   ; un cero
	add hl,de			;922c   ; un uno: suma
multiplica_sigue:
	rr h		;922d
	rr l		;922f   ; todo a la derecha
	djnz multiplica_bit		;9231   ; los ocho
	rra			;9233
	ld (0e868h),hl		;9234   ; guardado
	ld (0e874h),a		;9237
	ret			;923a
se_tocan_i:		; No la llama nadie: mira la primera bola con la segunda pareja
	call pos1_de_i		;923b
se_tocan:		; Acarreo si la bola de la primera pareja toca a la de la segunda
	call a_puntos_1		;923e   ; en puntos
	call resta		;9241   ; lo que las separa
	call sin_signo		;9244
mas_cerca_de_12:
	call cuadrados		;9247   ; al cuadrado
	call suma_xy		;924a   ; la suma de los cuadrados
	ccf			;924d
	ret nc			;924e   ; no cabe: muy lejos
	ld hl,(0e868h)		;924f   ; la suma
	ld de,00090h		;9252   ; 144: doce puntos, lo que mide una bola
	and a			;9255
	sbc hl,de		;9256   ; menos 144
	ret			;9258
coseno:
	add a,040h		;9259   ; un cuarto de vuelta mas
seno:		; De -255 a 255, a 0xE86A
	ld c,a			;925b
	and 07fh		;925c   ; media vuelta
	cp 040h		;925e   ; el primer cuarto
	jr c,seno_tabla		;9260   ; es ese
	sub 080h		;9262   ; el segundo, igual pero al reves
	neg		;9264   ; desde el final
seno_tabla:
	ld e,a			;9266
	ld d,000h		;9267
	ld hl,0932ch		;9269
	add hl,de			;926c   ; el que toca
	ld l,(hl)			;926d
	ld h,000h		;926e
	sla c		;9270   ; media vuelta de mas?
	jr nc,seno_fin		;9272   ; no
	ex de,hl			;9274   ; si: negativo
	ld hl,00000h		;9275
	and a			;9278
	sbc hl,de		;9279   ; cero menos el
seno_fin:
	ld (0e86ah),hl		;927b   ; guardado
	ret			;927e
x1_de_x2:		; Un traje para cada pareja: copia de unas variables a otras
	ld hl,(0e86ch)		;927f
	ld (0e868h),hl		;9282
	ret			;9285
x1_de_y2:
	ld hl,(0e86eh)		;9286
	ld (0e868h),hl		;9289
	ret			;928c
x1_de_guardado:
	ld hl,(0e870h)		;928d
	ld (0e868h),hl		;9290
	ret			;9293
pareja1_de_2:
	call x1_de_x2		;9294
	ld hl,(0e86eh)		;9297
	ld (0e86ah),hl		;929a
	ret			;929d
pareja1_de_guardada:
	call x1_de_guardado		;929e
	ld hl,(0e872h)		;92a1
	ld (0e86ah),hl		;92a4
	ret			;92a7
x2_de_x1:
	ld hl,(0e868h)		;92a8
	ld (0e86ch),hl		;92ab
	ret			;92ae
x2_de_y1:
	ld hl,(0e86ah)		;92af
	ld (0e86ch),hl		;92b2
	ret			;92b5
x2_de_guardado:
	ld hl,(0e870h)		;92b6
	ld (0e86ch),hl		;92b9
	ret			;92bc
y2_de_x1:
	ld hl,(0e868h)		;92bd
	ld (0e86eh),hl		;92c0
	ret			;92c3
pareja2_de_1:
	call x2_de_x1		;92c4
y2_de_y1:
	ld hl,(0e86ah)		;92c7
	ld (0e86eh),hl		;92ca
	ret			;92cd
pareja2_de_guardada:
	call x2_de_guardado		;92ce
	ld hl,(0e872h)		;92d1
	ld (0e86eh),hl		;92d4
	ret			;92d7
guarda_x1:
	ld hl,(0e868h)		;92d8
	ld (0e870h),hl		;92db
	ret			;92de
guarda_pareja1:
	call guarda_x1		;92df
	ld hl,(0e86ah)		;92e2
	ld (0e872h),hl		;92e5
	ret			;92e8

; ----------------------------------------------------------------------
; DATOS angulos_comprimidos: La tabla de arcotangentes: que angulo y cuantas
;   veces seguidas, hasta FF. Son 256
;   0x92e9..0x932c  (67 bytes)
DATA_angulos_comprimidos:
	defb 000h,004h	; 92e9
	defb 001h,006h	; 92eb
	defb 002h,006h	; 92ed
	defb 003h,007h	; 92ef
	defb 004h,006h	; 92f1
	defb 005h,006h	; 92f3
	defb 006h,007h	; 92f5
	defb 007h,006h	; 92f7
	defb 008h,007h	; 92f9
	defb 009h,006h	; 92fb
	defb 00ah,007h	; 92fd
	defb 00bh,007h	; 92ff
	defb 00ch,007h	; 9301
	defb 00dh,007h	; 9303
	defb 00eh,007h	; 9305
	defb 00fh,007h	; 9307
	defb 010h,007h	; 9309
	defb 011h,008h	; 930b
	defb 012h,007h	; 930d
	defb 013h,008h	; 930f
	defb 014h,008h	; 9311
	defb 015h,009h	; 9313
	defb 016h,008h	; 9315
	defb 017h,009h	; 9317
	defb 018h,009h	; 9319
	defb 019h,00ah	; 931b
	defb 01ah,009h	; 931d
	defb 01bh,00ah	; 931f
	defb 01ch,00bh	; 9321
	defb 01dh,00bh	; 9323
	defb 01eh,00bh	; 9325
	defb 01fh,00ch	; 9327
	defb 020h,006h	; 9329
	defb 0ffh	; 932b

; ----------------------------------------------------------------------
; DATOS t_senos: Un cuarto de vuelta en 64 pasos: de 0 a 255
;   0x932c..0x936d  (65 bytes)
DATA_t_senos:
	defb 000h,006h,00dh,013h,019h,01fh,026h,02ch,032h,038h,03eh,044h,04ah,050h,056h,05ch	; 932c  ......&,28>DJPV\
	defb 062h,068h,06dh,073h,079h,07eh,084h,089h,08eh,093h,098h,09dh,0a2h,0a7h,0ach,0b1h	; 933c  bhmsy~..........
	defb 0b5h,0b9h,0beh,0c2h,0c6h,0cah,0ceh,0d1h,0d5h,0d8h,0dch,0dfh,0e2h,0e5h,0e7h,0eah	; 934c  ................
	defb 0edh,0efh,0f1h,0f3h,0f5h,0f7h,0f8h,0fah,0fbh,0fch,0fdh,0feh,0ffh,0ffh,0ffh,0ffh	; 935c  ................
	defb 0ffh	; 936c

; ======================================================================
; CODIGO 0x936d..0x954a  (477 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA INTERRUPCION: ocho sprites donde caben cuatro =====
; ----------------------------------------------------------------------
interrupcion:		; H.TIMI: pone los sprites del cuadro anterior y prepara los del siguiente. El VDP solo pinta cuatro por linea; si hay mas bolas a la misma altura, se turnan las que mas tiempo llevan sin verse
	call vdp_mio		;936d   ; que no le interrumpan
	ld hl,(0f3c3h)		;9370   ; T32ATR
	ex de,hl			;9373
	ld hl,0ec80h		;9374   ; lo preparado
	ld bc,00024h		;9377   ; nueve sprites
	call 0005ch		;937a   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	call vdp_suelto		;937d   ; ya puede
	ld hl,0ed29h		;9380   ; ya ha pasado un cuadro
	ld (hl),0ffh		;9383
	ld hl,0fc9bh		;9385   ; INTFLG
	ld a,(hl)			;9388
	cp 003h		;9389   ; CTRL+STOP?
	jr nz,interrupcion_ruido		;938b   ; no
	ld a,005h		;938d   ; si: como si el programa hubiera puesto STOP ON
	ld (0fc6ah),a		;938f   ; TRPTBL, la entrada de STOP
	ld (0fbd8h),a		;9392   ; ONGSBF: hay una trampa que atender
interrupcion_ruido:
	ld (hl),000h		;9395   ; atendido
	ld hl,0e827h		;9397   ; el ruido que suena
	dec (hl)			;939a
	jr nz,ordena		;939b   ; aun suena
	xor a			;939d   ; ha acabado: vale cualquiera
	ld (0e826h),a		;939e   ; 0xE826

; ----------------------------------------------------------------------
; -- Las ocho bolas, ordenadas por altura
; ----------------------------------------------------------------------
ordena:
	ld hl,0ed18h		;93a1
	ld b,008h		;93a4   ; ocho
	xor a			;93a6
ordena_numeros:
	ld (hl),a			;93a7   ; donde esta cada una en 0xEC00
	add a,004h		;93a8
	inc l			;93aa
	djnz ordena_numeros		;93ab
	ld l,010h		;93ad   ; y su altura
	ld de,0ec00h		;93af
	ld b,008h		;93b2   ; ocho
ordena_alturas:
	ld a,(de)			;93b4
	ld (hl),a			;93b5
	inc l			;93b6
	ld a,e			;93b7
	add a,004h		;93b8
	ld e,a			;93ba
	djnz ordena_alturas		;93bb   ; las ocho
	ld a,(0ed10h)		;93bd   ; la primera ya esta en su sitio
	ld (0ed00h),a		;93c0
	ld a,(0ed18h)		;93c3
	ld (0ed08h),a		;93c6
	ld c,001h		;93c9   ; y las otras siete, metidas en el suyo
	ld de,0ed11h		;93cb
ordena_bola:
	ld l,000h		;93ce
	ld b,c			;93d0
	ld a,(de)			;93d1   ; su altura
ordena_busca:
	cp (hl)			;93d2
	jr c,ordena_hueco		;93d3   ; va aqui
	inc l			;93d5
	djnz ordena_busca		;93d6   ; la siguiente
	jr ordena_pon		;93d8   ; va al final
ordena_hueco:
	push bc			;93da
	push de			;93db
	ld a,c			;93dc   ; las que hay que correr
	sub l			;93dd
	ld l,c			;93de
	dec l			;93df
	ld e,c			;93e0
	push hl			;93e1
	push de			;93e2
	ld c,a			;93e3
	ld b,000h		;93e4
	push bc			;93e6
	lddr		;93e7   ; las alturas, un sitio
	pop bc			;93e9
	pop de			;93ea
	inc hl			;93eb
	ex (sp),hl			;93ec   ; a los numeros
	ld a,e			;93ed
	add a,008h		;93ee
	ld e,a			;93f0
	ld a,l			;93f1
	add a,008h		;93f2
	ld l,a			;93f4
	lddr		;93f5   ; y los numeros
	pop hl			;93f7
	pop de			;93f8
	pop bc			;93f9
	ld a,(de)			;93fa
ordena_pon:
	ld (hl),a			;93fb
	ld b,e			;93fc
	ld a,l			;93fd
	add a,008h		;93fe
	ld l,a			;9400
	ld a,e			;9401
	add a,008h		;9402
	ld e,a			;9404
	ld a,(de)			;9405   ; el numero
	ld (hl),a			;9406
	ld e,b			;9407
	inc e			;9408
	inc c			;9409
	ld a,c			;940a
	cp 008h		;940b   ; ocho
	jr nz,ordena_bola		;940d   ; falta alguna

; ----------------------------------------------------------------------
; -- Y a los sprites: los grupos de mas de cuatro, aparte
; ----------------------------------------------------------------------
	ld a,0c0h		;940f   ; los dos sprites de sobra, fuera
	ld (0ec80h),a		;9411   ; el sprite 0, de la mira
	ld (0eca0h),a		;9414   ; y el octavo
	ld bc,0ec84h		;9417   ; desde el segundo
	ld l,008h		;941a   ; los numeros, por orden
	exx			;941c
	ld hl,0ed00h		;941d   ; las alturas, por orden
reparte:
	ld d,h			;9420
	ld e,l			;9421
	ld b,000h		;9422
	ld a,008h		;9424   ; cuantas quedan
	sub l			;9426
	ret z			;9427   ; ninguna: hecho
	ld c,a			;9428
reparte_grupo:
	inc b			;9429
	inc e			;942a
	dec c			;942b
	jr z,reparte_cuantas		;942c
	ld a,(de)			;942e   ; la siguiente
	cp 0c0h		;942f   ; ya son las que no se ven
	jr nc,reparte_cuantas		;9431   ; fuera de la mesa
	sub (hl)			;9433
	cp 010h		;9434   ; a menos de 16 lineas de la primera?
	jr c,reparte_grupo		;9436   ; si: comparten linea
reparte_cuantas:
	ld a,b			;9438
	cp 005h		;9439   ; cinco o mas?
	jr nc,apretadas		;943b   ; si: no caben
	exx			;943d
	ld a,(hl)			;943e   ; el numero 0 es la mira
	and a			;943f
	exx			;9440
	jr nz,reparte_normal		;9441   ; siempre en el primer sprite
	call sprite_mira		;9443   ; a su sitio
	jr reparte_otra		;9446
reparte_normal:
	call sprite_se_ve		;9448   ; al siguiente libre
reparte_otra:
	inc l			;944b
	jr reparte		;944c   ; otro grupo
apretadas:
	ld a,c			;944e
	and a			;944f   ; no hay mas detras
	jr z,elige		;9450   ; no
	push hl			;9452
	ld l,e			;9453
	dec l			;9454
	ld a,(de)			;9455
	sub (hl)			;9456
	cp 010h		;9457
	jr nc,apretadas_fin		;9459   ; el grupo acaba justo
apretadas_mas:
	ld a,e			;945b   ; la de cuatro mas arriba
	sub 004h		;945c
	ld l,a			;945e
	ld a,(de)			;945f
	sub (hl)			;9460
	cp 010h		;9461   ; a menos de 16?
	jr nc,apretadas_corta		;9463   ; ya no comparten linea
	inc e			;9465   ; una mas en el grupo
	inc b			;9466
	jr apretadas_mas		;9467   ; y la siguiente
apretadas_corta:
	ld l,e			;9469
	ex de,hl			;946a
	dec l			;946b
apretadas_corta_mas:
	inc e			;946c
	dec c			;946d
	jr z,apretadas_vuelve		;946e
	ld a,(de)			;9470
	sub (hl)			;9471
	cp 010h		;9472   ; a menos de 16?
	jr c,apretadas_corta_mas		;9474   ; si: sigue
apretadas_vuelve:
	inc l			;9476
	ex de,hl			;9477
	push hl			;9478
	dec l			;9479
	ld a,(hl)			;947a   ; caben las cinco ultimas?
	dec l			;947b
	dec l			;947c
	dec l			;947d
	dec l			;947e
	sub (hl)			;947f
	cp 010h		;9480   ; comparten linea?
	jr nc,apretadas_todas		;9482   ; no
	pop de			;9484
	pop hl			;9485
	ld a,e			;9486
	sub l			;9487
	ld b,a			;9488
	jr elige		;9489   ; a elegir
apretadas_todas:
	pop hl			;948b
apretadas_fin:
	pop hl			;948c
elige:		; Ordena el grupo por el tiempo que llevan sin verse
	push de			;948d
	dec b			;948e
	ld a,l			;948f
	add a,008h		;9490
	ld l,a			;9492
	ex de,hl			;9493
elige_vuelta:
	push de			;9494
	push bc			;9495
	and a			;9496   ; ningun cambio, de momento
	ex af,af'			;9497
	ld h,0edh		;9498   ; 0xED00
elige_pareja:
	ld a,(de)			;949a   ; la primera
	srl a		;949b   ; de numero a su sitio en 0xED20
	rrca			;949d
	or 020h		;949e
	ld l,a			;94a0
	ld c,(hl)			;94a1   ; lo que lleva sin verse
	inc e			;94a2
	ld a,(de)			;94a3   ; la segunda
	srl a		;94a4
	rrca			;94a6
	or 020h		;94a7
	ld l,a			;94a9
	ld a,(hl)			;94aa
	cp c			;94ab
	jr nc,elige_sigue		;94ac   ; ya estan bien
	ex af,af'			;94ae   ; ha habido un cambio
	ex de,hl			;94af
	ld a,(hl)			;94b0   ; los dos numeros, cambiados
	dec l			;94b1
	ld e,(hl)			;94b2
	ld (hl),a			;94b3
	inc l			;94b4
	ld (hl),e			;94b5
	ex de,hl			;94b6
elige_sigue:
	djnz elige_pareja		;94b7   ; otra pareja
	pop bc			;94b9
	pop de			;94ba
	ex af,af'			;94bb
	jr c,elige_vuelta		;94bc   ; otra vuelta hasta que no haya cambios
	ld a,b			;94be
	sub 003h		;94bf   ; y una mas, que siempre se queda
	ld c,a			;94c1
	ld b,004h		;94c2   ; cuatro se ven
elige_ve:
	call sprite_se_ve		;94c4   ; al sprite que toca
	djnz elige_ve		;94c7   ; cuatro
	ld b,c			;94c9
elige_no_ve:
	exx			;94ca
	ld a,0c0h		;94cb   ; las demas, fuera
	ld (bc),a			;94cd   ; y = 192
	ld a,c			;94ce
	add a,004h		;94cf
	ld c,a			;94d1
	ld a,(hl)			;94d2
	srl a		;94d3
	rrca			;94d5
	or 020h		;94d6
	ld e,a			;94d8
	ld d,0edh		;94d9
	xor a			;94db   ; y su tiempo, a cero: la proxima vez iran las primeras
	ld (de),a			;94dc   ; 0xED20 y lo que siga
	inc l			;94dd
	exx			;94de
	djnz elige_no_ve		;94df   ; todas las que sobran
	pop hl			;94e1
	jp reparte		;94e2   ; otro grupo
sprite_se_ve:		; Copia la bola al sprite que toca
	exx			;94e5
	ld e,(hl)			;94e6   ; su numero
	ld d,0ech		;94e7
	ld a,(de)			;94e9   ; y
	ld (bc),a			;94ea
	inc e			;94eb
	inc c			;94ec
	ld a,(de)			;94ed   ; x
	ld (bc),a			;94ee
	inc e			;94ef
	inc c			;94f0
	ld a,(de)			;94f1   ; dibujo
	ld (bc),a			;94f2
	inc e			;94f3
	inc c			;94f4
	ld a,(de)			;94f5   ; color
	ld (bc),a			;94f6
	inc c			;94f7
sprite_envejece:
	ld a,(hl)			;94f8   ; lo que lleva viendose
	srl a		;94f9   ; su sitio en 0xED20
	rrca			;94fb
	or 020h		;94fc
	ld e,a			;94fe
	ld d,0edh		;94ff
	ld a,(de)			;9501
	cp 005h		;9502   ; hasta cinco
	jr nc,sprite_envejece_fin		;9504   ; no pasa de ahi
	inc a			;9506
	ld (de),a			;9507   ; uno mas
sprite_envejece_fin:
	inc l			;9508
	exx			;9509
	ret			;950a
sprite_mira:		; La mira, al sprite 0: el que queda encima de todos
	exx			;950b
	ld e,(hl)			;950c   ; su numero
	ld d,0ech		;950d
	push hl			;950f
	ld hl,0ec80h		;9510   ; el primero
	ld a,(de)			;9513   ; y
	ld (hl),a			;9514
	inc e			;9515
	inc l			;9516
	ld a,(de)			;9517   ; x
	ld (hl),a			;9518
	inc e			;9519
	inc l			;951a
	ld a,(de)			;951b   ; dibujo
	ld (hl),a			;951c
	inc e			;951d
	inc l			;951e
	ld a,(de)			;951f   ; color
	ld (hl),a			;9520
	pop hl			;9521
	jr sprite_envejece		;9522   ; y envejece como las demas
pon_ganchos:
	di			;9524
	ld a,0c3h		;9525   ; el codigo de `jp`
	ld (0fd9fh),a		;9527   ; H.TIMI
	ld (0fda4h),a		;952a   ; H.CHPU
	ld hl,interrupcion		;952d   ; una vez por cuadro
	ld (0fda0h),hl		;9530   ; 0xFDA0
	ld hl,0859eh		;9533   ; y en cada letra
	ld (0fda5h),hl		;9536   ; 0xFDA5
	xor a			;9539
	ld (0e828h),a		;953a   ; la primera pasada
	ei			;953d
	ret			;953e
quita_ganchos:
	di			;953f
	ld a,0c9h		;9540   ; el codigo de `ret`
	ld (0fd9fh),a		;9542   ; H.TIMI
	ld (0fda4h),a		;9545   ; H.CHPU
	ei			;9548
	ret			;9549

; ----------------------------------------------------------------------
; DATOS antes_del_basic: El cero que tiene que ir delante de la primera linea
;   0x954a..0x954b  (1 bytes)

; ----------------------------------------------------------------------
; ===== EL PROGRAMA EN BASIC =====
; ----------------------------------------------------------------------
DATA_antes_del_basic:
	defb 000h	; 954a

; ----------------------------------------------------------------------
; DATOS basic_100: 100 CLEAR 300,&HE7FF:ON STOP GOSUB 120:ON ERROR GOTO
;   720:DEFINT A-Y:DIM X,Y,JY(1),B(6),ZC(1):DEF
;   FNV$(X)=MID$(STR$(X),2):_SYSI:FR=120:NS=20:SW=1000:LP=30:TI$="SUPER
;   BILLIARDS":PLAY "V9":WIDTH 31:KEY OFF:LOCATE 13,23:PRINT "(C)1983 HAL
;   Japan";  --  Lo que solo se hace una vez: aparta memoria para la parte en
;   código máquina, CTRL+STOP lleva a la línea 120 y un error a la 720. Todas
;   las variables son enteras menos Z y ZC (los puntos). El rozamiento, los
;   tiros, los puntos para ganar y la tronera de la suerte, como vienen de
;   fábrica
;   0x954b..0x95f4  (169 bytes)
DATA_basic_100:
	defw 095f4h,00064h	; 954b  -> DATA_basic_110 0x0064
	defb 092h,01ch,02ch,001h,02ch,00ch,0ffh,0e7h,03ah,095h,090h,08dh,00eh,078h,000h,03ah	; 954f  ..,.,...:....x.:
	defb 095h,0a6h,089h,00eh,0d0h,002h,03ah,0ach,041h,0f2h,059h,03ah,086h,058h,02ch,059h	; 955f  ......:.A.Y:.X,Y
	defb 02ch,04ah,059h,028h,012h,029h,02ch,042h,028h,017h,029h,02ch,05ah,043h,028h,012h	; 956f  ,JY(.),B(.),ZC(.
	defb 029h,03ah,097h,0deh,056h,024h,028h,058h,029h,0efh,0ffh,083h,028h,0ffh,093h,028h	; 957f  ):..V$(X)...(..(
	defb 058h,029h,02ch,013h,029h,03ah,05fh,053h,059h,053h,049h,03ah,046h,052h,0efh,00fh	; 958f  X),.):_SYSI:FR..
	defb 078h,03ah,04eh,053h,0efh,00fh,014h,03ah,053h,057h,0efh,01ch,0e8h,003h,03ah,04ch	; 959f  x:NS...:SW....:L
	defb 050h,0efh,00fh,01eh,03ah,054h,049h,024h,0efh,022h,053h,055h,050h,045h,052h,020h	; 95af  P...:TI$."SUPER 
	defb 042h,049h,04ch,04ch,049h,041h,052h,044h,053h,022h,03ah,0c1h,022h,056h,039h,022h	; 95bf  BILLIARDS":."V9"
	defb 03ah,0a0h,00fh,01fh,03ah,0cch,0ebh,03ah,0d8h,00fh,00dh,02ch,00fh,017h,03ah,091h	; 95cf  :...:..:...,..:.
	defb 022h,028h,043h,029h,031h,039h,038h,033h,020h,048h,041h,04ch,020h,04ah,061h,070h	; 95df  "(C)1983 HAL Jap
	defb 061h,06eh,022h,03bh,000h	; 95ef

; ----------------------------------------------------------------------
; DATOS basic_110: 110 D=-1:GM=0:NT=0:DZ=0:LOCATE 1,22:PRINT "Hit [space] or
;   [trigger]":GOTO 310  --  La demostración: D vale -1 y no hay tiros. El
;   título, en la mesa
;   0x95f4..0x9633  (63 bytes)
DATA_basic_110:
	defw 09633h,0006eh	; 95f4  -> DATA_basic_120 0x006e
	defb 044h,0efh,0f2h,012h,03ah,047h,04dh,0efh,011h,03ah,04eh,054h,0efh,011h,03ah,044h	; 95f8  D...:GM..:NT..:D
	defb 05ah,0efh,011h,03ah,0d8h,012h,02ch,00fh,016h,03ah,091h,022h,048h,069h,074h,020h	; 9608  Z..:..,..:."Hit 
	defb 05bh,073h,070h,061h,063h,065h,05dh,020h,06fh,072h,020h,05bh,074h,072h,069h,067h	; 9618  [space] or [trig
	defb 067h,065h,072h,05dh,022h,03ah,089h,00dh,0c6h,099h,000h	; 9628  ger]":.....

; ----------------------------------------------------------------------
; DATOS basic_120: 120 JY(0)=0:RETURN 130  --  CTRL+STOP: el jugador 1 se
;   queda con el teclado, y al menú
;   0x9633..0x9645  (18 bytes)
DATA_basic_120:
	defw 09645h,00078h	; 9633  -> DATA_basic_130 0x0078
	defb 04ah,059h,028h,011h,029h,0efh,011h,03ah,08eh,020h,00dh,044h,096h,000h	; 9637  JY(.)..:. .D..

; ----------------------------------------------------------------------
; DATOS basic_130: 130
;   _SOFF:_POCKET(0):_SCRI:T$=STRING$(6,28):Q$=CHR$(9):W$=Q$+STRING$(3,29):LOCATE
;   1,22:PRINT SPC(25):LOCATE 4,3:PRINT TI$:PRINT:PRINT T$"PLAY
;   GAME":PRINT:PRINT T$"Friction"Q$W$FR:PRINT T$T$"(0-128)":PRINT T$"No. of
;   shots"W$NS:PRINT T$T$"(9-99)"  --  El menú: la mesa vacía y los valores
;   que hay
;   0x9645..0x96f2  (173 bytes)
DATA_basic_130:
	defw 096f2h,00082h	; 9645  -> DATA_basic_140 0x0082
	defb 05fh,053h,04fh,046h,046h,03ah,05fh,050h,04fh,043h,04bh,045h,054h,028h,011h,029h	; 9649  _SOFF:_POCKET(.)
	defb 03ah,05fh,053h,043h,052h,049h,03ah,054h,024h,0efh,0e3h,028h,017h,02ch,00fh,01ch	; 9659  :_SCRI:T$..(.,..
	defb 029h,03ah,051h,024h,0efh,0ffh,096h,028h,01ah,029h,03ah,057h,024h,0efh,051h,024h	; 9669  ):Q$...(.):W$.Q$
	defb 0f1h,0e3h,028h,014h,02ch,00fh,01dh,029h,03ah,0d8h,012h,02ch,00fh,016h,03ah,091h	; 9679  ..(.,..):..,..:.
	defb 0dfh,00fh,019h,029h,03ah,0d8h,015h,02ch,014h,03ah,091h,054h,049h,024h,03ah,091h	; 9689  ...):..,.:.TI$:.
	defb 03ah,091h,054h,024h,022h,050h,04ch,041h,059h,020h,047h,041h,04dh,045h,022h,03ah	; 9699  :.T$"PLAY GAME":
	defb 091h,03ah,091h,054h,024h,022h,046h,072h,069h,063h,074h,069h,06fh,06eh,022h,051h	; 96a9  .:.T$"Friction"Q
	defb 024h,057h,024h,046h,052h,03ah,091h,054h,024h,054h,024h,022h,028h,030h,02dh,031h	; 96b9  $W$FR:.T$T$"(0-1
	defb 032h,038h,029h,022h,03ah,091h,054h,024h,022h,04eh,06fh,02eh,020h,06fh,066h,020h	; 96c9  28)":.T$"No. of 
	defb 073h,068h,06fh,074h,073h,022h,057h,024h,04eh,053h,03ah,091h,054h,024h,054h,024h	; 96d9  shots"W$NS:.T$T$
	defb 022h,028h,039h,02dh,039h,039h,029h,022h,000h	; 96e9  "(9-99)".

; ----------------------------------------------------------------------
; DATOS basic_140: 140 PRINT T$"Score to win"W$SW:PRINT T$T$"(10-9999)":PRINT
;   T$"Lucky Pocket"W$LP:PRINT T$T$"(0-100)":PRINT T$"Place
;   cueball"W$;-QS:PRINT T$T$"(0-1)":ERASE ZC:DIM ZC(1):MC=0:MN=1  --  El
;   resto del menú. Pone a cero los puntos, y el cursor en PLAY GAME
;   0x96f2..0x977d  (139 bytes)
DATA_basic_140:
	defw 0977dh,0008ch	; 96f2  -> DATA_basic_150 0x008c
	defb 091h,054h,024h,022h,053h,063h,06fh,072h,065h,020h,074h,06fh,020h,077h,069h,06eh	; 96f6  .T$"Score to win
	defb 022h,057h,024h,053h,057h,03ah,091h,054h,024h,054h,024h,022h,028h,031h,030h,02dh	; 9706  "W$SW:.T$T$"(10-
	defb 039h,039h,039h,039h,029h,022h,03ah,091h,054h,024h,022h,04ch,075h,063h,06bh,079h	; 9716  9999)":.T$"Lucky
	defb 020h,050h,06fh,063h,06bh,065h,074h,022h,057h,024h,04ch,050h,03ah,091h,054h,024h	; 9726   Pocket"W$LP:.T$
	defb 054h,024h,022h,028h,030h,02dh,031h,030h,030h,029h,022h,03ah,091h,054h,024h,022h	; 9736  T$"(0-100)":.T$"
	defb 050h,06ch,061h,063h,065h,020h,063h,075h,065h,062h,061h,06ch,06ch,022h,057h,024h	; 9746  Place cueball"W$
	defb 03bh,0f2h,051h,053h,03ah,091h,054h,024h,054h,024h,022h,028h,030h,02dh,031h,029h	; 9756  ;.QS:.T$T$"(0-1)
	defb 022h,03ah,0a5h,05ah,043h,03ah,086h,05ah,043h,028h,012h,029h,03ah,04dh,043h,0efh	; 9766  ":.ZC:.ZC(.):MC.
	defb 011h,03ah,04dh,04eh,0efh,012h,000h	; 9776

; ----------------------------------------------------------------------
; DATOS basic_150: 150 LOCATE 5,2*MN+3:PRINT ">"CHR$(29);:_JOY(JY(0);X):IF X
;   THEN MC=0:PRINT " ":IF X=1 THEN MN=(MN+4) MOD 6+1 ELSE IF X>1 THEN MN=MN
;   MOD 6+1  --  El cursor. Arriba (1) va a la de antes; cualquier otra
;   dirección, a la siguiente. Son seis y da la vuelta
;   0x977d..0x97d5  (88 bytes)
DATA_basic_150:
	defw 097d5h,00096h	; 977d  -> DATA_basic_160 0x0096
	defb 0d8h,016h,02ch,013h,0f3h,04dh,04eh,0f1h,014h,03ah,091h,022h,03eh,022h,0ffh,096h	; 9781  ..,..MN..:.">"..
	defb 028h,00fh,01dh,029h,03bh,03ah,05fh,04ah,04fh,059h,028h,04ah,059h,028h,011h,029h	; 9791  (..);:_JOY(JY(.)
	defb 03bh,058h,029h,03ah,08bh,058h,0dah,04dh,043h,0efh,011h,03ah,091h,022h,020h,022h	; 97a1  ;X):.X.MC..:." "
	defb 03ah,08bh,058h,0efh,012h,0dah,04dh,04eh,0efh,028h,04dh,04eh,0f1h,015h,029h,0fbh	; 97b1  :.X...MN.(MN..).
	defb 017h,0f1h,012h,03ah,0a1h,08bh,058h,0eeh,012h,0dah,04dh,04eh,0efh,04dh,04eh,0fbh	; 97c1  ...:..X...MN.MN.
	defb 017h,0f1h,012h,000h	; 97d1

; ----------------------------------------------------------------------
; DATOS basic_160: 160 _TRIG(JY(0);X):IF X THEN 180  --  Pulsado: a lo elegido
;   0x97d5..0x97ef  (26 bytes)
DATA_basic_160:
	defw 097efh,000a0h	; 97d5  -> DATA_basic_170 0x00a0
	defb 05fh,054h,052h,049h,047h,028h,04ah,059h,028h,011h,029h,03bh,058h,029h,03ah,08bh	; 97d9  _TRIG(JY(.);X):.
	defb 058h,0dah,00dh,014h,098h,000h	; 97e9

; ----------------------------------------------------------------------
; DATOS basic_170: 170 IF MC>500 THEN 110 ELSE MC=MC+1:Z=RND(1):GOTO 150  --
;   Tras 500 vueltas sin tocar nada, la demostración. Mientras espera, gasta
;   números al azar
;   0x97ef..0x9815  (38 bytes)
DATA_basic_170:
	defw 09815h,000aah	; 97ef  -> DATA_basic_180 0x00aa
	defb 08bh,04dh,043h,0eeh,01ch,0f4h,001h,0dah,00dh,0f3h,095h,03ah,0a1h,04dh,043h,0efh	; 97f3  .MC........:.MC.
	defb 04dh,043h,0f1h,012h,03ah,05ah,0efh,0ffh,088h,028h,012h,029h,03ah,089h,00dh,07ch	; 9803  MC..:Z...(.):..|
	defb 097h,000h	; 9813

; ----------------------------------------------------------------------
; DATOS basic_180: 180 IF MN>1 THEN 240  --  Del 2 al 6 son valores que se
;   cambian
;   0x9815..0x9823  (14 bytes)
DATA_basic_180:
	defw 09823h,000b4h	; 9815  -> DATA_basic_190 0x00b4
	defb 08bh,04dh,04eh,0eeh,012h,0dah,00dh,0eeh,098h,000h	; 9819  .MN.......

; ----------------------------------------------------------------------
; DATOS basic_190: 190 LOCATE 16,5:PRINT GM+1:_JOY(JY(0);X):IF X THEN GM=1-GM
;   --  PLAY GAME: cualquier dirección cambia entre uno y dos jugadores
;   0x9823..0x984c  (41 bytes)
DATA_basic_190:
	defw 0984ch,000beh	; 9823  -> DATA_basic_200 0x00be
	defb 0d8h,00fh,010h,02ch,016h,03ah,091h,047h,04dh,0f1h,012h,03ah,05fh,04ah,04fh,059h	; 9827  ...,.:.GM..:_JOY
	defb 028h,04ah,059h,028h,011h,029h,03bh,058h,029h,03ah,08bh,058h,0dah,047h,04dh,0efh	; 9837  (JY(.);X):.X.GM.
	defb 012h,0f2h,047h,04dh,000h	; 9847

; ----------------------------------------------------------------------
; DATOS basic_200: 200 _TRIG(JY(0);X):IF NOT X THEN 190  --  Hasta que se
;   pulsa
;   0x984c..0x9867  (27 bytes)
DATA_basic_200:
	defw 09867h,000c8h	; 984c  -> DATA_basic_210 0x00c8
	defb 05fh,054h,052h,049h,047h,028h,04ah,059h,028h,011h,029h,03bh,058h,029h,03ah,08bh	; 9850  _TRIG(JY(.);X):.
	defb 0e0h,058h,0dah,00dh,022h,098h,000h	; 9860

; ----------------------------------------------------------------------
; DATOS basic_210: 210 IF GM=0 THEN 230 ELSE FOR I=0 TO 999:NEXT:LOCATE
;   5,5:PRINT "Player2,Hit trigger"  --  Con dos, el segundo tiene que decir
;   con qué juega
;   0x9867..0x989d  (54 bytes)
DATA_basic_210:
	defw 0989dh,000d2h	; 9867  -> DATA_basic_220 0x00d2
	defb 08bh,047h,04dh,0efh,011h,0dah,00dh,0c5h,098h,03ah,0a1h,082h,049h,0efh,011h,0d9h	; 986b  .GM......:..I...
	defb 01ch,0e7h,003h,03ah,083h,03ah,0d8h,016h,02ch,016h,03ah,091h,022h,050h,06ch,061h	; 987b  ...:.:..,.:."Pla
	defb 079h,065h,072h,032h,02ch,048h,069h,074h,020h,074h,072h,069h,067h,067h,065h,072h	; 988b  yer2,Hit trigger
	defb 022h,000h	; 989b

; ----------------------------------------------------------------------
; DATOS basic_220: 220 FOR I=0 TO 3:_TRIG(I;X):IF X THEN JY(1)=I ELSE
;   NEXT:GOTO 220  --  El que pulse: 0 el teclado, 1 y 2 los mandos, 3 el
;   trackball del puerto 2
;   0x989d..0x98c6  (41 bytes)
DATA_basic_220:
	defw 098c6h,000dch	; 989d  -> DATA_basic_230 0x00dc
	defb 082h,049h,0efh,011h,0d9h,014h,03ah,05fh,054h,052h,049h,047h,028h,049h,03bh,058h	; 98a1  .I....:_TRIG(I;X
	defb 029h,03ah,08bh,058h,0dah,04ah,059h,028h,012h,029h,0efh,049h,03ah,0a1h,083h,03ah	; 98b1  ):.X.JY(.).I:..:
	defb 089h,00dh,09ch,098h,000h	; 98c1

; ----------------------------------------------------------------------
; DATOS basic_230: 230 NT=NS:LV=1:D=0:PL=0:LOCATE 0,20:PRINT SPC(90):GOTO 310
;   --  Empieza la partida: nivel 1
;   0x98c6..0x98ef  (41 bytes)
DATA_basic_230:
	defw 098efh,000e6h	; 98c6  -> DATA_basic_240 0x00e6
	defb 04eh,054h,0efh,04eh,053h,03ah,04ch,056h,0efh,012h,03ah,044h,0efh,011h,03ah,050h	; 98ca  NT.NS:LV..:D..:P
	defb 04ch,0efh,011h,03ah,0d8h,011h,02ch,00fh,014h,03ah,091h,0dfh,00fh,05ah,029h,03ah	; 98da  L..:..,..:...Z):
	defb 089h,00dh,0c6h,099h,000h	; 98ea

; ----------------------------------------------------------------------
; DATOS basic_240: 240 IF INKEY$<>"" THEN 240 ELSE LOCATE 1,22:LINE INPUT "Set
;   value_";V$:V=VAL(V$):ON MN-1 GOSUB 260,270,280,290,300  --  Un valor
;   nuevo, escrito con el teclado
;   0x98ef..0x993a  (75 bytes)
DATA_basic_240:
	defw 0993ah,000f0h	; 98ef  -> DATA_basic_250 0x00f0
	defb 08bh,0ech,0f0h,0eeh,022h,022h,0dah,00dh,0eeh,098h,03ah,0a1h,0d8h,012h,02ch,00fh	; 98f3  ....""....:...,.
	defb 016h,03ah,0afh,085h,022h,053h,065h,074h,020h,076h,061h,06ch,075h,065h,05fh,022h	; 9903  .:.."Set value_"
	defb 03bh,056h,024h,03ah,056h,0efh,0ffh,094h,028h,056h,024h,029h,03ah,095h,04dh,04eh	; 9913  ;V$:V...(V$):.MN
	defb 0f2h,012h,08dh,00dh,042h,099h,02ch,00dh,05ch,099h,02ch,00dh,076h,099h,02ch,00dh	; 9923  ....B.,.\.,.v.,.
	defb 092h,099h,02ch,00dh,0ach,099h,000h	; 9933

; ----------------------------------------------------------------------
; DATOS basic_250: 250 GOTO 130  --  Y otra vez el menú
;   0x993a..0x9943  (9 bytes)
DATA_basic_250:
	defw 09943h,000fah	; 993a  -> DATA_basic_260 0x00fa
	defb 089h,00dh,044h,096h,000h	; 993e

; ----------------------------------------------------------------------
; DATOS basic_260: 260 IF V<0 OR V>128 THEN BEEP:RETURN ELSE FR=V:RETURN  --
;   El rozamiento, de 0 a 128. Si no vale, un pitido
;   0x9943..0x995d  (26 bytes)
DATA_basic_260:
	defw 0995dh,00104h	; 9943  -> DATA_basic_270 0x0104
	defb 08bh,056h,0f0h,011h,0f7h,056h,0eeh,00fh,080h,0dah,0c0h,03ah,08eh,03ah,0a1h,046h	; 9947  .V...V.....:.:.F
	defb 052h,0efh,056h,03ah,08eh,000h	; 9957

; ----------------------------------------------------------------------
; DATOS basic_270: 270 IF V<9 OR V>99 THEN BEEP:RETURN ELSE NS=V:RETURN  --
;   Los tiros, de 9 a 99
;   0x995d..0x9977  (26 bytes)
DATA_basic_270:
	defw 09977h,0010eh	; 995d  -> DATA_basic_280 0x010e
	defb 08bh,056h,0f0h,01ah,0f7h,056h,0eeh,00fh,063h,0dah,0c0h,03ah,08eh,03ah,0a1h,04eh	; 9961  .V...V..c..:.:.N
	defb 053h,0efh,056h,03ah,08eh,000h	; 9971

; ----------------------------------------------------------------------
; DATOS basic_280: 280 IF V<10 OR V>9999 THEN BEEP:RETURN ELSE SW=V:RETURN  --
;   Los puntos para ganar, de 10 a 9.999. Solo cuentan con dos jugadores
;   0x9977..0x9993  (28 bytes)
DATA_basic_280:
	defw 09993h,00118h	; 9977  -> DATA_basic_290 0x0118
	defb 08bh,056h,0f0h,00fh,00ah,0f7h,056h,0eeh,01ch,00fh,027h,0dah,0c0h,03ah,08eh,03ah	; 997b  .V....V...'..:.:
	defb 0a1h,053h,057h,0efh,056h,03ah,08eh,000h	; 998b  .SW.V:..

; ----------------------------------------------------------------------
; DATOS basic_290: 290 IF V<0 OR V>100 THEN BEEP:RETURN ELSE LP=V:RETURN  --
;   Cada cuánto sale la tronera de la suerte, de 0 a 100
;   0x9993..0x99ad  (26 bytes)
DATA_basic_290:
	defw 099adh,00122h	; 9993  -> DATA_basic_300 0x0122
	defb 08bh,056h,0f0h,011h,0f7h,056h,0eeh,00fh,064h,0dah,0c0h,03ah,08eh,03ah,0a1h,04ch	; 9997  .V...V..d..:.:.L
	defb 050h,0efh,056h,03ah,08eh,000h	; 99a7

; ----------------------------------------------------------------------
; DATOS basic_300: 300 IF V<0 OR V>1 THEN BEEP:RETURN ELSE QS=-V:RETURN  --
;   Si la blanca la pone el jugador (1) o el azar (0)
;   0x99ad..0x99c7  (26 bytes)
DATA_basic_300:
	defw 099c7h,0012ch	; 99ad  -> DATA_basic_310 0x012c
	defb 08bh,056h,0f0h,011h,0f7h,056h,0eeh,012h,0dah,0c0h,03ah,08eh,03ah,0a1h,051h,053h	; 99b1  .V...V....:.:.QS
	defb 0efh,0f2h,056h,03ah,08eh,000h	; 99c1

; ----------------------------------------------------------------------
; DATOS basic_310: 310 CT=NT:PQ=-1:_FIELDI:IF D THEN LOCATE 7,5:PRINT
;   TI$:LOCATE 8,13:PRINT "by S.Matsuoka":LOCATE 11,14:PRINT "M.Kanai":LOCATE
;   11,15:PRINT "S.Iwata"  --  Una mesa nueva, con las seis bolas. En la
;   demostración, el título y los nombres
;   0x99c7..0x9a27  (96 bytes)
DATA_basic_310:
	defw 09a27h,00136h	; 99c7  -> DATA_basic_320 0x0136
	defb 043h,054h,0efh,04eh,054h,03ah,050h,051h,0efh,0f2h,012h,03ah,05fh,046h,049h,045h	; 99cb  CT.NT:PQ...:_FIE
	defb 04ch,044h,049h,03ah,08bh,044h,0dah,0d8h,018h,02ch,016h,03ah,091h,054h,049h,024h	; 99db  LDI:.D...,.:.TI$
	defb 03ah,0d8h,019h,02ch,00fh,00dh,03ah,091h,022h,062h,079h,020h,053h,02eh,04dh,061h	; 99eb  :..,..:."by S.Ma
	defb 074h,073h,075h,06fh,06bh,061h,022h,03ah,0d8h,00fh,00bh,02ch,00fh,00eh,03ah,091h	; 99fb  tsuoka":...,..:.
	defb 022h,04dh,02eh,04bh,061h,06eh,061h,069h,022h,03ah,0d8h,00fh,00bh,02ch,00fh,00fh	; 9a0b  "M.Kanai":...,..
	defb 03ah,091h,022h,053h,02eh,049h,077h,061h,074h,061h,022h,000h	; 9a1b  :."S.Iwata".

; ----------------------------------------------------------------------
; DATOS basic_320: 320 IF NOT D THEN GOSUB 640:_POCKET(0):GOSUB 690:IF GM=0
;   AND CT<1 THEN 630  --  Cada tiro empieza aquí: los puntos, y sin tronera
;   de la suerte. Con un jugador y sin tiros, se acaba
;   0x9a27..0x9a53  (44 bytes)
DATA_basic_320:
	defw 09a53h,00140h	; 9a27  -> DATA_basic_330 0x0140
	defb 08bh,0e0h,044h,0dah,08dh,00dh,0eeh,09eh,03ah,05fh,050h,04fh,043h,04bh,045h,054h	; 9a2b  ..D.....:_POCKET
	defb 028h,011h,029h,03ah,08dh,00dh,0a3h,09fh,03ah,08bh,047h,04dh,0efh,011h,0f6h,043h	; 9a3b  (.):....:.GM...C
	defb 054h,0f0h,012h,0dah,00dh,0bfh,09eh,000h	; 9a4b  T.......

; ----------------------------------------------------------------------
; DATOS basic_330: 330 X=-1:IF PQ THEN IF QS=0 OR D THEN
;   _PLACEQ(RND(1)*48+179,RND(1)*110+61;X) ELSE M$="Place cueball":GOSUB
;   680:_PLACEQ(0,JY(PL);X):IF NOT X THEN GOSUB 710  --  Si hay que poner la
;   blanca: al azar en su zona, o donde diga el jugador
;   0x9a53..0x9ac1  (110 bytes)
DATA_basic_330:
	defw 09ac1h,0014ah	; 9a53  -> DATA_basic_340 0x014a
	defb 058h,0efh,0f2h,012h,03ah,08bh,050h,051h,0dah,08bh,051h,053h,0efh,011h,0f7h,044h	; 9a57  X...:.PQ..QS...D
	defb 0dah,05fh,050h,04ch,041h,043h,045h,051h,028h,0ffh,088h,028h,012h,029h,0f3h,00fh	; 9a67  ._PLACEQ(..(.)..
	defb 030h,0f1h,00fh,0b3h,02ch,0ffh,088h,028h,012h,029h,0f3h,00fh,06eh,0f1h,00fh,03dh	; 9a77  0...,..(.)..n..=
	defb 03bh,058h,029h,03ah,0a1h,04dh,024h,0efh,022h,050h,06ch,061h,063h,065h,020h,063h	; 9a87  ;X):.M$."Place c
	defb 075h,065h,062h,061h,06ch,06ch,022h,03ah,08dh,00dh,07dh,09fh,03ah,05fh,050h,04ch	; 9a97  ueball":..}.:_PL
	defb 041h,043h,045h,051h,028h,011h,02ch,04ah,059h,028h,050h,04ch,029h,03bh,058h,029h	; 9aa7  ACEQ(.,JY(PL);X)
	defb 03ah,08bh,0e0h,058h,0dah,08dh,00dh,0dah,09fh,000h	; 9ab7  :..X......

; ----------------------------------------------------------------------
; DATOS basic_340: 340 IF NOT X THEN 330  --  Encima de otra no vale: otra vez
;   0x9ac1..0x9acd  (12 bytes)
DATA_basic_340:
	defw 09acdh,00154h	; 9ac1  -> DATA_basic_350 0x0154
	defb 08bh,0e0h,058h,0dah,00dh,052h,09ah,000h	; 9ac5  ..X..R..

; ----------------------------------------------------------------------
; DATOS basic_350: 350 IF RND(1)*100>LP THEN SP=7 ELSE
;   SP=1+RND(1)*6:_POCKET(SP)  --  La tronera de la suerte: LP veces de cada
;   cien, una de las seis. Con 7 no hay ninguna
;   0x9acd..0x9afd  (48 bytes)
DATA_basic_350:
	defw 09afdh,0015eh	; 9acd  -> DATA_basic_360 0x015e
	defb 08bh,0ffh,088h,028h,012h,029h,0f3h,00fh,064h,0eeh,04ch,050h,0dah,053h,050h,0efh	; 9ad1  ...(.)..d.LP.SP.
	defb 018h,03ah,0a1h,053h,050h,0efh,012h,0f1h,0ffh,088h,028h,012h,029h,0f3h,017h,03ah	; 9ae1  .:.SP.....(.)..:
	defb 05fh,050h,04fh,043h,04bh,045h,054h,028h,053h,050h,029h,000h	; 9af1  _POCKET(SP).

; ----------------------------------------------------------------------
; DATOS basic_360: 360 IF NOT D THEN M$="Set target":GOSUB 680  --  A apuntar
;   0x9afd..0x9b1a  (29 bytes)
DATA_basic_360:
	defw 09b1ah,00168h	; 9afd  -> DATA_basic_370 0x0168
	defb 08bh,0e0h,044h,0dah,04dh,024h,0efh,022h,053h,065h,074h,020h,074h,061h,072h,067h	; 9b01  ..D.M$."Set targ
	defb 065h,074h,022h,03ah,08dh,00dh,07dh,09fh,000h	; 9b11  et":..}..

; ----------------------------------------------------------------------
; DATOS basic_370: 370 _TARGET(JY(PL),D;X,Y):Z=SQR(X*X+Y*Y):IF Z=0 THEN GOSUB
;   710:GOTO 370  --  La mira. Z es lo lejos que está de la blanca; justo
;   encima no vale
;   0x9b1a..0x9b51  (55 bytes)
DATA_basic_370:
	defw 09b51h,00172h	; 9b1a  -> DATA_basic_380 0x0172
	defb 05fh,054h,041h,052h,047h,045h,054h,028h,04ah,059h,028h,050h,04ch,029h,02ch,044h	; 9b1e  _TARGET(JY(PL),D
	defb 03bh,058h,02ch,059h,029h,03ah,05ah,0efh,0ffh,087h,028h,058h,0f3h,058h,0f1h,059h	; 9b2e  ;X,Y):Z...(X.X.Y
	defb 0f3h,059h,029h,03ah,08bh,05ah,0efh,011h,0dah,08dh,00dh,0dah,09fh,03ah,089h,00dh	; 9b3e  .Y):.Z.......:..
	defb 019h,09bh,000h	; 9b4e

; ----------------------------------------------------------------------
; DATOS basic_380: 380 IF NOT D THEN M$="Set strength":GOSUB 680  --  La
;   fuerza
;   0x9b51..0x9b70  (31 bytes)
DATA_basic_380:
	defw 09b70h,0017ch	; 9b51  -> DATA_basic_390 0x017c
	defb 08bh,0e0h,044h,0dah,04dh,024h,0efh,022h,053h,065h,074h,020h,073h,074h,072h,065h	; 9b55  ..D.M$."Set stre
	defb 06eh,067h,074h,068h,022h,03ah,08dh,00dh,07dh,09fh,000h	; 9b65  ngth":..}..

; ----------------------------------------------------------------------
; DATOS basic_390: 390 _STRSET(JY(PL),D;S):X=X/Z*S:Y=Y/Z*S  --  El mismo
;   rumbo, con esa fuerza
;   0x9b70..0x9b98  (40 bytes)
DATA_basic_390:
	defw 09b98h,00186h	; 9b70  -> DATA_basic_400 0x0186
	defb 05fh,053h,054h,052h,053h,045h,054h,028h,04ah,059h,028h,050h,04ch,029h,02ch,044h	; 9b74  _STRSET(JY(PL),D
	defb 03bh,053h,029h,03ah,058h,0efh,058h,0f4h,05ah,0f3h,053h,03ah,059h,0efh,059h,0f4h	; 9b84  ;S):X.X.Z.S:Y.Y.
	defb 05ah,0f3h,053h,000h	; 9b94

; ----------------------------------------------------------------------
; DATOS basic_400: 400 IF NOT D THEN M$="Shoot!":GOSUB 680
;   0x9b98..0x9bb1  (25 bytes)
DATA_basic_400:
	defw 09bb1h,00190h	; 9b98  -> DATA_basic_410 0x0190
	defb 08bh,0e0h,044h,0dah,04dh,024h,0efh,022h,053h,068h,06fh,06fh,074h,021h,022h,03ah	; 9b9c  ..D.M$."Shoot!":
	defb 08dh,00dh,07dh,09fh,000h	; 9bac

; ----------------------------------------------------------------------
; DATOS basic_410: 410 _SHOT(X,Y,FR,D;B(0),JY(PL))  --  El tiro. B(0) a B(6)
;   dicen dónde ha acabado cada bola
;   0x9bb1..0x9bd1  (32 bytes)
DATA_basic_410:
	defw 09bd1h,0019ah	; 9bb1  -> DATA_basic_420 0x019a
	defb 05fh,053h,048h,04fh,054h,028h,058h,02ch,059h,02ch,046h,052h,02ch,044h,03bh,042h	; 9bb5  _SHOT(X,Y,FR,D;B
	defb 028h,011h,029h,02ch,04ah,059h,028h,050h,04ch,029h,029h,000h	; 9bc5  (.),JY(PL)).

; ----------------------------------------------------------------------
; DATOS basic_420: 420 IF D AND(JY(0)<4) THEN:GOTO 130  --  En la
;   demostración, si alguien ha pulsado, al menú; y ese será el mando del
;   jugador 1
;   0x9bd1..0x9be8  (23 bytes)
DATA_basic_420:
	defw 09be8h,001a4h	; 9bd1  -> DATA_basic_430 0x01a4
	defb 08bh,044h,0f6h,028h,04ah,059h,028h,011h,029h,0f0h,015h,029h,0dah,03ah,089h,00dh	; 9bd5  .D.(JY(.)..).:..
	defb 044h,096h,000h	; 9be5

; ----------------------------------------------------------------------
; DATOS basic_430: 430 PQ=0:OK=-1:CT=CT-1:GOSUB 690:IF B(0)>6 THEN 460  --  Un
;   tiro menos. Si la blanca sigue en la mesa (255), a contar
;   0x9be8..0x9c10  (40 bytes)
DATA_basic_430:
	defw 09c10h,001aeh	; 9be8  -> DATA_basic_440 0x01ae
	defb 050h,051h,0efh,011h,03ah,04fh,04bh,0efh,0f2h,012h,03ah,043h,054h,0efh,043h,054h	; 9bec  PQ..:OK...:CT.CT
	defb 0f2h,012h,03ah,08dh,00dh,0a3h,09fh,03ah,08bh,042h,028h,011h,029h,0eeh,017h,0dah	; 9bfc  ..:....:.B(.)...
	defb 00dh,052h,09ch,000h	; 9c0c

; ----------------------------------------------------------------------
; DATOS basic_440: 440 OK=0:PQ=-1:CT=CT-1:_SCRTCH:IF NOT D THEN
;   M$="Scratch":GOSUB 680  --  Se ha colado la blanca: otro tiro menos, las
;   que han caído vuelven y no hay puntos
;   0x9c10..0x9c45  (53 bytes)
DATA_basic_440:
	defw 09c45h,001b8h	; 9c10  -> DATA_basic_450 0x01b8
	defb 04fh,04bh,0efh,011h,03ah,050h,051h,0efh,0f2h,012h,03ah,043h,054h,0efh,043h,054h	; 9c14  OK..:PQ...:CT.CT
	defb 0f2h,012h,03ah,05fh,053h,043h,052h,054h,043h,048h,03ah,08bh,0e0h,044h,0dah,04dh	; 9c24  ..:_SCRTCH:..D.M
	defb 024h,0efh,022h,053h,063h,072h,061h,074h,063h,068h,022h,03ah,08dh,00dh,07dh,09fh	; 9c34  $."Scratch":..}.
	defb 000h	; 9c44

; ----------------------------------------------------------------------
; DATOS basic_450: 450 BO=0:GOTO 520
;   0x9c45..0x9c53  (14 bytes)
DATA_basic_450:
	defw 09c53h,001c2h	; 9c45  -> DATA_basic_460 0x01c2
	defb 042h,04fh,0efh,011h,03ah,089h,00dh,05dh,09dh,000h	; 9c49  BO..:..]..

; ----------------------------------------------------------------------
; DATOS basic_460: 460 SM=0:SS=0:BO=0:FOR I=1 TO 6:IF B(I) AND(B(I)<7) THEN
;   SM=SM+1:SS=SS+I  --  SM, cuántas han caído; SS, la suma de sus números
;   0x9c53..0x9c8c  (57 bytes)
DATA_basic_460:
	defw 09c8ch,001cch	; 9c53  -> DATA_basic_470 0x01cc
	defb 053h,04dh,0efh,011h,03ah,053h,053h,0efh,011h,03ah,042h,04fh,0efh,011h,03ah,082h	; 9c57  SM..:SS..:BO..:.
	defb 049h,0efh,012h,0d9h,017h,03ah,08bh,042h,028h,049h,029h,0f6h,028h,042h,028h,049h	; 9c67  I....:.B(I).(B(I
	defb 029h,0f0h,018h,029h,0dah,053h,04dh,0efh,053h,04dh,0f1h,012h,03ah,053h,053h,0efh	; 9c77  )..).SM.SM..:SS.
	defb 053h,053h,0f1h,049h,000h	; 9c87

; ----------------------------------------------------------------------
; DATOS basic_470: 470 IF B(I)=SP THEN BO=200  --  Una en la tronera de la
;   suerte: 200
;   0x9c8c..0x9c9f  (19 bytes)
DATA_basic_470:
	defw 09c9fh,001d6h	; 9c8c  -> DATA_basic_480 0x01d6
	defb 08bh,042h,028h,049h,029h,0efh,053h,050h,0dah,042h,04fh,0efh,00fh,0c8h,000h	; 9c90  .B(I).SP.BO....

; ----------------------------------------------------------------------
; DATOS basic_480: 480 NEXT:IF SM=0 THEN OK=0:GOTO 510  --  Ninguna: se pierde
;   el turno
;   0x9c9f..0x9cb5  (22 bytes)
DATA_basic_480:
	defw 09cb5h,001e0h	; 9c9f  -> DATA_basic_490 0x01e0
	defb 083h,03ah,08bh,053h,04dh,0efh,011h,0dah,04fh,04bh,0efh,011h,03ah,089h,00dh,04fh	; 9ca3  .:.SM...OK..:..O
	defb 09dh,000h	; 9cb3

; ----------------------------------------------------------------------
; DATOS basic_490: 490 IF D THEN 540 ELSE LOCATE 1,20:PRINT
;   "score":S=SM*SS*10:LOCATE 1,21:PRINT FNV$(SS*10)"x"FNV$(SM)"x"FNV$(LV);:IF
;   BO THEN PRINT "+"FNV$(BO*LV)  --  Los puntos: 10 por la suma por cuántas,
;   y por el nivel
;   0x9cb5..0x9d15  (96 bytes)
DATA_basic_490:
	defw 09d15h,001eah	; 9cb5  -> DATA_basic_500 0x01ea
	defb 08bh,044h,0dah,00dh,080h,09dh,03ah,0a1h,0d8h,012h,02ch,00fh,014h,03ah,091h,022h	; 9cb9  .D....:...,..:."
	defb 073h,063h,06fh,072h,065h,022h,03ah,053h,0efh,053h,04dh,0f3h,053h,053h,0f3h,00fh	; 9cc9  score":S.SM.SS..
	defb 00ah,03ah,0d8h,012h,02ch,00fh,015h,03ah,091h,0deh,056h,024h,028h,053h,053h,0f3h	; 9cd9  .:..,..:..V$(SS.
	defb 00fh,00ah,029h,022h,078h,022h,0deh,056h,024h,028h,053h,04dh,029h,022h,078h,022h	; 9ce9  ..)"x".V$(SM)"x"
	defb 0deh,056h,024h,028h,04ch,056h,029h,03bh,03ah,08bh,042h,04fh,0dah,091h,022h,02bh	; 9cf9  .V$(LV);:.BO.."+
	defb 022h,0deh,056h,024h,028h,042h,04fh,0f3h,04ch,056h,029h,000h	; 9d09  ".V$(BO.LV).

; ----------------------------------------------------------------------
; DATOS basic_500: 500 FOR I=10 TO S+BO STEP 10:PLAY
;   "M999S0O7C16M1":NEXT:ZC(PL)=ZC(PL)+S*LV+BO  --  Una nota por cada diez
;   puntos. El premio se suma sin multiplicarlo por el nivel, aunque la línea
;   490 lo enseña multiplicado
;   0x9d15..0x9d50  (59 bytes)
DATA_basic_500:
	defw 09d50h,001f4h	; 9d15  -> DATA_basic_510 0x01f4
	defb 082h,049h,0efh,00fh,00ah,0d9h,053h,0f1h,042h,04fh,0dch,00fh,00ah,03ah,0c1h,022h	; 9d19  .I....S.BO...:."
	defb 04dh,039h,039h,039h,053h,030h,04fh,037h,043h,031h,036h,04dh,031h,022h,03ah,083h	; 9d29  M999S0O7C16M1":.
	defb 03ah,05ah,043h,028h,050h,04ch,029h,0efh,05ah,043h,028h,050h,04ch,029h,0f1h,053h	; 9d39  :ZC(PL).ZC(PL).S
	defb 0f3h,04ch,056h,0f1h,042h,04fh,000h	; 9d49

; ----------------------------------------------------------------------
; DATOS basic_510: 510 IF SM=0 THEN 530
;   0x9d50..0x9d5e  (14 bytes)
DATA_basic_510:
	defw 09d5eh,001feh	; 9d50  -> DATA_basic_520 0x01fe
	defb 08bh,053h,04dh,0efh,011h,0dah,00dh,072h,09dh,000h	; 9d54  .SM....r..

; ----------------------------------------------------------------------
; DATOS basic_520: 520 FOR I=0 TO 2000+BO*10:NEXT  --  Una espera, más larga
;   con premio
;   0x9d5e..0x9d73  (21 bytes)
DATA_basic_520:
	defw 09d73h,00208h	; 9d5e  -> DATA_basic_530 0x0208
	defb 082h,049h,0efh,011h,0d9h,01ch,0d0h,007h,0f1h,042h,04fh,0f3h,00fh,00ah,03ah,083h	; 9d62  .I.......BO...:.
	defb 000h	; 9d72

; ----------------------------------------------------------------------
; DATOS basic_530: 530 IF GM=1 THEN 610  --  Con dos jugadores, a ver a quién
;   le toca
;   0x9d73..0x9d81  (14 bytes)
DATA_basic_530:
	defw 09d81h,00212h	; 9d73  -> DATA_basic_540 0x0212
	defb 08bh,047h,04dh,0efh,012h,0dah,00dh,09bh,09eh,000h	; 9d77  .GM.......

; ----------------------------------------------------------------------
; DATOS basic_540: 540 IF D THEN DZ=DZ+1:IF DZ>100 THEN JY(0)=JY:GOTO 130  --
;   La demostración se cansa a los 100 tiros
;   0x9d81..0x9da5  (36 bytes)
DATA_basic_540:
	defw 09da5h,0021ch	; 9d81  -> DATA_basic_550 0x021c
	defb 08bh,044h,0dah,044h,05ah,0efh,044h,05ah,0f1h,012h,03ah,08bh,044h,05ah,0eeh,00fh	; 9d85  .D.DZ.DZ..:.DZ..
	defb 064h,0dah,04ah,059h,028h,011h,029h,0efh,04ah,059h,03ah,089h,00dh,044h,096h,000h	; 9d95  d.JY(.).JY:..D..

; ----------------------------------------------------------------------
; DATOS basic_550: 550 _CLRBL(;X):IF X THEN 320 ELSE IF GM=0 THEN GOSUB 570
;   --  ¿Quedan bolas? Otro tiro. Si no, con un jugador, el premio
;   0x9da5..0x9dc7  (34 bytes)
DATA_basic_550:
	defw 09dc7h,00226h	; 9da5  -> DATA_basic_560 0x0226
	defb 05fh,043h,04ch,052h,042h,04ch,028h,03bh,058h,029h,03ah,08bh,058h,0dah,00dh,026h	; 9da9  _CLRBL(;X):.X..&
	defb 09ah,03ah,0a1h,08bh,047h,04dh,0efh,011h,0dah,08dh,00dh,0dah,09dh,000h	; 9db9  .:..GM........

; ----------------------------------------------------------------------
; DATOS basic_560: 560 FOR I=0 TO 3000:NEXT:GOTO 310  --  Y una mesa nueva
;   0x9dc7..0x9ddb  (20 bytes)
DATA_basic_560:
	defw 09ddbh,00230h	; 9dc7  -> DATA_basic_570 0x0230
	defb 082h,049h,0efh,011h,0d9h,01ch,0b8h,00bh,03ah,083h,03ah,089h,00dh,0c6h,099h,000h	; 9dcb  .I......:.:.....

; ----------------------------------------------------------------------
; DATOS basic_570: 570 FOR I=0 TO 999:NEXT:IF CT=0 THEN 590  --  Sin tiros de
;   sobra no hay premio
;   0x9ddb..0x9df4  (25 bytes)
DATA_basic_570:
	defw 09df4h,0023ah	; 9ddb  -> DATA_basic_580 0x023a
	defb 082h,049h,0efh,011h,0d9h,01ch,0e7h,003h,03ah,083h,03ah,08bh,043h,054h,0efh,011h	; 9ddf  .I......:.:.CT..
	defb 0dah,00dh,062h,09eh,000h	; 9def

; ----------------------------------------------------------------------
; DATOS basic_580: 580 IF NOT D THEN M$="Bonus "+FNV$(50*CT):GOSUB 680:FOR
;   I=CT-1 TO 0 STEP -1:PLAY "M999S0O8C64M1":LOCATE 23,19:PRINT
;   I:ZC(PL)=ZC(PL)+50:GOSUB 640:FOR J=0 TO 99:NEXT J,I  --  50 puntos por
;   cada tiro que sobra
;   0x9df4..0x9e63  (111 bytes)
DATA_basic_580:
	defw 09e63h,00244h	; 9df4  -> DATA_basic_590 0x0244
	defb 08bh,0e0h,044h,0dah,04dh,024h,0efh,022h,042h,06fh,06eh,075h,073h,020h,022h,0f1h	; 9df8  ..D.M$."Bonus ".
	defb 0deh,056h,024h,028h,00fh,032h,0f3h,043h,054h,029h,03ah,08dh,00dh,07dh,09fh,03ah	; 9e08  .V$(.2.CT):..}.:
	defb 082h,049h,0efh,043h,054h,0f2h,012h,0d9h,011h,0dch,0f2h,012h,03ah,0c1h,022h,04dh	; 9e18  .I.CT.......:."M
	defb 039h,039h,039h,053h,030h,04fh,038h,043h,036h,034h,04dh,031h,022h,03ah,0d8h,00fh	; 9e28  999S0O8C64M1":..
	defb 017h,02ch,00fh,013h,03ah,091h,049h,03ah,05ah,043h,028h,050h,04ch,029h,0efh,05ah	; 9e38  .,..:.I:ZC(PL).Z
	defb 043h,028h,050h,04ch,029h,0f1h,00fh,032h,03ah,08dh,00dh,0eeh,09eh,03ah,082h,04ah	; 9e48  C(PL)..2:....:.J
	defb 0efh,011h,0d9h,00fh,063h,03ah,083h,04ah,02ch,049h,000h	; 9e58  ....c:.J,I.

; ----------------------------------------------------------------------
; DATOS basic_590: 590 LV=LV+1-GM:IF NT>10 THEN NT=NT-1 ELSE IF NS<15 THEN
;   NT=NS ELSE NT=15  --  El nivel siguiente, con un tiro menos hasta llegar a
;   diez; y después, 15 (o los elegidos, si son menos)
;   0x9e63..0x9e96  (51 bytes)
DATA_basic_590:
	defw 09e96h,0024eh	; 9e63  -> DATA_basic_600 0x024e
	defb 04ch,056h,0efh,04ch,056h,0f1h,012h,0f2h,047h,04dh,03ah,08bh,04eh,054h,0eeh,00fh	; 9e67  LV.LV...GM:.NT..
	defb 00ah,0dah,04eh,054h,0efh,04eh,054h,0f2h,012h,03ah,0a1h,08bh,04eh,053h,0f0h,00fh	; 9e77  ..NT.NT..:..NS..
	defb 00fh,0dah,04eh,054h,0efh,04eh,053h,03ah,0a1h,04eh,054h,0efh,00fh,00fh,000h	; 9e87  ..NT.NS:.NT....

; ----------------------------------------------------------------------
; DATOS basic_600: 600 RETURN
;   0x9e96..0x9e9c  (6 bytes)
DATA_basic_600:
	defw 09e9ch,00258h	; 9e96  -> DATA_basic_610 0x0258
	defb 08eh,000h	; 9e9a

; ----------------------------------------------------------------------
; DATOS basic_610: 610 IF NOT OK THEN PL=1-PL  --  Si no ha metido ninguna, le
;   toca al otro
;   0x9e9c..0x9ead  (17 bytes)
DATA_basic_610:
	defw 09eadh,00262h	; 9e9c  -> DATA_basic_620 0x0262
	defb 08bh,0e0h,04fh,04bh,0dah,050h,04ch,0efh,012h,0f2h,050h,04ch,000h	; 9ea0  ..OK.PL...PL.

; ----------------------------------------------------------------------
; DATOS basic_620: 620 IF ZC(PL)<SW THEN 550  --  Nadie ha llegado a los
;   puntos: sigue
;   0x9ead..0x9ec0  (19 bytes)
DATA_basic_620:
	defw 09ec0h,0026ch	; 9ead  -> DATA_basic_630 0x026c
	defb 08bh,05ah,043h,028h,050h,04ch,029h,0f0h,053h,057h,0dah,00dh,0a4h,09dh,000h	; 9eb1  .ZC(PL).SW.....

; ----------------------------------------------------------------------
; DATOS basic_630: 630 GOSUB 640:M$="*GAME OVER*":GOSUB 680:FOR I=0 TO
;   5000:NEXT:GOTO 130  --  Se acabó
;   0x9ec0..0x9eef  (47 bytes)
DATA_basic_630:
	defw 09eefh,00276h	; 9ec0  -> DATA_basic_640 0x0276
	defb 08dh,00dh,0eeh,09eh,03ah,04dh,024h,0efh,022h,02ah,047h,041h,04dh,045h,020h,04fh	; 9ec4  ....:M$."*GAME O
	defb 056h,045h,052h,02ah,022h,03ah,08dh,00dh,07dh,09fh,03ah,082h,049h,0efh,011h,0d9h	; 9ed4  VER*":..}.:.I...
	defb 01ch,088h,013h,03ah,083h,03ah,089h,00dh,044h,096h,000h	; 9ee4  ...:.:..D..

; ----------------------------------------------------------------------
; DATOS basic_640: 640 IF CT<0 THEN CT=0
;   0x9eef..0x9efe  (15 bytes)
DATA_basic_640:
	defw 09efeh,00280h	; 9eef  -> DATA_basic_650 0x0280
	defb 08bh,043h,054h,0f0h,011h,0dah,043h,054h,0efh,011h,000h	; 9ef3  .CT...CT...

; ----------------------------------------------------------------------
; DATOS basic_650: 650 LOCATE 15,20:IF GM=0 THEN PRINT " SCORE ="ZC(0):LOCATE
;   15,21:PRINT " LEVEL"LV ELSE PRINT " PLAYER1="ZC(0):LOCATE 15,21:PRINT "
;   PLAYER2="ZC(1)  --  Los puntos y el nivel, o los puntos de los dos
;   0x9efe..0x9f5f  (97 bytes)
DATA_basic_650:
	defw 09f5fh,0028ah	; 9efe  -> DATA_basic_660 0x028a
	defb 0d8h,00fh,00fh,02ch,00fh,014h,03ah,08bh,047h,04dh,0efh,011h,0dah,091h,022h,020h	; 9f02  ...,..:.GM...." 
	defb 053h,043h,04fh,052h,045h,020h,03dh,022h,05ah,043h,028h,011h,029h,03ah,0d8h,00fh	; 9f12  SCORE ="ZC(.):..
	defb 00fh,02ch,00fh,015h,03ah,091h,022h,020h,04ch,045h,056h,045h,04ch,022h,04ch,056h	; 9f22  .,..:." LEVEL"LV
	defb 03ah,0a1h,091h,022h,020h,050h,04ch,041h,059h,045h,052h,031h,03dh,022h,05ah,043h	; 9f32  :.." PLAYER1="ZC
	defb 028h,011h,029h,03ah,0d8h,00fh,00fh,02ch,00fh,015h,03ah,091h,022h,020h,050h,04ch	; 9f42  (.):...,..:." PL
	defb 041h,059h,045h,052h,032h,03dh,022h,05ah,043h,028h,012h,029h,000h	; 9f52  AYER2="ZC(.).

; ----------------------------------------------------------------------
; DATOS basic_660: 660 IF GM=1 THEN LOCATE 15,20+PL:PRINT "*"  --  Un
;   asterisco, al que le toca
;   0x9f5f..0x9f78  (25 bytes)
DATA_basic_660:
	defw 09f78h,00294h	; 9f5f  -> DATA_basic_670 0x0294
	defb 08bh,047h,04dh,0efh,012h,0dah,0d8h,00fh,00fh,02ch,00fh,014h,0f1h,050h,04ch,03ah	; 9f63  .GM......,...PL:
	defb 091h,022h,02ah,022h,000h	; 9f73

; ----------------------------------------------------------------------
; DATOS basic_670: 670 RETURN
;   0x9f78..0x9f7e  (6 bytes)
DATA_basic_670:
	defw 09f7eh,0029eh	; 9f78  -> DATA_basic_680 0x029e
	defb 08eh,000h	; 9f7c

; ----------------------------------------------------------------------
; DATOS basic_680: 680 LOCATE 1,21:PRINT M$SPC(14-LEN(M$)):LOCATE 1,20:PRINT
;   SPC(5):RETURN  --  Escribe M$ abajo a la izquierda
;   0x9f7e..0x9fa4  (38 bytes)
DATA_basic_680:
	defw 09fa4h,002a8h	; 9f7e  -> DATA_basic_690 0x02a8
	defb 0d8h,012h,02ch,00fh,015h,03ah,091h,04dh,024h,0dfh,00fh,00eh,0f2h,0ffh,092h,028h	; 9f82  ..,..:.M$......(
	defb 04dh,024h,029h,029h,03ah,0d8h,012h,02ch,00fh,014h,03ah,091h,0dfh,016h,029h,03ah	; 9f92  M$)):..,..:...):
	defb 08eh,000h	; 9fa2

; ----------------------------------------------------------------------
; DATOS basic_690: 690 IF NOT D THEN LOCATE 14,19:IF GM=1 THEN PRINT "TO
;   WIN:"SW ELSE PRINT " SHOT ="CT  --  Los tiros que quedan, o los puntos
;   para ganar
;   0x9fa4..0x9fd5  (49 bytes)
DATA_basic_690:
	defw 09fd5h,002b2h	; 9fa4  -> DATA_basic_700 0x02b2
	defb 08bh,0e0h,044h,0dah,0d8h,00fh,00eh,02ch,00fh,013h,03ah,08bh,047h,04dh,0efh,012h	; 9fa8  ..D....,..:.GM..
	defb 0dah,091h,022h,054h,04fh,020h,057h,049h,04eh,03ah,022h,053h,057h,03ah,0a1h,091h	; 9fb8  .."TO WIN:"SW:..
	defb 022h,020h,020h,053h,048h,04fh,054h,020h,03dh,022h,043h,054h,000h	; 9fc8  "  SHOT ="CT.

; ----------------------------------------------------------------------
; DATOS basic_700: 700 RETURN
;   0x9fd5..0x9fdb  (6 bytes)
DATA_basic_700:
	defw 09fdbh,002bch	; 9fd5  -> DATA_basic_710 0x02bc
	defb 08eh,000h	; 9fd9

; ----------------------------------------------------------------------
; DATOS basic_710: 710 SOUND 7,190:PLAY "V9O2C16":RETURN  --  Eso no vale: un
;   pitido grave
;   0x9fdb..0x9ff2  (23 bytes)
DATA_basic_710:
	defw 09ff2h,002c6h	; 9fdb  -> DATA_basic_720 0x02c6
	defb 0c4h,018h,02ch,00fh,0beh,03ah,0c1h,022h,056h,039h,04fh,032h,043h,031h,036h,022h	; 9fdf  ..,..:."V9O2C16"
	defb 03ah,08eh,000h	; 9fef

; ----------------------------------------------------------------------
; DATOS basic_720: 720 _RES  --  Cualquier error: reiniciar el ordenador
;   0x9ff2..0x9ffb  (9 bytes)
DATA_basic_720:
	defw 09ffbh,002d0h	; 9ff2  -> DATA_fin_del_basic 0x02d0
	defb 05fh,052h,045h,053h,000h	; 9ff6

; ----------------------------------------------------------------------
; DATOS fin_del_basic: Una linea que empieza en 0000: se acabo el programa
;   0x9ffb..0x9ffd  (2 bytes)
DATA_fin_del_basic:
	defb 000h,000h	; 9ffb

; ----------------------------------------------------------------------
; DATOS relleno: Tres ceros
;   0x9ffd..0xa000  (3 bytes)
DATA_relleno:
	defb 000h,000h,000h	; 9ffd
