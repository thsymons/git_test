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
 * @file   demo_if_handler.sv
 * Description for file demo_if_handler.sv
 *
 * Initial submission (creation) of this file
 * @author bhaduri
 * @date   2016-05-10
 *
 * Latest submission of this file
 * $Revision: #16 $
 * $DateTime: 2022/06/28 23:16:45 $
 * $Author: cdemarco $
 *
 */

`ifndef __DEMO_IF_HANDLER_SV__
`define __DEMO_IF_HANDLER_SV__

/**
 * Tbname IF handler to manage the chip level interface.
 *
 * This class has methods to access and manage all chip level interface tasks.
 * Users' are encouraged to only access the interface via this class by using tasks.
 * Directly referencing the IF handle to peek or poke values is discouraged.
 *
 * ### Pre-requisites
 * - The instance's name shall be the same as the env name this
 *   set of interface tasks/functions/utils is associated with.
 *   Name matching is used for retrieving the VIF from config DB
 * - Must be built after the VIF is guaranteed to be placed in the config DB
 * .
 *
 * ### Operation
 * Pulls the handle for the chip interface from config DB. For each
 * UVM env instance there is one IF handler instance. This is made possible
 * by using the same instance name for the ENV and the IF Handler. Methods
 * defined in this class access the chip IF.
 *
 * #### Events
 * N/A
 *
 * #### States
 * N/A
 *
 * ### Exit Condition
 * N/A
 *
 * ### Related Entities
 * N/A
 *
 * ### Implementation Notes
 * Use "DEMO_IF_HANDLER" instead of get_name() before any message
 * from this class because get_name() will return the name
 * of the env and will not be unique to this instance.
 *
 */

class demo_if_handler extends uvm_component;

  `uvm_component_utils(demo_if_handler)

  /**
   * @name User Tunable Parameters
   * Users can access these member variables to affect the behavior
   * of the sequence.
   */
  ///@{

  /** Virtual interface handle for the chip. Recovered from
   *  the config DB.*/
  virtual demo_if m_chip_vif;
  ///@}

  /**
   * @name Developer Tunable Parameters
   * Following parameters can be modified as part of developing
   * and implementing this process.
   */
  ///@{

  ///@}

  extern function new(string name="", uvm_component parent);
  extern function void initialize();
  extern virtual task wait_on_intb(logic intb);
  extern virtual function logic intb_value();
  extern virtual task apply_dut_reset(int t_time_us=1, bit t_use_por=0, int t_vdfilt_delay_us = -1, bit t_final_val = 1'b1);
  extern virtual task apply_vip_reset(int t_time_ns=1);
  extern virtual task wait_for_chip_internal_reset(int t_time_ns=0);
  extern virtual task apply_power_supplies(int t_start_delay_ns =  1,
                                           int  t_vddd_delay_us  = -1,
                                           int  t_vdda_delay_us  = -1,
                                           int  t_vlsw_delay_us  = -1);
  extern virtual task remove_power_supplies(int t_start_delay_ns =  0,
                                            int  t_vddd_delay_us  = -1,
                                            int  t_vdda_delay_us  = -1,
                                            int  t_vlsw_delay_us  = -1);
  extern virtual task apply_power_supplies_standby(int t_start_delay_ns =  1);
  extern virtual task set_vdda(input real vdda);
    extern virtual task launch_reset_monitor(demo_register_env env);
endclass // demo_if_handler

//////////////////////////////////////////////
// BEGIN EXTERN METHOD IMPLEMENTATION HERE. //
//////////////////////////////////////////////

function demo_if_handler::new(string name="", uvm_component parent);
  super.new(name, parent);
  initialize();
endfunction // new()

function void demo_if_handler::initialize();
  // get from config db.
  if(!uvm_config_db#(virtual demo_if)::get(this, get_name(), "demo_if", m_chip_vif))
    `uvm_fatal(get_name(),"Failed to get demo_if")
endfunction : initialize

