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
 * @file   demo_env.sv
 * Top-level TB environment for the chip
 *
 * Initial submission (creation) of this file
 * @author
 * @date   2016-05-10
 *
 * Latest submission of this file
 * $Revision: #74 $
 * $DateTime: 2024/09/27 10:14:48 $
 * $Author: tsymons $
 *
 */

`ifndef __DEMO_ENV__
`define __DEMO_ENV__

/** Environment Class that holds all VIP environments and all components needed
    in the TB.*/
class demo_env extends uvm_env;

  //-------------------------------------------------------------------------------------
  // Factory Registration
  //-------------------------------------------------------------------------------------
  `uvm_component_utils(demo_env)

  //-------------------------------------------------------------------------------------
  // Declare ports
  //-------------------------------------------------------------------------------------

  //-------------------------------------------------------------------------------------
  // Declare members
  //-------------------------------------------------------------------------------------

  int m_chip_num=-1;
  string m_chip_instance = "None";// absolute path to demo_instance for current chip

  /**Top virtual interface for this environment*/
  virtual demo_if           m_chip_vif;

  /** Top chip level config container for this environment*/
  demo_config               m_chip_cfg;

  /**Top configuration object for this environment*/
  demo_tb_cfg               m_chip_tb_cfg;

  /**Top virtual sequencer for this environment*/
  demo_if_handler           m_chip_if_handler;

  /**Top virtual sequencer for this environment*/
  demo_virtual_sequencer    m_chip_vsqr;

  /** Register env */

  /** Timeout Wheel */
  crus_timeout_wheel          m_timeout_wheel;

  demo_coverage_wrapper     m_cov_wrap;

  demo_scoreboard_wrapper   m_scoreboard_wrapper;

  crus_verbosity_control        m_verbo_control;

  demo_register_env m_register_env;

  // crus_tcl_sv_util_comp
      crus_tcl_sv_util_comp m_tsv_comp;
      crus_tcl_sv_util_cfg  m_tsv_cfg;


  apb_env m_apb_env;
  //-------------------------------------------------------------------------------------
  // Declare methods
  //-------------------------------------------------------------------------------------
  extern function new(string name, uvm_component parent);
  extern virtual function void initialize();
  extern virtual function void build_basic();
  extern virtual function void build_vips();
  extern virtual function void build_scoreboards();
  extern virtual function void build_coverage();
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual function void connect_basic();
  extern virtual function void connect_sequencers();
  extern virtual function void connect_coverage();
  extern virtual function void connect_scoreboards();
  extern virtual function void connect_phase(uvm_phase phase);
  extern virtual function void end_of_elaboration_phase(uvm_phase phase);
  extern virtual function void setup_verbosity_control();
  extern virtual function void display_verbosities(uvm_component comp);

  extern virtual task run_phase(uvm_phase phase);
  extern virtual task heartbeat_thread();
    extern virtual function void build_regs();
endclass : demo_env

//-------------------------------------------------------------------------------------
// Constructor
//-------------------------------------------------------------------------------------
function demo_env::new(string name, uvm_component parent);
  super.new(name, parent);
  initialize();
endfunction : new

function void demo_env::initialize();

  // Send interface to everything under this class
  cuvm_config_db#(virtual demo_if)::cget(null, get_name(), "demo_if", m_chip_vif, `__FILE__, `__LINE__);
  uvm_config_db#(virtual demo_if)::set( this, "*", "demo_if", m_chip_vif);

  // Send env down to everythin in this calls. For example DMS env.
  // The attribute name is set to demo_env because it must be something constant
  // even thought there could be more than one such ENVs instantiated.
  // It should be constant becuase lower level components need someting constant
  // to refer to for getting the ENV ref out of the config DB.
  // We are not pushing down the ENV handle down to the last leaf level by setters.
  uvm_config_db#(demo_env)::set(this, "*", "demo_env", this);

  m_chip_cfg = m_chip_vif.chip_cfg;
  // Send config to everything under this class
  uvm_config_db#(demo_config)::set( this, "*", "demo_config", m_chip_cfg);

  m_chip_tb_cfg = demo_tb_cfg::type_id::create(get_name());
  uvm_config_db#(demo_tb_cfg)::set(this, "*", "tb_cfg", m_chip_tb_cfg);

  // IF handler must be same name as env
  m_chip_if_handler  = demo_if_handler::type_id::create(get_name(), this);
  uvm_config_db#(demo_if_handler)::set(this, "*", "if_handler", m_chip_if_handler);

  // get the crus_tcl_sv_util_cfg
      if (!uvm_config_db#(crus_tcl_sv_util_cfg)::get(null, get_name(), "crus_tcl_sv_util_cfg", m_tsv_cfg))
        `uvm_error(get_name(), "failed to get crus_tcl_sv_util_cfg from config_db")

