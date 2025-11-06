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
 * @file   demo_base_test.sv
 * Base test from which all tests should extend
 *
 * Initial submission (creation) of this file
 * @author rharlan
 * @date   2015-12-02
 *
 * Latest submission of this file
 * $Revision: #69 $
 * $DateTime: 2024/10/24 08:14:05 $
 * $Author: tsymons $
 *
 */

`ifndef __DEMO_BASE_TEST__
`define __DEMO_BASE_TEST__

/**
 * Test from which all tbname tests should extend.
 *
 * All tbname tests shall extend from this class or one its sub-classes.
 *
 * ### Operation
 * We only use the run_phase() for the simulation phase. The run_phase() is split
 * into three tasks -
 *   -# startup()
 *   -# run_test()
 *   -# shutdown()
 *   .
 * Of these three, run_test() must be re-implemented by the user in their extended test.
 * All user level code for simulation must reside only in these three method's stack.
 * Use of lower level methods is highly encouraged instead of putting in code
 * directly into these three methods.
 *
 * __WARNING!!__ User __must not add__ any code here*/
virtual class demo_base_test extends uvm_test;
  //-------------------------------------------------------------------------------------
  // Declare members
  //-------------------------------------------------------------------------------------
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
  virtual demo_if                     m_chip_vif;
  demo_env                            m_chip_env;
  demo_tb_cfg                         m_chip_tb_cfg;
  demo_virtual_sequencer              m_chip_vsqr;
  demo_if_handler                     m_chip_if_handler;
  demo_config                         m_chip_cfg;
  custom_report_server                  m_report_server;
  crus_regex_report_catcher             m_report_catcher;
  bit                                   m_run_phase_started=0;
  bit                                   m_final_phase_reported=0;
  bit                                   m_aborted;
  crus_timeout_wheel                    m_timeout_wheel;
  int                                   m_num_build_errors=0;
  ///@}

  /**
   * @name Tbname Sequences
   * All sequences that are used in this test.
   */
  ///@{
  demo_seq_lib                        m_seq_lib;
  ///@}

  //-------------------------------------------------------------------------------------
  // Events
  //-------------------------------------------------------------------------------------
  uvm_event system_dut_reset_ev      =  uvm_event_pool::get_global("system_dut_reset_ev");
  uvm_event system_dut_reset_done_ev =  uvm_event_pool::get_global("system_dut_reset_done_ev");

  //-------------------------------------------------------------------------------------
  // Macros
  //-------------------------------------------------------------------------------------

  demo_register_env m_register_env;

  demo_reg_model m_reg_model;

  demo_reg_model m_passive_reg_model;
  //-------------------------------------------------------------------------------------
  // Methods
  //-------------------------------------------------------------------------------------
  extern function new(string name, uvm_component parent);
  extern virtual function void demote_errors();
  extern virtual function void set_overrides();
  extern virtual function void set_verbosity_overrides();
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual function void build_base();
  extern virtual function void config_vip();
  extern virtual function void update_config_vip();
  extern virtual function void build_if_handlers();
  extern virtual function void build_sequences();
  extern virtual function void connect_phase(uvm_phase phase);
  extern virtual function void end_of_elaboration_phase(uvm_phase phase);
  extern virtual function void start_of_simulation_phase(uvm_phase phase);
  extern         task          run_phase(uvm_phase phase); // not virtual. read method header
  pure virtual   task          run_test();
  extern virtual task          startup();
  extern virtual task          shutdown();
  extern virtual task          listen_reset_event();
  extern virtual function void final_phase(uvm_phase phase);
  extern virtual function void pre_abort();
  extern virtual function void debug_dump(bit include_topology=1, include_factory=1, include_config_db=1);
  extern virtual function void setup_sva_control();
  extern virtual function void setup_signal_handlers();

  extern virtual function void phase_ready_to_end (uvm_phase phase);
endclass : demo_base_test

//-------------------------------------------------------------------------------------
// Constructor
//-------------------------------------------------------------------------------------
function demo_base_test::new(string name, uvm_component parent);
  super.new(name, parent);
  if (!$test$plusargs("INDAGO")) begin
    m_report_server = new;
  end
  m_report_catcher = crus_regex_report_catcher::get();
  set_overrides();
  demote_errors();
  m_report_catcher.demote_fatals();// all fatal errors demoted in build phases
  setup_sva_control();
