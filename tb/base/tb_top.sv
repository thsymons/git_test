/** @file tb_top.sv */

`ifndef __TB_TOP
`define __TB_TOP

//------------------------------------------------------------------------------ {{{
//
// The following is Cirrus Logic Confidential Information. Copyright (c) 2009
// Cirrus Logic, Inc., all rights reserved.  This program is protected as an
// unpublished work under the Copyright Act of 1976 and the Computer Software
// Act of 1980.  This program is also considered a trade secret.  It is not to
// be disclosed or used by parties who have not received written authorization
// from Cirrus Logic, Inc.
//
//------------------------------------------------------------------------------
//
/** Top level testbench module containing instantation of dut instances and bindings
    to the dut module.  If multiple duts are connected, that should be done here.*/
//
//------------------------------------------------------------------------------ }}}

module tb_top();

  //-------------------------------------------------------------------------------------
  // Imports
  //-------------------------------------------------------------------------------------
`ifndef DUT_ONLY
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import demo_env_pkg::*;
  import demo_test_pkg::*;
  import clock_pkg::*;
  import crus_dpi_pkg::*;
  import crus_tcl_sv_util_pkg::*;

`ifndef TB_NO_VPI_END_OF_SIM_CB
  import "DPI-C" context function void dpiC_subscribe_end_of_sim();
  export "DPI-C" function sv_end_of_sim;
`endif // TB_NO_VPI_END_OF_SIM_CB

`endif // DUT_ONLY

  //-------------------------------------------------------------------------------------
  // Interface
  //-------------------------------------------------------------------------------------

  //-------------------------------------------------------------------------------------
  // TB objects
  //-------------------------------------------------------------------------------------

  //-------------------------------------------------------------------------------------
  // DUT
  //-------------------------------------------------------------------------------------
  demo_instance top_testbench();

`ifndef DUT_ONLY

  bind top_testbench demo_if chip_if_inst();

  //-------------------------------------------------------------------------------------
  // ConfigDB
  //-------------------------------------------------------------------------------------
  initial begin
    // Set to us(-6) with 3 digits after decimal point
    // precision (0.000 us so 1 ns precision) and suffix to "us"
    $timeformat(-6, 3, "us", 12);

    //Instance name must match name given to env
    uvm_config_db#(virtual demo_if)::set(null, "m_chip_env", "demo_if", top_testbench.chip_if_inst);


    //UVM test
    run_test();
  end

`ifndef TB_NO_VPI_END_OF_SIM_CB
  // inform the VPI about the tb_top instance, so that it can call back into this scope via the
  // DPI export function sv_end_of_sim() when we reach the end of the simulation.
  // This is because final blocks used to schedule this step don't always execute, depending on the
  // types of errors thrown by the sim.
  // See: https://docs.cirrus.com/display/VERIFA/Solution+to+non-executed+final+blocks
  // 2023_06_30, -cdemarco (see NOTE_on_$display_in_sv_end_of_sim)
  initial begin
    $display("tb_top: setting scope so that sv_end_of_sim can be called from the C-layer");
    dpiC_subscribe_end_of_sim();
  end

  // This is the DPI export that the VPI calls when the end of simulation is reached.
  // We use this to call final_function(), when xcelium exits without execute final blocks
  // when -errormax N is exceeeded.
  function void sv_end_of_sim();
    $display("tb_top: calling final_function from sv_end_of_sim");
    final_function();
  endfunction
`endif // TB_NO_VPI_END_OF_SIM_CB

  final begin // @DVT_LINTER_WAIVER disable do not use final blocks
    $display("tb_top: calling final_function from final block");
    final_function();
  end

  // The final_function() is where we place the call to uvm_test_top.pre_abort(), to be
  // executed at end of sim. This will be called by the sv_end_of_sim DPI export.
  bit final_function_called=0;
  function automatic void final_function();
    if (!final_function_called)
      begin
      uvm_root root = uvm_root::get();
      uvm_test uvm_test_top;

      final_function_called=1;
      $display("tb_top: Executing final_function");
      // Execute pre_abort() method in base test
      // NOTE: there is only one uvm_test_top, but it may not be the first entry in the root.top_levels array)
       foreach(root.top_levels[i]) begin
         if ($cast(uvm_test_top, root.top_levels[i])) begin
           $display("tb_top: Calling uvm_test_top.pre_abort");
           uvm_test_top.pre_abort();
           break;
         end
       end
     end
  endfunction

`endif // DUT_ONLY
endmodule : tb_top

`endif

// ----------------------------------------
// 2023_06_30, -cdemarco (NOTE_on_$display_in_sv_end_of_sim)
// ----------------------------------------
// It's been observed that the `uvm_info message in the sv_end_of_sim DPI export SV-function
// is causing the error xmsim: *F,INTERR: INTERNAL EXCEPTION to be spuriously occurring at
// the end of the simulation. Therefore, that message is replaced with a $display to avoid
// crashing the simulator.

