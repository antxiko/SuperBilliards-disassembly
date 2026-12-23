# El programa en BASIC

El cartucho no arranca un juego: arranca un **programa en BASIC**. El MSX lo encuentra al encender y lo ejecuta como si alguien lo hubiera escrito y hubiera puesto RUN. Son 63 líneas y ocupan 2.736 bytes, la tercera parte de la ROM.

Lo que el BASIC no puede hacer deprisa lo hacen catorce órdenes nuevas en código máquina: las que empiezan por `_`. Están en [LAS ÓRDENES NUEVAS](LAS-ORDENES.html).

<style>pre{white-space:pre-wrap;overflow-wrap:anywhere;color:var(--oro);margin:1.6rem 0 .3rem}pre code{white-space:pre-wrap}</style>

Este es el programa entero, tal como sale de la ROM (`tools/basic.py`), con lo que hace cada línea.

    100 CLEAR 300,&HE7FF:ON STOP GOSUB 120:ON ERROR GOTO 720:DEFINT A-Y:DIM X,Y,JY(1),B(6),ZC(1):DEF FNV$(X)=MID$(STR$(X),2):_SYSI:FR=120:NS=20:SW=1000:LP=30:TI$="SUPER BILLIARDS":PLAY "V9":WIDTH 31:KEY OFF:LOCATE 13,23:PRINT "(C)1983 HAL Japan";

Lo que solo se hace una vez: aparta memoria para la parte en código máquina, CTRL+STOP lleva a la línea 120 y un error a la 720. Todas las variables son enteras menos Z y ZC (los puntos). El rozamiento, los tiros, los puntos para ganar y la tronera de la suerte, como vienen de fábrica.

    110 D=-1:GM=0:NT=0:DZ=0:LOCATE 1,22:PRINT "Hit [space] or [trigger]":GOTO 310

La demostración: D vale -1 y no hay tiros. El título, en la mesa.

    120 JY(0)=0:RETURN 130

CTRL+STOP: el jugador 1 se queda con el teclado, y al menú.

    130 _SOFF:_POCKET(0):_SCRI:T$=STRING$(6,28):Q$=CHR$(9):W$=Q$+STRING$(3,29):LOCATE 1,22:PRINT SPC(25):LOCATE 4,3:PRINT TI$:PRINT:PRINT T$"PLAY GAME":PRINT:PRINT T$"Friction"Q$W$FR:PRINT T$T$"(0-128)":PRINT T$"No. of shots"W$NS:PRINT T$T$"(9-99)"

El menú: la mesa vacía y los valores que hay.

    140 PRINT T$"Score to win"W$SW:PRINT T$T$"(10-9999)":PRINT T$"Lucky Pocket"W$LP:PRINT T$T$"(0-100)":PRINT T$"Place cueball"W$;-QS:PRINT T$T$"(0-1)":ERASE ZC:DIM ZC(1):MC=0:MN=1

El resto del menú. Pone a cero los puntos, y el cursor en PLAY GAME.

    150 LOCATE 5,2*MN+3:PRINT ">"CHR$(29);:_JOY(JY(0);X):IF X THEN MC=0:PRINT " ":IF X=1 THEN MN=(MN+4) MOD 6+1 ELSE IF X>1 THEN MN=MN MOD 6+1

El cursor. Arriba (1) va a la de antes; cualquier otra dirección, a la siguiente. Son seis y da la vuelta.

    160 _TRIG(JY(0);X):IF X THEN 180

Pulsado: a lo elegido.

    170 IF MC>500 THEN 110 ELSE MC=MC+1:Z=RND(1):GOTO 150

Tras 500 vueltas sin tocar nada, la demostración. Mientras espera, gasta números al azar.

    180 IF MN>1 THEN 240

Del 2 al 6 son valores que se cambian.

    190 LOCATE 16,5:PRINT GM+1:_JOY(JY(0);X):IF X THEN GM=1-GM

PLAY GAME: cualquier dirección cambia entre uno y dos jugadores.

    200 _TRIG(JY(0);X):IF NOT X THEN 190

Hasta que se pulsa.

    210 IF GM=0 THEN 230 ELSE FOR I=0 TO 999:NEXT:LOCATE 5,5:PRINT "Player2,Hit trigger"

Con dos, el segundo tiene que decir con qué juega.

    220 FOR I=0 TO 3:_TRIG(I;X):IF X THEN JY(1)=I ELSE NEXT:GOTO 220

El que pulse: 0 el teclado, 1 y 2 los mandos, 3 el trackball del puerto 2.

    230 NT=NS:LV=1:D=0:PL=0:LOCATE 0,20:PRINT SPC(90):GOTO 310

