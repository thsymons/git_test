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
 * @file   demo_reset_vseq.sv
 * Replace this line with a description for file demo_reset_vseq.sv
 *
 * Initial submission (creation) of this file
 * @author rharlan
 * @date   2016/12/20
 *
 * Latest submission of this file
 * $Revision: #3 $
 * $DateTime: 2022/06/28 23:16:45 $
 * $Author: cdemarco $
 *
 */

`ifndef __DEMO_RESET_VSEQ_SV__
`define __DEMO_RESET_VSEQ_SV__

/**
 * Implement multiple reset and other in between configuration shutdown methods.
 */
class demo_reset_vseq extends demo_base_vseq;

  `uvm_object_utils(demo_reset_vseq)

  /**
   * @name User Tunable Parameters
   * Users can access these member variables to affect the behavior
   * of the sequence.
   */
  ///@{

  rand demo_reset_type_e m_reset_type             = RESET_RANDOM;
  rand int                 m_reset_time_us          = 100;
  uvm_event                system_dut_reset_done_ev = uvm_event_pool::get_global("system_dut_reset_done_ev");
  uvm_event                m_system_cov_trig_ev     = uvm_event_pool::get_global("m_system_cov_trig_ev");

  ///@}

  /**
   * @name Developer Tunable Parameters
   * Following parameters can be modified as part of developing
   * and implementing this process.
   */
  ///@{

  ///@}
  
  constraint m_reset_type_c {
    m_reset_type != RESET_RANDOM;
  }
  
  extern function new(string name="");
  extern virtual function void initialize();
  extern function void post_randomize();
  extern virtual task body();

endclass

//////////////////////////////////////////////
// BEGIN EXTERN METHOD IMPLEMENTATION HERE. //
//////////////////////////////////////////////

function demo_reset_vseq::new(string name="");
  super.new(name);
endfunction


function void demo_reset_vseq::initialize();
  super.initialize();
endfunction

function void demo_reset_vseq::post_randomize();
  super.post_randomize();
endfunction

task demo_reset_vseq::body();

  super.body();

  if (m_reset_type == RESET_RANDOM) this.randomize() with {m_reset_time_us == 100;};
  `uvm_info(get_name(), $sformatf("Executing reset of type %0s", m_reset_type.name), UVM_MEDIUM)

  case (m_reset_type)
    RESET_POR: begin
      p_sequencer.m_chip_if_handler.apply_dut_reset(.t_time_us(m_reset_time_us)); // asserts DUT reset_n immediately and de-asserts after 100us
    end // RESET_POR
  endcase // (m_reset_type)

  // Trigger uvm_event to show reset is done
  system_dut_reset_done_ev.trigger();

endtask

`endif // `ifndef __DEMO_RESET_VSEQ_SV__
