module day_counter (
    input clk,
    input clk_1hz,
    input rst_n,
    input carry_hour,
    input freeze_time,
    input [2:0] edit_ctrl,// {reset, down, up}
    input [5:0] max_day,
    output reg [3:0] day0,
    output reg [3:0] day1,
    output wire carry_day
);
    wire edit_reset, edit_down, edit_up;
    assign {edit_reset, edit_down, edit_up} = edit_ctrl;

    reg clk_1hz_d;
    wire tick_1hz;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) 
            clk_1hz_d <= 1'b0;
        else 
            clk_1hz_d <= clk_1hz;
    end
    assign tick_1hz = clk_1hz & ~clk_1hz_d;

    reg[3:0] day0_max , day1_max;
    always @(max_day) begin
        case (max_day)
            6'd28: begin day1_max = 2; day0_max = 8; end
            6'd29: begin day1_max = 2; day0_max = 9; end
            6'd30: begin day1_max = 3; day0_max = 0; end
            6'd31: begin day1_max = 3; day0_max = 1; end
            default: begin day1_max = 3; day0_max = 1; end
        endcase
    end
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            day0 <= 1;
            day1 <= 0;
        end
        else if (freeze_time) begin
                if (edit_reset) begin
                    day0 <= 1;
                    day1 <= 0;
                end
                else if (edit_up) begin
                    if (day1 == day1_max && day0 == day0_max) begin
                        day0 <= 1;
                        day1 <= 0;
                    end else begin
                        day0 <= (day0 == 9) ? 0 : day0 + 1;
                        day1 <= (day0 == 9) ? day1 + 1 : day1;
                    end
                end
                else if (edit_down) begin
                    if (day1 == 0 && day0 == 1) begin
                        day0 <= day0_max;
                        day1 <= day1_max;
                    end else begin
                        day0 <= (day0 == 0) ? 9 : day0 - 1;
                        day1 <= (day0 == 0) ? day1 - 1 : day1;
                    end
                end
        end
        else if (carry_hour && tick_1hz) begin
            if(day1 == day1_max && day0 == day0_max) begin 
                day0 <= 1;
                day1 <= 0;
            end else begin
                day0 <= (day0 == 9) ? 0 : day0 + 1;
                day1 <= (day0 == 9) ? day1 + 1 : day1;
            end
        end
    end
    assign carry_day = (day1 == day1_max && day0 == day0_max) && carry_hour;
endmodule