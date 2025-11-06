//------------------------------------------------------------------------------ {{{
//
// The following is Cirrus Logic Confidential Information. Copyright (c) 2015
// Cirrus Logic, Inc., all rights reserved.  This program is protected as an
// unpublished work under the Copyright Act of 1976 and the Computer Software
// Act of 1980.  This program is also considered a trade secret.  It is not to
// be disclosed or used by parties who have not received written authorization
// from Cirrus Logic, Inc.
//
//------------------------------------------------------------------------------
//
// Description: Control assertions
//
/*
 * $Revision: #17 $
 * $DateTime: 2019/02/07 15:36:42 $
 * $Author: amohan $
 */
//------------------------------------------------------------------------------ }}}

 `ifndef __DEMO_ASSERTION_CONTROL__
 `define __DEMO_ASSERTION_CONTROL__

  initial begin
  // NOTE: do not enable assertions here UNLESS you have assertions that need the global reset as an input
  //       OR, you have checks that need to be enabled at the begining of simulation: time 0.
    // Assertions are disabled by default from makefile - this disables
    // assertions earlier than can be done from SV code
    //#1us disable_all_assertions ();
    //disable_failing_assertions();
  end

  always @(posedge reset_n) begin
    if (reset_n) begin // Chip out of RESET
      `uvm_info("ASSERTION_CONTROL", $sformatf("DUT out of RESET: Turning on assertions"), UVM_NONE)
      `ifndef NOASSERT_SPECIFIED
        enable_assertions = 1;// triggers TCL assertion enable
      `endif
      dig_assert_on();
      msm_assert_on();
      disable_failing_assertions();
      if ($test$plusargs("ana_assert_on"))begin
        ana_assert_on();
        pad_assert_on();
      end
      //$assertkill (0, tb_top.top_testbench.top_gasket.u_dut.Idigtop.Idigtop_no_swrap.switchtop.amp_channel[0].u_dac_subsys.u_classG_weakfet_wrap.u_classG_buffer.min_detect.MAX_TO_GAIN_GREATER_BUFF_OUT_ABS);
    end
  end

  always @(negedge reset_n) begin
    `uvm_info("ASSERTION_CONTROL", $sformatf("DUT in RESET"), UVM_NONE)
  end

  task disable_failing_assertions();
  endtask

  task dig_assert_on();
     `uvm_info("ASSERTION_CONTROL", $sformatf("ENABLING DIGITAL ASSERTIONS"), UVM_NONE);
     $asserton(0, tb_top);
     // TODO:-
     //enable_boost_if_assertions();
  endtask : dig_assert_on

  task ana_assert_on();
    `uvm_info("ASSERTION_CONTROL", $sformatf("Enabling ANATOP assertions"), UVM_NONE)
    //$asserton(0, tb_top.top_testbench.top_gasket.u_dut.Ianatop);
  endtask : ana_assert_on

  task pad_assert_on();
   `uvm_info("ASSERTION_CONTROL", $sformatf("Enabling Pad Assertions"), UVM_NONE)
   //$asserton(0, tb_top.top_testbench.top_gasket.u_dut.Ipadtop);
  endtask : pad_assert_on

  task msm_assert_on();
    if ((!$test$plusargs("msm_assert"))) begin
      `uvm_info("ASSERTION_CONTROL", $sformatf("DISABLING ALL MSM ASSERTIONS"), UVM_NONE)
      //$assertoff(0, tb_top.top_testbench.top_gasket.u_dut.Idigtop.Idigtop_no_swrap.powertop.u_msm_powertop_wrapper.dollar_msm_powertop_checker_inst);
    end
    else begin
      `uvm_info("ASSERTION_CONTROL", $sformatf("ENABLING ALL MSM ASSERTIONS"), UVM_NONE)
      //$asserton(0, tb_top.top_testbench.top_gasket.u_dut.Idigtop.Idigtop_no_swrap.powertop.u_msm_powertop_wrapper.dollar_msm_powertop_checker_inst);
    end
    `uvm_info("ASSERTION_CONTROL", $sformatf("ENABLING MSM CLK ASSERTIONS"), UVM_NONE)
    //$asserton(0, tb_top.top_testbench.top_gasket.u_dut.Idigtop.Idigtop_no_swrap.powertop.u_msm_powertop_wrapper.i_msm_powertop_top.msm_powertop_clkctrl.dollar_powertop_clkctrl_checker_inst);
  endtask : msm_assert_on

  task disable_all_assertions ();
    `uvm_info("ASSERTION_CONTROL", $sformatf("DISABLING ALL ASSERTIONS"), UVM_NONE)
    $assertkill(0, tb_top);
  endtask : disable_all_assertions

 `endif // __DEMO_ASSERTION_CONTROL__
