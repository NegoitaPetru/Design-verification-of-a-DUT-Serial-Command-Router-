program test_fallback_reset;
   scr_environment env;
   initial begin

     env=new(50,"Environment",20);
     env.din_generator.current_packet.lock_unlock_payload.constraint_mode(0);
     env.din_generator.current_packet.lock_unlock_target.constraint_mode(0);

     $display("RUNNING ENV.RUN");
     env.run();
   end
endprogram