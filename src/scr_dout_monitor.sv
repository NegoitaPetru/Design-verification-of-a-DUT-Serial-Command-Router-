class scr_dout_monitor extends scr_base_unit;
  
  int pkt_ctr;
  mailbox #(bit[7:0])rdata_mbox;
  int number_of_packets;
  virtual output_intf.rcv smp_output;
  virtual reset_intf.rcv smp_reset;
  virtual input_intf.rcv smp_input;
  function new(virtual output_intf.rcv smp_output,
               virtual input_intf.rcv smp_input,
               virtual reset_intf.rcv smp_reset,
               mailbox #(bit[7:0])rdata_mbox,
               int number_of_packets,
               string name,
               int id);
    
    super.new(name,id);
    this.smp_output = smp_output;
    this.smp_input = smp_input;
    this.smp_reset = smp_reset;
    this.rdata_mbox = rdata_mbox;
    this.number_of_packets = number_of_packets;
    pkt_ctr = 0;

  endfunction : new
  
  task run();
    while(smp_reset.rcv_cb.rst)
      @(smp_reset.rcv_cb);
    
    while(pkt_ctr < number_of_packets)begin
      @(smp_input.rcv_cb);
      if(smp_input.rcv_cb.ready == 1'b1) begin
        rdata_mbox.put(smp_output.rcv_cb.rdata);
        $display("[%0t] %s : rdata is %0h",$time,name,smp_output.rcv_cb.rdata);
        pkt_ctr++;

      end else if(smp_input.rcv_cb.err == 1'b1)begin
        pkt_ctr++;
      end
      //$display("[%0t] %s : rdata is NULL",$time,name);
    end
  endtask : run
  
endclass : scr_dout_monitor