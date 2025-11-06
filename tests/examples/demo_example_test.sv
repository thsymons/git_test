//------------------------------------------------------------------------------
//
// The following is Cirrus Logic Confidential Information. Copyright (c) 2009
// Cirrus Logic, Inc., all rights reserved.  This program is protected as an
// unpublished work under the Copyright Act of 1976 and the Computer Software
// Act of 1980.  This program is also considered a trade secret.  It is not to
// be disclosed or used by parties who have not received written authorization
// from Cirrus Logic, Inc.
//
//------------------------------------------------------------------------------

`ifndef __DEMO_EXAMPLE_TEST__
`define __DEMO_EXAMPLE_TEST__

/**
 * An example test extending from the demo_base_test.
 *
 * This test demonstrates use of chip level virtual sequence.
 *
 *  @file demo_example_test.sv
 */
class demo_example_test extends demo_base_test;

  //-------------------------------------------------------------------------------------
  // Factory Registration
  //-------------------------------------------------------------------------------------
  `uvm_component_utils(demo_example_test) //


  //-------------------------------------------------------------------------------------
  // Declare members
  //-------------------------------------------------------------------------------------
  //clock_agent_cfg         m_mclk_agent_cfg;

  extern function new(string name, uvm_component parent);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual function void config_vip();
  extern virtual task run_test();

endclass : demo_example_test

//-------------------------------------------------------------------------------------
// Constructor
//-------------------------------------------------------------------------------------
function demo_example_test::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction : new //


//-------------------------------------------------------------------------------------
// Build
//-------------------------------------------------------------------------------------
function void demo_example_test::build_phase(uvm_phase phase);
  super.build_phase(phase);
endfunction : build_phase //


/**
 * Configure VIP settings.
 *
 * Users may re-implement this method to override
 * the default VIP settings.
 *
 * @param
 */
function void demo_example_test::config_vip();
  super.config_vip();// always call super.config_vip() first

endfunction // config_vip

//-------------------------------------------------------------------------------------
// Run
//-------------------------------------------------------------------------------------
task demo_example_test::run_test();
  uvm_reg_data_t data = 1;
  crus_timeout_wheel twheel = crus_timeout_wheel::get(); //
  real t_amp_db, t_dc_db;

  `uvm_info(get_name(), "Test starting", UVM_MEDIUM)

  `ifdef PTE_MODE
    wait(0);// stimulus will terminate sim when it completes, so just wait here forever
  `endif

  twheel.watchdog_disable();
  m_report_catcher.demote_id("FOO");
  `uvm_error("FOO", "Example demoted err0r...");



  `uvm_info("Test Done", "Test Passed", UVM_LOW)

endtask // run_test

`endif //  `ifndef __DEMO_EXAMPLE_TEST__

