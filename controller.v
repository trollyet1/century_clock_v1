module controller (
    input clk,
    input rst_n,
    input btn_reset,
    input btn_unit_sel,
    input btn_up,
    input btn_down,
    input  sw_mode,// switch chọn kiểu hiển thị
    output reg rst_all,       // reset toàn bộ
    output reg freeze_time,   // đóng băng thời gian
    output reg up_pulse,
    output reg down_pulse,
    output reg reset_pulse,
    output reg [7:0] blink_ctrl // mask điều khiển blink 0 là bình thường 1 là nháy 
);
    localparam [2:0] 
        NORMAL    = 3'b000,
        RESET_ALL = 3'b001,
        UNIT0     = 3'b010,
        UNIT1     = 3'b011,
        UNIT2     = 3'b100;

    reg [2:0] state, next_state;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) state <= NORMAL;
        else state <= next_state;
    end

    // next state logic
    always @(*) begin
        next_state = state;
        case (state)
            NORMAL: begin
                if (btn_reset)  next_state = RESET_ALL;
                else if (btn_unit_sel) next_state = UNIT0;
            end
            RESET_ALL: next_state = NORMAL;
            UNIT0: if (btn_unit_sel) next_state = UNIT1;
            UNIT1: if (btn_unit_sel) next_state = UNIT2;
            UNIT2: if (btn_unit_sel) next_state = NORMAL;
        endcase
    end

    // output logic
    always @(*) begin
        rst_all     = 0;
        freeze_time = 0;
        up_pulse    = 0;
        down_pulse  = 0;
        reset_pulse = 0;
        blink_ctrl  = 8'b00000000;
        case (state)
            NORMAL: begin
                freeze_time = 0;
                blink_ctrl  = 8'b00000000;
            end
            RESET_ALL: begin
                rst_all     = 1;
                blink_ctrl  = 8'b00000000;
            end
            UNIT0: begin
                freeze_time = 1;
                blink_ctrl  = 8'b00000011;
                if (btn_up)    up_pulse = 1;
                if (btn_down)  down_pulse = 1;
                if (btn_reset) reset_pulse = 1;
            end
            UNIT1: begin
                freeze_time = 1;
                blink_ctrl  = 8'b00001100;
                if (btn_up)    up_pulse = 1;
                if (btn_down)  down_pulse = 1;
                if (btn_reset) reset_pulse = 1;
            end
            UNIT2: begin
                freeze_time = 1;
                blink_ctrl  = 8'b11110000;
                if (btn_up)    up_pulse = 1;
                if (btn_down)  down_pulse = 1;
                if (btn_reset) reset_pulse = 1;
            end
        endcase
    end
endmodule


