//------------------------------------------------------------------------------ {{{
//
// The following is Cirrus Logic Confidential Information. Copyright (c) 2009
// Cirrus Logic, Inc., all rights reserved.  This program is protected as an
// unpublished work under the Copyright Act of 1976 and the Computer Software
// Act of 1980.  This program is also considered a trade secret.  It is not to
// be disclosed or used by parties who have not received written authorization
// from Cirrus Logic, Inc.
//
/**
 * @file   demo_param_pkg.sv
 *
 * Parameters defined for project
 *
 */
`ifndef __DEMO_PARAM_PKG__
`define __DEMO_PARAM_PKG__

//------------------------------------------------------------------------------
//
// Description: Becker Parameters Package
//
//------------------------------------------------------------------------------ }}}

package demo_param_pkg;

  //UVM
  import uvm_pkg::*;
  `include "uvm_macros.svh"


  parameter int            DUT_FIFO_WIDTH = 32;
endpackage

`endif //  `ifndef __DEMO_PARAM_PKG__

