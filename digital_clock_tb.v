`timescale 1ns/1ps

module tb_digital_clock;

    reg clk;
    reg rst_n;
    reg [3:0] KEY;
    reg SW;

    wire [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7;

    // Instantiate the DUT
    digital_clock_top dut(
        .clk(clk),
        .rst_n(rst_n),
        .KEY(KEY),
        .SW(SW),
        .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
        .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
    );

    // Clock generation: 50 MHz -> scale for simulation
    initial clk = 0;
    always #10 clk = ~clk; // 50 MHz -> 20 ns period, fine for simulation

    // HEX to decimal function
    function [3:0] hex_to_dec;
        input [6:0] seg;
        begin
            case(seg)
                7'b1000000: hex_to_dec = 0;
                7'b1111001: hex_to_dec = 1;
                7'b0100100: hex_to_dec = 2;
                7'b0110000: hex_to_dec = 3;
                7'b0011001: hex_to_dec = 4;
                7'b0010010: hex_to_dec = 5;
                7'b0000010: hex_to_dec = 6;
                7'b1111000: hex_to_dec = 7;
                7'b0000000: hex_to_dec = 8;
                7'b0010000: hex_to_dec = 9;
                default: hex_to_dec = 4'hF; // error
            endcase
        end
    endfunction

    // Simulation procedure
    initial begin
        // Reset system
        rst_n = 0; KEY = 4'b1111; SW = 0;
        repeat(100) @(posedge clk);  // giữ reset 100 clk cycles (~2us)
        rst_n = 1;
        repeat(100) @(posedge clk);

        // Wait some time (~10p scaled down)
        repeat(500) @(posedge dut.clk_1hz);

        // Change SW to 1 for 1p
        SW = 1;
        repeat(50) @(posedge dut.clk_1hz);
        SW = 0;
        repeat(50) @(posedge clk);

        // Press reset (KEY[0])
        KEY[0] = 0; repeat(50) @(posedge clk); KEY[0] = 1; repeat(50) @(posedge clk);

        // unit_sel + up 3 times
        KEY[1] = 0; repeat(50) @(posedge clk); KEY[1] = 1; repeat(50) @(posedge clk);
        repeat(3) begin
            KEY[2] = 0; repeat(50) @(posedge clk); KEY[2] = 1; repeat(50) @(posedge clk);
        end

        // unit_sel + down 2 times
        KEY[1] = 0; repeat(50) @(posedge clk); KEY[1] = 1; repeat(50) @(posedge clk);
        repeat(2) begin
            KEY[3] = 0; repeat(50) @(posedge clk); KEY[3] = 1; repeat(50) @(posedge clk);
        end

        // unit_sel + up 1 time
        KEY[1] = 0; repeat(50) @(posedge clk); KEY[1] = 1; repeat(50) @(posedge clk);
        KEY[2] = 0; repeat(50) @(posedge clk); KEY[2] = 1; repeat(50) @(posedge clk);

        // SW = 1 + up 1
        SW = 1;
        KEY[2] = 0; repeat(50) @(posedge clk); KEY[2] = 1; repeat(50) @(posedge clk);

        // unit_sel 1 more
        KEY[1] = 0; repeat(50) @(posedge clk); KEY[1] = 1; repeat(50) @(posedge clk);

        // Run ~1 hour scaled (~60 cycles)
        repeat(60) @(posedge dut.clk_1hz);

        $finish;
    end

    // Logging HEX, SW, KEY on each clk_1hz
reg [55:0] prev_hex;
reg [3:0]  prev_KEY;
reg        prev_SW;
    reg [55:0] curr_hex;
always @(*) begin
    curr_hex = {HEX7,HEX6,HEX5,HEX4,HEX3,HEX2,HEX1,HEX0};
    if (curr_hex !== prev_hex || KEY !== prev_KEY || SW !== prev_SW) begin
        $display("TIME=%0t | SW=%b | KEY=%b | HEX: %0d %0d %0d %0d %0d %0d %0d %0d",
                 $time, SW, KEY,
                 hex_to_dec(HEX7), hex_to_dec(HEX6), hex_to_dec(HEX5), hex_to_dec(HEX4),
                 hex_to_dec(HEX3), hex_to_dec(HEX2), hex_to_dec(HEX1), hex_to_dec(HEX0));
        prev_hex <= curr_hex;
        prev_KEY <= KEY;
        prev_SW  <= SW;
    end
end
endmodule
