// Active-high button input -> single pulse after ~20 ms of stability.
// Assumes a 25 MHz clock. No external reset required on Cyclone V.
module button_pulse (
    input  logic clk,
    input  logic pressed,
    output logic pulse
);
    localparam logic [18:0] DEBOUNCE_TICKS = 19'd499999;
    logic [18:0] count = '0;
    logic stable = 1'b0;

    initial pulse = 1'b0;

    always_ff @(posedge clk) begin
        pulse <= 1'b0;
        if (pressed == stable) begin
            count <= '0;
        end else if (count == DEBOUNCE_TICKS) begin
            stable <= pressed;
            count <= '0;
            if (pressed)
                pulse <= 1'b1;
        end else begin
            count <= count + 19'd1;
        end
    end
endmodule
