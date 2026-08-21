// Common Testbench
// Uncomment ONE dut line at a time to test that modeling style
module tb;
    reg A,B,C,D;
    wire F;

    // Choose ONE module at a time:
    //F_gate  dut(.A(A),.B(B),.C(C),.D(D),.F(F));
    //F_data  dut(.A(A),.B(B),.C(C),.D(D),.F(F));
    //F_behav dut(.A(A),.B(B),.C(C),.D(D),.F(F));
    F_cmos_only dut(.A(A),.B(B),.C(C),.D(D),.F(F)); // example

    integer i;
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0,tb);
        $display("A B C D | F");
        for (i=0; i<16; i=i+1) begin
            {A,B,C,D} = i[3:0];
            #5;
            $display("%b %b %b %b | %b", A,B,C,D,F);
        end
        $finish;
    end
endmodule
