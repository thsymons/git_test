`ifndef __DEMO_SEQ_PKG
`define __DEMO_SEQ_PKG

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
// Description: Tbname Sequence Package
//
//------------------------------------------------------------------------------ }}}

package demo_seq_pkg;

  `include "demo_common_seq_pkg_imports.sv"

  typedef class demo_seq_lib;

  //BASE
  `include "base/demo_base_vseq.sv"
  `include "base/demo_reset_vseq.sv"
  `include "base/demo_startup_vseq.sv"
  `include "base/demo_shutdown_vseq.sv"

  // Blocks
 `include "base/demo_block_base_vseq.sv"
  // TEMPLATE-INSERT BLOCK-VSEQS

  `include "test_vseq/demo_test_base_constraints_vseq.sv"
  `include "test_vseq/demo_test_base_config_all_vseq.sv"
  // TEMPLATE-INSERT TEST-VSEQS

  //Examples

  // User Sequences

  // TEMPLATE-INSERT SEQUENCE

  // Include dynamically loaded tests here
`ifndef ENABLE_DTL_STARTUP_COMPLETE
  `include "examples/demo_example_dynamic_vseq.sv"
`endif

  // Seq Lib
  `include "demo_seq_lib.sv"
 `include "examples/demo_generic_reg_test_vseq.sv"
endpackage : demo_seq_pkg

`endif
