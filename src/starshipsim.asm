; ==========================================================================
; Starship Simulator - ROM de 16 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB" y la direccion de INIT, 8010h
;   0x8000..0x8010  (16 bytes)
DATA_cabecera:
	defb 041h,042h,010h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8000  AB..............

; ======================================================================
; CODIGO 0x8010..0x8258  (584 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL ARRANQUE =====
; ----------------------------------------------------------------------
inicio:
	ld hl,00000h		;8010   ; sin record
	ld (0c101h),hl		;8013   ; el record
	ld a,0c9h		;8016   ; RET en toda la pagina C0h: los ganchos no hacen nada
	ld hl,0c0ffh		;8018   ; los ganchos: todo RET
otra_partida:		; Aqui vuelve tambien la tecla DEL
	ld (hl),a			;801b   ; los ganchos: todo RET
	dec l			;801c
	jr nz,otra_partida		;801d   ; Aqui vuelve tambien la tecla DEL
otra_partida_p1:
	ld a,0c9h		;801f   ; sin gancho, mientras
	ld (0fd9fh),a		;8021   ; el gancho de la interrupcion
	ld hl,0f270h		;8024
	ld sp,hl			;8027
	call borra_la_memoria		;8028   ; Menos el record
	call prepara_la_pantalla		;802b
	call borra_la_memoria		;802e   ; Menos el record
	call prepara_la_partida		;8031
no_llega_aqui:
	jp no_llega_aqui		;8034
desempaqueta_la_cabina:
	ld hl,(0d000h)		;8037   ; para desempaquetar la cabina
	ld (0d00ah),hl		;803a   ; por que dibujo va
	ld hl,00000h		;803d
	ld (0d008h),hl		;8040   ; donde va en la pantalla
	ld (0d006h),hl		;8043   ; donde va en la pantalla
	ld hl,(0d002h)		;8046   ; lo que queda por desempaquetar
otro_trozo:
	ld a,(hl)			;8049   ; cuantas
	cp 000h		;804a   ; cero: se acabo
	jp z,ya_esta		;804c
	cp 080h		;804f   ; ¿negativo?
	jp m,casillas_iguales		;8051
	call casillas_distintas		;8054
	jr el_trozo_siguiente		;8057
casillas_iguales:
	call repite_una_casilla		;8059
el_trozo_siguiente:
	ld a,000h		;805c
	cpi		;805e   ; pasa al siguiente
	jr nz,otro_trozo		;8060
ya_esta:
	ret			;8062
repite_una_casilla:
	push hl			;8063
	ld b,a			;8064
otra_igual:
	ld hl,(0d00ah)		;8065   ; por que dibujo va
	ld a,(hl)			;8068   ; la misma, otra vez
	call pinta_una_casilla		;8069   ; De arriba abajo, columna a columna
	djnz otra_igual		;806c
	ld de,(0d00ah)		;806e   ; por que dibujo va
	inc de			;8072
	ld (0d00ah),de		;8073   ; por que dibujo va
	pop hl			;8077
	ret			;8078
casillas_distintas:
	sub 080h		;8079
	push hl			;807b
	ld b,a			;807c
otra_distinta:
	ld hl,(0d00ah)		;807d   ; por que dibujo va
	ld a,(hl)			;8080
	ld de,(0d00ah)		;8081   ; por que dibujo va
	inc de			;8085
	ld (0d00ah),de		;8086   ; por que dibujo va
	call pinta_una_casilla		;808a   ; De arriba abajo, columna a columna
	djnz otra_distinta		;808d
	pop hl			;808f
	ret			;8090
pinta_una_casilla:		; De arriba abajo, columna a columna
	ld hl,(0d006h)		;8091   ; donde va en la pantalla
	ld de,(0d008h)		;8094   ; donde va en la pantalla
	add hl,de			;8098
	ld de,(0d004h)		;8099   ; para desempaquetar
	add hl,de			;809d
	push af			;809e
	call 00053h		;809f   ; BIOS SETWRT - Enables VDP to write | donde se escribe
	pop af			;80a2
	call 0004dh		;80a3   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0d006h)		;80a6   ; donde va en la pantalla
	add a,008h		;80a9   ; ocho puntos a la derecha
	ld (0d006h),a		;80ab   ; donde va en la pantalla
	jr nc,no_cambia		;80ae
	ld a,(0d008h)		;80b0   ; donde va en la pantalla
	inc a			;80b3
	ld (0d008h),a		;80b4   ; donde va en la pantalla
	cp 008h		;80b7   ; la pantalla tiene 256 de ancho
	jr nz,no_cambia		;80b9
	ld a,000h		;80bb   ; a cero
	ld (0d008h),a		;80bd   ; donde va en la pantalla
	ld a,(0d007h)		;80c0   ; donde va en la pantalla
	inc a			;80c3
	ld (0d007h),a		;80c4   ; donde va en la pantalla
no_cambia:
	ret			;80c7
prepara_la_pantalla:
	call 00072h		;80c8   ; BIOS INIGRP - Switches to SCREEN 2 (high resolution screen with 256*192 pixels)
	call 00041h		;80cb   ; BIOS DISSCR - Inhibits the screen display
	call cada_casilla_con_su_dibujo		;80ce   ; Del 0 al 255, en los tres tercios
	call 00069h		;80d1   ; BIOS CLRSPR - Initialises all sprites
	ld de,08866h		;80d4   ; los dibujos
	ld (0d000h),de		;80d7   ; para desempaquetar la cabina
	ld de,083f6h		;80db   ; y como se reparten
	ld (0d002h),de		;80de   ; lo que queda por desempaquetar
	call desempaqueta_la_cabina		;80e2
	call letras_de_los_mandos		;80e5
	call colores_de_la_cabina		;80e8
	call 00044h		;80eb   ; BIOS ENASCR - Displays the screen
	call titulo		;80ee
	ret			;80f1
cada_casilla_con_su_dibujo:		; Del 0 al 255, en los tres tercios
	ld hl,01800h		;80f2
otra_casilla:
	ld a,l			;80f5
	call 0004dh		;80f6   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;80f9
	ld a,000h		;80fa   ; ¿es cero?
	cp l			;80fc
	jr nz,otra_casilla		;80fd
	ld a,003h		;80ff
	cp h			;8101
	jr nz,otra_casilla		;8102
	ret			;8104
diez_pitidos_sin_usar:
	ld b,010h		;8105
otro_pitido:
	push bc			;8107
	call 000c0h		;8108   ; BIOS BEEP - Generates beep
	pop bc			;810b
	dec b			;810c
	jr nz,otro_pitido		;810d
	ret			;810f
pinta_un_cuadro_de_color:		; C columnas de ancho, D filas
	ld b,000h		;8110
	sla c		;8112   ; por 2
	rl b		;8114
	sla c		;8116   ; por 2
	rl b		;8118
	sla c		;811a   ; por 2
	rl b		;811c
otra_fila:
	push bc			;811e
	push hl			;811f
	call rellena_la_VRAM		;8120   ; BC bytes, con A
	pop hl			;8123
	inc h			;8124
	pop bc			;8125
	dec d			;8126
	jr nz,otra_fila		;8127
	ret			;8129
colores_de_la_cabina:
	ld a,004h		;812a   ; fondo azul oscuro
	ld (0f3eah),a		;812c
	ld (0f3ebh),a		;812f
	ld a,00eh		;8132   ; letras grises
	ld (0f3e9h),a		;8134
	call 00062h		;8137   ; BIOS CHGCLR - Changes the screen colors
	ld a,0e4h		;813a   ; gris sobre azul
	ld hl,02000h		;813c
	ld bc,01800h		;813f
	call rellena_la_VRAM		;8142   ; BC bytes, con A
	ld a,0fch		;8145   ; la ventana, por ahora
	call color_de_toda_la_ventana		;8147
	ld a,0fch		;814a
	ld hl,03080h		;814c
	ld d,007h		;814f
	ld c,007h		;8151
	call pinta_un_cuadro_de_color		;8153   ; C columnas de ancho, D filas
	ld hl,030c0h		;8156
	ld d,007h		;8159
	ld c,007h		;815b
	call pinta_un_cuadro_de_color		;815d   ; C columnas de ancho, D filas
	ld a,0b6h		;8160   ; los cuadros de la energia
	ld hl,03050h		;8162
	ld d,007h		;8165
	ld c,005h		;8167
	call pinta_un_cuadro_de_color		;8169   ; C columnas de ancho, D filas
	ld a,0f5h		;816c
	ld hl,03040h		;816e
	ld d,007h		;8171
	ld c,002h		;8173
	call pinta_un_cuadro_de_color		;8175   ; C columnas de ancho, D filas
	ld a,0e5h		;8178
	ld hl,02208h		;817a
	ld d,015h		;817d
	ld c,006h		;817f
	call pinta_un_cuadro_de_color		;8181   ; C columnas de ancho, D filas
	ld a,0f9h		;8184   ; lo rojo
	ld hl,03708h		;8186
	ld bc,00010h		;8189   ; dos caracteres
	call rellena_la_VRAM		;818c   ; BC bytes, con A
	ld a,0f8h		;818f
	ld hl,03718h		;8191
	ld bc,00010h		;8194   ; dos caracteres
	call rellena_la_VRAM		;8197   ; BC bytes, con A
	ld a,0f6h		;819a
	ld hl,03728h		;819c
	ld bc,00010h		;819f   ; dos caracteres
	call rellena_la_VRAM		;81a2   ; BC bytes, con A
	ld a,0e1h		;81a5
	ld hl,02310h		;81a7
	ld bc,00020h		;81aa   ; 32 bytes
	call rellena_la_VRAM		;81ad   ; BC bytes, con A
	ld a,0e1h		;81b0
	ld hl,02d10h		;81b2
	ld bc,00020h		;81b5   ; 32 bytes
	call rellena_la_VRAM		;81b8   ; BC bytes, con A
	ld a,0e1h		;81bb
	ld hl,03110h		;81bd
	ld bc,00020h		;81c0   ; 32 bytes
	call rellena_la_VRAM		;81c3   ; BC bytes, con A
	ret			;81c6
estira_una_letra:		; Cada punto, con el grosor que se pida
	ld b,008h		;81c7
	ld hl,(0c700h)		;81c9   ; para apuntar
otra_linea:
	push ix		;81cc
	ld de,(0c634h)		;81ce   ; cuantos puntos de ancho de mas
otra_vez_la_misma_linea:
	ld a,(ix+000h)		;81d2   ; ocho puntos de la letra
	push de			;81d5
	ld c,008h		;81d6
	push hl			;81d8
otro_punto:
	push bc			;81d9
	sla a		;81da   ; este punto, encendido?
	call c,pinta_un_punto_gordo		;81dc
	ld bc,(0c634h)		;81df   ; cuantos puntos de ancho de mas
	add hl,bc			;81e3
	pop bc			;81e4
	dec c			;81e5
	jr nz,otro_punto		;81e6
	ld hl,(0c702h)		;81e8   ; para apuntar
	inc hl			;81eb
	ld (0c702h),hl		;81ec   ; para apuntar
	pop hl			;81ef
	or a			;81f0
	ld de,(0c130h)		;81f1   ; X del que mira; en el titulo, el grosor de la letra
	sbc hl,de		;81f5
	pop de			;81f7
	dec e			;81f8
	jr nz,otra_vez_la_misma_linea		;81f9
	pop ix		;81fb
	inc ix		;81fd
	dec b			;81ff
	jr nz,otra_linea		;8200
	ret			;8202
escribe_en_grande:
	ld (0c700h),hl		;8203   ; para apuntar
	ld hl,(0c634h)		;8206   ; cuantos puntos de ancho de mas
	add hl,hl			;8209   ; ocho lineas por el alto de la letra
	add hl,hl			;820a
	add hl,hl			;820b
	ld (0c189h),hl		;820c   ; para apuntar
otra_letra:
	push bc			;820f
	push de			;8210
	ld a,(iy+000h)		;8211   ; la letra
	inc iy		;8214
	ld l,a			;8216
	ld h,000h		;8217
	add hl,hl			;8219   ; ocho bytes cada una
	add hl,hl			;821a
	add hl,hl			;821b
	ld bc,(00004h)		;821c   ; las letras de la BIOS
	add hl,bc			;8220
	push hl			;8221
	pop ix		;8222
	ld (0c702h),de		;8224   ; para apuntar
	call estira_una_letra		;8228   ; Cada punto, con el grosor que se pida
	ld hl,(0c700h)		;822b   ; para apuntar
	ld de,(0c189h)		;822e   ; para apuntar
	add hl,de			;8232
	ld (0c700h),hl		;8233   ; para apuntar
	pop de			;8236
	pop bc			;8237
	dec c			;8238
	jr nz,otra_letra		;8239
	ret			;823b
pinta_un_punto_gordo:
	push af			;823c
	push hl			;823d
	push hl			;823e
	pop bc			;823f
	ld de,(0c702h)		;8240   ; para apuntar
	ld a,(0c634h)		;8244   ; cuantos puntos de ancho de mas
	inc a			;8247
otro_punto_2:
	push bc			;8248
	push de			;8249
	push af			;824a
	call pinta_un_punto		;824b   ; donde va
	pop af			;824e
	pop de			;824f
	pop bc			;8250
	inc bc			;8251   ; un punto mas a la derecha
	dec a			;8252
	jr nz,otro_punto_2		;8253
	pop hl			;8255
	pop af			;8256
	ret			;8257

; ----------------------------------------------------------------------
; DATOS letreros_del_titulo: "STARSHIP SIMULATOR", "ASCII CORPORATION
;   Presents", "by Gilman G. Louie", "(c)Copyright 1984" y "by NEXA
;   CORPORATION"
;   0x8258..0x82b8  (96 bytes)
DATA_letreros_del_titulo:
	defb 053h,049h,04dh,055h,04ch,041h,054h,04fh,052h,053h,054h,041h,052h,053h,048h,049h	; 8258  SIMULATORSTARSHI
	defb 050h,041h,053h,043h,049h,049h,020h,043h,04fh,052h,050h,04fh,052h,041h,054h,049h	; 8268  PASCII CORPORATI
	defb 04fh,04eh,050h,072h,065h,073h,065h,06eh,074h,073h,062h,079h,020h,047h,069h,06ch	; 8278  ONPresentsby Gil
	defb 06dh,061h,06eh,020h,047h,02eh,020h,04ch,06fh,075h,069h,065h,028h,063h,029h,043h	; 8288  man G. Louie(c)C
	defb 06fh,070h,079h,072h,069h,067h,068h,074h,020h,031h,039h,038h,034h,062h,079h,020h	; 8298  opyright 1984by 
	defb 04eh,045h,058h,041h,020h,043h,04fh,052h,050h,04fh,052h,041h,054h,049h,04fh,04eh	; 82a8  NEXA CORPORATION

; ======================================================================
; CODIGO 0x82b8..0x834f  (151 bytes)
; ======================================================================


titulo:
	ld hl,00000h		;82b8
	ld (0c130h),hl		;82bb   ; X del que mira; en el titulo, el grosor de la letra
	ld hl,00001h		;82be
	ld (0c634h),hl		;82c1   ; cuantos puntos de ancho de mas
	ld hl,00052h		;82c4
	ld de,00010h		;82c7
	ld c,011h		;82ca   ; "ASCII CORPORATION"
	ld iy,08269h		;82cc
	call escribe_en_grande		;82d0   ; C letras, desde IY
	ld de,00378h		;82d3
	ld c,008h		;82d6   ; "Presents"
	ld iy,0827ah		;82d8
	call escribe_letras		;82dc   ; IY, cuales; C, cuantas
	ld hl,00000h		;82df
	ld (0c130h),hl		;82e2   ; X del que mira; en el titulo, el grosor de la letra
	ld de,0002ch		;82e5
	ld iy,08261h		;82e8
	ld hl,00002h		;82ec
	ld (0c634h),hl		;82ef   ; cuantos puntos de ancho de mas
	ld c,008h		;82f2   ; "STARSHIP"
	ld hl,00058h		;82f4
	call escribe_en_grande		;82f7   ; C letras, desde IY
	ld hl,00050h		;82fa
	ld de,0003ch		;82fd
	ld iy,08258h		;8300   ; letreros del titulo
	ld c,009h		;8304   ; "SIMULATOR"
	call escribe_en_grande		;8306   ; C letras, desde IY
	ld de,0004ch		;8309
	ld c,012h		;830c   ; "by Gilman G. Louie"
	ld hl,00001h		;830e
	ld (0c634h),hl		;8311   ; cuantos puntos de ancho de mas
	ld (0c130h),hl		;8314   ; X del que mira; en el titulo, el grosor de la letra
	ld iy,08282h		;8317
	ld hl,00052h		;831b
	call escribe_en_grande		;831e   ; C letras, desde IY
	ld hl,00000h		;8321
	ld (0c130h),hl		;8324   ; X del que mira; en el titulo, el grosor de la letra
	ld de,00c50h		;8327
	ld c,011h		;832a   ; "(c)Copyright 1984"
	ld iy,08294h		;832c
	call escribe_letras		;8330   ; IY, cuales; C, cuantas
	ld hl,0004ah		;8333
	ld de,00068h		;8336
	ld c,013h		;8339   ; "by NEXA CORPORATION"
	ld iy,082a5h		;833b
	call escribe_en_grande		;833f   ; C letras, desde IY
	ld a,01bh		;8342   ; el muro numero 27
	ld hl,02548h		;8344
	ld d,006h		;8347
	ld c,013h		;8349
	call pinta_un_cuadro_de_color		;834b   ; C columnas de ancho, D filas
	ret			;834e

; ----------------------------------------------------------------------
; DATOS letras_de_la_cabina: "SHLD", "BEAM", "ENG", "1234" y "BMEGBT"
;   0x834f..0x8364  (21 bytes)
DATA_letras_de_la_cabina:
	defb 053h,048h,04ch,044h,042h,045h,041h,04dh,045h,04eh,047h,031h,032h,033h,034h,042h	; 834f  SHLDBEAMENG1234B
	defb 04dh,045h,047h,042h,054h	; 835f

; ======================================================================
; CODIGO 0x8364..0x83f6  (146 bytes)
; ======================================================================


letras_de_los_mandos:
	ld hl,00001h		;8364
	ld (0c634h),hl		;8367   ; cuantos puntos de ancho de mas
	dec hl			;836a
	ld (0c130h),hl		;836b   ; X del que mira; en el titulo, el grosor de la letra
	ld hl,00011h		;836e
	ld de,00018h		;8371
	ld c,004h		;8374   ; "SHLD"
	ld iy,0834fh		;8376   ; letras de la cabina
	call escribe_en_grande		;837a   ; C letras, desde IY
	ld hl,00011h		;837d
	ld de,00068h		;8380
	ld c,004h		;8383   ; "BEAM"
	call escribe_en_grande		;8385   ; C letras, desde IY
	ld hl,00015h		;8388
	ld de,00088h		;838b
	ld c,003h		;838e   ; "ENG"
	call escribe_en_grande		;8390   ; C letras, desde IY
	ld hl,00045h		;8393
	ld de,00081h		;8396
	ld c,001h		;8399   ; "1"
	call escribe_en_grande		;839b   ; C letras, desde IY
	ld hl,00045h		;839e
	ld de,00089h		;83a1
	ld c,001h		;83a4   ; "2"
	call escribe_en_grande		;83a6   ; C letras, desde IY
	ld hl,00045h		;83a9
	ld de,00091h		;83ac
	ld c,001h		;83af   ; "3"
	call escribe_en_grande		;83b1   ; C letras, desde IY
	ld hl,00045h		;83b4
	ld de,00099h		;83b7
	ld c,001h		;83ba   ; "4"
	call escribe_en_grande		;83bc   ; C letras, desde IY
	ld hl,00041h		;83bf
	ld de,000a1h		;83c2
	ld c,002h		;83c5   ; "BM", el rayo
	call escribe_en_grande		;83c7   ; C letras, desde IY
	ld hl,00041h		;83ca
	ld de,000a9h		;83cd
	ld c,002h		;83d0   ; "EG", el motor
	call escribe_en_grande		;83d2   ; C letras, desde IY
	ld hl,00041h		;83d5
	ld de,000b1h		;83d8
	ld c,002h		;83db   ; "BT", la bateria
	call escribe_en_grande		;83dd   ; C letras, desde IY
	ret			;83e0
borra_la_memoria:		; Menos el record
	ld hl,0f250h		;83e1
	ld de,(0c101h)		;83e4   ; el record
borra_otro:
	ld a,000h		;83e8   ; el muro numero 0
	ld (hl),a			;83ea
	dec hl			;83eb
	ld a,h			;83ec
	cp 0c0h		;83ed   ; hasta C0FFh
	jr nz,borra_otro		;83ef
	ld (0c101h),de		;83f1   ; el record
	ret			;83f5

; ----------------------------------------------------------------------
; DATOS cabina_empaquetada: Cuantas casillas iguales, o cuantas distintas
;   0x83f6..0x8866  (1136 bytes)
DATA_cabina_empaquetada:
	defb 047h,081h,015h,081h,009h,081h,015h,081h,009h,081h,015h,081h,009h,081h,015h,081h	; 83f6  G...............
	defb 009h,081h,015h,081h,003h,087h,015h,081h,003h,087h,015h,082h,002h,087h,015h,082h	; 8406  ................
	defb 002h,087h,015h,082h,002h,087h,015h,082h,002h,087h,015h,082h,002h,087h,015h,082h	; 8416  ................
	defb 002h,087h,015h,082h,002h,087h,015h,083h,081h,005h,082h,015h,083h,081h,005h,082h	; 8426  ................
	defb 015h,083h,081h,005h,082h,015h,083h,082h,004h,082h,015h,083h,082h,004h,082h,015h	; 8436  ................
	defb 083h,082h,004h,082h,015h,083h,082h,004h,082h,015h,083h,082h,004h,082h,015h,083h	; 8446  ................
	defb 082h,004h,082h,015h,083h,082h,004h,082h,015h,083h,082h,004h,082h,015h,083h,082h	; 8456  ................
	defb 004h,082h,015h,083h,082h,004h,082h,015h,083h,082h,004h,082h,015h,083h,082h,004h	; 8466  ................
	defb 082h,015h,083h,082h,004h,082h,015h,083h,082h,004h,082h,015h,083h,082h,004h,082h	; 8476  ................
	defb 015h,083h,082h,004h,082h,015h,083h,082h,004h,082h,015h,083h,082h,004h,082h,015h	; 8486  ................
	defb 083h,082h,004h,082h,015h,083h,082h,004h,082h,015h,083h,082h,004h,082h,015h,083h	; 8496  ................
	defb 082h,004h,082h,015h,083h,082h,004h,082h,015h,083h,088h,015h,083h,088h,015h,083h	; 84a6  ................
	defb 088h,015h,083h,082h,002h,084h,015h,083h,082h,002h,084h,015h,083h,082h,004h,082h	; 84b6  ................
	defb 015h,083h,082h,004h,082h,015h,083h,082h,004h,082h,015h,083h,082h,004h,082h,015h	; 84c6  ................
	defb 083h,082h,004h,082h,015h,083h,082h,004h,082h,015h,083h,082h,004h,082h,015h,083h	; 84d6  ................
	defb 082h,004h,082h,015h,083h,082h,004h,082h,015h,083h,082h,004h,082h,015h,081h,002h	; 84e6  ................
	defb 082h,004h,082h,015h,081h,002h,088h,015h,081h,002h,088h,015h,081h,002h,088h,015h	; 84f6  ................
	defb 081h,002h,084h,002h,082h,015h,081h,002h,088h,015h,081h,002h,082h,004h,082h,015h	; 8506  ................
	defb 081h,002h,082h,004h,082h,015h,081h,002h,082h,004h,082h,015h,081h,002h,082h,004h	; 8516  ................
	defb 082h,015h,081h,002h,082h,004h,082h,015h,081h,002h,082h,004h,082h,015h,081h,002h	; 8526  ................
	defb 082h,004h,082h,015h,081h,002h,082h,004h,082h,015h,081h,002h,082h,004h,082h,015h	; 8536  ................
	defb 081h,002h,082h,004h,082h,015h,083h,082h,004h,082h,015h,083h,088h,015h,083h,088h	; 8546  ................
	defb 015h,083h,088h,015h,083h,082h,002h,084h,015h,083h,088h,015h,083h,082h,004h,082h	; 8556  ................
	defb 015h,083h,082h,004h,082h,015h,083h,082h,004h,082h,015h,083h,082h,004h,082h,015h	; 8566  ................
	defb 083h,082h,004h,082h,015h,083h,082h,004h,082h,015h,083h,082h,004h,082h,015h,083h	; 8576  ................
	defb 082h,004h,082h,015h,083h,082h,004h,082h,015h,083h,082h,004h,082h,015h,083h,082h	; 8586  ................
	defb 004h,082h,015h,083h,084h,002h,082h,015h,083h,088h,015h,083h,088h,015h,083h,082h	; 8596  ................
	defb 002h,084h,015h,083h,082h,002h,084h,015h,083h,082h,004h,082h,015h,083h,082h,004h	; 85a6  ................
	defb 082h,015h,083h,082h,004h,082h,015h,083h,082h,004h,082h,015h,083h,082h,004h,082h	; 85b6  ................
	defb 015h,083h,082h,004h,082h,015h,083h,082h,004h,082h,015h,083h,082h,004h,082h,015h	; 85c6  ................
	defb 083h,082h,004h,082h,015h,083h,082h,004h,082h,015h,083h,082h,004h,082h,015h,083h	; 85d6  ................
	defb 082h,004h,082h,015h,083h,082h,004h,082h,015h,083h,082h,004h,082h,015h,083h,082h	; 85e6  ................
	defb 004h,082h,015h,083h,082h,004h,082h,015h,083h,082h,004h,082h,015h,083h,082h,004h	; 85f6  ................
	defb 082h,015h,083h,082h,004h,082h,007h,008h,006h,083h,082h,004h,082h,006h,081h,008h	; 8606  ................
	defb 081h,005h,083h,082h,004h,082h,007h,008h,006h,083h,082h,004h,082h,007h,008h,006h	; 8616  ................
	defb 083h,082h,004h,081h,008h,008h,006h,083h,082h,004h,081h,016h,083h,082h,004h,082h	; 8626  ................
	defb 015h,083h,082h,004h,081h,019h,082h,004h,082h,003h,081h,00ah,00ah,082h,004h,087h	; 8636  ................
	defb 008h,081h,00ah,08dh,008h,081h,00ah,088h,003h,081h,00ah,00ah,087h,019h,088h,007h	; 8646  ................
	defb 081h,007h,081h,007h,081h,082h,004h,082h,007h,081h,007h,081h,007h,081h,082h,004h	; 8656  ................
	defb 082h,002h,081h,004h,081h,007h,081h,007h,081h,082h,004h,085h,004h,081h,007h,081h	; 8666  ................
	defb 007h,081h,082h,004h,084h,005h,081h,007h,081h,007h,081h,082h,004h,084h,005h,081h	; 8676  ................
	defb 007h,081h,007h,081h,082h,004h,084h,005h,081h,007h,081h,007h,081h,082h,004h,084h	; 8686  ................
	defb 005h,081h,007h,081h,007h,081h,082h,004h,085h,004h,081h,007h,081h,007h,081h,082h	; 8696  ................
	defb 004h,085h,004h,081h,007h,081h,007h,081h,082h,004h,085h,004h,081h,007h,081h,007h	; 86a6  ................
	defb 081h,082h,004h,085h,004h,081h,007h,081h,007h,081h,082h,004h,084h,005h,081h,007h	; 86b6  ................
	defb 081h,007h,081h,082h,004h,084h,005h,081h,007h,081h,007h,081h,082h,004h,084h,005h	; 86c6  ................
	defb 081h,007h,081h,007h,081h,082h,004h,084h,005h,081h,007h,081h,007h,081h,082h,004h	; 86d6  ................
	defb 085h,004h,081h,007h,081h,007h,081h,082h,004h,085h,004h,081h,007h,081h,007h,081h	; 86e6  ................
	defb 082h,004h,082h,002h,081h,004h,081h,007h,081h,007h,081h,082h,004h,085h,004h,081h	; 86f6  ................
	defb 007h,081h,007h,081h,082h,004h,084h,005h,081h,007h,081h,007h,081h,082h,004h,084h	; 8706  ................
	defb 005h,081h,007h,081h,007h,081h,082h,004h,084h,005h,081h,007h,081h,007h,081h,082h	; 8716  ................
	defb 004h,084h,005h,081h,007h,081h,007h,081h,082h,004h,085h,004h,081h,007h,081h,007h	; 8726  ................
	defb 081h,082h,004h,085h,004h,081h,007h,081h,007h,081h,082h,004h,082h,002h,081h,004h	; 8736  ................
	defb 081h,007h,081h,007h,081h,082h,004h,085h,004h,081h,007h,081h,007h,081h,08ah,005h	; 8746  ................
	defb 081h,007h,081h,007h,081h,08ah,005h,081h,007h,081h,007h,081h,08ah,005h,081h,007h	; 8756  ................
	defb 081h,007h,081h,08ah,005h,081h,007h,081h,007h,081h,082h,004h,085h,004h,081h,007h	; 8766  ................
	defb 081h,007h,081h,082h,004h,085h,004h,081h,007h,081h,007h,081h,082h,004h,082h,002h	; 8776  ................
	defb 081h,004h,081h,007h,081h,007h,081h,082h,004h,085h,004h,081h,007h,081h,007h,081h	; 8786  ................
	defb 082h,004h,084h,005h,081h,007h,081h,007h,081h,082h,004h,084h,005h,081h,007h,081h	; 8796  ................
	defb 007h,081h,082h,004h,084h,005h,081h,007h,081h,007h,081h,082h,004h,084h,005h,081h	; 87a6  ................
	defb 007h,081h,007h,081h,082h,004h,085h,004h,081h,007h,081h,007h,081h,082h,004h,085h	; 87b6  ................
	defb 004h,081h,007h,081h,007h,081h,088h,002h,081h,004h,081h,007h,081h,007h,081h,08bh	; 87c6  ................
	defb 004h,081h,007h,081h,007h,081h,08ah,005h,081h,007h,081h,007h,081h,08ah,005h,081h	; 87d6  ................
	defb 007h,081h,007h,081h,08ah,005h,081h,007h,081h,007h,081h,08ah,005h,081h,007h,081h	; 87e6  ................
	defb 007h,081h,08bh,004h,081h,007h,081h,007h,081h,082h,004h,085h,004h,081h,007h,081h	; 87f6  ................
	defb 007h,081h,082h,004h,082h,002h,081h,004h,081h,007h,081h,007h,081h,082h,004h,085h	; 8806  ................
	defb 004h,081h,007h,081h,007h,081h,082h,004h,084h,005h,081h,007h,081h,007h,081h,082h	; 8816  ................
	defb 004h,084h,005h,081h,007h,081h,007h,081h,082h,004h,084h,005h,081h,007h,081h,007h	; 8826  ................
	defb 081h,081h,005h,084h,005h,081h,007h,081h,007h,081h,081h,006h,084h,004h,081h,007h	; 8836  ................
	defb 081h,007h,081h,007h,081h,002h,081h,004h,081h,007h,081h,007h,081h,007h,081h,007h	; 8846  ................
	defb 081h,007h,081h,007h,081h,007h,081h,007h,081h,007h,081h,007h,081h,079h,047h,000h	; 8856  .............yG.

; ----------------------------------------------------------------------
; DATOS dibujos_de_la_cabina: Los que va gastando
;   0x8866..0x9023  (1981 bytes)
DATA_dibujos_de_la_cabina:
	defb 000h,03fh,0ffh,0feh,000h,03fh,0ffh,0fah,000h,03fh,0ffh,0f2h,000h,038h,000h,002h	; 8866  .?...?...?...8..
	defb 000h,038h,000h,022h,000h,007h,0ffh,080h,007h,0ffh,080h,038h,000h,062h,000h,004h	; 8876  .8.".......8.b..
	defb 000h,080h,004h,000h,080h,038h,000h,0e2h,0ffh,000h,004h,000h,080h,004h,000h,080h	; 8886  .....8..........
	defb 038h,000h,0e2h,081h,000h,004h,000h,080h,004h,000h,080h,038h,000h,0e2h,099h,000h	; 8896  8..........8....
	defb 004h,000h,080h,004h,000h,080h,038h,000h,0e2h,089h,000h,004h,000h,080h,004h,000h	; 88a6  ......8.........
	defb 080h,038h,000h,0e2h,089h,000h,004h,000h,080h,004h,000h,080h,038h,000h,0e2h,089h	; 88b6  .8..........8...
	defb 000h,004h,000h,080h,004h,000h,080h,038h,000h,0e2h,089h,000h,004h,000h,080h,004h	; 88c6  .......8........
	defb 000h,080h,038h,000h,0e2h,0ffh,000h,001h,0ffh,0fch,038h,000h,0e2h,0ffh,000h,001h	; 88d6  ..8.......8.....
	defb 0ffh,0fch,038h,000h,0e2h,081h,000h,001h,0ffh,0fch,038h,000h,0e2h,0bdh,000h,001h	; 88e6  ..8.......8.....
	defb 0c0h,000h,004h,038h,000h,0e2h,081h,000h,001h,0cfh,0ffh,0e4h,038h,000h,0e2h,0bdh	; 88f6  ...8........8...
	defb 000h,001h,0d0h,000h,014h,038h,000h,0e2h,0a1h,000h,001h,0d0h,000h,014h,038h,000h	; 8906  .....8........8.
	defb 0e2h,0bdh,000h,001h,0d0h,000h,014h,038h,000h,0e2h,0ffh,000h,001h,0d0h,000h,014h	; 8916  .......8........
	defb 038h,000h,0e2h,0ffh,000h,001h,0d0h,000h,014h,038h,000h,0e2h,081h,000h,001h,0d0h	; 8926  8........8......
	defb 000h,014h,038h,000h,0e2h,0bdh,000h,001h,0d0h,000h,014h,038h,000h,0e2h,085h,000h	; 8936  ..8........8....
	defb 001h,0d0h,000h,014h,038h,000h,0e2h,0bdh,000h,001h,0d0h,000h,014h,038h,000h,0e2h	; 8946  ....8........8..
	defb 085h,000h,001h,0d0h,000h,014h,038h,000h,0e2h,0bdh,000h,001h,0d0h,000h,014h,038h	; 8956  ......8........8
	defb 000h,0e2h,0ffh,000h,001h,0d0h,000h,014h,038h,000h,0e2h,0ffh,000h,001h,0d0h,000h	; 8966  ........8.......
	defb 014h,038h,000h,0e2h,081h,000h,001h,0d0h,000h,014h,038h,000h,0e2h,0a1h,000h,001h	; 8976  .8........8.....
	defb 0cfh,0ffh,0e4h,038h,000h,0e2h,0a9h,000h,001h,0dfh,0ffh,0f4h,038h,000h,0e2h,0bdh	; 8986  ...8........8...
	defb 000h,001h,0dfh,0ffh,0e4h,038h,000h,0e2h,089h,000h,001h,0dfh,0ffh,0c4h,038h,000h	; 8996  .....8........8.
	defb 0e2h,089h,000h,001h,0dfh,0ffh,084h,038h,000h,0e2h,0ffh,000h,001h,0dfh,000h,084h	; 89a6  .......8........
	defb 038h,000h,0e2h,0ffh,000h,001h,0dfh,000h,084h,038h,000h,0e2h,081h,000h,001h,0dfh	; 89b6  8........8......
	defb 000h,001h,080h,000h,084h,038h,000h,0e2h,0bdh,000h,001h,0dfh,01fh,0f0h,083h,0f8h	; 89c6  .....8..........
	defb 084h,038h,000h,0e2h,081h,000h,001h,0dfh,01fh,0f0h,083h,0f8h,084h,038h,000h,0e2h	; 89d6  .8...........8..
	defb 0bdh,000h,001h,0dfh,000h,080h,000h,084h,038h,000h,0e2h,085h,000h,001h,0dfh,000h	; 89e6  ........8.......
	defb 080h,000h,084h,038h,000h,0e2h,0bdh,000h,001h,0dfh,000h,084h,038h,000h,0e2h,0ffh	; 89f6  ...8........8...
	defb 000h,001h,0dfh,0ffh,084h,038h,000h,0e2h,0ffh,000h,001h,0d8h,000h,004h,038h,000h	; 8a06  .....8........8.
	defb 0e2h,081h,000h,001h,0d0h,000h,004h,038h,000h,0e2h,0a1h,000h,001h,0c0h,000h,004h	; 8a16  .......8........
	defb 038h,000h,0e2h,0a1h,000h,001h,0dfh,0ffh,0f4h,038h,000h,0e2h,0bdh,000h,001h,0dfh	; 8a26  8........8......
	defb 0ffh,0e4h,038h,000h,0e2h,0a5h,000h,001h,0dfh,0ffh,0c4h,038h,000h,0e2h,0bdh,000h	; 8a36  ..8........8....
	defb 001h,0dfh,0ffh,084h,038h,000h,0e2h,0ffh,000h,001h,0dfh,000h,084h,038h,000h,0e2h	; 8a46  ....8........8..
	defb 000h,001h,0dfh,000h,084h,038h,000h,0e2h,000h,001h,0dfh,000h,003h,0e0h,000h,084h	; 8a56  .....8..........
	defb 038h,000h,0e2h,000h,001h,0dfh,01fh,0e0h,003h,0f8h,084h,038h,000h,0e2h,000h,001h	; 8a66  8..........8....
	defb 0dfh,01fh,0e3h,0e3h,0f8h,084h,038h,000h,0e2h,000h,001h,0dfh,000h,002h,000h,084h	; 8a76  ......8.........
	defb 038h,000h,0e2h,000h,001h,0dfh,000h,003h,0e0h,000h,084h,038h,000h,0e2h,000h,001h	; 8a86  8..........8....
	defb 0dfh,000h,084h,038h,000h,0e2h,000h,001h,0dfh,0ffh,084h,038h,000h,0e2h,000h,001h	; 8a96  ...8.......8....
	defb 0d8h,000h,004h,038h,000h,0e2h,000h,001h,0d0h,000h,004h,038h,000h,0e2h,000h,001h	; 8aa6  ...8.......8....
	defb 0c0h,000h,004h,038h,000h,0e2h,000h,001h,0dfh,0ffh,0f4h,038h,000h,0e2h,000h,001h	; 8ab6  ...8.......8....
	defb 0dfh,0ffh,0e4h,038h,000h,0e2h,000h,001h,0dfh,0ffh,0c4h,038h,000h,0e2h,000h,001h	; 8ac6  ...8.......8....
	defb 0dfh,0ffh,084h,038h,000h,0e2h,000h,001h,0dfh,000h,084h,038h,000h,0e2h,03fh,0f8h	; 8ad6  ...8.......8..?.
	defb 001h,0dfh,000h,084h,038h,000h,0e2h,07fh,0fch,001h,0dfh,000h,003h,0e0h,000h,084h	; 8ae6  ....8...........
	defb 038h,000h,0e2h,07fh,0f4h,001h,0dfh,01fh,0e0h,043h,0f8h,084h,038h,000h,0e2h,07fh	; 8af6  8........C..8...
	defb 0e4h,001h,0dfh,01fh,0e3h,0e3h,0f8h,084h,038h,000h,0e2h,078h,024h,001h,0dfh,000h	; 8b06  ........8..x$...
	defb 020h,000h,084h,038h,000h,0e2h,073h,094h,001h,0dfh,000h,003h,0e0h,000h,084h,038h	; 8b16   ..8..s........8
	defb 000h,0e2h,077h,0d4h,001h,0dfh,000h,084h,038h,000h,0e2h,073h,094h,001h,0dfh,0ffh	; 8b26  ..w.....8..s....
	defb 084h,038h,000h,0e2h,071h,014h,001h,0dch,000h,004h,038h,000h,0e2h,071h,014h,001h	; 8b36  .8..q.....8..q..
	defb 0d8h,000h,004h,038h,000h,0e2h,071h,014h,001h,0c0h,000h,004h,038h,000h,0e2h,078h	; 8b46  ...8..q.....8..x
	defb 024h,001h,0dfh,0ffh,0f4h,038h,000h,0e2h,07fh,0c4h,001h,0dfh,0ffh,0e4h,038h,000h	; 8b56  $....8........8.
	defb 0e2h,060h,004h,001h,0dfh,0ffh,0c4h,038h,000h,0e2h,040h,004h,001h,0dfh,0ffh,084h	; 8b66  .`.....8..@.....
	defb 038h,000h,0e2h,01fh,0fch,001h,0dfh,000h,084h,038h,000h,0e2h,03fh,0fch,001h,0dfh	; 8b76  8........8..?...
	defb 000h,084h,038h,000h,0e2h,07fh,0f4h,001h,0dfh,000h,002h,000h,084h,038h,000h,0e2h	; 8b86  ..8..........8..
	defb 07fh,0e4h,001h,0dfh,01fh,0e2h,023h,0f8h,084h,038h,000h,0e2h,078h,034h,001h,0dfh	; 8b96  ......#..8..x4..
	defb 01fh,0e3h,0f3h,0f8h,084h,038h,000h,0e2h,073h,094h,001h,0dfh,000h,020h,000h,084h	; 8ba6  .....8..s.... ..
	defb 038h,000h,0e2h,077h,0d4h,001h,0dfh,000h,020h,000h,084h,038h,000h,0e2h,073h,094h	; 8bb6  8..w.... ..8..s.
	defb 001h,0dfh,000h,084h,038h,000h,0e2h,071h,014h,001h,0dfh,0ffh,084h,038h,000h,0e2h	; 8bc6  ....8..q.....8..
	defb 071h,014h,001h,0d8h,000h,004h,038h,000h,0e2h,071h,014h,001h,0d0h,000h,004h,038h	; 8bd6  q.....8..q.....8
	defb 000h,0e2h,071h,014h,001h,0c0h,000h,004h,038h,000h,0e2h,078h,024h,001h,0cfh,0ffh	; 8be6  ..q.....8..x$...
	defb 0e4h,038h,000h,0e2h,07fh,0c4h,001h,0d0h,000h,014h,038h,000h,0e2h,060h,004h,001h	; 8bf6  .8........8..`..
	defb 0d0h,000h,014h,038h,000h,0e2h,040h,004h,001h,0d0h,000h,014h,038h,000h,0e2h,03fh	; 8c06  ...8..@.....8..?
	defb 0f8h,001h,0d0h,000h,014h,038h,000h,0e2h,03fh,0f8h,001h,0d0h,000h,014h,038h,000h	; 8c16  .....8..?.....8.
	defb 0e2h,07fh,0f4h,001h,0d0h,000h,014h,038h,000h,0e2h,07fh,0e4h,001h,0d0h,000h,014h	; 8c26  .......8........
	defb 038h,000h,0e2h,078h,034h,001h,0d0h,000h,014h,038h,000h,0e2h,073h,094h,001h,0d0h	; 8c36  8..x4....8..s...
	defb 000h,014h,038h,000h,0e2h,077h,0d4h,001h,0d0h,000h,014h,038h,000h,0e2h,073h,094h	; 8c46  ..8..w.....8..s.
	defb 001h,0d0h,000h,014h,038h,000h,0e2h,071h,014h,001h,0d0h,000h,014h,039h,0ffh,0e2h	; 8c56  ....8..q.....9..
	defb 071h,014h,001h,0d0h,000h,014h,03bh,0ffh,000h,0ffh,0e2h,071h,014h,001h,0d0h,000h	; 8c66  q.....;....q....
	defb 014h,03fh,0ffh,0feh,03ch,07fh,0ffh,0e2h,071h,014h,001h,0cfh,0ffh,0e4h,030h,000h	; 8c76  .?..<...q.....0.
	defb 024h,000h,002h,078h,034h,001h,0dfh,0ffh,0f4h,020h,000h,024h,000h,002h,07fh,0c4h	; 8c86  $..x4.... .$....
	defb 001h,0dfh,0ffh,0e4h,000h,03ch,000h,002h,07fh,0c4h,001h,0dfh,0ffh,0e4h,000h,002h	; 8c96  .....<..........
	defb 060h,004h,001h,0dfh,0ffh,0c4h,03fh,0ffh,0feh,040h,004h,001h,0dfh,0ffh,084h,000h	; 8ca6  `.....?..@......
	defb 001h,0dfh,000h,084h,000h,000h,000h,0ffh,000h,001h,0dfh,000h,084h,000h,000h,000h	; 8cb6  ................
	defb 000h,000h,080h,000h,001h,000h,001h,0dfh,000h,002h,040h,000h,084h,000h,000h,000h	; 8cc6  ..........@.....
	defb 000h,000h,080h,000h,001h,000h,001h,0dfh,000h,00ch,030h,000h,084h,000h,000h,000h	; 8cd6  ..........0.....
	defb 0ffh,000h,001h,0dfh,000h,070h,00eh,000h,084h,000h,001h,0dfh,00eh,080h,001h,0e0h	; 8ce6  .....p..........
	defb 084h,003h,0ffh,0c3h,0ffh,0c3h,0ffh,0c0h,001h,0dfh,000h,084h,003h,0ffh,0c3h,0ffh	; 8cf6  ................
	defb 0c3h,0ffh,0c0h,001h,0dfh,0ffh,084h,003h,0ffh,000h,080h,0c3h,000h,0c3h,000h,0c0h	; 8d06  ................
	defb 001h,0d8h,000h,004h,003h,080h,001h,000h,080h,0c3h,000h,0c3h,000h,0c0h,001h,0d0h	; 8d16  ................
	defb 000h,004h,003h,080h,001h,000h,0c3h,000h,0c3h,000h,0c0h,001h,0c0h,000h,004h,003h	; 8d26  ................
	defb 080h,001h,000h,0c3h,000h,0c3h,000h,0c0h,001h,0cfh,0ffh,0e4h,003h,080h,001h,000h	; 8d36  ................
	defb 0c3h,000h,0c3h,000h,0c0h,001h,0d0h,000h,014h,003h,080h,001h,000h,0c3h,000h,0c3h	; 8d46  ................
	defb 000h,0c0h,001h,0d0h,000h,014h,003h,080h,001h,000h,080h,0c3h,000h,0c3h,000h,0c0h	; 8d56  ................
	defb 001h,0d0h,000h,014h,003h,080h,001h,000h,080h,0c3h,000h,0c3h,000h,0c0h,001h,0d0h	; 8d66  ................
	defb 000h,014h,003h,0ffh,0ffh,000h,080h,0c3h,000h,0c3h,000h,0c0h,001h,0d0h,000h,014h	; 8d76  ................
	defb 003h,080h,001h,000h,080h,0c3h,000h,0c3h,000h,0c0h,001h,0d0h,000h,014h,003h,080h	; 8d86  ................
	defb 001h,000h,0c3h,000h,0c3h,000h,0c0h,001h,0d0h,000h,014h,003h,080h,001h,000h,0c3h	; 8d96  ................
	defb 000h,0c3h,000h,0c0h,001h,0d0h,000h,014h,003h,080h,001h,000h,0c3h,000h,0c3h,000h	; 8da6  ................
	defb 0c0h,001h,0d0h,000h,014h,003h,080h,001h,000h,0c3h,000h,0c3h,000h,0c0h,001h,0d0h	; 8db6  ................
	defb 000h,014h,003h,080h,001h,000h,080h,0c3h,000h,0c3h,000h,0c0h,001h,0d0h,000h,014h	; 8dc6  ................
	defb 003h,080h,001h,000h,080h,0c3h,000h,0c3h,000h,0c0h,001h,0d0h,000h,014h,003h,0ffh	; 8dd6  ................
	defb 000h,080h,0c3h,000h,0c3h,000h,0c0h,001h,0d0h,000h,014h,003h,080h,001h,000h,080h	; 8de6  ................
	defb 0c3h,000h,0c3h,000h,0c0h,001h,0d0h,000h,014h,003h,080h,001h,000h,0c3h,000h,0c3h	; 8df6  ................
	defb 000h,0c0h,001h,0cfh,0ffh,0e4h,003h,080h,001h,000h,0c3h,000h,0c3h,000h,0c0h,001h	; 8e06  ................
	defb 0dfh,0ffh,0f4h,003h,080h,001h,000h,0c3h,000h,0c3h,000h,0c0h,001h,0dfh,0ffh,0e4h	; 8e16  ................
	defb 003h,080h,001h,000h,0c3h,000h,0c3h,000h,0c0h,001h,0dfh,0ffh,0c4h,003h,080h,001h	; 8e26  ................
	defb 000h,080h,0c3h,000h,0c3h,000h,0c0h,001h,0dfh,0ffh,084h,003h,080h,001h,000h,080h	; 8e36  ................
	defb 0c3h,000h,0c3h,000h,0c0h,001h,0dfh,000h,084h,003h,0ffh,000h,080h,0c3h,000h,0c3h	; 8e46  ................
	defb 000h,0c0h,001h,0dfh,000h,084h,003h,080h,001h,000h,080h,0c3h,000h,0c3h,000h,0c0h	; 8e56  ................
	defb 001h,0dfh,000h,070h,00eh,000h,084h,003h,080h,001h,000h,0c3h,000h,0c3h,000h,0c0h	; 8e66  ...p............
	defb 001h,0dfh,000h,0f8h,01fh,000h,084h,003h,080h,001h,000h,0c3h,000h,0c3h,000h,0c0h	; 8e76  ................
	defb 001h,0dfh,000h,070h,00eh,000h,084h,003h,080h,001h,000h,0c3h,000h,0c3h,000h,0c0h	; 8e86  ...p............
	defb 001h,0dfh,000h,070h,00eh,000h,084h,003h,080h,001h,000h,0c3h,000h,0c3h,000h,0c0h	; 8e96  ...p............
	defb 001h,0dfh,000h,084h,003h,080h,001h,000h,080h,0c3h,000h,0c3h,000h,0c0h,001h,0dfh	; 8ea6  ................
	defb 000h,084h,003h,080h,001h,000h,080h,0c3h,000h,0c3h,000h,0c0h,001h,0dfh,0ffh,084h	; 8eb6  ................
	defb 003h,0ffh,000h,080h,0c3h,000h,0c3h,000h,0c0h,001h,0d8h,000h,004h,003h,080h,001h	; 8ec6  ................
	defb 000h,080h,0c3h,000h,0c3h,000h,0c0h,001h,0d0h,000h,004h,003h,080h,001h,000h,0c3h	; 8ed6  ................
	defb 000h,0c3h,000h,0c0h,001h,0c0h,000h,004h,003h,080h,001h,000h,0c3h,000h,0c3h,000h	; 8ee6  ................
	defb 0c0h,001h,0dfh,0ffh,0f4h,003h,080h,001h,000h,0c3h,000h,0c3h,000h,0c0h,001h,0dfh	; 8ef6  ................
	defb 0ffh,0e4h,003h,080h,001h,000h,0c3h,000h,0c3h,000h,0c0h,001h,0dfh,0ffh,084h,003h	; 8f06  ................
	defb 080h,001h,000h,080h,0c3h,000h,0c3h,000h,0c0h,001h,0dfh,0ffh,084h,003h,080h,001h	; 8f16  ................
	defb 000h,080h,0c3h,000h,0c3h,000h,0c0h,001h,0dfh,001h,0e1h,00fh,080h,084h,003h,0ffh	; 8f26  ................
	defb 000h,080h,0c3h,000h,0c3h,000h,0c0h,001h,0dfh,004h,01ch,070h,020h,084h,003h,080h	; 8f36  ...........p ...
	defb 001h,000h,080h,0c3h,000h,0c3h,000h,0c0h,001h,0dfh,000h,002h,080h,000h,084h,003h	; 8f46  ................
	defb 080h,001h,000h,0c3h,000h,0c3h,000h,0c0h,001h,0dfh,03fh,0bdh,07bh,0fch,084h,003h	; 8f56  ..........?.{...
	defb 080h,001h,000h,0c3h,000h,0c3h,000h,0c0h,001h,0dfh,000h,002h,080h,000h,084h,003h	; 8f66  ................
	defb 080h,001h,000h,0c3h,000h,0c3h,000h,0c0h,001h,0dfh,004h,01ch,070h,020h,084h,003h	; 8f76  ............p ..
	defb 080h,001h,000h,0c3h,000h,0c3h,000h,0c0h,001h,0dfh,001h,0e2h,00fh,080h,084h,003h	; 8f86  ................
	defb 080h,001h,000h,080h,0c3h,000h,0c3h,000h,0c0h,001h,0dfh,000h,084h,003h,080h,001h	; 8f96  ................
	defb 000h,080h,0c3h,000h,0c3h,000h,0c0h,001h,0dfh,0ffh,084h,003h,0ffh,000h,080h,0c3h	; 8fa6  ................
	defb 000h,0c3h,000h,0c0h,001h,0d8h,000h,004h,003h,080h,001h,000h,080h,0c3h,000h,0c3h	; 8fb6  ................
	defb 000h,0c0h,001h,0d0h,000h,004h,003h,080h,001h,000h,0c3h,000h,0c3h,000h,0c0h,001h	; 8fc6  ................
	defb 0c0h,000h,004h,003h,080h,001h,000h,0c3h,000h,0c3h,000h,0c0h,001h,0c0h,000h,004h	; 8fd6  ................
	defb 003h,080h,001h,000h,0c3h,000h,0c3h,000h,0c0h,001h,0ffh,0fch,003h,080h,001h,000h	; 8fe6  ................
	defb 0c3h,000h,0c3h,000h,0c0h,001h,000h,003h,080h,001h,000h,080h,0c3h,000h,0c3h,000h	; 8ff6  ................
	defb 0c0h,000h,003h,0ffh,000h,080h,0c3h,000h,0c3h,000h,0c0h,000h,003h,0ffh,0c3h,0ffh	; 9006  ................
	defb 0c3h,0ffh,0c0h,000h,003h,0ffh,0c3h,0ffh,0c3h,0ffh,0c0h,000h,000h	; 9016  .............

; ----------------------------------------------------------------------
; DATOS mapa_de_los_sprites: Cuantos ceros y cuantos bytes, por turno
;   0x9023..0x90e4  (193 bytes)
DATA_mapa_de_los_sprites:
	defb 003h,008h,008h,00bh,009h,007h,00ah,003h,008h,008h,008h,00bh,005h,00bh,009h,004h	; 9023  ................
	defb 008h,008h,00ch,008h,008h,008h,004h,008h,00ch,004h,008h,00bh,005h,00bh,005h,008h	; 9033  ................
	defb 00dh,003h,00ch,007h,005h,00bh,005h,008h,008h,009h,007h,00bh,006h,00ah,005h,008h	; 9043  ................
	defb 008h,008h,00bh,008h,008h,008h,005h,008h,008h,008h,009h,00ah,005h,00bh,005h,009h	; 9053  ................
	defb 008h,006h,00ah,008h,00ah,006h,00bh,002h,00bh,008h,008h,008h,008h,007h,009h,007h	; 9063  ................
	defb 009h,008h,008h,008h,00bh,002h,00dh,006h,008h,008h,008h,006h,00ah,007h,009h,007h	; 9073  ................
	defb 00ah,005h,00ch,005h,00ah,006h,00ah,006h,00ah,006h,00ah,005h,00bh,006h,00ah,006h	; 9083  ................
	defb 00bh,005h,00ah,005h,00bh,006h,00ah,005h,00bh,004h,00dh,003h,00dh,003h,00ch,004h	; 9093  ................
	defb 00dh,004h,00ch,004h,00ch,002h,00eh,002h,00ch,004h,00bh,00bh,005h,00bh,006h,004h	; 90a3  ................
	defb 00ch,007h,009h,007h,00bh,002h,00dh,005h,00ch,002h,00eh,004h,00dh,001h,00eh,003h	; 90b3  ................
	defb 00dh,002h,00eh,002h,00dh,004h,00dh,002h,00bh,008h,008h,008h,006h,00ch,004h,00ch	; 90c3  ................
	defb 002h,020h,006h,003h,00dh,004h,00ah,008h,008h,008h,006h,00ch,004h,00ch,002h,020h	; 90d3  . ............. 
	defb 0ffh	; 90e3

; ----------------------------------------------------------------------
; DATOS dibujos_de_los_sprites: Las naves, de lejos y de cerca, y los disparos
;   0x90e4..0x9390  (684 bytes)
DATA_dibujos_de_los_sprites:
	defb 0ffh,0ffh,003h,081h,0ffh,0ffh,0eah,07fh,0feh,0ffh,0ffh,0c0h,0fch,0ffh,0abh,0ffh	; 90e4  ................
	defb 03fh,01fh,001h,003h,087h,0efh,0ffh,0f8h,0f0h,0e0h,0e0h,0fch,0ffh,0ffh,0ffh,03fh	; 90f4  ?..............?
	defb 058h,07fh,07fh,057h,03fh,01fh,09fh,087h,043h,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,01fh	; 9104  X..W?...C.......
	defb 0e0h,0f0h,0f0h,000h,001h,0c3h,0f7h,0ffh,0f0h,0a0h,0c0h,0c0h,0f0h,0fch,0ffh,038h	; 9114  ...............8
	defb 030h,030h,020h,020h,010h,013h,00ch,033h,027h,08fh,0dfh,000h,03fh,00ch,007h,0cch	; 9124  00  ...3'...?...
	defb 0e4h,0f1h,0fbh,000h,0fch,030h,0e0h,01ch,00ch,00ch,004h,004h,008h,0c8h,030h,003h	; 9134  .....0........0.
	defb 00fh,03fh,0ffh,007h,00fh,00fh,000h,080h,0c3h,0efh,0ffh,00fh,005h,003h,0f8h,0f9h	; 9144  .?..............
	defb 0e1h,0c2h,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0f8h,0ffh,0ffh,0fch,01ah,0feh,0feh,0aah	; 9154  ................
	defb 0fch,007h,03fh,0ffh,0c0h,0e1h,0c7h,0ffh,01fh,00fh,007h,07fh,0ffh,0ffh,003h,03fh	; 9164  ..?............?
	defb 0ffh,0d5h,0ffh,0fch,0f8h,080h,0ffh,0ffh,0c0h,081h,0ffh,0ffh,057h,0feh,003h,007h	; 9174  ............W...
	defb 007h,001h,003h,00fh,03fh,07fh,001h,0fch,0fch,0c0h,084h,0ffh,0eah,0eah,0ffh,0d5h	; 9184  ....?...........
	defb 07fh,03fh,001h,001h,008h,0fch,054h,056h,0ffh,050h,0e0h,0c0h,0ffh,0ffh,0f0h,060h	; 9194  .?....TV.P.....`
	defb 060h,0c0h,0c0h,080h,038h,030h,030h,020h,020h,010h,013h,00ch,008h,03fh,02ah,0eah	; 91a4  `...800  ....?*.
	defb 07fh,015h,00fh,007h,010h,0fch,054h,057h,0feh,058h,0f0h,0e0h,01ch,00ch,00ch,004h	; 91b4  ......TW.X......
	defb 004h,008h,0c8h,030h,0ffh,0ffh,00fh,006h,006h,003h,003h,001h,080h,080h,010h,03fh	; 91c4  ...0...........?
	defb 02ah,06ah,0ffh,00ah,007h,003h,03fh,03fh,003h,021h,0ffh,057h,057h,0ffh,0abh,0feh	; 91d4  *j....??.!.WW...
	defb 0fch,0c0h,0e0h,0e0h,080h,0c0h,0f0h,0fch,0feh,080h,01fh,001h,000h,00fh,00ah,007h	; 91e4  ................
	defb 0f8h,0fch,0c0h,0ffh,0afh,0ffh,03fh,001h,002h,0c7h,0ffh,0f8h,0f0h,0e0h,0c0h,0f0h	; 91f4  ......?.........
	defb 0f3h,079h,020h,03fh,03fh,03fh,007h,003h,0c0h,0e0h,080h,0e0h,0fch,0ffh,0c0h,080h	; 9204  .y ???..........
	defb 0c0h,080h,049h,04bh,037h,003h,001h,003h,001h,092h,0d2h,0ech,0c0h,080h,003h,007h	; 9214  ..IK7...........
	defb 001h,007h,03fh,0ffh,003h,001h,0cfh,09eh,004h,0fch,0fch,0fch,0e0h,0c0h,003h,00fh	; 9224  ..?.............
	defb 020h,0f1h,0ffh,01fh,00fh,007h,00fh,01fh,003h,0ffh,0fah,0ffh,0feh,080h,0f8h,0c0h	; 9234   ...............
	defb 000h,0f8h,0a8h,0f0h,0c0h,080h,047h,044h,03fh,00fh,001h,003h,001h,0e2h,022h,0fch	; 9244  ......GD?.....".
	defb 0f0h,080h,0feh,008h,0ffh,0ffh,007h,010h,0dch,0ffh,0e0h,040h,073h,021h,03fh,03fh	; 9254  ...........@s!??
	defb 007h,001h,080h,000h,080h,0f8h,0c0h,080h,040h,041h,04bh,037h,003h,001h,004h,004h	; 9264  ........@AK7....
	defb 0a4h,0d8h,080h,001h,000h,001h,01fh,003h,001h,0ceh,084h,0fch,0fch,0e0h,080h,008h	; 9274  ................
	defb 03bh,0ffh,007h,002h,07fh,010h,0ffh,0ffh,0e0h,040h,040h,047h,03ch,00fh,001h,004h	; 9284  ;........@@G<...
	defb 004h,0c4h,078h,0e0h,073h,021h,03fh,007h,040h,0f8h,080h,002h,01fh,001h,07ch,010h	; 9294  ..x.s!?.@.....|.
	defb 0fch,00eh,008h,009h,007h,001h,010h,090h,0e0h,080h,002h,001h,040h,080h,020h,020h	; 92a4  ............@.  
	defb 0ffh,070h,001h,003h,01fh,0ffh,00fh,003h,001h,001h,003h,006h,003h,080h,0c0h,0f1h	; 92b4  .p..............
	defb 0ffh,0f0h,0c0h,080h,080h,0c0h,060h,0c0h,004h,004h,0ffh,00eh,001h,043h,0ffh,043h	; 92c4  ......`......C.C
	defb 000h,000h,001h,080h,0c2h,0ffh,0c2h,000h,000h,080h,021h,03fh,080h,0c2h,0feh,000h	; 92d4  ..........!?....
	defb 080h,004h,007h,090h,0f0h,000h,080h,003h,080h,0e0h,080h,001h,001h,080h,080h,001h	; 92e4  ................
	defb 001h,002h,001h,080h,0c0h,002h,003h,006h,009h,003h,00dh,006h,002h,080h,060h,040h	; 92f4  ..............`@
	defb 0b0h,0a0h,010h,060h,080h,002h,004h,00bh,014h,022h,015h,029h,016h,035h,00ch,005h	; 9304  ...`.....".).5..
	defb 003h,080h,0d0h,058h,0a4h,058h,0ach,094h,044h,018h,0a8h,090h,040h,002h,01ah,007h	; 9314  ...X.X..D...@...
	defb 069h,056h,016h,0c9h,0abh,013h,0c5h,0aah,016h,055h,028h,00eh,005h,0a0h,048h,024h	; 9324  iV.......U(...H$
	defb 09ah,0e4h,05ah,0a9h,0d5h,0d2h,08ah,071h,0a6h,024h,090h,048h,0a0h,001h,003h,003h	; 9334  ..Z....q.$.H....
	defb 080h,040h,080h,080h,003h,003h,005h,00dh,003h,00ah,005h,002h,040h,060h,040h,090h	; 9344  .@..........@`@.
	defb 0b0h,0d0h,0a0h,0c0h,003h,004h,01bh,016h,029h,015h,029h,015h,029h,03ah,025h,01bh	; 9354  ........).).):%.
	defb 008h,002h,040h,0a0h,058h,0b4h,058h,0c4h,0a8h,054h,048h,028h,090h,0c0h,004h,01bh	; 9364  ..@.X.X..TH(....
	defb 024h,031h,04ah,064h,095h,0cbh,01bh,0b1h,0dah,023h,054h,00ah,012h,005h,00ch,018h	; 9374  $1Jd.....#T.....
	defb 0a0h,04ah,0e4h,099h,0cdh,0e6h,0d9h,0d2h,02dh,090h,04ah,0b4h	; 9384  .J......-.J.

; ----------------------------------------------------------------------
; DATOS tres_bytes_sueltos
;   0x9390..0x9393  (3 bytes)
DATA_tres_bytes_sueltos:
	defb 0d0h,0a0h,0ffh	; 9390

; ======================================================================
; CODIGO 0x9393..0x97e8  (1109 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL COMBATE =====
; ----------------------------------------------------------------------
una_vuelta_del_combate:
	ld a,(0c1a8h)		;9393   ; lo que queda del fogonazo
	or a			;9396   ; ¿hay fogonazo?
	jr z,apaga_los_destellos		;9397
	dec a			;9399
	ld (0c1a8h),a		;939a   ; lo que queda del fogonazo
	call z,apaga_la_ventana		;939d   ; se apaga el fogonazo
apaga_los_destellos:
	ld hl,0c277h		;93a0   ; lo que queda del destello de cada impacto
	ld a,(hl)			;93a3   ; lo que queda del destello de cada impacto
	or a			;93a4
	jr z,y_el_otro		;93a5
	dec (hl)			;93a7   ; lo que queda del destello de cada impacto
y_el_otro:
	inc hl			;93a8
	ld a,(hl)			;93a9
	or a			;93aa
	jr z,mueve_a_los_enemigos		;93ab
	dec (hl)			;93ad
mueve_a_los_enemigos:
	call mueve_tus_diez_disparos		;93ae   ; torpedos y rayos
	call dos_bits_al_azar		;93b1
	call azar		;93b4   ; Dos numeros, en B y C
	ld a,b			;93b7
	cp 005h		;93b8   ; de vez en cuando, otra maniobra
	call c,dos_ordenes_al_azar		;93ba
	call 0c021h		;93bd   ; gancho vacio: en C021h solo hay un RET
	ld de,00002h		;93c0   ; dos enemigos, como mucho
otro_enemigo:
	ld hl,0c1f5h		;93c3   ; si sigue vivo: 0, tu; 1 y 2, los enemigos
	add hl,de			;93c6   ; la de esa nave
	call 0c025h		;93c7   ; gancho vacio: en C025h solo hay un RET
	ld a,(hl)			;93ca
	or a			;93cb
	jr nz,piensa_y_se_mueve		;93cc
	call quitalo		;93ce   ; Los dos trozos
	jr el_enemigo_siguiente		;93d1
piensa_y_se_mueve:
	call cambia_la_maniobra		;93d3   ; a veces, otra orden
	call decide		;93d6   ; que hace
	call avanza_una_nave		;93d9   ; Con su rumbo y su velocidad
el_enemigo_siguiente:
	dec e			;93dc
	jr nz,otro_enemigo		;93dd
	call 0c029h		;93df   ; gancho vacio: en C029h solo hay un RET
	call giro_yo_y_gira_todo		;93e2
	ld de,00000h		;93e5   ; y ahora, tu nave
	call avanza_una_nave		;93e8   ; Con su rumbo y su velocidad
	ld de,00002h		;93eb
pinta_otro_enemigo:
	ld hl,0c1f5h		;93ee   ; si sigue vivo: 0, tu; 1 y 2, los enemigos
	add hl,de			;93f1   ; la de esa nave
	ld a,(hl)			;93f2   ; si sigue vivo: 0, tu; 1 y 2, los enemigos
	or a			;93f3
	jr z,el_siguiente_por_pintar		;93f4
	call calcula_donde_esta		;93f6   ; Angulos y distancia
	call direccion_desde_tu_morro		;93f9   ; a lo ancho y a lo alto
	call por_que_lado_esta		;93fc   ; Delante, detras o a un lado
	call donde_se_ve		;93ff   ; De angulos a puntos
	call 0c02dh		;9402   ; gancho vacio: en C02Dh solo hay un RET
	call dibuja_al_enemigo		;9405   ; Segun la distancia
	call 0c031h		;9408   ; gancho vacio: en C031h solo hay un RET
	call refresca_el_radar		;940b   ; lo borra y lo pinta
el_siguiente_por_pintar:
	dec e			;940e
	jr nz,pinta_otro_enemigo		;940f
	call dispara_un_torpedo		;9411   ; D, F o el segundo boton
	call dispara_el_rayo		;9414   ; Espacio, MAYUS o el boton
	call se_calienta_el_rayo		;9417   ; Mas de siete en nueve vueltas: averia
	call mueve_tus_diez_disparos		;941a   ; torpedos y rayos
	call disparan_los_enemigos		;941d
	call mueve_los_disparos_enemigos		;9420
	call pinta_los_disparos_enemigos		;9423
	call ordenador_de_tiro		;9426
	ret			;9429
disparan_los_enemigos:
	ld iy,0c1a2h		;942a   ; los disparos del enemigo: en el aire
	ld ix,0c1a6h		;942e   ; los disparos del enemigo: lo que falta para que lleguen
	ld bc,00003h		;9432
	ld de,00002h		;9435
	ld hl,0c1f7h		;9438   ; si sigue vivo: 0, tu; 1 y 2, los enemigos
mira_si_dispara:
	ld a,(hl)			;943b   ; si sigue vivo: 0, tu; 1 y 2, los enemigos
	or a			;943c
	jr z,el_otro_enemigo		;943d
	ld hl,0c199h		;943f   ; que escudo del enemigo te da la cara
	add hl,de			;9442   ; la de esa nave
	ld a,(hl)			;9443   ; que escudo del enemigo te da la cara
	push de			;9444
	dec e			;9445
	sla e		;9446
	sla e		;9448
	add a,e			;944a
	ld e,a			;944b
	ld hl,0d130h		;944c   ; que les has estropeado a los enemigos
	add hl,de			;944f   ; la de ese enemigo
	ld a,(hl)			;9450   ; que les has estropeado a los enemigos
	pop de			;9451
	or a			;9452
	jr nz,el_otro_enemigo		;9453   ; le has estropeado el canon
	push bc			;9455
	call azar		;9456   ; Dos numeros, en B y C
	ld a,b			;9459
	pop bc			;945a
	cp 015h		;945b   ; una de cada doce veces
	jr nc,el_otro_enemigo		;945d
	ld a,(iy+000h)		;945f
	or a			;9462
	jr z,prepara_el_disparo		;9463
	dec ix		;9465
	dec iy		;9467
	dec c			;9469
	ld a,(iy+000h)		;946a
	or a			;946d
	jr nz,el_otro_enemigo		;946e
prepara_el_disparo:
	ld hl,0c152h		;9470   ; la distancia a cada nave
	add hl,de			;9473   ; la de esa nave
	add hl,de			;9474   ; la de esa nave
	ld a,(hl)			;9475   ; la distancia a cada nave
	cp 00bh		;9476   ; demasiado lejos
	jr nc,el_otro_enemigo		;9478
	add a,a			;947a   ; por 4
	add a,a			;947b
	add a,006h		;947c   ; cuanto mas lejos, mas tarda
	ld (ix+000h),a		;947e
	ld a,0ffh		;9481   ; FFh: si
	ld (iy+000h),a		;9483
	ld hl,0c2ach		;9486   ; por donde se ve cada cosa, a lo ancho
	add hl,de			;9489   ; la de esa nave o ese disparo
	ld a,(hl)			;948a   ; por donde se ve cada cosa, a lo ancho
	ld hl,0c2b2h		;948b   ; por donde se ve cada cosa, a lo ancho
	add hl,bc			;948e   ; la de esa nave o ese disparo
	ld (hl),a			;948f   ; por donde se ve cada cosa, a lo ancho
	ld hl,0c2b6h		;9490   ; por donde se ve cada cosa, a lo alto
	add hl,de			;9493   ; la de esa nave o ese disparo
	ld a,(hl)			;9494   ; por donde se ve cada cosa, a lo alto
	ld hl,0c2bch		;9495   ; por donde se ve cada cosa, a lo alto
	add hl,bc			;9498   ; la de esa nave o ese disparo
	ld (hl),a			;9499   ; por donde se ve cada cosa, a lo alto
el_otro_enemigo:
	ld iy,0c1a0h		;949a   ; los disparos del enemigo: en el aire
	ld c,001h		;949e
	ld ix,0c1a4h		;94a0   ; los disparos del enemigo: lo que falta para que lleguen
	ld hl,0c1f6h		;94a4   ; si sigue vivo: 0, tu; 1 y 2, los enemigos
	dec e			;94a7
	jr nz,mira_si_dispara		;94a8
	ret			;94aa
mueve_los_disparos_enemigos:
	ld c,004h		;94ab
	ld hl,0c2b5h		;94ad   ; por donde se ve cada cosa, a lo ancho
	ld de,0c2bfh		;94b0   ; por donde se ve cada cosa, a lo alto
	ld ix,0c1a2h		;94b3   ; los disparos del enemigo: en el aire
	ld iy,0c1a6h		;94b7   ; los disparos del enemigo: lo que falta para que lleguen
otro_disparo_enemigo:
	ld a,(ix+000h)		;94bb
	or a			;94be
	jp z,el_disparo_siguiente		;94bf
	push bc			;94c2
	call azar		;94c3   ; Dos numeros, en B y C
	ld a,b			;94c6
	and 001h		;94c7   ; tiembla un punto
	ld b,a			;94c9
	ld a,c			;94ca
	and 001h		;94cb
	sub b			;94cd
	ld b,a			;94ce
	push bc			;94cf
	call azar		;94d0   ; Dos numeros, en B y C
	ld a,b			;94d3
	and 001h		;94d4
	ld b,a			;94d6
	ld a,c			;94d7
	and 001h		;94d8
	sub b			;94da
	add a,(hl)			;94db
	ld b,a			;94dc
	ld a,(0c4dfh)		;94dd   ; lo que giras
	add a,b			;94e0
	ld (hl),a			;94e1
	pop bc			;94e2
	ex de,hl			;94e3
	ld a,(hl)			;94e4
	add a,b			;94e5
	ld b,a			;94e6
	ld a,(0c4d6h)		;94e7   ; lo que subes o bajas el morro
	neg		;94ea   ; cambia de signo
	add a,b			;94ec
	ld (hl),a			;94ed
	ld hl,0c145h		;94ee   ; el cabeceo de cada nave
	ld a,(iy+000h)		;94f1
	dec a			;94f4
	ld (iy+000h),a		;94f5
	cp 080h		;94f8   ; ¿negativo?
	pop bc			;94fa
	push bc			;94fb
	call nc,ha_llegado_un_disparo		;94fc   ; ha llegado
	pop bc			;94ff
el_disparo_siguiente:
	dec hl			;9500   ; el de antes
	dec de			;9501
	dec ix		;9502
	dec iy		;9504
	dec c			;9506   ; quedan?
	jr nz,otro_disparo_enemigo		;9507
	ret			;9509
pinta_los_disparos_enemigos:
	ld de,00009h		;950a
	ld ix,0c1a6h		;950d   ; los disparos del enemigo: lo que falta para que lleguen
	ld hl,0c1a2h		;9511   ; los disparos del enemigo: en el aire
pinta_otro_disparo:
	push hl			;9514
	ld a,(hl)			;9515   ; los disparos del enemigo: en el aire
	or a			;9516
	jp z,no_se_ve		;9517
	push de			;951a
	call donde_se_ve		;951b   ; De angulos a puntos
	ld hl,0c2c0h		;951e   ; su columna en la pantalla; FFh, no se ve
	pop de			;9521
	add hl,de			;9522   ; la de esa nave o ese disparo
	ld a,(hl)			;9523   ; su columna en la pantalla; FFh, no se ve
	cp 0ffh		;9524
	jr z,no_se_ve		;9526
	sub 008h		;9528
	cp 048h		;952a
	jr c,no_se_ve		;952c
	cp 0dah		;952e
	jr nc,no_se_ve		;9530
	ld (0c2c0h),a		;9532   ; su columna en la pantalla; FFh, no se ve
	ld hl,0c2cah		;9535   ; su linea en la pantalla
	add hl,de			;9538   ; la de esa nave o ese disparo
	ld a,(hl)			;9539   ; su linea en la pantalla
	sub 008h		;953a
	cp 010h		;953c
	jr c,no_se_ve		;953e
	cp 060h		;9540
	jr nc,no_se_ve		;9542
	ld (0c2cah),a		;9544   ; su linea en la pantalla
	ld a,(ix+000h)		;9547
	cp 00fh		;954a   ; de lejos, pequeno
	jr c,su_tamano		;954c
	ld a,0dch		;954e
	jr apunta_el_sprite		;9550
su_tamano:
	and 0fch		;9552
	neg		;9554   ; cambia de signo
	sub 004h		;9556
	ld b,a			;9558
	ld a,(0c1a7h)		;9559   ; parpadeo de los disparos del enemigo
	neg		;955c   ; cambia de signo
	add a,b			;955e
apunta_el_sprite:
	ld b,a			;955f
	ld hl,0cf61h		;9560   ; los sprites
	ld c,e			;9563
	sla e		;9564
	sla e		;9566
	add hl,de			;9568
	ld e,c			;9569
	ld a,009h		;956a   ; color
	ld (hl),a			;956c   ; color
	dec hl			;956d
	ld a,b			;956e
	ld (hl),a			;956f   ; dibujo
	dec hl			;9570
	ld a,(0c2c0h)		;9571   ; su columna en la pantalla; FFh, no se ve
	ld (hl),a			;9574
	dec hl			;9575
	ld a,(0c2cah)		;9576   ; su linea en la pantalla
	ld (hl),a			;9579
el_siguiente_disparo:
	pop hl			;957a
	dec hl			;957b
	dec ix		;957c
	dec e			;957e
	ld a,005h		;957f
	cp e			;9581
	jr nz,pinta_otro_disparo		;9582
	ld a,(0c1a7h)		;9584   ; parpadeo de los disparos del enemigo
	or a			;9587   ; ¿que dibujo toca?
	jr nz,el_primer_dibujo		;9588
	ld a,010h		;958a   ; cambia de dibujo cada vez
	ld (0c1a7h),a		;958c   ; parpadeo de los disparos del enemigo
	ret			;958f
el_primer_dibujo:
	ld a,000h		;9590   ; a cero
	ld (0c1a7h),a		;9592   ; parpadeo de los disparos del enemigo
	ret			;9595
no_se_ve:
	ld h,d			;9596
	ld l,e			;9597
	call quita_un_sprite		;9598   ; el de HL
	jr el_siguiente_disparo		;959b
ha_llegado_un_disparo:
	ld a,000h		;959d   ; a cero
	ld (ix+000h),a		;959f   ; ya no vuela
	push hl			;95a2
	push de			;95a3
	push ix		;95a4
	push bc			;95a6
	push iy		;95a7
	call te_han_dado		;95a9   ; y te da
	pop iy		;95ac
	pop bc			;95ae
	pop ix		;95af
	pop de			;95b1
	pop hl			;95b2
	ret			;95b3
color_de_la_ventana:		; E: el fogonazo
	ld hl,02140h		;95b4
	ld bc,00008h		;95b7   ; ocho lineas: un caracter
	ld a,e			;95ba
	call rellena_la_VRAM		;95bb   ; BC bytes, con A
	ld d,008h		;95be
	ld hl,01828h		;95c0
otra_fila_de_la_ventana:
	ld bc,00015h		;95c3
	ld a,028h		;95c6
	call rellena_la_VRAM		;95c8   ; BC bytes, con A
	ld bc,00020h		;95cb   ; 32 bytes
	or a			;95ce
	adc hl,bc		;95cf
	dec d			;95d1
	jr nz,otra_fila_de_la_ventana		;95d2
	ld hl,02840h		;95d4
	ld bc,00008h		;95d7   ; ocho lineas: un caracter
	ld a,e			;95da
	call rellena_la_VRAM		;95db   ; BC bytes, con A
	ld d,006h		;95de
	ld hl,01908h		;95e0
otra_fila_de_abajo:
	ld bc,00015h		;95e3
	ld a,008h		;95e6
	call rellena_la_VRAM		;95e8   ; BC bytes, con A
	ld bc,00020h		;95eb   ; 32 bytes
	or a			;95ee
	adc hl,bc		;95ef
	dec d			;95f1
	jr nz,otra_fila_de_abajo		;95f2
	ret			;95f4
mueve_tus_diez_disparos:
	ld a,00ah		;95f5
otro_de_los_diez:
	push af			;95f7   ; cuantos quedan
	call mueve_un_disparo_tuyo		;95f8
	pop af			;95fb
	dec a			;95fc
	jr nz,otro_de_los_diez		;95fd
	ret			;95ff
refresca_el_radar:
	ld a,0ffh		;9600   ; FFh: si
	ld (0c773h),a		;9602   ; FFh, borrar
	call pinta_en_los_dos_radares		;9605   ; De arriba, y de lado
	call donde_cae_en_el_radar		;9608   ; segun la escala
	ld a,000h		;960b   ; a cero
	ld (0c773h),a		;960d   ; FFh, borrar
	call pinta_en_los_dos_radares		;9610   ; De arriba, y de lado
	ret			;9613
mueve_un_disparo_tuyo:
	ld a,(0c287h)		;9614   ; de que disparo tuyo toca ocuparse
	inc a			;9617
	cp 009h		;9618
	jr c,cual_toca		;961a
	ld a,000h		;961c   ; a cero
cual_toca:
	ld (0c287h),a		;961e   ; de que disparo tuyo toca ocuparse
	ld d,000h		;9621   ; A, en DE
	ld e,a			;9623
	ld hl,0c29bh		;9624   ; si va por el aire cada disparo tuyo
	add hl,de			;9627   ; la de ese sitio
	ld a,(hl)			;9628   ; si va por el aire cada disparo tuyo
	or a			;9629   ; no esta en el aire
	ret z			;962a
	ld hl,(0c773h)		;962b   ; FFh, borrar
	push hl			;962e
	ld hl,(0c299h)		;962f   ; de donde salen los dibujos
	push hl			;9632
	ld hl,0c79ch		;9633   ; otro sitio para montar dibujos
	ld (0c7bch),hl		;9636   ; donde se montan
	call sube_hacia_el_centro		;9639
	ld hl,0c753h		;963c   ; para montar un dibujo que no cae en su sitio
	ld (0c7bch),hl		;963f   ; donde se montan
	pop hl			;9642
	ld hl,(0c299h)		;9643   ; de donde salen los dibujos
	pop hl			;9646
	ld hl,(0c773h)		;9647   ; FFh, borrar
	ret			;964a
sube_hacia_el_centro:
	ld a,0ffh		;964b   ; FFh: si
	ld (0c773h),a		;964d   ; FFh, borrar
	call pinta_las_dos_mitades		;9650   ; Una por cada lado
	ld a,000h		;9653   ; a cero
	ld (0c773h),a		;9655   ; FFh, borrar
	ld hl,0c246h		;9658   ; linea de cada disparo tuyo
	add hl,de			;965b   ; la de ese disparo
	ld a,(hl)			;965c   ; linea de cada disparo tuyo
	sub 007h		;965d   ; siete puntos mas arriba
	ld (hl),a			;965f   ; linea de cada disparo tuyo
	cp 03bh		;9660   ; ya esta en el centro
	jp c,llega_al_centro		;9662
	cp 05dh		;9665   ; cuanto mas cerca, mas pequeno
	jr c,a_media_distancia		;9667
	ld a,000h		;9669
	jr el_dibujo_que_toca		;966b
a_media_distancia:
	cp 04eh		;966d
	jr c,lejos		;966f
	ld a,001h		;9671
	jr el_dibujo_que_toca		;9673
lejos:
	cp 044h		;9675
	jr c,muy_lejos		;9677
	ld a,002h		;9679
	jr el_dibujo_que_toca		;967b
muy_lejos:
	ld a,003h		;967d
el_dibujo_que_toca:
	ld b,a			;967f
	ld hl,0c236h		;9680   ; columna de cada disparo tuyo
	add hl,de			;9683   ; la de ese disparo
	ld a,(hl)			;9684   ; columna de cada disparo tuyo
	add a,007h		;9685   ; y siete a la derecha: el otro sale al reves
	ld (hl),a			;9687   ; columna de cada disparo tuyo
	ld a,(0c287h)		;9688   ; de que disparo tuyo toca ocuparse
	cp 006h		;968b   ; del 6 en adelante, rayos
	jr nc,es_un_rayo		;968d
	ld hl,0c256h		;968f   ; con que postura va cada torpedo
	add hl,de			;9692   ; la de ese disparo
	ld a,(hl)			;9693   ; con que postura va cada torpedo
	inc a			;9694
	and 001h		;9695
	ld (hl),a			;9697   ; con que postura va cada torpedo
	or a			;9698
	jr nz,la_otra_postura		;9699
	ld a,00eh		;969b
	jr apuntalo_y_pintalo		;969d
la_otra_postura:
	ld a,012h		;969f
	jr apuntalo_y_pintalo		;96a1
es_un_rayo:
	ld a,006h		;96a3
apuntalo_y_pintalo:
	add a,b			;96a5
	ld hl,0c288h		;96a6   ; el dibujo de cada disparo tuyo
	add hl,de			;96a9   ; la de ese disparo
	ld (hl),a			;96aa   ; el dibujo de cada disparo tuyo
	call pinta_las_dos_mitades		;96ab   ; Una por cada lado
	ret			;96ae
pinta_las_dos_mitades:		; Una por cada lado
	ld hl,0b283h		;96af
	ld (0c299h),hl		;96b2   ; de donde salen los dibujos
	ld hl,0c236h		;96b5   ; columna de cada disparo tuyo
	add hl,de			;96b8   ; la de ese disparo
	ld a,(hl)			;96b9   ; columna de cada disparo tuyo
	ld b,a			;96ba
	ld hl,0c246h		;96bb   ; linea de cada disparo tuyo
	add hl,de			;96be   ; la de ese disparo
	ld a,(hl)			;96bf   ; linea de cada disparo tuyo
	ld c,a			;96c0
	ld hl,0c288h		;96c1   ; el dibujo de cada disparo tuyo
	add hl,de			;96c4   ; la de ese disparo
	ld a,(hl)			;96c5   ; el dibujo de cada disparo tuyo
	push de			;96c6
	ld e,a			;96c7
	ld d,000h		;96c8
	push de			;96ca
	push bc			;96cb
	call pinta_un_dibujo_ahi		;96cc   ; B, columna; C, linea; sin sprites
	pop bc			;96cf
	pop de			;96d0
	ld a,b			;96d1
	sub 064h		;96d2   ; la otra, como en un espejo
	ld b,a			;96d4
	ld a,0c4h		;96d5
	sub b			;96d7
	ld b,a			;96d8
	ld a,(0c287h)		;96d9   ; de que disparo tuyo toca ocuparse
	cp 006h		;96dc
	jr c,la_otra_mitad		;96de
	ld a,004h		;96e0
	add a,e			;96e2
	ld e,a			;96e3
la_otra_mitad:
	call pinta_un_dibujo_ahi		;96e4   ; B, columna; C, linea; sin sprites
	pop de			;96e7
	ret			;96e8
le_ha_dado_a_un_disparo:		; Y si esta bastante cerca, los dos desaparecen
	ld a,(ix+000h)		;96e9
	srl a		;96ec   ; entre 4
	srl a		;96ee
	cp 004h		;96f0
	jr c,segun_la_distancia		;96f2
	ld a,004h		;96f4
segun_la_distancia:
	sub 005h		;96f6
	neg		;96f8   ; cambia de signo
	ld l,a			;96fa
	ld a,(0c1b0h)		;96fb   ; lo cerca que ha pasado
	cp l			;96fe
	jr nc,no_le_ha_dado		;96ff
	ld a,c			;9701
	cp l			;9702
	jr nc,no_le_ha_dado		;9703
	ld a,000h		;9705   ; a cero
	ld (iy+000h),a		;9707
	ld h,d			;970a
	ld l,e			;970b
	call quita_un_sprite		;970c   ; el de HL
	ld a,0ffh		;970f   ; si
	ret			;9711
no_le_ha_dado:
	ld a,000h		;9712   ; no
	ret			;9714
pasa_cerca:		; Con FFh, a menos de 17 puntos a lo ancho y 9 a lo alto del centro
	ld hl,0c2c0h		;9715   ; su columna en la pantalla; FFh, no se ve
	add hl,de			;9718   ; la de esa nave o ese disparo
	ld a,(hl)			;9719   ; su columna en la pantalla; FFh, no se ve
	ld b,094h		;971a   ; el centro: columna 148
	call diferencia		;971c   ; Sin signo
	cp 011h		;971f
	jr nc,no_pasa_cerca		;9721
	ld c,a			;9723
	ld hl,0c2cah		;9724   ; su linea en la pantalla
	add hl,de			;9727   ; la de esa nave o ese disparo
	ld a,(hl)			;9728   ; su linea en la pantalla
	ld b,03ch		;9729   ; y linea 60
	call diferencia		;972b   ; Sin signo
	cp 009h		;972e
	jr nc,no_pasa_cerca		;9730
	ld (0c1b0h),a		;9732   ; lo cerca que ha pasado
	ld a,0ffh		;9735   ; si
	ret			;9737
no_pasa_cerca:
	ld a,000h		;9738   ; no
	ret			;973a
llega_al_centro:
	push de			;973b
	ld hl,0c29bh		;973c   ; si va por el aire cada disparo tuyo
	add hl,de			;973f   ; la de ese sitio
	ld a,000h		;9740   ; a cero
	ld (hl),a			;9742   ; si va por el aire cada disparo tuyo
	ld ix,0c1a6h		;9743   ; los disparos del enemigo: lo que falta para que lleguen
	ld iy,0c1a2h		;9747   ; los disparos del enemigo: en el aire
	ld de,00009h		;974b
contra_otro_disparo:
	ld a,(iy+000h)		;974e
	or a			;9751
	jr z,el_disparo_siguiente_2		;9752
	call pasa_cerca		;9754   ; Con FFh, a menos de 17 puntos a lo ancho y 9 a lo alto del centro
	or a			;9757
	jr z,el_disparo_siguiente_2		;9758
	call le_ha_dado_a_un_disparo		;975a   ; Y si esta bastante cerca, los dos desaparecen
	or a			;975d
	jr nz,nada_mas		;975e
el_disparo_siguiente_2:
	dec ix		;9760   ; el de antes
	dec iy		;9762
	dec de			;9764
	ld a,005h		;9765
	cp e			;9767   ; del 9 al 6
	jr nz,contra_otro_disparo		;9768
	ld de,00002h		;976a
contra_otro_enemigo:
	ld hl,0c1f5h		;976d   ; si sigue vivo: 0, tu; 1 y 2, los enemigos
	add hl,de			;9770   ; la de esa nave
	ld a,(hl)			;9771   ; si sigue vivo: 0, tu; 1 y 2, los enemigos
	or a			;9772
	jr z,el_enemigo_siguiente_2		;9773
	call pasa_cerca		;9775   ; Con FFh, a menos de 17 puntos a lo ancho y 9 a lo alto del centro
	or a			;9778
	call nz,mira_si_le_da		;9779
el_enemigo_siguiente_2:
	dec e			;977c
	jr nz,contra_otro_enemigo		;977d
nada_mas:
	pop de			;977f
	ret			;9780
mira_si_le_da:
	push de			;9781
	ld a,(0c1b0h)		;9782   ; lo cerca que ha pasado
	ld b,a			;9785
	push bc			;9786
	call si_ensena_el_costado		;9787   ; Entonces se afina la mitad
	ld hl,0c152h		;978a   ; la distancia a cada nave
	add hl,de			;978d   ; la de esa nave
	add hl,de			;978e   ; la de esa nave
	ld a,(hl)			;978f   ; la distancia a cada nave
	ld c,a			;9790
	ld de,00000h		;9791
	ld hl,097f2h		;9794   ; escalones de distancia
	add hl,de			;9797   ; el que toca
busca_el_escalon:
	ld a,(hl)			;9798   ; hasta que distancia vale
	inc hl			;9799
	cp c			;979a
	jr nc,segun_lo_lejos_que_este		;979b
	inc de			;979d
	ld a,005h		;979e
	cp e			;97a0
	jr nz,busca_el_escalon		;97a1
	pop bc			;97a3
falla:
	pop de			;97a4
	ret			;97a5
segun_lo_lejos_que_este:
	ld hl,097e8h		;97a6   ; a que distancia da
	add hl,de			;97a9   ; el que toca
	ld a,(hl)			;97aa   ; a esa distancia, le llega?
	pop bc			;97ab
	cp c			;97ac
	jr c,falla		;97ad
	ld hl,097edh		;97af   ; lo cerca que tiene que pasar
	add hl,de			;97b2   ; el que toca
	ld a,(hl)			;97b3   ; y ha pasado lo bastante cerca?
	cp b			;97b4
	jr c,falla		;97b5
	ld hl,0c276h		;97b7   ; lo que queda del destello de cada impacto
	pop de			;97ba
	add hl,de			;97bb   ; la de ese disparo
	inc (hl)			;97bc   ; el destello
	inc (hl)			;97bd   ; lo que queda del destello de cada impacto
	inc (hl)			;97be   ; lo que queda del destello de cada impacto
	ld a,(0c287h)		;97bf   ; de que disparo tuyo toca ocuparse
	cp 005h		;97c2
	jr nc,con_el_rayo		;97c4
	ld b,00dh		;97c6   ; un torpedo quita 13
	jr le_ha_dado		;97c8
con_el_rayo:
	call dano_del_rayo		;97ca   ; Cuanto mas cerca, mas
le_ha_dado:
	call le_has_dado		;97cd   ; B, cuanto le quita
	pop hl			;97d0
	jp nada_mas		;97d1
si_ensena_el_costado:		; Entonces se afina la mitad
	ld hl,0c199h		;97d4   ; que escudo del enemigo te da la cara
	add hl,de			;97d7   ; la de esa nave
	ld a,(hl)			;97d8   ; que escudo del enemigo te da la cara
	or a			;97d9
	ret z			;97da
	cp 002h		;97db   ; delante o detras, entero
	ret z			;97dd
	srl b		;97de   ; entre 2
	ret			;97e0
diferencia:		; Sin signo
	sub b			;97e1
	cp 080h		;97e2   ; ¿negativo?
	ret c			;97e4
	neg		;97e5   ; cambia de signo
	ret			;97e7

; ----------------------------------------------------------------------
; DATOS a_que_distancia_da
;   0x97e8..0x97ed  (5 bytes)
DATA_a_que_distancia_da:
	defb 011h,00dh,009h,006h,004h	; 97e8

; ----------------------------------------------------------------------
; DATOS lo_cerca_que_tiene_que_pasar
;   0x97ed..0x97f2  (5 bytes)
DATA_lo_cerca_que_tiene_que_pasar:
	defb 00ch,009h,006h,005h,003h	; 97ed

; ----------------------------------------------------------------------
; DATOS escalones_de_distancia
;   0x97f2..0x97f7  (5 bytes)
DATA_escalones_de_distancia:
	defb 002h,004h,006h,008h,00bh	; 97f2

; ======================================================================
; CODIGO 0x97f7..0x9b21  (810 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== TUS ARMAS =====
; ----------------------------------------------------------------------
dispara_un_torpedo:		; D, F o el segundo boton
	ld a,003h		;97f7
	call mira_un_disparo		;97f9   ; 1 rayo, 2 bomba, 3 torpedo, 4 salto
	or a			;97fc
	ret z			;97fd
	ld a,(0c298h)		;97fe   ; los torpedos que quedan; FFh, ninguno
	cp 006h		;9801   ; no queda ninguno, o FFh
	ret nc			;9803
	push af			;9804
	ld a,007h		;9805   ; un torpedo
	call toca_un_ruido		;9807   ; A, de 0 a 13
	ld hl,(0d010h)		;980a   ; los torpedos gastados
	inc hl			;980d   ; uno gastado
	ld (0d010h),hl		;980e   ; los torpedos gastados
	pop af			;9811
	ld d,a			;9812
	push de			;9813
	ld a,045h		;9814
	call color_de_un_torpedo		;9816   ; D, cual
	pop de			;9819
	ld e,d			;981a
	ld d,000h		;981b
	ld a,e			;981d
	dec a			;981e
	ld (0c298h),a		;981f   ; los torpedos que quedan; FFh, ninguno
	jp sale_del_morro		;9822
dispara_el_rayo:		; Espacio, MAYUS o el boton
	ld a,001h		;9825
	call mira_un_disparo		;9827   ; 1 rayo, 2 bomba, 3 torpedo, 4 salto
	or a			;982a   ; no lo toca: el piloto, como estaba
	jr nz,a_disparar		;982b
	ld a,(0c2abh)		;982d   ; distinto de cero, acabas de disparar el rayo
	or a			;9830   ; ¿acaba de disparar?
	ret z			;9831
	ld a,000h		;9832   ; a cero
	ld (0c2abh),a		;9834   ; distinto de cero, acabas de disparar el rayo
	ld a,(0c790h)		;9837   ; averia del rayo
	or a			;983a   ; ¿averiado?
	jr z,color_del_rayo		;983b
	ld a,0f8h		;983d
	ld e,004h		;983f
	jp color_de_un_piloto		;9841
color_del_rayo:
	ld hl,(0c640h)		;9844   ; la energia del rayo
	ld a,h			;9847
	or a			;9848
	jr nz,con_energia		;9849
	ld a,l			;984b
	cp 030h		;984c   ; poca energia
	jr nc,con_energia		;984e
sin_energia:
	ld a,0f5h		;9850
	ld e,004h		;9852
	jp color_de_un_piloto		;9854
con_energia:
	ld a,0fch		;9857
	ld e,004h		;9859
	jp color_de_un_piloto		;985b
a_disparar:
	ld a,(0c790h)		;985e   ; averia del rayo
	or a			;9861   ; ¿averiado?
	ret nz			;9862
	ld hl,(0c640h)		;9863   ; la energia del rayo
	ld a,h			;9866
	or a			;9867
	jr nz,busca_sitio		;9868   ; Del 6 al 9
	ld a,l			;986a
	cp 030h		;986b   ; ¿48?
	jr nc,busca_sitio		;986d   ; Del 6 al 9
	jr sin_energia		;986f
busca_sitio:		; Del 6 al 9
	ld de,00006h		;9871
	ld hl,0c29bh		;9874   ; si va por el aire cada disparo tuyo
	add hl,de			;9877   ; la de ese sitio
otro_sitio:
	ld a,(hl)			;9878   ; si va por el aire cada disparo tuyo
	or a			;9879
	jr z,sale_el_rayo		;987a
	inc hl			;987c
	inc de			;987d
	ld a,010h		;987e
	cp e			;9880
	jr nz,otro_sitio		;9881
	ret			;9883
sale_el_rayo:
	ld hl,(0c640h)		;9884   ; la energia del rayo
	ld bc,00030h		;9887   ; gasta 48
	or a			;988a   ; sin acarreo, para restar
	sbc hl,bc		;988b
	ld (0c640h),hl		;988d   ; la energia del rayo
	ld a,004h		;9890
	push de			;9892
	call pinta_una_bateria		;9893   ; lo que le queda
	ld a,(0c633h)		;9896   ; cuantos rayos seguidos
	inc a			;9899   ; para ver si se calienta
	ld (0c633h),a		;989a   ; cuantos rayos seguidos
	ld a,0fbh		;989d
	ld (0c2abh),a		;989f   ; distinto de cero, acabas de disparar el rayo
	ld e,004h		;98a2
	call color_de_un_piloto		;98a4   ; A, el color
	ld a,006h		;98a7   ; el rayo
	call toca_un_ruido		;98a9   ; A, de 0 a 13
	pop de			;98ac
sale_del_morro:
	ld hl,0c236h		;98ad   ; columna de cada disparo tuyo
	add hl,de			;98b0   ; la de ese disparo
	ld a,064h		;98b1   ; columna 100
	ld (hl),a			;98b3   ; columna de cada disparo tuyo
	ld hl,0c246h		;98b4   ; linea de cada disparo tuyo
	add hl,de			;98b7   ; la de ese disparo
	ld a,06ch		;98b8   ; linea 108
	ld (hl),a			;98ba   ; linea de cada disparo tuyo
	ld a,0ffh		;98bb
	ld hl,0c29bh		;98bd   ; si va por el aire cada disparo tuyo
	add hl,de			;98c0   ; la de ese sitio
	ld (hl),a			;98c1   ; si va por el aire cada disparo tuyo
	ret			;98c2
se_calienta_el_rayo:		; Mas de siete en nueve vueltas: averia
	ld a,(0c632h)		;98c3   ; cuenta vueltas, para ver si el rayo se calienta
	dec a			;98c6
	ld (0c632h),a		;98c7   ; cuenta vueltas, para ver si el rayo se calienta
	ret nz			;98ca
	ld a,009h		;98cb
	ld (0c632h),a		;98cd   ; cuenta vueltas, para ver si el rayo se calienta
	ld a,(0c633h)		;98d0   ; cuantos rayos seguidos
	cp 007h		;98d3
	ld a,000h		;98d5   ; a cero
	ld (0c633h),a		;98d7   ; cuantos rayos seguidos
	ret c			;98da
	ld a,004h		;98db
	ld hl,0c790h		;98dd   ; averia del rayo
	add a,(hl)			;98e0   ; averia del rayo
	ld (hl),a			;98e1   ; averia del rayo
	ret			;98e2
escribe_los_combates_que_quedan:		; De cuatro en cuatro, y el resto
	ld a,(0c1aeh)		;98e3   ; los combates que quedan
	dec a			;98e6
	srl a		;98e7   ; entre 4
	srl a		;98e9
	ld de,00110h		;98eb
	call escribe_esa_cifra		;98ee
	ld a,(0c1aeh)		;98f1   ; los combates que quedan
	dec a			;98f4
	and 003h		;98f5
	ld de,00128h		;98f7
	jp escribe_esa_cifra		;98fa
escribe_esa_cifra:
	add a,030h		;98fd
	ld (0ef08h),a		;98ff   ; para escribir una cifra
	ld iy,0ef08h		;9902   ; para escribir una cifra
	ld c,001h		;9906
	jp escribe_letras		;9908   ; IY, cuales; C, cuantas

; ----------------------------------------------------------------------
; ===== EMPIEZA UN COMBATE =====
; ----------------------------------------------------------------------
coloca_a_los_enemigos:		; Uno o dos, al azar
	call 0c055h		;990b   ; gancho vacio: en C055h solo hay un RET
	call azar		;990e   ; Dos numeros, en B y C
	ld a,b			;9911
	and 003h		;9912
	inc a			;9914
	cp 002h		;9915
	jr c,no_mas_de_los_que_quedan		;9917
	ld a,002h		;9919
no_mas_de_los_que_quedan:
	ld b,a			;991b
	ld a,(0c1aeh)		;991c   ; los combates que quedan
	ld hl,0c1adh		;991f   ; las naves enemigas que quedan
	cp (hl)			;9922   ; las naves enemigas que quedan
	jr c,o_los_dos		;9923
	ld b,001h		;9925
o_los_dos:
	add a,a			;9927   ; por 2
	cp (hl)			;9928   ; las naves enemigas que quedan
	jr nc,apunta_cuantos		;9929
	ld b,002h		;992b
apunta_cuantos:
	ld a,b			;992d
	ld (0c183h),a		;992e   ; cuantos enemigos quedan en este combate
	ld (0c1abh),a		;9931   ; con cuantos enemigos empezo este combate
	ld b,004h		;9934
	ld a,000h		;9936
	ld hl,0c1f5h		;9938   ; si sigue vivo: 0, tu; 1 y 2, los enemigos
quita_a_los_de_antes:
	ld (hl),a			;993b   ; si sigue vivo: 0, tu; 1 y 2, los enemigos
	inc hl			;993c
	djnz quita_a_los_de_antes		;993d
	ld a,(0c183h)		;993f   ; cuantos enemigos quedan en este combate
	ld e,a			;9942
	ld d,000h		;9943
	ld hl,08000h		;9945   ; tu, en medio del espacio
	ld (0c1b5h),hl		;9948   ; X de cada nave
	ld (0c1c1h),hl		;994b   ; Y de cada nave
	ld (0c21ch),hl		;994e   ; Z de cada nave
	ld (0c21eh),hl		;9951   ; Z de cada nave
	ld (0c220h),hl		;9954   ; Z de cada nave
coloca_uno:
	call azar		;9957   ; Dos numeros, en B y C
	ld hl,0c1b5h		;995a   ; X de cada nave
	add hl,de			;995d   ; la de esa nave
	add hl,de			;995e   ; la de esa nave
	ld a,b			;995f
	ld (hl),a			;9960   ; X de cada nave
	inc hl			;9961
	ld a,c			;9962
	and 01fh		;9963   ; a menos de 16 por 256 en cada lado
	add a,080h		;9965   ; alrededor del centro
	sub 00fh		;9967
	ld (hl),a			;9969
	call azar		;996a   ; Dos numeros, en B y C
	ld hl,0c1c1h		;996d   ; Y de cada nave
	add hl,de			;9970   ; la de esa nave
	add hl,de			;9971   ; la de esa nave
	ld a,b			;9972
	ld (hl),a			;9973   ; Y de cada nave
	inc hl			;9974
	ld a,c			;9975
	and 01fh		;9976
	add a,080h		;9978
	ld (hl),a			;997a
	ld a,000h		;997b
	ld hl,0c14bh		;997d   ; la velocidad de cada nave
	add hl,de			;9980   ; la de esa nave
	ld (hl),a			;9981   ; la velocidad de cada nave
	call azar		;9982   ; Dos numeros, en B y C
	ld a,b			;9985
	and 007h		;9986   ; ¿justo en una casilla?
	add a,007h		;9988
	ld b,a			;998a
	ld a,(0c62fh)		;998b   ; tres veces la dificultad
	cp b			;998e
	jr c,su_velocidad		;998f
	ld a,b			;9991
su_velocidad:
	ld hl,0c707h		;9992   ; la velocidad maxima de cada nave
	add hl,de			;9995   ; la de esa nave
	ld (hl),a			;9996   ; la velocidad maxima de cada nave
	ld a,c			;9997
	and 003h		;9998
	ld b,a			;999a
	ld a,(0c62dh)		;999b   ; la dificultad, de 1 a 5
	add a,b			;999e
	ld hl,0c1e9h		;999f   ; lo que gira cada uno
	add hl,de			;99a2   ; la de esa nave
	ld (hl),a			;99a3   ; lo que gira cada uno
	ld a,(0c62dh)		;99a4   ; la dificultad, de 1 a 5
	srl a		;99a7   ; entre 4
	srl a		;99a9
	inc a			;99ab
	ld hl,0c1e3h		;99ac   ; lo que acelera cada uno
	add hl,de			;99af   ; la de esa nave
	ld (hl),a			;99b0   ; lo que acelera cada uno
	ld hl,0c1f5h		;99b1   ; si sigue vivo: 0, tu; 1 y 2, los enemigos
	ld a,0ffh		;99b4
	add hl,de			;99b6
	ld (hl),a			;99b7   ; si sigue vivo: 0, tu; 1 y 2, los enemigos
	call azar		;99b8   ; Dos numeros, en B y C
	call otra_maniobra		;99bb
	dec e			;99be
	jp nz,coloca_uno		;99bf
	ld ix,0d120h		;99c2   ; los escudos de los dos enemigos, cuatro cada uno
	call escudos_del_enemigo		;99c6   ; Mas fuertes, cuanto mas dificil
	ld ix,0d124h		;99c9   ; los escudos de los dos enemigos, cuatro cada uno
	call escudos_del_enemigo		;99cd   ; Mas fuertes, cuanto mas dificil
	ld de,00000h		;99d0
	ld (0d130h),de		;99d3   ; que les has estropeado a los enemigos
	ld (0d132h),de		;99d7   ; que les has estropeado a los enemigos
	ld (0d134h),de		;99db   ; que les has estropeado a los enemigos
	ld (0d136h),de		;99df   ; que les has estropeado a los enemigos
	call azar		;99e3   ; Dos numeros, en B y C
	ld a,b			;99e6
	cp 0a0h		;99e7
	jr nc,mira_el_segundo		;99e9
	ld a,0ffh		;99eb   ; empieza en 255
	ld (0d132h),a		;99ed   ; que les has estropeado a los enemigos
mira_el_segundo:
	ld a,c			;99f0
	cp 0a0h		;99f1
	jr nc,ya_estan		;99f3
	ld a,0ffh		;99f5   ; empieza en 255
	ld (0d136h),a		;99f7   ; que les has estropeado a los enemigos
ya_estan:
	ret			;99fa
escudos_del_enemigo:		; Mas fuertes, cuanto mas dificil
	call azar		;99fb   ; Dos numeros, en B y C
	ld a,b			;99fe
	and 07fh		;99ff   ; delante: de 90 a 217
	add a,05ah		;9a01
	ld hl,0c631h		;9a03   ; ocho veces la dificultad
	add a,(hl)			;9a06   ; ocho veces la dificultad
	ld (ix+000h),a		;9a07
	ld a,c			;9a0a
	and 03fh		;9a0b   ; los otros: de 92 a 155
	add a,05ch		;9a0d
	add a,(hl)			;9a0f   ; ocho veces la dificultad
	ld (ix+001h),a		;9a10
	call azar		;9a13   ; Dos numeros, en B y C
	ld a,b			;9a16
	and 03fh		;9a17
	add a,05ch		;9a19
	add a,(hl)			;9a1b
	ld (ix+003h),a		;9a1c
	ld a,c			;9a1f
	and 03fh		;9a20
	add a,05ch		;9a22
	add a,(hl)			;9a24
	ld (ix+002h),a		;9a25
	ret			;9a28
cambia_la_maniobra:
	call azar		;9a29   ; Dos numeros, en B y C
	ld a,020h		;9a2c
	cp b			;9a2e
	ret c			;9a2f
otra_maniobra:
	ld a,c			;9a30
	and 00fh		;9a31
	add a,010h		;9a33
	ld hl,0c1efh		;9a35   ; para la maniobra
	add hl,de			;9a38   ; la de esa nave
	ld (hl),a			;9a39   ; para la maniobra
	ret			;9a3a
no_lo_llama_nadie:
	ld de,00080h		;9a3b
	add hl,de			;9a3e
	ld a,h			;9a3f
	call extiende_el_signo		;9a40   ; A, en DE
	call por_treinta_y_dos		;9a43   ; 32 bytes por dibujo
	ex de,hl			;9a46
	ld de,08000h		;9a47   ; cabecera
	add hl,de			;9a4a
	ex de,hl			;9a4b
	ld hl,(0c700h)		;9a4c   ; para apuntar
	add hl,bc			;9a4f
	add hl,bc			;9a50
	ld a,e			;9a51
	ld (hl),a			;9a52
	inc hl			;9a53
	ld a,d			;9a54
	ld (hl),a			;9a55
	ret			;9a56
giro_yo_y_gira_todo:
	ld a,(0c4dfh)		;9a57   ; lo que giras
	add a,a			;9a5a   ; por 2
	neg		;9a5b   ; cambia de signo
	ld hl,0c13fh		;9a5d   ; hacia donde apunta cada nave; la primera, la tuya
	add a,(hl)			;9a60   ; hacia donde apunta cada nave; la primera, la tuya
	ld (hl),a			;9a61   ; hacia donde apunta cada nave; la primera, la tuya
	ld a,(0c4d6h)		;9a62   ; lo que subes o bajas el morro
	or a			;9a65   ; ¿se mueve?
	ret z			;9a66
	ld b,a			;9a67
	ld a,(0c145h)		;9a68   ; el cabeceo de cada nave
	add a,b			;9a6b
	ld (0c145h),a		;9a6c   ; el cabeceo de cada nave
	ret			;9a6f
dos_bits_al_azar:
	call azar		;9a70   ; Dos numeros, en B y C
	ld a,b			;9a73
	and 003h		;9a74
	ret			;9a76
dos_ordenes_al_azar:
	call azar		;9a77   ; Dos numeros, en B y C
	ld a,b			;9a7a
	and 01fh		;9a7b
	ld (0c1d8h),a		;9a7d   ; lo que hace cada enemigo, al azar
	ld a,c			;9a80
	and 01fh		;9a81
	ld (0c1d9h),a		;9a83   ; lo que hace cada enemigo, al azar
	ret			;9a86
de_que_lado_lo_ves:		; Ocho lados
	ld hl,0c18dh		;9a87   ; que lado te ensena cada nave
	add hl,de			;9a8a   ; la de esa nave
	ld a,(hl)			;9a8b   ; que lado te ensena cada nave
	add a,050h		;9a8c
	ld c,000h		;9a8e
	sla a		;9a90
	rl c		;9a92
	sla a		;9a94
	rl c		;9a96
	sla a		;9a98
	rl c		;9a9a
	ret			;9a9c
que_escudo_ensena:
	ld hl,0c199h		;9a9d   ; que escudo del enemigo te da la cara
	add hl,de			;9aa0   ; la de esa nave
	ld c,(hl)			;9aa1   ; que escudo del enemigo te da la cara
	ret			;9aa2
dibuja_la_nave_en_dos_trozos:
	ld c,010h		;9aa3
	push de			;9aa5
	ld a,0ffh		;9aa6   ; FFh: si
	ld (0c1b0h),a		;9aa8   ; lo cerca que ha pasado
	call dibuja_un_trozo		;9aab
	push af			;9aae
	ld a,(0c1b0h)		;9aaf   ; lo cerca que ha pasado
	cp 0ffh		;9ab2
	jr nz,el_segundo_trozo		;9ab4
	pop af			;9ab6
	inc hl			;9ab7
	call quita_un_sprite		;9ab8   ; el de HL
	pop de			;9abb
	ret			;9abc
el_segundo_trozo:
	pop af			;9abd
	inc a			;9abe
	push af			;9abf
	ld a,b			;9ac0
	add a,010h		;9ac1   ; dieciseis puntos a la derecha
	ld b,a			;9ac3
	pop af			;9ac4
	inc e			;9ac5
	call pon_una_nave		;9ac6   ; Y si se sale de la ventana, recorta el dibujo
	pop de			;9ac9
	ret			;9aca
dibuja_la_nave_en_uno:
	ld c,008h		;9acb
	push de			;9acd
	call dibuja_un_trozo		;9ace
	ex de,hl			;9ad1
	inc hl			;9ad2
	call quita_un_sprite		;9ad3   ; el de HL
	pop de			;9ad6
	ret			;9ad7
dibuja_un_trozo:
	ld hl,0c2c0h		;9ad8   ; su columna en la pantalla; FFh, no se ve
	add hl,de			;9adb   ; la de esa nave o ese disparo
	ld a,(hl)			;9adc   ; su columna en la pantalla; FFh, no se ve
	cp 0ffh		;9add
	jr z,$+72		;9adf
	sub c			;9ae1
	push bc			;9ae2
	ld b,a			;9ae3
	ld hl,0c2cah		;9ae4   ; su linea en la pantalla
	add hl,de			;9ae7   ; la de esa nave o ese disparo
	ld a,(hl)			;9ae8   ; su linea en la pantalla
	sub 008h		;9ae9
	ld c,a			;9aeb
	ld hl,0c276h		;9aec   ; lo que queda del destello de cada impacto
	add hl,de			;9aef   ; la de ese disparo
	ld a,(hl)			;9af0   ; lo que queda del destello de cada impacto
	or a			;9af1
	ld hl,0000eh		;9af2
	jr z,ponlo		;9af5
	sra a		;9af7   ; entre 2
	cp 006h		;9af9
	jr c,con_el_destello		;9afb
	ld a,005h		;9afd
con_el_destello:
	push de			;9aff
	ld hl,09b21h		;9b00   ; dibujo del destello
	ld e,a			;9b03
	ld d,000h		;9b04
	add hl,de			;9b06
	ld a,(hl)			;9b07
	ld l,a			;9b08
	ld h,000h		;9b09
	pop de			;9b0b
ponlo:
	ex de,hl			;9b0c
	add hl,hl			;9b0d   ; por 2
	ex de,hl			;9b0e
	pop af			;9b0f
	push af			;9b10
	push hl			;9b11
	push bc			;9b12
	push de			;9b13
	call pon_una_nave		;9b14   ; Y si se sale de la ventana, recorta el dibujo
	ld a,000h		;9b17   ; a cero
	ld (0c1b0h),a		;9b19   ; lo cerca que ha pasado
	pop de			;9b1c
	pop bc			;9b1d
	pop hl			;9b1e
	pop af			;9b1f
	ret			;9b20

; ----------------------------------------------------------------------
; DATOS dibujo_del_destello
;   0x9b21..0x9b27  (6 bytes)
DATA_dibujo_del_destello:
	defb 00eh,00bh,00ah,009h,008h,006h	; 9b21

; ======================================================================
; CODIGO 0x9b27..0x9c80  (345 bytes)
; ======================================================================


quitalo:		; Los dos trozos
	push de			;9b27
	ex de,hl			;9b28
	add hl,hl			;9b29   ; por 2
	push hl			;9b2a
	call quita_un_sprite		;9b2b   ; el de HL
	pop hl			;9b2e
	push hl			;9b2f
	inc hl			;9b30
	call quita_un_sprite		;9b31   ; el de HL
	pop hl			;9b34
	pop de			;9b35
	ret			;9b36
donde_se_ve:		; De angulos a puntos
	ld hl,0c2b6h		;9b37   ; por donde se ve cada cosa, a lo alto
	add hl,de			;9b3a   ; la de esa nave o ese disparo
	ld a,(hl)			;9b3b   ; por donde se ve cada cosa, a lo alto
	add a,040h		;9b3c
	sub 00ch		;9b3e
	cp 068h		;9b40   ; fuera de la ventana
	jr nc,no_se_ve_2		;9b42
	sub 068h		;9b44
	neg		;9b46   ; lo de arriba, arriba
	ld hl,0c2cah		;9b48   ; su linea en la pantalla
	add hl,de			;9b4b   ; la de esa nave o ese disparo
	ld (hl),a			;9b4c   ; su linea en la pantalla
	ld hl,0c2ach		;9b4d   ; por donde se ve cada cosa, a lo ancho
	add hl,de			;9b50   ; la de esa nave o ese disparo
	ld a,(hl)			;9b51   ; por donde se ve cada cosa, a lo ancho
	add a,02ah		;9b52
	cp 054h		;9b54
	jr nc,no_se_ve_2		;9b56
	sla a		;9b58   ; dos puntos por unidad
	sub 0e7h		;9b5a
	neg		;9b5c   ; cambia de signo
	ld hl,0c2c0h		;9b5e   ; su columna en la pantalla; FFh, no se ve
	add hl,de			;9b61   ; la de esa nave o ese disparo
	ld (hl),a			;9b62   ; su columna en la pantalla; FFh, no se ve
	ret			;9b63
no_se_ve_2:
	ld a,0ffh		;9b64
	ld hl,0c2c0h		;9b66   ; su columna en la pantalla; FFh, no se ve
	add hl,de			;9b69   ; la de esa nave o ese disparo
	ld (hl),a			;9b6a   ; su columna en la pantalla; FFh, no se ve
	ret			;9b6b
por_que_lado_esta:		; Delante, detras o a un lado
	ld hl,0c2ach		;9b6c   ; por donde se ve cada cosa, a lo ancho
	add hl,de			;9b6f   ; la de esa nave o ese disparo
	ld (0c1b1h),hl		;9b70   ; para apuntar
	call en_que_cuarto		;9b73
	ld hl,0c1cdh		;9b76   ; por que lado tuyo esta cada uno: 0 delante, 1, 2 detras, 3
	add hl,de			;9b79   ; la de ese enemigo
	ld a,b			;9b7a
	ld (hl),a			;9b7b   ; por que lado tuyo esta cada uno: 0 delante, 1, 2 detras, 3
	ld a,004h		;9b7c
	cp e			;9b7e
	ret c			;9b7f
	ld hl,0c18dh		;9b80   ; que lado te ensena cada nave
	add hl,de			;9b83   ; la de esa nave
	ld (0c1b1h),hl		;9b84   ; para apuntar
	call en_que_cuarto		;9b87
	ld hl,0c199h		;9b8a   ; que escudo del enemigo te da la cara
	add hl,de			;9b8d   ; la de esa nave
	ld a,b			;9b8e
	ld (hl),a			;9b8f   ; que escudo del enemigo te da la cara
	ret			;9b90
en_que_cuarto:
	ld hl,(0c1b1h)		;9b91   ; para apuntar
	ld a,(hl)			;9b94   ; el angulo
	add a,020h		;9b95   ; un octavo de vuelta
	ld b,000h		;9b97
	sla a		;9b99   ; los dos bits de arriba
	rl b		;9b9b
	sla a		;9b9d
	rl b		;9b9f
	ret			;9ba1
no_lo_llama_nadie_2:
	cp 002h		;9ba2
	ret nz			;9ba4
	ld b,000h		;9ba5
	ret			;9ba7
direccion_desde_tu_morro:
	ld hl,0c16bh		;9ba8   ; en que direccion esta cada nave
	add hl,de			;9bab   ; la de esa nave
	ld a,(hl)			;9bac   ; en que direccion esta cada nave
	ld b,a			;9bad
	ld hl,0c13fh		;9bae   ; hacia donde apunta cada nave; la primera, la tuya
	sub (hl)			;9bb1   ; hacia donde apunta cada nave; la primera, la tuya
	ld hl,0c2ach		;9bb2   ; por donde se ve cada cosa, a lo ancho
	add hl,de			;9bb5   ; la de esa nave o ese disparo
	ld (hl),a			;9bb6   ; por donde se ve cada cosa, a lo ancho
	ld hl,0c13fh		;9bb7   ; hacia donde apunta cada nave; la primera, la tuya
	add hl,de			;9bba   ; la de esa nave
	ld a,(hl)			;9bbb   ; hacia donde apunta cada nave; la primera, la tuya
	neg		;9bbc   ; cambia de signo
	add a,080h		;9bbe
	add a,b			;9bc0
	ld hl,0c18dh		;9bc1   ; que lado te ensena cada nave
	add hl,de			;9bc4   ; la de esa nave
	ld (hl),a			;9bc5   ; que lado te ensena cada nave
	ld hl,0c177h		;9bc6   ; a que altura esta cada nave
	add hl,de			;9bc9   ; la de esa nave
	ld a,(hl)			;9bca   ; a que altura esta cada nave
	ld hl,0c145h		;9bcb   ; el cabeceo de cada nave
	sub (hl)			;9bce   ; el cabeceo de cada nave
	ld hl,0c2b6h		;9bcf   ; por donde se ve cada cosa, a lo alto
	add hl,de			;9bd2   ; la de esa nave o ese disparo
	ld (hl),a			;9bd3   ; por donde se ve cada cosa, a lo alto
	ret			;9bd4
calcula_donde_esta:		; Angulos y distancia
	push de			;9bd5
	ld hl,(0c1b5h)		;9bd6   ; X de cada nave
	ld (0c130h),hl		;9bd9   ; X del que mira; en el titulo, el grosor de la letra
	ld hl,(0c1c1h)		;9bdc   ; Y de cada nave
	ld (0c12ch),hl		;9bdf   ; Y del que mira
	ld hl,(0c21ch)		;9be2   ; Z de cada nave
	ld (0c128h),hl		;9be5   ; Z del que mira
	sla e		;9be8
	ld hl,0c1b5h		;9bea   ; X de cada nave
	add hl,de			;9bed   ; la de esa nave
	ld a,(hl)			;9bee   ; X de cada nave
	ld (0c132h),a		;9bef   ; X del mirado
	inc hl			;9bf2
	ld a,(hl)			;9bf3
	ld (0c133h),a		;9bf4   ; X del mirado
	ld hl,0c1c1h		;9bf7   ; Y de cada nave
	add hl,de			;9bfa   ; la de esa nave
	ld a,(hl)			;9bfb   ; Y de cada nave
	ld (0c12eh),a		;9bfc   ; Y del mirado
	inc hl			;9bff
	ld a,(hl)			;9c00
	ld (0c12fh),a		;9c01   ; Y del mirado
	ld hl,0c21ch		;9c04   ; Z de cada nave
	add hl,de			;9c07   ; la de esa nave
	ld a,(hl)			;9c08   ; Z de cada nave
	ld (0c12ah),a		;9c09   ; Z del mirado
	inc hl			;9c0c
	ld a,(hl)			;9c0d
	ld (0c12bh),a		;9c0e   ; Z del mirado
	call direccion_y_distancia		;9c11   ; dos angulos y HL
	pop de			;9c14
	push de			;9c15
	ld hl,0c16bh		;9c16   ; en que direccion esta cada nave
	add hl,de			;9c19   ; la de esa nave
	ld a,(0c11eh)		;9c1a   ; el angulo a lo ancho
	ld (hl),a			;9c1d   ; en que direccion esta cada nave
	ld hl,0c177h		;9c1e   ; a que altura esta cada nave
	add hl,de			;9c21   ; la de esa nave
	ld a,(0c134h)		;9c22   ; el angulo a lo alto
	ld (hl),a			;9c25   ; a que altura esta cada nave
	ld hl,(0c122h)		;9c26   ; la diferencia en X
	ld (0c110h),hl		;9c29   ; un lado, para la hipotenusa
	ld hl,(0c126h)		;9c2c   ; la diferencia en Y
	ld (0c112h),hl		;9c2f   ; el otro lado
	ld hl,(0c187h)		;9c32   ; la diferencia en Z
	ld (0c114h),hl		;9c35   ; y el tercero
	call distancia		;9c38   ; Raiz de los tres cuadrados
	pop de			;9c3b
	push hl			;9c3c
	ld hl,0c151h		;9c3d   ; la distancia a cada nave
	add hl,de			;9c40   ; la de esa nave
	add hl,de			;9c41   ; la de esa nave
	pop bc			;9c42
	ld (hl),c			;9c43   ; la distancia a cada nave
	inc hl			;9c44
	ld (hl),b			;9c45
	ret			;9c46
dibuja_al_enemigo:		; Segun la distancia
	ld hl,0c151h		;9c47   ; la distancia a cada nave
	add hl,de			;9c4a   ; la de esa nave
	add hl,de			;9c4b   ; la de esa nave
	ld a,(hl)			;9c4c   ; la distancia a cada nave
	ld c,a			;9c4d
	inc hl			;9c4e
	ld a,(hl)			;9c4f
	ld b,a			;9c50
	or a			;9c51   ; a menos de 256?
	jr nz,a_media_distancia_2		;9c52
	call de_que_lado_lo_ves		;9c54   ; Ocho lados
	ld a,c			;9c57
	add a,a			;9c58   ; por 2
	ld b,a			;9c59
	jp dibuja_la_nave_en_dos_trozos		;9c5a
a_media_distancia_2:
	cp 005h		;9c5d
	jr nc,$+41		;9c5f
	call de_que_lado_lo_ves		;9c61   ; Ocho lados
	ld a,c			;9c64
	or a			;9c65
	jr z,de_lado_entero		;9c66
	cp 004h		;9c68
	jr nz,de_otro_lado		;9c6a
	ld b,015h		;9c6c
	jr pintalo		;9c6e
de_lado_entero:
	ld b,010h		;9c70
pintalo:
	jp dibuja_la_nave_en_dos_trozos		;9c72
de_otro_lado:
	ld b,000h		;9c75
	ld hl,09c80h		;9c77   ; nave de cerca
	add hl,bc			;9c7a   ; el que toca
	ld a,(hl)			;9c7b
	ld b,a			;9c7c
	jp dibuja_la_nave_en_uno		;9c7d

; ----------------------------------------------------------------------
; DATOS nave_de_cerca: Un dibujo por cada lado
;   0x9c80..0x9c88  (8 bytes)
DATA_nave_de_cerca:
	defb 010h,012h,013h,014h,015h,014h,017h,012h	; 9c80  ........

; ======================================================================
; CODIGO 0x9c88..0x9c9a  (18 bytes)
; ======================================================================


mas_lejos:
	cp 00ah		;9c88
	jr nc,$+24		;9c8a
	call de_que_lado_lo_ves		;9c8c   ; Ocho lados
	ld b,000h		;9c8f
	ld hl,09c9ah		;9c91   ; nave a media distancia
	add hl,bc			;9c94   ; el que toca
	ld a,(hl)			;9c95
	ld b,a			;9c96
	jp dibuja_la_nave_en_uno		;9c97

; ----------------------------------------------------------------------
; DATOS nave_a_media_distancia
;   0x9c9a..0x9ca2  (8 bytes)
DATA_nave_a_media_distancia:
	defb 018h,019h,01ah,01bh,01ch,01bh,01dh,019h	; 9c9a  ........

; ======================================================================
; CODIGO 0x9ca2..0x9cb4  (18 bytes)
; ======================================================================


mas_lejos_todavia:
	cp 00fh		;9ca2
	jr nc,$+20		;9ca4
	call que_escudo_ensena		;9ca6
	ld b,000h		;9ca9
	ld hl,09cb4h		;9cab   ; nave de lejos
	add hl,bc			;9cae   ; el que toca
	ld a,(hl)			;9caf
	ld b,a			;9cb0
	jp dibuja_la_nave_en_uno		;9cb1

; ----------------------------------------------------------------------
; DATOS nave_de_lejos
;   0x9cb4..0x9cb8  (4 bytes)
DATA_nave_de_lejos:
	defb 020h,01fh,020h,01eh	; 9cb4

; ======================================================================
; CODIGO 0x9cb8..0x9dd8  (288 bytes)
; ======================================================================


un_punto:
	cp 014h		;9cb8   ; ni eso
	jp nc,quitalo		;9cba   ; Los dos trozos
	ld b,021h		;9cbd
	jp dibuja_la_nave_en_uno		;9cbf
quita_un_sprite:
	push de			;9cc2
	add hl,hl			;9cc3   ; por 4
	add hl,hl			;9cc4
	ld de,0cf5eh		;9cc5   ; los sprites
	add hl,de			;9cc8
	ld a,0d1h		;9cc9   ; fuera de la pantalla
	ld (hl),a			;9ccb
	pop de			;9ccc
	ret			;9ccd
busca_la_distancia:
	ld hl,(0c122h)		;9cce   ; la diferencia en X
	ld (0c110h),hl		;9cd1   ; un lado, para la hipotenusa
	ld hl,(0c126h)		;9cd4   ; la diferencia en Y
	ld (0c112h),hl		;9cd7   ; el otro lado
	ld hl,(0c187h)		;9cda   ; la diferencia en Z
	ld (0c114h),hl		;9cdd   ; y el tercero
	push de			;9ce0
	call distancia		;9ce1   ; Raiz de los tres cuadrados
	pop de			;9ce4
	srl h		;9ce5   ; HL entre 4
	rr l		;9ce7
	srl h		;9ce9
	rr l		;9ceb
	ld a,000h		;9ced   ; ¿es cero?
	cp h			;9cef
	jr nz,lo_mas_que_cabe		;9cf0
	ld b,l			;9cf2
	jr y_acelera		;9cf3
lo_mas_que_cabe:
	ld b,020h		;9cf5
y_acelera:
	jp cambia_su_velocidad		;9cf7

; ----------------------------------------------------------------------
; ===== COMO PIENSA EL ENEMIGO =====
; ----------------------------------------------------------------------
maniobra:
	push de			;9cfa
	ld hl,0c1d7h		;9cfb   ; lo que hace cada enemigo, al azar
	add hl,de			;9cfe   ; la de esa nave
	ld a,(hl)			;9cff   ; lo que le ha tocado
	cp 008h		;9d00
	jr c,sigue_a_lo_suyo		;9d02
	ld a,001h		;9d04
	jr se_pone_a_tu_lado		;9d06
sigue_a_lo_suyo:
	cp 006h		;9d08
	jr nc,va_a_por_ti		;9d0a
	cp 004h		;9d0c
	jr c,se_pone_a_tu_lado		;9d0e
	ld a,(0c1fbh)		;9d10   ; para la maniobra
se_pone_a_tu_lado:
	call un_punto_cerca_de_ti		;9d13   ; Delante, detras o a un lado, dieciseis pasos mas alla
	ld hl,(0c1bfh)		;9d16   ; X del punto al que va el enemigo
	ld (0c132h),hl		;9d19   ; X del mirado
	ld hl,(0c1cbh)		;9d1c   ; Y del punto al que va el enemigo
	ld (0c12eh),hl		;9d1f   ; Y del mirado
	ld hl,(0c226h)		;9d22   ; Z del punto al que va el enemigo
	ld (0c12ah),hl		;9d25   ; Z del mirado
	jr calcula_el_rumbo		;9d28
va_a_por_ti:
	ld hl,(0c1b5h)		;9d2a   ; X de cada nave
	ld (0c132h),hl		;9d2d   ; X del mirado
	ld hl,(0c1c1h)		;9d30   ; Y de cada nave
	ld (0c12eh),hl		;9d33   ; Y del mirado
	ld hl,(0c21ch)		;9d36   ; Z de cada nave
	ld (0c12ah),hl		;9d39   ; Z del mirado
calcula_el_rumbo:
	ld hl,0c1b5h		;9d3c   ; X de cada nave
	add hl,de			;9d3f   ; la de esa nave
	add hl,de			;9d40   ; la de esa nave
	ld a,(hl)			;9d41   ; X de cada nave
	ld (0c130h),a		;9d42   ; X del que mira; en el titulo, el grosor de la letra
	inc hl			;9d45
	ld a,(hl)			;9d46
	ld (0c131h),a		;9d47   ; X del que mira; en el titulo, el grosor de la letra
	ld hl,0c1c1h		;9d4a   ; Y de cada nave
	add hl,de			;9d4d   ; la de esa nave
	add hl,de			;9d4e   ; la de esa nave
	ld a,(hl)			;9d4f   ; Y de cada nave
	ld (0c12ch),a		;9d50   ; Y del que mira
	inc hl			;9d53
	ld a,(hl)			;9d54
	ld (0c12dh),a		;9d55   ; Y del que mira
	ld hl,0c21ch		;9d58   ; Z de cada nave
	add hl,de			;9d5b   ; la de esa nave
	add hl,de			;9d5c   ; la de esa nave
	ld a,(hl)			;9d5d   ; Z de cada nave
	ld (0c128h),a		;9d5e   ; Z del que mira
	inc hl			;9d61
	ld a,(hl)			;9d62
	ld (0c129h),a		;9d63   ; Z del que mira
	call direccion_y_distancia		;9d66   ; dos angulos y HL
	pop de			;9d69
	ld a,(0c11eh)		;9d6a   ; el angulo a lo ancho
	ld b,a			;9d6d
	ld a,(0c134h)		;9d6e   ; el angulo a lo alto
	ld c,a			;9d71
	call gira_hacia_alli		;9d72
	jp busca_la_distancia		;9d75
un_punto_cerca_de_ti:		; Delante, detras o a un lado, dieciseis pasos mas alla
	push de			;9d78
	ld hl,09dd8h		;9d79   ; rumbos de la maniobra
	call extiende_el_signo		;9d7c   ; A, en DE
	add hl,de			;9d7f
	ld a,(hl)			;9d80
	ld hl,0c13fh		;9d81   ; hacia donde apunta cada nave; la primera, la tuya
	add a,(hl)			;9d84   ; hacia donde apunta cada nave; la primera, la tuya
	ld (0c144h),a		;9d85   ; el rumbo del punto al que va el enemigo
	push bc			;9d88
	call azar		;9d89   ; Dos numeros, en B y C
	ld a,b			;9d8c
	and 01fh		;9d8d
	sub 00fh		;9d8f   ; un poco mas arriba o mas abajo
	ld hl,0c145h		;9d91   ; el cabeceo de cada nave
	add a,(hl)			;9d94   ; el cabeceo de cada nave
	pop bc			;9d95
	ld (0c14ah),a		;9d96   ; el cabeceo del punto al que va el enemigo
	ld hl,(0c1b5h)		;9d99   ; X de cada nave
	ld (0c1bfh),hl		;9d9c   ; X del punto al que va el enemigo
	ld hl,(0c1c1h)		;9d9f   ; Y de cada nave
	ld (0c1cbh),hl		;9da2   ; Y del punto al que va el enemigo
	ld hl,(0c21ch)		;9da5   ; Z de cada nave
	ld (0c226h),hl		;9da8   ; Z del punto al que va el enemigo
	ld a,b			;9dab
	ld (0c150h),a		;9dac   ; la velocidad del punto al que va el enemigo
	ld de,00005h		;9daf   ; su ultimo byte: como va
	call avanza_una_nave		;9db2   ; Con su rumbo y su velocidad
	ld hl,(0c10eh)		;9db5   ; lo que avanza en Y
	add hl,hl			;9db8   ; dieciseis pasos
	add hl,hl			;9db9
	add hl,hl			;9dba
	add hl,hl			;9dbb
	ld (0c10eh),hl		;9dbc   ; lo que avanza en Y
	ld hl,(0c10ch)		;9dbf   ; lo que avanza en Z
	add hl,hl			;9dc2   ; por 16
	add hl,hl			;9dc3
	add hl,hl			;9dc4
	add hl,hl			;9dc5
	ld (0c10ch),hl		;9dc6   ; lo que avanza en Z
	ld hl,(0c10ah)		;9dc9   ; lo que avanza en X
	add hl,hl			;9dcc   ; por 16
	add hl,hl			;9dcd
	add hl,hl			;9dce
	add hl,hl			;9dcf
	ld (0c10ah),hl		;9dd0   ; lo que avanza en X
	call suma_lo_que_avanza		;9dd3
	pop de			;9dd6
	ret			;9dd7

; ----------------------------------------------------------------------
; DATOS rumbos_de_la_maniobra: Delante, a un lado, detras y al otro
;   0x9dd8..0x9ddc  (4 bytes)
DATA_rumbos_de_la_maniobra:
	defb 000h,040h,080h,0c0h	; 9dd8

; ======================================================================
; CODIGO 0x9ddc..0xa257  (1147 bytes)
; ======================================================================


avanza_una_nave:		; Con su rumbo y su velocidad
	push de			;9ddc
	ld hl,0c13fh		;9ddd   ; hacia donde apunta cada nave; la primera, la tuya
	add hl,de			;9de0   ; la de esa nave
	ld a,(hl)			;9de1   ; hacia donde apunta cada nave; la primera, la tuya
	ld (0c103h),a		;9de2   ; giro, para mirar el seno
	ld a,000h		;9de5   ; a cero
	ld (0c104h),a		;9de7   ; giro, para mirar el seno
	ld (0c106h),a		;9dea   ; cabeceo, para mirar el seno
	ld hl,0c145h		;9ded   ; el cabeceo de cada nave
	add hl,de			;9df0   ; la de esa nave
	ld a,(hl)			;9df1   ; el cabeceo de cada nave
	ld (0c105h),a		;9df2   ; cabeceo, para mirar el seno
	ld hl,0c14bh		;9df5   ; la velocidad de cada nave
	add hl,de			;9df8   ; la de esa nave
	ld a,(hl)			;9df9   ; la velocidad de cada nave
	ld (0c109h),a		;9dfa   ; velocidad, para el calculo
	call de_rumbo_y_velocidad_a_X_Y_Z		;9dfd
	pop de			;9e00
suma_lo_que_avanza:
	ld hl,(0c10ah)		;9e01   ; lo que avanza en X
	ld (0c1b1h),hl		;9e04   ; para apuntar
	ld hl,0c1b5h		;9e07   ; X de cada nave
	call suma_en_un_eje		;9e0a
	ld hl,(0c10eh)		;9e0d   ; lo que avanza en Y
	ld (0c1b1h),hl		;9e10   ; para apuntar
	ld hl,0c1c1h		;9e13   ; Y de cada nave
	call suma_en_un_eje		;9e16
	ld hl,(0c10ch)		;9e19   ; lo que avanza en Z
	ld (0c1b1h),hl		;9e1c   ; para apuntar
	ld hl,0c21ch		;9e1f   ; Z de cada nave
	jp suma_en_un_eje		;9e22
suma_en_un_eje:
	push de			;9e25
	add hl,de			;9e26
	add hl,de			;9e27
	ld a,(hl)			;9e28   ; donde estaba
	ld c,a			;9e29
	ld (0c700h),hl		;9e2a   ; para apuntar
	inc hl			;9e2d
	ld a,(hl)			;9e2e
	ld b,a			;9e2f
	ld hl,(0c1b1h)		;9e30   ; para apuntar
	ld a,h			;9e33
	call extiende_el_signo		;9e34   ; A, en DE
	ex de,hl			;9e37
	add hl,bc			;9e38   ; y lo que avanza
	ex de,hl			;9e39
	ld hl,(0c700h)		;9e3a   ; para apuntar
	ld a,e			;9e3d
	ld (hl),a			;9e3e
	inc hl			;9e3f
	ld a,d			;9e40
	ld (hl),a			;9e41
	pop de			;9e42
	ret			;9e43
cambia_su_velocidad:
	call sin_pasarse_de_lo_que_acelera		;9e44
	ld hl,(0c702h)		;9e47   ; para apuntar
	ld a,b			;9e4a
	ld (hl),a			;9e4b
	ret			;9e4c
sin_pasarse_de_lo_que_acelera:
	ld hl,0c1e3h		;9e4d   ; lo que acelera cada uno
	add hl,de			;9e50   ; la de esa nave
	ld a,(hl)			;9e51   ; lo que puede acelerar
	ld c,a			;9e52
	ld hl,0c14bh		;9e53   ; la velocidad de cada nave
	add hl,de			;9e56   ; la de esa nave
	ld a,(hl)			;9e57   ; a cuanto va
	ld (0c702h),hl		;9e58   ; para apuntar
	ld h,a			;9e5b
	cp b			;9e5c
	jr nc,frena		;9e5d
	neg		;9e5f   ; cambia de signo
	add a,b			;9e61
	cp c			;9e62
	jr c,ni_de_su_maximo		;9e63
	ld a,h			;9e65
	add a,c			;9e66
ni_de_su_maximo:
	ld b,a			;9e67
	ld hl,0c707h		;9e68   ; la velocidad maxima de cada nave
	add hl,de			;9e6b   ; la de esa nave
	ld a,(hl)			;9e6c   ; la velocidad maxima de cada nave
	cp b			;9e6d
	ret nc			;9e6e
	ld b,a			;9e6f
	ret			;9e70
frena:
	sub b			;9e71   ; cuanto tiene que frenar
	cp c			;9e72
	ret c			;9e73   ; puede de una vez
	ld a,h			;9e74
	sub c			;9e75
	ld b,a			;9e76
	ret			;9e77
gira_hacia_alli:
	push bc			;9e78
	ld hl,0c1e9h		;9e79   ; lo que gira cada uno
	add hl,de			;9e7c   ; la de esa nave
	ld a,(hl)			;9e7d   ; lo que gira cada uno
	ld c,a			;9e7e
	ld (0c700h),a		;9e7f   ; para apuntar
	ld hl,0c13fh		;9e82   ; hacia donde apunta cada nave; la primera, la tuya
	add hl,de			;9e85   ; la de esa nave
	ld a,(hl)			;9e86   ; hacia donde apunta cada nave; la primera, la tuya
	push hl			;9e87
	call sin_pasarse_de_lo_que_gira		;9e88
	pop hl			;9e8b
	ld a,b			;9e8c
	ld (hl),a			;9e8d
	pop bc			;9e8e
	ld b,c			;9e8f
	ld (0c700h),a		;9e90   ; para apuntar
	ld c,a			;9e93
	ld hl,0c145h		;9e94   ; el cabeceo de cada nave
	add hl,de			;9e97   ; la de esa nave
	ld a,(hl)			;9e98   ; el cabeceo de cada nave
	push hl			;9e99
	call sin_pasarse_de_lo_que_gira		;9e9a
	pop hl			;9e9d
	ld a,b			;9e9e
	ld (hl),a			;9e9f
	ret			;9ea0
sin_pasarse_de_lo_que_gira:
	ld l,a			;9ea1
	sub 080h		;9ea2   ; a que lado queda mas cerca
	neg		;9ea4   ; cambia de signo
	add a,b			;9ea6
	cp 080h		;9ea7   ; ¿negativo?
	jr nc,por_el_otro_lado		;9ea9
	sub 080h		;9eab
	neg		;9ead   ; cambia de signo
	cp c			;9eaf
	ret c			;9eb0
	ld a,l			;9eb1
	sub c			;9eb2
	ld b,a			;9eb3
	ret			;9eb4
por_el_otro_lado:
	sub 080h		;9eb5
	cp c			;9eb7
	ret c			;9eb8
	ld a,l			;9eb9
	add a,c			;9eba   ; gira lo que puede
	ld b,a			;9ebb
	ret			;9ebc
decide:
	call azar		;9ebd   ; Dos numeros, en B y C
	ld a,b			;9ec0
	cp 003h		;9ec1   ; una de cada ochenta y cinco veces, porque si
	jp c,maniobra		;9ec3
	ld hl,0c199h		;9ec6   ; que escudo del enemigo te da la cara
	add hl,de			;9ec9   ; la de esa nave
	ld a,(hl)			;9eca   ; que escudo del enemigo te da la cara
	or a			;9ecb
	jp nz,maniobra		;9ecc
	ld hl,0c1cdh		;9ecf   ; por que lado tuyo esta cada uno: 0 delante, 1, 2 detras, 3
	add hl,de			;9ed2   ; la de ese enemigo
	ld a,(hl)			;9ed3   ; por que lado tuyo esta cada uno: 0 delante, 1, 2 detras, 3
	or a			;9ed4
	jp nz,maniobra		;9ed5
	ld hl,0c152h		;9ed8   ; la distancia a cada nave
	add hl,de			;9edb   ; la de esa nave
	add hl,de			;9edc   ; la de esa nave
	ld a,(hl)			;9edd   ; la distancia a cada nave
	cp 002h		;9ede   ; muy cerca
	jp c,maniobra		;9ee0
	cp 00ah		;9ee3   ; o muy lejos
	jp nc,maniobra		;9ee5
	call azar		;9ee8   ; Dos numeros, en B y C
	ld a,b			;9eeb
	and 007h		;9eec   ; te tiene de cara: frena y dispara
	ld b,a			;9eee
	jp cambia_su_velocidad		;9eef

; ----------------------------------------------------------------------
; ===== LAS CUENTAS =====
; ----------------------------------------------------------------------
de_rumbo_y_velocidad_a_X_Y_Z:
	ld de,(0c103h)		;9ef2   ; giro, para mirar el seno
	ld hl,0c3d4h		;9ef6   ; la tabla de cosenos
	add hl,de			;9ef9   ; la de ese angulo
	ld a,(hl)			;9efa   ; la tabla de cosenos
	call extiende_el_signo		;9efb   ; con signo
	ld (0c185h),de		;9efe   ; el coseno del giro
	push de			;9f02
	ld de,(0c105h)		;9f03   ; cabeceo, para mirar el seno
	ld hl,0c3d4h		;9f07   ; la tabla de cosenos
	add hl,de			;9f0a   ; la de ese angulo
	ld a,(hl)			;9f0b   ; la tabla de cosenos
	call extiende_el_signo		;9f0c   ; A, en DE
	pop hl			;9f0f
	ld a,(0c109h)		;9f10   ; velocidad, para el calculo
	call por_la_velocidad		;9f13   ; lo que avanza a lo ancho
	ld (0c10ah),hl		;9f16   ; lo que avanza en X
	ld hl,0c2d4h		;9f19   ; la tabla de senos
	ld de,(0c103h)		;9f1c   ; giro, para mirar el seno
	add hl,de			;9f20
	ld a,(hl)			;9f21   ; la tabla de senos
	call extiende_el_signo		;9f22   ; A, en DE
	ex de,hl			;9f25
	call por_la_de_antes		;9f26   ; y a lo largo
	ld (0c10eh),hl		;9f29   ; lo que avanza en Y
	ld de,(0c105h)		;9f2c   ; cabeceo, para mirar el seno
	ld hl,0c2d4h		;9f30   ; la tabla de senos
	add hl,de			;9f33   ; la de ese angulo
	ld a,(hl)			;9f34   ; la tabla de senos
	call extiende_el_signo		;9f35   ; A, en DE
	ld a,(0c109h)		;9f38   ; velocidad, para el calculo
	ld b,a			;9f3b
	call multiplica_con_signo_2		;9f3c   ; DE por B, con signo
	sla l		;9f3f   ; HL por 8
	rl h		;9f41
	sla l		;9f43
	rl h		;9f45
	sla l		;9f47
	rl h		;9f49
	ld (0c10ch),hl		;9f4b   ; lo que avanza en Z
	ret			;9f4e
por_la_velocidad:
	push hl			;9f4f
	ld b,a			;9f50
	call multiplica_con_signo_2		;9f51   ; DE por B, con signo
	ld (0c1a9h),hl		;9f54   ; la velocidad por el coseno
entre_dieciseis:
	sra h		;9f57   ; HL entre 16
	rr l		;9f59
	sra h		;9f5b
	rr l		;9f5d
	sra h		;9f5f
	rr l		;9f61
	sra h		;9f63
	rr l		;9f65
	ex de,hl			;9f67
	pop bc			;9f68
	jp multiplica_con_signo		;9f69   ; y por el rumbo
por_la_de_antes:
	push hl			;9f6c
	ld hl,(0c1a9h)		;9f6d   ; la velocidad por el coseno
	jr entre_dieciseis		;9f70
distancia:		; Raiz de los tres cuadrados
	ld a,(0c111h)		;9f72   ; un lado, para la hipotenusa
	or a			;9f75   ; cabe en un byte?
	jr nz,es_grande		;9f76   ; Entre cuatro, y luego por cuatro
	ld a,(0c113h)		;9f78   ; el otro lado
	or a			;9f7b
	jr nz,es_grande		;9f7c   ; Entre cuatro, y luego por cuatro
	ld a,(0c115h)		;9f7e   ; y el tercero
	or a			;9f81
	jr nz,es_grande		;9f82   ; Entre cuatro, y luego por cuatro
	ld a,(0c114h)		;9f84   ; y el tercero
	ld (0c11ah),a		;9f87   ; el tercer lado, en un byte
	ld a,(0c112h)		;9f8a   ; el otro lado
	ld (0c118h),a		;9f8d   ; el segundo lado, en un byte
	ld a,(0c110h)		;9f90   ; un lado, para la hipotenusa
	ld (0c116h),a		;9f93   ; el primer lado, en un byte
	call suma_los_cuadrados		;9f96   ; y saca la raiz
	ex de,hl			;9f99
	ret			;9f9a
es_grande:		; Entre cuatro, y luego por cuatro
	ld hl,(0c110h)		;9f9b   ; un lado, para la hipotenusa
	srl h		;9f9e   ; HL entre 4
	rr l		;9fa0
	srl h		;9fa2
	rr l		;9fa4
	ld (0c189h),hl		;9fa6   ; para apuntar
	ld hl,(0c112h)		;9fa9   ; el otro lado
	srl h		;9fac   ; HL entre 4
	rr l		;9fae
	srl h		;9fb0
	rr l		;9fb2
	ld (0c18bh),hl		;9fb4   ; para apuntar
	ld hl,(0c114h)		;9fb7   ; y el tercero
	srl h		;9fba   ; HL entre 4
	rr l		;9fbc
	srl h		;9fbe
	rr l		;9fc0
	ld a,000h		;9fc2   ; ¿es cero?
	cp h			;9fc4
	jr nz,es_muy_grande		;9fc5   ; Solo el byte de arriba
	ld a,l			;9fc7
	ld (0c11ah),a		;9fc8   ; el tercer lado, en un byte
	ld hl,(0c18bh)		;9fcb   ; para apuntar
	ld a,000h		;9fce   ; ¿es cero?
	cp h			;9fd0
	jr nz,es_muy_grande		;9fd1   ; Solo el byte de arriba
	ld a,l			;9fd3
	ld (0c118h),a		;9fd4   ; el segundo lado, en un byte
	ld hl,(0c189h)		;9fd7   ; para apuntar
	ld a,000h		;9fda   ; ¿es cero?
	cp h			;9fdc
	jr nz,es_muy_grande		;9fdd   ; Solo el byte de arriba
	ld a,l			;9fdf
	ld (0c116h),a		;9fe0   ; el primer lado, en un byte
	call suma_los_cuadrados		;9fe3   ; y saca la raiz
	ex de,hl			;9fe6
	sla l		;9fe7   ; HL por 4
	rl h		;9fe9
	sla l		;9feb
	rl h		;9fed
	ret			;9fef
es_muy_grande:		; Solo el byte de arriba
	ld hl,(0c110h)		;9ff0   ; un lado, para la hipotenusa
	add hl,de			;9ff3
	ld a,h			;9ff4
	ld (0c116h),a		;9ff5   ; el primer lado, en un byte
	ld hl,(0c112h)		;9ff8   ; el otro lado
	ld a,h			;9ffb
	ld (0c118h),a		;9ffc   ; el segundo lado, en un byte
	ld hl,(0c114h)		;9fff   ; y el tercero
	ld a,h			;a002
	ld (0c11ah),a		;a003   ; el tercer lado, en un byte
	call suma_los_cuadrados		;a006   ; y saca la raiz
	ex de,hl			;a009
	ld h,l			;a00a
	ld l,000h		;a00b
	ret			;a00d
suma_los_cuadrados:
	ld a,(0c116h)		;a00e   ; el primer lado, en un byte
	ld b,a			;a011
	ld e,a			;a012
	ld d,000h		;a013
	call multiplica_por_8_bits		;a015   ; DE por B, en HL
	srl h		;a018   ; HL entre 4
	rr l		;a01a
	srl h		;a01c
	rr l		;a01e
	push hl			;a020
	ld a,(0c118h)		;a021   ; el segundo lado, en un byte
	ld b,a			;a024
	ld e,a			;a025
	ld d,000h		;a026
	call multiplica_por_8_bits		;a028   ; DE por B, en HL
	srl h		;a02b   ; HL entre 4
	rr l		;a02d
	srl h		;a02f
	rr l		;a031
	pop de			;a033
	add hl,de			;a034
	push hl			;a035
	ld a,(0c11ah)		;a036   ; el tercer lado, en un byte
	ld b,a			;a039
	ld e,a			;a03a
	ld d,000h		;a03b
	call multiplica_por_8_bits		;a03d   ; DE por B, en HL
	srl h		;a040   ; HL entre 4
	rr l		;a042
	srl h		;a044
	rr l		;a046
	pop de			;a048
	add hl,de			;a049
	call raiz_cuadrada		;a04a   ; Probando: la media entre el numero y lo que sale de dividir
	sla e		;a04d   ; DE por 2
	rl d		;a04f
	ret			;a051
direccion_y_distancia:
	call diferencias_y_cuadrante		;a052   ; en positivo
	call angulo_del_primer_cuarto		;a055   ; con la tabla de tangentes
	call angulo_de_la_vuelta_entera		;a058   ; segun el cuadrante
	ld a,(0c11ch)		;a05b   ; el angulo que sale
	ld (0c11eh),a		;a05e   ; el angulo a lo ancho
	ld hl,(0c120h)		;a061   ; la diferencia a lo ancho
	ld (0c122h),hl		;a064   ; la diferencia en X
	ld (0c110h),hl		;a067   ; un lado, para la hipotenusa
	ld hl,(0c124h)		;a06a   ; la diferencia a lo alto
	ld (0c126h),hl		;a06d   ; la diferencia en Y
	ld (0c112h),hl		;a070   ; el otro lado
	ld hl,(0c128h)		;a073   ; Z del que mira
	ld (0c12ch),hl		;a076   ; Y del que mira
	ld hl,(0c12ah)		;a079   ; Z del mirado
	ld (0c12eh),hl		;a07c   ; Y del mirado
	ld hl,00000h		;a07f
	ld (0c114h),hl		;a082   ; y el tercero
	call distancia		;a085   ; Raiz de los tres cuadrados
	ld (0c132h),hl		;a088   ; X del mirado
	ld de,00000h		;a08b
	ld (0c130h),de		;a08e   ; X del que mira; en el titulo, el grosor de la letra
	call diferencias_y_cuadrante		;a092   ; en positivo
	call angulo_del_primer_cuarto		;a095   ; con la tabla de tangentes
	call angulo_de_la_vuelta_entera		;a098   ; segun el cuadrante
	ld a,(0c11ch)		;a09b   ; el angulo que sale
	add a,040h		;a09e   ; un cuarto de vuelta
	cp 080h		;a0a0   ; ¿negativo?
	jr c,apunta_la_altura		;a0a2
	sub 080h		;a0a4
apunta_la_altura:
	sub 040h		;a0a6
	ld (0c134h),a		;a0a8   ; el angulo a lo alto
	ld hl,(0c124h)		;a0ab   ; la diferencia a lo alto
	ld (0c187h),hl		;a0ae   ; la diferencia en Z
	ret			;a0b1
diferencias_y_cuadrante:
	ld hl,(0c132h)		;a0b2   ; X del mirado
	ld de,(0c130h)		;a0b5   ; X del que mira; en el titulo, el grosor de la letra
	or a			;a0b9   ; sin acarreo, para restar
	sbc hl,de		;a0ba   ; donde esta menos donde estas
	ld a,h			;a0bc
	cp 080h		;a0bd   ; ¿128?
	jr nc,al_reves		;a0bf
	ld c,000h		;a0c1
	jr y_la_otra		;a0c3
al_reves:
	ld c,001h		;a0c5
	call cambia_de_signo		;a0c7   ; HL
y_la_otra:
	ld (0c120h),hl		;a0ca   ; la diferencia a lo ancho
	ld hl,(0c12eh)		;a0cd   ; Y del mirado
	ld de,(0c12ch)		;a0d0   ; Y del que mira
	or a			;a0d4   ; sin acarreo, para restar
	sbc hl,de		;a0d5
	ld a,h			;a0d7
	cp 080h		;a0d8   ; ¿128?
	jp c,apunta_el_cuadrante		;a0da
	ld a,c			;a0dd
	add a,002h		;a0de
	ld c,a			;a0e0
	call cambia_de_signo		;a0e1   ; HL
apunta_el_cuadrante:
	ld (0c124h),hl		;a0e4   ; la diferencia a lo alto
	ld a,c			;a0e7
	cp 002h		;a0e8   ; los cuadrantes, en orden de giro
	jr c,tal_cual		;a0ea
	ld a,005h		;a0ec
	sub c			;a0ee
	jr apuntalo		;a0ef
tal_cual:
	ld a,c			;a0f1
apuntalo:
	ld (0c136h),a		;a0f2   ; en que cuadrante cae
	ret			;a0f5
angulo_del_primer_cuarto:
	ld de,(0c120h)		;a0f6   ; la diferencia a lo ancho
	ld a,000h		;a0fa   ; ¿es cero?
	cp d			;a0fc   ; los dos iguales: 45 grados... o casi
	jr nz,divide_y_busca		;a0fd
	cp e			;a0ff
	jr nz,divide_y_busca		;a100
un_cuarto_justo:
	ld a,040h		;a102
	ld (0c11ch),a		;a104   ; el angulo que sale
	ret			;a107
divide_y_busca:
	ld ix,(0c124h)		;a108   ; la diferencia a lo alto
	ld iy,00000h		;a10c
	call divide_32_entre_16		;a110
	push iy		;a113
	pop hl			;a115
	cp h			;a116   ; mas de lo que llega la tabla
	jr nz,un_cuarto_justo		;a117
	ld c,b			;a119
	ld b,l			;a11a
	ld de,00001h		;a11b
	ld hl,0a299h		;a11e   ; la tabla de tangentes
otro_grado:
	ld a,(hl)			;a121
	inc hl			;a122
	cp b			;a123   ; el cociente, contra la tabla
	jr c,el_siguiente		;a124
	jr nz,ese_es		;a126
	ld a,(hl)			;a128
	cp c			;a129
	jr c,el_siguiente		;a12a
ese_es:
	ld a,e			;a12c
	ld (0c11ch),a		;a12d   ; el angulo que sale
	ret			;a130
el_siguiente:
	inc de			;a131
	inc hl			;a132
	jp otro_grado		;a133
angulo_de_la_vuelta_entera:
	ld a,(0c136h)		;a136   ; en que cuadrante cae
	or a			;a139   ; ¿el primero?
	ret z			;a13a
	cp 001h		;a13b
	jr nz,tercer_cuarto		;a13d
	ld a,(0c11ch)		;a13f   ; el angulo que sale
	neg		;a142   ; cambia de signo
	add a,080h		;a144   ; media vuelta menos eso
	ld (0c11ch),a		;a146   ; el angulo que sale
	ret			;a149
tercer_cuarto:
	cp 002h		;a14a
	jr nz,cuarto_cuarto		;a14c
	ld a,(0c11ch)		;a14e   ; el angulo que sale
	add a,080h		;a151   ; media vuelta mas
	ld (0c11ch),a		;a153   ; el angulo que sale
	ret			;a156
cuarto_cuarto:
	ld a,(0c11ch)		;a157   ; el angulo que sale
	neg		;a15a   ; por el otro lado
	ld (0c11ch),a		;a15c   ; el angulo que sale
	ret			;a15f
extiende_el_signo:		; A, en DE
	ld e,a			;a160
	cp 080h		;a161   ; ¿negativo?
	jr nc,negativo		;a163
	ld d,000h		;a165
	ret			;a167
negativo:
	ld d,0ffh		;a168
	ret			;a16a
divide_24_entre_16:
	ld hl,00000h		;a16b
	ld b,010h		;a16e
otro_bit:
	rl c		;a170
	rla			;a172
	adc hl,hl		;a173   ; baja el siguiente
	or a			;a175   ; sin acarreo, para restar
	sbc hl,de		;a176   ; cabe?
	jr nc,no_cabe		;a178
	add hl,de			;a17a
no_cabe:
	ccf			;a17b
	djnz otro_bit		;a17c
	rl c		;a17e
	rla			;a180
	ret			;a181
raiz_cuadrada:		; Probando: la media entre el numero y lo que sale de dividir
	ld a,000h		;a182   ; la raiz de cero
	cp h			;a184
	jr nz,empieza_por_la_mitad		;a185
	cp l			;a187
	jr nz,empieza_por_la_mitad		;a188
	ld de,00000h		;a18a
	ret			;a18d
empieza_por_la_mitad:
	push hl			;a18e
	ex de,hl			;a18f
	srl d		;a190   ; para empezar, la mitad
	rr e		;a192
	ld bc,00000h		;a194
	ld (0c702h),bc		;a197   ; para apuntar
	pop hl			;a19b
otra_prueba:
	push hl			;a19c
	ld a,h			;a19d
	ld c,l			;a19e
	push de			;a19f
	push de			;a1a0
	call divide_24_entre_16		;a1a1   ; el numero entre la prueba
	ld d,a			;a1a4
	ld e,c			;a1a5
	pop hl			;a1a6
	or a			;a1a7   ; sin acarreo, para restar
	sbc hl,de		;a1a8
	srl h		;a1aa   ; HL entre 2
	rr l		;a1ac
	ld b,h			;a1ae
	ld c,l			;a1af
	pop de			;a1b0
	pop hl			;a1b1
	ld a,b			;a1b2
	or a			;a1b3
	jr nz,compara_con_la_de_antes		;a1b4
	ld a,c			;a1b6
	or a			;a1b7
	ret z			;a1b8
compara_con_la_de_antes:
	ld (0c700h),hl		;a1b9   ; para apuntar
	ld hl,(0c702h)		;a1bc   ; para apuntar
	cp l			;a1bf
	jr nz,otra_vuelta		;a1c0
	ld a,b			;a1c2
	cp h			;a1c3
	ret z			;a1c4
otra_vuelta:
	ld (0c702h),bc		;a1c5   ; para apuntar
	ex de,hl			;a1c9
	or a			;a1ca   ; sin acarreo, para restar
	sbc hl,bc		;a1cb
	ex de,hl			;a1cd
	ld hl,(0c700h)		;a1ce   ; la prueba nueva
	jp otra_prueba		;a1d1
multiplica_16_por_16:
	ld h,a			;a1d4
	ld a,c			;a1d5
	ld c,h			;a1d6
	ld b,010h		;a1d7
	ld hl,00000h		;a1d9
otro_bit_2:
	srl c		;a1dc   ; entre 2
	rra			;a1de   ; entre 2
	jr nc,el_doble		;a1df
	add hl,de			;a1e1   ; suma, si toca
el_doble:
	ex de,hl			;a1e2
	add hl,hl			;a1e3   ; por 2
	ex de,hl			;a1e4
	djnz otro_bit_2		;a1e5
	ret			;a1e7
quita_los_signos:
	ld a,001h		;a1e8
	ld (0c4e4h),a		;a1ea   ; el signo del resultado
	ld a,d			;a1ed
	cp 080h		;a1ee   ; ¿128?
	jr c,y_el_segundo		;a1f0
	ex de,hl			;a1f2
	call cambia_de_signo		;a1f3   ; HL
	ex de,hl			;a1f6
	ld a,0ffh		;a1f7   ; FFh: si
	ld (0c4e4h),a		;a1f9   ; el signo del resultado
y_el_segundo:
	ld a,b			;a1fc
	cp 080h		;a1fd   ; ¿negativo?
	jr c,ya_era_positivo		;a1ff
	ld h,b			;a201
	ld l,c			;a202
	call cambia_de_signo		;a203   ; HL
	ld a,(0c4e4h)		;a206   ; el signo del resultado
	neg		;a209   ; cambia de signo
	ld (0c4e4h),a		;a20b   ; el signo del resultado
	ld c,l			;a20e
	ld a,h			;a20f
	jr sin_signos		;a210
ya_era_positivo:
	ld a,b			;a212
sin_signos:
	ret			;a213
pon_el_signo:
	ld a,(0c4e4h)		;a214   ; el signo del resultado
	cp 080h		;a217   ; ¿negativo?
	ret c			;a219
	call cambia_de_signo		;a21a   ; HL
	ret			;a21d
multiplica_con_signo:
	call quita_los_signos		;a21e
	call multiplica_16_por_16		;a221
	jr pon_el_signo		;a224
divide_32_entre_16:
	ld a,020h		;a226
	ld hl,00000h		;a228
	ld bc,00000h		;a22b
otro_bit_3:
	add ix,ix		;a22e   ; 32 bits hacia la izquierda
	adc hl,hl		;a230
	add iy,iy		;a232
	jr nc,baja_otro		;a234
	push de			;a236
	ld de,00001h		;a237
	add ix,de		;a23a   ; la siguiente
	pop de			;a23c
baja_otro:
	sla c		;a23d   ; por 2
	rl b		;a23f
	jr nc,mira_si_cabe		;a241
	push de			;a243
	ld de,00001h		;a244
	add iy,de		;a247
	pop de			;a249
mira_si_cabe:
	or a			;a24a   ; sin acarreo, para restar
	sbc hl,de		;a24b
	jr nc,si_cabe		;a24d
	add hl,de			;a24f
	jr uno_menos		;a250
si_cabe:
	inc c			;a252
uno_menos:
	dec a			;a253
	jr nz,otro_bit_3		;a254
	ret			;a256

; ----------------------------------------------------------------------
; DATOS senos_de_un_cuarto
;   0xa257..0xa296  (63 bytes)
DATA_senos_de_un_cuarto:
	defb 000h,003h,006h,009h,00ch,010h,013h,016h,019h,01ch,01fh,022h,025h,028h,02bh,02eh	; a257  ..........."%(+.
	defb 031h,033h,036h,039h,03ch,03fh,041h,044h,047h,049h,04ch,04eh,051h,053h,055h,058h	; a267  1369<?ADGILNQSUX
	defb 05ah,05ch,05eh,060h,062h,064h,066h,068h,06ah,06bh,06dh,06fh,070h,071h,073h,074h	; a277  Z\^`bdfhjkmopqst
	defb 075h,076h,078h,079h,07ah,07ah,07bh,07ch,07dh,07dh,07eh,07eh,07eh,07fh,07fh	; a287  uvxyzz{|}}~~~..

; ----------------------------------------------------------------------
; DATOS fin_de_los_senos
;   0xa296..0xa299  (3 bytes)
DATA_fin_de_los_senos:
	defb 07fh,000h,002h	; a296

; ----------------------------------------------------------------------
; DATOS tangentes: Para sacar el angulo
;   0xa299..0xa319  (128 bytes)
DATA_tangentes:
	defb 000h,009h,000h,00fh,000h,015h,000h,01bh,000h,022h,000h,028h,000h,02fh,000h,035h	; a299  .........".(./.5
	defb 000h,03ch,000h,042h,000h,049h,000h,050h,000h,057h,000h,05eh,000h,065h,000h,06dh	; a2a9  .<.B.I.P.W.^.e.m
	defb 000h,074h,000h,07ch,000h,083h,000h,08ch,000h,094h,000h,09ch,000h,0a5h,000h,0aeh	; a2b9  .t.|............
	defb 000h,0b7h,000h,0c1h,000h,0cbh,000h,0d6h,000h,0e0h,000h,0ech,000h,0f8h,001h,004h	; a2c9  ................
	defb 001h,011h,001h,01fh,001h,02dh,001h,03dh,001h,04dh,001h,05fh,001h,071h,001h,085h	; a2d9  .....-.=.M._.q..
	defb 001h,09bh,001h,0b2h,001h,0cch,001h,0e8h,002h,006h,002h,028h,002h,04dh,002h,077h	; a2e9  ...........(.M.w
	defb 002h,0a6h,002h,0dch,003h,01ah,003h,062h,003h,0b8h,004h,01eh,004h,09bh,005h,039h	; a2f9  .......b.......9
	defb 006h,004h,007h,016h,008h,09bh,00ah,0f0h,00eh,0fah,017h,0b6h,038h,0b4h,0ffh,0ffh	; a309  ............8...

; ======================================================================
; CODIGO 0xa319..0xa91d  (1540 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA PARTIDA =====
; ----------------------------------------------------------------------
prepara_la_partida:
	ld a,00ah		;a319
	ld (0c707h),a		;a31b   ; la velocidad maxima de cada nave
	ld hl,03e3eh		;a31e   ; el azar empieza siempre igual
	ld (0c4e5h),hl		;a321   ; el azar
	ld (0c4e7h),hl		;a324   ; el azar
	call monta_las_tablas_de_senos		;a327   ; Con un cuarto de vuelta, las otras tres
	call valores_de_salida		;a32a
	call prepara_el_sonido		;a32d
	di			;a330
	ld hl,0fda2h		;a331
	ld de,interrupcion		;a334   ; la interrupcion
	ld a,d			;a337
	dec hl			;a338
	ld (hl),a			;a339
	ld a,e			;a33a
	dec hl			;a33b
	ld (hl),a			;a33c
	ld a,0c3h		;a33d
	dec hl			;a33f
	ld (hl),a			;a340
	ei			;a341
	call prepara_las_tablas_de_la_ventana		;a342   ; Seno y coseno de cada punto, visto desde el centro
	call carga_los_sprites		;a345
	ld a,0f1h		;a348
	ld hl,02140h		;a34a
	ld d,00dh		;a34d
	ld c,015h		;a34f
	call pinta_un_cuadro_de_color		;a351   ; C columnas de ancho, D filas
	call elige_la_dificultad		;a354   ; espera a F1...F5: la dificultad
	ld a,0f1h		;a357
	call color_de_toda_la_ventana		;a359
	call reloj_a_cero		;a35c
	call a_la_base		;a35f   ; y al hangar
vuelta_de_la_partida:
	call 0c045h		;a362   ; otro gancho vacio
	call lee_las_palancas		;a365
	call cambia_tu_velocidad		;a368
	call gira		;a36b
	call sube_o_baja_el_morro		;a36e
	call pinta_la_velocidad		;a371   ; Diez rayas
	ld a,000h		;a374   ; el motor
	call toca_un_ruido		;a376   ; A, de 0 a 13
	call mueve_las_estrellas_lejanas		;a379   ; Solo cuando giras
	call mueve_las_ocho_cercanas		;a37c   ; las que pasan
	call elige_el_blanco		;a37f   ; F1, F2 y F3
	call una_vuelta_del_combate		;a382   ; el combate
	call mira_la_bomba_2		;a385   ; las bombas
	call pilotos_de_los_escudos		;a388   ; los pilotos de los escudos
	call los_demas_pilotos		;a38b   ; y los demas
	call mira_si_salta		;a38e   ; el salto
	call mira_si_vuelve_a_la_base		;a391   ; volver a la base
	call arreglan_las_averias		;a394   ; las averias
	call reparte_la_energia		;a397   ; repartir la energia
	call escribe_el_reloj		;a39a   ; Y cuenta, para la puntuacion
	jp vuelta_de_la_partida		;a39d
valores_de_salida:
	ld a,008h		;a3a0
	ld (0c287h),a		;a3a2   ; de que disparo tuyo toca ocuparse
	ld (0c632h),a		;a3a5   ; cuenta vueltas, para ver si el rayo se calienta
	ld a,005h		;a3a8   ; cinco torpedos y medio de nada
	ld (0c298h),a		;a3aa   ; los torpedos que quedan; FFh, ninguno
	ld hl,0c29bh		;a3ad   ; si va por el aire cada disparo tuyo
	ld a,001h		;a3b0
	ld (0c72ch),a		;a3b2   ; cuando se vuelve a leer el teclado
	ld hl,0c753h		;a3b5   ; para montar un dibujo que no cae en su sitio
	ld (0c7bch),hl		;a3b8   ; donde se montan
	ld (0c4e1h),a		;a3bb   ; lo que aceleras
	call pinta_la_velocidad		;a3be   ; Diez rayas
	ld hl,0c78ch		;a3c1   ; averia de cada escudo: lo que falta para arreglarlo
	ld a,001h		;a3c4
	ld d,00bh		;a3c6
todo_averiado:		; Hasta que pases por el hangar
	ld (hl),a			;a3c8   ; averia de cada escudo: lo que falta para arreglarlo
	inc hl			;a3c9
	dec d			;a3ca
	jr nz,todo_averiado		;a3cb   ; Hasta que pases por el hangar
	ld de,0000ah		;a3cd
quita_otro_sprite:
	push de			;a3d0
	ex de,hl			;a3d1
	call quita_un_sprite		;a3d2   ; el de HL
	pop de			;a3d5
	dec e			;a3d6
	jr nz,quita_otro_sprite		;a3d7
	ex de,hl			;a3d9
	call quita_un_sprite		;a3da   ; el de HL
	ld a,003h		;a3dd   ; tres bombas
	ld (0c659h),a		;a3df   ; las bombas que quedan
	ld ix,0c73fh		;a3e2   ; donde esta cada punto del radar, a lo ancho
	ld (ix+000h),0ffh		;a3e6
	ld (ix+001h),0ffh		;a3ea
	ld (ix+002h),0ffh		;a3ee
	ld a,0ffh		;a3f2
	ld hl,0ce3eh		;a3f4   ; la linea de cada estrella del fondo
	ld ix,0ceceh		;a3f7   ; la columna de cada estrella del fondo
	ld b,03fh		;a3fb
reparte_las_estrellas:
	ld (ix+000h),a		;a3fd
	ld (hl),a			;a400   ; la linea de cada estrella del fondo
	dec b			;a401
	inc ix		;a402
	inc hl			;a404
	jr nz,reparte_las_estrellas		;a405
	ld a,027h		;a407   ; energia
	ld hl,0c639h		;a409   ; la energia de los cuatro escudos
	ld b,007h		;a40c
llena_otra_bateria:
	ld (hl),a			;a40e   ; la energia de los cuatro escudos
	inc hl			;a40f
	inc hl			;a410
	dec b			;a411
	jr nz,llena_otra_bateria		;a412
	jp 0c03dh		;a414
reloj_a_cero:
	ld hl,03030h		;a417   ; "00"
	ld (0d019h),hl		;a41a   ; el reloj: seis cifras
	ld (0d01bh),hl		;a41d   ; el reloj: seis cifras
	ld (0d01dh),hl		;a420   ; el reloj: seis cifras
	ld hl,00000h		;a423
	ld (0d016h),hl		;a426   ; el tiempo de la mision, en vueltas del juego
	ld a,(0c630h)		;a429   ; cuatro veces la dificultad
	ld b,a			;a42c
	ld (0c1aeh),a		;a42d   ; los combates que quedan
	ld a,(0c62fh)		;a430   ; tres veces la dificultad
	add a,b			;a433
	sub 004h		;a434   ; cuantas naves, en total
	ld (0c1adh),a		;a436   ; las naves enemigas que quedan
	ld a,000h		;a439   ; a cero
	ld (0c1afh),a		;a43b   ; los combates ganados
	ret			;a43e

; ----------------------------------------------------------------------
; ===== LA INTERRUPCION =====
; ----------------------------------------------------------------------
interrupcion:		; Reloj, teclado, sonido y sprites
	pop hl			;a43f   ; no vuelve a la BIOS
	call cuenta_un_segundo		;a440
	call 0c035h		;a443   ; gancho vacio: en C035h solo hay un RET
	ld a,(0c4dbh)		;a446   ; FFh, se esta escribiendo en la pantalla: que la interrupcion no toque
	or a			;a449   ; ¿se esta pintando?
	jp nz,fin_de_la_interrupcion		;a44a
	ld a,(0c72ch)		;a44d   ; cuando se vuelve a leer el teclado
	dec a			;a450
	ld (0c72ch),a		;a451   ; cuando se vuelve a leer el teclado
	jp nz,mira_STOP		;a454   ; Pausa, hasta que se toque la fila del espacio
	ld a,00ah		;a457   ; el teclado, cada diez cuadros
	ld (0c72ch),a		;a459   ; cuando se vuelve a leer el teclado
	ld hl,0c72dh		;a45c   ; el teclado, fila 0
	ld b,000h		;a45f
lee_otra_fila:
	ld a,b			;a461
	call 00141h		;a462   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | una fila del teclado
	di			;a465
	xor 0ffh		;a466
	ld (hl),a			;a468
	inc hl			;a469
	inc b			;a46a
	ld a,001h		;a46b
	ld (0c72ch),a		;a46d   ; cuando se vuelve a leer el teclado
	ld a,009h		;a470
	cp b			;a472
	jr nz,lee_otra_fila		;a473
	ld a,(0c72dh)		;a475   ; el teclado, fila 0
	ld c,a			;a478
	or a			;a479
	jr z,el_ocho_y_el_nueve		;a47a
	ld a,000h		;a47c
busca_la_cifra:
	srl c		;a47e   ; entre 2
	jr nc,la_cifra_siguiente		;a480
	ld (0c73ch),a		;a482   ; la escala de los radares, de 0 a 9
la_cifra_siguiente:
	inc a			;a485
	cp 008h		;a486
	jr nz,busca_la_cifra		;a488
el_ocho_y_el_nueve:
	ld a,(0c72eh)		;a48a   ; el teclado, fila 1
	ld b,a			;a48d
	srl b		;a48e   ; entre 2
	jr nc,mira_el_nueve		;a490
	ld a,008h		;a492
	ld (0c73ch),a		;a494   ; la escala de los radares, de 0 a 9
mira_el_nueve:
	srl b		;a497   ; entre 2
	jr nc,mira_F3		;a499
	ld a,009h		;a49b
	ld (0c73ch),a		;a49d   ; la escala de los radares, de 0 a 9
mira_F3:
	ld a,000h		;a4a0
	ld a,(0c733h)		;a4a2   ; el teclado, fila 6
	ld b,a			;a4a5
	sla b		;a4a6
	jr nc,mira_F2		;a4a8
	ld a,003h		;a4aa
	ld (0c73dh),a		;a4ac   ; que tecla de funcion ha pulsado, de 1 a 5
mira_F2:
	sla b		;a4af
	jr nc,mira_F1		;a4b1
	ld a,002h		;a4b3
	ld (0c73dh),a		;a4b5   ; que tecla de funcion ha pulsado, de 1 a 5
mira_F1:
	sla b		;a4b8
	jr nc,mira_F4		;a4ba
	ld a,001h		;a4bc
	ld (0c73dh),a		;a4be   ; que tecla de funcion ha pulsado, de 1 a 5
mira_F4:
	ld a,(0c734h)		;a4c1   ; el teclado, fila 7
	ld b,a			;a4c4
	srl b		;a4c5   ; entre 2
	jr nc,mira_F5		;a4c7
	ld a,004h		;a4c9
	ld (0c73dh),a		;a4cb   ; que tecla de funcion ha pulsado, de 1 a 5
mira_F5:
	srl b		;a4ce   ; entre 2
	jr nc,mira_STOP		;a4d0   ; Pausa, hasta que se toque la fila del espacio
	ld a,005h		;a4d2
	ld (0c73dh),a		;a4d4   ; que tecla de funcion ha pulsado, de 1 a 5
mira_STOP:		; Pausa, hasta que se toque la fila del espacio
	ld a,(0c734h)		;a4d7   ; el teclado, fila 7
	and 010h		;a4da
	jr z,mira_DEL		;a4dc   ; Empieza de nuevo
	ld a,0ffh		;a4de   ; FFh: si
	ld (0c4d4h),a		;a4e0   ; FFh, en pausa
en_pausa:
	ld a,008h		;a4e3   ; la fila 8 del teclado
	call 00141h		;a4e5   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	di			;a4e8
	xor 0ffh		;a4e9
	jr z,en_pausa		;a4eb
	ld a,000h		;a4ed   ; a cero
	ld (0c4d4h),a		;a4ef   ; FFh, en pausa
	jr fin_de_la_interrupcion		;a4f2
mira_DEL:		; Empieza de nuevo
	ld a,(0c735h)		;a4f4   ; el teclado, fila 8
	and 008h		;a4f7
	jp z,sprites_y_sonido		;a4f9
	ld a,00dh		;a4fc   ; silencio
	call toca_un_ruido		;a4fe   ; A, de 0 a 13
	jp otra_partida_p1		;a501
sprites_y_sonido:
	call sonido_de_cada_cuadro		;a504
	di			;a507
	ld a,(0c657h)		;a508   ; par o impar: que sprites van delante
	inc a			;a50b
	and 001h		;a50c   ; un cuadro, en un orden, y el siguiente en el otro: asi caben mas de cuatro por linea
	ld de,01b08h		;a50e
	ld (0c657h),a		;a511   ; par o impar: que sprites van delante
	jr nz,al_reves_2		;a514
	ld bc,00020h		;a516   ; 32 bytes
	ld hl,0cf66h		;a519   ; los sprites
	call a_la_VRAM_sin_avisar		;a51c   ; Para la interrupcion
	jr fin_de_la_interrupcion		;a51f
al_reves_2:
	ld bc,00010h		;a521
	ld hl,0cf76h		;a524   ; los sprites
	call a_la_VRAM_sin_avisar		;a527   ; Para la interrupcion
	ld bc,00010h		;a52a
	ld de,01b18h		;a52d
	ld hl,0cf66h		;a530   ; los sprites
	call a_la_VRAM_sin_avisar		;a533   ; Para la interrupcion
fin_de_la_interrupcion:
	call 0c039h		;a536   ; gancho vacio: en C039h solo hay un RET
	pop ix		;a539
	pop iy		;a53b
	pop af			;a53d
	pop bc			;a53e
	pop de			;a53f
	pop hl			;a540
	ex af,af'			;a541   ; lo guarda en los de repuesto
	exx			;a542
	pop af			;a543
	pop bc			;a544
	pop de			;a545
	pop hl			;a546
	ei			;a547
	ret			;a548

; ----------------------------------------------------------------------
; ===== EL SALTO Y EL HANGAR =====
; ----------------------------------------------------------------------
mira_si_salta:		; F5
	ld a,004h		;a549
	call mira_un_disparo		;a54b   ; 1 rayo, 2 bomba, 3 torpedo, 4 salto
	or a			;a54e
	ret z			;a54f
	ld a,(0c792h)		;a550   ; averia del salto
	or a			;a553   ; ¿averiado?
	ret nz			;a554   ; el salto, averiado
salta:
	call 0c041h		;a555   ; gancho vacio: en C041h solo hay un RET
	ld a,(0c630h)		;a558   ; cuatro veces la dificultad
	ld (0c792h),a		;a55b   ; averia del salto
	call limpia_el_espacio		;a55e   ; enemigos y disparos fuera
	call frena_2		;a561
	call coloca_a_los_enemigos		;a564   ; Uno o dos, al azar
	call donde_cae_en_el_radar		;a567   ; segun la escala
	ld a,0ffh		;a56a   ; FFh: si
	ld (0c4dah),a		;a56c   ; FFh, a punto de saltar
	call escribe_los_combates_que_quedan		;a56f   ; De cuatro en cuatro, y el resto
	ld a,001h		;a572
	ld (0c73eh),a		;a574   ; que blanco se sigue: 1, 2 o el mas cercano
	ret			;a577
limpia_el_espacio:
	call apaga_la_ventana		;a578   ; negra otra vez
	ld a,(0c4dah)		;a57b   ; FFh, a punto de saltar
	or a			;a57e   ; ¿para saltar?
	jr z,sin_disparos		;a57f
	ld (0c773h),a		;a581   ; FFh, borrar
	call pinta_en_los_dos_radares		;a584   ; De arriba, y de lado
	call pinta_el_centro_del_radar		;a587
sin_disparos:
	ld hl,00000h		;a58a
	ld (0c19fh),hl		;a58d   ; los disparos del enemigo: en el aire
	ld (0c1a1h),hl		;a590   ; los disparos del enemigo: en el aire
	ld (0c277h),hl		;a593   ; lo que queda del destello de cada impacto
	ld a,00ah		;a596
otro_disparo_fuera:
	push af			;a598
	call mueve_tus_diez_disparos		;a599   ; torpedos y rayos
	pop af			;a59c
	dec a			;a59d
	jr nz,otro_disparo_fuera		;a59e
	call borra_las_casillas		;a5a0   ; las nueve
	call borra_los_datos		;a5a3   ; los que haya escritos
	call quita_los_sprites		;a5a6
	call efecto_del_salto		;a5a9
	ld a,001h		;a5ac
	ld (0c632h),a		;a5ae   ; cuenta vueltas, para ver si el rayo se calienta
	ld (0c633h),a		;a5b1   ; cuantos rayos seguidos
	ld hl,02bd0h		;a5b4
	ld bc,00008h		;a5b7   ; ocho lineas: un caracter
	ld a,061h		;a5ba
	call rellena_la_VRAM		;a5bc   ; BC bytes, con A
	ret			;a5bf
efecto_del_salto:
	call estrellas_de_dentro_a_fuera		;a5c0
	ld a,000h		;a5c3   ; a cero
	ld (0c4dfh),a		;a5c5   ; lo que giras
	ld (0c4d6h),a		;a5c8   ; lo que subes o bajas el morro
	ld (0c636h),a		;a5cb   ; tu velocidad
	ld a,00fh		;a5ce
acelera:
	ld b,017h		;a5d0
	push af			;a5d2
	call mueve_las_estrellas_B_veces		;a5d3   ; estrellas a toda velocidad
	ld a,(0c636h)		;a5d6   ; tu velocidad
	inc a			;a5d9
	ld (0c636h),a		;a5da   ; tu velocidad
	pop af			;a5dd
	dec a			;a5de
	jr nz,acelera		;a5df
	ld de,00007h		;a5e1
	ld (0c62bh),de		;a5e4   ; cuantas estrellas se mueven
	ld e,0bbh		;a5e8   ; fogonazo
	call color_de_la_ventana		;a5ea   ; E: el fogonazo
	ld a,002h		;a5ed   ; destruido, o el salto
	call toca_un_ruido		;a5ef   ; A, de 0 a 13
	ld d,02ah		;a5f2
espera:
	ld e,000h		;a5f4
espera_mas:
	dec e			;a5f6
	jr nz,espera_mas		;a5f7
	dec d			;a5f9
	jr nz,espera		;a5fa
	call apaga_la_ventana		;a5fc   ; negra otra vez
	ld a,0f1h		;a5ff
	call color_de_toda_la_ventana		;a601
	call reparte_las_estrellas_lejanas		;a604
	call mueve_las_estrellas_lejanas		;a607   ; Solo cuando giras
	call coloca_las_estrellas		;a60a
	ret			;a60d
frena_2:
	ld a,005h		;a60e
otra_marcha_menos:
	ld (0c636h),a		;a610   ; tu velocidad
	push af			;a613
	ld b,03ah		;a614
	call mueve_las_estrellas_B_veces		;a616
	pop af			;a619
	dec a			;a61a
	jr nz,otra_marcha_menos		;a61b
	ld (0c636h),a		;a61d   ; tu velocidad
	inc a			;a620
	ld (0c4e1h),a		;a621   ; lo que aceleras
	call pinta_la_velocidad		;a624   ; Diez rayas
	ret			;a627
estrellas_de_dentro_a_fuera:
	ld de,00008h		;a628
	ld (0c62bh),de		;a62b   ; cuantas estrellas se mueven
	ld ix,0ceceh		;a62f   ; la columna de cada estrella del fondo
	ld hl,0ce3eh		;a633   ; la linea de cada estrella del fondo
	ld e,03fh		;a636
otra_estrella:
	push de			;a638
	call cabe_en_la_ventana_2		;a639   ; con 1, si
	or a			;a63c   ; se ve?
	call nz,pasala_al_espacio		;a63d
	inc ix		;a640
	inc hl			;a642
	pop de			;a643
	dec e			;a644
	jr nz,otra_estrella		;a645
	ld de,(0c62bh)		;a647   ; cuantas estrellas se mueven
	dec de			;a64b
	ld (0c62bh),de		;a64c   ; cuantas estrellas se mueven
	ret			;a650
mueve_las_estrellas_B_veces:
	push bc			;a651
	ld de,(0c62bh)		;a652   ; cuantas estrellas se mueven
	call otra_cercana		;a656
	pop bc			;a659
	dec b			;a65a
	jr nz,mueve_las_estrellas_B_veces		;a65b
	ld a,000h		;a65d   ; el motor
	call toca_un_ruido		;a65f   ; A, de 0 a 13
	call escribe_el_reloj		;a662   ; Y cuenta, para la puntuacion
	ret			;a665
pasala_al_espacio:
	ld a,(hl)			;a666
	add a,00ch		;a667
	push hl			;a669
	ld hl,0c58ch		;a66a   ; la Y de cada estrella en el espacio
	ld de,(0c62bh)		;a66d   ; cuantas estrellas se mueven
	add hl,de			;a671
	add hl,de			;a672
	ld (hl),a			;a673   ; la Y de cada estrella en el espacio
	ld hl,0c4ech		;a674   ; la X de cada estrella en el espacio
	add hl,de			;a677   ; la de esa estrella
	add hl,de			;a678   ; la de esa estrella
	ld a,(ix+000h)		;a679
	add a,00ch		;a67c
	ld (hl),a			;a67e   ; la X de cada estrella en el espacio
	pop hl			;a67f
	inc de			;a680
	ld (0c62bh),de		;a681   ; cuantas estrellas se mueven
	ret			;a685
apaga_la_ventana:
	ld a,000h		;a686   ; a cero
	ld (0c1a8h),a		;a688   ; lo que queda del fogonazo
	ld hl,02140h		;a68b
	ld bc,00008h		;a68e   ; ocho lineas: un caracter
	ld a,0f1h		;a691
	call rellena_la_VRAM		;a693   ; BC bytes, con A
	ld hl,02840h		;a696
	ld bc,00008h		;a699   ; ocho lineas: un caracter
	call rellena_la_VRAM		;a69c   ; BC bytes, con A
	ld a,0ffh		;a69f   ; FFh: si
	ld (0c4dbh),a		;a6a1   ; FFh, se esta escribiendo en la pantalla: que la interrupcion no toque
	ld de,00195h		;a6a4
	ld hl,01828h		;a6a7
	ld c,028h		;a6aa
otra_casilla_2:
	ld a,c			;a6ac   ; el caracter que iba ahi
	call 0004dh		;a6ad   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;a6b0
	inc c			;a6b1
	dec de			;a6b2
	ld a,000h		;a6b3   ; ¿es cero?
	cp e			;a6b5
	jr nz,otra_casilla_2		;a6b6
	cp d			;a6b8
	jr nz,otra_casilla_2		;a6b9
	ld a,000h		;a6bb   ; a cero
	ld (0c4dbh),a		;a6bd   ; FFh, se esta escribiendo en la pantalla: que la interrupcion no toque
	ret			;a6c0
pinta_en_los_dos_radares:		; De arriba, y de lado
	ld a,(0c795h)		;a6c1   ; averia del radar
	or a			;a6c4   ; ¿averiado?
	ret nz			;a6c5
	push de			;a6c6
	ld hl,(00004h)		;a6c7   ; las letras de la BIOS
	ld bc,00410h		;a6ca
	add hl,bc			;a6cd
	ld (0c299h),hl		;a6ce   ; de donde salen los dibujos
	ld hl,0c73fh		;a6d1   ; donde esta cada punto del radar, a lo ancho
	add hl,de			;a6d4   ; la de ese punto
	ld a,(hl)			;a6d5   ; donde esta cada punto del radar, a lo ancho
	cp 0ffh		;a6d6   ; fuera del radar
	jr nz,en_el_primero		;a6d8
	pop de			;a6da
	ret			;a6db
en_el_primero:
	neg		;a6dc   ; cambia de signo
	add a,0b5h		;a6de   ; donde empieza el radar
	ld c,a			;a6e0
	ld hl,0c74bh		;a6e1   ; donde esta cada punto del radar, a lo largo
	add hl,de			;a6e4   ; la de ese punto
	ld a,(hl)			;a6e5   ; donde esta cada punto del radar, a lo largo
	neg		;a6e6   ; cambia de signo
	add a,0b5h		;a6e8
	ld b,a			;a6ea
	push bc			;a6eb
	ld a,e			;a6ec
	push af			;a6ed
	call pinta_un_dibujo_ahi		;a6ee   ; B, columna; C, linea; sin sprites
	pop af			;a6f1
	pop bc			;a6f2
	pop de			;a6f3
	push af			;a6f4
	ld hl,0c745h		;a6f5   ; donde esta cada punto del radar, a lo alto
	add hl,de			;a6f8   ; la de ese punto
	ld a,(hl)			;a6f9   ; donde esta cada punto del radar, a lo alto
	neg		;a6fa   ; cambia de signo
	add a,0b5h		;a6fc
	ld b,a			;a6fe
	ld a,040h		;a6ff   ; el segundo radar, 64 puntos a la derecha
	add a,b			;a701
	ld b,a			;a702
	pop af			;a703
	push de			;a704
	ld e,a			;a705
	call pinta_un_dibujo_ahi		;a706   ; B, columna; C, linea; sin sprites
	pop de			;a709
	ret			;a70a

; ----------------------------------------------------------------------
; ===== LOS PILOTOS =====
; ----------------------------------------------------------------------
pilotos_de_los_escudos:
	ld de,00000h		;a70b
	ld (0c777h),de		;a70e   ; si hay alguien por cada lado
	ld (0c779h),de		;a712   ; si hay alguien por cada lado
	ld de,00002h		;a716
mira_por_donde_vienen:
	ld hl,0c1f5h		;a719   ; si sigue vivo: 0, tu; 1 y 2, los enemigos
	add hl,de			;a71c   ; la de esa nave
	ld a,(hl)			;a71d   ; si sigue vivo: 0, tu; 1 y 2, los enemigos
	or a			;a71e
	jr z,el_otro		;a71f
	ld hl,0c1cdh		;a721   ; por que lado tuyo esta cada uno: 0 delante, 1, 2 detras, 3
	add hl,de			;a724   ; la de ese enemigo
	ld a,(hl)			;a725   ; por que lado tuyo esta cada uno: 0 delante, 1, 2 detras, 3
	ld b,000h		;a726
	ld c,a			;a728
	ld hl,0c777h		;a729   ; si hay alguien por cada lado
	add hl,bc			;a72c   ; la de ese lado
	ld a,0ffh		;a72d   ; FFh: si
	ld (hl),a			;a72f   ; si hay alguien por cada lado
el_otro:
	dec e			;a730
	jr nz,mira_por_donde_vienen		;a731
	ld de,00003h		;a733
otro_piloto:
	ld iy,0c78fh		;a736   ; averia de cada escudo: lo que falta para arreglarlo
	ld ix,0c63eh		;a73a   ; la energia de los cuatro escudos
	ld hl,0c65ah		;a73e   ; si acaban de dar en cada escudo
	add hl,de			;a741   ; la de ese escudo
	ld a,(hl)			;a742   ; si acaban de dar en cada escudo
	or a			;a743
	jr z,segun_como_este		;a744
	ld a,000h		;a746   ; a cero
	ld (hl),a			;a748   ; si acaban de dar en cada escudo
	ld a,0f1h		;a749   ; le acaban de dar: rojo
	jr ponlo_2		;a74b
segun_como_este:
	call color_de_un_aparato		;a74d   ; segun averia y energia
	cp 0f2h		;a750   ; esta bien
	jr nz,ponlo_2		;a752
	ld a,(iy+000h)		;a754
	or a			;a757
	jr nz,ponlo_2		;a758
	ld hl,0c777h		;a75a   ; si hay alguien por cada lado
	add hl,de			;a75d   ; la de ese lado
	ld a,(hl)			;a75e   ; si hay alguien por cada lado
	or a			;a75f
	ld a,0f2h		;a760
	jr z,ponlo_2		;a762
	ld a,0fbh		;a764   ; hay un enemigo por ese lado: amarillo
ponlo_2:
	call solo_si_cambia		;a766   ; para no pintar de mas
	dec ix		;a769
	dec ix		;a76b
	dec iy		;a76d
	dec e			;a76f
	ld a,0ffh		;a770
	cp e			;a772
	jr nz,otro_piloto		;a773
	ret			;a775
color_de_un_aparato:
	ld a,(iy+000h)		;a776
	or a			;a779
	jr z,tiene_energia		;a77a
	ld a,0f8h		;a77c   ; averiado
	ret			;a77e
tiene_energia:
	ld a,(ix+001h)		;a77f
	or a			;a782
	jr nz,esta_bien		;a783
	ld a,0f5h		;a785   ; sin energia
	ret			;a787
esta_bien:
	ld a,0f2h		;a788
	ret			;a78a
solo_si_cambia:
	ld b,a			;a78b
	ld hl,0c77ch		;a78c   ; el color de cada piloto
	add hl,de			;a78f   ; la de ese aparato
	ld a,(hl)			;a790   ; el color de cada piloto
	cp b			;a791
	ret z			;a792
	ld a,b			;a793
	ld (hl),a			;a794   ; el color de cada piloto
	push de			;a795
	call color_de_un_piloto		;a796   ; A, el color
	pop de			;a799
	ret			;a79a
los_demas_pilotos:
	ld de,00004h		;a79b
	ld ix,0c640h		;a79e   ; la energia del rayo
	ld iy,0c790h		;a7a2   ; averia del rayo
otro_aparato:
	call color_de_un_aparato		;a7a6   ; segun averia y energia
	call solo_si_cambia		;a7a9   ; para no pintar de mas
	inc iy		;a7ac
	inc ix		;a7ae
	inc ix		;a7b0
	inc de			;a7b2
	ld a,007h		;a7b3
	cp e			;a7b5
	jr nz,otro_aparato		;a7b6
	ld a,000h		;a7b8   ; a cero
	ld (0c658h),a		;a7ba   ; para pintar los dos lados
	ld a,(0c298h)		;a7bd   ; los torpedos que quedan; FFh, ninguno
	ld ix,0c783h		;a7c0   ; el color de los torpedos y de las bombas
	call cuantos_quedan		;a7c4
	inc ix		;a7c7
	inc iy		;a7c9
	ld a,0ffh		;a7cb   ; FFh: si
	ld (0c658h),a		;a7cd   ; para pintar los dos lados
	ld a,(0c659h)		;a7d0   ; las bombas que quedan
	call cuantos_quedan		;a7d3
	ld hl,(0c642h)		;a7d6   ; la energia del motor
	ld a,(0c636h)		;a7d9   ; tu velocidad
	ld e,a			;a7dc
	ld d,000h		;a7dd
	or a			;a7df   ; sin acarreo, para restar
	sbc hl,de		;a7e0
	dec hl			;a7e2
	ld a,0ffh		;a7e3
	cp h			;a7e5
	call z,sin_combustible		;a7e6   ; Se para
	inc hl			;a7e9
	ld (0c642h),hl		;a7ea   ; la energia del motor
	ld a,005h		;a7ed   ; la bateria del motor
	call pinta_una_bateria		;a7ef   ; lo que le queda
	ld a,(0c795h)		;a7f2   ; averia del radar
	or a			;a7f5   ; ¿averiado?
	jr nz,radar_bien		;a7f6
	ld a,0fch		;a7f8
	jr color_del_radar		;a7fa
radar_bien:
	ld a,0f6h		;a7fc
color_del_radar:
	ld hl,036f0h		;a7fe
	ld bc,00008h		;a801   ; ocho lineas: un caracter
	call rellena_la_VRAM		;a804   ; BC bytes, con A
pinta_el_centro_del_radar:
	ld a,000h		;a807   ; a cero
	ld (0c773h),a		;a809   ; FFh, borrar
	ld hl,(00004h)		;a80c   ; las letras de la BIOS
	ld de,000e0h		;a80f
	add hl,de			;a812
	ld (0c299h),hl		;a813   ; de donde salen los dibujos
	ld de,00000h		;a816
	ld bc,09c9ch		;a819
	push hl			;a81c
	call pinta_un_dibujo_ahi		;a81d   ; B, columna; C, linea; sin sprites
	ld bc,0dc9ch		;a820
	pop hl			;a823
	ld de,00000h		;a824
	call pinta_un_dibujo_ahi		;a827   ; B, columna; C, linea; sin sprites
	ret			;a82a
sin_combustible:		; Se para
	inc a			;a82b
	ld hl,0ffffh		;a82c
	ld (0c636h),a		;a82f   ; tu velocidad
	ld (0c4dfh),a		;a832   ; lo que giras
	ld (0c4d6h),a		;a835   ; lo que subes o bajas el morro
	call pinta_la_velocidad		;a838   ; Diez rayas
	ld hl,0ffffh		;a83b
	ret			;a83e
cuantos_quedan:
	cp 0ffh		;a83f
	ret z			;a841
	ld d,a			;a842   ; cuantos
	ld a,(iy+000h)		;a843
	or a			;a846
	jr nz,averiado		;a847
	ld c,0f2h		;a849   ; verde
	jr solo_si_cambia_2		;a84b
averiado:
	ld c,0f8h		;a84d
solo_si_cambia_2:
	ld a,(ix+000h)		;a84f
	cp c			;a852   ; ya estaba asi
	ret z			;a853
	ld a,c			;a854
	ld (ix+000h),a		;a855
	ld a,(0c658h)		;a858   ; para pintar los dos lados
	or a			;a85b
	jr nz,otra_bomba_pintada		;a85c
otro_torpedo_pintado:
	ld a,c			;a85e
	push bc			;a85f
	call color_de_un_torpedo		;a860   ; D, cual
	pop bc			;a863
	dec d			;a864
	ld a,0ffh		;a865
	cp d			;a867
	jr nz,otro_torpedo_pintado		;a868
	ret			;a86a
otra_bomba_pintada:
	ld a,d			;a86b
	or a			;a86c
	ret z			;a86d
	ld a,c			;a86e
	push bc			;a86f
	call color_de_una_bomba		;a870   ; D, cual
	pop bc			;a873
	dec d			;a874
	jr nz,otra_bomba_pintada		;a875
	ret			;a877
donde_cae_en_el_radar:
	push de			;a878
	ld a,(0c73ch)		;a879   ; la escala de los radares, de 0 a 9
	ld l,a			;a87c
	ld h,000h		;a87d
	add hl,hl			;a87f   ; dos bytes por escala
	ld bc,0a91dh		;a880
	add hl,bc			;a883
	ld a,(hl)			;a884
	ld c,a			;a885
	inc hl			;a886
	ld a,(hl)			;a887
	ld b,a			;a888
	push bc			;a889
	ld hl,0c151h		;a88a   ; la distancia a cada nave
	add hl,de			;a88d   ; la de esa nave
	add hl,de			;a88e   ; la de esa nave
	ld a,(hl)			;a88f   ; la distancia a cada nave
	ld c,a			;a890
	inc hl			;a891
	ld a,(hl)			;a892
	pop de			;a893
	call divide_24_entre_16		;a894   ; la distancia, en la escala del radar
	cp 040h		;a897   ; fuera
	jp nc,fuera_del_radar		;a899
	ld l,c			;a89c
	ld h,a			;a89d
	ld (0c751h),hl		;a89e   ; a cuanto equivale el radar
	ld a,01fh		;a8a1
	ld (0c109h),a		;a8a3   ; velocidad, para el calculo
	pop de			;a8a6
	push de			;a8a7
	ld hl,0c2ach		;a8a8   ; por donde se ve cada cosa, a lo ancho
	add hl,de			;a8ab   ; la de esa nave o ese disparo
	ld a,(hl)			;a8ac   ; por donde se ve cada cosa, a lo ancho
	ld (0c103h),a		;a8ad   ; giro, para mirar el seno
	ld hl,0c2b6h		;a8b0   ; por donde se ve cada cosa, a lo alto
	add hl,de			;a8b3   ; la de esa nave o ese disparo
	ld a,(hl)			;a8b4   ; por donde se ve cada cosa, a lo alto
	ld (0c105h),a		;a8b5   ; cabeceo, para mirar el seno
	call de_rumbo_y_velocidad_a_X_Y_Z		;a8b8
	ld hl,(0c10ah)		;a8bb   ; lo que avanza en X
	pop de			;a8be
	call a_puntos_del_radar		;a8bf
	cp 0ffh		;a8c2
	jr z,fuera_del_radar_2		;a8c4
	ld hl,0c73fh		;a8c6   ; donde esta cada punto del radar, a lo ancho
	add hl,de			;a8c9   ; la de ese punto
	ld (hl),a			;a8ca   ; donde esta cada punto del radar, a lo ancho
	ld hl,(0c10eh)		;a8cb   ; lo que avanza en Y
	call a_puntos_del_radar		;a8ce
	cp 0ffh		;a8d1
	jr z,fuera_del_radar_2		;a8d3
	ld hl,0c74bh		;a8d5   ; donde esta cada punto del radar, a lo largo
	add hl,de			;a8d8   ; la de ese punto
	ld (hl),a			;a8d9   ; donde esta cada punto del radar, a lo largo
	ld hl,(0c10ch)		;a8da   ; lo que avanza en Z
	call a_puntos_del_radar		;a8dd
	cp 0ffh		;a8e0
	jr z,fuera_del_radar_2		;a8e2
	ld hl,0c745h		;a8e4   ; donde esta cada punto del radar, a lo alto
	add hl,de			;a8e7   ; la de ese punto
	ld (hl),a			;a8e8   ; donde esta cada punto del radar, a lo alto
	ret			;a8e9
a_puntos_del_radar:
	push de			;a8ea
	ld de,00080h		;a8eb
	add hl,de			;a8ee
	ld b,h			;a8ef   ; 256 veces la unidad
	ld de,(0c751h)		;a8f0   ; a cuanto equivale el radar
	call multiplica_con_signo_2		;a8f4   ; DE por B, con signo
	ld d,07ch		;a8f7   ; 124
	call divide_con_signo		;a8f9   ; sin perder el signo
	push ix		;a8fc
	pop hl			;a8fe
	ld de,00019h		;a8ff   ; el centro
	add hl,de			;a902
	ld a,000h		;a903   ; ¿es cero?
	cp h			;a905   ; por debajo de cero
	jr nz,fuera		;a906
	ld a,02dh		;a908
	cp l			;a90a   ; 45 puntos de lado
	jr c,fuera		;a90b
	ld a,l			;a90d
	pop de			;a90e
	ret			;a90f
fuera:
	ld a,0ffh		;a910
	pop de			;a912
	ret			;a913
fuera_del_radar:
	pop de			;a914
fuera_del_radar_2:
	ld a,0ffh		;a915
	ld hl,0c73fh		;a917   ; donde esta cada punto del radar, a lo ancho
	add hl,de			;a91a   ; la de ese punto
	ld (hl),a			;a91b   ; donde esta cada punto del radar, a lo ancho
	ret			;a91c

; ----------------------------------------------------------------------
; DATOS escalas_del_radar: De 10h a 500h y vuelta, una por cifra
;   0xa91d..0xa931  (20 bytes)
DATA_escalas_del_radar:
	defb 000h,005h,020h,003h,000h,002h,050h,001h,000h,001h,080h,000h,060h,000h,040h,000h	; a91d  .. ...P.....`.@.
	defb 020h,000h,010h,000h	; a92d

; ======================================================================
; CODIGO 0xa931..0xb243  (2322 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== DIBUJAR EN CUALQUIER PUNTO =====
; ----------------------------------------------------------------------
pinta_un_dibujo_ahi:		; B, columna; C, linea; sin sprites
	ld a,b			;a931
	sub 004h		;a932   ; por el centro
	ld b,a			;a934
	ld a,c			;a935
	sub 004h		;a936
	ld c,a			;a938
	push bc			;a939
	sla e		;a93a   ; DE por 8
	rl d		;a93c
	sla e		;a93e
	rl d		;a940
	sla e		;a942
	rl d		;a944
	ld hl,(0c299h)		;a946   ; de donde salen los dibujos
	add hl,de			;a949
	ld c,008h		;a94a
	ld de,(0c7bch)		;a94c   ; donde se montan
copia_otra_linea:
	ld a,(hl)			;a950
	ex de,hl			;a951
	ld (hl),a			;a952
	inc hl			;a953
	ld a,000h		;a954   ; un byte de mas, para lo que se sale
	ld (hl),a			;a956
	ex de,hl			;a957
	inc hl			;a958
	inc de			;a959
	dec c			;a95a
	jr nz,copia_otra_linea		;a95b
	ld a,b			;a95d
	ld b,000h		;a95e
	srl a		;a960   ; entre 2
	rr b		;a962
	srl a		;a964   ; entre 2
	rr b		;a966
	srl a		;a968   ; entre 2
	rr b		;a96a
	srl b		;a96c   ; entre 32
	srl b		;a96e
	srl b		;a970
	srl b		;a972
	srl b		;a974
	ld a,000h		;a976   ; ¿es cero?
	cp b			;a978
	jr z,a_la_pantalla		;a979
	ld e,008h		;a97b
	ld hl,(0c7bch)		;a97d   ; donde se montan
corre_otra_linea:
	push bc			;a980
	ld d,b			;a981
	ld a,(hl)			;a982   ; esta vacia?
	or a			;a983
	jr nz,con_algo		;a984
	inc hl			;a986   ; pues a la otra
	jr la_linea_siguiente		;a987
con_algo:
	ld c,a			;a989
	inc hl			;a98a
	ld a,(hl)			;a98b
	ld b,a			;a98c
	dec hl			;a98d
corre_otro_punto:
	srl c		;a98e   ; los dieciseis, un punto a la derecha
	rr b		;a990
	dec d			;a992
	jr nz,corre_otro_punto		;a993
	ld a,c			;a995
	ld (hl),a			;a996
	inc hl			;a997
	ld a,b			;a998
	ld (hl),b			;a999
la_linea_siguiente:
	inc hl			;a99a
	pop bc			;a99b
	dec e			;a99c
	jr nz,corre_otra_linea		;a99d
a_la_pantalla:
	pop bc			;a99f
	ld e,c			;a9a0
	ld c,b			;a9a1
	ld d,000h		;a9a2
	ld b,000h		;a9a4
	ld hl,(0c7bch)		;a9a6   ; donde se montan
	ld a,008h		;a9a9
otra_linea_2:
	push af			;a9ab
	push de			;a9ac
	push hl			;a9ad
	push bc			;a9ae
	call mezcla_con_lo_que_hay		;a9af   ; la mitad de la izquierda
	pop bc			;a9b2
	pop hl			;a9b3
	pop de			;a9b4
	inc hl			;a9b5   ; la linea siguiente del dibujo
	push de			;a9b6
	push hl			;a9b7
	push bc			;a9b8
	ld a,008h		;a9b9   ; y ocho puntos mas alla
	add a,c			;a9bb
	ld c,a			;a9bc
	call mezcla_con_lo_que_hay		;a9bd   ; y la de la derecha
	pop bc			;a9c0
	pop hl			;a9c1
	inc hl			;a9c2
	pop de			;a9c3
	inc de			;a9c4
	pop af			;a9c5
	dec a			;a9c6
	jr nz,otra_linea_2		;a9c7
	ret			;a9c9
mezcla_con_lo_que_hay:
	push hl			;a9ca
	call 00111h		;a9cb   ; BIOS MAPXY - Places cursor at current cursor address
	call 00114h		;a9ce   ; BIOS FETCHC - Gets current cursor addresses mask pattern
	call lee_la_VRAM		;a9d1   ; lo que hay en la pantalla
	ex de,hl			;a9d4
	pop hl			;a9d5
	push af			;a9d6
	ld a,(0c773h)		;a9d7   ; FFh, borrar
	or a			;a9da   ; ¿borrar?
	jr z,ponlo_3		;a9db
	ld a,(hl)			;a9dd
	xor 0ffh		;a9de
	pop bc			;a9e0
	and b			;a9e1   ; borra solo lo suyo
	jr escribelo		;a9e2
ponlo_3:
	pop af			;a9e4
	or (hl)			;a9e5
escribelo:
	ex de,hl			;a9e6
	call escribe_en_la_VRAM		;a9e7   ; lo que queda
	ret			;a9ea
desempaqueta_los_sprites:
	ld hl,09023h		;a9eb   ; mapa de los sprites
	ld ix,0c7beh		;a9ee   ; los dibujos de los sprites
	ld iy,090e4h		;a9f2   ; dibujos de los sprites
otro_trozo_2:
	ld a,(hl)			;a9f6   ; cuantos ceros
	inc hl			;a9f7
	cp 0ffh		;a9f8
	jr z,ya_estan_2		;a9fa
ceros:
	ld (ix+000h),000h		;a9fc   ; un cero
	inc ix		;aa00
	dec a			;aa02
	jr nz,ceros		;aa03
	ld a,(hl)			;aa05   ; y cuantos bytes
	inc hl			;aa06
	cp 0ffh		;aa07
	jr z,ya_estan_2		;aa09
bytes:
	ld d,(iy+000h)		;aa0b   ; el dibujo, tal cual
	ld (ix+000h),d		;aa0e
	inc ix		;aa11
	inc iy		;aa13
	dec a			;aa15   ; quedan?
	jr nz,bytes		;aa16
	jr otro_trozo_2		;aa18
ya_estan_2:
	ret			;aa1a
pon_una_nave:		; Y si se sale de la ventana, recorta el dibujo
	push hl			;aa1b
	push bc			;aa1c
	ld (0c702h),bc		;aa1d   ; para apuntar
	ld hl,0c7beh		;aa21   ; los dibujos de los sprites
	ld (0c700h),de		;aa24   ; para apuntar
	ld d,000h		;aa28   ; A, en DE
	ld e,a			;aa2a
	cp 02bh		;aa2b
	jr nc,hay_que_recortar		;aa2d
	ld a,b			;aa2f   ; por los lados
	cp 040h		;aa30
	jr c,hay_que_recortar		;aa32
	cp 0d1h		;aa34
	jr nc,hay_que_recortar		;aa36
	ld a,c			;aa38   ; y por arriba y por abajo
	cp 008h		;aa39
	jr c,hay_que_recortar		;aa3b
	cp 059h		;aa3d
	jr nc,hay_que_recortar		;aa3f
	ld hl,(0c700h)		;aa41   ; para apuntar
	ld a,00ch		;aa44
	add a,e			;aa46
	ld (0c700h),a		;aa47   ; para apuntar
	jr apunta_el_sprite_2		;aa4a
hay_que_recortar:
	call por_treinta_y_dos		;aa4c   ; 32 bytes por dibujo
	add hl,de			;aa4f
	call recorta		;aa50
	or a			;aa53
	jr nz,manda_el_dibujo_recortado		;aa54
	pop bc			;aa56
	pop hl			;aa57
	ret			;aa58
manda_el_dibujo_recortado:
	ld de,(0c700h)		;aa59   ; para apuntar
	call por_treinta_y_dos		;aa5d   ; 32 bytes por dibujo
	ld hl,03800h		;aa60
	add hl,de			;aa63
	ex de,hl			;aa64
	ld hl,0c70ch		;aa65   ; el dibujo que se recorta
	ld bc,00020h		;aa68   ; 32 bytes
	call copia_a_la_VRAM		;aa6b   ; a la pantalla
	ld hl,(0c700h)		;aa6e   ; para apuntar
apunta_el_sprite_2:
	add hl,hl			;aa71   ; cuatro bytes por sprite
	add hl,hl			;aa72
	ld de,0cf5eh		;aa73   ; los sprites
	add hl,de			;aa76
	pop bc			;aa77
	ld a,c			;aa78
	ld (hl),a			;aa79   ; su linea
	inc hl			;aa7a
	ld a,b			;aa7b
	ld (hl),a			;aa7c   ; su columna
	inc hl			;aa7d
	ld a,(0c700h)		;aa7e   ; para apuntar
	add a,a			;aa81   ; por 4
	add a,a			;aa82
	ld (hl),a			;aa83   ; su dibujo
	pop bc			;aa84
	ld a,c			;aa85
	inc hl			;aa86
	ld (hl),a			;aa87   ; y su color
	ret			;aa88

; ----------------------------------------------------------------------
; ===== LOS MANDOS =====
; ----------------------------------------------------------------------
lee_una_palanca:		; A, 1: cursores o palanca 1. A, 2: palanca 2, o E, R, C y V
	cp 001h		;aa89
	jr nz,la_segunda		;aa8b
	ld a,001h		;aa8d
	call 000d5h		;aa8f   ; BIOS GTSTCK - Returns the joystick status
	or a			;aa92
	ret nz			;aa93
	ld a,000h		;aa94
	call 000d5h		;aa96   ; BIOS GTSTCK - Returns the joystick status
	ret			;aa99
la_segunda:
	ld a,002h		;aa9a
	call 000d5h		;aa9c   ; BIOS GTSTCK - Returns the joystick status
	or a			;aa9f
	ret nz			;aaa0
	ld a,(0c730h)		;aaa1   ; el teclado, fila 3
	and 004h		;aaa4   ; la E
	jr z,mira_la_C		;aaa6
acelera_2:
	ld a,001h		;aaa8
	ret			;aaaa
mira_la_C:
	ld a,(0c730h)		;aaab   ; el teclado, fila 3
	and 001h		;aaae
	jr z,mira_R_y_V		;aab0
frena_3:
	ld a,005h		;aab2
	ret			;aab4
mira_R_y_V:
	ld a,(0c731h)		;aab5   ; el teclado, fila 4
	and 080h		;aab8   ; la R
	jr nz,acelera_2		;aaba
	ld a,(0c732h)		;aabc   ; el teclado, fila 5
	and 008h		;aabf   ; la V
	jr nz,frena_3		;aac1
	ret			;aac3
mira_un_disparo:		; 1 rayo, 2 bomba, 3 torpedo, 4 salto
	cp 001h		;aac4
	jr nz,mira_la_bomba		;aac6
	call 000d8h		;aac8   ; BIOS GTTRIG - Returns current trigger status
	ret nz			;aacb
	ld a,000h		;aacc   ; el espacio
	call 000d8h		;aace   ; BIOS GTTRIG - Returns current trigger status
	ret nz			;aad1
	ld a,(0c733h)		;aad2   ; el teclado, fila 6
	and 001h		;aad5   ; MAYUS
	ret			;aad7
mira_la_bomba:
	cp 002h		;aad8
	jr nz,mira_el_torpedo		;aada
	call 000d8h		;aadc   ; BIOS GTTRIG - Returns current trigger status
	ret nz			;aadf
	ld a,(0c734h)		;aae0   ; el teclado, fila 7
	and 020h		;aae3   ; BS
	ret			;aae5
mira_el_torpedo:
	cp 003h		;aae6
	jr nz,mira_el_salto		;aae8
	call 000d8h		;aaea   ; BIOS GTTRIG - Returns current trigger status
	ret nz			;aaed
	ld a,000h		;aaee   ; el espacio
	call 000d8h		;aaf0   ; BIOS GTTRIG - Returns current trigger status
	ret nz			;aaf3
	ld a,(0c730h)		;aaf4   ; el teclado, fila 3
	and 00ah		;aaf7   ; D o F
	ret			;aaf9
mira_el_salto:
	call 000d8h		;aafa   ; BIOS GTTRIG - Returns current trigger status
	ret nz			;aafd
	ld a,(0c734h)		;aafe   ; el teclado, fila 7
	and 002h		;ab01   ; F5
	ret			;ab03
elige_el_blanco:		; F1, F2 y F3
	ld a,(0c73dh)		;ab04   ; que tecla de funcion ha pulsado, de 1 a 5
	or a			;ab07   ; ¿ha pulsado?
	ret z			;ab08
	cp 004h		;ab09
	ret nc			;ab0b
	ld (0c73eh),a		;ab0c   ; que blanco se sigue: 1, 2 o el mas cercano
	ret			;ab0f
carga_los_sprites:
	ld a,(0f3e0h)		;ab10
	and 0fch		;ab13
	or 002h		;ab15   ; de 16 por 16
	ld (0f3e0h),a		;ab17
	ld b,a			;ab1a
	ld c,001h		;ab1b
	call 00047h		;ab1d   ; BIOS WRTVDP - Writes data in the VDP-register
	call desempaqueta_los_sprites		;ab20
	ld hl,0c7beh		;ab23   ; los dibujos de los sprites
	ld de,03980h		;ab26
	ld bc,00560h		;ab29
	call copia_a_la_VRAM		;ab2c   ; a la pantalla
	ld bc,00120h		;ab2f
	ld hl,0ccbeh		;ab32   ; los ultimos dibujos de los sprites
	ld de,03ee0h		;ab35
	call copia_a_la_VRAM		;ab38   ; a la pantalla
	ret			;ab3b
recorta:
	push de			;ab3c
	ld bc,00020h		;ab3d   ; 32 bytes
	ld de,0c70ch		;ab40   ; el dibujo que se recorta
	ldir		;ab43   ; 32 bytes
	ld bc,(0c702h)		;ab45   ; para apuntar
	call recorta_por_abajo		;ab49
	or a			;ab4c
	jr z,no_se_ve_nada		;ab4d
	call recorta_por_la_derecha		;ab4f
	or a			;ab52
	jr z,no_se_ve_nada		;ab53
	call recorta_por_la_izquierda		;ab55
	or a			;ab58
	jr z,no_se_ve_nada		;ab59
	call recorta_por_arriba		;ab5b
	or a			;ab5e
	jr z,no_se_ve_nada		;ab5f
	ld a,0ffh		;ab61
	pop de			;ab63
	ret			;ab64
no_se_ve_nada:
	pop de			;ab65
	push de			;ab66
	ex de,hl			;ab67
	call quita_un_sprite		;ab68   ; el de HL
	pop de			;ab6b
	ld a,000h		;ab6c   ; no
	ret			;ab6e
recorta_por_abajo:
	push bc			;ab6f
	ld a,070h		;ab70
	cp c			;ab72
	jr c,no_se_ve_nada_2		;ab73
	sub c			;ab75   ; cuantas lineas caben
	cp 010h		;ab76   ; todas
	jr nc,se_ve_algo		;ab78
	ld c,a			;ab7a
	ld b,a			;ab7b
	ld a,000h		;ab7c
	ld hl,0c71bh		;ab7e   ; el dibujo que se recorta
borra_otra_linea:
	ld (hl),a			;ab81   ; vacias
	dec hl			;ab82
	dec c			;ab83
	jr nz,borra_otra_linea		;ab84
	ld hl,0c72bh		;ab86   ; el dibujo que se recorta
y_la_otra_mitad:
	ld (hl),a			;ab89   ; el dibujo que se recorta
	dec hl			;ab8a
	dec b			;ab8b
	jr nz,y_la_otra_mitad		;ab8c
	jr se_ve_algo		;ab8e
recorta_por_la_derecha:
	push bc			;ab90
	ld a,0e8h		;ab91
	cp b			;ab93
	jp c,no_se_ve_nada_2		;ab94
	sub b			;ab97   ; cuantas columnas caben
	cp 010h		;ab98
	jr nc,se_ve_algo		;ab9a
	neg		;ab9c   ; cambia de signo
	add a,010h		;ab9e
	ld de,0ffffh		;aba0
otra_columna_fuera:
	sla e		;aba3   ; DE por 2
	rl d		;aba5
	dec a			;aba7
	jr nz,otra_columna_fuera		;aba8
aplica_la_mascara:
	ld b,010h		;abaa
	ld hl,0c70ch		;abac   ; el dibujo que se recorta
otra_linea_3:
	ld a,(hl)			;abaf   ; el dibujo que se recorta
	and d			;abb0
	ld (hl),a			;abb1   ; el dibujo que se recorta
	inc hl			;abb2
	dec b			;abb3
	jr nz,otra_linea_3		;abb4
	ld b,010h		;abb6
y_la_otra_mitad_2:
	ld a,(hl)			;abb8   ; la otra mitad del dibujo
	and e			;abb9
	ld (hl),a			;abba
	inc hl			;abbb
	dec b			;abbc
	jr nz,y_la_otra_mitad_2		;abbd
se_ve_algo:
	pop bc			;abbf
	ld a,0ffh		;abc0   ; si
	ret			;abc2
no_se_ve_nada_2:
	pop bc			;abc3
	ld a,000h		;abc4   ; no
	ret			;abc6
recorta_por_la_izquierda:
	push bc			;abc7
	ld a,040h		;abc8
	cp b			;abca   ; no se sale
	jp c,se_ve_algo		;abcb
	sub b			;abce   ; cuantas columnas sobran
	cp 010h		;abcf
	jr nc,no_se_ve_nada_2		;abd1
	ld de,0ffffh		;abd3
otra_columna_fuera_2:
	srl d		;abd6   ; una fuera
	rr e		;abd8
	dec a			;abda
	jr nz,otra_columna_fuera_2		;abdb
	jr aplica_la_mascara		;abdd
recorta_por_arriba:
	push bc			;abdf
	ld a,008h		;abe0
	cp c			;abe2
	jr c,se_ve_algo		;abe3
	jr z,se_ve_algo		;abe5
	sub c			;abe7
	ld c,a			;abe8
	ld b,a			;abe9
	ld hl,0c70ch		;abea   ; el dibujo que se recorta
	ld a,000h		;abed   ; a cero
borra_otra_linea_2:
	ld (hl),a			;abef   ; el dibujo que se recorta
	inc hl			;abf0
	dec c			;abf1
	jr nz,borra_otra_linea_2		;abf2
	ld hl,0c71ch		;abf4   ; el dibujo que se recorta
y_la_otra_mitad_3:
	ld (hl),a			;abf7   ; el dibujo que se recorta
	inc hl			;abf8
	dec b			;abf9
	jr nz,y_la_otra_mitad_3		;abfa
	jr se_ve_algo		;abfc
reparte_la_energia:		; F4: a todos por igual, y tarda
	ld a,(0c73dh)		;abfe   ; que tecla de funcion ha pulsado, de 1 a 5
	cp 004h		;ac01
	ret nz			;ac03
	ld c,006h		;ac04   ; rayo, motor y cuatro escudos
	ld a,000h		;ac06
	ld hl,0c639h		;ac08   ; la energia de los cuatro escudos
suma_otra:
	add a,(hl)			;ac0b   ; la energia de los cuatro escudos
	inc hl			;ac0c
	inc hl			;ac0d
	dec c			;ac0e
	jr nz,suma_otra		;ac0f
	srl a		;ac11   ; entre 2
	ld b,a			;ac13
	ld a,(hl)			;ac14
	srl a		;ac15   ; entre 2
	add a,b			;ac17
	ld h,000h		;ac18
	ld l,a			;ac1a
	add hl,hl			;ac1b   ; por 2
	ld d,007h		;ac1c
	call divide_16_entre_8		;ac1e   ; HL entre D, en IX
	push ix		;ac21
	pop bc			;ac23
	ld a,c			;ac24
	ld c,007h		;ac25
	ld hl,0c639h		;ac27   ; la energia de los cuatro escudos
reparte_otra:
	ld (hl),a			;ac2a   ; la energia de los cuatro escudos
	inc hl			;ac2b
	inc hl			;ac2c
	dec c			;ac2d
	jr nz,reparte_otra		;ac2e
	ld a,005h		;ac30   ; el rayo y el salto, parados un rato
	ld hl,0c790h		;ac32   ; averia del rayo
	add a,(hl)			;ac35   ; averia del rayo
	ld (hl),a			;ac36   ; averia del rayo
	ld a,005h		;ac37
	ld hl,0c792h		;ac39   ; averia del salto
	add a,(hl)			;ac3c   ; averia del salto
	ld (hl),a			;ac3d   ; averia del salto
	ld a,006h		;ac3e
pinta_otra_bateria:
	push af			;ac40
	call pinta_una_bateria		;ac41   ; lo que le queda
	pop af			;ac44
	dec a			;ac45
	cp 0ffh		;ac46
	jr nz,pinta_otra_bateria		;ac48
	ld a,000h		;ac4a   ; a cero
	ld (0c73dh),a		;ac4c   ; que tecla de funcion ha pulsado, de 1 a 5
	ret			;ac4f
mira_la_bomba_2:
	ld a,002h		;ac50
	call mira_un_disparo		;ac52   ; 1 rayo, 2 bomba, 3 torpedo, 4 salto
	or a			;ac55
	ret z			;ac56
	ld a,(0c659h)		;ac57   ; las bombas que quedan
	or a			;ac5a   ; ¿queda alguna?
	ret z			;ac5b
	ld hl,(0d012h)		;ac5c   ; las bombas gastadas
	inc hl			;ac5f
	ld (0d012h),hl		;ac60   ; las bombas gastadas
	ld a,(0c794h)		;ac63   ; averia de las bombas
	or a			;ac66   ; ¿averiada?
	ret nz			;ac67
	ld a,004h		;ac68   ; hasta la siguiente, un rato
	ld (0c794h),a		;ac6a   ; averia de las bombas
	call toca_un_ruido		;ac6d   ; A, de 0 a 13
	ld (0c1a8h),a		;ac70   ; lo que queda del fogonazo
	ld e,055h		;ac73
	call color_de_la_ventana		;ac75   ; E: el fogonazo
	ld a,(0c659h)		;ac78   ; las bombas que quedan
	dec a			;ac7b
	ld (0c659h),a		;ac7c   ; las bombas que quedan
	inc a			;ac7f
	ld d,a			;ac80
	ld a,054h		;ac81
	call color_de_una_bomba		;ac83   ; D, cual
	ld a,(0c1f6h)		;ac86   ; si sigue vivo: 0, tu; 1 y 2, los enemigos
	or a			;ac89   ; ¿sigue vivo?
	jr z,al_segundo_enemigo		;ac8a
	ld hl,(0c153h)		;ac8c   ; la distancia a cada nave
	ld de,00001h		;ac8f
	call dano_de_la_bomba		;ac92   ; Cuanto mas cerca, mas
	or a			;ac95
	jr z,al_segundo_enemigo		;ac96
	call le_has_dado		;ac98   ; B, cuanto le quita
al_segundo_enemigo:
	ld a,(0c1f7h)		;ac9b   ; si sigue vivo: 0, tu; 1 y 2, los enemigos
	or a			;ac9e   ; ¿sigue vivo?
	ret z			;ac9f
	ld de,00002h		;aca0
	ld hl,(0c155h)		;aca3   ; la distancia a cada nave
	call dano_de_la_bomba		;aca6   ; Cuanto mas cerca, mas
	or a			;aca9
	ret z			;acaa
	jp le_has_dado		;acab
dano_de_la_bomba:		; Cuanto mas cerca, mas
	srl h		;acae   ; HL entre 2
	rr l		;acb0
	ld a,h			;acb2
	or a			;acb3
	jr nz,demasiado_lejos		;acb4
	ld a,0ffh		;acb6
	sub l			;acb8
	srl a		;acb9   ; entre 4
	srl a		;acbb
	inc a			;acbd
	ld b,a			;acbe
	ret			;acbf
demasiado_lejos:
	ld a,000h		;acc0   ; no
	ret			;acc2
elige_la_dificultad:
	call azar		;acc3   ; Dos numeros, en B y C
	ld a,(0c73dh)		;acc6   ; que tecla de funcion ha pulsado, de 1 a 5
	or a			;acc9   ; ¿ha pulsado?
	jr z,elige_la_dificultad		;acca
	ld (0c62dh),a		;accc   ; la dificultad, de 1 a 5
	add a,a			;accf   ; por dos
	ld (0c62eh),a		;acd0   ; dos veces la dificultad
	add a,a			;acd3   ; por cuatro
	ld (0c630h),a		;acd4   ; cuatro veces la dificultad
	add a,a			;acd7   ; por ocho
	ld (0c631h),a		;acd8   ; ocho veces la dificultad
	ld a,(0c62eh)		;acdb   ; dos veces la dificultad
	ld hl,0c62dh		;acde   ; la dificultad, de 1 a 5
	add a,(hl)			;ace1   ; por tres
	ld (0c62fh),a		;ace2   ; tres veces la dificultad
	ret			;ace5

; ----------------------------------------------------------------------
; ===== MAS CUENTAS =====
; ----------------------------------------------------------------------
divide_16_entre_8:
	ld a,l			;ace6   ; lo bajo, aparte
	ld l,h			;ace7
	ld h,000h		;ace8
	ld e,000h		;acea
	ld b,010h		;acec   ; dieciseis bits
	ld ix,00000h		;acee
otro_bit_4:
	add hl,hl			;acf2   ; por 2
	rla			;acf3
	jr nc,mira_si_cabe_2		;acf4
	inc l			;acf6
mira_si_cabe_2:
	add ix,ix		;acf7
	inc ix		;acf9
	or a			;acfb   ; sin acarreo, para restar
	sbc hl,de		;acfc
	jr nc,uno_menos_2		;acfe
	add hl,de			;ad00
	dec ix		;ad01
uno_menos_2:
	djnz otro_bit_4		;ad03
	ret			;ad05
divide_con_signo:
	ld a,001h		;ad06
	ld (0c4e4h),a		;ad08   ; el signo del resultado
	ld a,h			;ad0b
	cp 080h		;ad0c   ; ¿128?
	jr c,y_el_divisor		;ad0e
	call cambia_de_signo		;ad10   ; HL
	ld a,0ffh		;ad13   ; FFh: si
	ld (0c4e4h),a		;ad15   ; el signo del resultado
y_el_divisor:
	ld a,d			;ad18
	cp 080h		;ad19   ; ¿128?
	jr c,ya_positivos		;ad1b
	neg		;ad1d   ; cambia de signo
	ld d,a			;ad1f
	ld a,(0c4e4h)		;ad20   ; el signo del resultado
	neg		;ad23   ; cambia de signo
	ld (0c4e4h),a		;ad25   ; el signo del resultado
ya_positivos:
	call divide_16_entre_8		;ad28   ; HL entre D, en IX
	ld a,(0c4e4h)		;ad2b   ; el signo del resultado
	cp 080h		;ad2e   ; ¿negativo?
	jr c,listo		;ad30
	push hl			;ad32
	push ix		;ad33
	pop hl			;ad35
	call cambia_de_signo		;ad36   ; HL
	push hl			;ad39
	pop ix		;ad3a
	pop hl			;ad3c
	ld a,h			;ad3d
	neg		;ad3e   ; cambia de signo
	ld h,a			;ad40
listo:
	ret			;ad41
multiplica_por_8_bits:
	ld hl,00000h		;ad42
otro_bit_5:
	srl b		;ad45   ; entre 2
	jr nc,el_doble_2		;ad47
	add hl,de			;ad49
el_doble_2:
	ret z			;ad4a
	ex de,hl			;ad4b
	add hl,hl			;ad4c   ; por 2
	ex de,hl			;ad4d
	jr otro_bit_5		;ad4e
multiplica_con_signo_2:
	ld a,001h		;ad50
	ld (0c4e4h),a		;ad52   ; el signo del resultado
	ld a,d			;ad55
	cp 080h		;ad56   ; ¿128?
	jr c,y_el_otro_factor		;ad58
	ld h,d			;ad5a
	ld l,e			;ad5b
	call cambia_de_signo		;ad5c   ; HL
	ld d,h			;ad5f
	ld e,l			;ad60
	ld a,0ffh		;ad61   ; FFh: si
	ld (0c4e4h),a		;ad63   ; el signo del resultado
y_el_otro_factor:
	ld a,b			;ad66
	cp 080h		;ad67   ; ¿negativo?
	jr c,ya_positivos_2		;ad69
	neg		;ad6b   ; cambia de signo
	ld b,a			;ad6d
	ld a,(0c4e4h)		;ad6e   ; el signo del resultado
	neg		;ad71   ; cambia de signo
	ld (0c4e4h),a		;ad73   ; el signo del resultado
ya_positivos_2:
	call multiplica_por_8_bits		;ad76   ; DE por B, en HL
	ld a,(0c4e4h)		;ad79   ; el signo del resultado
	cp 080h		;ad7c   ; ¿negativo?
	jr c,listo_2		;ad7e
	call cambia_de_signo		;ad80   ; HL
listo_2:
	ret			;ad83
cambia_de_signo:		; HL
	ld a,h			;ad84
	xor 0ffh		;ad85   ; todo del reves
	ld h,a			;ad87
	ld a,l			;ad88
	xor 0ffh		;ad89
	add a,001h		;ad8b   ; y uno mas
	ld l,a			;ad8d
	ld a,h			;ad8e
	adc a,000h		;ad8f
	ld h,a			;ad91
	ret			;ad92
azar:		; Dos numeros, en B y C
	push af			;ad93
	push de			;ad94
	push hl			;ad95
	ld de,(0c4e5h)		;ad96   ; el azar
	ld hl,(0c4e7h)		;ad9a   ; el azar
	ld b,007h		;ad9d   ; por 128
por_dos_otra_vez:
	call por_dos		;ad9f   ; DE y HL, 32 bits
	djnz por_dos_otra_vez		;ada2
	ld b,003h		;ada4   ; menos tres veces el
restalo:
	call resta_el_de_antes		;ada6
	djnz restalo		;ada9
	ld (0c4e5h),de		;adab   ; el azar
	ld (0c4e7h),hl		;adaf   ; el azar
	ld b,e			;adb2
	ld c,h			;adb3
	pop hl			;adb4
	pop de			;adb5
	pop af			;adb6
	ret			;adb7
por_dos:		; DE y HL, 32 bits
	add hl,hl			;adb8   ; por 2
	ex de,hl			;adb9
	adc hl,hl		;adba
	ex de,hl			;adbc
	ret			;adbd
resta_el_de_antes:
	push bc			;adbe
	ld bc,(0c4e7h)		;adbf   ; el azar
	or a			;adc3   ; sin acarreo, para restar
	sbc hl,bc		;adc4
	ex de,hl			;adc6
	ld bc,(0c4e5h)		;adc7   ; el azar
	sbc hl,bc		;adcb
	ex de,hl			;adcd
	pop bc			;adce
	ret			;adcf
por_treinta_y_dos:
	sla e		;add0   ; DE por 32
	rl d		;add2   ; DE por 32
	sla e		;add4
	rl d		;add6
	sla e		;add8
	rl d		;adda
	sla e		;addc
	rl d		;adde
	sla e		;ade0
	rl d		;ade2
	ret			;ade4
extiende_el_signo_2:		; A, en D
	cp 080h		;ade5   ; ¿negativo?
	jr nc,negativo_2		;ade7
	ld e,000h		;ade9
	jr listo_3		;adeb
negativo_2:
	ld e,0ffh		;aded
listo_3:
	ld d,a			;adef
	ret			;adf0
no_lo_llama_nadie_3:
	sra h		;adf1   ; HL entre 16
	rr l		;adf3
	sra h		;adf5
	rr l		;adf7
	sra h		;adf9
	rr l		;adfb
	sra h		;adfd
	rr l		;adff
	ret			;ae01

; ----------------------------------------------------------------------
; ===== LAS ESTRELLAS =====
; ----------------------------------------------------------------------
coloca_las_estrellas:
	ld de,00007h		;ae02
	ld hl,0c660h		;ae05   ; donde esta pintada cada estrella
	ld a,040h		;ae08
fuera_de_la_vista:
	ld (hl),a			;ae0a   ; donde esta pintada cada estrella
	inc hl			;ae0b
	ld (hl),a			;ae0c
	inc hl			;ae0d
	dec e			;ae0e
	jr nz,fuera_de_la_vista		;ae0f
	ld de,00007h		;ae11
	ld ix,0c4f8h		;ae14   ; la X de cada estrella en el espacio
	ld iy,0c598h		;ae18   ; la Y de cada estrella en el espacio
otra_estrella_2:
	ld (0c700h),ix		;ae1c   ; para apuntar
	ld (0c702h),iy		;ae20   ; para apuntar
	push ix		;ae24
	push iy		;ae26
	call ponla_en_otro_sitio		;ae28
	pop iy		;ae2b
	pop ix		;ae2d
	dec iy		;ae2f
	dec iy		;ae31
	dec ix		;ae33
	dec ix		;ae35
	dec e			;ae37
	jr nz,otra_estrella_2		;ae38
	ret			;ae3a
prepara_las_tablas_de_la_ventana:		; Seno y coseno de cada punto, visto desde el centro
	ld de,00060h		;ae3b   ; el centro
	ld (0c130h),de		;ae3e   ; X del que mira; en el titulo, el grosor de la letra
	ld de,00040h		;ae42
	ld (0c12ch),de		;ae45   ; Y del que mira
	ld ix,0d346h		;ae49   ; el coseno de cada punto de la pantalla
	ld iy,0df46h		;ae4d   ; el seno de cada punto de la pantalla
	ld bc,00000h		;ae51
otra_fila_2:
	ld (0c12eh),bc		;ae54   ; Y del mirado
	ld de,00000h		;ae58
otra_columna:
	ld (0c132h),de		;ae5b   ; X del mirado
	push de			;ae5f
	push bc			;ae60
	push ix		;ae61
	push iy		;ae63
	call diferencias_y_cuadrante		;ae65   ; en positivo
	call angulo_del_primer_cuarto		;ae68   ; con la tabla de tangentes
	call angulo_de_la_vuelta_entera		;ae6b   ; segun el cuadrante
	pop iy		;ae6e
	pop ix		;ae70
	ld a,(0c11ch)		;ae72   ; el angulo que sale
	ld e,a			;ae75
	ld d,000h		;ae76
	ld hl,0c3d4h		;ae78   ; la tabla de cosenos
	add hl,de			;ae7b   ; la de ese angulo
	ld a,(hl)			;ae7c   ; la tabla de cosenos
	ld (ix+000h),a		;ae7d
	inc ix		;ae80
	ld hl,0c2d4h		;ae82   ; la tabla de senos
	add hl,de			;ae85   ; la de ese angulo
	ld a,(hl)			;ae86   ; la tabla de senos
	ld (iy+000h),a		;ae87
	inc iy		;ae8a
	pop bc			;ae8c
	pop de			;ae8d
	ld a,e			;ae8e
	add a,004h		;ae8f
	ld e,a			;ae91
	ld a,0c0h		;ae92
	cp e			;ae94
	jr nz,otra_columna		;ae95
	inc bc			;ae97
	inc bc			;ae98
	ld a,080h		;ae99
	cp c			;ae9b
	jr nz,otra_fila_2		;ae9c
	ld bc,00030h		;ae9e   ; y la tabla de por 48
	ld de,00040h		;aea1
	ld hl,00000h		;aea4
	ld ix,0cf8eh		;aea7   ; la tabla de por cuarenta y ocho
otra_de_cuarenta_y_ocho:
	ld a,l			;aeab
	ld (ix+000h),a		;aeac   ; la parte baja
	ld a,h			;aeaf
	ld (ix+001h),a		;aeb0   ; y la alta
	add hl,bc			;aeb3
	inc ix		;aeb4
	inc ix		;aeb6
	dec e			;aeb8
	jr nz,otra_de_cuarenta_y_ocho		;aeb9
	ret			;aebb
donde_esta_la_estrella:
	push de			;aebc
	ld hl,0c58bh		;aebd   ; la linea de cada estrella
	add hl,de			;aec0   ; la de esa estrella
	add hl,de			;aec1   ; la de esa estrella
	ld a,(hl)			;aec2   ; la linea de cada estrella
	ld c,a			;aec3
	inc hl			;aec4
	ld a,(hl)			;aec5
	ld b,a			;aec6
	ld (0c652h),bc		;aec7   ; Y de la estrella
	ld (0c702h),hl		;aecb   ; para apuntar
	and 0feh		;aece   ; la linea, de dos en dos
	ld c,a			;aed0
	ld b,000h		;aed1
	ld hl,0cf8eh		;aed3   ; la tabla de por cuarenta y ocho
	add hl,bc			;aed6   ; la de esa linea
	ld a,(hl)			;aed7   ; la tabla de por cuarenta y ocho
	ld e,a			;aed8
	inc hl			;aed9
	ld a,(hl)			;aeda
	ld d,a			;aedb
	ex de,hl			;aedc
	pop de			;aedd
	push hl			;aede
	ld hl,0c4ebh		;aedf   ; la distancia de cada estrella
	add hl,de			;aee2   ; la de esa estrella
	add hl,de			;aee3   ; la de esa estrella
	ld a,(hl)			;aee4   ; la distancia de cada estrella
	ld c,a			;aee5
	inc hl			;aee6
	ld a,(hl)			;aee7
	ld b,a			;aee8
	ld (0c650h),bc		;aee9   ; X de la estrella
	ld (0c700h),hl		;aeed   ; para apuntar
	srl a		;aef0   ; la columna, entre cuatro
	srl a		;aef2
	ld l,a			;aef4
	ld h,000h		;aef5
	pop de			;aef7
	add hl,de			;aef8
	ld (0c654h),hl		;aef9   ; su sitio en las tablas
	ret			;aefc
mueve_una_estrella:		; Se aleja del centro, tanto como corras, y gira contigo
	push de			;aefd
	call donde_esta_la_estrella		;aefe   ; y su sitio en las tablas
	ld bc,0d346h		;af01   ; el coseno de cada punto de la pantalla
	add hl,bc			;af04
	ld a,(hl)			;af05
	ld b,a			;af06
	ld a,(0c636h)		;af07   ; tu velocidad
	ld e,a			;af0a
	ld d,000h		;af0b
	call multiplica_con_signo_2		;af0d   ; tanto como corras
	ld a,(0c4dfh)		;af10   ; lo que giras
	neg		;af13   ; cambia de signo
	call extiende_el_signo_2		;af15   ; A, en D
	add hl,de			;af18
	ld de,(0c650h)		;af19   ; X de la estrella
	add hl,de			;af1d   ; y lo que gires
	ex de,hl			;af1e
	ld hl,(0c700h)		;af1f   ; para apuntar
	ld (0c650h),de		;af22   ; X de la estrella
	ld a,d			;af26
	cp 0bfh		;af27   ; ¿191?
	jr nc,se_ha_salido		;af29
	ld (hl),a			;af2b
	dec hl			;af2c
	ld a,e			;af2d
	ld (hl),a			;af2e
	ld bc,(0c654h)		;af2f   ; su sitio en las tablas
	ld hl,0df46h		;af33   ; el seno de cada punto de la pantalla
	add hl,bc			;af36   ; la de ese punto
	ld a,(hl)			;af37   ; el seno de cada punto de la pantalla
	ld b,a			;af38
	ld a,(0c636h)		;af39   ; tu velocidad
	ld e,a			;af3c
	ld d,000h		;af3d
	call multiplica_con_signo_2		;af3f   ; DE por B, con signo
	ld a,(0c4d6h)		;af42   ; lo que subes o bajas el morro
	call extiende_el_signo_2		;af45   ; A, en D
	add hl,de			;af48
	ld de,(0c652h)		;af49   ; Y de la estrella
	add hl,de			;af4d
	ex de,hl			;af4e
	ld hl,(0c702h)		;af4f   ; para apuntar
	ld (0c652h),de		;af52   ; Y de la estrella
	ld a,d			;af56
	cp 080h		;af57   ; ¿128?
	jr nc,se_ha_salido		;af59
	ld (hl),a			;af5b
	dec hl			;af5c
	ld a,e			;af5d
	ld (hl),a			;af5e
	pop de			;af5f
	jp borrala_y_pintala		;af60
se_ha_salido:
	pop de			;af63
ponla_en_otro_sitio:
	call azar		;af64   ; Dos numeros, en B y C
	ld a,b			;af67   ; una linea al azar
	srl a		;af68   ; entre 2
	ld hl,(0c702h)		;af6a   ; para apuntar
	ld (hl),a			;af6d
	ld (0c653h),a		;af6e   ; Y de la estrella
	dec hl			;af71
	ld a,(hl)			;af72
	ld (0c652h),a		;af73   ; Y de la estrella
	ld a,c			;af76   ; y una columna al azar
	srl a		;af77   ; entre 2
	ld c,a			;af79
	srl a		;af7a   ; entre 2
	add a,c			;af7c
	ld hl,(0c700h)		;af7d   ; para apuntar
	ld (hl),a			;af80
	ld (0c651h),a		;af81   ; X de la estrella
	dec hl			;af84
	ld a,(hl)			;af85
	ld (0c650h),a		;af86   ; X de la estrella
borrala_y_pintala:
	ld hl,0c660h		;af89   ; donde esta pintada cada estrella
	add hl,de			;af8c   ; la de esa estrella
	add hl,de			;af8d   ; la de esa estrella
	ld a,(hl)			;af8e   ; donde esta pintada cada estrella
	push de			;af8f
	push hl			;af90
	ld c,a			;af91
	ld b,000h		;af92
	inc hl			;af94
	ld a,(hl)			;af95
	ld d,000h		;af96   ; A, en DE
	ld e,a			;af98
	call cabe_en_la_ventana		;af99   ; con FFh, si
	or a			;af9c
	jr z,en_su_sitio_nuevo		;af9d
	call borra_un_punto		;af9f   ; donde estaba
en_su_sitio_nuevo:
	pop hl			;afa2
	ld a,(0c651h)		;afa3   ; X de la estrella
	add a,034h		;afa6
	ld (hl),a			;afa8
	ld c,a			;afa9
	ld b,000h		;afaa
	inc hl			;afac
	ld a,(0c653h)		;afad   ; Y de la estrella
	sub 004h		;afb0
	ld (hl),a			;afb2
	ld e,a			;afb3
	ld d,000h		;afb4
	call cabe_en_la_ventana		;afb6   ; con FFh, si
	or a			;afb9
	jr z,ya_esta_2		;afba
	call pinta_un_punto		;afbc   ; donde va
ya_esta_2:
	pop de			;afbf
	ret			;afc0
cabe_en_la_ventana:
	ld a,e			;afc1
	cp 008h		;afc2   ; ¿8?
	jr c,no_cabe_2		;afc4
	cp 070h		;afc6
	jr nc,no_cabe_2		;afc8
	ld a,c			;afca
	cp 040h		;afcb
	jr c,no_cabe_2		;afcd
	cp 0e8h		;afcf
	jr nc,no_cabe_2		;afd1
	ld a,0ffh		;afd3   ; si
	ret			;afd5
no_cabe_2:
	ld a,000h		;afd6   ; no
	ret			;afd8
mueve_las_ocho_cercanas:
	ld de,00007h		;afd9
otra_cercana:
	call mueve_una_estrella		;afdc   ; Se aleja del centro, tanto como corras, y gira contigo
	dec e			;afdf
	jr nz,otra_cercana		;afe0
	call mueve_una_estrella		;afe2   ; Se aleja del centro, tanto como corras, y gira contigo
	ret			;afe5
borra_un_punto:
	call 00111h		;afe6   ; BIOS MAPXY - Places cursor at current cursor address
	call 00114h		;afe9   ; BIOS FETCHC - Gets current cursor addresses mask pattern
	ld d,a			;afec
	call lee_la_VRAM		;afed   ; Avisando a la interrupcion de que no toque
	ld e,a			;aff0
	ld a,d			;aff1
	xor 0ffh		;aff2
	and e			;aff4   ; apaga ese punto
	call escribe_en_la_VRAM		;aff5   ; lo que queda
	ret			;aff8
pinta_un_punto:
	call 00111h		;aff9   ; BIOS MAPXY - Places cursor at current cursor address
	call 00114h		;affc   ; BIOS FETCHC - Gets current cursor addresses mask pattern
	ld d,a			;afff
	call lee_la_VRAM		;b000   ; Avisando a la interrupcion de que no toque
	or d			;b003   ; enciende ese punto
	call escribe_en_la_VRAM		;b004   ; lo que queda
	ret			;b007
de_palanca_a_ejes:		; B, a lo alto; C, a lo ancho
	call lee_una_palanca		;b008   ; A, 1: cursores o palanca 1. A, 2: palanca 2, o E, R, C y V
	ld bc,00000h		;b00b
	cp 008h		;b00e
	jr z,arriba		;b010
	cp 003h		;b012
	jr z,mira_la_derecha		;b014
	jp nc,abajo		;b016
	or a			;b019
	jr z,listo_4		;b01a
arriba:
	inc b			;b01c
	jr a_los_lados		;b01d
abajo:
	cp 007h		;b01f
	jp nc,a_los_lados		;b021
	dec b			;b024
a_los_lados:
	cp 006h		;b025
	jp c,mira_la_derecha		;b027
	dec c			;b02a
	jr listo_4		;b02b
mira_la_derecha:
	cp 001h		;b02d
	jp z,listo_4		;b02f
	cp 005h		;b032
	jp nc,listo_4		;b034
	inc c			;b037
listo_4:
	ret			;b038
lee_las_palancas:
	ld a,002h		;b039
	call de_palanca_a_ejes		;b03b   ; B, a lo alto; C, a lo ancho
	ld a,b			;b03e
	ld (0c4e1h),a		;b03f   ; lo que aceleras
	ld a,001h		;b042
	call de_palanca_a_ejes		;b044   ; B, a lo alto; C, a lo ancho
	ld a,b			;b047
	neg		;b048   ; cambia de signo
	ld (0c4e0h),a		;b04a   ; la palanca, a lo alto
	ld a,c			;b04d
	ld (0c646h),a		;b04e   ; la palanca, a lo ancho
	ret			;b051
cambia_tu_velocidad:
	ld a,(0c4e1h)		;b052   ; lo que aceleras
	ld b,a			;b055
	ld a,(0c636h)		;b056   ; tu velocidad
	add a,b			;b059
	cp 080h		;b05a   ; ¿negativo?
	jp c,sin_pasarse		;b05c
	ld a,000h		;b05f
	jr apuntala		;b061
sin_pasarse:
	ld hl,(0c707h)		;b063   ; la velocidad maxima de cada nave
	cp l			;b066
	jp m,apuntala		;b067
	ld a,l			;b06a
apuntala:
	ld (0c636h),a		;b06b   ; tu velocidad
	ld (0c14bh),a		;b06e   ; la velocidad de cada nave
	ret			;b071
sube_o_baja_el_morro:
	ld ix,0c4e0h		;b072   ; la palanca, a lo alto
	ld iy,0c4d6h		;b076   ; lo que subes o bajas el morro
	jp un_mando_con_inercia		;b07a   ; Con las dificultades 1 y 2, se para mas pronto
gira:
	ld ix,0c646h		;b07d   ; la palanca, a lo ancho
	ld iy,0c4dfh		;b081   ; lo que giras
	jp un_mando_con_inercia		;b085   ; Con las dificultades 1 y 2, se para mas pronto
un_mando_con_inercia:		; Con las dificultades 1 y 2, se para mas pronto
	ld a,(0c62dh)		;b088   ; la dificultad, de 1 a 5
	cp 002h		;b08b
	jr nc,sigue		;b08d
	ld a,(ix+000h)		;b08f
	or a			;b092
	jr nz,hacia_donde_va		;b093
	ld (iy+000h),000h		;b095
	jr sigue		;b099
hacia_donde_va:
	cp 080h		;b09b   ; ¿negativo?
	ld a,(iy+000h)		;b09d
	jr nc,iba_al_reves		;b0a0
	cp 080h		;b0a2   ; ¿negativo?
	jr c,sigue		;b0a4
	jr en_seco		;b0a6
iba_al_reves:
	cp 080h		;b0a8   ; ¿negativo?
	jr nc,sigue		;b0aa
en_seco:
	ld a,000h		;b0ac   ; a cero
	ld (iy+000h),a		;b0ae
sigue:
	ld a,(ix+000h)		;b0b1
	or a			;b0b4   ; suelta la palanca?
	jr nz,se_mueve		;b0b5
	ld a,(iy+000h)		;b0b7
	or a			;b0ba
	ret z			;b0bb
	cp 080h		;b0bc   ; ¿negativo?
	jr nc,vuelve_al_centro		;b0be
	dec a			;b0c0   ; un poco menos
	jr apuntalo_2		;b0c1
vuelve_al_centro:
	inc a			;b0c3
apuntalo_2:
	ld (iy+000h),a		;b0c4
	ret			;b0c7
se_mueve:
	ld a,(ix+000h)		;b0c8
	ld b,a			;b0cb
	ld a,(iy+000h)		;b0cc
	add a,b			;b0cf
	ld b,a			;b0d0
	ld a,(0c707h)		;b0d1   ; la velocidad maxima de cada nave
	inc a			;b0d4
	ld d,a			;b0d5
	neg		;b0d6   ; cambia de signo
	ld e,a			;b0d8
	ld a,b			;b0d9
	cp 080h		;b0da   ; ¿negativo?
	jr c,tope_por_arriba		;b0dc
	dec e			;b0de
	cp e			;b0df
	jp nc,apuntalo_3		;b0e0
	inc e			;b0e3
	ld a,e			;b0e4
	jr apuntalo_3		;b0e5
tope_por_arriba:
	inc d			;b0e7
	cp d			;b0e8
	jp c,apuntalo_3		;b0e9
	dec d			;b0ec
	ld a,d			;b0ed
apuntalo_3:
	ld (iy+000h),a		;b0ee
	ret			;b0f1
a_la_VRAM_sin_avisar:		; Para la interrupcion
	jp 0005ch		;b0f2   ; BIOS LDIRVM - Block transfers to VRAM from memory
lee_la_VRAM:		; Avisando a la interrupcion de que no toque
	push af			;b0f5
	ld a,0ffh		;b0f6   ; FFh: si
	ld (0c4dbh),a		;b0f8   ; FFh, se esta escribiendo en la pantalla: que la interrupcion no toque
	pop af			;b0fb
	call 0004ah		;b0fc   ; BIOS RDVRM - Reads the content of VRAM
	push af			;b0ff
	ld a,000h		;b100   ; a cero
	ld (0c4dbh),a		;b102   ; FFh, se esta escribiendo en la pantalla: que la interrupcion no toque
	pop af			;b105
	ret			;b106
escribe_en_la_VRAM:
	push af			;b107
	push af			;b108
	ld a,0ffh		;b109   ; FFh: si
	ld (0c4dbh),a		;b10b   ; FFh, se esta escribiendo en la pantalla: que la interrupcion no toque
	pop af			;b10e
	call 0004dh		;b10f   ; BIOS WRTVRM - Writes data in VRAM
	ld a,000h		;b112   ; a cero
	ld (0c4dbh),a		;b114   ; FFh, se esta escribiendo en la pantalla: que la interrupcion no toque
	pop af			;b117
	ret			;b118
rellena_la_VRAM:
	push af			;b119
	push af			;b11a
	ld a,0ffh		;b11b   ; FFh: si
	ld (0c4dbh),a		;b11d   ; FFh, se esta escribiendo en la pantalla: que la interrupcion no toque
	pop af			;b120
	call 00056h		;b121   ; BIOS FILVRM - Fills VRAM with value
	ld a,000h		;b124   ; a cero
	ld (0c4dbh),a		;b126   ; FFh, se esta escribiendo en la pantalla: que la interrupcion no toque
	pop af			;b129
	ret			;b12a
copia_a_la_VRAM:
	push af			;b12b
	push af			;b12c
	ld a,0ffh		;b12d   ; FFh: si
	ld (0c4dbh),a		;b12f   ; FFh, se esta escribiendo en la pantalla: que la interrupcion no toque
	pop af			;b132
	call 0005ch		;b133   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld a,000h		;b136   ; a cero
	ld (0c4dbh),a		;b138   ; FFh, se esta escribiendo en la pantalla: que la interrupcion no toque
	pop af			;b13b
	ret			;b13c
reparte_las_estrellas_lejanas:
	ld hl,0ce3eh		;b13d   ; la linea de cada estrella del fondo
	ld ix,0ceceh		;b140   ; la columna de cada estrella del fondo
	ld de,0003fh		;b144   ; 63 estrellas
otra_lejana:
	call azar		;b147   ; Dos numeros, en B y C
	ld a,b			;b14a
	ld (ix+000h),a		;b14b   ; columna
	ld a,c			;b14e
	ld (hl),a			;b14f   ; linea
	inc ix		;b150
	inc hl			;b152
	dec e			;b153
	jr nz,otra_lejana		;b154
	ret			;b156
mueve_las_estrellas_lejanas:		; Solo cuando giras
	ld de,0003fh		;b157
	ld ix,0ceceh		;b15a   ; la columna de cada estrella del fondo
	ld hl,0ce3eh		;b15e   ; la linea de cada estrella del fondo
otra_lejana_2:
	push de			;b161
	call cabe_en_la_ventana_2		;b162   ; con 1, si
	or a			;b165
	jr z,en_su_sitio_nuevo_2		;b166
	push ix		;b168
	push hl			;b16a
	call borra_un_punto		;b16b   ; donde estaba
	pop hl			;b16e
	pop ix		;b16f
en_su_sitio_nuevo_2:
	ld a,(0c4dfh)		;b171   ; lo que giras
	neg		;b174   ; cambia de signo
	add a,(ix+000h)		;b176
	ld (ix+000h),a		;b179
	ld a,(0c4d6h)		;b17c   ; lo que subes o bajas el morro
	add a,(hl)			;b17f
	ld (hl),a			;b180
	call cabe_en_la_ventana_2		;b181   ; con 1, si
	or a			;b184
	jr z,la_lejana_siguiente		;b185
	push ix		;b187
	push hl			;b189
	call pinta_un_punto		;b18a   ; donde va
	pop hl			;b18d
	pop ix		;b18e
la_lejana_siguiente:
	pop de			;b190
	inc ix		;b191   ; la siguiente
	inc hl			;b193
	dec e			;b194
	jr nz,otra_lejana_2		;b195
	ret			;b197
cabe_en_la_ventana_2:
	ld a,(ix+000h)		;b198
	cp 0a8h		;b19b
	jr nc,no_cabe_3		;b19d
	ld c,a			;b19f   ; la columna
	ld a,(hl)			;b1a0   ; la linea
	cp 068h		;b1a1
	jr nc,no_cabe_3		;b1a3
	ld b,000h		;b1a5
	ld d,000h		;b1a7
	ld e,008h		;b1a9
	add a,e			;b1ab   ; ocho puntos mas abajo
	ld e,a			;b1ac
	ld a,040h		;b1ad
	add a,c			;b1af   ; y 64 a la derecha
	ld c,a			;b1b0
	ld a,001h		;b1b1
	ret			;b1b3
no_cabe_3:
	ld a,000h		;b1b4   ; no
	ret			;b1b6

; ----------------------------------------------------------------------
; ===== LA CABINA =====
; ----------------------------------------------------------------------
pinta_una_bateria:
	push af			;b1b7
	add a,010h		;b1b8
	ld l,000h		;b1ba
	ld h,a			;b1bc
	ld de,00052h		;b1bd
	add hl,de			;b1c0
	ld b,h			;b1c1
	ld c,l			;b1c2
	pop af			;b1c3
	add a,a			;b1c4   ; por 2
	inc a			;b1c5
	ld e,a			;b1c6
	ld d,000h		;b1c7
	ld hl,0c638h		;b1c9   ; la energia de los cuatro escudos
	add hl,de			;b1cc   ; la de esa bateria
	ld a,(hl)			;b1cd   ; la energia
	ld l,000h		;b1ce
	ld h,a			;b1d0
	srl h		;b1d1   ; entre ocho: un trozo por casilla
	rr l		;b1d3
	srl h		;b1d5
	rr l		;b1d7
	srl h		;b1d9
	rr l		;b1db
	srl l		;b1dd   ; entre 32
	srl l		;b1df
	srl l		;b1e1
	srl l		;b1e3
	srl l		;b1e5
	ld d,0ffh		;b1e7
	ld a,l			;b1e9
	or a			;b1ea
	jr z,las_casillas_llenas		;b1eb
busca_el_trozo:
	srl d		;b1ed   ; entre 2
	dec a			;b1ef
	jr nz,busca_el_trozo		;b1f0
	ld a,d			;b1f2
	xor 0ffh		;b1f3
	ld l,a			;b1f5
las_casillas_llenas:
	ld (0c634h),bc		;b1f6   ; cuantos puntos de ancho de mas
	ld b,h			;b1fa
	ld c,l			;b1fb
	ld hl,(0c634h)		;b1fc   ; cuantos puntos de ancho de mas
	ld a,b			;b1ff
	or a			;b200
	jr z,la_casilla_a_medias		;b201
	push bc			;b203
	ld bc,00004h		;b204
otra_llena:
	push af			;b207
	ld a,0ffh		;b208
	call rellena_la_VRAM		;b20a   ; BC bytes, con A
	pop af			;b20d
	ld bc,00008h		;b20e
	add hl,bc			;b211
	ld bc,00004h		;b212
	dec a			;b215
	jr nz,otra_llena		;b216
	pop bc			;b218
la_casilla_a_medias:
	ld a,c			;b219
	or a			;b21a
	jr z,las_vacias		;b21b
	push bc			;b21d
	ld bc,00004h		;b21e
	call rellena_la_VRAM		;b221   ; BC bytes, con A
	ld bc,00008h		;b224
	add hl,bc			;b227
	pop bc			;b228
	inc b			;b229
las_vacias:
	ld a,005h		;b22a
	sub b			;b22c
	ret z			;b22d
	ld bc,00004h		;b22e
otra_vacia:
	push af			;b231
	ld a,000h		;b232
	call rellena_la_VRAM		;b234   ; BC bytes, con A
	pop af			;b237
	ld bc,00008h		;b238
	add hl,bc			;b23b
	ld bc,00004h		;b23c
	dec a			;b23f
	jr nz,otra_vacia		;b240
	ret			;b242

; ----------------------------------------------------------------------
; DATOS donde_va_el_color_de_cada_piloto
;   0xb243..0xb24a  (7 bytes)
DATA_donde_va_el_color_de_cada_piloto:
	defb 025h,027h,029h,02bh,02fh,033h,035h	; b243

; ======================================================================
; CODIGO 0xb24a..0xb2b3  (105 bytes)
; ======================================================================


color_de_un_piloto:
	ld d,000h		;b24a
	ld hl,0b243h		;b24c
	add hl,de			;b24f   ; el que toca
	ld b,a			;b250
	ld e,010h		;b251
	ld a,(hl)			;b253
	ld d,a			;b254
	ex de,hl			;b255
	ld a,b			;b256
	ld bc,00020h		;b257   ; 32 bytes
	call rellena_la_VRAM		;b25a   ; BC bytes, con A
	ret			;b25d
pinta_la_velocidad:		; Diez rayas
	ld a,(0c4e1h)		;b25e   ; lo que aceleras
	or a			;b261   ; ¿cambia?
	ret z			;b262
	ld a,(0c636h)		;b263   ; tu velocidad
	ld e,a			;b266
	ld hl,00f62h		;b267
	ld d,001h		;b26a
otra_raya:
	ld a,e			;b26c
	cp d			;b26d   ; llega a esta raya?
	jp c,encendida		;b26e
	ld a,0ffh		;b271
	jr pintala		;b273
encendida:
	ld a,081h		;b275
pintala:
	ld bc,00002h		;b277
	call rellena_la_VRAM		;b27a   ; BC bytes, con A
	push de			;b27d
	ld de,00008h		;b27e
	add hl,de			;b281
	pop de			;b282
	inc d			;b283
	ld a,d			;b284
	cp 00bh		;b285   ; ¿11?
	jr nz,otra_raya		;b287
	ret			;b289
color_de_una_bomba:
	push de			;b28a
	push af			;b28b
	sla d		;b28c
	ld e,000h		;b28e
	ld hl,027f0h		;b290
	ld bc,00010h		;b293   ; dos caracteres
	add hl,de			;b296
	push hl			;b297
	call rellena_la_VRAM		;b298   ; BC bytes, con A
	pop hl			;b29b
	ld bc,00010h		;b29c   ; dos caracteres
	pop af			;b29f
	inc h			;b2a0
	call rellena_la_VRAM		;b2a1   ; BC bytes, con A
	pop de			;b2a4
	ret			;b2a5
color_de_un_torpedo:
	ld hl,021f0h		;b2a6
	ld e,000h		;b2a9
	add hl,de			;b2ab   ; ocho lineas mas abajo cada uno
	ld bc,00008h		;b2ac   ; ocho lineas: un caracter
	call rellena_la_VRAM		;b2af   ; BC bytes, con A
	ret			;b2b2

; ----------------------------------------------------------------------
; DATOS dibujos_de_los_disparos_tuyos: Los rayos, los torpedos y su estela
;   0xb2b3..0xb333  (128 bytes)
DATA_dibujos_de_los_disparos_tuyos:
	defb 001h,003h,006h,00ch,018h,030h,060h,080h,000h,002h,004h,008h,010h,020h,040h,000h	; b2b3  .....0`...... @.
	defb 000h,000h,004h,008h,010h,020h,000h,000h,000h,000h,000h,008h,010h,000h,000h,000h	; b2c3  ..... ..........
	defb 080h,060h,020h,010h,008h,004h,002h,001h,000h,040h,020h,010h,008h,004h,002h,000h	; b2d3  .` ......@ .....
	defb 000h,000h,020h,010h,008h,004h,000h,000h,000h,000h,000h,010h,008h,000h,000h,000h	; b2e3  .. .............
	defb 010h,010h,010h,0feh,010h,010h,010h,000h,000h,010h,010h,07ch,010h,010h,000h,000h	; b2f3  ...........|....
	defb 000h,000h,010h,038h,010h,000h,000h,000h,000h,000h,000h,030h,000h,000h,000h,000h	; b303  ...8.......0....
	defb 082h,044h,028h,010h,028h,044h,082h,000h,000h,044h,028h,010h,028h,044h,000h,000h	; b313  .D(.(D...D(.(D..
	defb 000h,000h,028h,010h,028h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h	; b323  ..(.(...........

; ======================================================================
; CODIGO 0xb333..0xb52a  (503 bytes)
; ======================================================================


cuenta_un_segundo:
	ld a,(0c4d4h)		;b333   ; FFh, en pausa
	or a			;b336   ; ¿en pausa?
	ret nz			;b337
	ld a,(0d018h)		;b338   ; cuadros para otro segundo
	dec a			;b33b
	ld (0d018h),a		;b33c   ; cuadros para otro segundo
	ret nz			;b33f
	ld a,03ch		;b340   ; sesenta cuadros
	ld (0d018h),a		;b342   ; cuadros para otro segundo
	ld e,003h		;b345
	ld hl,0d01eh		;b347   ; el reloj: seis cifras
otra_pareja_de_cifras:
	ld a,(hl)			;b34a   ; el reloj: seis cifras
	inc a			;b34b
	cp 03ah		;b34c
	jr nc,pasa_de_nueve		;b34e
	ld (hl),a			;b350   ; el reloj: seis cifras
	ret			;b351
pasa_de_nueve:
	ld a,030h		;b352
	ld (hl),a			;b354
	dec hl			;b355
	ld a,(hl)			;b356
	inc a			;b357
	cp 036h		;b358   ; sesenta segundos, o sesenta minutos
	jr nc,pasa_de_cincuenta_y_nueve		;b35a
	ld (hl),a			;b35c
	ret			;b35d
pasa_de_cincuenta_y_nueve:
	ld a,030h		;b35e
	ld (hl),a			;b360   ; cero
	dec hl			;b361
	dec e			;b362   ; quedan parejas: horas
	jr nz,otra_pareja_de_cifras		;b363
	ret			;b365
escribe_el_reloj:		; Y cuenta, para la puntuacion
	push ix		;b366
	push iy		;b368
	exx			;b36a
	ex af,af'			;b36b   ; lo guarda en los de repuesto
	ld c,006h		;b36c
	ld iy,0d019h		;b36e   ; el reloj: seis cifras
	ld de,01708h		;b372
	call escribe_letras		;b375   ; IY, cuales; C, cuantas
	ld de,(0d016h)		;b378   ; el tiempo de la mision, en vueltas del juego
	inc de			;b37c
	ld (0d016h),de		;b37d   ; el tiempo de la mision, en vueltas del juego
	ex af,af'			;b381   ; y lo recupera
	exx			;b382
	pop iy		;b383
	pop ix		;b385
	ret			;b387
mira_si_vuelve_a_la_base:		; HOME
	ld a,(0c735h)		;b388   ; el teclado, fila 8
	and 002h		;b38b
	ret z			;b38d
	call 0c001h		;b38e   ; gancho vacio: en C001h solo hay un RET
	ld a,(0c792h)		;b391   ; averia del salto
	or a			;b394   ; ¿averiado?
	ret nz			;b395   ; con el salto averiado, no
a_la_base:
	ld a,000h		;b396   ; a cero
	ld (0c4d6h),a		;b398   ; lo que subes o bajas el morro
	ld (0c4dfh),a		;b39b   ; lo que giras
	call limpia_el_espacio		;b39e   ; enemigos y disparos fuera
	call entra_en_el_hangar		;b3a1
	call reparan_la_nave		;b3a4
	call sale_la_nave_de_la_base		;b3a7
	call salta		;b3aa
	ld a,000h		;b3ad   ; a cero
	ld (0c73dh),a		;b3af   ; que tecla de funcion ha pulsado, de 1 a 5
	ld a,(0d014h)		;b3b2   ; las veces que has repostado
	inc a			;b3b5   ; una visita mas: resta
	ld (0d014h),a		;b3b6   ; las veces que has repostado
	ret			;b3b9
entra_en_el_hangar:
	ld de,0000ah		;b3ba
otra_marcha_menos_2:
	ld a,e			;b3bd
	ld (0c636h),a		;b3be   ; tu velocidad
	push de			;b3c1
	ld a,e			;b3c2
	cp 009h		;b3c3   ; cada dos marchas, un trozo de nave
	jr nc,a_la_siguiente		;b3c5
	srl a		;b3c7   ; entre 2
	add a,023h		;b3c9
	ld hl,00002h		;b3cb
	ld bc,08c34h		;b3ce
	ld de,00002h		;b3d1
	call pon_una_nave		;b3d4   ; Y si se sale de la ventana, recorta el dibujo
	call deja_pasar_estrellas		;b3d7
a_la_siguiente:
	pop de			;b3da
	dec e			;b3db
	ld a,002h		;b3dc
	cp e			;b3de
	jr nz,otra_marcha_menos_2		;b3df
	ld a,000h		;b3e1   ; a cero
	ld (0c636h),a		;b3e3   ; tu velocidad
	call pinta_la_velocidad		;b3e6   ; Diez rayas
	ld a,022h		;b3e9
	ld hl,00002h		;b3eb
	ld bc,08434h		;b3ee
	ld de,00002h		;b3f1
	call pon_una_nave		;b3f4   ; Y si se sale de la ventana, recorta el dibujo
	ld bc,09434h		;b3f7
	ld hl,00002h		;b3fa
	ld a,023h		;b3fd
	ld de,00003h		;b3ff
	call pon_una_nave		;b402   ; Y si se sale de la ventana, recorta el dibujo
	call deja_pasar_estrellas		;b405
	ret			;b408
deja_pasar_estrellas:
	ld a,001h		;b409
	ld (0c4e1h),a		;b40b   ; lo que aceleras
	call pinta_la_velocidad		;b40e   ; Diez rayas
	ld a,000h		;b411   ; el motor
	call toca_un_ruido		;b413   ; A, de 0 a 13
	ld de,00010h		;b416   ; dieciseis veces
otro_rato:
	push de			;b419
	call mueve_las_ocho_cercanas		;b41a   ; las que pasan
	call espera_un_poco		;b41d
	pop de			;b420
	dec e			;b421
	jr nz,otro_rato		;b422
	ret			;b424
reparan_la_nave:
	ld de,00006h		;b425
	ld de,00000h		;b428
	ld hl,0c639h		;b42b   ; la energia de los cuatro escudos
	ld a,009h		;b42e   ; ruido de carga
	call toca_un_ruido		;b430   ; A, de 0 a 13
carga_otra_bateria:
	push de			;b433
	push hl			;b434
	call espera_un_momento		;b435   ; con el reloj en marcha
	call llena_una_bateria		;b438
	pop hl			;b43b
	pop de			;b43c
	inc hl			;b43d
	inc hl			;b43e
	inc e			;b43f
	ld a,007h		;b440
	cp e			;b442
	jr nz,carga_otra_bateria		;b443
	ld a,00ah		;b445   ; silencio, y el motor
	call toca_un_ruido		;b447   ; A, de 0 a 13
	ld de,00000h		;b44a
	ld hl,0c78ch		;b44d   ; averia de cada escudo: lo que falta para arreglarlo
arregla_otro_aparato:
	ld a,00bh		;b450   ; arreglando
	call toca_un_ruido		;b452   ; A, de 0 a 13
	push de			;b455
	push hl			;b456
	call repara_uno		;b457
	pop hl			;b45a
	pop de			;b45b
	inc hl			;b45c
	ld a,005h		;b45d
	cp e			;b45f
	call z,motor_como_nuevo		;b460   ; Velocidad maxima, diez
	inc e			;b463
	ld a,00bh		;b464
	cp e			;b466
	jr nz,arregla_otro_aparato		;b467
	ld a,00ch		;b469   ; silencio, y el motor
	call toca_un_ruido		;b46b   ; A, de 0 a 13
	call espera_un_momento		;b46e   ; con el reloj en marcha
	call azar		;b471   ; Dos numeros, en B y C
	ld a,b			;b474
	and 007h		;b475   ; unos torpedos
	inc a			;b477
	cp 005h		;b478
	jr c,hasta_cinco		;b47a
	ld a,005h		;b47c
hasta_cinco:
	ld b,a			;b47e
	ld a,c			;b47f
	and 015h		;b480
	sub 011h		;b482
	jp m,y_los_torpedos		;b484
	ld hl,0c659h		;b487   ; las bombas que quedan
	add a,(hl)			;b48a   ; las bombas que quedan
	cp 003h		;b48b
	jr c,hasta_tres_bombas		;b48d
	ld a,003h		;b48f
hasta_tres_bombas:
	ld (hl),a			;b491   ; las bombas que quedan
y_los_torpedos:
	ld a,(0c298h)		;b492   ; los torpedos que quedan; FFh, ninguno
	cp 0ffh		;b495
	jr nz,compara		;b497
	inc a			;b499
compara:
	cp b			;b49a
	jr nc,enciende_los_pilotos		;b49b
	ld a,b			;b49d
	ld (0c298h),a		;b49e   ; los torpedos que quedan; FFh, ninguno
enciende_los_pilotos:
	ld a,0ffh		;b4a1   ; FFh: si
	ld (0c783h),a		;b4a3   ; el color de los torpedos y de las bombas
	ld (0c784h),a		;b4a6   ; el color de los torpedos y de las bombas
	ld a,054h		;b4a9
	call torpedos_de_ese_color		;b4ab
	ld a,054h		;b4ae
	call bombas_de_ese_color		;b4b0
	call los_demas_pilotos		;b4b3
	ret			;b4b6
motor_como_nuevo:		; Velocidad maxima, diez
	ld a,00ah		;b4b7
	ld (0c707h),a		;b4b9   ; la velocidad maxima de cada nave
	ret			;b4bc
llena_una_bateria:
	ld b,028h		;b4bd
	ld a,(hl)			;b4bf   ; lo que tiene
un_poco_mas:
	cp b			;b4c0   ; llena
	ret nc			;b4c1
	inc a			;b4c2
	ld (hl),a			;b4c3
	push de			;b4c4
	push hl			;b4c5
	push af			;b4c6
	push bc			;b4c7
	ld a,e			;b4c8
	call pinta_una_bateria		;b4c9   ; lo que le queda
	call espera_un_momento		;b4cc   ; con el reloj en marcha
	pop bc			;b4cf
	pop af			;b4d0
	pop hl			;b4d1
	pop de			;b4d2
	jr un_poco_mas		;b4d3
espera_un_momento:
	push de			;b4d5
	ld de,00140h		;b4d6
con_el_reloj:
	dec de			;b4d9
	call escribe_el_reloj		;b4da   ; Y cuenta, para la puntuacion
	ld a,000h		;b4dd   ; ¿es cero?
	cp d			;b4df
	jr nz,con_el_reloj		;b4e0
	pop de			;b4e2
	ret			;b4e3
espera_un_poco:
	push de			;b4e4
	ld de,00110h		;b4e5
	jr con_el_reloj		;b4e8
espera_otro_poco:
	push de			;b4ea
	ld de,000e0h		;b4eb
	jr con_el_reloj		;b4ee
sale_la_nave_de_la_base:
	ld bc,08434h		;b4f0
otros_dos_puntos:
	ld hl,00002h		;b4f3
	ld a,022h		;b4f6
	ld de,00002h		;b4f8
	push bc			;b4fb
	call pon_una_nave		;b4fc   ; Y si se sale de la ventana, recorta el dibujo
	pop bc			;b4ff
	ld a,b			;b500
	add a,010h		;b501
	ld b,a			;b503
	ld hl,00002h		;b504
	ld a,023h		;b507
	ld de,00003h		;b509
	push bc			;b50c
	call pon_una_nave		;b50d   ; Y si se sale de la ventana, recorta el dibujo
	call espera_un_momento		;b510   ; con el reloj en marcha
	pop bc			;b513
	ld a,b			;b514
	sub 00eh		;b515   ; dos puntos mas a la derecha
	ld b,a			;b517
	ld a,0e6h		;b518
	cp b			;b51a   ; ha salido de la ventana?
	jr nc,otros_dos_puntos		;b51b
	ld hl,00000h		;b51d
	call quita_un_sprite		;b520   ; el de HL
	ld hl,00001h		;b523
	call quita_un_sprite		;b526   ; el de HL
	ret			;b529

; ----------------------------------------------------------------------
; DATOS tres_cuadros_del_ordenador
;   0xb52a..0xb542  (24 bytes)
DATA_tres_cuadros_del_ordenador:
	defb 0ffh,081h,081h,081h,081h,081h,081h,0ffh,0ffh,081h,081h,081h,081h,081h,081h,0ffh	; b52a  ................
	defb 0ffh,081h,081h,081h,081h,081h,081h,0ffh	; b53a  ........

; ======================================================================
; CODIGO 0xb542..0xbce5  (1955 bytes)
; ======================================================================


repara_uno:
	ld a,e			;b542
	cp 007h		;b543   ; ¿7?
	jr c,un_piloto		;b545
	cp 009h		;b547
	jr nc,cuanto_le_falta		;b549
	cp 007h		;b54b
	jr nz,las_bombas		;b54d
	ld a,0f1h		;b54f
	call torpedos_de_ese_color		;b551
	jr cuanto_le_falta		;b554
las_bombas:
	ld a,0f1h		;b556
	call bombas_de_ese_color		;b558
	jr cuanto_le_falta		;b55b
un_piloto:
	ld a,0f1h		;b55d
	push de			;b55f
	call color_de_un_piloto		;b560   ; A, el color
	pop de			;b563
cuanto_le_falta:
	push de			;b564
	ld hl,0c78ch		;b565   ; averia de cada escudo: lo que falta para arreglarlo
	add hl,de			;b568   ; la de ese aparato
	ld a,(hl)			;b569   ; averia de cada escudo: lo que falta para arreglarlo
	inc a			;b56a
otro_poco:
	jr z,ya_funciona		;b56b
	ld bc,00003h		;b56d
	push af			;b570
	push hl			;b571
con_su_rato:
	push bc			;b572
	call espera_un_momento		;b573   ; con el reloj en marcha
	pop bc			;b576
	dec c			;b577
	jr nz,con_su_rato		;b578
	pop hl			;b57a
	pop af			;b57b
	dec a			;b57c
	ld (hl),a			;b57d   ; un poco menos
	jr otro_poco		;b57e
ya_funciona:
	pop de			;b580
	ld a,e			;b581
	cp 008h		;b582   ; ¿8?
	ret nc			;b584
	push de			;b585
	ld bc,0000ah		;b586
	ld hl,0c77ch		;b589   ; el color de cada piloto
	ld a,0ffh		;b58c   ; FFh: si
otro_color_por_poner:
	ld (hl),a			;b58e   ; el color de cada piloto
	inc hl			;b58f
	dec c			;b590
	jr nz,otro_color_por_poner		;b591
	pop de			;b593
	push de			;b594
	call los_demas_pilotos		;b595
	ld de,00000h		;b598
	ld ix,0c638h		;b59b   ; la energia de los cuatro escudos
	ld iy,0c78ch		;b59f   ; averia de cada escudo: lo que falta para arreglarlo
	ld bc,00004h		;b5a3
otro_piloto_2:
	call color_de_un_aparato		;b5a6   ; segun averia y energia
	inc ix		;b5a9
	inc ix		;b5ab
	inc iy		;b5ad
	push bc			;b5af
	call solo_si_cambia		;b5b0   ; para no pintar de mas
	pop bc			;b5b3
	inc de			;b5b4
	dec c			;b5b5
	jr nz,otro_piloto_2		;b5b6
	pop de			;b5b8
	ret			;b5b9
torpedos_de_ese_color:
	push bc			;b5ba
	ld b,a			;b5bb
	push de			;b5bc
	ld de,00005h		;b5bd   ; su ultimo byte: como va
otro_torpedo:
	push de			;b5c0
	push bc			;b5c1
	ld d,e			;b5c2   ; cual
	ld a,b			;b5c3
	call color_de_un_torpedo		;b5c4   ; los seis
	pop bc			;b5c7
	pop de			;b5c8
	dec e			;b5c9   ; quedan?
	ld a,0ffh		;b5ca
	cp e			;b5cc
	jr nz,otro_torpedo		;b5cd
	pop de			;b5cf
	pop bc			;b5d0
	ret			;b5d1
bombas_de_ese_color:
	push de			;b5d2
	ld de,00003h		;b5d3
otra_bomba:
	push de			;b5d6
	push af			;b5d7
	ld d,e			;b5d8
	call color_de_una_bomba		;b5d9   ; D, cual
	pop af			;b5dc
	pop de			;b5dd
	dec e			;b5de
	jr nz,otra_bomba		;b5df
	pop de			;b5e1
	ret			;b5e2

; ----------------------------------------------------------------------
; ===== EL ORDENADOR DE TIRO =====
; ----------------------------------------------------------------------
ordenador_de_tiro:
	ld a,(0c73ch)		;b5e3   ; la escala de los radares, de 0 a 9
	add a,030h		;b5e6   ; la escala del radar
	ld l,a			;b5e8
	ld h,000h		;b5e9
	add hl,hl			;b5eb   ; por 8
	add hl,hl			;b5ec
	add hl,hl			;b5ed
	ld bc,(00004h)		;b5ee   ; las letras de la BIOS
	add hl,bc			;b5f2
	ld bc,00008h		;b5f3   ; ocho lineas: un caracter
	ld de,016f0h		;b5f6
	call copia_a_la_VRAM		;b5f9   ; a la pantalla
	ld a,(0c796h)		;b5fc   ; averia del ordenador de tiro
	or a			;b5ff   ; ¿averiado?
	ret nz			;b600   ; averiado
	ld a,(0c183h)		;b601   ; cuantos enemigos quedan en este combate
	cp 002h		;b604
	jr c,el_mas_cercano		;b606
	ld a,(0c73eh)		;b608   ; que blanco se sigue: 1, 2 o el mas cercano
	cp 003h		;b60b
	jr z,el_mas_cercano		;b60d
	ld e,a			;b60f
	ld d,000h		;b610
	jr las_nueve_casillas		;b612   ; Encendida, aquella hacia donde tienes que girar
el_mas_cercano:
	ld de,00001h		;b614
	ld a,(0c1f6h)		;b617   ; si sigue vivo: 0, tu; 1 y 2, los enemigos
	ld b,0ffh		;b61a
	or a			;b61c   ; ¿sigue vivo?
	jr z,mira_el_segundo_2		;b61d
	ld a,(0c154h)		;b61f   ; la distancia a cada nave
	ld b,a			;b622
mira_el_segundo_2:
	ld a,(0c1f7h)		;b623   ; si sigue vivo: 0, tu; 1 y 2, los enemigos
	or a			;b626   ; ¿sigue vivo?
	jr z,mira_si_hay_alguno		;b627
	ld a,(0c156h)		;b629   ; la distancia a cada nave
	cp b			;b62c   ; cual esta mas cerca
	jr nc,mira_si_hay_alguno		;b62d
	ld de,00002h		;b62f
	jr las_nueve_casillas		;b632   ; Encendida, aquella hacia donde tienes que girar
mira_si_hay_alguno:
	ld a,0ffh		;b634
	cp b			;b636
	jp nz,es_el_primero		;b637
	call borra_las_casillas		;b63a   ; las nueve
	call borra_los_datos		;b63d   ; los que haya escritos
	ret			;b640
es_el_primero:
	ld de,00001h		;b641
las_nueve_casillas:		; Encendida, aquella hacia donde tienes que girar
	push de			;b644
	ld hl,0b52ah		;b645
	ld de,00ac8h		;b648
	ld bc,00018h		;b64b
	call copia_a_la_VRAM		;b64e   ; a la pantalla
	ld de,00bc8h		;b651
	ld hl,0b52ah		;b654
	ld bc,00018h		;b657
	call copia_a_la_VRAM		;b65a   ; a la pantalla
	ld de,00cc8h		;b65d
	ld hl,0b52ah		;b660
	ld bc,00018h		;b663
	call copia_a_la_VRAM		;b666   ; a la pantalla
	pop de			;b669
	ld hl,0c2ach		;b66a   ; por donde se ve cada cosa, a lo ancho
	add hl,de			;b66d   ; la de esa nave o ese disparo
	ld a,(hl)			;b66e   ; por donde se ve cada cosa, a lo ancho
	add a,014h		;b66f
	cp 028h		;b671
	jr nc,esta_a_la_izquierda		;b673
	ld c,0d0h		;b675
	jr y_a_lo_alto		;b677
esta_a_la_izquierda:
	cp 094h		;b679
	jr c,esta_a_la_derecha		;b67b
	ld c,0d8h		;b67d
	jr y_a_lo_alto		;b67f
esta_a_la_derecha:
	ld c,0c8h		;b681
y_a_lo_alto:
	ld hl,0c2b6h		;b683   ; por donde se ve cada cosa, a lo alto
	add hl,de			;b686   ; la de esa nave o ese disparo
	ld a,(hl)			;b687   ; por donde se ve cada cosa, a lo alto
	add a,020h		;b688
	cp 040h		;b68a
	jr nc,esta_arriba		;b68c
	ld b,00bh		;b68e
	jr enciende_la_casilla		;b690
esta_arriba:
	cp 0a0h		;b692
	jr c,esta_abajo		;b694
	ld b,00ch		;b696
	jr enciende_la_casilla		;b698
esta_abajo:
	ld b,00ah		;b69a
enciende_la_casilla:
	ld h,b			;b69c
	ld l,c			;b69d
	ld (0c1b1h),hl		;b69e   ; para apuntar
	ld bc,00007h		;b6a1
	ld a,0ffh		;b6a4
	call rellena_la_VRAM		;b6a6   ; BC bytes, con A
	jp datos_del_blanco		;b6a9   ; Solo si lo tienes delante
borra_las_casillas:
	ld bc,00018h		;b6ac
	ld hl,00ac8h		;b6af
	ld a,000h		;b6b2
	call rellena_la_VRAM		;b6b4   ; BC bytes, con A
	ld bc,00018h		;b6b7
	ld hl,00bc8h		;b6ba
	ld a,000h		;b6bd
	call rellena_la_VRAM		;b6bf   ; BC bytes, con A
	ld bc,00018h		;b6c2
	ld hl,00cc8h		;b6c5
	ld a,000h		;b6c8
	call rellena_la_VRAM		;b6ca   ; BC bytes, con A
	jr borra_el_numero		;b6cd
borra_los_datos:
	ld a,(0d141h)		;b6cf   ; si el ordenador esta escrito
	or a			;b6d2   ; ¿hay algo escrito?
	ret z			;b6d3
	ld a,000h		;b6d4   ; en blanco
	ld (0d141h),a		;b6d6   ; si el ordenador esta escrito
	ld hl,00370h		;b6d9
	ld bc,00008h		;b6dc   ; ocho lineas: un caracter
	call rellena_la_VRAM		;b6df   ; BC bytes, con A
	ld hl,003b0h		;b6e2
	ld bc,00018h		;b6e5
	call rellena_la_VRAM		;b6e8   ; BC bytes, con A
	ld hl,004b8h		;b6eb
	ld bc,00020h		;b6ee   ; 32 bytes
	call rellena_la_VRAM		;b6f1   ; BC bytes, con A
	ld hl,005b8h		;b6f4
	ld bc,00030h		;b6f7
	call rellena_la_VRAM		;b6fa   ; BC bytes, con A
	ld hl,006b8h		;b6fd
	ld bc,00030h		;b700
	call rellena_la_VRAM		;b703   ; BC bytes, con A
	ld hl,007b8h		;b706
	ld bc,00008h		;b709   ; ocho lineas: un caracter
	call rellena_la_VRAM		;b70c   ; BC bytes, con A
	ld hl,00b70h		;b70f
	ld bc,00008h		;b712   ; ocho lineas: un caracter
	call rellena_la_VRAM		;b715   ; BC bytes, con A
	ld hl,00bb0h		;b718
	ld bc,00008h		;b71b   ; ocho lineas: un caracter
	call rellena_la_VRAM		;b71e   ; BC bytes, con A
	ld hl,00790h		;b721
	ld bc,00008h		;b724   ; ocho lineas: un caracter
	call rellena_la_VRAM		;b727   ; BC bytes, con A
borra_el_numero:
	ld hl,00c90h		;b72a
	ld bc,00008h		;b72d   ; ocho lineas: un caracter
	ld a,000h		;b730
	call rellena_la_VRAM		;b732   ; BC bytes, con A
	ret			;b735
datos_del_blanco:		; Solo si lo tienes delante
	push de			;b736
	or a			;b737
	ld hl,(0c1b1h)		;b738   ; para apuntar
	ld de,00bd0h		;b73b   ; la casilla del medio?
	sbc hl,de		;b73e
	jr z,datos_del_blanco_p1		;b740
	call borra_los_datos		;b742   ; los que haya escritos
	jp que_blanco_es		;b745
datos_del_blanco_p1:
	ld a,001h		;b748   ; empieza en 1
	ld (0d141h),a		;b74a   ; si el ordenador esta escrito
	ld de,00370h		;b74d
	ld hl,(00004h)		;b750   ; las letras de la BIOS
	ld bc,000c0h		;b753
	add hl,bc			;b756
	ld bc,00008h		;b757   ; ocho lineas: un caracter
	call copia_a_la_VRAM		;b75a   ; a la pantalla
	ld de,003b0h		;b75d
	ld hl,(00004h)		;b760   ; las letras de la BIOS
	ld bc,000c8h		;b763
	add hl,bc			;b766
	ld bc,00008h		;b767   ; ocho lineas: un caracter
	call copia_a_la_VRAM		;b76a   ; a la pantalla
	ld de,00b70h		;b76d
	ld hl,(00004h)		;b770   ; las letras de la BIOS
	ld bc,000d0h		;b773
	add hl,bc			;b776
	ld bc,00008h		;b777   ; ocho lineas: un caracter
	call copia_a_la_VRAM		;b77a   ; a la pantalla
	ld hl,(00004h)		;b77d   ; las letras de la BIOS
	ld bc,000d8h		;b780
	add hl,bc			;b783
	ld de,00bb0h		;b784
	ld bc,00008h		;b787   ; ocho lineas: un caracter
	call copia_a_la_VRAM		;b78a   ; a la pantalla
	ld hl,(00004h)		;b78d   ; las letras de la BIOS
	ld de,00158h		;b790
	add hl,de			;b793
	ld de,00790h		;b794
	ld bc,00008h		;b797   ; ocho lineas: un caracter
	call copia_a_la_VRAM		;b79a   ; a la pantalla
	ld a,056h		;b79d   ; "V", su velocidad
	ld (0d022h),a		;b79f   ; para montar letreros
	ld hl,0c14bh		;b7a2   ; la velocidad de cada nave
	pop de			;b7a5
	add hl,de			;b7a6   ; la de esa nave
	ld a,(hl)			;b7a7   ; la velocidad de cada nave
	push de			;b7a8
	ld l,a			;b7a9
	ld h,000h		;b7aa
	call dos_cifras		;b7ac   ; en letras
	ld iy,0d022h		;b7af   ; para montar letreros
	ld c,003h		;b7b3
	ld de,005b8h		;b7b5
	call escribe_letras		;b7b8   ; IY, cuales; C, cuantas
	ld hl,0c707h		;b7bb   ; la velocidad maxima de cada nave
	pop de			;b7be
	add hl,de			;b7bf   ; la de esa nave
	ld a,(hl)			;b7c0   ; la velocidad maxima de cada nave
	push de			;b7c1
	ld l,a			;b7c2
	ld h,000h		;b7c3
	call dos_cifras		;b7c5   ; en letras
	ld iy,0d023h		;b7c8   ; para montar letreros
	ld c,002h		;b7cc
	ld de,005d8h		;b7ce
	call escribe_letras		;b7d1   ; IY, cuales; C, cuantas
	ld hl,0c199h		;b7d4   ; que escudo del enemigo te da la cara
	pop de			;b7d7
	add hl,de			;b7d8   ; la de esa nave
	ld a,(hl)			;b7d9   ; que escudo del enemigo te da la cara
	push de			;b7da
	ld (0c199h),a		;b7db   ; que escudo del enemigo te da la cara
	inc a			;b7de
	add a,030h		;b7df
	ld (0d024h),a		;b7e1   ; para montar letreros
	ld a,053h		;b7e4   ; "S", que escudo te ensena
	ld (0d023h),a		;b7e6   ; para montar letreros
	ld c,002h		;b7e9
	ld iy,0d023h		;b7eb   ; para montar letreros
	ld de,003b8h		;b7ef
	call escribe_letras		;b7f2   ; IY, cuales; C, cuantas
	pop de			;b7f5
	push de			;b7f6
	dec e			;b7f7
	sla e		;b7f8
	sla e		;b7fa
	ld a,(0c199h)		;b7fc   ; que escudo del enemigo te da la cara
	add a,e			;b7ff
	ld e,a			;b800
	ld hl,0d120h		;b801   ; los escudos de los dos enemigos, cuatro cada uno
	add hl,de			;b804   ; la de ese enemigo
	ld a,(hl)			;b805   ; los escudos de los dos enemigos, cuatro cada uno
	ld e,a			;b806
	ld d,000h		;b807
	call cinco_cifras		;b809   ; en letras
	ld a,050h		;b80c   ; "P", la fuerza de ese escudo
	ld (0d021h),a		;b80e   ; para montar letreros
	ld c,004h		;b811
	ld iy,0d021h		;b813   ; para montar letreros
	ld de,004b8h		;b817
	call escribe_letras		;b81a   ; IY, cuales; C, cuantas
	ld a,044h		;b81d   ; "D", la distancia
	ld (0d01fh),a		;b81f   ; para montar letreros
	ld hl,0c151h		;b822   ; la distancia a cada nave
	pop de			;b825
	push de			;b826
	add hl,de			;b827
	add hl,de			;b828
	ld a,(hl)			;b829   ; la distancia a cada nave
	ld e,a			;b82a
	inc hl			;b82b
	ld a,(hl)			;b82c
	ld d,a			;b82d
	call cinco_cifras		;b82e   ; en letras
	ld de,006b8h		;b831
	ld iy,0d01fh		;b834   ; para montar letreros
	ld c,006h		;b838
	call escribe_letras		;b83a   ; IY, cuales; C, cuantas
	pop de			;b83d
	push de			;b83e
	ld a,(0c199h)		;b83f   ; que escudo del enemigo te da la cara
	ld hl,0d130h		;b842   ; que les has estropeado a los enemigos
	push de			;b845
	dec e			;b846
	sla e		;b847
	sla e		;b849
	add a,e			;b84b
	ld e,a			;b84c
	add hl,de			;b84d
	pop de			;b84e
	ld a,(hl)			;b84f
	or a			;b850
	jr z,con_el_canon_roto		;b851
	ld de,003a0h		;b853
	jr pon_ese_dibujo		;b856
con_el_canon_roto:
	ld de,00100h		;b858
pon_ese_dibujo:
	ld hl,(00004h)		;b85b   ; las letras de la BIOS
	add hl,de			;b85e
	ld bc,00008h		;b85f   ; ocho lineas: un caracter
	ld de,007b8h		;b862
	call copia_a_la_VRAM		;b865   ; a la pantalla
que_blanco_es:
	pop de			;b868
	dec e			;b869
	jr nz,el_segundo		;b86a
	ld de,00188h		;b86c
	jr pon_su_numero		;b86f
el_segundo:
	ld de,00190h		;b871
pon_su_numero:
	ld hl,(00004h)		;b874   ; las letras de la BIOS
	add hl,de			;b877
	ld de,00c90h		;b878
	ld bc,00008h		;b87b   ; ocho lineas: un caracter
	call copia_a_la_VRAM		;b87e   ; a la pantalla
	ret			;b881
escribe_letras:		; IY, cuales; C, cuantas
	push bc			;b882
	push de			;b883
	ld a,(iy+000h)		;b884   ; la letra
	inc iy		;b887
	ld l,a			;b889
	ld h,000h		;b88a
	add hl,hl			;b88c   ; por 8
	add hl,hl			;b88d
	add hl,hl			;b88e
	ld bc,(00004h)		;b88f   ; las letras de la BIOS
	add hl,bc			;b893
	pop de			;b894
	push de			;b895
	ld bc,00008h		;b896   ; ocho lineas: un caracter
	call copia_a_la_VRAM		;b899   ; a la pantalla
	pop de			;b89c
	ld hl,00008h		;b89d
	add hl,de			;b8a0
	ex de,hl			;b8a1
	pop bc			;b8a2
	dec c			;b8a3
	jr nz,escribe_letras		;b8a4   ; IY, cuales; C, cuantas
	ret			;b8a6
cinco_cifras:
	ld a,d			;b8a7
	ld c,e			;b8a8
	ld de,02710h		;b8a9
	call divide_24_entre_16		;b8ac   ; el cociente, en AC
	ld a,c			;b8af
	add a,030h		;b8b0   ; en cifras
	ld (0d020h),a		;b8b2   ; para montar letreros
	ld a,h			;b8b5
	ld c,l			;b8b6
	ld de,003e8h		;b8b7
	call divide_24_entre_16		;b8ba   ; el cociente, en AC
	ld a,c			;b8bd
	add a,030h		;b8be
	ld (0d021h),a		;b8c0   ; para montar letreros
	ld d,064h		;b8c3
	call divide_16_entre_8		;b8c5   ; HL entre D, en IX
	push ix		;b8c8
	pop de			;b8ca
	ld a,e			;b8cb
	add a,030h		;b8cc
	ld (0d022h),a		;b8ce   ; para montar letreros
	ld l,h			;b8d1
	ld h,000h		;b8d2
dos_cifras:
	ld d,00ah		;b8d4
	call divide_16_entre_8		;b8d6   ; HL entre D, en IX
	push ix		;b8d9
	pop de			;b8db
	ld a,e			;b8dc
	add a,030h		;b8dd
	ld (0d023h),a		;b8df   ; para montar letreros
	ld a,h			;b8e2
	add a,030h		;b8e3
	ld (0d024h),a		;b8e5   ; para montar letreros
	ret			;b8e8

; ----------------------------------------------------------------------
; ===== TE DAN =====
; ----------------------------------------------------------------------
te_han_dado:
	call 0c005h		;b8e9   ; gancho vacio: en C005h solo hay un RET
	push bc			;b8ec
	pop de			;b8ed
	ld hl,0c2c5h		;b8ee   ; su columna en la pantalla; FFh, no se ve
	add hl,de			;b8f1   ; la de esa nave o ese disparo
	ld a,(hl)			;b8f2   ; su columna en la pantalla; FFh, no se ve
	cp 0ffh		;b8f3
	jr nz,dano		;b8f5
	call azar		;b8f7   ; Dos numeros, en B y C
	ld a,(0c631h)		;b8fa   ; ocho veces la dificultad
	add a,020h		;b8fd
	cp b			;b8ff
	ret c			;b900
dano:
	push de			;b901
	ld a,003h		;b902   ; te han dado
	call toca_un_ruido		;b904   ; A, de 0 a 13
	ld e,099h		;b907   ; fogonazo
	call color_de_la_ventana		;b909   ; E: el fogonazo
	ld a,001h		;b90c
	ld (0c1a8h),a		;b90e   ; lo que queda del fogonazo
	pop de			;b911
	push de			;b912
	ld a,005h		;b913
	add a,e			;b915
	ld e,a			;b916
	call por_que_lado_esta		;b917   ; Delante, detras o a un lado
	pop de			;b91a
	ld hl,0c1d2h		;b91b   ; por que lado llega cada disparo
	add hl,de			;b91e   ; la de ese disparo
	ld a,(hl)			;b91f   ; por que lado llega cada disparo
	ld e,a			;b920
	ld hl,0c78ch		;b921   ; averia de cada escudo: lo que falta para arreglarlo
	add hl,de			;b924   ; la de ese aparato
	ld (0c4d8h),de		;b925   ; que aparato te han dado
	ld a,(hl)			;b929   ; averia de cada escudo: lo que falta para arreglarlo
	cp 005h		;b92a   ; estaba averiado
	call nc,has_perdido		;b92c   ; por ese lado no quedaba nada: se acabo
	cp 001h		;b92f
	call nc,se_queda_sin_nada		;b931
	ld hl,0c65ah		;b934   ; si acaban de dar en cada escudo
	add hl,de			;b937   ; la de ese escudo
	ld a,0ffh		;b938   ; FFh: si
	ld (hl),a			;b93a   ; si acaban de dar en cada escudo
	ld hl,0c638h		;b93b   ; la energia de los cuatro escudos
	add hl,de			;b93e   ; la de esa bateria
	add hl,de			;b93f   ; la de esa bateria
	push hl			;b940
	ld a,(hl)			;b941   ; la energia de los cuatro escudos
	ld e,a			;b942
	inc hl			;b943
	ld a,(hl)			;b944
	ld d,a			;b945
	call azar		;b946   ; Dos numeros, en B y C
	ex de,hl			;b949
	or a			;b94a
	ld b,000h		;b94b
	sbc hl,bc		;b94d   ; el golpe: al azar
	sbc hl,bc		;b94f
	ld bc,00040h		;b951   ; 64 fijos
	or a			;b954   ; sin acarreo, para restar
	sbc hl,bc		;b955   ; y mas, cuanto mas dificil
	ld bc,(0c631h)		;b957   ; ocho veces la dificultad
	ld b,000h		;b95b
	or a			;b95d   ; sin acarreo, para restar
	sbc hl,bc		;b95e
	sbc hl,bc		;b960
	sbc hl,bc		;b962
	ld a,045h		;b964
	cp h			;b966   ; por debajo de cero
	jr nc,lo_que_queda		;b967
	call se_queda_sin_nada		;b969
	ld hl,00000h		;b96c
lo_que_queda:
	ex de,hl			;b96f
	pop hl			;b970
	push de			;b971
	ld a,e			;b972
	ld (hl),a			;b973
	inc hl			;b974
	ld a,d			;b975
	ld (hl),a			;b976
	ld hl,(0c4d8h)		;b977   ; que aparato te han dado
	ld a,l			;b97a
	call pinta_una_bateria		;b97b   ; lo que le queda
	ld a,005h		;b97e   ; como queda el escudo
	call toca_un_ruido		;b980   ; A, de 0 a 13
	pop de			;b983
	ld a,d			;b984
	ld hl,0c630h		;b985   ; cuatro veces la dificultad
	cp (hl)			;b988   ; cuatro veces la dificultad
	ret nc			;b989   ; aguanta
	ld a,(0c636h)		;b98a   ; tu velocidad
	add a,a			;b98d   ; por 2
	sub 031h		;b98e
	sub 020h		;b990
	neg		;b992   ; cambia de signo
	ld hl,(0c702h)		;b994   ; para apuntar
	cp (hl)			;b997
	ret c			;b998
	call azar		;b999   ; Dos numeros, en B y C
	ld a,b			;b99c
	cp 00ah		;b99d
	jr c,averia		;b99f   ; Tanto tiempo como salga, de 1 a 8
	cp 030h		;b9a1
	jr nc,el_motor		;b9a3
	ld de,00004h		;b9a5
	jr averia		;b9a8   ; Tanto tiempo como salga, de 1 a 8
el_motor:
	cp 060h		;b9aa   ; el motor corre menos
	jr nc,el_salto		;b9ac
	call azar		;b9ae   ; Dos numeros, en B y C
	ld a,b			;b9b1
	and 003h		;b9b2
	inc a			;b9b4
	ld b,a			;b9b5
	ld a,(0c707h)		;b9b6   ; la velocidad maxima de cada nave
	sub b			;b9b9
	jr nc,frena_del_golpe		;b9ba
	ld a,000h		;b9bc   ; a cero
frena_del_golpe:
	ld (0c707h),a		;b9be   ; la velocidad maxima de cada nave
	ld hl,0c636h		;b9c1   ; tu velocidad
	cp (hl)			;b9c4   ; tu velocidad
	jr c,averia_del_motor		;b9c5
	ld a,000h		;b9c7   ; a cero
	ld (0c636h),a		;b9c9   ; tu velocidad
	ld (0c14bh),a		;b9cc   ; la velocidad de cada nave
	ld a,001h		;b9cf
	ld (0c4e1h),a		;b9d1   ; lo que aceleras
	ld a,000h		;b9d4   ; el motor
	call toca_un_ruido		;b9d6   ; A, de 0 a 13
averia_del_motor:
	ld de,00005h		;b9d9   ; su ultimo byte: como va
	jr nc,los_torpedos		;b9dc
el_salto:
	cp 090h		;b9de
	jr nc,los_torpedos		;b9e0
	ld de,00006h		;b9e2
	jr averia		;b9e5   ; Tanto tiempo como salga, de 1 a 8
los_torpedos:
	cp 0a5h		;b9e7
	jr nc,las_bombas_2		;b9e9
	ld de,00007h		;b9eb
	jr averia		;b9ee   ; Tanto tiempo como salga, de 1 a 8
las_bombas_2:
	cp 0d0h		;b9f0
	jr nc,el_radar		;b9f2
	ld de,00008h		;b9f4
	jr averia		;b9f7   ; Tanto tiempo como salga, de 1 a 8
el_radar:
	cp 0e0h		;b9f9
	jr el_ordenador		;b9fb
averia_del_radar:
	ld de,00009h		;b9fd
	jr averia		;ba00   ; Tanto tiempo como salga, de 1 a 8
el_ordenador:
	call borra_los_datos		;ba02   ; los que haya escritos
	call borra_las_casillas		;ba05   ; las nueve
	ld de,0000ah		;ba08
averia:		; Tanto tiempo como salga, de 1 a 8
	ld hl,0c78ch		;ba0b   ; averia de cada escudo: lo que falta para arreglarlo
	add hl,de			;ba0e   ; la de ese aparato
	ld a,(hl)			;ba0f   ; averia de cada escudo: lo que falta para arreglarlo
	call azar		;ba10   ; Dos numeros, en B y C
	ld c,a			;ba13
	ld a,b			;ba14
	and 007h		;ba15   ; ¿justo en una casilla?
	inc a			;ba17
	add a,c			;ba18   ; mas lo que ya tuviera
	cp 030h		;ba19
	jr c,apuntala_2		;ba1b
	ld a,030h		;ba1d
apuntala_2:
	ld (hl),a			;ba1f
	ld a,(0d00eh)		;ba20   ; las averias que has tenido
	inc a			;ba23   ; para la puntuacion
	ld (0d00eh),a		;ba24   ; las averias que has tenido
	ret			;ba27
se_queda_sin_nada:
	push hl			;ba28
	push de			;ba29
	push bc			;ba2a
	ld de,(0c4d8h)		;ba2b   ; que aparato te han dado
	call averia		;ba2f   ; Tanto tiempo como salga, de 1 a 8
	ld hl,0c638h		;ba32   ; la energia de los cuatro escudos
	add hl,de			;ba35   ; la de esa bateria
	add hl,de			;ba36   ; la de esa bateria
	ld a,000h		;ba37   ; a cero
	ld (hl),a			;ba39   ; la energia de los cuatro escudos
	inc hl			;ba3a
	ld (hl),a			;ba3b
	pop bc			;ba3c
	pop de			;ba3d
	pop hl			;ba3e
	ret			;ba3f
dano_del_rayo:		; Cuanto mas cerca, mas
	ld hl,0c152h		;ba40   ; la distancia a cada nave
	add hl,de			;ba43   ; la de esa nave
	add hl,de			;ba44   ; la de esa nave
	ld a,(hl)			;ba45   ; la distancia a cada nave
	srl a		;ba46   ; entre 2
	neg		;ba48   ; cambia de signo
	add a,00bh		;ba4a
	srl a		;ba4c   ; entre 2
	ld b,a			;ba4e
	ret			;ba4f

; ----------------------------------------------------------------------
; ===== LES DAS =====
; ----------------------------------------------------------------------
le_has_dado:
	call 0c009h		;ba50   ; gancho vacio: en C009h solo hay un RET
	push bc			;ba53
	ld hl,0c152h		;ba54   ; la distancia a cada nave
	add hl,de			;ba57   ; la de esa nave
	add hl,de			;ba58   ; la de esa nave
	call azar		;ba59   ; Dos numeros, en B y C
	ld a,(hl)			;ba5c
	cp 004h		;ba5d   ; de lejos, a veces no hace nada
	jr c,le_hace_algo		;ba5f
	sub 003h		;ba61   ; cuanto se ha pasado de lejos
	ld c,a			;ba63
	ld a,b			;ba64
	and 007h		;ba65   ; ¿justo en una casilla?
	cp c			;ba67
	jr nc,le_hace_algo		;ba68
	pop bc			;ba6a
	ret			;ba6b
le_hace_algo:
	ld a,001h		;ba6c
	pop bc			;ba6e
	call toca_un_ruido		;ba6f   ; A, de 0 a 13
	ld hl,0c199h		;ba72   ; que escudo del enemigo te da la cara
	push de			;ba75
	add hl,de			;ba76
	ld a,(hl)			;ba77   ; que escudo del enemigo te da la cara
	dec e			;ba78
	sla e		;ba79
	sla e		;ba7b
	add a,e			;ba7d
	ld hl,0d120h		;ba7e   ; los escudos de los dos enemigos, cuatro cada uno
	ld e,a			;ba81
	add hl,de			;ba82   ; la de ese enemigo
	ld a,(hl)			;ba83   ; los escudos de los dos enemigos, cuatro cada uno
	or a			;ba84
	pop de			;ba85
	jp z,destruido		;ba86   ; por ese lado no le quedaba escudo: destruido
	cp b			;ba89
	jp c,sin_escudo		;ba8a
	sub b			;ba8d   ; lo que le quitas
	ld (hl),a			;ba8e
	push af			;ba8f
	ld a,(0c631h)		;ba90   ; ocho veces la dificultad
	sub 040h		;ba93
	neg		;ba95   ; cambia de signo
	ld b,a			;ba97
	pop af			;ba98
	cp b			;ba99
	ret nc			;ba9a
	call azar		;ba9b   ; Dos numeros, en B y C
	ld a,020h		;ba9e
	cp b			;baa0
	ret nc			;baa1
	ld a,b			;baa2
	cp 024h		;baa3
	jr nc,le_estropeas_algo		;baa5
sin_escudo:
	ld a,000h		;baa7   ; a cero
	ld (hl),000h		;baa9
	ret			;baab
le_estropeas_algo:
	cp 060h		;baac
	jr nc,corre_menos		;baae
	or a			;bab0
	push de			;bab1
	ld de,0c199h		;bab2   ; que escudo del enemigo te da la cara
	sbc hl,de		;bab5
	ld de,0d130h		;bab7   ; que les has estropeado a los enemigos
	add hl,de			;baba
	ld a,0ffh		;babb   ; FFh: si
	ld (hl),a			;babd
	pop de			;babe
	ret			;babf
corre_menos:
	ld a,c			;bac0
	and 003h		;bac1
	inc a			;bac3
	ld c,a			;bac4
	ld hl,0c14bh		;bac5   ; la velocidad de cada nave
	add hl,de			;bac8   ; la de esa nave
	ld a,000h		;bac9   ; a cero
	ld (hl),000h		;bacb   ; la velocidad de cada nave
	ld hl,0c707h		;bacd   ; la velocidad maxima de cada nave
	add hl,de			;bad0   ; la de esa nave
	ld a,(hl)			;bad1   ; la velocidad maxima de cada nave
	sub c			;bad2
	jp m,parado		;bad3
	ld (hl),a			;bad6
	ret			;bad7
parado:
	ld a,000h		;bad8   ; a cero
	ld (hl),a			;bada
	call azar		;badb   ; Dos numeros, en B y C
	ld a,080h		;bade
	cp b			;bae0
	ret nc			;bae1
	ld hl,0c1e9h		;bae2   ; lo que gira cada uno
	add hl,de			;bae5   ; la de esa nave
	ld a,000h		;bae6   ; a cero
	ld (hl),a			;bae8   ; lo que gira cada uno
	ret			;bae9
no_lo_llama_nadie_4:
	ld ix,0c277h		;baea   ; lo que queda del destello de cada impacto
	ld a,(ix+000h)		;baee
	or a			;baf1
	ret z			;baf2
	dec a			;baf3
	ld (ix+001h),a		;baf4
	ret			;baf7
destruido:
	call 0c00dh		;baf8   ; gancho vacio: en C00Dh solo hay un RET
	ld a,002h		;bafb   ; destruido, o el salto
	call toca_un_ruido		;bafd   ; A, de 0 a 13
	push de			;bb00
	ld hl,0c1f5h		;bb01   ; si sigue vivo: 0, tu; 1 y 2, los enemigos
	add hl,de			;bb04   ; la de esa nave
	ld a,000h		;bb05   ; a cero
	ld (hl),a			;bb07   ; si sigue vivo: 0, tu; 1 y 2, los enemigos
	ld a,020h		;bb08
	ld (0c1a8h),a		;bb0a   ; lo que queda del fogonazo
	ld e,0ffh		;bb0d   ; fogonazo blanco
	call color_de_la_ventana		;bb0f   ; E: el fogonazo
	ld a,0ffh		;bb12   ; FFh: si
	ld (0c773h),a		;bb14   ; FFh, borrar
	pop de			;bb17
	call pinta_en_los_dos_radares		;bb18   ; De arriba, y de lado
	ld a,(0c183h)		;bb1b   ; cuantos enemigos quedan en este combate
	dec a			;bb1e
	ld (0c183h),a		;bb1f   ; cuantos enemigos quedan en este combate
	ret nz			;bb22
	ld hl,0c1afh		;bb23   ; los combates ganados
	inc (hl)			;bb26   ; los combates ganados
	ld hl,0c1aeh		;bb27   ; los combates que quedan
	dec (hl)			;bb2a   ; los combates que quedan
	jp z,mision_cumplida		;bb2b   ; no quedan: mision cumplida
	ld hl,0c1abh		;bb2e   ; con cuantos enemigos empezo este combate
	ld a,(0c1adh)		;bb31   ; las naves enemigas que quedan
	sub (hl)			;bb34   ; con cuantos enemigos empezo este combate
	ld (0c1adh),a		;bb35   ; las naves enemigas que quedan
	ret			;bb38
arreglan_las_averias:
	ld a,(0d140h)		;bb39   ; vueltas para otro arreglo
	or a			;bb3c   ; ¿toca ya?
	jr z,un_arreglo		;bb3d
	dec a			;bb3f   ; una vuelta menos
	ld (0d140h),a		;bb40   ; vueltas para otro arreglo
	ret			;bb43
un_arreglo:
	call 0c019h		;bb44   ; gancho vacio: en C019h solo hay un RET
	ld a,(0c62fh)		;bb47   ; tres veces la dificultad
	ld (0d140h),a		;bb4a   ; vueltas para otro arreglo
	ld e,00bh		;bb4d   ; once aparatos
	ld hl,0c78ch		;bb4f   ; averia de cada escudo: lo que falta para arreglarlo
otro_aparato_2:
	ld a,(hl)			;bb52   ; averia de cada escudo: lo que falta para arreglarlo
	or a			;bb53
	jr z,el_aparato_siguiente		;bb54
	dec a			;bb56   ; un poco menos
	ld (hl),a			;bb57   ; averia de cada escudo: lo que falta para arreglarlo
el_aparato_siguiente:
	inc hl			;bb58
	dec e			;bb59
	jr nz,otro_aparato_2		;bb5a
	ld a,(0c792h)		;bb5c   ; averia del salto
	or a			;bb5f   ; ¿averiado?
	ret z			;bb60
	ld a,00ah		;bb61
	ld (0c707h),a		;bb63   ; la velocidad maxima de cada nave
	ret			;bb66

; ----------------------------------------------------------------------
; ===== EL FINAL =====
; ----------------------------------------------------------------------
has_perdido:
	call 0c011h		;bb67   ; gancho vacio: en C011h solo hay un RET
	ld a,003h		;bb6a   ; te han dado
	call toca_un_ruido		;bb6c   ; A, de 0 a 13
	call apaga_la_ventana		;bb6f   ; negra otra vez
	call borra_la_ventana		;bb72
	ld a,016h		;bb75   ; todo rojo
	ld bc,01800h		;bb77
	ld hl,02000h		;bb7a
	call rellena_la_VRAM		;bb7d   ; BC bytes, con A
	ld a,0f6h		;bb80
	call color_de_toda_la_ventana		;bb82
	ld de,00018h		;bb85
	ld hl,00001h		;bb88
	ld (0c634h),hl		;bb8b   ; cuantos puntos de ancho de mas
	dec hl			;bb8e
	ld (0c130h),hl		;bb8f   ; X del que mira; en el titulo, el grosor de la letra
	ld hl,00074h		;bb92
	ld iy,08261h		;bb95
	ld c,008h		;bb99   ; "STARSHIP"
	call escribe_en_grande		;bb9b   ; C letras, desde IY
	ld iy,0bce5h		;bb9e
	ld c,006h		;bba2   ; "RANGER"
	ld hl,0007ch		;bba4
	ld de,00028h		;bba7
	call escribe_en_grande		;bbaa   ; C letras, desde IY
	ld iy,0bcebh		;bbad
	ld c,009h		;bbb1   ; "DESTROYED"
	ld hl,00070h		;bbb3
	ld de,00038h		;bbb6
	call escribe_en_grande		;bbb9   ; C letras, desde IY
	ld iy,0bcf4h		;bbbc
	ld c,009h		;bbc0   ; "IN ACTION"
	ld hl,00070h		;bbc2
	ld de,00048h		;bbc5
	call escribe_en_grande		;bbc8   ; C letras, desde IY
	call cuenta_los_puntos		;bbcb   ; en HL
	ld d,00ah		;bbce
	call cien_por_combate		;bbd0
	jp escribe_los_puntos		;bbd3
mision_cumplida:
	call 0c015h		;bbd6   ; gancho vacio: en C015h solo hay un RET
	call borra_la_ventana		;bbd9
	call apaga_la_ventana		;bbdc   ; negra otra vez
	ld a,0fdh		;bbdf   ; magenta
	call color_de_toda_la_ventana		;bbe1
	ld iy,0bcfdh		;bbe4
	ld de,00030h		;bbe8
	ld c,00fh		;bbeb   ; "CONGRATULATIONS"
	ld hl,00001h		;bbed
	ld (0c634h),hl		;bbf0   ; cuantos puntos de ancho de mas
	dec hl			;bbf3
	ld (0c130h),hl		;bbf4   ; X del que mira; en el titulo, el grosor de la letra
	ld hl,00058h		;bbf7
	call escribe_en_grande		;bbfa   ; C letras, desde IY
	ld iy,0bd0ch		;bbfd
	ld hl,00050h		;bc01
	ld de,00040h		;bc04
	ld c,011h		;bc07   ; "MISSION COMPLETED"
	call escribe_en_grande		;bc09   ; C letras, desde IY
	call cuenta_los_puntos		;bc0c   ; en HL
	ld de,02710h		;bc0f   ; diez mil de regalo
	add hl,de			;bc12
	jp escribe_los_puntos		;bc13
cuenta_los_puntos:
	ld a,(0c631h)		;bc16   ; ocho veces la dificultad
	add a,a			;bc19   ; por 2
	ld b,a			;bc1a
	ld a,(0d014h)		;bc1b   ; las veces que has repostado
	cp b			;bc1e
	jr c,sin_pasarse_2		;bc1f
	ld a,b			;bc21
sin_pasarse_2:
	sub b			;bc22
	neg		;bc23   ; cambia de signo
	ld b,a			;bc25
	ld de,00032h		;bc26   ; 50 por cada visita a la base, a partir de cierto numero
	call multiplica_por_8_bits		;bc29   ; DE por B, en HL
	ld de,07000h		;bc2c   ; se empieza con 28.672
	ex de,hl			;bc2f
	or a			;bc30   ; sin acarreo, para restar
	sbc hl,de		;bc31   ; 50 por cada vez que pasaste de las previstas
	ld de,(0d010h)		;bc33   ; los torpedos gastados
	or a			;bc37   ; sin acarreo, para restar
	sbc hl,de		;bc38   ; uno por cada torpedo
	push hl			;bc3a
	ld de,(0d012h)		;bc3b   ; las bombas gastadas
	ld b,019h		;bc3f   ; 25 por cada bomba
	call multiplica_por_8_bits		;bc41   ; DE por B, en HL
	ex de,hl			;bc44
	pop hl			;bc45
	or a			;bc46   ; sin acarreo, para restar
	sbc hl,de		;bc47
	push hl			;bc49
	ld de,007d0h		;bc4a   ; 2.000 por dificultad
	ld a,(0c62dh)		;bc4d   ; la dificultad, de 1 a 5
	ld b,a			;bc50
	call multiplica_por_8_bits		;bc51   ; DE por B, en HL
	pop de			;bc54
	add hl,de			;bc55
	push hl			;bc56
	ld de,(0d00eh)		;bc57   ; las averias que has tenido
	ld b,00ch		;bc5b   ; 12 por cada averia
	call multiplica_por_8_bits		;bc5d   ; DE por B, en HL
	ex de,hl			;bc60
	pop hl			;bc61
	or a			;bc62   ; sin acarreo, para restar
	sbc hl,de		;bc63
	ld de,(0d016h)		;bc65   ; el tiempo de la mision, en vueltas del juego
	ld a,027h		;bc69
	cp d			;bc6b
	jr nc,y_el_tiempo		;bc6c
	ld de,02710h		;bc6e   ; 10.000 como mucho
y_el_tiempo:
	or a			;bc71   ; sin acarreo, para restar
	sbc hl,de		;bc72
	ret			;bc74
cien_por_combate:
	push ix		;bc75
	ld a,(0c1afh)		;bc77   ; los combates ganados
	ld b,a			;bc7a
	ld de,00064h		;bc7b
	call multiplica_por_8_bits		;bc7e   ; DE por B, en HL
	pop de			;bc81
	add hl,de			;bc82
	ret			;bc83
escribe_los_puntos:
	ex de,hl			;bc84
	push de			;bc85
	call cinco_cifras		;bc86   ; en letras
	ld iy,0d020h		;bc89   ; para montar letreros
	ld c,005h		;bc8d
	ld hl,000a0h		;bc8f
	ld de,00064h		;bc92
	call escribe_en_grande		;bc95   ; C letras, desde IY
	ld iy,0bd22h		;bc98
	ld hl,00060h		;bc9c
	ld c,007h		;bc9f   ; "RATING:"
	ld de,00064h		;bca1
	call escribe_en_grande		;bca4   ; C letras, desde IY
	pop hl			;bca7
	ld de,(0c101h)		;bca8   ; el record
	ld a,h			;bcac
	cp d			;bcad
	jr c,y_el_record		;bcae
	jr nz,es_un_record		;bcb0
	ld a,l			;bcb2
	cp e			;bcb3
	jr c,y_el_record		;bcb4
es_un_record:
	ld (0c101h),hl		;bcb6   ; el record
	ex de,hl			;bcb9
y_el_record:
	call cinco_cifras		;bcba   ; en letras
	ld iy,0d020h		;bcbd   ; para montar letreros
	ld c,005h		;bcc1
	ld hl,000b4h		;bcc3
	ld de,00058h		;bcc6
	call escribe_en_grande		;bcc9   ; C letras, desde IY
	ld iy,0bd1dh		;bccc
	ld hl,0004ch		;bcd0
	ld c,00ch		;bcd3   ; "HIGH RATING:"
	ld de,00058h		;bcd5
	call escribe_en_grande		;bcd8   ; C letras, desde IY
	ld a,00dh		;bcdb   ; silencio
	call toca_un_ruido		;bcdd   ; A, de 0 a 13
hasta_que_pulsen_DEL:
	call 0c01dh		;bce0   ; gancho vacio: en C01Dh solo hay un RET
	jr hasta_que_pulsen_DEL		;bce3

; ----------------------------------------------------------------------
; DATOS letreros_del_final: "RANGER DESTROYED IN ACTION", "CONGRATULATIONS",
;   "MISSION COMPLETED"
;   0xbce5..0xbd1d  (56 bytes)
DATA_letreros_del_final:
	defb 052h,041h,04eh,047h,045h,052h,044h,045h,053h,054h,052h,04fh,059h,045h,044h,049h	; bce5  RANGERDESTROYEDI
	defb 04eh,020h,041h,043h,054h,049h,04fh,04eh,043h,04fh,04eh,047h,052h,041h,054h,055h	; bcf5  N ACTIONCONGRATU
	defb 04ch,041h,054h,049h,04fh,04eh,053h,04dh,049h,053h,053h,049h,04fh,04eh,020h,043h	; bd05  LATIONSMISSION C
	defb 04fh,04dh,050h,04ch,045h,054h,045h,044h	; bd15  OMPLETED

; ----------------------------------------------------------------------
; DATOS letreros_de_la_puntuacion: "HIGH RATING:"
;   0xbd1d..0xbd29  (12 bytes)
DATA_letreros_de_la_puntuacion:
	defb 048h,049h,047h,048h,020h,052h,041h,054h,049h,04eh,047h,03ah	; bd1d  HIGH RATING:

; ======================================================================
; CODIGO 0xbd29..0xbdd9  (176 bytes)
; ======================================================================


borra_la_ventana:
	call 00069h		;bd29   ; BIOS CLRSPR - Initialises all sprites
quita_los_sprites:
	ld hl,0000ah		;bd2c
otro_sprite_fuera:
	push hl			;bd2f
	call quita_un_sprite		;bd30   ; el de HL
	pop hl			;bd33
	dec l			;bd34
	jr nz,otro_sprite_fuera		;bd35
	call quita_un_sprite		;bd37   ; el de HL
	ret			;bd3a
color_de_toda_la_ventana:
	ld hl,02140h		;bd3b
	ld d,00dh		;bd3e
	ld c,015h		;bd40
	call pinta_un_cuadro_de_color		;bd42   ; C columnas de ancho, D filas
	ld a,000h		;bd45
	ld hl,00140h		;bd47
	ld d,00dh		;bd4a
	ld c,015h		;bd4c
	call pinta_un_cuadro_de_color		;bd4e   ; C columnas de ancho, D filas
	ret			;bd51
monta_las_tablas_de_senos:		; Con un cuarto de vuelta, las otras tres
	ld d,000h		;bd52
	ld c,000h		;bd54
	ld hl,0c2d4h		;bd56   ; la tabla de senos
	call un_cuarto_de_vuelta		;bd59   ; C, con signo; D, al reves
	ld d,0ffh		;bd5c
	call un_cuarto_de_vuelta		;bd5e   ; C, con signo; D, al reves
	ld d,000h		;bd61
	ld c,0ffh		;bd63
	call un_cuarto_de_vuelta		;bd65   ; C, con signo; D, al reves
	ld d,0ffh		;bd68
	call un_cuarto_de_vuelta		;bd6a   ; C, con signo; D, al reves
	ld hl,0c3d4h		;bd6d   ; la tabla de cosenos
	ld d,0ffh		;bd70
	ld c,000h		;bd72
	call un_cuarto_de_vuelta		;bd74   ; C, con signo; D, al reves
	ld c,0ffh		;bd77
	ld d,000h		;bd79
	call un_cuarto_de_vuelta		;bd7b   ; C, con signo; D, al reves
	ld d,0ffh		;bd7e
	call un_cuarto_de_vuelta		;bd80   ; C, con signo; D, al reves
	ld c,000h		;bd83
	ld d,000h		;bd85
	call un_cuarto_de_vuelta		;bd87   ; C, con signo; D, al reves
	ret			;bd8a
un_cuarto_de_vuelta:		; C, con signo; D, al reves
	ld e,040h		;bd8b
	ld a,d			;bd8d   ; en que sentido
	or a			;bd8e
	jr z,al_derecho		;bd8f
	ld ix,0a296h		;bd91
	jr otro_grado_2		;bd95
al_derecho:
	ld ix,0a257h		;bd97
otro_grado_2:
	ld a,(ix+000h)		;bd9b   ; un grado de la tabla
	ld b,a			;bd9e
	ld a,c			;bd9f
	or a			;bda0
	ld a,b			;bda1
	jr z,apuntalo_4		;bda2
	neg		;bda4   ; cambia de signo
apuntalo_4:
	ld (hl),a			;bda6   ; a la tabla
	ld a,d			;bda7   ; hacia delante o hacia atras
	or a			;bda8
	jr z,adelante		;bda9
	dec ix		;bdab
	jr el_grado_siguiente		;bdad
adelante:
	inc ix		;bdaf
el_grado_siguiente:
	inc hl			;bdb1
	dec e			;bdb2
	jr nz,otro_grado_2		;bdb3
	ret			;bdb5
salto_sin_usar:
	jp mision_cumplida		;bdb6

; ----------------------------------------------------------------------
; ===== EL SONIDO =====
; ----------------------------------------------------------------------
prepara_el_sonido:
	call 0c049h		;bdb9   ; gancho vacio: en C049h solo hay un RET
	ld hl,0bdd9h		;bdbc
	ld b,005h		;bdbf   ; cinco registros
otro_registro:
	ld e,(hl)			;bdc1
	ld a,005h		;bdc2
	add a,b			;bdc4
	call al_chip_de_sonido		;bdc5   ; A, el registro; E, el valor
	inc hl			;bdc8
	djnz otro_registro		;bdc9
	ld hl,0eb46h		;bdcb   ; la voz A: que suena, cuenta, cada cuanto y su rutina
	ld de,0eb47h		;bdce   ; la voz A: que suena, cuenta, cada cuanto y su rutina
	ld bc,00011h		;bdd1
	xor a			;bdd4
	ld (hl),a			;bdd5   ; la voz A: que suena, cuenta, cada cuanto y su rutina
	ldir		;bdd6   ; 17 bytes
	ret			;bdd8

; ----------------------------------------------------------------------
; DATOS registros_del_sonido: Del 10 al 6, al reves
;   0xbdd9..0xbdde  (5 bytes)
DATA_registros_del_sonido:
	defb 00ah,00ah,010h,0d0h,003h	; bdd9

; ======================================================================
; CODIGO 0xbdde..0xbe18  (58 bytes)
; ======================================================================


toca_un_ruido:		; A, de 0 a 13
	call 0c04dh		;bdde   ; gancho vacio: en C04Dh solo hay un RET
	di			;bde1
	push hl			;bde2
	push de			;bde3
	push bc			;bde4
	push af			;bde5
	cp 00eh		;bde6
	jr nc,no_hay_tal		;bde8
	ld c,a			;bdea
	add a,a			;bdeb   ; por 4
	add a,a			;bdec
	add a,c			;bded
	ld c,a			;bdee
	ld b,000h		;bdef
	ld hl,0be18h		;bdf1
	add hl,bc			;bdf4   ; el que toca
	ld a,(hl)			;bdf5
	inc hl			;bdf6
	cp 001h		;bdf7
	ld de,0eb46h		;bdf9   ; la voz A: que suena, cuenta, cada cuanto y su rutina
	jr c,apuntalo_en_su_voz		;bdfc
	ld de,0eb4ch		;bdfe   ; la voz B
	jr z,apuntalo_en_su_voz		;be01
	ld de,0eb52h		;be03   ; la voz C
apuntalo_en_su_voz:
	ldi		;be06   ; los caracteres, de uno en uno
	ld a,001h		;be08
	ld (de),a			;be0a
	inc de			;be0b
	ldi		;be0c   ; los caracteres, de uno en uno
	ldi		;be0e
	ldi		;be10
no_hay_tal:
	pop af			;be12   ; no hay tal ruido
	pop bc			;be13
	pop de			;be14
	pop hl			;be15
	ei			;be16
	ret			;be17

; ----------------------------------------------------------------------
; DATOS catorce_ruidos: De cinco en cinco: voz, duracion, cada cuanto y su
;   rutina
;   0xbe18..0xbe5e  (70 bytes)
DATA_catorce_ruidos:
	defb 002h,0ffh,001h,0eah,0beh,000h,001h,001h,0b9h,0beh,000h,001h,001h,0beh,0beh,000h	; be18  ................
	defb 001h,001h,0c3h,0beh,000h,001h,001h,0c8h,0beh,001h,05fh,002h,034h,0bfh,001h,01fh	; be28  .........._.4...
	defb 001h,04dh,0bfh,002h,030h,001h,066h,0bfh,002h,09eh,001h,0f8h,0beh,002h,01fh,001h	; be38  .M..0.f.........
	defb 092h,0bfh,002h,0ffh,001h,0e7h,0beh,002h,020h,001h,0b3h,0bfh,002h,0ffh,001h,0e7h	; be48  ........ .......
	defb 0beh,000h,001h,001h,0a2h,0beh	; be58

; ======================================================================
; CODIGO 0xbe5e..0xbee0  (130 bytes)
; ======================================================================


sonido_de_cada_cuadro:
	call 0c051h		;be5e   ; gancho vacio: en C051h solo hay un RET
	di			;be61
	push hl			;be62
	push de			;be63
	push bc			;be64
	push af			;be65
	ld hl,0eb46h		;be66   ; la voz A: que suena, cuenta, cada cuanto y su rutina
	call una_voz		;be69
	ld hl,0eb4ch		;be6c   ; la voz B
	call una_voz		;be6f
	ld hl,0eb52h		;be72   ; la voz C
	call una_voz		;be75
	ld e,0d0h		;be78
	ld a,007h		;be7a
	call al_chip_de_sonido		;be7c   ; A, el registro; E, el valor
	pop af			;be7f
	pop bc			;be80
	pop de			;be81
	pop hl			;be82
	ret			;be83
una_voz:
	ld a,(hl)			;be84   ; que suena
	ld c,a			;be85
	and a			;be86
	ret z			;be87
	inc hl			;be88
	ld a,(hl)			;be89
	dec a			;be8a   ; todavia no le toca
	ld (hl),a			;be8b
	ret nz			;be8c
	inc hl			;be8d
	ld b,(hl)			;be8e   ; cada cuanto
	dec hl			;be8f
	ld (hl),b			;be90
	dec hl			;be91
	ld a,c			;be92
	cp 0ffh		;be93
	jr z,sigue_sonando		;be95
	dec a			;be97
sigue_sonando:
	ld (hl),a			;be98
	inc hl			;be99
	inc hl			;be9a
	inc hl			;be9b
	ld e,(hl)			;be9c   ; su rutina
	inc hl			;be9d
	ld h,(hl)			;be9e
	ld l,e			;be9f
	and a			;bea0
	jp (hl)			;bea1
silencio:
	ld b,003h		;bea2   ; tres voces
	ld e,000h		;bea4
otra_voz_callada:
	ld a,007h		;bea6
	add a,b			;bea8
	call al_chip_de_sonido		;bea9   ; A, el registro; E, el valor
	djnz otra_voz_callada		;beac
	xor a			;beae
	ld (0eb46h),a		;beaf   ; la voz A: que suena, cuenta, cada cuanto y su rutina
	ld (0eb4ch),a		;beb2   ; la voz B
	ld (0eb52h),a		;beb5   ; la voz C
	ret			;beb8
aviso_1:
	ld hl,0bfdfh		;beb9
	jr toca_un_aviso		;bebc
aviso_2:
	ld hl,0bfe3h		;bebe
	jr toca_un_aviso		;bec1
aviso_3:
	ld hl,0bfe7h		;bec3
	jr toca_un_aviso		;bec6
aviso_4:
	ld hl,0bfebh		;bec8
toca_un_aviso:
	ld de,0bfdbh		;becb
	ld b,004h		;bece
otro_registro_2:
	ld a,(de)			;bed0
	inc de			;bed1
	ld c,e			;bed2
	ld e,(hl)			;bed3
	inc hl			;bed4
	call al_chip_de_sonido		;bed5   ; A, el registro; E, el valor
	ld e,c			;bed8
	djnz otro_registro_2		;bed9
	ld hl,0bee0h		;bedb
	jr $+71		;bede

; ----------------------------------------------------------------------
; DATOS envolvente_del_aviso
;   0xbee0..0xbee7  (7 bytes)
DATA_envolvente_del_aviso:
	defb 003h,010h,008h,000h,00bh,000h,00dh	; bee0

; ======================================================================
; CODIGO 0xbee7..0xbf31  (74 bytes)
; ======================================================================


silencio_y_motor:
	call silencio		;bee7
ruido_del_motor:		; Mas grave, cuanto mas despacio
	ld a,(0c636h)		;beea   ; tu velocidad
	ld e,a			;beed
	ld a,00ah		;beee
	call al_chip_de_sonido		;bef0   ; A, el registro; E, el valor
	ld a,01ah		;bef3
	jp menos_E		;bef5
explosion_sin_usar:		; El ruido 8: no lo pide nadie
	jp z,se_acabo		;bef8
	cp 0fdh		;befb
	jr z,empieza_la_explosion		;befd
	rrca			;beff
	rrca			;bf00
	rrca			;bf01
	rrca			;bf02
	and 00fh		;bf03
	neg		;bf05   ; cambia de signo
	add a,010h		;bf07
	ld e,a			;bf09
	ld a,00ah		;bf0a
	call al_chip_de_sonido		;bf0c   ; A, el registro; E, el valor
	ld hl,(0eb5fh)		;bf0f   ; por que byte va el ruido de la explosion
	ld e,(hl)			;bf12
	inc hl			;bf13
	ld (0eb5fh),hl		;bf14   ; por que byte va el ruido de la explosion
	ld a,004h		;bf17
	jp al_chip_de_sonido		;bf19
empieza_la_explosion:
	ld hl,0be5eh		;bf1c
	ld (0eb5fh),hl		;bf1f   ; por que byte va el ruido de la explosion
	ld hl,0bf31h		;bf22
escribe_registros:
	ld b,(hl)			;bf25
	inc hl			;bf26
otro_registro_3:
	ld e,(hl)			;bf27
	inc hl			;bf28
	ld a,(hl)			;bf29
	inc hl			;bf2a
	call al_chip_de_sonido		;bf2b   ; A, el registro; E, el valor
	djnz otro_registro_3		;bf2e
	ret			;bf30

; ----------------------------------------------------------------------
; DATOS ajuste_de_un_ruido
;   0xbf31..0xbf34  (3 bytes)
DATA_ajuste_de_un_ruido:
	defb 001h,000h,005h	; bf31

; ======================================================================
; CODIGO 0xbf34..0xbf48  (20 bytes)
; ======================================================================


golpe_en_el_escudo:
	and 01fh		;bf34
	cp 010h		;bf36
	ld e,00ah		;bf38
	jr nc,con_ese_volumen		;bf3a
	ld e,000h		;bf3c
con_ese_volumen:
	ld a,009h		;bf3e
	call al_chip_de_sonido		;bf40   ; A, el registro; E, el valor
	ld hl,0bf48h		;bf43
	jr $-33		;bf46

; ----------------------------------------------------------------------
; DATOS ajuste_de_un_ruido_2
;   0xbf48..0xbf4d  (5 bytes)
DATA_ajuste_de_un_ruido_2:
	defb 002h,020h,002h,000h,003h	; bf48

; ======================================================================
; CODIGO 0xbf4d..0xbfaa  (93 bytes)
; ======================================================================


rayo:
	ld a,c			;bf4d
	cp 01fh		;bf4e
	jr nz,con_ese_tono		;bf50
	xor a			;bf52
con_ese_tono:
	push af			;bf53
	ld e,a			;bf54
	ld a,040h		;bf55
	sub e			;bf57
	ld e,a			;bf58
	ld a,002h		;bf59
	call al_chip_de_sonido		;bf5b   ; A, el registro; E, el valor
	pop af			;bf5e
	srl a		;bf5f   ; entre 2
	ld e,a			;bf61
	ld a,009h		;bf62
	jr al_chip_de_sonido		;bf64
torpedo:
	jr nz,baja		;bf66
se_acabo:
	xor a			;bf68
	jp toca_un_ruido		;bf69   ; A, de 0 a 13
baja:
	cp 020h		;bf6c
	jr nc,sube		;bf6e
	rrca			;bf70
	and 00fh		;bf71
	ld e,a			;bf73
con_ese_volumen_2:
	ld a,00ah		;bf74
	call al_chip_de_sonido		;bf76   ; A, el registro; E, el valor
	srl e		;bf79   ; entre 2
	ld a,020h		;bf7b
menos_E:
	sub e			;bf7d
a_ese_tono:
	ld e,a			;bf7e
	ld a,004h		;bf7f   ; tono de la voz C, parte fina
al_chip_de_sonido:
	call 00093h		;bf81   ; BIOS WRTPSG - Writes data to PSG-register
	di			;bf84
	ret			;bf85
sube:
	sub 020h		;bf86
	rrca			;bf88
	and 00fh		;bf89
	ld e,a			;bf8b
	ld a,009h		;bf8c
	sub e			;bf8e   ; cada vez mas fuerte
	ld e,a			;bf8f
	jr con_ese_volumen_2		;bf90
cargando:
	jr nz,otro_tono		;bf92
	ld a,01fh		;bf94
	ld (0eb52h),a		;bf96   ; la voz C
otro_tono:
	ld a,c			;bf99
	add a,020h		;bf9a
	call a_ese_tono		;bf9c
	dec e			;bf9f
	ld a,002h		;bfa0
	call al_chip_de_sonido		;bfa2   ; A, el registro; E, el valor
	ld hl,0bfaah		;bfa5
	jr $+38		;bfa8

; ----------------------------------------------------------------------
; DATOS ajuste_de_un_ruido_3
;   0xbfaa..0xbfb3  (9 bytes)
DATA_ajuste_de_un_ruido_3:
	defb 004h,000h,005h,000h,003h,00ch,009h,00ch,00ah	; bfaa  .........

; ======================================================================
; CODIGO 0xbfb3..0xbfd1  (30 bytes)
; ======================================================================


arreglando:
	jr nz,bajando		;bfb3
	ld a,020h		;bfb5
	ld (0eb52h),a		;bfb7   ; la voz C
bajando:
	cp 010h		;bfba
	ld hl,0bfd6h		;bfbc
	jr c,ponlo_4		;bfbf
	sub 010h		;bfc1
	and 00fh		;bfc3
	ld e,a			;bfc5
	ld a,00ah		;bfc6
	call al_chip_de_sonido		;bfc8   ; A, el registro; E, el valor
	ld hl,0bfd1h		;bfcb
ponlo_4:
	jp escribe_registros		;bfce

; ----------------------------------------------------------------------
; DATOS ajuste_de_un_ruido_4
;   0xbfd1..0xbfdb  (10 bytes)
DATA_ajuste_de_un_ruido_4:
	defb 002h,020h,004h,000h,005h,002h,000h,004h,000h,005h	; bfd1  . ........

; ----------------------------------------------------------------------
; DATOS tonos_de_los_cuatro_avisos
;   0xbfdb..0xbfef  (20 bytes)
DATA_tonos_de_los_cuatro_avisos:
	defb 000h,001h,006h,00ch,00ch,000h,001h,008h,00ch,008h,008h,040h,000h,00fh,01fh,0ffh	; bfdb  ...........@....
	defb 008h,000h,004h,020h	; bfeb

; ----------------------------------------------------------------------
; DATOS relleno: Ceros
;   0xbfef..0xc000  (17 bytes)
DATA_relleno:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfef  ................
	defb 000h	; bfff