endfunction : new

/**
* Demotes Errors
* All error/fatal messages should be demoted here, rather than changing them in the code or
* commenting them out.  This ensures that no demotions will be forgotten.
*
* Demote an error by referencing the message ID of the error/fatal message.  This is the string that is
* the first argument to `uvm_error or `uvm_fatal. Any message with that message ID will be demoted to a
* warning, so it is best to ensure that they are unique.
*
* Example:
* m_report_catcher.demote_id("MYERR-99");
*/
function void demo_base_test::demote_errors();
  // temporarily demote fatals for accessing registers using password register incorrectly
  //m_report_catcher.demote_id("MY_ERR");
endfunction

/**
 * Place all type overrides here to take a effect before
 * anything else gets instantiated.
 *
 * @param
 */
function void demo_base_test::set_overrides();

endfunction // set_overrides

//-------------------------------------------------------------------------------------
// Build
//-------------------------------------------------------------------------------------
/**
 * Build phase method.
 *
 * Only ever write code that invokes other methods in
 * build_phase(). This helps with sub-classes
 * re-implmenting what they want or do not want in the
 * build_phase(). If at all you must add code here that
 * every sub-class must run, then add that code in
 * build_base() instead of this method.
 *
 * @param phase
 */
function void demo_base_test::build_phase(uvm_phase phase);
  super.build_phase(phase);

  // Note: recording_detail must always be set, as it causes random instability when only enabled for waves
  this.recording_detail = UVM_HIGH; // required for txn recorders
  uvm_config_db #(uvm_bitstream_t)::set(m_chip_env, "*", "recording_detail", UVM_HIGH); // reqd for txn recording in waves

  build_base();
  m_chip_cfg.dump(UVM_MEDIUM);
  config_vip();
  update_config_vip();
  setup_signal_handlers();
  crus_base_vseq::m_enable_default_vseq_timeouts = m_chip_cfg.m_enable_default_vseq_timeouts;
endfunction : build_phase

function void demo_base_test::build_base();
  //// For a multi-chip environment -
  //foreach(m_chip_env[i]) begin
  //  m_chip_env[i]    = demo_env::type_id::create($sformatf("m_chip_env%0d",i), this);
  //  uvm_config_db#(demo_env)::set(m_chip_env[i], "*", m_chip_env[i].get_name(), m_chip_env[i]);
  //  m_chip_tb_cfg[i] = m_chip_env[i].m_chip_tb_cfg;
  //end
  //m_chip_cfg     = m_chip_env[1].m_chip_cfg;

  //// For a single chip environment -
  // Push the env handle for everything under the env
  m_chip_env     = demo_env::type_id::create("m_chip_env", this);

  // Bring out the references up to the test level
  m_chip_tb_cfg  = m_chip_env.m_chip_tb_cfg;
  m_chip_cfg     = m_chip_env.m_chip_cfg;
  m_chip_tb_cfg.set_env(m_chip_env);
  m_chip_tb_cfg.m_chip_cfg = m_chip_cfg;
  if (m_report_server != null)
    m_report_server.enable_log_prefix(m_chip_cfg.m_enable_log_prefix);
endfunction // build_base

/**
 * Configure VIP settings.
 *
 * You can modify the default VIP configuration settings by overriding this function in your test.
 *
 * Be sure to call super.config_vip() at the START of the function
 * so that your changes override any defaults.
 */
function void demo_base_test::config_vip();
  m_chip_tb_cfg.create_cfg();
endfunction // config_vip

/** Applies final VIP configuration settings and sends them to the VIPs.
* Generally not needed to be overridden in user tests */
function void demo_base_test::update_config_vip();
  m_chip_tb_cfg.config_vip();
  m_report_catcher.set_max_id_count(m_chip_cfg.m_max_id_count);
endfunction

