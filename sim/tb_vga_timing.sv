`timescale 1ns/1ps
module tb_vga_timing;
    logic clk = 0;
    always #20 clk = ~clk;
    wire [9:0] x, y;
    wire active, hs_n, vs_n;
    integer hlow = 0, vlow = 0, visible = 0;
    vga_timing dut (.*);
    initial begin
        for (integer i = 0; i < 420000; i++) begin
            @(negedge clk);
            if (x != ((i+1)%800) || y != (((i+1)/800)%525))
                $fatal(1, "Incorrect pixel position");
            if (!hs_n) hlow++;
            if (!vs_n) vlow++;
            if (active) visible++;
        end
        if (hlow != 96*525 || vlow != 2*800 || visible != 640*480)
            $fatal(1, "Incorrect frame timing");
        $display("PASS: VGA frame timing");
        $finish;
    end
endmodule
