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
 * @file   demo_scoreboard_wrapper.sv
 * Description for file demo_scoreboard_wrapper.sv
 *
 * Initial submission (creation) of this file
 * @author tsymons
 * @date   2018-05-25
 *
 * Latest submission of this file
 * $Revision: #12 $
 * $DateTime: 2018/10/31 22:38:36 $
 * $Author: atilak $
 *
 */

`ifndef __DEMO_SCOREBOARD_WRAPPER
`define __DEMO_SCOREBOARD_WRAPPER

/**
 * <brief description of class demo_scoreboard_wrapper, ends with a period.>
 *
 * <long description can be multi-line>
 *
 */
class demo_scoreboard_wrapper extends demo_scoreboard_base;

  //-------------------------------------------------------------------------------------
  // Factory Registration
  //-------------------------------------------------------------------------------------
  `uvm_component_utils(demo_scoreboard_wrapper)


  //-------------------------------------------------------------------------------------
  // Parameters
  //-------------------------------------------------------------------------------------


  //-------------------------------------------------------------------------------------
  // Typedef
  //-------------------------------------------------------------------------------------


  //-------------------------------------------------------------------------------------
  // Declare TLM ports/fifos
  //-------------------------------------------------------------------------------------


  //-------------------------------------------------------------------------------------
  // Declare members
  //-------------------------------------------------------------------------------------

  //-------------------------------------------------------------------------------------
  // Declare methods
  //-------------------------------------------------------------------------------------
  extern         function      new(string name, uvm_component parent);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual function void connect_phase(uvm_phase phase);
  extern virtual task          run_phase(uvm_phase phase);

endclass : demo_scoreboard_wrapper

//-------------------------------------------------------------------------------------
// Constructor
//-------------------------------------------------------------------------------------
function demo_scoreboard_wrapper::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction : new


//-------------------------------------------------------------------------------------
// Build
//-------------------------------------------------------------------------------------
function void demo_scoreboard_wrapper::build_phase(uvm_phase phase);
  super.build_phase(phase);

endfunction : build_phase
//-------------------------------------------------------------------------------------
// Connect
//-------------------------------------------------------------------------------------
function void demo_scoreboard_wrapper::connect_phase(uvm_phase phase);
  super.connect_phase(phase);
endfunction : connect_phase
//-------------------------------------------------------------------------------------
// Run
//-------------------------------------------------------------------------------------
task demo_scoreboard_wrapper::run_phase(uvm_phase phase);

endtask : run_phase
`endif // __DEMO_SCOREBOARD_WRAPPER