function void demo_base_test::connect_phase(uvm_phase phase);
  super.connect_phase(phase);
  if (m_report_server != null) begin
    m_num_build_errors = m_report_server.get_severity_count(UVM_ERROR);
    `uvm_info(get_name(), $sformatf("m_num_build_errors=%0d", m_num_build_errors), UVM_HIGH)
  end
  m_report_catcher.restore_fatals();
  m_chip_vsqr = m_chip_env.m_chip_vsqr;
  m_timeout_wheel = m_chip_env.m_timeout_wheel;
  set_verbosity_overrides();
  m_register_env = m_chip_env.m_register_env;
  m_reg_model = m_register_env.m_reg_model;
  m_passive_reg_model = m_register_env.m_passive_reg_model;
endfunction

/**
* Setup component verbosities and verbosity control here.
*/
function void demo_base_test::set_verbosity_overrides();

  m_chip_env.m_verbo_control.add_component("test", this, UVM_NO_HIER);
  //m_chip_env.m_verbo_control.set_verbosity("vip=none");
endfunction

//-------------------------------------------------------------------------------------
// End of Elaboration
//-------------------------------------------------------------------------------------
function void demo_base_test::end_of_elaboration_phase(uvm_phase phase);
  uvm_table_printer printer=new();

  if (m_chip_cfg.m_debug_dump) begin
    // USE +DEBUG_DUMP will enable this
    // Please do not enable this on verbosity.  Cadence bug causes it to fatal out.
    debug_dump();
  end
  if (m_chip_cfg.m_timeout_us > 0) begin
    // from +TIMEOUT=N, where N is in micro-seconds
    int unsigned timeout;
    string splits[$];

    uvm_split_string(m_chip_cfg.m_timeout_us, ",", splits);// Removes just %d portion of %d,%s format from UVM_TIMEOUT, if used
    timeout = splits[0].atoi();
    uvm_top.set_timeout(timeout * 1us);
    `uvm_info(get_name(), $sformatf("Set global timeout to %0d us, using +TIMEOUT option", timeout), UVM_NONE)
  end
endfunction : end_of_elaboration_phase

//-------------------------------------------------------------------------------------
// Start of Simulation
//-------------------------------------------------------------------------------------
function void demo_base_test::start_of_simulation_phase(uvm_phase phase);
  build_if_handlers();
  build_sequences();
endfunction // start_of_simulation

function void demo_base_test::build_if_handlers();
  // VIFs must be retrieved post-build because it is still developing in build phase
  m_chip_vif         = m_chip_env.m_chip_vif;
  m_chip_if_handler  = m_chip_env.m_chip_if_handler;
endfunction // build_if_handlers

/**
 * Build the sequences for this test.
 *
 * Before sequences can be created, the sequence instances
 * must be declared as class members. The sequeunce class name and
 * instance names are used in the creation macro and those parameters
 * must be same as the ones declared for this class.
 *
 * Sequence creation uses a macro for creating sequences.
 * Following items are set as part of the library creation-
 * - Tbname IF handler instance demo_base_vseq::m_if_handler
 * .
 * Developers need to make sure that IF handler instance is
 * available before this method is invoked. The register access
 * sequence is created in the macro definiton.
 *
 * @param
 */
function void demo_base_test::build_sequences();
  m_seq_lib = demo_seq_lib::type_id::create("m_seq_lib");
  m_seq_lib.set_virtual_sequencer(m_chip_vsqr);
  m_seq_lib.set_reg_env(m_register_env);
  m_seq_lib.build_sequences();
endfunction // build_sequences

//-------------------------------------------------------------------------------------
// Run
//-------------------------------------------------------------------------------------
/**
 * Never re-implement this run_phase() method.
 *
 * The run_phase is always supposed to be this
 * one implementation. If users want to modify behavior
 * they can re-implement the following methods -
 * - startup()
 * - run_test()
 * - shutdown()
 * .
 *
 * All action for the test must be implemented in method
 * run_test() and its call stack.
 *
 * @param phase
 * @return <ReturnValue>
 */
