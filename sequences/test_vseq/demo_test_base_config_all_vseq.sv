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
 * @file   demo_test_base_config_all_vseq.sv
 * Description for file demo_test_base_config_all_vseq.sv
 *
 * @author awinkelm
 * @date   2019-10-15
 *
 * Latest submission of this file
 * $Revision: $
 * $DateTime: $
 * $Author: $
 *
 */

`ifndef __DEMO_TEST_BASE_CONFIG_ALL_VSEQ_SV__
`define __DEMO_TEST_BASE_CONFIG_ALL_VSEQ_SV__

/**
 * Base sequence which adds a predefined body task to the demo_test_base_constraints_vseq base class.
 *
 * Extend tasks and functions of this class to modify the default behavior. Usually a child class
 * would implement its own check_chip() method as a minimum requirement.
 */
class demo_test_base_config_all_vseq extends demo_test_base_constraints_vseq;

  /**
   * @name User Tunable Parameters
   * Users can access these member variables to affect the behavior
   * of the sequence.
   */
  ///@{
  rand bit m_random_block_order;
  rand bit m_freeze_before_config;
  rand bit m_freeze_after_config;
  rand bit m_wait_chip_ready;

  int config_count=0;
  int total_config_count;

  bit m_check_test_vseq_body_called=1;
  bit m_test_vseq_body_called=0;

  ///@}

  /**
   * @name Developer Tunable Parameters
   * Following parameters can be modified as part of developing
   * and implementing this process.
   */
  ///@{

  ///@}

  `uvm_object_utils_begin(demo_test_base_config_all_vseq)
    `uvm_field_int(m_random_block_order, UVM_DEFAULT)
    `uvm_field_int(m_freeze_before_config, UVM_DEFAULT)
    `uvm_field_int(m_freeze_after_config, UVM_DEFAULT)
  `uvm_object_utils_end

  // ******************** Additional constraints *****************************

  constraint m_random_block_order_c {
    soft m_random_block_order == 1'b1;
  }

  constraint m_freeze_before_config_c {
    //Leave at random by default
    //soft m_freeze_before_config == 1'b0;
  }

  constraint m_freeze_after_config_c {
    // tie to cp_freeze setting
  }

  constraint m_wait_chip_ready_c {
    soft m_wait_chip_ready == 1'b0;
  }

  extern         function        new(string name="");
  extern         function void   pre_randomize();
  extern         function void   post_randomize();
  extern virtual task            pre_start();
  extern virtual task            post_start();
  extern virtual task            body();

  // tasks which split up body()
  extern virtual function void   print_vseq();
  extern virtual function void   print_vseq_config();
  extern virtual function void   print_block_vseqs();
  extern virtual task            switch_reg_access();
  extern virtual task            config_bhv_models();
  extern virtual task            apply_stimuli();
  extern virtual task            before_config();
  extern virtual task            apply_config();
  extern virtual task            after_config();
  extern virtual task            switch_back_reg_access();
  extern virtual task            wait_chip_ready(bit t_do_wait=1'b1);
  extern virtual task            check_chip();
  extern virtual task            stop_stimuli();

  // interface based stimuli tasks
  //e.g. extern virtual task            apply_stimuli_tsp();

  // block based config tasks
  // Combines block vseqs wherever that seems useful
  //extern virtual task            config_adc_buf();

endclass: demo_test_base_config_all_vseq

//////////////////////////////////////////////
// BEGIN EXTERN METHOD IMPLEMENTATION HERE. //
//////////////////////////////////////////////

function demo_test_base_config_all_vseq::new(string name="");
  super.new(name);
endfunction: new

function void demo_test_base_config_all_vseq::pre_randomize();
  super.pre_randomize();

  if (test_plusarg("random_block_order=")) begin
    m_random_block_order.rand_mode(0);
    m_random_block_order = get_plusarg_int("random_block_order");
  end
  if (test_plusarg("freeze_before_config=")) begin
    m_freeze_before_config.rand_mode(0);
    m_freeze_before_config = get_plusarg_int("freeze_before_config");
  end
  if (test_plusarg("freeze_after_config=")) begin
    m_freeze_after_config.rand_mode(0);
    m_freeze_after_config = get_plusarg_int("freeze_after_config");
  end
  if (test_plusarg("wait_chip_ready=")) begin
    m_wait_chip_ready.rand_mode(0);
    m_wait_chip_ready = get_plusarg_int("wait_chip_ready");
  end
endfunction: pre_randomize


function void demo_test_base_config_all_vseq::post_randomize();
  super.post_randomize();
endfunction: post_randomize

task demo_test_base_config_all_vseq::pre_start();
  super.pre_start();
  m_test_vseq_body_called=0;
endtask

task demo_test_base_config_all_vseq::post_start();
  super.post_start();
  if (m_check_test_vseq_body_called && !m_test_vseq_body_called)
    `uvm_error("NO_CALL_TO_SUPER_BODY", $sformatf("The body task of demo_test_base_config_all was not called...check is super.body() is missing from your test_vseq"))
