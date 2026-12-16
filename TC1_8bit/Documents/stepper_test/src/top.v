module top(
        //TEMPORARY FOR STEPPER TEST
        output [3:0] step,

        input clk,
        input rst,

        input raise,
        input lower
    );

    wire [7:0] bus;
    wire [7:0] A_Dir;
    wire [7:0] B_Dir;
    wire [7:0] S_Dir_ALU;
    wire [7:0] S_Dir_JMP;
    wire [15:0] PC_Dir;
    wire [15:0] PC;
    wire [7:0] SP_Dir;
    wire [1:0] SP_action;
    wire PC_inc;

    wire [3:0] ALU_Ctrl;
    wire [3:0] JMP_Ctrl;
    wire [3:0] MMU_Ctrl;

    wire [7:0] data_ext;
    wire [15:0] addr_ext;
    wire rW;

    wire A_E;
    wire B_E;
    wire A_L;
    wire B_L;
    wire S_E;
    wire SP_E;
    wire S_L_ALU;

    wire ALU_MMU_wait;
    
    wire PC_Dir_L;

    wire halt;

    reg [7:0] level;

    reg [7:0] rom [0:1023];
    reg [7:0] ram [0:255];

    reg [24:0] cycle;

    ALU ALU (
        .clk(clk),
        .rst(rst),
        .bus(bus),
        .A_Dir(A_Dir),
        .S_Dir_ALU(S_Dir_ALU),
        .S_L_ALU(S_L_ALU),
        .ALU_Ctrl(ALU_Ctrl),
        .ALU_MMU_wait(ALU_MMU_wait)
    );

    registers registers (
        .clk(clk),
        .rst(rst),
        .bus(bus),
        .A_E(A_E),
        .B_E(B_E),
        .A_L(A_L),
        .B_L(B_L),
        .S_E(S_E),
        .SP_E(SP_E),
        .S_L_ALU(S_L_ALU),
        .PC_inc(PC_inc),
        .A_Dir(A_Dir),
        .B_Dir(B_Dir),
        .S_Dir_ALU(S_Dir_ALU),
        .S_Dir_JMP(S_Dir_JMP),
        .PC_Dir(PC_Dir),
        .PC_Dir_L(PC_Dir_L),
        .PC_Dir_out(PC),
        .SP_Dir(SP_Dir),
        .SP_action(SP_action)
    );

    PCmover PCmover (
        .clk(clk),
        .rst(rst),
        .bus(bus),
        .PC_Dir(PC_Dir),
        .PC_Dir_L(PC_Dir_L),
        .JMP_Ctrl(JMP_Ctrl),
        .S_Dir_JMP(S_Dir_JMP)
    );

    MMU MMU (
        .clk(clk),
        .rst(rst),
        .bus(bus),
        .B_Dir(B_Dir),
        .MMU_Ctrl(MMU_Ctrl),
        .data_out(data_ext),
        .addr_out(addr_ext),
        .rW(rW),
        .PC(PC),
        .SP_Dir(SP_Dir),
        .SP_action(SP_action)
    );

    CU CU (
        .clk(clk),
        .rst(rst),
        .bus(bus),
        .PC_inc(PC_inc),
        .ALU_Ctrl(ALU_Ctrl),
        .JMP_Ctrl(JMP_Ctrl),
        .MMU_Ctrl(MMU_Ctrl),
        .A_E(A_E),
        .A_L(A_L),
        .B_E(B_E),
        .B_L(B_L),
        .S_E(S_E),
        .SP_E(SP_E),
        .halt(halt),
        .ALU_MMU_wait(ALU_MMU_wait)
    );

    /*
    stepper test (
        .clk(clk),
        .rst(rst),
        .level(level),
        .step(step)
    );
    */

    reg tick;

    reg [7:0] datalatch;

    always @(posedge clk) begin
        if (rst) begin
            if (rW)
                datalatch <= data_ext;
        end else begin
            datalatch <= 8'd0;
        end
    end

    reg rWlatch;
    reg [7:0] addrlatch;

    assign data_ext = (rW) ?
    (
        (addr_ext == 16'h1200) ? {7'b0, tick} :
        (addr_ext == 16'h100A) ? level :
        (addr_ext < 16'h1000) ? rom[addr_ext[9:0]] :
        ram[addr_ext[8:0]]
    )
    : 8'bZ;

    //assign step[3:1] = (tick) ? addrlatch[3:0] : addrlatch[7:5];
    assign step[3:0] = level[3:0];

    //assign step[0] = halt; 
    //assign step[0] = tick;
    //assign step[3:2] = rom[16'h000A][1:0];
    
    /*

    initial begin
        rom[16'h0000] = 8'h72;
        rom[16'h0000] = 8'hAA;
        rom[16'h0000] = 8'h61;
        rom[16'h0000] = 8'h0A;
        rom[16'h0000] = 8'h10;
        rom[16'h0000] = 8'hA3;
        rom[16'h0000] = 8'h00;
        rom[16'h0000] = 8'h00;
    end

    */
    initial begin
                    rom[16'h0000] = 8'h72;
                    rom[16'h0001] = 8'h00;
                    rom[16'h0002] = 8'h61;
                    rom[16'h0003] = 8'h0A;
                    rom[16'h0004] = 8'h10;
                    rom[16'h0005] = 8'h62;
                    rom[16'h0006] = 8'h00;
                    rom[16'h0007] = 8'h12;
                    rom[16'h0008] = 8'h61;
                    rom[16'h0009] = 8'h31;
                    rom[16'h000A] = 8'h10;
                    rom[16'h000B] = 8'h62;
                    rom[16'h000C] = 8'h0A;
                    rom[16'h000D] = 8'h10;
                    rom[16'h000E] = 8'h31;
                    rom[16'h000F] = 8'h01;
                    rom[16'h0010] = 8'h55;
                    rom[16'h0011] = 8'h61;
                    rom[16'h0012] = 8'h0A;
                    rom[16'h0013] = 8'h10;
                    rom[16'h0014] = 8'h62;
                    rom[16'h0015] = 8'h31;
                    rom[16'h0016] = 8'h10;
                    rom[16'h0017] = 8'h29;
                    rom[16'h0018] = 8'h00;
                    rom[16'h0019] = 8'h12;
                    rom[16'h001A] = 8'hA4;
                    rom[16'h001B] = 8'h05;
                    rom[16'h001C] = 8'h00;
                    rom[16'h001D] = 8'hA3;
                    rom[16'h001E] = 8'h14;
                    rom[16'h001F] = 8'h00;
                    rom[16'h0020] = 8'h00;
                    rom[16'h0021] = 8'h00;
                    rom[16'h0022] = 8'h00;
                    rom[16'h0023] = 8'h00;
                    rom[16'h0024] = 8'h00;
    end

    always @(posedge clk) begin
        if (rst) begin 
            if (rW) begin
                addrlatch = addr_ext;
            end
            if (!rW) begin
                rWlatch = 1'b1;
                if (addr_ext == 16'h100A) begin
                    level <= data_ext;
                end else begin
                    ram[addr_ext[7:0]] <= data_ext;
                end
            end
            cycle <= cycle + 25'd1;
            
            //TEMPORARY FOR STEPPER TEST
            //rom[4'h0001] <= (raise) ? 8'h02 : (lower) ? 8'h00 : 8'h01;

            if (cycle > 25'd27000000) begin
                cycle <= 0;
                tick = ~tick;
            end
        end else begin
            cycle <= 0;
            tick <= 0;

            addrlatch <= 0;
            rWlatch <= 0;

            level <= 0;
        end
    end

    /*
    initial begin
        $readmemh("rom.txt", rom);
    end
    */

endmodule