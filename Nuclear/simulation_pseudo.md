Start signal : $0000
Steam flow: $0001
RPV level: $0002
Feedwater flow: $0003
Reactor temp offset: $0004
Reactor power: $0005
Rods positions: $0010-001B
Rod temperatures: $0020-002B

Values:
    -reactor power
    -reactor water level
    -deaerator water level
    -rod position x12
    -rod temp x12
    -rod fuel values x12
    -rod selection
    -reactor pressure
    -reactor temperature
    -steam flow
    -feedwater flow
    -condenser outflow
    -turbine rpm
    -generator load
    -turbine flow
    -bypass flow
    -phase difference
    -breaker sync

Controls:
    Feedwater valve (3 position switch, +/- feedwater flow)
    Condenser valve (3 position switch, +/- condenser outflow)
    Rod movement lever (3 position lever, +/- selected rods position)
    Rod selection (12 individual buttons, sets rod selection)
    SCRAM (Button)
    Breaker sync (2 position lever)
    Turbine valve (3 position switch, +/- turbine valve)
    Bypass valve (3 position switch, +/- bypass valve)
Displays:
    Water level analog gauge
    Analog synchroscope
    APRM 7 Segment display
    Core map (Individual rod full in/full out/overheat)
    Turbine OLED:
        When breaker sync OFF:
            reactor pressure
            turbine RPM
            turbine valve %
            bypass valve %
        When breaker sync ON:
            reactor pressure
            turbine valve %
            electrical demand/load
    Reactor OLED:
        Position & temp of selected rod
        Reactor temp
    Cooling OLED:
        Steam flow
        Feedwater flow
        Condenser outflow

Annunciator lights:
    DEAERATOR LEVEL TROUBLE
    REACTOR LEVEL TROUBLE
    REACTOR SCRAM
    ROD OVERHEATING
    TURBINE TRIP
    HIGH STEAM PRESSURE

Relations:
    Reactor power:
        +++ Rods position (heavy inertia)
    Steam flow:
        +++ Reactor power
        + Reactor temp
    Reactor water level:
        +++ Feedwater flow
        --- Steam flow
    Reactor pressure:
        +++ Steam flow
        --- Turbine flow
        -- Bypass flow
    Rod/Reactor temperature:
        +++ Rod position
        ++ Rod fuel level
        + Reactor power
        (reactor temp is avg rods temp)
    Turbine RPM:
        +++ Turbine flow
        (locked at 3600 when breaker sync on)
    Generator load:
        +++ Turbine flow
        ++ Steam pressure

Trip conditions:
    SCRAM:
        Low reactor level
        High reactor pressure
        Rod overheat
        Power upscale
        Manual SCRAM
    Turbine trip:
        High reactor pressure (less than required for SCRAM)
        High reactor level
        High RPM
        Out of phase sync
        Low reactor pressure

Other notes:
    -Phase difference is turbine RPM - 3600, sets rotation speed and direction of synchroscope
    -Breaker sync can only be enabled if synchroscope is top centre and +/- 10 rpm of 3600
    -Each rod is given a fuel value randomly to the player must balance rods


LDA I $80;
STA M $0001;
LDA I $83;
STA M $0003;
LDA I $80;
STA M $0002;
LDA I $00;
STA M $0004;
STA M $0005;

#Loop

#RPV_LEVEL_UPD
LDA M $0001;
CGT M $0003;
JSZ #RPVLVLSUB;
LDA M $0003;
SUB M $0001;
TSU A;
STA B;
LDA M $0002;
ADD B;
TSU A;
STA M $0002;
#RPVLVLSUB
SUB M $0003;
TSU A;
STA B;
LDA M $0002;
SUB B;
TSU A;
STA M $0002;

//simulation

#STEAM_FLOW_UPD
LDA M $0005;
SHL I $01;
TSU A;
CGT M $0001;
JSZ #STEAMFLOWADD
LDA M $0001;
ADD I $03;
TSU A;
STA M $0001;
#STEAMFLOWADD
LDA M $0001;
SUB I $02;
TSU A;
STA M $0001;

#RODS_TEMP_UPD
LDB I $00;
#Loop_RT
LDA X $0010;



#EndLoop
PSH A;
JMP #Loop;