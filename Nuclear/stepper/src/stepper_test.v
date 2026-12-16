module top(
        input clk,
        input rst_n,

        input raise,
        input lower,

        output [3:0] step
    );

    reg [7:0] level;

    stepper stepper(
        .clk(clk),
        .rst_n(rst_n),
        .level(level),
        .step(step)
    );

endmodule


module stepper(
        input clk,
        input rst_n,

        input level,

        output reg [3:0] step
    );

    reg [16:0] divider;

    reg [7:0] actual;

    reg [11:0] demand_raise;
    reg [11:0] demand_lower;

    always @(posedge clk) begin
        if (rst_n) begin
            divider <= divider + 16'd1;
            if (divider > 17'd89999) begin
                if (demand_raise > 12'd0) begin
                    if (demand_lower == 12'd0) begin
                        case (step)
                            4'b0001: step <= 4'b0010;
                            4'b0010: step <= 4'b0100;
                            4'b0100: step <= 4'b1000;
                            4'b1000: step <= 4'b0001;
                            default: step <= 4'b0001;
                        endcase
                    end
                    demand_raise = demand_raise - 12'd1;
                end
                if (demand_lower > 12'd0) begin
                    if (demand_raise == 12'd0) begin
                        case (step)
                            4'b0001: step <= 4'b1000;
                            4'b0010: step <= 4'b0001;
                            4'b0100: step <= 4'b0010;
                            4'b1000: step <= 4'b0100;
                            default: step <= 4'b0001;
                        endcase
                    end
                    demand_lower = demand_lower - 12'd1;
                end
                divider <= 16'd0;
            end
            if (level < actual) begin
                demand_lower <= ((actual - level) << 3) + ((actual - level) << 1);
                actual <= level;
            end else if (level > actual) begin
                demand_raise <= ((level - actual) << 3) + ((level - actual) << 1);
                actual <= level;
            end
        end else begin
            divider <= 17'd0;
            actual <= 8'd0;

            demand_raise <= 12'd0;
            demand_lower <= 12'd0;
            step <= 4'd0;
        end
    end

endmodule