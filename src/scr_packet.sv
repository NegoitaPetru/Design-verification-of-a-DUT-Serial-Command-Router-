class scr_packet;
  int id;
  
  rand bit[1:0] cmd;
  
  constraint cmd_dist { cmd dist {2'b00 := 2, 2'b01 := 2, 2'b10 := 2, 2'b11 := 4};}

  constraint lock_unlock_length {
    (cmd == 2'b11 && addr == 2'b11) -> (length == 1);
}
  rand bit[1:0] addr;
  constraint order_c {solve cmd before addr;}
  constraint keep_addr_inside { (cmd != 2'b11) -> (addr inside {[2'b00 : 2'b10]});}
  //constraint keep_addr_inside2 { (cmd == 2'b11) -> (addr == 2'b11);}

  constraint keep_address_fixed;
  
  rand bit[3:0] length;
  constraint order_a {solve addr before length;}
  constraint keep_length_inside { length inside {[1 : 15]};}
  
  rand bit[7:0] data [$];
  constraint order_l {solve length before data;}
  constraint keep_data_size {data.size()==length;}
  constraint lock_unlock_payload {(cmd == 2'b11 && addr == 2'b11) -> (data[0][7:6] inside {2'b00, 2'b01});}
  constraint lock_unlock_target {(cmd == 2'b11 && addr == 2'b11) -> (data[0][1:0] inside {2'b00, 2'b01, 2'b10});}
  bit[7:0] parity;
  
  function bit[7:0] compute_parity();
    compute_parity = {cmd,addr,length};
    foreach(data[i])
         compute_parity ^= data[i];
  endfunction : compute_parity
  
  function void post_randomize();
    parity = compute_parity();
    
  endfunction : post_randomize
  
  function void display(input string prefix);
    string str, ddata = "", command = "";
    foreach(this.data[i]) begin
    	str.hextoa(data[i]);
    	ddata = { ddata, " h'", str };
    end
    case(cmd)
      2'b00 : begin command = "WRITE";end
      2'b01 : begin command = "READ";end
      2'b10 : begin command = "INCREMENT";end
      2'b11 : begin
        case(addr)
          2'b11 : begin
            case(data[0][7:6])
              2'b00 : begin command = "LOCK";end
              2'b01 : begin command = "UNLOCK";end
              default : begin command = "??";end
            endcase
          end
          default : begin command = "RESET_SLAVE";end
        endcase
      end
    endcase
              
    $display("[%0t] %s : packet ID: %0d command is %s (%0d), address is h'%0h, data length is %0d, payload is %0s, parity is %0h", $time, prefix, id, command, cmd, addr, length, ddata, parity);
  endfunction : display
  
   function scr_packet copy();
      copy = new();
      copy.id = this.id;
      copy.cmd = this.cmd;
      copy.addr = this.addr;
      copy.length = this.length;
      foreach (this.data[i])
         copy.data.push_back(this.data[i]);
      copy.parity = this.parity;
   endfunction : copy


endclass : scr_packet
 
