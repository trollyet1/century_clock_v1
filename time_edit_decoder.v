module time_edit_decoder (
    input up_pulse,
    input down_pulse,
    input reset_pulse,
    input freeze_time,
    input  sw_mode,
    input  [7:0] blink_ctrl,
    output reg [2:0] sec_ctrl,
    output reg [2:0] min_ctrl,
    output reg [2:0] hour_ctrl,
    output reg [2:0] day_ctrl,
    output reg [2:0] month_ctrl,
    output reg [2:0] year_ctrl
);
    wire [2:0] ctrl_bus = {reset_pulse, down_pulse, up_pulse};
    always @(*) begin
        sec_ctrl   = 3'b000;
        min_ctrl   = 3'b000;
        hour_ctrl  = 3'b000;
        day_ctrl   = 3'b000;
        month_ctrl = 3'b000;
        year_ctrl  = 3'b000;
        if (freeze_time) begin
            if (blink_ctrl[1:0] == 2'b11) begin
                if (sw_mode==0) begin
                    sec_ctrl = ctrl_bus;
                end else begin
                    day_ctrl = ctrl_bus;
                end
            end
            if (blink_ctrl[3:2] == 2'b11) begin
                if (sw_mode==0) begin
                    min_ctrl = ctrl_bus;
                end else begin
                    month_ctrl = ctrl_bus;
                end
            end
            if (blink_ctrl[7:4] == 4'b1111) begin
                if (sw_mode==0) begin
                    hour_ctrl = ctrl_bus;
                end else begin
                    year_ctrl = ctrl_bus;
                end
            end
        end
    end
endmodule