endtask

task demo_test_base_config_all_vseq::body();
  `uvm_info(get_name(), "Calling print_vseq()", UVM_NONE)
  print_vseq();
  `uvm_info(get_name(), "Calling config_bhv_models()", UVM_LOW)
  config_bhv_models();
  `uvm_info(get_name(), "Calling switch_reg_access()", UVM_LOW)
  switch_reg_access();
  `uvm_info(get_name(), "Calling before_config()", UVM_LOW)
  before_config();
  `uvm_info(get_name(), "Calling apply_config()", UVM_LOW)
  apply_config();
  `uvm_info(get_name(), "Calling after_config()", UVM_LOW)
  after_config();
  `uvm_info(get_name(), "Calling switch_back_reg_access()", UVM_LOW)
  switch_back_reg_access();
  `uvm_info(get_name(), "Calling wait_chip_ready()", UVM_LOW)
  wait_chip_ready(m_wait_chip_ready);
  `uvm_info(get_name(), "Calling apply_stimuli()", UVM_LOW)
  apply_stimuli();
  `uvm_info(get_name(), "Calling check_chip()", UVM_LOW)
  check_chip();
  `uvm_info(get_name(), "Calling stop_stimuli()", UVM_LOW)
  stop_stimuli();
  m_test_vseq_body_called=1;
endtask: body


function void demo_test_base_config_all_vseq::print_vseq();
  print_vseq_config();
  print_block_vseqs();
endfunction: print_vseq


function void demo_test_base_config_all_vseq::print_vseq_config();
  `uvm_info(get_name(), this.sprint(), UVM_NONE)
endfunction: print_vseq_config


function void demo_test_base_config_all_vseq::print_block_vseqs();
  string tmp;
  `uvm_info(get_name(), "Printing all block_vseqs", UVM_LOW)
  `uvm_info(get_name(), this.convert2string()     , UVM_LOW)
endfunction: print_block_vseqs


task demo_test_base_config_all_vseq::switch_reg_access();

  `uvm_info(get_name(), "Reg map switch to demo_REG_MAP_AHB_MCU starting", UVM_NONE)

  //****************************
  // Switch to AHB_MCU as the reg model master. demo_REG_MAP_AHB_MCU
  // 2 lines of code needed to switch
  //p_sequencer.m_chip_cfg.m_desired_map = demo_REG_MAP_AHB_MCU;
  //m_seq_lib.m_regmap_switch_vseq.start(m_seq_lib.m_vsqr);
  //****************************

  `uvm_info(get_name(), "Reg map switch to demo_REG_MAP_AHB_MCU should be complete", UVM_NONE)

endtask: switch_reg_access



task demo_test_base_config_all_vseq::config_bhv_models();
  // FIXME: needs to be made configurable and constrainable
//  p_sequencer.m_chip_if_handler.sensor_cfg(.t_sensor_num(1),
//                               .t_air_gap_thic_25c(5.5e-5),
//                               .t_air_gap_thic_design(1e-4),
//                               .t_fc_design(17.8e6),
//                               .t_c_temp_co(30e-6),
//                               .t_dm_i_intrf(0),
//                               .t_dm_v_intrf(0),
//                               .t_temperature(25.0)
//                               );

endtask: config_bhv_models



task demo_test_base_config_all_vseq::apply_stimuli();
  // FIXME: add stimuli here
  //m_isink_subsys_top_block_vseq.apply_stimuli();

