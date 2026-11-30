module circuit (
    input wire clk, reset, request,
    input wire [7:0] address,
    output wire ready,
    output reg response, hit,
    output reg [7:0] data,
    output wire memory_request,
    output wire [7:0] memory_address,
    input wire memory_valid,
    input wire [7:0] memory_data
);
    reg [7:0] cache [0:15];
    reg [3:0] tag [0:3];
    reg [3:0] line_valid;
    reg [7:0] requested_address, refill_data;
    reg [1:0] word_index;
    reg busy;
    assign ready=!busy;
    assign memory_request=busy;
    assign memory_address={requested_address[7:2],word_index};
    always @(posedge clk) begin
        if(reset) begin
            line_valid<=0; busy<=0; data<=0; response<=0; hit<=0;
            word_index<=0; requested_address<=0; refill_data<=0;
        end else begin
            response<=0;
            hit<=0;
            if(!busy && request) begin
                if(line_valid[address[3:2]] && tag[address[3:2]]==address[7:4]) begin
                    data<=cache[address[3:0]]; response<=1; hit<=1;
                end else begin
                    busy<=1; requested_address<=address; word_index<=0;
                end
            end else if(busy && memory_valid) begin
                cache[{requested_address[3:2],word_index}]<=memory_data;
                if(word_index==requested_address[1:0]) refill_data<=memory_data;
                if(word_index==3) begin
                    line_valid[requested_address[3:2]]<=1;
                    tag[requested_address[3:2]]<=requested_address[7:4];
                    data<=requested_address[1:0]==3?memory_data:refill_data;
                    response<=1; busy<=0;
                end else word_index<=word_index+2'd1;
            end
        end
    end
endmodule
