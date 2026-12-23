# The BASIC program

The cartridge does not start a game: it starts a **BASIC program**. The MSX finds it when switched on and runs it as if someone had typed it in and entered RUN. It is 63 lines long and takes up 2,736 bytes, a third of the ROM.

What BASIC cannot do fast enough is done by fourteen new commands in machine code: the ones that start with `_`. They are in [THE NEW COMMANDS](THE-COMMANDS.html).

<style>pre{white-space:pre-wrap;overflow-wrap:anywhere;color:var(--oro);margin:1.6rem 0 .3rem}pre code{white-space:pre-wrap}</style>

This is the whole program, as it comes out of the ROM (`tools/basic.py`), with what each line does.

    100 CLEAR 300,&HE7FF:ON STOP GOSUB 120:ON ERROR GOTO 720:DEFINT A-Y:DIM X,Y,JY(1),B(6),ZC(1):DEF FNV$(X)=MID$(STR$(X),2):_SYSI:FR=120:NS=20:SW=1000:LP=30:TI$="SUPER BILLIARDS":PLAY "V9":WIDTH 31:KEY OFF:LOCATE 13,23:PRINT "(C)1983 HAL Japan";

What is only done once: sets memory aside for the machine code part, CTRL+STOP leads to line 120 and an error to 720. All variables are integers except Z and ZC (the score). Friction, shots, score to win and lucky pocket get their factory values.

    110 D=-1:GM=0:NT=0:DZ=0:LOCATE 1,22:PRINT "Hit [space] or [trigger]":GOTO 310

The demo: D is -1 and there are no shots. The title, on the table.

    120 JY(0)=0:RETURN 130

CTRL+STOP: player 1 goes back to the keyboard, and to the menu.

    130 _SOFF:_POCKET(0):_SCRI:T$=STRING$(6,28):Q$=CHR$(9):W$=Q$+STRING$(3,29):LOCATE 1,22:PRINT SPC(25):LOCATE 4,3:PRINT TI$:PRINT:PRINT T$"PLAY GAME":PRINT:PRINT T$"Friction"Q$W$FR:PRINT T$T$"(0-128)":PRINT T$"No. of shots"W$NS:PRINT T$T$"(9-99)"

The menu: the empty table and the current values.

    140 PRINT T$"Score to win"W$SW:PRINT T$T$"(10-9999)":PRINT T$"Lucky Pocket"W$LP:PRINT T$T$"(0-100)":PRINT T$"Place cueball"W$;-QS:PRINT T$T$"(0-1)":ERASE ZC:DIM ZC(1):MC=0:MN=1

The rest of the menu. Clears the scores and puts the cursor on PLAY GAME.

    150 LOCATE 5,2*MN+3:PRINT ">"CHR$(29);:_JOY(JY(0);X):IF X THEN MC=0:PRINT " ":IF X=1 THEN MN=(MN+4) MOD 6+1 ELSE IF X>1 THEN MN=MN MOD 6+1

The cursor. Up (1) goes to the previous one; any other direction, to the next. There are six and it wraps around.

    160 _TRIG(JY(0);X):IF X THEN 180

Pressed: off to the chosen one.

    170 IF MC>500 THEN 110 ELSE MC=MC+1:Z=RND(1):GOTO 150

After 500 loops with nothing touched, the demo. While it waits, it uses up random numbers.

    180 IF MN>1 THEN 240

From 2 to 6 they are values to change.

    190 LOCATE 16,5:PRINT GM+1:_JOY(JY(0);X):IF X THEN GM=1-GM

PLAY GAME: any direction switches between one and two players.

    200 _TRIG(JY(0);X):IF NOT X THEN 190

Until it is pressed.

    210 IF GM=0 THEN 230 ELSE FOR I=0 TO 999:NEXT:LOCATE 5,5:PRINT "Player2,Hit trigger"

With two, the second has to say what they play with.

    220 FOR I=0 TO 3:_TRIG(I;X):IF X THEN JY(1)=I ELSE NEXT:GOTO 220

Whichever is pressed: 0 the keyboard, 1 and 2 the joysticks, 3 the trackball in port 2.

    230 NT=NS:LV=1:D=0:PL=0:LOCATE 0,20:PRINT SPC(90):GOTO 310

