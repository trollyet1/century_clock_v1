module month_counter (
    input clk,
    input clk_1hz,
    input rst_n,
    input carry_day,
    input freeze_time,
    input [2:0] edit_ctrl, // {reset, down, up}
    output reg [3:0] month0,
    output reg [3:0] month1,
    output wire carry_month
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

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            month0 <= 1;
            month1 <= 0;
        end 
        else if (freeze_time) begin
            if (edit_reset) begin
                month0 <= 1;
                month1 <= 0;
            end
            else if (edit_up) begin
                if(month1 == 1 && month0 == 2) begin 
                    month0 <= 1;
                    month1 <= 0;
                end else begin
                    month0 <= (month0 == 9) ? 0 : month0 + 1;
                    month1 <= (month0 == 9) ? month1 + 1 : month1;
                end
            end
            else if (edit_down) begin
                if(month1 == 0 && month0 == 1) begin 
                    month0 <= 2;
                    month1 <= 1;
                end else begin
                    month0 <= (month0 == 0) ? 9 : month0 - 1;
                    month1 <= (month0 == 0) ? month1 - 1 : month1;
                end
            end 
        end
        else if (carry_day && tick_1hz) begin
            if (month1 == 1 && month0 == 2) begin
                month0 <= 1;
                month1 <= 0;
            end else begin
                month0 <= (month0 == 9) ? 0 : month0 + 1;
                month1 <= (month0 == 9) ? month1 + 1 : month1;
            end
        end
    end
    assign carry_month = month1 == 1 && month0 == 2 && carry_day;
endmodule