`ifndef __DEMO_TEST_PKG
`define __DEMO_TEST_PKG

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
// Description:  Test
//
//------------------------------------------------------------------------------ }}}

package demo_test_pkg;

  // UVM
  import uvm_pkg::*;
  import crus_cuvm_pkg::*;

  // CRUS
  import crus_common_pkg::*;
  import crus_util_pkg::*;

  // VPI-related utilities which use DPI-C linkage between SV-layer and C-layer files
  import crus_dpi_pkg::*;
  import crus_regex_pkg::*;
  import crus_assertion_control_pkg::*;
  import crus_signal_handler_pkg::*;
  import crus_vpi_utils_pkg::*;

  // TB
  import demo_type_pkg::*;
  import demo_reg_pkg::*;
  import demo_uvm_reg_pkg::*;
  import demo_env_pkg::*;

  // SEQ
  import demo_seq_pkg::*;

  // VIP

  // UVM Macros
  `include "uvm_macros.svh"

  `include "includes/demo_defines.sv"

  // Base Tests
  `include "base/demo_base_test.sv"

  // Example tests
  `include "examples/demo_example_test.sv"

  // User Tests
  `include "demo_seq_test.sv"

// 2023_06_27, -cdemarco (see NOTE_on_crus_ral_pkg_deprecation)

  // TEMPLATE-INSERT TEST

endpackage

`endif // __DEMO_TEST_PKG

// ----------------------------------------
// 2023_06_27, -cdemarco (NOTE_on_crus_ral_pkg_deprecation)
// ----------------------------------------
// demo_access_types_test.sv, demo_misc_reg_test.sv, demo_special_fields_test.sv
// all embody some references to deprecated crus_ral_pkg content, such as stimulus
// operations on crus_register_sequence.
//
// These need to be recoded as native UVM RAL accesses (at the very least) before
// these sequences can be re-introduced into the build. Otherwise, if no longer applicable
// follow deprecation of crus_ral_pkg, then these can be removed from the test package.
