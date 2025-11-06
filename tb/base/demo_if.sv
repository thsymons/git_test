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

/**
 * @file   demo_if.sv
 * Tbname DUT Interface
 *
 * Initial submission (creation) of this file
 * @author rharlan
 * @date   2016-05-10
 *
 * Latest submission of this file
 * $Revision: #76 $
 * $DateTime: 2024/09/27 10:14:48 $
 * $Author: tsymons $
 *
 */

`ifndef __DEMO_IF__
`define __DEMO_IF__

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
// Description: Interface
//
//------------------------------------------------------------------------------ }}}




//------------------------------------------------------------------------------
// Example of tb interface
//------------------------------------------------------------------------------
/**
 * Tbname DUT Interface.
 *
 * Instantiates the tbname top-level interface which contains instances of all
 * lower-level interfaces for the Tbname TB. Interface harnesses are used to
 * ensure the top-level interface can be instantiated multiple times in a
 * system-level testbench. The top-level tbname interface is bound to the
 * corresponding DUT instance.
 *
 */
interface demo_if();

  `include "demo_defines.sv"
  import uvm_pkg::*;
  import apb_pkg::*;
  import demo_type_pkg::*;
  import demo_param_pkg::*;
  import demo_env_pkg::*;

  // 2021_04_23, -cdemarco (see NOTE_on_import_crus_assertion_control_pkg)
  import crus_assertion_control_pkg::*;
  `include "crus_assertion_control_macros.sv"

  string chip_id="";// use to uniquify filenames, etc for multi-chip sims
  int chip_num=-1;

  logic intb;
  logic reset_n;

  bit m_invert_mclk = 0;
  bit fifo_full;
  bit fifo_empty;
  bit winc_drive    = 0;
  bit winc_override = 0;
  bit enable_assertions = 0;

  `ifdef PTE_MODE
    wire pte_mode = 1;
  `else
    wire pte_mode = 0;
  `endif

  demo_config  chip_cfg = new("demo_config"); // UVM factor overrides not available

  initial begin
    // Top level config container
    // Instance name must match name given to the top level env
    // This config instance applies to all entities under the tb_top hierarchy.
    uvm_config_db#(demo_config)::set(null, "m_chip_env", "demo_config", chip_cfg);
  end





  wire clk48;
  wire clk24;
  bit clk48_en = 1'b1;
  bit clk24_en = 1'b1;

  // TEMPLATE-INSERT INSTANTIATE-VIP-HARNESS



  // Reference to tb_top.chip_cfg breaks
  // In vertical reuse *tb_top and chip_cfg names are not guaranteed.
  initial begin
    // wait for updates to demo_cfg from test and plusargs
    chip_cfg.wait_for_config_updates();
    // now set local control variables from demo_cfg
    // don't use demo_cfg directly, as it is initially null
    // e.g. m_clock_select = tb_top.tbname_cfg.m_clock_select
    m_invert_mclk = chip_cfg.m_invert_mclk;
    $display("m_invert_mclk set to %d", m_invert_mclk);
  end


  `include "demo_assertion_control.sv"

  demo_probes_if probes();

endinterface : demo_if

`endif

// ----------------------------------------
// 2021_04_23, -cdemarco (NOTE_on_import_crus_assertion_control_pkg)
// ----------------------------------------
// The import of crus_assertion_control_pkg and the inclusion of the crus_assertion_control_macros file
// are placed here in order to support the `crus_assertkill(...) macro and others like it.
// Since the assertion control file is included in the demo_if.sv (ie- this file), having this import
// and include here should accommodate any instances of the `crus_assertkill(...) and related macros used
// in that assertion control file.

