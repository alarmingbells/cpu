LDA I $80;
STA M $000A; //water level
LDA I $80;
STA M $000D; //fw flow
LDA I $80; 
STA M $000C; //steam flow


#Loop
LDA M $0000;
STA M $0031; //store current sim cycle

//Reactor water level

LDA M $000C;
CGT M $000D;
JSZ #LevelRise;
#LevelLower
SUB M $000D; //subtract fw flow from steam flow
TSU B;
LDA M $000A;
SUB B; //subtract the diffrence from water level
TSU A;
STA M $000A;
#LevelRaise
LDA M $000D;
SUB M $000C; //subtract steam flow from fw flow
TSU B;
LDA M $000A;
ADD B;  //add differnece to water level
TSU A;
STA M $000A;

//Condenser pressure

//Periods

//APRM

//Steam pressure

//Turbine RPM

//OLEDs

//7 Seg

//Core map

//Steppers

//Annunciators/alarms


//Controls

LDA M $0001; //feedwater valve
CEQ I $01;
JSZ #FW_valve_neut;
CEQ I $00;
JSZ #FW_valve_open;
//fw valve close
LDA M $000D;
SUB I $02;
TSU A;
STA M $000D;
#FW_valve_open
LDA M $000D;
ADD I $02;
TSU A;
STA M $000D;
#FW_valve_neut

#wait
LDA M $0031;
CNE M $0000;
JSZ #Loop;
JMP #wait;