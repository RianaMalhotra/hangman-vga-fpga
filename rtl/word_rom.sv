// Eight six-letter general words. Fully combinational ROM.
module word_rom (
    input  logic [2:0] word_id,
    input  logic [2:0] position,
    output logic [7:0] letter
);
    always_comb begin
        letter = "A";
        case ({word_id, position})
            6'd0: letter = "P";
            6'd1: letter = "U";
            6'd2: letter = "Z";
            6'd3: letter = "Z";
            6'd4: letter = "L";
            6'd5: letter = "E";
            6'd8: letter = "P";
            6'd9: letter = "L";
            6'd10: letter = "A";
            6'd11: letter = "N";
            6'd12: letter = "E";
            6'd13: letter = "T";
            6'd16: letter = "G";
            6'd17: letter = "A";
            6'd18: letter = "R";
            6'd19: letter = "D";
            6'd20: letter = "E";
            6'd21: letter = "N";
            6'd24: letter = "O";
            6'd25: letter = "R";
            6'd26: letter = "A";
            6'd27: letter = "N";
            6'd28: letter = "G";
            6'd29: letter = "E";
            6'd32: letter = "F";
            6'd33: letter = "O";
            6'd34: letter = "R";
            6'd35: letter = "E";
            6'd36: letter = "S";
            6'd37: letter = "T";
            6'd40: letter = "C";
            6'd41: letter = "A";
            6'd42: letter = "S";
            6'd43: letter = "T";
            6'd44: letter = "L";
            6'd45: letter = "E";
            6'd48: letter = "P";
            6'd49: letter = "E";
            6'd50: letter = "N";
            6'd51: letter = "C";
            6'd52: letter = "I";
            6'd53: letter = "L";
            6'd56: letter = "M";
            6'd57: letter = "O";
            6'd58: letter = "N";
            6'd59: letter = "K";
            6'd60: letter = "E";
            6'd61: letter = "Y";
            default: letter = "A";
        endcase
    end
endmodule
