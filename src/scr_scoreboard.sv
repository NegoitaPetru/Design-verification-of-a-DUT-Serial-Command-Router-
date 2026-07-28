class scr_scoreboard extends scr_base_unit;
  scr_packet_channel drv2scbd;
  mailbox #(bit[7:0])rcv2scbd;
  int number_of_packets;
  int pkts_ctr;
  int errors;
  virtual input_intf.rcv smp_input;
  
  function new(string name, int id,
               scr_packet_channel drv2scbd,
               mailbox #(bit[7:0])rcv2scbd,
               virtual input_intf.rcv smp_input,
               int number_of_packets);
    super.new(name,id);
    this.drv2scbd = drv2scbd;
    this.rcv2scbd = rcv2scbd;
    this.smp_input = smp_input;
    this.number_of_packets = number_of_packets;
    pkts_ctr = 0;
    errors = 0;
  endfunction : new
  
  task run();
    
    scr_packet drv_packet;
    bit[7:0] rcv_rdata = 0;
    int is_err = 0;
    
    
    bit[2:0] is_locked; // folosit pentru a tine evidenta lock-urilor
    bit[7:0]expected_rdata[3]; // smart queue pentru a stoca 3 valori anticipate de rdata

    drv_packet = new;
    while(smp_input.rcv_cb.busy==0)
      @(smp_input.rcv_cb);
    
    while(pkts_ctr < number_of_packets)begin
      while(smp_input.rcv_cb.busy)
        @(smp_input.rcv_cb);
      
      
      // ========================= READY ============================================
      if(smp_input.rcv_cb.ready)begin
        check_err_and_ready(smp_input.rcv_cb.ready, smp_input.rcv_cb.err);
        
        drv2scbd.get(drv_packet);
          
        rcv2scbd.get(rcv_rdata);
          case(drv_packet.cmd)
            // ----------------------------WRITE---------------------------------
            2'b00 : begin
              $display("[SCBD] cmd=%0d addr=%0d is_locked=%0b", drv_packet.cmd, drv_packet.addr, is_locked);
              check_illegal_address(drv_packet.addr,drv_packet.cmd);
              // este LOCKED registrul? 
              if(is_locked[drv_packet.addr] == 0)begin
                expected_rdata[drv_packet.addr] = compute_rdata(drv_packet); 
                
              end
              else begin
                $display("-------------------------");
                $display("SILENT DROP on packet %0d! (slave %0d)",drv_packet.id,drv_packet.addr);
                $display("-------------------------");
                
              end
            end
            
            //---------------------------READ------------------------------------------
            2'b01 : begin
              check_illegal_address(drv_packet.addr,drv_packet.cmd);
               
              // comparam rdata cu expected_rdata 
              
                if(rcv_rdata != expected_rdata[drv_packet.addr])begin
                  $error("ERROR: for cmd = READ, expected rdata = %0h, got rdata = %0h",expected_rdata[drv_packet.addr],rcv_rdata);
                  errors++;
                end 
              
            end
            //------------------------INCREMENT-----------------------------------------
            2'b10 : begin
              //$display("[SCBD] cmd=%0d addr=%0d is_locked=%0b", drv_packet.cmd, drv_packet.addr, is_locked);

              check_illegal_address(drv_packet.addr,drv_packet.cmd);
              
              // este LOCKED registrul? 
              if(is_locked[drv_packet.addr] == 0)begin
              	expected_rdata[drv_packet.addr] = increment_rdata(drv_packet,expected_rdata[drv_packet.addr]);

              end
              else begin
                $display("-------------------------");
                $display("SILENT DROP on packet %0d! (slave %0d)",drv_packet.id,drv_packet.addr);
                $display("-------------------------");

              end
            end
            
            //--------------------------RESET_SLAVE---------------------------
            2'b11 : begin
              case(drv_packet.addr)
                2'b00, 2'b01, 2'b10 : begin
                  is_locked[drv_packet.addr] = 0;
                  expected_rdata[drv_packet.addr] = 0;
                end
                
                2'b11 : begin
                  //LOCK
                  if(drv_packet.data[0][7:6] == 2'b00)begin
                	$display("-------------------------");
                    $display("[SCBD] LOCK slave %0d", drv_packet.data[0][1:0]);
                    $display("-------------------------");

                    is_locked[drv_packet.data[0][1:0]] = 1;
                    
                  end
                  //UNLOCK
                  else begin
                    $display("-------------------------");
                    $display("[SCBD] UNLOCK slave %0d", drv_packet.data[0][1:0]);
                    $display("-------------------------");

                    is_locked[drv_packet.data[0][1:0]] = 0;
                  end
                end
              endcase
            end
            
          endcase
          
        	
        
      	pkts_ctr++;
      end
      // ========================= ERR ============================================
      else if(smp_input.rcv_cb.err)begin
        is_err = 0;
        check_err_and_ready(smp_input.rcv_cb.ready, smp_input.rcv_cb.err);
        if(drv2scbd.try_get(drv_packet))begin
          // adresa ilegala
          if(drv_packet.cmd != 2'b11 && drv_packet.addr == 3)begin
            is_err++;
          end
          // paritate gresita
          if(drv_packet.compute_parity() != drv_packet.parity)begin
            is_err++;
          end
          //CHECKER
          if(is_err == 0)begin
            $error("ERROR: ERR sent even though it is a good packet!");
          	errors++;
          end
        end
      	pkts_ctr++;
      end
    end

    
  endtask : run
        
  function bit[7:0] compute_rdata(scr_packet pkt);
	compute_rdata = 0;
    foreach(pkt.data[i])
    	compute_rdata ^= pkt.data[i];        
  endfunction : compute_rdata
    
  
  function bit[7:0] increment_rdata(scr_packet pkt, bit[7:0] rdata);
            increment_rdata = (rdata + pkt.data[pkt.data.size()-1])% 256;
  endfunction : increment_rdata
  
  
  task check_err_and_ready(bit ready, bit err);
    if(err && ready)begin
    	$error("PROTOCOL ERROR: ready and err are both 1!");
        errors++;
    end
  endtask : check_err_and_ready
  
  task check_illegal_address(bit[1:0]addr,bit[1:0]cmd);
    if(addr == 3 && cmd != 3)begin
    	$error("ERROR: illegal address for command %0d!",cmd);
		errors++;
    end
  endtask : check_illegal_address
endclass : scr_scoreboard



