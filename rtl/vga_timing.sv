// 640x480 VGA timing at nominal 25 MHz (59.5 Hz).
module vga_timing (
    input  logic       clk,
    output logic [9:0] x,
    output logic [9:0] y,
    output logic       active,
    output logic       hs_n,
    output logic       vs_n
);
    localparam int H_VISIBLE = 640, H_FRONT = 16, H_SYNC = 96, H_TOTAL = 800;
    localparam int V_VISIBLE = 480, V_FRONT = 10, V_SYNC = 2, V_TOTAL = 525;

    initial begin
        x = 10'd0;
        y = 10'd0;
    end

    always_ff @(posedge clk) begin
        if (x == H_TOTAL - 1) begin
            x <= 10'd0;
            if (y == V_TOTAL - 1)
                y <= 10'd0;
            else
                y <= y + 10'd1;
        end else begin
            x <= x + 10'd1;
        end
    end

    assign active = (x < H_VISIBLE && y < V_VISIBLE);
    assign hs_n = !((x >= H_VISIBLE + H_FRONT) &&
                    (x < H_VISIBLE + H_FRONT + H_SYNC));
    assign vs_n = !((y >= V_VISIBLE + V_FRONT) &&
                    (y < V_VISIBLE + V_FRONT + V_SYNC));
endmodule
