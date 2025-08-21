module debounce_button(
    input clk,
    input rst_n,
    input btn_in,
    output reg btn_out
);

    reg [19:0] cnt;
    reg btn_sync_0, btn_sync_1;
    // đồng hồ hoá thời gian bằng 2ff
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            btn_sync_0 <= 0;
            btn_sync_1 <= 0;
        end else begin
            btn_sync_0 <= btn_in;
            btn_sync_1 <= btn_sync_0;
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt <= 0;
            btn_out <= 0;
        end else if (btn_sync_1 != btn_out) begin
            cnt <= cnt + 1;
            if (cnt == 20'hFFFFF) begin
                btn_out <= btn_sync_1;
                cnt <= 0;
            end
        end else begin
            cnt <= 0;
        end
    end
endmodule
