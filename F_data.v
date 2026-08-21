// Dataflow Modeling
// F(A,B,C,D) = Sum(0,2,4,9)
module F_data(input A,B,C,D, output F);
    assign F = (~A & ~B & ~D)      // A'B'D'
             | (~A & ~C & ~D)      // A'C'D'
             | ( A & ~B & ~C & D); // AB'C'D
endmodule
