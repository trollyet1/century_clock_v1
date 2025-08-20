module hour_counter (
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

    always @(posedge clk_1hz or negedge rst_n) begin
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
        else if (carry_min) begin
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