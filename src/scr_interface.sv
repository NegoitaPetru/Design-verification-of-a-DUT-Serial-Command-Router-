interface reset_intf(
    input wire clk,
    output logic rst
);
  
  clocking drv_cb@(posedge clk);
    output rst;
  endclocking
  modport drv(clocking drv_cb, input clk);
    
  
  clocking rcv_cb@(posedge clk);
    input rst;
  endclocking
  modport rcv(clocking rcv_cb, input clk);
    
endinterface : reset_intf
    
    
interface input_intf(
  input wire clk,
  input bit ready,
  input bit busy,
  input bit err,
  output bit[7:0] data,
  output bit packet_valid
);
  
  clocking drv_cb@(negedge clk);
    output data;
    output packet_valid;
  endclocking
  modport drv(clocking drv_cb, input clk);
    
  clocking rcv_cb@(negedge clk);
    input ready;
    input busy;
    input err;
    input data;
    input packet_valid;
  endclocking
  modport rcv(clocking rcv_cb, input clk);
    
endinterface : input_intf
    
interface output_intf(
  input wire clk,
  input wire[7:0] rdata
);
  clocking rcv_cb@(negedge clk);
    input rdata;
  endclocking
  modport rcv(clocking rcv_cb, input clk);
    
endinterface : output_intf
 
  
  
      
  