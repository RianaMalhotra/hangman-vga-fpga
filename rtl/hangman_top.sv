// DE1-SoC top level. KEY inputs are active low.
// KEY0: next letter, KEY1: previous, KEY2: guess, KEY3: new game.
// Add your board's official pin assignment .qsf before programming hardware.
module hangman_top (
    input  logic        CLOCK_50,
    input  logic [3:0]  KEY,
    output logic [9:0]  LEDR,
    output logic        VGA_CLK,
    output logic        VGA_HS,
    output logic        VGA_VS,
    output logic        VGA_BLANK_N,
    output logic        VGA_SYNC_N,
    output logic [7:0]  VGA_R,
    output logic [7:0]  VGA_G,
    output logic [7:0]  VGA_B
);
    logic clk25 = 1'b0;
    always_ff @(posedge CLOCK_50)
        clk25 <= ~clk25;

    logic [3:0] key_pulse;
    for (genvar k = 0; k < 4; k = k + 1) begin : g_button
        button_pulse button_filter (
            .clk(clk25), .pressed(~KEY[k]), .pulse(key_pulse[k])
        );
    end

    logic [15:0] random_lfsr = 16'hACE1;
    always_ff @(posedge clk25)
        random_lfsr <= {random_lfsr[14:0],
                        random_lfsr[15] ^ random_lfsr[13] ^
                        random_lfsr[12] ^ random_lfsr[10]};

    logic [2:0] word_id, misses;
    logic [25:0] guessed;
    logic [4:0] selected;
    logic [1:0] game_state;
    hangman_game game (
        .clk(clk25),
        .next_pulse(key_pulse[0]),
        .prev_pulse(key_pulse[1]),
        .guess_pulse(key_pulse[2]),
        .restart_pulse(key_pulse[3]),
        .random_word(random_lfsr[2:0]),
        .word_id(word_id), .guessed(guessed), .misses(misses),
        .selected(selected), .game_state(game_state)
    );

    logic [9:0] x, y;
    logic active;
    vga_timing timing (
        .clk(clk25), .x(x), .y(y), .active(active),
        .hs_n(VGA_HS), .vs_n(VGA_VS)
    );

    logic [7:0] red, green, blue;
    hangman_renderer graphics (
        .x(x), .y(y), .word_id(word_id), .guessed(guessed),
        .misses(misses), .selected(selected), .game_state(game_state),
        .red(red), .green(green), .blue(blue)
    );

    assign VGA_CLK = clk25;
    assign VGA_BLANK_N = active;
    assign VGA_SYNC_N = 1'b0;
    assign VGA_R = active ? red   : 8'd0;
    assign VGA_G = active ? green : 8'd0;
    assign VGA_B = active ? blue  : 8'd0;
    assign LEDR = {game_state, 5'd0, misses};
endmodule