Empieza la partida: nivel 1.

    240 IF INKEY$<>"" THEN 240 ELSE LOCATE 1,22:LINE INPUT "Set value_";V$:V=VAL(V$):ON MN-1 GOSUB 260,270,280,290,300

Un valor nuevo, escrito con el teclado.

    250 GOTO 130

Y otra vez el menú.

    260 IF V<0 OR V>128 THEN BEEP:RETURN ELSE FR=V:RETURN

El rozamiento, de 0 a 128. Si no vale, un pitido.

    270 IF V<9 OR V>99 THEN BEEP:RETURN ELSE NS=V:RETURN

Los tiros, de 9 a 99.

    280 IF V<10 OR V>9999 THEN BEEP:RETURN ELSE SW=V:RETURN

Los puntos para ganar, de 10 a 9.999. Solo cuentan con dos jugadores.

    290 IF V<0 OR V>100 THEN BEEP:RETURN ELSE LP=V:RETURN

Cada cuánto sale la tronera de la suerte, de 0 a 100.

    300 IF V<0 OR V>1 THEN BEEP:RETURN ELSE QS=-V:RETURN

Si la blanca la pone el jugador (1) o el azar (0).

    310 CT=NT:PQ=-1:_FIELDI:IF D THEN LOCATE 7,5:PRINT TI$:LOCATE 8,13:PRINT "by S.Matsuoka":LOCATE 11,14:PRINT "M.Kanai":LOCATE 11,15:PRINT "S.Iwata"

Una mesa nueva, con las seis bolas. En la demostración, el título y los nombres.

    320 IF NOT D THEN GOSUB 640:_POCKET(0):GOSUB 690:IF GM=0 AND CT<1 THEN 630

Cada tiro empieza aquí: los puntos, y sin tronera de la suerte. Con un jugador y sin tiros, se acaba.

    330 X=-1:IF PQ THEN IF QS=0 OR D THEN _PLACEQ(RND(1)*48+179,RND(1)*110+61;X) ELSE M$="Place cueball":GOSUB 680:_PLACEQ(0,JY(PL);X):IF NOT X THEN GOSUB 710

Si hay que poner la blanca: al azar en su zona, o donde diga el jugador.

    340 IF NOT X THEN 330

Encima de otra no vale: otra vez.

    350 IF RND(1)*100>LP THEN SP=7 ELSE SP=1+RND(1)*6:_POCKET(SP)

La tronera de la suerte: LP veces de cada cien, una de las seis. Con 7 no hay ninguna.

    360 IF NOT D THEN M$="Set target":GOSUB 680

A apuntar.

    370 _TARGET(JY(PL),D;X,Y):Z=SQR(X*X+Y*Y):IF Z=0 THEN GOSUB 710:GOTO 370

La mira. Z es lo lejos que está de la blanca; justo encima no vale.

    380 IF NOT D THEN M$="Set strength":GOSUB 680

La fuerza.

    390 _STRSET(JY(PL),D;S):X=X/Z*S:Y=Y/Z*S

El mismo rumbo, con esa fuerza.

    400 IF NOT D THEN M$="Shoot!":GOSUB 680
    410 _SHOT(X,Y,FR,D;B(0),JY(PL))

El tiro. B(0) a B(6) dicen dónde ha acabado cada bola.

    420 IF D AND(JY(0)<4) THEN:GOTO 130

En la demostración, si alguien ha pulsado, al menú; y ese será el mando del jugador 1.

    430 PQ=0:OK=-1:CT=CT-1:GOSUB 690:IF B(0)>6 THEN 460

Un tiro menos. Si la blanca sigue en la mesa (255), a contar.

    440 OK=0:PQ=-1:CT=CT-1:_SCRTCH:IF NOT D THEN M$="Scratch":GOSUB 680

Se ha colado la blanca: otro tiro menos, las que han caído vuelven y no hay puntos.

    450 BO=0:GOTO 520
    460 SM=0:SS=0:BO=0:FOR I=1 TO 6:IF B(I) AND(B(I)<7) THEN SM=SM+1:SS=SS+I

SM, cuántas han caído; SS, la suma de sus números.

    470 IF B(I)=SP THEN BO=200

Una en la tronera de la suerte: 200.

    480 NEXT:IF SM=0 THEN OK=0:GOTO 510

Ninguna: se pierde el turno.

    490 IF D THEN 540 ELSE LOCATE 1,20:PRINT "score":S=SM*SS*10:LOCATE 1,21:PRINT FNV$(SS*10)"x"FNV$(SM)"x"FNV$(LV);:IF BO THEN PRINT "+"FNV$(BO*LV)

