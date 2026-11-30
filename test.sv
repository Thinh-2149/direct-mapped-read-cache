module test;
    reg clk=0,reset=1,request=0,memory_valid=0;
    reg [7:0] address=0;
    wire [7:0] data,memory_address;
    wire ready,response,hit,memory_request;
    wire [7:0] memory_data=memory_address*8'd29+8'd37;
    circuit dut(.*);
    always #5 clk=~clk;
    task tick; begin @(posedge clk); #1; end endtask
    task read_case(input [7:0] addr,input expected_hit);
        integer beats;
        reg [7:0] expected;
        begin
            expected=addr*8'd29+8'd37; address=addr; request=1; tick; request=0;
            if(!expected_hit) begin
                if(ready) $fatal(1,"miss response too early");
                tick; if(!memory_request || memory_address!=={addr[7:2],2'd0}) $fatal(1,"wait");
                memory_valid=1;
                for(beats=0;beats<4;beats=beats+1) begin
                    if(memory_address!=={addr[7:2],beats[1:0]}) $fatal(1,"refill address");
                    tick;
                end
                memory_valid=0;
            end
            if(!ready || !response || hit!==expected_hit || data!==expected) $fatal(1,"cache address %h",addr);
        end
    endtask
    initial begin
        $dumpfile("trace.vcd"); $dumpvars(0,test);
        tick; reset=0;
        read_case(0,0); read_case(1,1); read_case(16,0); read_case(0,0);
        read_case(255,0); read_case(252,1); read_case(1,1);
        $display("PASS cache"); $finish;
    end
endmodule
