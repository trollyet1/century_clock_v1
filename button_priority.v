module button_priority (
    input  wire btn_reset,
    input  wire btn_unit_sel,
    input  wire btn_up,
    input  wire btn_down,
    output reg  prio_reset,
    output reg  prio_unit_sel,
    output reg  prio_up,
    output reg  prio_down
);
    always @(*) begin
        prio_reset    = 1'b0;
        prio_unit_sel = 1'b0;
        prio_up       = 1'b0;
        prio_down     = 1'b0;

        case (1'b1)
            btn_reset:    prio_reset    = 1'b1;
            btn_unit_sel: prio_unit_sel = 1'b1;
            btn_up:       prio_up       = 1'b1;
            btn_down:     prio_down     = 1'b1;
        endcase
    end
endmodule