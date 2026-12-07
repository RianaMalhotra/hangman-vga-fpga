// Combinational 640x480 RGB renderer. No framebuffer required.
module hangman_renderer (
    input  logic [9:0]  x, y,
    input  logic [2:0]  word_id,
    input  logic [25:0] guessed,
    input  logic [2:0]  misses,
    input  logic [4:0]  selected,
    input  logic [1:0]  game_state,
    output logic [7:0]  red, green, blue
);
    localparam logic [8*7-1:0] TITLE = "HANGMAN";
    localparam logic [8*8-1:0] CATEGORY = "AVIATION";
    localparam logic [8*44-1:0] HINT = "KEY0 NEXT  KEY1 PREV  KEY2 GUESS  KEY3 RESET";
    logic [8*14-1:0] status_line;
    always_comb begin
        case (game_state)
            2'd1: status_line = "YOU WIN       ";
            2'd2: status_line = "GAME OVER     ";
            default: status_line = "GUESS A LETTER";
        endcase
    end

    logic [2:0] word_pos;
    logic [7:0] word_letter;
    word_rom display_rom (
        .word_id(word_id), .position(word_pos), .letter(word_letter)
    );

    logic [7:0] character;
    logic [2:0] glyph_row, glyph_col;
    logic glyph_valid, glyph_pixel, word_glyph;
    logic [4:0] alphabet_index;
    integer index, local_x, local_y, keyboard_y, keyboard_col, keyboard_index;
    integer i, dx, dy, radius2;

    font5x7 font (
        .character(character), .row(glyph_row), .col(glyph_col),
        .pixel(glyph_pixel)
    );

    // Decide which character (if any) occupies the current pixel.
    always_comb begin
        character = " ";
        glyph_row = 3'd0;
        glyph_col = 3'd0;
        glyph_valid = 1'b0;
        word_glyph = 1'b0;
        alphabet_index = 5'd0;
        word_pos = 3'd0;
        index = 0;
        local_x = 0;
        local_y = 0;
        keyboard_y = 0;
        keyboard_col = 0;
        keyboard_index = 0;

        // Title: 7 characters, 4x scale.
        if (x >= 218 && x < 218 + 7*28 &&
            y >= 32 && y < 60) begin
            index = (int'(x)-218)/28;
            local_x = (int'(x)-218)%28;
            if (local_x < 20) begin
                character = TITLE[((7-1-index)*8) +: 8];
                glyph_col = local_x/4;
                glyph_row = (int'(y)-32)/4;
                glyph_valid = 1'b1;
            end
        end

        // Category.
        if (x >= 361 && x < 361 + 8*16 &&
            y >= 100 && y < 114) begin
            index = (int'(x)-361)/16;
            local_x = (int'(x)-361)%16;
            if (local_x < 10) begin
                character = CATEGORY[((8-1-index)*8) +: 8];
                glyph_col = local_x/2;
                glyph_row = (int'(y)-100)/2;
                glyph_valid = 1'b1;
            end
        end

        // Six mystery letters, revealing correct guesses or the lost word.
        if (x >= 320 && x < 596 && y >= 166 && y < 194) begin
            word_pos = (int'(x)-320)/46;
            local_x = (int'(x)-320)%46;
            if (word_pos < 6 && local_x >= 5 && local_x < 25 &&
                (guessed[word_letter - 8'd65] || game_state == 2'd2)) begin
                character = word_letter;
                glyph_col = (local_x-5)/4;
                glyph_row = (int'(y)-166)/4;
                glyph_valid = 1'b1;
                word_glyph = 1'b1;
            end
        end

        // Win/lose/playing message.
        if (x >= 342 && x < 342 + 14*17 &&
            y >= 250 && y < 264) begin
            index = (int'(x)-342)/17;
            local_x = (int'(x)-342)%17;
            if (local_x < 10) begin
                character = status_line[((13-index)*8) +: 8];
                glyph_col = local_x/2;
                glyph_row = (int'(y)-250)/2;
                glyph_valid = 1'b1;
            end
        end

        // Onscreen 26-letter keyboard, two rows of 13.
        if (x >= 34 && x < 606 &&
            ((y >= 330 && y < 370) || (y >= 380 && y < 420))) begin
            keyboard_y = (y < 370) ? 330 : 380;
            keyboard_col = (int'(x)-34)/44;
            keyboard_index = keyboard_col + ((keyboard_y == 380) ? 13 : 0);
            local_x = (int'(x)-34)%44;
            local_y = int'(y)-keyboard_y;
            if (keyboard_col < 13 && local_x >= 11 &&
                local_x < 26 && local_y >= 9 && local_y < 30) begin
                alphabet_index = keyboard_index;
                character = 8'd65 + keyboard_index;
                glyph_col = (local_x-11)/3;
                glyph_row = (local_y-9)/3;
                glyph_valid = 1'b1;
            end
        end

        // Controls footer, 1x scale.
        if (x >= 119 && x < 119 + 44*8 &&
            y >= 448 && y < 455) begin
            index = (int'(x)-119)/8;
            local_x = (int'(x)-119)%8;
            if (local_x < 5) begin
                character = HINT[((44-1-index)*8) +: 8];
                glyph_col = local_x;
                glyph_row = int'(y)-448;
                glyph_valid = 1'b1;
            end
        end
    end

    // Compose shapes and font pixels.
    always_comb begin
        red   = 8'h10;
        green = 8'h18;
        blue  = 8'h27;

        // Border
        if ((x >= 12 && x <= 627 && (y == 12 || y == 467)) ||
            (y >= 12 && y <= 467 && (x == 12 || x == 627))) begin
            red = 8'h45; green = 8'h55; blue = 8'h6B;
        end

        // Gallows
        if ((x >= 56 && x <= 270 && y >= 285 && y <= 290) ||
            (x >= 105 && x <= 111 && y >= 121 && y <= 287) ||
            (x >= 105 && x <= 230 && y >= 121 && y <= 127) ||
            (x >= 226 && x <= 230 && y >= 123 && y <= 152)) begin
            red = 8'hDD; green = 8'hE6; blue = 8'hF3;
        end

        // The six wrong guesses progressively draw the body.
        dx = int'(x) - 228;
        dy = int'(y) - 174;
        radius2 = dx*dx + dy*dy;
        if ((misses >= 1 && radius2 >= 18*18 && radius2 <= 21*21) ||
            (misses >= 2 && x >= 226 && x <= 230 && y >= 194 && y <= 248) ||
            (misses >= 3 && x >= 201 && x <= 229 && y >= 195 && y <= 223 &&
             (int'(x)+int'(y) >= 422 && int'(x)+int'(y) <= 428)) ||
            (misses >= 4 && x >= 227 && x <= 255 && y >= 195 && y <= 223 &&
             (int'(y)-int'(x) >= -35 && int'(y)-int'(x) <= -29)) ||
            (misses >= 5 && x >= 199 && x <= 230 && y >= 246 && y <= 278 &&
             (int'(x)+int'(y) >= 473 && int'(x)+int'(y) <= 479)) ||
            (misses >= 6 && x >= 226 && x <= 257 && y >= 246 && y <= 278 &&
             (int'(y)-int'(x) >= 16 && int'(y)-int'(x) <= 22))) begin
            red = 8'hFF; green = 8'hC2; blue = 8'h64;
        end

        // Word slots.
        if (x >= 320 && x < 596 && y >= 206 && y <= 209 &&
            ((int'(x)-320)%46) >= 2 && ((int'(x)-320)%46) < 29) begin
            red = 8'h88; green = 8'hA3; blue = 8'hBE;
        end

        // Attempts indicator: six small boxes, orange = used.
        for (i = 0; i < 6; i = i + 1) begin
            if (x >= 362 + i*28 && x < 381 + i*28 &&
                y >= 290 && y < 302) begin
                if (i < int'(misses)) begin
                    red = 8'hE5; green = 8'h65; blue = 8'h65;
                end else begin
                    red = 8'h37; green = 8'h92; blue = 8'h78;
                end
            end
        end

        // Alphabet tiles: selected letter highlighted, used ones dimmed.
        if (x >= 34 && x < 606 &&
            ((y >= 330 && y < 370) || (y >= 380 && y < 420))) begin
            if (((int'(x)-34)%44) < 40) begin
                if (keyboard_index < 26) begin
                    if (selected == keyboard_index && game_state == 2'd0) begin
                        red = 8'h28; green = 8'h65; blue = 8'h9B;
                    end else if (guessed[keyboard_index]) begin
                        red = 8'h38; green = 8'h37; blue = 8'h49;
                    end else begin
                        red = 8'h28; green = 8'h38; blue = 8'h50;
                    end
                end
            end
        end

        if (glyph_valid && glyph_pixel) begin
            if (word_glyph || game_state == 2'd1) begin
                red = 8'h86; green = 8'hEF; blue = 8'hAC;
            end else begin
                red = 8'hF6; green = 8'hF8; blue = 8'hFF;
            end
        end
    end
endmodule
