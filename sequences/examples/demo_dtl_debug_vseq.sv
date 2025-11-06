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

/**
 * A shell for use as an example or experimental dynamic loading sequence
 * 
 */
class demo_dtl_debug_vseq extends demo_base_vseq;

  `uvm_object_utils(demo_dtl_debug_vseq)

  extern function new(string name="demo_dtl_debug_vseq");
  extern virtual task body();
endclass // demo_dtl_debug_vseq

//////////////////////////////////////////////
// BEGIN EXTERN METHOD IMPLEMENTATION HERE. //
//////////////////////////////////////////////

function demo_dtl_debug_vseq::new(string name="demo_dtl_debug_vseq");
  super.new(name);
endfunction // new()

task demo_dtl_debug_vseq::body();
  demo_reg_example_vseq vseq;

  super.body();

  set_enable(); // Debugger hook to work around bug with dynamic tests

  `uvm_info(get_name(), "Testing dynamic sequence...", UVM_MEDIUM)

  $cast(vseq, m_dtl_object);// get access to parent vseq

  `uvm_info(get_name(), "Test Complete", UVM_MEDIUM)

endtask // body

