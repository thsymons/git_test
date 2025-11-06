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
 * @file   demo_startup_vseq.sv
 * Replace this line with a description for file demo_startup_vseq.sv
 *
 * Initial submission (creation) of this file
 * @author bhaduri
 * @date   2016/05/26
 *
 * Latest submission of this file
 * $Revision: #1 $
 * $DateTime: 2016/05/26 18:34:02 $
 * $Author: bhaduri $
 *
 */

`ifndef __DEMO_STARTUP_VSEQ_SV__
`define __DEMO_STARTUP_VSEQ_SV__

/**
 * Startup sequence
 *
 */
class demo_startup_vseq extends demo_base_vseq;

  `uvm_object_utils(demo_startup_vseq)

  /**
   * @name User Tunable Parameters
   * Users can access these member variables to affect the behavior
   * of the sequence.
   */
  ///@{

  ///@}

  /**
   * @name Developer Tunable Parameters
   * Following parameters can be modified as part of developing
   * and implementing this process.
   */
  ///@{

  ///@}

  extern function new(string name="");
  extern virtual task body();

endclass // demo_startup_vseq

//////////////////////////////////////////////
// BEGIN EXTERN METHOD IMPLEMENTATION HERE. //
//////////////////////////////////////////////

function demo_startup_vseq::new(string name="");
  super.new(name);
endfunction // new()

task demo_startup_vseq::body();

  super.body();

  fork
    if (p_sequencer.m_chip_cfg.m_startup_reset == 1)
      m_if_handler.apply_dut_reset(250);
    m_if_handler.apply_power_supplies();
    m_if_handler.apply_vip_reset();
    m_if_handler.wait_for_chip_internal_reset();
  join

  m_if_handler.launch_reset_monitor(m_register_env);
endtask

`endif // __DEMO_STARTUP_VSEQ_SV__
