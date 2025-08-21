module hour_counter (
    input clk,
    input clk_1hz,
    input rst_n,
    input freeze_time,
    input [2:0] edit_ctrl,// {reset, down, up}
    input carry_min,
    output reg [3:0] hour0,
    output reg [3:0] hour1,
    output wire carry_hour// báo khi qua 23h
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
            hour0 <= 0;
            hour1 <= 0;
        end else if (freeze_time) begin
            if (edit_reset) begin
                hour0 <= 0;
                hour1 <= 0;
            end else if (edit_up) begin
                if (hour1 == 2 && hour0 == 3) begin
                    hour0 <= 0;
                    hour1 <= 0;
                end else begin
                    hour0 <= (hour0 == 9) ? 0 : hour0 + 1;
                    hour1 <= (hour0 == 9) ? hour1 + 1 : hour1;
                end
            end else if (edit_down) begin
                if (hour0 == 0 && hour1 == 0) begin
                    hour0 <= 3;
                    hour1 <= 2;
                end else begin
                    hour0 <= (hour0 == 0) ? 9 : hour0 - 1;
                    hour1 <= (hour0 == 0) ? hour1 - 1 : hour1;
                end
            end
        end 
        else if (carry_min && tick_1hz) begin
            if (hour1 == 2 && hour0 == 3) begin
                hour0 <= 0;
                hour1 <= 0;
            end else begin
                hour0 <= (hour0 == 9) ? 0 : hour0 + 1;
                hour1 <= (hour0 == 9) ? hour1 + 1 : hour1;
            end   
        end 
    end
    assign carry_hour = (hour0 == 3 && hour1 == 2 && carry_min);
endmodule