endtask: apply_stimuli

task demo_test_base_config_all_vseq::stop_stimuli();
   // FIXME: stimuli that needs to be stopped after each iteration of the test
   // should be stopped here

endtask: stop_stimuli

task demo_test_base_config_all_vseq::before_config();
  if (m_freeze_before_config) begin
    //m_global_block_vseq.m_global_item.freeze();
  end

endtask: before_config


task demo_test_base_config_all_vseq::apply_config();
  config_count=0;
total_config_count=2;
  //FIXME SG Till a valid OTP image is loaded
//  m_register_env.set_key_ctrl("user");
//  m_reg_model.msm_ssd.test_pt_regs1.cp_tst_exit_boot_error.set(1);
//  m_reg_model.msm_ssd.test_pt_regs1.cupdate();
//  m_register_env.clr_key_ctrl("user");
  //config_boost();

   randsequence(TOP)
     TOP                 : if (m_random_block_order == 1) CFG_RAND_CORE else CFG_STATIC;
  //   CFG_RAND            : if (m_freeze_before_config == 1) CFG_RAND_FREEZE else CFG_RAND_NO_FREEZE;
  //   CFG_RAND_NO_FREEZE  : CFG_RAND_CORE;  //FIMXE SG
  //   CFG_RAND_FREEZE     : //FIXME SG rand join
  //                         CFG_RAND_CORE;  //FIMXE SG

     CFG_RAND_CORE       : rand join
      DUMMY1
      DUMMY2;
  //   CFG_RAND            : rand join
  //                         CFG_ADC_BUF;

     CFG_STATIC          :
      DUMMY1;
  //                         CFG_ADC_BUF;

  //   CFG_ADC_BUF   : {`uvm_info(get_name(), $sformatf("Starting config CFG_ADC_BUF   (%0d/21)", config_count++), UVM_LOW); config_adc_buf();                      } ;
      DUMMY1 : {;} ;
      DUMMY2 : {;}  ;
   endsequence
endtask: apply_config


task demo_test_base_config_all_vseq::after_config();
  /*if (m_freeze_before_config) begin
   //m_global_block_vseq.m_global_item.unfreeze(1'b1);
  end
   if (m_freeze_after_config) begin
   //m_global_block_vseq.m_global_item.freeze();
  end*/
  fork
    begin
      //m_mcu_timer_block_vseq.wdt_pause_task();
    end

    begin
      //m_adc_buf_block_vseq.apply_stimuli();
    end
  join

endtask: after_config


task demo_test_base_config_all_vseq::switch_back_reg_access();

  `uvm_info(get_name(), "Reg map switch to demo_REG_MAP_I2C starting", UVM_NONE)

  //****************************
  // Switch back to I2C as the reg model map. demo_REG_MAP_I2C
  // 2 lines of code needed to switch
  // This should turn off A0 domain and re-enable secure mode bit

  //p_sequencer.m_chip_cfg.m_desired_map = demo_REG_MAP_I2C;
  //m_seq_lib.m_regmap_switch_vseq.start(m_seq_lib.m_vsqr);

  //****************************

  `uvm_info(get_name(), "Reg map switch to demo_REG_MAP_I2C should be complete", UVM_NONE)

endtask: switch_back_reg_access


task demo_test_base_config_all_vseq::wait_chip_ready(bit t_do_wait=1'b1);
  if (m_wait_chip_ready) begin
    uvm_reg_data_t dev_mode;
    do begin
      #1;
      //m_reg_model.dashboard_common.global_dev_ctrl.dev_mode.cread(dev_mode);
    end while (dev_mode==3);
  end
endtask: wait_chip_ready


task demo_test_base_config_all_vseq::check_chip();
  //#(10ms);
  // if (p_sequencer.m_chip_cfg.m_enable_bp_stim)
  //   wait(m_battery_prot_ssd_block_vseq.m_battery_prot_stim_vseq.stim_complete);
  // else
  //   #(p_sequencer.m_chip_cfg.m_check_chip_time_ms*1ms);

endtask: check_chip

`endif // __DEMO_TEST_BASE_CONFIG_ALL_VSEQ_SV_
