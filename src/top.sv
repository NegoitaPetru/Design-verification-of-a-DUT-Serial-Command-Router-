`include "router_top.v"

module top();
  reg clk;
  reg rst;
  reg [7:0] data;
  reg packet_valid;
  wire ready;
  wire err;
  wire busy;
  wire suspend_data_in;
  wire [7:0] rdata;
  
  router_top router_top1(.clk(clk),
                         .rst(rst),
                         .packet_valid(packet_valid),
                         .data(data),
                         .ready(ready),
                         .err(err),
                         .busy(busy),
                         .suspend_data_in(suspend_data_in),
                         .rdata(rdata));
  

  reset_intf reset_intf(
    .clk(clk),
    .rst(rst)
  );
  
  input_intf input_intf(
    .clk(clk),
    .ready(ready),
    .busy(busy),
    .err(err),
    .data(data),
    .packet_valid(packet_valid)
  );
  
  output_intf output_intf(
    .clk(clk),
    .rdata(rdata)
  );
  
  initial begin
    
     $dumpfile("dump.vcd");
     $dumpvars(0, top);
      clk = 0;
      forever begin
         #50 clk = !clk;
      end
   end
  
  
endmodule
