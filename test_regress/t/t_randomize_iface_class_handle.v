// DESCRIPTION: Verilator: Objects behind rand handles of interface class type are randomized
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Harry Duque
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

// Objects referenced through rand handles of interface class type are randomized
// with the containing object, honoring their own and inherited constraints.

interface class ibase;
  pure virtual function int id();
endclass

class root;
  rand int r;
  constraint c_r {r inside {[1 : 1000]};}
endclass

// Extends a class and implements an interface class
class imp_ext extends root implements ibase;
  rand int x;
  constraint c_x {x inside {[1 : 1000]};}
  virtual function int id();
    return 1;
  endfunction
endclass

// Only implements an interface class
class imp_only implements ibase;
  rand int y;
  constraint c_y {y inside {[2000 : 3000]};}
  virtual function int id();
    return 2;
  endfunction
endclass

class cont_fixed;
  rand ibase h[2];
endclass

class cont_dyn;
  rand ibase h[];
endclass

class cont_queue;
  rand ibase h[$];
endclass

class cont_assoc;
  rand ibase h[string];
endclass

module t;
  task automatic test_fixed;
    cont_fixed c = new;
    imp_ext e = new;
    imp_only o = new;
    int randomize_result;
    c.h[0] = e;
    c.h[1] = o;
    repeat (10) begin
      randomize_result = c.randomize();
      `checkd(randomize_result, 1);
      `checkd(e.x inside {[1 : 1000]}, 1'b1);
      `checkd(e.r inside {[1 : 1000]}, 1'b1);
      `checkd(o.y inside {[2000 : 3000]}, 1'b1);
    end
  endtask

  task automatic test_dyn;
    cont_dyn c = new;
    imp_ext e = new;
    imp_only o = new;
    int randomize_result;
    c.h = new[2];
    c.h[0] = e;
    c.h[1] = o;
    repeat (10) begin
      randomize_result = c.randomize();
      `checkd(randomize_result, 1);
      `checkd(e.x inside {[1 : 1000]}, 1'b1);
      `checkd(e.r inside {[1 : 1000]}, 1'b1);
      `checkd(o.y inside {[2000 : 3000]}, 1'b1);
    end
  endtask

  task automatic test_queue;
    cont_queue c = new;
    imp_ext e = new;
    imp_only o = new;
    int randomize_result;
    c.h.push_back(o);
    c.h.push_back(e);
    repeat (10) begin
      randomize_result = c.randomize();
      `checkd(randomize_result, 1);
      `checkd(e.x inside {[1 : 1000]}, 1'b1);
      `checkd(e.r inside {[1 : 1000]}, 1'b1);
      `checkd(o.y inside {[2000 : 3000]}, 1'b1);
    end
  endtask

  task automatic test_assoc;
    cont_assoc c = new;
    imp_ext e = new;
    imp_only o = new;
    int randomize_result;
    c.h["e"] = e;
    c.h["o"] = o;
    repeat (10) begin
      randomize_result = c.randomize();
      `checkd(randomize_result, 1);
      `checkd(e.x inside {[1 : 1000]}, 1'b1);
      `checkd(e.r inside {[1 : 1000]}, 1'b1);
      `checkd(o.y inside {[2000 : 3000]}, 1'b1);
    end
  endtask

  // Each container holds one object of each implementing class
  initial begin
    test_fixed();
    test_dyn();
    test_queue();
    test_assoc();
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
