module year_counter (
    input clk,
    input clk_1hz,
    input rst_n,
    input carry_month,
    input freeze_time,
    input [2:0] edit_ctrl,// {reset, down, up}
    output reg [3:0] year3,
    output reg [3:0] year2,
    output reg [3:0] year1,
    output reg [3:0] year0,
    output wire carry_year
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
            year3 <= 2;
            year2 <= 0;
            year1 <= 2;
            year0 <= 5;
        end 
        else if (freeze_time) begin
            if (edit_reset) begin
                year3 <= 2;
                year2 <= 0;
                year1 <= 2;
                year0 <= 5;
            end
            else if (edit_up) begin
                if (year3==3 && year2==0 && year1==2 && year0==5) begin
                    year3 <= 2;
                    year2 <= 0;
                    year1 <= 2;
                    year0 <= 5;
                end else begin
                    year0 <= (year0 == 9) ? 0 : year0 + 1;
                    year1 <= (year0 == 9) ? ((year1 == 9) ? 0 : year1 + 1) : year1;
                    year2 <= (year0 == 9 && year1 == 9) ? ((year2 == 9) ? 0 : year2 + 1) : year2;
                    year3 <= (year0 == 9 && year1 == 9 && year2 == 9) ? year3 + 1 : year3;
                end
            end
            else if (edit_down) begin
                if (year3==2 && year2==0 && year1==2 && year0==5) begin
                    year3 <= 3;
                    year2 <= 0;
                    year1 <= 2;
                    year0 <= 5;
                end else begin
                    year0 <= (year0 == 0) ? 9 : year0 - 1;
                    year1 <= (year0 == 0) ? ((year1 == 0) ? 9 : year1 - 1) : year1;
                    year2 <= (year0 == 0 && year1 == 0) ? ((year2 == 0) ? 9 : year2 - 1) : year2;
                    year3 <= (year0 == 0 && year1 == 0 && year2 == 0) ? year3 - 1 : year3;
                end
            end
        end
        else if (carry_month && tick_1hz) begin
            if (year3==3 && year2==0 && year1==2 && year0==5) begin
                year3 <= 2;
                year2 <= 0;
                year1 <= 2;
                year0 <= 5;
            end else begin
                year0 <= (year0 == 9) ? 0 : year0 + 1;
                year1 <= (year0 == 9) ? ((year1 == 9) ? 0 : year1 + 1) : year1;
                year2 <= (year0 == 9 && year1 == 9) ? ((year2 == 9) ? 0 : year2 + 1) : year2;
                year3 <= (year0 == 9 && year1 == 9 && year2 == 9) ? year3 + 1 : year3;
            end
        end
    end
    assign carry_year = (year3==3 && year2==0 && year1==2 && year0==5 && carry_month);
endmodule