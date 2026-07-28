class scr_din_monitor extends scr_base_unit;
  
  scr_packet current_packet;
  int number_of_packets;
  virtual input_intf.rcv smp_input;
  virtual reset_intf.rcv smp_reset;
  scr_packet_channel packet_mbox;
  int pkt_id;

  function new(virtual input_intf.rcv smp_input,
               virtual reset_intf.rcv smp_reset,
               scr_packet_channel packet_mbox,
               int number_of_packets,
               string name,
               int id);
    super.new(name,id);
    this.smp_input = smp_input;
    this.smp_reset = smp_reset;
    this.packet_mbox = packet_mbox;
    this.number_of_packets = number_of_packets;

    pkt_id = 0;
    
  endfunction : new
  
  task run();
    while(smp_reset.rcv_cb.rst)
      @(smp_reset.rcv_cb);
    
    while(pkt_id < number_of_packets)begin
      
      current_packet = new;
      
      if(smp_input.rcv_cb.packet_valid == 1'b1) begin
        current_packet.cmd = smp_input.rcv_cb.data[7:6];
        current_packet.addr = smp_input.rcv_cb.data[5:4];
        current_packet.length = smp_input.rcv_cb.data[3:0];
        
        @(smp_input.rcv_cb);
        
        for (int i = 0; i < current_packet.length; i++) begin

          current_packet.data.push_back(smp_input.rcv_cb.data);
          @(smp_input.rcv_cb);
        end
        
        current_packet.parity = smp_input.rcv_cb.data;
        current_packet.id = pkt_id;
        
        current_packet.display("DIN_MONITOR:");
        packet_mbox.put(current_packet);
        
        pkt_id++;
      end
      @(smp_input.rcv_cb);
    end
    
  endtask : run
  
endclass : scr_din_monitor