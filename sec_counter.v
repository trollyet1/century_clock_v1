module sec_counter (
    input clk_1hz,
    input rst_n,
    input freeze_time, //1 : freeze 0:bình thường
    input  [2:0] edit_ctrl,// {reset, down, up}
    output reg [3:0] sec0,
    output reg [3:0] sec1,
    output wire carry_sec //báo khi đã qua 59s
);
    wire edit_reset,edit_down,edit_up;
    assign {edit_reset,edit_down,edit_up} = edit_ctrl;
    always @(posedge clk_1hz or negedge rst_n) begin
        if (!rst_n) begin
            sec0 <= 0;
            sec1 <= 0;
        end else if (freeze_time) begin
            if (edit_reset) begin
                sec0 <= 0;
                sec1 <= 0;
            end else if (edit_up) begin
                if ((sec1 == 5) && (sec0 == 9)) begin
                    sec0 <= 0;
                    sec1 <= 0;
                end else begin
                    sec0 <= (sec0 == 9) ? 0 : sec0 + 1;
                    sec1 <= (sec0 == 9) ? sec1 + 1 : sec1;
                end
            end else if (edit_down) begin
                if ((sec1 == 0) && (sec0 == 0)) begin
                    sec0 <= 9;
                    sec1 <= 5;
                end else begin
                    sec0 <= (sec0 == 0) ? 9 : sec0 - 1;
                    sec1 <= (sec0 == 0) ? sec1 - 1 : sec1;
                end
            end
        end else begin
            if ((sec1 == 5) && (sec0 == 9)) begin
                sec0 <= 0;
                sec1 <= 0;
            end else begin
                sec0 <= (sec0 == 9) ? 0 : sec0 + 1;
                sec1 <= (sec0 == 9) ? sec1 + 1 : sec1;
            end
        end
    end
    assign carry_sec = (sec0 == 9 && sec1 == 5);
endmodule