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
 * @file   demo_shutdown_vseq.sv
 * Replace this line with a description for file demo_shutdown_vseq.sv
 * 
 * Initial submission (creation) of this file
 * @author bhaduri
 * @date   2016/05/26
 * 
 * Latest submission of this file
 * $Revision: #1 $
 * $DateTime: 2016/05/26 18:33:55 $
 * $Author: bhaduri $
 *
 */

`ifndef __DEMO_SHUTDOWN_VSEQ_SV__
`define __DEMO_SHUTDOWN_VSEQ_SV__

/**
 * Tbname shutdown sequence.
 * 
 * 
 */
class demo_shutdown_vseq extends demo_base_vseq;

  `uvm_object_utils(demo_shutdown_vseq)

  uvm_event system_dut_reset_ev      =  uvm_event_pool::get_global("system_dut_reset_ev");

  extern function new(string name="");
  extern virtual task body();
endclass // demo_shutdown_vseq

//////////////////////////////////////////////
// BEGIN EXTERN METHOD IMPLEMENTATION HERE. //
//////////////////////////////////////////////

function demo_shutdown_vseq::new(string name="");
  super.new(name);
endfunction // new()

task demo_shutdown_vseq::body();

  if (p_sequencer.m_chip_cfg.m_shutdown_reset) begin
    if (!m_seq_lib.m_reset_vseq.randomize() with {
      m_reset_time_us == 100;
    }) begin
      `uvm_error(get_name(), "Randomization failed")
    end

    system_dut_reset_ev.trigger();

  end

endtask

`endif // __DEMO_SHUTDOWN_VSEQ_SV__