endfunction // initialize

//-------------------------------------------------------------------------------------
// Build
//-------------------------------------------------------------------------------------
function void demo_env::build_phase(uvm_phase phase);
  super.build_phase(phase);
  build_basic();
  build_regs();
  build_vips();
  build_coverage();
  build_scoreboards();
endfunction : build_phase

function void demo_env::build_basic();
  m_chip_vsqr = demo_virtual_sequencer::type_id::create("m_tbname_vsqr", this);
  m_timeout_wheel = crus_timeout_wheel::get();
  m_timeout_wheel.set_precision(crus_dpi::get_time_precision());
  m_verbo_control      = crus_verbosity_control::get();
  m_scoreboard_wrapper = demo_scoreboard_wrapper::type_id::create("m_scoreboard_wrapper", this);
endfunction // build_basic

function void demo_env::build_vips();
  //VIP environment name must be the same as the top level configuration object of that VIP

  // Instance of the crus_tcl_sv_util_comp
      m_tsv_comp = crus_tcl_sv_util_comp::type_id::create("m_tsv_comp", this);

  m_apb_env = apb_env::type_id::create("m_apb_env", this);
  m_apb_env.m_cfg = m_chip_tb_cfg.m_apb_cfg;
endfunction // build_vips

function void demo_env::build_coverage();
  m_cov_wrap = demo_coverage_wrapper::type_id::create("m_cov_wrap", this);
endfunction // build_coverage

function void demo_env::build_scoreboards();
endfunction // build_scoreboards

//-------------------------------------------------------------------------------------
// Connect
//-------------------------------------------------------------------------------------
function void demo_env::connect_phase(uvm_phase phase);
  super.connect_phase(phase);
  connect_basic();
  connect_sequencers();
  connect_coverage();
  connect_scoreboards();
endfunction // connect_phase

function void demo_env::connect_basic();

  // Casting the IP reg block to the uvm_reg_block of the VIP
      void'($cast(m_tsv_comp.m_tsv_reg_block,  m_register_env.m_reg_model));

      // Casting this env to m_tsv_comp, providing access to the sequencers
      void'($cast(m_tsv_comp.m_tsv_env, this));

      m_tsv_comp.m_tsv_cfg  = m_tsv_cfg;

endfunction // connect_basic

function void demo_env::connect_sequencers();

  m_chip_vsqr.m_chip_cfg = m_chip_cfg;
endfunction // connect_sequencers

function void demo_env::connect_coverage();
endfunction // connect_coverage

function void demo_env::connect_scoreboards();
endfunction // connect_scoreboards

function void demo_env::end_of_elaboration_phase(uvm_phase phase);
  setup_verbosity_control();
endfunction // end_of_elaboration_phase

 /**
 * Setup verbosity 'groups' for command-line verbosity control.
 * Control verbosity of groups from command line as follows:
 * +verbo=group=verbosity,group=verbosity
 * E.g. +verbo=I2C=debug,DMS=none
 *
 * "test" controls messages from UVM Test
 * "top" controls messages from non-components, non-sequences - mainly objects and modules, or anything displayed with 'reporter' as instance
 * Note message control is applied at start of connect phase, so build phase and time zero from modules is not controlled
 */
