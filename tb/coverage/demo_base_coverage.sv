//---------------------------------------------------------------------{{{
//
// The following is Cirrus Logic Confidential Information. Copyright (c) 2009
// Cirrus Logic, Inc., all rights reserved. This program is protected as an
// unpublished work under the Copyright Act of 1976 and the Computer Software
// Act of 1980. This program is also considered a trade secret. It is not to
// be disclosed or used by parties who have not received written authorization
// from Cirrus Logic, Inc.
//
//---------------------------------------------------------------------}}}

/**
 * @file   demo_base_coverage.sv
 * Description for file demo_base_coverage.sv
 *
 * Initial submission (generation) of this file
 * @author rharlan
 * @date   2016-03-09
 *
 * Latest submission of this file
 * $Revision: #7 $
 * $DateTime: 2024/05/31 15:16:27 $
 * $Author: tsymons $
 *
 */

`ifndef __DEMO_BASE_COVERAGE_SV__
`define __DEMO_BASE_COVERAGE_SV__

/**
 * <brief description of class demo_base_coverage, ends with a period.>
 *
 * <long description can be multi-line>
 *
 */
class demo_base_coverage extends uvm_component;

  `uvm_component_utils(demo_base_coverage)

  /**
   * @name User Tunable Parameters
   * Users can access these member variables to affect the behavior
   * of the sequence.
   */
  ///@{

  demo_config               m_cfg;
  demo_env                  m_env;
  virtual interface demo_if m_chip_vif;
  ///@}

  /**
   * @name Developer Tunable Parameters
   * Following parameters can be modified as part of developing
   * and implementing this process.
   */
  ///@{

  ///@}

  demo_register_env m_register_env;
  extern         function new(string name, uvm_component parent);
  extern virtual function void initialize();
  extern virtual function void extract_phase(uvm_phase phase);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual function void connect_phase(uvm_phase phase);
  extern virtual function void sample();
endclass // demo_base_coverage

//////////////////////////////////////////////
// BEGIN EXTERN METHOD IMPLEMENTATION HERE. //
//////////////////////////////////////////////

function demo_base_coverage::new(string name, uvm_component parent);
  super.new(name, parent);
  initialize();
endfunction : new

function void demo_base_coverage::initialize();
  return;
endfunction // initialize

function void demo_base_coverage::extract_phase(uvm_phase phase);
endfunction : extract_phase

function void demo_base_coverage::sample();
  return;
endfunction : sample

function void demo_base_coverage::build_phase(uvm_phase phase);
  super.build_phase(phase);

  if (!uvm_config_db#(demo_config)::get(this, "*", "demo_config", m_cfg))
    `uvm_error("DBC-01", "Could not find demo_config in config db")
  if (!uvm_config_db#(virtual demo_if)::get(this, "*", "demo_if", m_chip_vif))
    `uvm_error("DBC-02", "Could not find demo_if in config db")
  if (!uvm_config_db#(demo_env)::get(this, "*", "demo_env", m_env))
    `uvm_error("DBC-03", "Could not find demo_env in config db")
  if (!uvm_config_db#(demo_register_env)::get(this, "*", "m_register_env", m_register_env))
    `uvm_error("DBC-04", "Could not find m_register_env in config db")
endfunction // build_phase

function void demo_base_coverage::connect_phase(uvm_phase phase);
  super.connect_phase(phase);

  if (m_env == null)
    `uvm_error("ENV-NULL", $sformatf("m_env is null"))
  else begin
    //m_dms_env   = m_env.m_dms_env;
    //m_dms_cov_ev= m_dms_env.m_pre_matlab_check_done_event;
  end

endfunction: connect_phase

`endif // __DEMO_BASE_COVERAGE_SV__
