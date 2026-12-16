module stepper(
        input clk,
        input rst,

        input [7:0] level,

        output reg [3:0] step
    );

    reg [16:0] divider;

    reg [7:0] actual;

    reg [11:0] homing_demand;

    reg [11:0] demand_raise;
    reg [11:0] demand_lower;

    always @(posedge clk) begin
        if (rst) begin
            divider <= divider + 16'd1;
            if (divider > 17'd89999) begin
                if (demand_raise > 12'd0) begin
                    if (demand_lower == 12'd0) begin
                        case (step)
                            4'b0001: step <= 4'b1000;
                            4'b0010: step <= 4'b0001;
                            4'b0100: step <= 4'b0010;
                            4'b1000: step <= 4'b0100;
                            default: step <= 4'b0001;
                        endcase
                    end
                    demand_raise = demand_raise - 12'd1;
                end
                if (homing_demand > 12'd0) begin
                    case (step)
                        4'b0001: step <= 4'b1000;
                        4'b0010: step <= 4'b0001;
                        4'b0100: step <= 4'b0010;
                        4'b1000: step <= 4'b0100;
                        default: step <= 4'b0001;
                    endcase
                    homing_demand = homing_demand - 12'd1;
                end
                if (demand_lower > 12'd0) begin
                    if (demand_raise == 12'd0) begin
                        case (step)
                            4'b0001: step <= 4'b0010;
                            4'b0010: step <= 4'b0100;
                            4'b0100: step <= 4'b1000;
                            4'b1000: step <= 4'b0001;
                            default: step <= 4'b0001;
                        endcase
                    end
                    demand_lower = demand_lower - 12'd1;
                end
                divider <= 16'd0;
            end
            if (homing_demand == 12'd0) begin
                if (level < actual) begin
                    demand_lower <= ((actual - level) << 3) + ((actual - level) << 1);
                    actual <= level;
                end else if (level > actual) begin
                    demand_raise <= ((level - actual) << 3) + ((level - actual) << 1);
                    actual <= level;
                end
            end
        end else begin
            divider <= 17'd0;
            actual <= 8'hFF;

            homing_demand <= 12'hFFF;

            demand_raise <= 12'd0;
            demand_lower <= 12'd0;
            step <= 4'd0;
        end
    end
endmodule

module stepper_cont(
        input clk,
        input rst,

        input [8:0] speed,

        output reg [3:0] step
    );

    reg [22:0] divider;
    reg [22:0] speedClock;

    always @(posedge clk) begin
        if (rst) begin
            if (speed > 8'h80) begin
                case (speed - 8'h80)
                    0:      speedClock = 23'd0;
                    1:      speedClock = 23'd4950000;
                    2:      speedClock = 23'd2500000;
                    3:      speedClock = 23'd1650000;
                    4,5:    speedClock = 23'd1000000;
                    6,7,8:  speedClock = 23'd700000;
                    9,10,11,12: speedClock = 23'd500000;
                    13,14,15,16,17: speedClock = 23'd350000;
                    18,19,20,21,22,23,24: speedClock = 23'd250000;
                    25,26,27,28,29,30,31,32,33,34: speedClock = 23'd180000;
                    default: speedClock = 23'd90000;
                endcase
            end else if (speed < 8'h80) begin
                case (8'h80 - speed)
                    128:    speedClock = 23'd0;
                    0:      speedClock = 23'd0;
                    1:      speedClock = 23'd4950000;
                    2:      speedClock = 23'd2500000;
                    3:      speedClock = 23'd1650000;
                    4,5:    speedClock = 23'd1000000;
                    6,7,8:  speedClock = 23'd700000;
                    9,10,11,12: speedClock = 23'd500000;
                    13,14,15,16,17: speedClock = 23'd350000;
                    18,19,20,21,22,23,24: speedClock = 23'd250000;
                    25,26,27,28,29,30,31,32,33,34: speedClock = 23'd180000;
                    default: speedClock = 23'd90000;
                endcase
            end
            divider <= divider + 23'd1;
            if (divider > speedClock) begin
                if (speed > 8'h80) begin
                    case (step)
                        4'b0001: step <= 4'b0010;
                        4'b0010: step <= 4'b0100;
                        4'b0100: step <= 4'b1000;
                        4'b1000: step <= 4'b0001;
                        default: step <= 4'b0001;
                    endcase
                end else if (speed < 8'h80) begin
                    case (step)
                        4'b0001: step <= 4'b1000;
                        4'b0010: step <= 4'b0001;
                        4'b0100: step <= 4'b0010;
                        4'b1000: step <= 4'b0100;
                        default: step <= 4'b0001;
                    endcase
                end
            end
        end else begin
            divider <= 17'd0;
            speedClock <= 23'd0;
            step <= 4'd0;
        end
    end

endmodule