task demo_base_test::run_phase(uvm_phase phase);

  if (m_chip_cfg.m_enable_watchdog_timer)
    m_timeout_wheel.watchdog_enable(1.0);// 1ms watchdog timeout
  m_report_catcher.m_max_runtime_after_error = m_chip_cfg.m_max_runtime_after_error;
  phase.raise_objection(this);
  m_run_phase_started = 1;
  m_chip_vsqr.m_iteration = 1;
  super.run_phase(phase);
  listen_reset_event();

  while (m_chip_vsqr.m_iteration <= m_chip_cfg.m_test_iterations) begin
    `uvm_info(get_name(), $sformatf("*** Beginning test iteration = %0d of %0d ***", m_chip_vsqr.m_iteration, m_chip_cfg.m_test_iterations), UVM_MEDIUM)
    if (!m_chip_cfg.m_stim_cov_enabled)
      startup();
  `ifdef ENABLE_SAVE_AND_RESTORE
    begin
      `uvm_info(get_name(), $sformatf("Saving checkpoint: startup_complete after startup_vseq completed"), UVM_MEDIUM)
      $save("startup_complete");
      #0 `uvm_info(get_name(), "After checkpoint: startup_complete", UVM_MEDIUM)
    end
  `endif
    run_test();
    shutdown();
    m_chip_vsqr.m_iteration += 1;
  end

  phase.drop_objection(this);
endtask : run_phase

/**
* Called when phase has been completed by all components, and all associated
* objections have been dropped
*/
function void demo_base_test::phase_ready_to_end (uvm_phase phase);
  if (phase.is(uvm_run_phase::get())) begin
    m_timeout_wheel.report_timeouts();// must be called while still in run_phase, as timeout threads are killed after run phase terminates
  end
endfunction

//-------------------------------------------------------------------------------------
// Test related Tasks
//-------------------------------------------------------------------------------------
/**
 * Startup the DUT.
 *
 * Specifically, brings the DUT out of reset and starts any
 * required clocks.
 *
 * @param
 * @return <ReturnValue>
 */
task demo_base_test::startup();
  m_seq_lib.m_startup_vseq.start(m_chip_vsqr);
endtask // startup

/**
 * Perform controlled shutdown.
 *
 * Implement this method and document what
 * specifically is done here.
 *
 * @param
 * @return <ReturnValue>
 */
task demo_base_test::shutdown();
  m_seq_lib.m_shutdown_vseq.start(m_chip_vsqr);
endtask // shutdown

/**
 * Start a task to listen for random reset event trigger
 *
 * @param
 * @return <ReturnValue>
 */
task demo_base_test::listen_reset_event();
  fork
    forever begin
      system_dut_reset_ev.wait_trigger();
      m_seq_lib.m_reset_vseq.start(m_chip_vsqr);
    end // forever
  join_none
endtask // listen_reset_event

function void demo_base_test::final_phase(uvm_phase phase);
  super.final_phase(phase);

  if (m_report_server != null && !m_final_phase_reported)
    m_report_server.display_abbreviations();
  m_final_phase_reported = 1;
endfunction

/**
* Executes when sim terminates with uvm_error or uvm_fatal
* Also called by final block from tb_top
*/
function void demo_base_test::pre_abort();
  crus_timeout_wheel twheel = crus_timeout_wheel::get(); // in case abort occurs before wheel is available

  `uvm_info(get_name(), "Executing pre_abort() in base test", UVM_NONE)
  if (m_aborted) begin
    `uvm_info(get_name(), "ERROR: pre_abort() already called - terminating endless loop", UVM_NONE)
    $finish(2);// must terminate with $finish, else UVM goes into endless loop calling pre_abort()
  end
  m_aborted = 1;
  if (m_final_phase_reported)
    return; // sim already terminated normally
  if (m_report_server != null)
    m_report_server.enable_stacktrace(.enable(0));// disable $stacktrace for final reporting
  twheel.pre_abort();
  if (!m_run_phase_started)
    begin
    if (m_num_build_errors==0) // 2023_07_07, -cdemarco (see NOTE_calling_debug_dump_at_end_of_sim)
      debug_dump(.include_topology(0), .include_factory(0), .include_config_db(0)); // display debug info if sim terminated prior to run phase
    end
  if (m_report_server != null)
    m_report_server.display_abbreviations();
endfunction

function void demo_base_test::debug_dump(bit include_topology=1, include_factory=1, include_config_db=1);

  if (include_topology) begin
    uvm_table_printer printer=new();
    //m_printer.knobs.depth = 5;
    printer.knobs.full_name = 1;
    printer.knobs.depth = 99;
    printer.knobs.reference = 2;
    `uvm_info("DEBUG", "************************************ UVM Topology dump *************************************************", UVM_NONE)
    uvm_top.print_topology(printer);  // 2023_08_01, -cdemarco (see NOTE_on_topology_and_config_db_dumps)
    `uvm_info("DEBUG", "********************************************************************************************************", UVM_NONE)
  end

  if (include_factory) begin
    `uvm_info("DEBUG", "************************************ UVM Factory dump  *************************************************", UVM_NONE)
    factory.print(.all_types(0));
    `uvm_info("DEBUG", "********************************************************************************************************", UVM_NONE)
  end

  if (include_config_db) begin // 2023_08_01, -cdemarco (see NOTE_on_topology_and_config_db_dumps)
    `uvm_info("DEBUG", "************************************ UVM Config DB dump *************************************************", UVM_NONE)
     uvm_config_db #(int)::dump();
    `uvm_info("DEBUG", "********************************************************************************************************", UVM_NONE)
  end
endfunction

// FIXME: move this function to demo_config.sv (following the pattern set by Tom in Beale) where it can still make
// FIXME: use of variables from that object in the calls to these config methods.
function void demo_base_test::setup_sva_control();
  crus_assertion_control sva_control=crus_assertion_control::get();  // 2020_11_16, -cdemarco (see NOTE_on_sva_control_singleton)

`ifdef CRUS_ASSERTION_CONTROL_DPI  // 2020_11_16, -cdemarco (see NOTE_on_CRUS_ASSERTION_CONTROL_DPI)
  // FIXME cabvip_ms_pkg::trigger_assertions_ev = sva_control.m_vif.asserton_ev;
