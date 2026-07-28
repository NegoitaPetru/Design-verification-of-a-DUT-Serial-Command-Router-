class scr_din_bfm extends scr_base_unit;
  
  scr_packet_channel packet_mbox;
  int latency;
  int timeout;
  virtual input_intf.drv smp_drv;
  virtual input_intf.rcv smp_rcv;
  virtual reset_intf.rcv smp_reset;  
  
  function new(scr_packet_channel packet_mbox,
               virtual input_intf.drv smp_drv,
               virtual input_intf.rcv smp_rcv,
               virtual reset_intf.rcv smp_reset,
               string name,
               int id);
    super.new(name,id);
    this.packet_mbox = packet_mbox;
    this.smp_drv = smp_drv;
    this.smp_rcv = smp_rcv;
    this.smp_reset = smp_reset;
    this.latency = 0;
    this.timeout = 40;
  endfunction : new
  
  task run();
    scr_packet current_packet;
    $display("[%0t] %s Starting to drive packets...", $time, super.name);
    
    forever begin
      packet_mbox.get(current_packet);
      if(current_packet == null)break;
      	drive_packet(current_packet);
    end
  endtask : run
  
  task drive_packet(scr_packet pkt);
    latency = 0;
    //$display("------ SENDING pkt %0d ------",pkt.id);
    while(smp_reset.rcv_cb.rst == 1)
      @(smp_reset.rcv_cb);
    //$display("[%0t] reset check done", $time);
	
    while((smp_rcv.rcv_cb.busy == 1))
      @(smp_rcv.rcv_cb);
    //$display("[%0t] busy check done", $time);
    @(smp_rcv.rcv_cb);

    smp_drv.drv_cb.packet_valid <= 1'b1;

    //trimitem pkt
    //header
    //$display("[%0t] rst=%0b, sending header for pkt %0d", 
    //      $time, smp_reset.rcv_cb.rst, pkt.id);
    smp_drv.drv_cb.data <= {pkt.cmd,pkt.addr,pkt.length};
    	@(smp_rcv.rcv_cb);
    //$display("[%0t] header sent(cmd=%0d, addr=%0d, length=%0d)", $time,pkt.cmd,pkt.addr,pkt.length);

    //payload
    for(int i=0;i<pkt.data.size();i++) begin
    	smp_drv.drv_cb.data <= pkt.data[i];
        @(smp_rcv.rcv_cb);
    end
    //$display("[%0t] payload sent", $time);

    smp_drv.drv_cb.packet_valid <= 1'b0;


    //parity
    smp_drv.drv_cb.data <= pkt.parity;
    	@(smp_rcv.rcv_cb);
    //$display("[%0t] parity sent", $time);
    //$display("[%0t] computed parity %0h", $time,pkt.compute_parity());
    //$display("--------------");
    
    smp_drv.drv_cb.data <= 8'h00;
    @(smp_rcv.rcv_cb);

    while(smp_rcv.rcv_cb.busy == 1) begin
      //$display("[%0t] Waiting busy... latency=%0d", $time, latency);

      latency++;
      @(smp_rcv.rcv_cb);
      if(latency > timeout) begin
        $error("TIMEOUT: the DUT has an internal problem");
        return;
      end
    end
    
    
    
  endtask : drive_packet
  
endclass : scr_din_bfm