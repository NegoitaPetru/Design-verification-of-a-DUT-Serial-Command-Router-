program test_silent_drop;
   scr_environment env;
   initial begin

     env=new(50,"Environment",20);
     $display("RUNNING ENV.RUN");
     env.run();
   end
endprogram