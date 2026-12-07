// Eight six-letter aviation words. Fully combinational ROM.
module word_rom (
    input  logic [2:0] word_id,
    input  logic [2:0] position,
    output logic [7:0] letter
);
    always_comb begin
        letter = "A";
        case ({word_id, position})
            6'd0: letter = "R";
            6'd1: letter = "U";
            6'd2: letter = "N";
            6'd3: letter = "W";
            6'd4: letter = "A";
            6'd5: letter = "Y";
            6'd8: letter = "F";
            6'd9: letter = "L";
            6'd10: letter = "I";
            6'd11: letter = "G";
            6'd12: letter = "H";
            6'd13: letter = "T";
            6'd16: letter = "P";
            6'd17: letter = "I";
            6'd18: letter = "L";
            6'd19: letter = "O";
            6'd20: letter = "T";
            6'd21: letter = "S";
            6'd24: letter = "R";
            6'd25: letter = "A";
            6'd26: letter = "D";
            6'd27: letter = "A";
            6'd28: letter = "R";
            6'd29: letter = "S";
            6'd32: letter = "E";
            6'd33: letter = "N";
            6'd34: letter = "G";
            6'd35: letter = "I";
            6'd36: letter = "N";
            6'd37: letter = "E";
            6'd40: letter = "A";
            6'd41: letter = "I";
            6'd42: letter = "R";
            6'd43: letter = "W";
            6'd44: letter = "A";
            6'd45: letter = "Y";
            6'd48: letter = "J";
            6'd49: letter = "E";
            6'd50: letter = "T";
            6'd51: letter = "W";
            6'd52: letter = "A";
            6'd53: letter = "Y";
            6'd56: letter = "W";
            6'd57: letter = "I";
            6'd58: letter = "N";
            6'd59: letter = "G";
            6'd60: letter = "E";
            6'd61: letter = "D";
            default: letter = "A";
        endcase
    end
endmodule