The game starts: level 1.

    240 IF INKEY$<>"" THEN 240 ELSE LOCATE 1,22:LINE INPUT "Set value_";V$:V=VAL(V$):ON MN-1 GOSUB 260,270,280,290,300

A new value, typed on the keyboard.

    250 GOTO 130

And back to the menu.

    260 IF V<0 OR V>128 THEN BEEP:RETURN ELSE FR=V:RETURN

Friction, from 0 to 128. If it is not valid, a beep.

    270 IF V<9 OR V>99 THEN BEEP:RETURN ELSE NS=V:RETURN

Shots, from 9 to 99.

    280 IF V<10 OR V>9999 THEN BEEP:RETURN ELSE SW=V:RETURN

Score to win, from 10 to 9,999. It only counts with two players.

    290 IF V<0 OR V>100 THEN BEEP:RETURN ELSE LP=V:RETURN

How often the lucky pocket comes up, from 0 to 100.

    300 IF V<0 OR V>1 THEN BEEP:RETURN ELSE QS=-V:RETURN

Whether the player (1) or chance (0) places the cue ball.

    310 CT=NT:PQ=-1:_FIELDI:IF D THEN LOCATE 7,5:PRINT TI$:LOCATE 8,13:PRINT "by S.Matsuoka":LOCATE 11,14:PRINT "M.Kanai":LOCATE 11,15:PRINT "S.Iwata"

A new table, with the six balls. In the demo, the title and the names.

    320 IF NOT D THEN GOSUB 640:_POCKET(0):GOSUB 690:IF GM=0 AND CT<1 THEN 630

Every shot starts here: the score, and no lucky pocket. With one player and no shots left, it ends.

    330 X=-1:IF PQ THEN IF QS=0 OR D THEN _PLACEQ(RND(1)*48+179,RND(1)*110+61;X) ELSE M$="Place cueball":GOSUB 680:_PLACEQ(0,JY(PL);X):IF NOT X THEN GOSUB 710

If the cue ball has to be placed: at random in its area, or wherever the player says.

    340 IF NOT X THEN 330

On top of another one it is not valid: again.

    350 IF RND(1)*100>LP THEN SP=7 ELSE SP=1+RND(1)*6:_POCKET(SP)

The lucky pocket: LP times out of a hundred, one of the six. With 7 there is none.

    360 IF NOT D THEN M$="Set target":GOSUB 680

Time to aim.

    370 _TARGET(JY(PL),D;X,Y):Z=SQR(X*X+Y*Y):IF Z=0 THEN GOSUB 710:GOTO 370

The sight. Z is how far it is from the cue ball; right on top is not valid.

    380 IF NOT D THEN M$="Set strength":GOSUB 680

The strength.

    390 _STRSET(JY(PL),D;S):X=X/Z*S:Y=Y/Z*S

The same direction, with that strength.

    400 IF NOT D THEN M$="Shoot!":GOSUB 680
    410 _SHOT(X,Y,FR,D;B(0),JY(PL))

The shot. B(0) to B(6) say where each ball has ended up.

    420 IF D AND(JY(0)<4) THEN:GOTO 130

In the demo, if someone has pressed a button, to the menu; and that will be player 1's controller.

    430 PQ=0:OK=-1:CT=CT-1:GOSUB 690:IF B(0)>6 THEN 460

One shot fewer. If the cue ball is still on the table (255), off to count.

    440 OK=0:PQ=-1:CT=CT-1:_SCRTCH:IF NOT D THEN M$="Scratch":GOSUB 680

The cue ball went in: another shot fewer, the ones that fell come back and there are no points.

    450 BO=0:GOTO 520
    460 SM=0:SS=0:BO=0:FOR I=1 TO 6:IF B(I) AND(B(I)<7) THEN SM=SM+1:SS=SS+I

SM, how many fell; SS, the sum of their numbers.

    470 IF B(I)=SP THEN BO=200

One in the lucky pocket: 200.

    480 NEXT:IF SM=0 THEN OK=0:GOTO 510

None: the turn is lost.

    490 IF D THEN 540 ELSE LOCATE 1,20:PRINT "score":S=SM*SS*10:LOCATE 1,21:PRINT FNV$(SS*10)"x"FNV$(SM)"x"FNV$(LV);:IF BO THEN PRINT "+"FNV$(BO*LV)

