class scr_din_generator extends scr_base_unit;
  
  int max_number_of_packets;
  int packets_ctr;
  
  scr_packet_channel packet_mbox;
  scr_packet current_packet;
  
  function new(scr_packet_channel packet_mbox,
               int max_number_of_packets,
               string name,
               int id);
    super.new(name,id);
    current_packet = new;
    
    this.packet_mbox = packet_mbox;
    this.max_number_of_packets = max_number_of_packets;
  endfunction : new
  
  task run();
    scr_packet pkt2send;
    
    $display("[%0t] %s Starting to generate %0d packets...", $time,
            super.name, max_number_of_packets);
    
    while(packets_ctr < max_number_of_packets) begin
      pkt2send = get_packet(packets_ctr);
      pkt2send.display("DIN_GENERATOR");
      packet_mbox.put(pkt2send);
      packets_ctr++;
    end
    packet_mbox.put(null);
  endtask : run
  
  function scr_packet get_packet(int id);
    assert (this.current_packet.randomize()) else $error("Contradiction!");
    this.current_packet.post_randomize();
    current_packet.id = id;
    //current_packet.display("DATA IN GENERATOR");
    get_packet = current_packet.copy();
  endfunction : get_packet
  
endclass : scr_din_generator
  
  
  