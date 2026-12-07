// Simple synthesizable 5x7 pixel font, uppercase, 0-3, and spaces.
module font5x7 (
    input  logic [7:0] character,
    input  logic [2:0] row,
    input  logic [2:0] col,
    output logic       pixel
);
    logic [34:0] bitmap;
    always_comb begin
        bitmap = 35'd0;
        case (character)
            "0": bitmap = 35'h3a75ae62e;
            "1": bitmap = 35'h11842108e;
            "2": bitmap = 35'h3a211111f;
            "3": bitmap = 35'h78213043e;
            "A": bitmap = 35'h3a31fc631;
            "B": bitmap = 35'h7a31f463e;
            "C": bitmap = 35'h3e108420f;
            "D": bitmap = 35'h7a318c63e;
            "E": bitmap = 35'h7e10f421f;
            "F": bitmap = 35'h7e10f4210;
            "G": bitmap = 35'h3e10bc62f;
            "H": bitmap = 35'h4631fc631;
            "I": bitmap = 35'h7c842109f;
            "J": bitmap = 35'h1c4214a4c;
            "K": bitmap = 35'h4654c5251;
            "L": bitmap = 35'h42108421f;
            "M": bitmap = 35'h4775ac631;
            "N": bitmap = 35'h47359c631;
            "O": bitmap = 35'h3a318c62e;
            "P": bitmap = 35'h7a31f4210;
            "Q": bitmap = 35'h3a318d64d;
            "R": bitmap = 35'h7a31f5251;
            "S": bitmap = 35'h3e107043e;
            "T": bitmap = 35'h7c8421084;
            "U": bitmap = 35'h46318c62e;
            "V": bitmap = 35'h46318c544;
            "W": bitmap = 35'h4631ad6aa;
            "X": bitmap = 35'h462a22a31;
            "Y": bitmap = 35'h462a21084;
            "Z": bitmap = 35'h7c222221f;
            " ": bitmap = 35'h000000000;
            default: bitmap = 35'd0;
        endcase
        pixel = (row < 3'd7 && col < 3'd5)
              ? bitmap[34 - (int'(row) * 5 + int'(col))]
              : 1'b0;
    end
endmodule
