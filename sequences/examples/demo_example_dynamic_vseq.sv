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
 * @file   demo_example_dynamic_vseq.sv
 * Replace this line with a description for file demo_example_dynamic_vseq
 * 
 * Initial submission (creation) of this file
 * @author tsymons
 * @date   2017/12/22
 * 
 * Latest submission of this file
 * $Revision: #1 $
 * $DateTime: 2019/02/18 15:13:09 $
 * $Author: tsymons $
 *
 */

/**
 * An shell for use as an example or experimental dynamic loading sequence
 * 
 */
class demo_example_dynamic_vseq extends demo_base_vseq;

  `uvm_object_utils(demo_example_dynamic_vseq)

  extern function new(string name="demo_example_dynamic_vseq");
  extern virtual task body();
endclass // demo_example_dynamic_vseq

//////////////////////////////////////////////
// BEGIN EXTERN METHOD IMPLEMENTATION HERE. //
//////////////////////////////////////////////

function demo_example_dynamic_vseq::new(string name="demo_example_dynamic_vseq");
  super.new(name);
endfunction // new()

task demo_example_dynamic_vseq::body();
  //my_parent_vseq vseq;

  super.body();

  set_enable(); // Debugger hook to work around bug with dynamic tests
  //$cast(vseq, m_dtl_object);// get access to parent vseq

  `uvm_info(get_name(), "Test Complete", UVM_MEDIUM)

endtask // body

