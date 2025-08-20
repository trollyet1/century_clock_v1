module day_handle(
    input [3:0] month1,
    input [3:0] month0,
    input [3:0] year3,
    input [3:0] year2,
    input [3:0] year1,
    input [3:0] year0,
    output reg [5:0] max_day
);
    wire [6:0] month;         
    wire [6:0] year_last2;
    wire [6:0] year_century;
    wire last2_is_zero;
    wire leap_by_last2;
    wire leap_by_cent;
    wire is_leap;

    assign month = (month1 << 3) + (month1 << 1) + month0;
    assign year_last2 = (year1 << 3) + (year1 << 1) + year0;  
    assign year_century = (year3 << 3) + (year3 << 1) + year2;
    //ý tưởng của em là nếu số năm là xx00 thì lúc này nó chỉ rơi vào th là chia hết cho 400 tức là chỉ cần xx chia hết cho 4 là được 
    //nếu số năm là xxyy(yy khác 00) thì ta không cần quan tâm tới xx trước mà ta chỉ cần quan tâm tới yy xem nó có chia hết cho 4 không
    //điều kiện đề 1 số chia hết cho 4 trong nhị phân là 2 bit lsb là 00 
    assign last2_is_zero = (year1 == 4'd0) && (year0 == 4'd0);
    assign leap_by_last2 = (year_last2[1:0] == 2'b00);
    assign leap_by_cent  = (year_century[1:0] == 2'b00);

    assign is_leap = last2_is_zero ? leap_by_cent : leap_by_last2;

    always @(month or is_leap) begin
        case (month)
            8'd1, 8'd3, 8'd5, 8'd7, 8'd8, 8'd10, 8'd12: max_day = 31;
            8'd4, 8'd6, 8'd9, 8'd11: max_day = 30;
            8'd2: max_day = is_leap ? 29 : 28;
            default: max_day = 31;
        endcase
    end
endmodule