/**
* Wait for interrupt signal to reach given value.
* Returns immediately if signal is already at that value.
*/
task demo_if_handler::wait_on_intb(logic intb);
  `uvm_info("demo_IF_HANDLER", $sformatf("Start task wait_on_intb()"), UVM_FULL)
  wait(m_chip_vif.intb === intb)
  `uvm_info("demo_IF_HANDLER", $sformatf("Detected activity on INTB. INTB = %0b",intb), UVM_FULL)
endtask // wait_on_intb

/** Returns current value of interrupt signal */
function logic demo_if_handler::intb_value();
  return m_chip_vif.intb;
endfunction

task demo_if_handler::apply_dut_reset(int t_time_us=1, bit t_use_por=0, int t_vdfilt_delay_us = -1, bit t_final_val = 1'b1);
  `uvm_info("DEMO_IF_HANDLER", $sformatf("Start task apply_dut_reset() at time %0t", $time), UVM_HIGH)

  m_chip_vif.reset_n = 0;
  #(t_time_us*1us);
  m_chip_vif.reset_n = t_final_val;

  `uvm_info("DEMO_IF_HANDLER", $sformatf("Finished task apply_dut_reset() at time %0t", $time), UVM_HIGH)
endtask // apply_dut_reset

task demo_if_handler::apply_vip_reset(int t_time_ns=1);
  `uvm_info("DEMO_IF_HANDLER", $sformatf("Start task apply_vip_reset() at time %0t", $time),
            UVM_HIGH)

  #(t_time_ns*1ns);

  `uvm_info("DEMO_IF_HANDLER", $sformatf("Finished task apply_vip_reset() at time %0t", $time),
            UVM_HIGH)
endtask // apply_vip_reset

task demo_if_handler::wait_for_chip_internal_reset(int t_time_ns=0);
  `uvm_info("DEMO_IF_HANDLER", $sformatf("Start task wait_for_chip_internal_reset() at time %0t", $time),
            UVM_HIGH)
  `uvm_info("DEMO_IF_HANDLER", $sformatf("Finished task wait_for_chip_internal_reset() time %0t", $time),
            UVM_HIGH)
endtask // wait_for_chip_internal_reset

task demo_if_handler::apply_power_supplies(int t_start_delay_ns =  1,
                                             int t_vddd_delay_us = -1,
                                             int t_vdda_delay_us = -1,
                                             int t_vlsw_delay_us = -1);
  `uvm_info("DEMO_IF_HANDLER", $sformatf("Start task apply_power_supplies()"), UVM_HIGH)

  `uvm_info("DEMO_IF_HANDLER", $sformatf("Finished task apply_power_supplies()"), UVM_HIGH)
endtask // apply_power_supplies

task demo_if_handler::remove_power_supplies(int t_start_delay_ns =  0,
                                              int t_vddd_delay_us = -1,
                                              int t_vdda_delay_us = -1,
                                              int t_vlsw_delay_us = -1);
  `uvm_info("DEMO_IF_HANDLER", $sformatf("Start task remove_power_supplies()"), UVM_HIGH)
  `uvm_info("DEMO_IF_HANDLER", $sformatf("Finished task remove_power_supplies()"), UVM_HIGH)
endtask // remove_power_supplies

task demo_if_handler::apply_power_supplies_standby(int t_start_delay_ns =  1);
    `uvm_info("DEMO_IF_HANDLER", $sformatf("Start task apply_power_supplies_standby()"), UVM_HIGH)
    `uvm_info("DEMO_IF_HANDLER", $sformatf("Finished task apply_power_supplies_standby()"), UVM_HIGH)
endtask

task demo_if_handler::set_vdda(input real vdda);
  //m_chip_vif.vdda = vdda;
endtask : set_vdda

  /** launch thread that waits for falling edge of reset, then calls reset_reg_mirror() */
task demo_if_handler::launch_reset_monitor(demo_register_env env);

      fork
        forever begin
          @(negedge m_chip_vif.reset_n);
          `uvm_info(get_name(), "Detected falling edge of DUT reset, resetting register mirrors", UVM_LOW)
          env.reset_reg_mirrors();
        end
      join_none

endtask
`endif // __DEMO_IF_HANDLER_SV__