The points: 10 times the sum times how many, and times the level.

    500 FOR I=10 TO S+BO STEP 10:PLAY "M999S0O7C16M1":NEXT:ZC(PL)=ZC(PL)+S*LV+BO

One note for every ten points. The bonus is added without multiplying it by the level, even though line 490 shows it multiplied.

    510 IF SM=0 THEN 530
    520 FOR I=0 TO 2000+BO*10:NEXT

A wait, longer with a bonus.

    530 IF GM=1 THEN 610

With two players, to see whose turn it is.

    540 IF D THEN DZ=DZ+1:IF DZ>100 THEN JY(0)=JY:GOTO 130

The demo gets tired after 100 shots.

    550 _CLRBL(;X):IF X THEN 320 ELSE IF GM=0 THEN GOSUB 570

Any balls left? Another shot. If not, with one player, the bonus.

    560 FOR I=0 TO 3000:NEXT:GOTO 310

And a new table.

    570 FOR I=0 TO 999:NEXT:IF CT=0 THEN 590

With no shots to spare there is no bonus.

    580 IF NOT D THEN M$="Bonus "+FNV$(50*CT):GOSUB 680:FOR I=CT-1 TO 0 STEP -1:PLAY "M999S0O8C64M1":LOCATE 23,19:PRINT I:ZC(PL)=ZC(PL)+50:GOSUB 640:FOR J=0 TO 99:NEXT J,I

50 points for every shot to spare.

    590 LV=LV+1-GM:IF NT>10 THEN NT=NT-1 ELSE IF NS<15 THEN NT=NS ELSE NT=15

The next level, with one shot fewer until it gets to ten; and after that, 15 (or the chosen number, if lower).

    600 RETURN
    610 IF NOT OK THEN PL=1-PL

If none went in, it is the other one's turn.

    620 IF ZC(PL)<SW THEN 550

Nobody has reached the score: it goes on.

    630 GOSUB 640:M$="*GAME OVER*":GOSUB 680:FOR I=0 TO 5000:NEXT:GOTO 130

It is over.

    640 IF CT<0 THEN CT=0
    650 LOCATE 15,20:IF GM=0 THEN PRINT " SCORE ="ZC(0):LOCATE 15,21:PRINT " LEVEL"LV ELSE PRINT " PLAYER1="ZC(0):LOCATE 15,21:PRINT " PLAYER2="ZC(1)

The score and the level, or both players' scores.

    660 IF GM=1 THEN LOCATE 15,20+PL:PRINT "*"

An asterisk for whoever is playing.

    670 RETURN
    680 LOCATE 1,21:PRINT M$SPC(14-LEN(M$)):LOCATE 1,20:PRINT SPC(5):RETURN

Writes M$ at the bottom left.

    690 IF NOT D THEN LOCATE 14,19:IF GM=1 THEN PRINT "TO WIN:"SW ELSE PRINT " SHOT ="CT

The shots left, or the score to win.

    700 RETURN
    710 SOUND 7,190:PLAY "V9O2C16":RETURN

That is not valid: a low beep.

    720 _RES

Any error: restart the computer.


## How it is stored

MSX BASIC does not store the words, but one code for each: `PRINT` is a single byte. There is one more detail here. The GOTOs and GOSUBs do not hold the line number, but **the memory address** where it is. BASIC changes them like that the first time it goes through each one, so as not to look it up again.

There are 48 of those. Only two still hold the number, and both are in line 100: `ON STOP GOSUB 120` and `ON ERROR GOTO 720`. So the program was put into the ROM with all the others already changed. Whether that is because someone played it right through first, or because a tool did it, the cartridge does not say.

## The variables

| | |
|---|---|
| D | -1 in the demo |
| GM | 0 with one player, 1 with two |
| PL | who is playing |
| JY(0), JY(1) | what each one plays with: 0 the keyboard, 1 and 2 the joysticks, 3 the trackball |
| ZC(0), ZC(1) | the scores |
| B(0) to B(6) | how each ball has ended up: 255 on the table, 1 to 6 the pocket, 0 fallen earlier |
| NT, CT | the shots for the level and the ones left |
| LV | the level |
| SP | the lucky pocket |
| FR, NS, SW, LP, QS | the five menu values |
