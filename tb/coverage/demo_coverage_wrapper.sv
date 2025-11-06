//------------------------------------------------------------------------------
//
// The following is Cirrus Logic Confidential Information. Copyright (c) 2009
// Cirrus Logic, Inc., all rights reserved.  This program is protected as an
// unpublished work under the Copyright Act of 1976 and the Computer Software
// Act of 1980.  This program is also considered a trade secret.  It is not to
// be disclosed or used by parties who have not received written authorization
// from Cirrus Logic, Inc.
//
//------------------------------------------------------------------------------

/**
 * @file   demo_coverage_wrapper.sv
 * Overall wrapper for coverage models in Taylor
 *
 * Initial submission (creation) of this file
 * @author ppayton
 * @date   2018/02/01
 *
 * Latest submission of this file
 * $Revision: #6 $
 * $DateTime: 2022/06/28 23:16:45 $
 * $Author: cdemarco $
 *
 */

`ifndef __DEMO_COVERAGE_WRAPPER_SV__
`define __DEMO_COVERAGE_WRAPPER_SV__


class demo_coverage_wrapper extends demo_base_coverage;

  `uvm_component_utils(demo_coverage_wrapper)

  //demo_i2c_coverage                     m_i2c_cov;

  // instantiate the cov class for each class

  uvm_event dms_checks_done_ev;

  uvm_event m_i2c_cov_trig_ev;

  extern function new(string name, uvm_component parent);
  extern function void build_phase(uvm_phase phase);
  extern function void connect_phase(uvm_phase phase);
  extern task run_phase(uvm_phase phase);

endclass // demo_coverage_wrapper

// ================================================
function demo_coverage_wrapper::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction : new

function void demo_coverage_wrapper::build_phase(uvm_phase phase);
  super.build_phase(phase);

  $cast(m_env, get_parent());

  // create the cov classes

//m_i2c_cov             = demo_i2c_coverage::type_id::create("m_i2c_cov", this);

//m_i2c_cov_trig_ev     = uvm_event_pool::get_global($sformatf("m_i2c_cov_trig_ev"));

endfunction : build_phase

function void demo_coverage_wrapper::connect_phase(uvm_phase phase);
  super.connect_phase(phase);
  `uvm_info(get_name(),"Connect Phase",UVM_HIGH)

  // selectively pass in the register model handle
  if(m_cfg.m_use_stim_for_cov) begin
    // use the active model

  end
  else begin
    // use the passive model

  end
endfunction : connect_phase

task demo_coverage_wrapper::run_phase(uvm_phase phase);
/*
 forever begin
 `uvm_info("COVCHK", "Waiting on dms_checks_done_ev", UVM_DEBUG)
 dms_checks_done_ev.wait_trigger();
 `uvm_info("COVCHK", "dms_checks_done_ev triggered", UVM_DEBUG)

 m_i2c_cov_trig_ev.trigger();
 end // forever
 */
endtask // run_phase
`endif //
