module gen_1hz_clk (
    input clk,
    input rst_n,
    output reg clk_1hz
);
    localparam frequency = 50_000_000; //tần số đồng hồ mạch fpaga
    reg [25:0] cnt; //tạm thời chạy max cho tần 67 Mhz
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt <= 0;
            clk_1hz <= 0;
        end else begin
            if (cnt == (frequency/2 - 1)) begin
                cnt <= 0;
                clk_1hz <= ~clk_1hz;
            end else
                cnt <= cnt + 1;
        end
    end
endmodule




