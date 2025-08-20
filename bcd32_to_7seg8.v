module bcd32_to_7seg8 (
    input  wire [31:0] bcd_in,   
    output wire [55:0] seg_out
);
    genvar i;
    generate
        for (i=1; i<= 8; i = i + 1) begin : gen_seg
            bcd_to_7seg u_bcd2seg (
                .bcd(bcd_in[i*4-1 -: 4]),
                .seg(seg_out[i*7-1 -: 7])
            );
        end
    endgenerate
endmodule