// Switch-Level CMOS Modeling (only pmos and nmos)
// F(A,B,C,D) = Sum(0,2,4,9)
module F_cmos_only(input A,B,C,D, output F);
    supply1 VDD; // logic 1 (power)
    supply0 VSS; // logic 0 (ground)

    // Inverters for needed complements
    wire nA, nC, nD;
    pmos (nA, VDD, A); nmos (nA, VSS, A); // nA = ~A
    pmos (nC, VDD, C); nmos (nC, VSS, C); // nC = ~C
    pmos (nD, VDD, D); nmos (nD, VSS, D); // nD = ~D

    // ---- Pull-Up Network (pMOS) ----
    wire s1a, s1b, s2a, s2b, s3a, s3b, s3c;

    // Stack S1 for (A+B+D)
    pmos (s1a, VDD, A);
    pmos (s1b, s1a, B);
    pmos (F, s1b, D);

    // Stack S2 for (A+C+D)
    pmos (s2a, VDD, A);
    pmos (s2b, s2a, C);
    pmos (F, s2b, D);

    // Stack S3 for (A'+B+C'+D')
    pmos (s3a, VDD, nA);
    pmos (s3b, s3a, B);
    pmos (s3c, s3b, C);   // FIX: was nC — term is AB'C'D, C is complemented (needs C=0), so pMOS gate must be C directly
    pmos (F, s3c, nD);

    // ---- Pull-Down Network (nMOS) ----
    // F' = (A+B+D)(A+C+D)(A' + B + C' + D')
    wire n1, n2;

    // Clause C1: (A + B + D)
    nmos (F, n1, A);
    nmos (F, n1, B);
    nmos (F, n1, D);

    // Clause C2: (A + C + D)
    nmos (n1, n2, A);
    nmos (n1, n2, C);
    nmos (n1, n2, D);

    // Clause C3: (A' + B + C + D')  [complement of term A.B'.C'.D]
    nmos (n2, VSS, nA);
    nmos (n2, VSS, B);
    nmos (n2, VSS, C);   // FIX: was nC — see explanation above the pull-up stack
    nmos (n2, VSS, nD);
endmodule
