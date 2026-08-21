// Behavioral Modeling
// F(A,B,C,D) = Sum(0,2,4,9)
module F_behav(input A,B,C,D, output reg F);
    always @(*) begin
        case ({A,B,C,D})
            4'b0000, // m0
            4'b0010, // m2
            4'b0100, // m4
            4'b1001: // m9
                F = 1;
            default:
                F = 0;
        endcase
    end
endmodule
