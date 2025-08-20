module min_counter (
    input clk_1hz,
    input rst_n,
    input freeze_time, //1 : freeze 0:bình thường
    input  [2:0] edit_ctrl,// {reset, down, up}
    input carry_sec,
    output reg [3:0] min0,
    output reg [3:0] min1,
    output wire carry_min 
);
    wire edit_reset, edit_down, edit_up;
    assign {edit_reset, edit_down, edit_up} = edit_ctrl;
    always @(posedge clk_1hz or negedge rst_n) begin
        if (!rst_n) begin
            min0 <= 0;
            min1 <= 0;
        end else if (freeze_time) begin
            if (edit_reset) begin
                min0 <= 0;
                min1 <= 0;
            end else if (edit_up) begin
                if ((min1 == 5) && (min0 == 9)) begin
                    min0 <= 0;
                    min1 <= 0;
                end else begin
                    min0 <= (min0 == 9) ? 0 : min0 + 1;
                    min1 <= (min0 == 9) ? min1 + 1 : min1;
                end
            end else if (edit_down) begin
                if ((min1 == 0) && (min0 == 0)) begin
                    min0 <= 9;
                    min1 <= 5;
                end else begin
                    min0 <= (min0 == 0) ? 9 : min0 - 1;
                    min1 <= (min0 == 0) ? min1 - 1 : min1;
                end
            end
        end else if (carry_sec) begin
            if ((min1 == 5) && (min0 == 9)) begin
                min0 <= 0;
                min1 <= 0;
            end else begin
                min0 <= (min0 == 9) ? 0 : min0 + 1;
                min1 <= (min0 == 9) ? min1 + 1 : min1;
            end
        end
    end
    assign carry_min = min0 == 9 && min1 == 5 && carry_sec;
endmodule