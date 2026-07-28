//`include "scr_environment.sv"
//`include "scr_base_unit.sv"
// ... orice alt fisier de care depinde environment
constraint scr_packet::keep_address_fixed { addr == 0; }

program test_address0_only;
   scr_environment env;
   initial begin

     env=new(50,"Environment",20);
     env.din_generator.current_packet.cmd_dist.constraint_mode(0);

     $display("RUNNING ENV.RUN");
     env.run();
   end
endprogram