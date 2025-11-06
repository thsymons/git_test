`ifndef __DEMO_INSTANCE__
`define __DEMO_INSTANCE__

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
// Description: Instance of Tbname
//
//------------------------------------------------------------------------------ }}}

module demo_instance();

  //-------------------------------------------------------------------------------------
  // Import
  //-------------------------------------------------------------------------------------

  //-------------------------------------------------------------------------------------
  // DEFINEs
  //-------------------------------------------------------------------------------------
  `include "demo_defines.sv"

  //-------------------------------------------------------------------------------------
  // Include
  //-------------------------------------------------------------------------------------


  //-------------------------------------------------------------------------------------
  // Signal
  //-------------------------------------------------------------------------------------
  //// Define all 'input var real' here. Needed for the demo_if to work.
  //real va;

  `ifndef DUT_ONLY

  //-------------------------------------------------------------------------------------
  // Assignments
  //-------------------------------------------------------------------------------------

  `endif

  //-------------------------------------------------------------------------------------
  // DUT
  //-------------------------------------------------------------------------------------


  //real   dc_VDD_A_val;
  //assign dc_VDD_A_val = sgm_fifo_if.vip_if.data_p;
  //assign dc_VDD_A_val = tb_top.tbname_instance.top_gasket.chip_if_inst.sgm_fifo_if.vip_if.data_p;
  //assign dc_VDD_A_val = sgm_fifo_if.vip_if.data_p;

endmodule


`endif //  `ifndef __DEMO_INSTANCE__

