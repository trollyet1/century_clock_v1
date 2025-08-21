//Remember to setting your frequency of fpga clk in gen_1hz_clk module and decoder bcd_to_7seg

module digital_clock_top (
    input clk,
    input rst_n,
    input  [3:0] KEY,
    input  SW, // 1 switch chọn mode
    output [6:0] HEX0,
    output [6:0] HEX1,
    output [6:0] HEX2,
    output [6:0] HEX3,
    output [6:0] HEX4,
    output [6:0] HEX5,
    output [6:0] HEX6,
    output [6:0] HEX7
);
    wire clk_1hz;

    wire btn_reset, btn_unit_sel, btn_up, btn_down;
    wire prio_reset, prio_unit_sel, prio_up, prio_down;

    wire rst_all;
    wire freeze_time;
    wire up_pulse, down_pulse, reset_pulse;
    wire [7:0] blink_ctrl;

    wire [2:0] sec_ctrl, min_ctrl, hour_ctrl, day_ctrl, month_ctrl, year_ctrl;

    wire [3:0] sec0, sec1;
    wire [3:0] min0, min1;
    wire [3:0] hour0, hour1;
    wire [3:0] day0, day1;
    wire [3:0] month0, month1;
    wire [3:0] year0, year1, year2, year3;
    wire carry_sec, carry_min, carry_hour, carry_day, carry_month, carry_year;
    wire [5:0] max_day;

    wire [31:0] bcd_time_0; //hh/mm/ss
    wire [31:0] bcd_time_1; //yyyy/mm/dd
    wire [55:0] seg_bus;

    gen_1hz_clk u_clk_div (
        .clk    (clk),
        .rst_n  (rst_n),
        .clk_1hz(clk_1hz)
    );

    debounce_button u_db_reset (
        .clk(clk), .rst_n(rst_n),
        .btn_in(~KEY[0]), .btn_out(btn_reset)
    );
    debounce_button u_db_unit_sel (
        .clk(clk), .rst_n(rst_n),
        .btn_in(~KEY[1]), .btn_out(btn_unit_sel)
    );
    debounce_button u_db_up (
        .clk(clk), .rst_n(rst_n),
        .btn_in(~KEY[2]), .btn_out(btn_up)
    );
    debounce_button u_db_down (
        .clk(clk), .rst_n(rst_n),
        .btn_in(~KEY[3]), .btn_out(btn_down)
    );
    button_priority u_btn_prio (
        .btn_reset(btn_reset),
        .btn_unit_sel(btn_unit_sel),
        .btn_up(btn_up),
        .btn_down(btn_down),
        .prio_reset(prio_reset),
        .prio_unit_sel(prio_unit_sel),
        .prio_up(prio_up),
        .prio_down(prio_down)
    );

    controller u_ctrl (
        .clk(clk),
        .rst_n(rst_n),
        .btn_reset(prio_reset),
        .btn_unit_sel(prio_unit_sel),
        .btn_up(prio_up),
        .btn_down(prio_down),
        .sw_mode(SW),
        .rst_all(rst_all),
        .freeze_time(freeze_time),
        .up_pulse(up_pulse),
        .down_pulse(down_pulse),
        .reset_pulse(reset_pulse),
        .blink_ctrl(blink_ctrl)
    );

    time_edit_decoder u_edit_decoder (
        .up_pulse(up_pulse),
        .down_pulse(down_pulse),
        .reset_pulse(reset_pulse),
        .freeze_time(freeze_time),
        .sw_mode(SW),
        .blink_ctrl(blink_ctrl),
        .sec_ctrl(sec_ctrl),
        .min_ctrl(min_ctrl),
        .hour_ctrl(hour_ctrl),
        .day_ctrl(day_ctrl),
        .month_ctrl(month_ctrl),
        .year_ctrl(year_ctrl)
    );

    sec_counter u_sec (
        .clk(clk),
        .clk_1hz(clk_1hz),
        .rst_n(rst_n & ~rst_all),
        .freeze_time(freeze_time),
        .edit_ctrl(sec_ctrl),
        .sec0(sec0),
        .sec1(sec1),
        .carry_sec(carry_sec)
    );
    min_counter u_min (
        .clk(clk),
        .clk_1hz(clk_1hz),
        .rst_n(rst_n & ~rst_all),
        .carry_sec(carry_sec),
        .freeze_time(freeze_time),
        .edit_ctrl(min_ctrl),
        .min0(min0),
        .min1(min1),
        .carry_min(carry_min)
    );
    hour_counter u_hour (
        .clk(clk),
        .clk_1hz(clk_1hz),
        .rst_n(rst_n & ~rst_all),
        .freeze_time(freeze_time),
        .edit_ctrl(hour_ctrl),
        .carry_min(carry_min),
        .hour0(hour0),
        .hour1(hour1),
        .carry_hour(carry_hour)
    );
    day_handle u_day_handle (
        .month1(month1),
        .month0(month0),
        .year3(year3),
        .year2(year2),
        .year1(year1),
        .year0(year0),
        .max_day(max_day)
    );
    day_counter u_day (
        .clk(clk),
        .clk_1hz(clk_1hz),
        .rst_n(rst_n & ~rst_all),
        .carry_hour(carry_hour),
        .freeze_time(freeze_time),
        .edit_ctrl(day_ctrl),
        .max_day(max_day),
        .day0(day0),
        .day1(day1),
        .carry_day(carry_day)
    );
    month_counter u_month (
        .clk(clk),
        .clk_1hz(clk_1hz),
        .rst_n(rst_n & ~rst_all),
        .carry_day(carry_day),
        .freeze_time(freeze_time),
        .edit_ctrl(month_ctrl),
        .month0(month0),
        .month1(month1),
        .carry_month(carry_month)
    );
    year_counter u_year (
        .clk(clk),
        .clk_1hz(clk_1hz),
        .rst_n(rst_n & ~rst_all),
        .carry_month(carry_month),
        .freeze_time(freeze_time),
        .edit_ctrl(year_ctrl),
        .year3(year3),
        .year2(year2),
        .year1(year1),
        .year0(year0),
        .carry_year(carry_year)
    );

    assign bcd_time_0 = {8'b0, hour1, hour0, min1, min0, sec1, sec0};
    assign bcd_time_1 = {year3,year2,year1,year0,month1,month0,day1,day0};
    bcd32_to_7seg8 u_bcd_to_seg (
        .bcd_in (SW?bcd_time_1:bcd_time_0),
        .seg_out(seg_bus)
    );
    blink_led u_blink (
        .clk_1hz(clk_1hz),
        .rst_n(rst_n),
        .seg_in(seg_bus),
        .blink_ctrl(blink_ctrl),
        .hex0(HEX0),
        .hex1(HEX1),
        .hex2(HEX2),
        .hex3(HEX3),
        .hex4(HEX4),
        .hex5(HEX5),
        .hex6(HEX6),
        .hex7(HEX7)
    );

endmodule