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
// Description: Package for Dynamic Test Loading (DTS)
// For tests to be launched after "startup_complete" checkpoint
//
//
//------------------------------------------------------------------------------ }}}

`ifdef ENABLE_DTL_STARTUP_COMPLETE
package demo_dtl_startup_complete_pkg;

  `include "demo_common_seq_pkg_imports.sv"
  import demo_seq_pkg::*; 

  `include "examples/demo_example_dynamic_vseq.sv"
endpackage
`endif
