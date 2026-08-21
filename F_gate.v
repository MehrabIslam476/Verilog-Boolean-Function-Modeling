// Gate-Level Modeling
// F(A,B,C,D) = Sum(0,2,4,9)
module F_gate(input A,B,C,D, output F);
    wire nA,nB,nC,nD,t1,t2,t3;

    not (nA,A);
    not (nB,B);
    not (nC,C);
    not (nD,D);

    and (t1,nA,nB,nD); // A'B'D'
    and (t2,nA,nC,nD); // A'C'D'
    and (t3,A,nB,nC,D); // AB'C'D

    or (F,t1,t2,t3); // F = t1 + t2 + t3
endmodule