Los puntos: 10 por la suma por cuántas, y por el nivel.

    500 FOR I=10 TO S+BO STEP 10:PLAY "M999S0O7C16M1":NEXT:ZC(PL)=ZC(PL)+S*LV+BO

Una nota por cada diez puntos. El premio se suma sin multiplicarlo por el nivel, aunque la línea 490 lo enseña multiplicado.

    510 IF SM=0 THEN 530
    520 FOR I=0 TO 2000+BO*10:NEXT

Una espera, más larga con premio.

    530 IF GM=1 THEN 610

Con dos jugadores, a ver a quién le toca.

    540 IF D THEN DZ=DZ+1:IF DZ>100 THEN JY(0)=JY:GOTO 130

La demostración se cansa a los 100 tiros.

    550 _CLRBL(;X):IF X THEN 320 ELSE IF GM=0 THEN GOSUB 570

¿Quedan bolas? Otro tiro. Si no, con un jugador, el premio.

    560 FOR I=0 TO 3000:NEXT:GOTO 310

Y una mesa nueva.

    570 FOR I=0 TO 999:NEXT:IF CT=0 THEN 590

Sin tiros de sobra no hay premio.

    580 IF NOT D THEN M$="Bonus "+FNV$(50*CT):GOSUB 680:FOR I=CT-1 TO 0 STEP -1:PLAY "M999S0O8C64M1":LOCATE 23,19:PRINT I:ZC(PL)=ZC(PL)+50:GOSUB 640:FOR J=0 TO 99:NEXT J,I

50 puntos por cada tiro que sobra.

    590 LV=LV+1-GM:IF NT>10 THEN NT=NT-1 ELSE IF NS<15 THEN NT=NS ELSE NT=15

El nivel siguiente, con un tiro menos hasta llegar a diez; y después, 15 (o los elegidos, si son menos).

    600 RETURN
    610 IF NOT OK THEN PL=1-PL

Si no ha metido ninguna, le toca al otro.

    620 IF ZC(PL)<SW THEN 550

Nadie ha llegado a los puntos: sigue.

    630 GOSUB 640:M$="*GAME OVER*":GOSUB 680:FOR I=0 TO 5000:NEXT:GOTO 130

Se acabó.

    640 IF CT<0 THEN CT=0
    650 LOCATE 15,20:IF GM=0 THEN PRINT " SCORE ="ZC(0):LOCATE 15,21:PRINT " LEVEL"LV ELSE PRINT " PLAYER1="ZC(0):LOCATE 15,21:PRINT " PLAYER2="ZC(1)

Los puntos y el nivel, o los puntos de los dos.

    660 IF GM=1 THEN LOCATE 15,20+PL:PRINT "*"

Un asterisco, al que le toca.

    670 RETURN
    680 LOCATE 1,21:PRINT M$SPC(14-LEN(M$)):LOCATE 1,20:PRINT SPC(5):RETURN

Escribe M$ abajo a la izquierda.

    690 IF NOT D THEN LOCATE 14,19:IF GM=1 THEN PRINT "TO WIN:"SW ELSE PRINT " SHOT ="CT

Los tiros que quedan, o los puntos para ganar.

    700 RETURN
    710 SOUND 7,190:PLAY "V9O2C16":RETURN

Eso no vale: un pitido grave.

    720 _RES

Cualquier error: reiniciar el ordenador.


## Cómo está guardado

El BASIC del MSX no guarda las palabras, sino un código por cada una: `PRINT` es un solo byte. Aquí hay un detalle más. Los GOTO y los GOSUB no llevan el número de la línea, sino **la dirección de memoria** donde está. El BASIC los cambia así la primera vez que pasa por cada uno, para no buscarla otra vez.

De esos hay 48. Solo dos llevan todavía el número, y los dos están en la línea 100: `ON STOP GOSUB 120` y `ON ERROR GOTO 720`. O sea que el programa se grabó en la ROM con todos los demás ya cambiados. Si fue porque alguien lo jugó entero antes, o porque lo hizo una herramienta, el cartucho no lo dice.

## Las variables

| | |
|---|---|
| D | -1 en la demostración |
| GM | 0 con un jugador, 1 con dos |
| PL | quién juega |
| JY(0), JY(1) | con qué juega cada uno: 0 el teclado, 1 y 2 los mandos, 3 el trackball |
| ZC(0), ZC(1) | los puntos |
| B(0) a B(6) | cómo ha quedado cada bola: 255 en la mesa, 1 a 6 la tronera, 0 caída antes |
| NT, CT | los tiros del nivel y los que quedan |
| LV | el nivel |
| SP | la tronera de la suerte |
| FR, NS, SW, LP, QS | los cinco valores del menú |
