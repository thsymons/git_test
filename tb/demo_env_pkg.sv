`ifndef __DEMO_ENV_PKG
`define __DEMO_ENV_PKG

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
// Description: Tbname Environment Package
//
//------------------------------------------------------------------------------ }}}

`timescale 1ns/1ps
package demo_env_pkg;

  //UVM
  import uvm_pkg::*;
  import crus_cuvm_pkg::*;

  //CRUS_PKG
  import crus_common_pkg::*;
  import crus_util_pkg::*;
  import crus_tcl_sv_util_pkg::*;

  import crus_dpi_pkg::*;
  import crus_regex_pkg::*;
  import crus_assertion_control_pkg::*;

  //VIP
  import apb_pkg::*;
  import demo_param_pkg::*;
  import demo_type_pkg::*;
  import demo_reg_pkg::*;
  import demo_uvm_reg_pkg::*;

  //UVM Macros
  `include "uvm_macros.svh"

  // Included here because demo_type_pkg depends on demo_register_env
  typedef class demo_register_env;
  typedef class demo_env;

  // Types
  `include "includes/demo_defines.sv"

  // Global config variables
  `include "base/demo_config.sv"
 `include "registers/demo_register_env.sv"

  // TEMPLATE-INSERT Register-related-files FIXME: Move to demo_reg_pkg

  // Coverage
  `include "coverage/demo_base_coverage.sv"
  `include "coverage/demo_coverage_wrapper.sv"

  `include "scoreboards/demo_scoreboard_base.sv"
  // TEMPLATE-INSERT SCOREBOARD
  `include "scoreboards/demo_scoreboard_wrapper.sv"

   //TB
  `include "base/demo_if_handler.sv"
  `include "base/demo_tb_cfg.sv"
  `include "base/demo_virtual_sequencer.sv"
  `include "base/demo_env.sv"

endpackage

`endif
