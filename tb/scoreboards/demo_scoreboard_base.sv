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
 * @file   demo_scoreboard_base.sv
 * Description for file demo_scoreboard_base.sv
 *
 * Initial submission (creation) of this file
 * @author rharlan
 * @date   2018-05-25
 *
 * Latest submission of this file
 * $Revision: #3 $
 * $DateTime: 2018/10/31 17:00:37 $
 * $Author: sgopinat $
 *
 */

`ifndef __DEMO_SCOREBOARD_BASE
`define __DEMO_SCOREBOARD_BASE

typedef class demo_env;

/**
 * <brief description of class demo_scoreboard_base, ends with a period.>
 *
 * <long description can be multi-line>
 *
 */
class demo_scoreboard_base extends uvm_scoreboard;

  //-------------------------------------------------------------------------------------
  // Factory Registration
  //-------------------------------------------------------------------------------------
  `uvm_component_utils(demo_scoreboard_base)

  bit                         m_enable_sb = 1;
  demo_config               m_cfg;
  demo_env                  m_env;
  virtual interface demo_if m_chip_vif;

  //-------------------------------------------------------------------------------------
  // Typedef
  //-------------------------------------------------------------------------------------

  demo_register_env m_register_env;
  //-------------------------------------------------------------------------------------
  // Declare methods
  //-------------------------------------------------------------------------------------
  extern function new(string name, uvm_component parent);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual function void connect_phase(uvm_phase phase);
  extern virtual task          run_phase(uvm_phase phase);

endclass : demo_scoreboard_base

//-------------------------------------------------------------------------------------
// Constructor
//-------------------------------------------------------------------------------------
function demo_scoreboard_base::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction : new

//-------------------------------------------------------------------------------------
// Build
//-------------------------------------------------------------------------------------
function void demo_scoreboard_base::build_phase(uvm_phase phase);
  super.build_phase(phase);

  if (!uvm_config_db#(demo_config)::get(this, "*", "demo_config", m_cfg))
    `uvm_error("DSB-01", $sformatf("Could not find %s.tbname_config in config db", get_full_name()))
  if (!uvm_config_db#(virtual demo_if)::get(this, "*", "demo_if", m_chip_vif))
    `uvm_error("DSB-02", $sformatf("Could not find %s.tbname_if in config db", get_full_name()))
  if (!uvm_config_db#(demo_env)::get(this, "*", "demo_env", m_env))
    `uvm_error("DSB-03", $sformatf("Could not find %s.tbname_env in config db", get_full_name()))

  if (!uvm_config_db#(demo_register_env)::get(this, "*", "m_register_env", m_register_env))
    `uvm_error("DBC-04", "Could not find m_register_env in config db")
endfunction : build_phase

//-------------------------------------------------------------------------------------
// Connect
//-------------------------------------------------------------------------------------
function void demo_scoreboard_base::connect_phase(uvm_phase phase);
  super.connect_phase(phase);
endfunction : connect_phase

//-------------------------------------------------------------------------------------
// Run
//-------------------------------------------------------------------------------------
task demo_scoreboard_base::run_phase(uvm_phase phase);
  super.run_phase(phase);
endtask

`endif

