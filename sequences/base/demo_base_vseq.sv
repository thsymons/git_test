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
 * @file   demo_base_vseq.sv
 * Description for file demo_base_vseq.sv
 *
 * @author bhaduri
 * @date   2015-12-04
 *
 * Latest submission of this file
 * $Revision: #30 $
 * $DateTime: 2024/09/10 08:38:48 $
 * $Author: tsymons $
 *
 */

`ifndef __DEMO_BASE_VSEQ_SV__
`define __DEMO_BASE_VSEQ_SV__

/**
 * Base sequence for all sequences in tbname testbench.
 *
 * This sequence is the base class for all sequences used
 * in the tbname testbench. All sequences shall inherit
 * from this class or one of its sub-classes. When used
 * as directed, this sequence comes equipped with the
 * following features -
 * -# Utility members -
 *   -# initialize()
 *      for executing construction time activities.
 *      This method vacant in this base class
 *   -# pre_body()
 *      for executing pre-body activities.
 *      This method shall always execute if the user
 *      start()ed this sequence as directed
 *   -# set_if_handler()
 *      Setter for the reference to demo_if_handler instance.
 *      The IF handler is derived from the p_sequencer. It is not
 *      recommended for users to invoke this setter to set an IF
 *      handler diffrent from the one used by the p_sequencer.
 *      This method is provided for exceptional cases when a sequence
 *      cannot cannot use the IF handler from the p_sequencer
 *   -# set_enable() and is_enable()
 *      Setter and getter for a sequence enable flag.
 *      The sequence enable flag may be used to gate
 *      the body() execution
 *   .
 * -# demo_if_handler instance m_if_handler (same as
 *    p_sequencer.m_tbname_if_handler)
 * .
 *
 * ### Pre-requisites
 * Before you use this or any sub-class sequence, you will need -
 * - A top-level demo_virtual_sequencer instance to start()
 *   this sequence. This will make the p_sequencer reference
 *   useful. This sequnce shall always be executed with the
 *   start() method
 * - Optional, you may need other required VIP/UVC/Agent
 *   non-virtual sequencer references that any sub-class
 *   sequence may need. Such requirements will be documented
 *   more specifically in the sub-class's documentation. The
 *   use of p_sequencer should minimize these requirements
 *   as long as the sequence is started on the
 *   demo_virtual_sequencer and the the virtual sequencer has
 *   all the required non-virtual sequencer instances
 * .
 * A typical way of creating an instance of any sub-class
 * sequence is shown below.
 * ~~~~~~{.cpp}
 * demo_base_sub_class seq_h;
 *
 * seq_h = demo_base_sub_class::type_id::create("seq_h");
 * ~~~~~~
 * For ease of programming, users may wrap the last four lines
 * of code in a macro or method to create and initialize their
 * sequences. This is just an example. One or more or all of the setter
 * invocations can be omitted if the user does not need them. These
 * setters may also be invoked at a later point in the simulation
 * after the sequence has been created and not necessarily at the time
 * of creation.
 *
 * ### Operation
 * The operation of the sequence shall, most of the time, follow these steps -
 * -# declare and create/construct
 * -# Setup, if needed, via one or more setters and/or any other members
 * -# start() on some sequencer (may be null)
 * .
 *
 * As long as the prerequisites are followed, correct operation shall
 * ensue.
 *
 * #### Sequencer Referencing
 * All sequencer references my be obtained by using the p_sequencer option.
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
 * __MUST READ__ for TB developers -
 * - When you add a new member variable to this class
 *   make sure you do the following -
 *   - Add documentation for the new member, if needed
 *   - Make sure it is part of the initialize() method, if needed
 *   - You have added any required setters and/or getters for
 *     the new member
 *   .
 * - When you add a new member method to this class
 *   make sure you do the following -
 *   - Add documentation for the new member, if needed
 *   .
 * .
 * Regardless of what you add or remove, you must ensure that this class
 * documentation is up-to-date with your modifications. This step is always
 * required. __Do not procrastinate!__
 *
 */
