program test_write_read;
   scr_environment env;
   initial begin

     env=new(50,"Environment",20);
     $display("RUNNING ENV.RUN");
     env.din_generator.current_packet.cmd_dist.constraint_mode(0);

     env.run();
   end
endprogram