`endif
endfunction
  // regarding verbosity of sva_control:
  //   "default" in set_default_report_verbosity meaning in the absence of overriding plusarg +sva_control_verbosity (but, m_verbo_control can still subsequently override)
  //   UVM_NONE should kill the printing by default (as this uses uvm_component::set_report_id_verbosity_hier( string id, int verbosity);

function void demo_base_test::setup_signal_handlers();
  crus_signal_handler singleton = crus_signal_handler::get();
  crus_jobman_timeout_handler jobman_timeout_handler=new("jobman_timeout_handler");
  crus_sigterm_handler sigterm_handler=new("sigterm_handler");

  singleton.append_handler(.signal(SIGUSR1), .handler(jobman_timeout_handler));
  singleton.append_handler(.signal(SIGTERM), .handler(sigterm_handler));
endfunction

`endif //  `ifndef __DEMO_BASE_TEST__

// ----------------------------------------
// 2020_11_16, -cdemarco (NOTE_on_sva_control_singleton)
// ----------------------------------------
// We need to create the crus_assertion_control singleton class no later than the
// build_phase since UVM does not allow uvm_components to be created beyond that
// point in the phase sequencing timeline. The following error would result:
//
//   UVM_FATAL-(:0) crus_assertion_control 0.000us [ILLCRT] It is illegal to create
//   a component ('crus_assertion_control' under '') after the build phase has ended.
//
// This can happen in the tb_env::setup_verbosity_control which is invoked from
// end_of_elaboration_phase. When ENABLE_SVA_CONTROL=Y in the ProjMakefile then
// the crus_assertion_control_top module included as a -top scope will build the
// singleton. But, if we exclude assertion control with ENABLE_SVA_CONTROL=N,
// then the -top crus_assertion_control_top will be omitted, and in that case,
// we  need to ensure that the crus_assertion_control singleton instance is created
// with a get() call in base_test::build_phase() before any other code in the
// TB can invoke crus_assertion_control::get() later in the timeline after build.

// ----------------------------------------
// 2020_11_16, -cdemarco (NOTE_on_CRUS_ASSERTION_CONTROL_DPI)
// ----------------------------------------
// Added the `ifdef CRUS_ASSERTION_CONTROL_DPI around the assertion control
// for the case that ENABLE_SVA_CONTROL=N in the ProjMakefile.
// The utility code itself should take care of this for all API calls if
// CRUS_ASSERTION_CONTROL_DPI is not defined, but this provides further
// safeguard for a clean removal of functionality if ENABLE_SVA_CONTROL=N is
// set.

