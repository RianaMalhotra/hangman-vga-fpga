\`timescale 1ns/1ps
module tb_hangman_game;
    logic clk = 1'b0;
    always #5 clk = ~clk;
    logic next_pulse = 0, prev_pulse = 0, guess_pulse = 0, restart_pulse = 0;
    logic [2:0] random_word = 0;
    wire [2:0] word_id, misses;
    wire [25:0] guessed;
    wire [4:0] selected;
    wire [1:0] game_state;

    hangman_game dut (.*);

    task automatic tick_next;
        @(negedge clk); next_pulse = 1;
        @(negedge clk); next_pulse = 0;
    endtask
    task automatic tick_guess;
        @(negedge clk); guess_pulse = 1;
        @(negedge clk); guess_pulse = 0;
    endtask
    task automatic tick_restart;
        @(negedge clk); restart_pulse = 1;
        @(negedge clk); restart_pulse = 0;
    endtask
    task automatic move_to(input integer target);
        integer safety;
        begin
            safety = 0;
            while (selected != target && safety < 27) begin
                tick_next();
                safety = safety + 1;
            end
            if (selected != target) $fatal(1, "Cannot select letter %0d", target);
        end
    endtask
    task automatic guess_letter(input integer letter_index);
        begin
            move_to(letter_index);
            tick_guess();
        end
    endtask

    initial begin
        // Word 0 is RUNWAY. Correct guesses, including repeated letters.
        tick_restart();
        if (word_id !== 0 || misses !== 0) $fatal(1, "Reset failed");
        guess_letter(17); // R
        guess_letter(20); // U
        guess_letter(13); // N
        guess_letter(22); // W
        guess_letter(0);  // A
        guess_letter(24); // Y
        if (game_state !== 1) $fatal(1, "Expected WIN, got %0d", game_state);
        if (misses !== 0) $fatal(1, "Unexpected miss on perfect game");

        tick_restart();
        guess_letter(1);  // B, wrong
        tick_guess();     // repeat B: should not add a second miss
        if (misses !== 1) $fatal(1, "Duplicate guess counted");
        guess_letter(2);  // C
        guess_letter(3);  // D
        guess_letter(4);  // E
        guess_letter(5);  // F
        guess_letter(6);  // G
        if (misses !== 6 || game_state !== 2)
            $fatal(1, "Expected LOSS after six misses");
        tick_restart();
        if (game_state !== 0 || misses !== 0 || guessed !== 0)
            $fatal(1, "Restart did not clear game");
        $display("PASS: WIN, LOSS, duplicate guess, restart");
        $finish;
    end
endmodule