function void demo_env::setup_verbosity_control();
  uvm_root top = uvm_root::get();
  string vip_list[$];
  crus_assertion_control sva_control;
  m_verbo_control.add_description("ral", "All things RAL, except translator messages");
  m_verbo_control.add_description("ral_predict", "RAL Predictors/Translators");
  m_verbo_control.add_component("ral", m_register_env);
  m_verbo_control.add_filename_filter("cuvm", top, "cuvm_");
  m_verbo_control.add_filename_filter("frontdoor", m_register_env, "frontdoor");
  m_verbo_control.add_from("ral", {"cuvm"});
  m_verbo_control.add_from("ral_all", {"ral", "ral_predict", "frontdoor"});

  m_verbo_control.add_description("test", "UVM Test component");
  m_verbo_control.add_description("top", "uvm_root: all messages from non-components or non-sequences");
  m_verbo_control.add_description("ral", "All things RAL, except translator messages");
  m_verbo_control.add_description("ral-xltr", "RAL Translators");
  m_verbo_control.add_description("vip", "All VIPs");
  m_verbo_control.add_description("svactl", "SVA Control Utility messages");
  m_verbo_control.add_description("cov", "All coverage components");
  m_verbo_control.add_description("seq", "Virtual sequencer - most sequence messages");

  m_verbo_control.add_component("top", top, UVM_NO_HIER);
  m_verbo_control.add_component("env", this);

  // VIPs
  m_verbo_control.add_component("apb", m_apb_env);
  vip_list.push_back("apb");
  // TEMPLATE-INSERT VIP-VERBO-CTL

  m_verbo_control.add_from("vip", vip_list);

  // Misc
  m_verbo_control.add_component("if_handler", m_chip_if_handler);
  m_verbo_control.add_component("seq", m_chip_vsqr);

`ifdef CRUS_ASSERTION_CONTROL_DPI
  sva_control=crus_assertion_control::get();
  m_verbo_control.add_component("svactl", sva_control);

`endif
  m_verbo_control.apply(UVM_NONE);
  m_verbo_control.display(UVM_NONE);

  //display_verbosities();

  `uvm_info(get_name(), "Test msg from uvm_test", UVM_MEDIUM)
  top.uvm_report_info(get_name(), "Test msg from uvm_root", UVM_MEDIUM);
endfunction

/** Display verbosity setting of given component and all it's children, and their children, etc. */
function void demo_env::display_verbosities(uvm_component comp);
  string name;

  if (comp.get_first_child(name))
    do begin
      uvm_component child = comp.get_child(name);
      uvm_verbosity verbo = uvm_verbosity'(child.get_report_verbosity_level());
      `uvm_info(name, $sformatf("Verbosity=%s for %s", verbo.name(), child.get_full_name()), UVM_MEDIUM)
      display_verbosities(child);
    end while (comp.get_next_child(name));
endfunction

task demo_env::run_phase(uvm_phase phase);
  fork
    heartbeat_thread();
  join_none
endtask: run_phase

task demo_env::heartbeat_thread();
  longint start_epoch_sec = svlib_pkg::sys_dayTime();
  longint last_epoch_sec = start_epoch_sec;
  longint curr_epoch_sec;
  longint time_ms;

  forever begin
    #(1ms);
    time_ms++;
    curr_epoch_sec = svlib_pkg::sys_dayTime();
    `uvm_info("HEARTBEAT", $sformatf("Sim duration: %0d s Average performance [time to simulate 1 ms]: %0d s Current performance [time to simulate last 1 ms]: %0d s",
                                     curr_epoch_sec-start_epoch_sec, (curr_epoch_sec-start_epoch_sec)/time_ms, curr_epoch_sec-last_epoch_sec), UVM_LOW)
    last_epoch_sec = curr_epoch_sec;
  end
endtask: heartbeat_thread

function void demo_env::build_regs();

  m_register_env  = demo_register_env::type_id::create("m_register_env", this);
  uvm_config_db#(demo_register_env)::set(this, "*", "m_register_env", m_register_env);
  m_chip_vsqr.m_register_env=m_register_env;
endfunction
`endif //  `ifndef __DEMO_ENV__