virtual class demo_base_vseq extends crus_base_vseq;

  `uvm_declare_p_sequencer(demo_virtual_sequencer)

  /**
   * @name User Tunable Parameters
   * Users can access these member variables to affect the behavior
   * of the sequence.
   */
  ///@{
  /** Flag to allow the sequence to execute or not.
   *  Set with set_enable()*/
  bit                                   m_enable_seq;
  /** Handle to the tbname IF handler instance.
   *  Set with set_if_handler()*/
  demo_if_handler                     m_if_handler;
  /** Reference for the sequence library instance.*/
  demo_seq_lib                        m_seq_lib;

  crus_regex_report_catcher             m_report_catcher;
  int                                   m_default_timeout_id=0;
  /** Reference for register env utilities */

  ///@}

  /**
   * @name Developer Tunable Parameters
   * Following parameters can be modified as part of developing
   * and implementing this process.
   */
  ///@{

  ///@}

  /** UVM events */
  uvm_event system_dut_reset_ev      =  uvm_event_pool::get_global("system_dut_reset_ev");
  uvm_event system_dut_reset_done_ev =  uvm_event_pool::get_global("system_dut_reset_done_ev");

  /** localized default map. Can be used with cwrite/cupdate etc if an override is needed at a sequence level **/
  uvm_reg_map                           m_default_map;

  // handle to object for use with dynamic sequences
  uvm_object m_dtl_object;

      /** Top level register block for the chip (this is the one that gets instantiated in the TB). */
      demo_reg_model m_reg_model;

      /** Top level PASSIVE register block for the chip (this is the one used for sensing on-chip activity).*/
      demo_reg_model m_passive_reg_model;

  demo_register_env m_register_env;
  extern         function                          new(string name="");
  extern virtual function void                     initialize();
  extern virtual function void                     set_enable(bit val=1'b1);
  extern virtual function void                     set_seq_lib(demo_seq_lib seq_lib);
  extern virtual function demo_seq_lib           get_seq_lib();
  extern virtual function void                     set_if_handler(demo_if_handler if_handler);
  extern virtual function bit                      is_enable();
  extern virtual function string                   convert2string();
  extern virtual function void set_reg_block(uvm_reg_block reg_block);
  extern virtual task                              pre_body();
  extern virtual task                              body();
  extern virtual function void                   set_reg_map(uvm_reg_map map);
  extern virtual function uvm_reg_map            get_reg_map();
  extern virtual task dtl_task(int id, int unsigned arg=0, uvm_object obj=null);
    extern virtual function void set_reg_env(demo_register_env reg_env);
    extern virtual function demo_register_env get_reg_env();
    extern virtual function void get_reg_model_handles();
endclass // demo_base_vseq

//////////////////////////////////////////////
// BEGIN EXTERN METHOD IMPLEMENTATION HERE. //
//////////////////////////////////////////////

function demo_base_vseq::new(string name="");
  super.new(name);
  initialize();
endfunction // new()

/**
 * Perform sequence initialization tasks.
 *
 * @param
 */
function void demo_base_vseq::initialize();
  m_if_handler = null;
  m_report_catcher = crus_regex_report_catcher::get();
  set_enable();
endfunction // initialize

/**
 * Setter for enable flag.
 *
 * @param val
 */
function void demo_base_vseq::set_enable(bit val=1'b1);
  m_enable_seq = val;
endfunction // set_enable

function void demo_base_vseq::set_seq_lib(demo_seq_lib seq_lib);
  m_seq_lib=seq_lib;
endfunction // set_seq_lib

function demo_seq_lib demo_base_vseq::get_seq_lib();
  return m_seq_lib;
endfunction // get_seq_lib

/**
 * Setter for the demo_if_handler instance reference.
 *
 * @param if_handler
 */
function void demo_base_vseq::set_if_handler(demo_if_handler if_handler);
  m_if_handler=if_handler;
endfunction // set_if_handler

/**
 * Getter for enable flag.
 *
 * @param
 * @return <ReturnValue>
 */
function bit demo_base_vseq::is_enable();
  return m_enable_seq;
endfunction // is_enable

/**
 * Perform tasks before body() is executed.
 *
 * @param
 */
task demo_base_vseq::pre_body();
  super.pre_body();
  if (p_sequencer == null) begin
    `uvm_fatal(get_name(), "p_sequencer is null and it needs to be an instance of demo_virtual_sequencer. Make sure you started your sequence on the correct sequencer.\n")
  end
  set_if_handler(p_sequencer.m_chip_if_handler);
  get_reg_model_handles();
endtask // pre_body

/**
 * body() task for this sequence.
 *
 * All sub-classes shall call super.body() to
 * execute this implementation here all the way up the
 * inheritance chain.
 *
 * @param
 * @return <ReturnValue>
 */
task demo_base_vseq::body();
  if (!is_enable()) begin
    `uvm_error(get_name(), "This sequence is disabled and will be stopped for this reason.\n")
    this.kill();
  end
endtask // body

function string demo_base_vseq::convert2string();
  string s;
  s=$sformatf("%sSequence Name                   : %s\n", s,
              get_name());
  s=$sformatf("%sInterface Handler Name          : %s\n", s,
              m_if_handler!=null?m_if_handler.get_name():"NULL");
  return s;
endfunction // convert2string

/** Provides handle to primary reg_block to be used by class.  Optional.
* Must be implemented in child class.  No error if unused */
function void demo_base_vseq::set_reg_block(uvm_reg_block reg_block);
endfunction

function void demo_base_vseq::set_reg_map(uvm_reg_map map);
  m_default_map = map;
endfunction // set_reg_map

function uvm_reg_map demo_base_vseq::get_reg_map();
  return(m_default_map);
endfunction // get_reg_map

/**
* Callback task for dynamic sequences.
* If you want to have multiple entry points into your dynamic sequence,
* set a pointer to the dynamic sequence in your calling sequence,
* then it can call this task which can be overridden in the dynamic
* sequence.  Use id to identify different callbacks.  arg and obj are just
* convenience arguments to pass if needed.
*/
task demo_base_vseq::dtl_task(int id, int unsigned arg=0, uvm_object obj=null);
endtask

  /** set register env instance */
function void demo_base_vseq::set_reg_env(demo_register_env reg_env);

      m_register_env = reg_env;
      m_reg_model = reg_env.m_reg_model;

endfunction
  /** get register env instance */
function demo_register_env demo_base_vseq::get_reg_env();
  return m_register_env;
endfunction
function void demo_base_vseq::get_reg_model_handles();

      m_reg_model=m_register_env.m_reg_model;
      m_passive_reg_model=m_register_env.m_passive_reg_model;

      if (m_reg_model==null)
        `uvm_error(get_full_name(), $sformatf("m_reg_model is null"))

      if (m_passive_reg_model==null)
        `uvm_error(get_full_name(), $sformatf("m_passive_reg_model is null"))

      `uvm_info(get_full_name(), $sformatf("m_reg_model.get_full_name=%0s", m_reg_model.get_full_name()), UVM_FULL)
      `uvm_info(get_full_name(), $sformatf("m_passive_reg_model.get_full_name=%0s", m_passive_reg_model.get_full_name()), UVM_FULL)

endfunction
`endif // __DEMO_BASE_VSEQ_SV__
