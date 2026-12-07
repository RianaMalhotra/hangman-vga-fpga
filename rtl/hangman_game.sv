// Game state and input selection. All letters are ASCII A..Z.
module hangman_game (
    input  logic        clk,
    input  logic        next_pulse,
    input  logic        prev_pulse,
    input  logic        guess_pulse,
    input  logic        restart_pulse,
    input  logic [2:0]  random_word,
    output logic [2:0]  word_id,
    output logic [25:0] guessed,
    output logic [2:0]  misses,
    output logic [4:0]  selected,
    output logic [1:0]  game_state
);
    localparam logic [1:0] PLAYING = 2'd0, WON = 2'd1, LOST = 2'd2;

    wire [7:0] letters [0:5];
    for (genvar i = 0; i < 6; i = i + 1) begin : g_letters
        localparam logic [2:0] POSITION = i;
        word_rom rom (
            .word_id(word_id), .position(POSITION), .letter(letters[i])
        );
    end

    logic found, will_win;
    logic [7:0] chosen_letter;
    assign chosen_letter = 8'd65 + {3'd0, selected};

    always_comb begin
        found = 1'b0;
        will_win = 1'b1;
        for (int i = 0; i < 6; i = i + 1) begin
            if (letters[i] == chosen_letter)
                found = 1'b1;
            if (!(guessed[letters[i] - 8'd65] || letters[i] == chosen_letter))
                will_win = 1'b0;
        end
    end

    initial begin
        word_id    = 3'd0;
        guessed    = '0;
        misses     = 3'd0;
        selected   = 5'd0;
        game_state = PLAYING;
    end

    always_ff @(posedge clk) begin
        if (restart_pulse) begin
            word_id    <= random_word;
            guessed    <= '0;
            misses     <= 3'd0;
            selected   <= 5'd0;
            game_state <= PLAYING;
        end else if (game_state == PLAYING) begin
            if (next_pulse)
                selected <= (selected == 5'd25) ? 5'd0 : selected + 5'd1;
            else if (prev_pulse)
                selected <= (selected == 5'd0) ? 5'd25 : selected - 5'd1;

            // Ignore already-guessed letters, including repeated wrong guesses.
            if (guess_pulse && !guessed[selected]) begin
                guessed[selected] <= 1'b1;
                if (found) begin
                    if (will_win)
                        game_state <= WON;
                end else if (misses == 3'd5) begin
                    misses     <= 3'd6;
                    game_state <= LOST;
                end else begin
                    misses <= misses + 3'd1;
                end
            end
        end
    end
endmodule
