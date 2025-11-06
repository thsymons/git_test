/** @file demo_seq_test.sv */

//------------------------------------------------------------------------------ {{{
//
// The following is Cirrus Logic Confidential Information. Copyright (c) 2009
// Cirrus Logic, Inc., all rights reserved.  This program is protected as an
// unpublished work under the Copyright Act of 1976 and the Computer Software
// Act of 1980.  This program is also considered a trade secret.  It is not to
// be disclosed or used by parties who have not received written authorization
// from Cirrus Logic, Inc.
//
//------------------------------------------------------------------------------ }}}

`ifndef __DEMO_SEQ_TEST__
`define __DEMO_SEQ_TEST__

/**
 * Use this test to launch a sequence specified on the command line with +seq=SEQUENCE_NAME
 *
 * This helps avoid many tests that are all identical, except they launch a different sequence.
 *
 * The tbname strategy is to avoid putting stimulus in the UVM test, but instead place it all
 * in a sequence.  So the only purpose of a test, beyond providing the support function of the
 * base test, is to simply launch a sequence that does all the work.  Use this test for that 
 * purpose.
 *
 */
class demo_seq_test extends demo_base_test;

  //-------------------------------------------------------------------------------------
  // Factory Registration 
  //-------------------------------------------------------------------------------------
  `uvm_component_utils(demo_seq_test)


  //-------------------------------------------------------------------------------------
  // Declare members 
  //-------------------------------------------------------------------------------------

  extern function new(string name, uvm_component parent);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual task run_test();
  extern virtual function void report_and_finish();

endclass : demo_seq_test

//-------------------------------------------------------------------------------------
// Constructor 
//-------------------------------------------------------------------------------------
function demo_seq_test::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction : new


//-------------------------------------------------------------------------------------
// Build 
//-------------------------------------------------------------------------------------
function void demo_seq_test::build_phase(uvm_phase phase);
  super.build_phase(phase);
 // Enable stimulus coverage in the fast-collection mode
endfunction : build_phase

//-------------------------------------------------------------------------------------
// Run
//-------------------------------------------------------------------------------------
task demo_seq_test::run_test();
  string           seq_type;
  uvm_object       obj;
  demo_base_vseq seq;
  uvm_factory      factory = uvm_factory::get();

  if ($value$plusargs("seq=%s", seq_type)) begin
    m_seq_lib.launch_seq_by_name(seq_type, null, .do_randomize(1));
  end else
    `uvm_error("NO_SEQ", "No sequence specified with +seq on command line")

endtask // run_test

//-------------------------------------------------------------------------------------
function void demo_seq_test::report_and_finish();
  uvm_root top;
  top = uvm_root::get();
  top.report_summarize(); // for use in jobman to categorize the sim result
  $finish;
endfunction
`endif //  `ifndef __DEMO_SEQ_TEST__

