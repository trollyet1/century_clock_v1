module blink_led(
    input clk_1hz,
    input rst_n,
    input [55:0] seg_in,
    input [7:0] blink_ctrl,
    output reg [6:0] hex0,//  sec0  - day0
    output reg [6:0] hex1,//  sec1  - day1
    output reg [6:0] hex2,//  min0  - mon0
    output reg [6:0] hex3,//  min1  - mon1
    output reg [6:0] hex4,//  hour0 - year0
    output reg [6:0] hex5,//  hour1 - year1
    output reg [6:0] hex6,//  off   - year2 
    output reg [6:0] hex7//   off   - year3
);
    localparam [6:0] SEG_OFF = 7'b1111111;
    reg blink_state;
    always @(posedge clk_1hz or negedge rst_n) begin
        if (!rst_n)
            blink_state <= 1'b1;
        else
            blink_state <= ~blink_state;
    end
    always @(*) begin
        hex0 = blink_ctrl[0] ? (blink_state ? seg_in[6:0]    : SEG_OFF) : seg_in[6:0];
        hex1 = blink_ctrl[1] ? (blink_state ? seg_in[13:7]   : SEG_OFF) : seg_in[13:7];
        hex2 = blink_ctrl[2] ? (blink_state ? seg_in[20:14]  : SEG_OFF) : seg_in[20:14];
        hex3 = blink_ctrl[3] ? (blink_state ? seg_in[27:21]  : SEG_OFF) : seg_in[27:21];
        hex4 = blink_ctrl[4] ? (blink_state ? seg_in[34:28]  : SEG_OFF) : seg_in[34:28];
        hex5 = blink_ctrl[5] ? (blink_state ? seg_in[41:35]  : SEG_OFF) : seg_in[41:35];
        hex6 = blink_ctrl[6] ? (blink_state ? seg_in[48:42]  : SEG_OFF) : seg_in[48:42];
        hex7 = blink_ctrl[7] ? (blink_state ? seg_in[55:49]  : SEG_OFF) : seg_in[55:49];
    end
endmodule