// ----------------------------------------
// 2023_07_07, -cdemarco (NOTE_calling_debug_dump_at_end_of_sim)
// ----------------------------------------
// It has been noticed that the following fatal exception will occur when we call debug_dump() under
// a specific set of conditions. If the VPI end_of_simulation callback is used to call the sv_end_of_sim
// DPI export in chip_top, which then invokes the base_test's pre_abort() function, then the following
// fatal exception will sometimes occur. The conditions that seem to lead to this occur when there are
// UVM_ERRORs that have occurred from the build_phase, which cause UVM to exit the simulation before
// reaching the end_of_elaboration phase. Otherwise, calling debug_dump() at the end of the simulation
// doesn't seem to cause this fatal exception. So, to get around this, the number of UVM_ERRORs counted
// by the report server is sampled at the start of the connect_phase, and use to gate off the call to the
// debug_dump() function if some number of build_phase errors has occurred.
//
// xmsim: *F,INTERR: INTERNAL EXCEPTION
// Observed simulation time : 0 FS + 18
// -----------------------------------------------------------------
// The tool has encountered an unexpected condition and must exit.
// Contact Cadence Design Systems customer support about this
// problem and provide enough information to help us reproduce it,
// including the logfile that contains this error message.
//   TOOL: xmsim(64)       23.03-s001
//   HOSTNAME: farma530.crystal.cirrus.com
//   OPERATING SYSTEM: Linux 3.10.0-1160.88.1.el7.x86_64 #1 SMP Sat Feb 18 13:27:00 UTC 2023 x86_64
//   MESSAGE: sv_seghandler - trapno -1 addr(0x48)
// -----------------------------------------------------------------
// csi-xmsim - CSI: Cadence Support Investigation, sending details to /sims/dv_dev_tb/results/cdemarco/trunk1/run7/xmsim_30222.err
// csi-xmsim - CSI: investigation complete, send /sims/dv_dev_tb/results/cdemarco/trunk1/run7/xmsim_30222.err to Cadence Support
// ***Current stack trace:
//  -->[SSS Overhead    ] 0xdf78e0  <don't know>
//  -->[User Code       ] 0x2ae5ea254861 <don't know>         /tools/synopsys/verdi/R-2020.12-1/share/PLI/IUS/LINUX64/libsscore_xcelium171.so
//  -->[User Code       ] 0x2ae5d8c0e630 <don't know>         /lib64/libpthread.so.0
//  -->[SSS Overhead    ] 0xdf78e0  <don't know>
//  -->[SSS Overhead    ] 0xdf9690  <don't know>
//  -->[CMD Overhead    ] 0x7162ce  <don't know>
//  -->[CMD RUN/CMD Overhead] 0x718993  simcmd_run           + 74a
//  -->[CMD Overhead    ] 0x7195b6  <don't know>
// xmsim: Memory Usage - Final: 220.6M, Peak: 220.6M, Peak virtual: 506.7M
// xmsim: CPU Usage - 0.5s system + 1.4s user = 1.9s total (2.2s, 86.3% cpu)
// TOOL:   xrun(64)        23.03-s001: Exiting on Jul 07, 2023 at 19:01:36 CDT  (total: 00:00:03)
// make: *** [sim_only_xrun] Error 255

// ----------------------------------------
// 2023_08_01, -cdemarco (NOTE_on_topology_and_config_db_dumps)
// ----------------------------------------
// It's been observed that the call to uvm_top.print_topology(printer) and uvm_config_db::dump
// in the debug_dump() task called from pre_abort() crashes the simulation with
// xmsim: *F,INTERR: INTERNAL EXCEPTION when called at end of sim:
//
// xmsim: *F,INTERR: INTERNAL EXCEPTION
// Observed simulation time : 10 US + 0
// -----------------------------------------------------------------
// The tool has encountered an unexpected condition and must exit.
// Contact Cadence Design Systems customer support about this
// problem and provide enough information to help us reproduce it,
// including the logfile that contains this error message.
//   TOOL: xmsim(64)       23.03-s001
//   HOSTNAME: cadws1180.ad.cirrus.com
//   OPERATING SYSTEM: Linux 3.10.0-1160.59.1.el7.x86_64 #1 SMP Wed Feb 16 12:17:35 UTC 2022 x86_64
//   MESSAGE: sv_seghandler - trapno -1 addr(0x48)
// -----------------------------------------------------------------
//
// This was observed in //dv_dev_tb/main on the following smoke sim on edition #750
// jobman -t example_test -seed 1 -make-opts "ms=1 config=config_sch optsfile=amsControlSpectre_shortsim " -source all --disable_default_vseq_timeouts -clean --no_warning_promotions -comp-opts="-xmwarn CUVMMP" -name ams
//
// Until this can be effectively address, the call to uvm_top.print_topology(printer)
// is commented out from debug_dump().
