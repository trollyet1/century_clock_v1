`timescale 1ns/1ps
module tb_digital_clock_top;

    reg clk;
    reg rst_n;
    reg [3:0] KEY;
    reg SW;

    wire [6:0] HEX0,HEX1,HEX2,HEX3,HEX4,HEX5,HEX6,HEX7;

    // DUT
    digital_clock_top uut (
        .clk(clk),
        .rst_n(rst_n),
        .KEY(KEY),
        .SW(SW),
        .HEX0(HEX0),.HEX1(HEX1),.HEX2(HEX2),.HEX3(HEX3),
        .HEX4(HEX4),.HEX5(HEX5),.HEX6(HEX6),.HEX7(HEX7)
    );

    // Clock 50MHz
    initial clk = 0;
    always #10 clk = ~clk;  // 20ns period ~ 50MHz

    // Task: nhấn nút (giữ trong N chu kỳ)
    task press_button(input integer idx);
        begin
            KEY[idx] = 0;
            #200;   // giữ khoảng 200ns
            KEY[idx] = 1;
        end
    endtask

    // Task: in log ra màn hình (chỉ log dạng số HEX hiển thị)
    task log_display;
        input [127:0] tag; // mảng bit để chứa text
        begin
            $display("[%0t] %0s | HEX7=%h HEX6=%h HEX5=%h HEX4=%h HEX3=%h HEX2=%h HEX1=%h HEX0=%h",
                    $time, tag, HEX7,HEX6,HEX5,HEX4,HEX3,HEX2,HEX1,HEX0);
        end
    endtask

    // Test sequence
    initial begin
        // Init
        KEY = 4'b1111;  // tất cả thả nút
        SW  = 0;
        rst_n = 0;
        #100;
        rst_n = 1;

        // === 1. Chạy bình thường trong 1 ngày ===
        $display("=== RUN NORMAL 1 DAY ===");
        repeat (24*60*60) begin   // 86400 giây
            #(1_000_000_000); // giả sử u_clk_div sinh ra 1Hz từ clk
            if ($time % 3_600_000_000 == 0) begin // mỗi giờ in 1 lần
                log_display("Normal running");
            end
        end

        // // === 2. Test reset toàn bộ ===
        // $display("=== TEST GLOBAL RESET ===");
        // press_button(0);  // KEY[0] reset
        // #1000;
        // log_display("After global reset");

        // // === 3. Vào mode chỉnh unit ===
        // $display("=== TEST UNIT SELECT MODE ===");
        // press_button(1);  // KEY[1] unit_sel
        // #1000;
        // log_display("After enter unit_sel");

        // // Nhấn up để chỉnh đơn vị
        // press_button(2);  // KEY[2] up
        // #1000;
        // log_display("After UP");

        // // Nhấn down để chỉnh đơn vị
        // press_button(3);  // KEY[3] down
        // #1000;
        // log_display("After DOWN");

        // // Reset trong mode chỉnh → chỉ reset 1 chữ số
        // press_button(0);  
        // #1000;
        // log_display("After local reset in edit mode");

        // // === 4. Đổi chế độ hiển thị ===
        // $display("=== SWITCH MODE ===");
        // SW = 1;
        // #1000;
        // log_display("Display Date Mode");
        // SW = 0;
        // #1000;
        // log_display("Display Time Mode");

        // $display("=== SIMULATION DONE ===");
        $stop;
    end

endmodule
