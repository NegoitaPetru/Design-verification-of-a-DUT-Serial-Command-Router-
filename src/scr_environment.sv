class scr_environment extends scr_base_unit;

  int number_of_packets;
  scr_base_unit units[$];
  
  scr_packet_channel packet_mbox,din_mbox; // pentru GEN/BFM | pentru DIN_MONITOR + SCBD
  mailbox #(bit[7:0]) dout_channel; // pentru DOUT_MONITOR + SCBD
  scr_reset_bfm reset_bfm;
  scr_din_generator din_generator;
  scr_din_bfm din_bfm;
  
  scr_din_monitor din_monitor;
  scr_dout_monitor dout_monitor;
  
  scr_scoreboard scoreboard;
  
  function new (int unsigned number_of_packets,
                  string name,
                  int id);
    super.new(name,id);
    this.number_of_packets=number_of_packets;
    this.packet_mbox = new();
    this.din_mbox = new();
    this.dout_channel = new();
    
    $display("BUILDING RESET_BFM");

    reset_bfm = new(top.reset_intf.drv,
                    "RESET_BFM",
                    0);
    units.push_back(reset_bfm);
    
    $display("BUILDING DIN_GENERATOR");
    din_generator = new(packet_mbox,
                        number_of_packets,
                        "DIN_GENERATOR",
                        1);
    units.push_back(din_generator);
    
    $display("BUILDING DIN_BFM");
    din_bfm = new(packet_mbox,
                  top.input_intf.drv,
                  top.input_intf.rcv,
                  top.reset_intf.rcv,
                  "DIN_BFM",
                  2);
    units.push_back(din_bfm);
    
    // monitors
    din_monitor = new(top.input_intf.rcv,
                      top.reset_intf.rcv,
                      din_mbox,
                      number_of_packets,
                      "DIN_MONITOR",
                      3);
    units.push_back(din_monitor);
    dout_monitor = new(top.output_intf.rcv,
      				   top.input_intf.rcv,
                       top.reset_intf.rcv,
                       dout_channel,
                       number_of_packets,
                       "DOUT_MONITOR",
                       4);
    units.push_back(dout_monitor);

    scoreboard = new("SCOREBOARD",5,
                     din_mbox,
                     dout_channel,
                     top.input_intf.rcv,
                     number_of_packets);
    units.push_back(scoreboard);
  endfunction: new

  task run();
    $display("unit[0]->%s",units[0].name);

    units[0].run();
    fork begin
    for(int i=1;i<units.size();i++) begin
		fork  
			automatic int k=i;
          	begin
              $display("unit[%0d]->%s",k,units[k].name);

              units[k].run();
            end
       join_none
    	end
    wait fork;
	
    end
    join
      testend();
  endtask: run
      
  task testend();
    if(scoreboard.pkts_ctr == number_of_packets) begin
      if(scoreboard.errors == 0)begin
      $display("-----------------------------");
      $display("TEST PASSED WITH ZERO ERRORS!");
      $display("-----------------------------");
    end
    else begin
      $display("-----------------------------");
      $display("TEST FAILED WITH %0d ERRORS!",scoreboard.errors);
      $display("-----------------------------");
    end
    end
  endtask : testend

endclass: scr_environment