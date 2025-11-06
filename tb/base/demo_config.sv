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
 * @file   demo_config.sv
 * Description for file demo_config.sv
 *
 * Initial submission (creation) of this file
 * @author tsymons
 * @date   2019-02-18
 *
 * Latest submission of this file
 * $Revision: #60 $
 * $DateTime: 2024/10/24 08:20:10 $
 * $Author: tsymons $
 *
 */

`ifndef __DEMO_CONFIG_SV__
`define __DEMO_CONFIG_SV__

/**
 * Collection of chip level simulation and compile settings.
 *
 */
class demo_config extends uvm_object;

  `uvm_object_utils(demo_config)

  uvm_event m_user_opts_ready_ev;
  bit m_user_opts_ready;

  // Enables the IPX RTL parameter checks:
  bit ipx_rtl_param_test = 0;

  int m_chip_num=-1;
  string m_chip_num_str="";

  /**
   * @name User Tunable Parameters
   * Users can access these member variables to affect the behavior
   * of the sequence.
   */
  ///@{
  /** External MCLK frequence in Hz. Defined by macro
   *  EXT_MCLK_FREQ_HZ (integer value).*/
  int                  m_mclk_freq_hz;

  // Example to show how to config variable that impacts interface hookup (see m_invert_clk in demo_if)
  bit                  m_invert_mclk;

  // Enable FIFO Scoreboard for bit-accurate checking
  bit                  m_fifo_scbd_en;
  ///@}

  // Reset settings for startup and shutdown run phases
  bit                  m_startup_reset  = 1;
  bit                  m_shutdown_reset = 0;

  // SVA control
  bit                  m_sva_enable_msgs=1; // set this to one if you want to get crus_assertion_control messaging enabled by default (at UVM_HIGH verbosity) in the absence of overriding plusargs
  bit                  m_sva_enable_log=1;
  bit                  m_sva_enable_objections=0;
  int                  m_sva_max_report_count=-1; // set to -1 to report all assertions affected per $asserton/off/kill call.
  bit                  m_sva_forbid_disable=0;
  bit                  m_sva_enable_permanent_kill=1;
  bit                  m_sva_no_outstanding_disable=0; // 2021_09_04, -cdemarco (see NOTE_on_outstanding_disable)
  uvm_severity_type    m_sva_actbdn_bad_ref_severity=UVM_ERROR; // bad assertion paths in a $asserton/off/kill call will produce a UVM_ERROR
  uvm_severity_type    m_sva_regex_no_match_severity=UVM_ERROR; // RegEx in a $asserton/off/kill call not matching any assertions will produce a UVM_ERROR

  bit                  m_gatesim=0;
  uvm_verbosity        m_timeout_wheel_verbosity=UVM_MEDIUM;
  longint              m_reg_access_timeout_duration=-1;
  bit                  m_pte_mode=0;// enable PTE vector generation

  bit                  m_debug_dump;// enable topology/config/factory dump
  int                  m_max_id_count = 10;// max times same error/warning is repeated
  string               m_default_map ;
  bit                  m_no_dut = 0;
  string               m_timeout_us = 0;

  string               m_bindir;

  bit                  m_enable_isr_handling = 1;

  int                  m_test_iterations = 1;
  bit                  m_enable_log_prefix = 1;

  bit m_enable_default_vseq_timeouts=1;

  bit m_enable_watchdog_timer=1;
  real m_max_runtime_after_error=1.0; // in ms
  bit m_use_stim_for_cov;

  bit m_dumping_waves=0; // boolean value indicates that we requested a wave dump, to gate calling begin_tr()/end_tr()

  bit m_stim_cov_enabled;

  int m_stim_cov_loops=1;

  extern function new(string name="");
  extern virtual function void initialize();
  extern virtual function void parse_cmd_line();
  extern virtual task wait_for_config_updates();
  extern virtual function void get_sva_control_plusargs();
  extern virtual function void setup_sva_control();
  extern virtual function string dump_severity(uvm_severity_type sev);
  extern virtual function void dump(uvm_verbosity verbosity=UVM_MEDIUM);

endclass // demo_config

//////////////////////////////////////////////
// BEGIN EXTERN METHOD IMPLEMENTATION HERE. //
//////////////////////////////////////////////

function demo_config::new(string name="");
  string en_prefix;

  super.new(name);
  m_user_opts_ready_ev = new;
  m_user_opts_ready = 0;
  `ifdef NO_DUT
    m_no_dut = 1;
  `else
    m_no_dut = 0;
  `endif
  initialize();
  parse_cmd_line();
  m_user_opts_ready = 1;
  m_user_opts_ready_ev.trigger();
  en_prefix = crus_util_pkg::getenv("UVM_ENABLE_LOG_PREFIX");
  if (en_prefix == "Y")
    m_enable_log_prefix = 1;
  else if (en_prefix == "N")
    m_enable_log_prefix = 0;
endfunction // new()

/**
  * Testbench module/interfaces must call this task before accessing any
  * values from this config object. This is to wait for possible
  * user updates to config variables.  Users may update these variables from
  * tests, which happens in a later delta cycle than typical testbench update time.
  * Plusargs are also applied after the test updates, so you must call this task
  * to wait for those updates as well.
  */
task demo_config::wait_for_config_updates();
  if (!m_user_opts_ready)
    m_user_opts_ready_ev.wait_ptrigger();
endtask

function void demo_config::initialize();
  m_mclk_freq_hz = 12.0e6;
  setup_sva_control();
endfunction // initialize

function void demo_config::parse_cmd_line();
  string tw_verbo, str;

  void'($value$plusargs("BINDIR=%s", m_bindir));
  void'($value$plusargs("INVERT_CLK=%b", m_invert_mclk));
  void'($value$plusargs("FIFO_SCBD_EN=%b", m_fifo_scbd_en));

  void'($value$plusargs("PTE_MODE=%b", m_pte_mode));

  void'($value$plusargs("STARTUP_RESET=%d", m_startup_reset));
  void'($value$plusargs("SHUTDOWN_RESET=%d", m_shutdown_reset));

  void'($value$plusargs("DEBUG_DUMP=%d", m_debug_dump));

  if($value$plusargs("TIMEOUT_WHEEL_VERBOSITY=%s", tw_verbo)) begin
    case (tw_verbo.toupper())
      "UVM_NONE",   "NONE"  : m_timeout_wheel_verbosity = UVM_NONE;
      "UVM_LOW",    "LOW"   : m_timeout_wheel_verbosity = UVM_LOW;
      "UVM_MEDIUM", "MEDIUM": m_timeout_wheel_verbosity = UVM_MEDIUM;
      "UVM_HIGH",   "HIGH"  : m_timeout_wheel_verbosity = UVM_HIGH;
      "UVM_DEBUG",  "DEBUG" : m_timeout_wheel_verbosity = UVM_DEBUG;
      "UVM_FULL",   "FULL"  : m_timeout_wheel_verbosity = UVM_FULL;
    endcase
  end
  void'($value$plusargs("REG_ACCESS_TIMEOUT=%0d", m_reg_access_timeout_duration));
  void'($value$plusargs("USE_ISR=%b", m_enable_isr_handling));
  void'($value$plusargs("TIMEOUT=%s", m_timeout_us));

  if ($value$plusargs("MAP=%s", str)) begin
    case (str.toupper())
      // TEMPLATE-INSERT REG-MAP-SELECT
      "NONE": m_default_map="NONE"; // allows for testing insert-ral-setup before a bus VIP is installed (I2C, SPI, etc) by a subsequent stitcher call.
      default: `uvm_error("INVALID-REG-MAP", $sformatf("Unrecognized reg map with+MAP=%s", str))
    endcase
  end

  void'($value$plusargs("ITERATIONS=%d", m_test_iterations));
  void'($value$plusargs("ENABLE_DEFAULT_VSEQ_TIMEOUTS=%b", m_enable_default_vseq_timeouts));
  void'($value$plusargs("ENABLE_WATCHDOG_TIMER=%b", m_enable_watchdog_timer));

  void'($value$plusargs("USE_STIM_FOR_COV=%b", m_use_stim_for_cov));

  void'($value$plusargs("STIM_COV=%b", m_stim_cov_enabled));
  void'($value$plusargs("STIM_COV_LOOPS=%d", m_stim_cov_loops));
  void'($value$plusargs("MAX_RUNTIME_AFTER_ERROR=%f", m_max_runtime_after_error));
endfunction // parse_cmd_line
function void demo_config::get_sva_control_plusargs();
  void'($value$plusargs("SVA_ENABLE_MSGS=%b", m_sva_enable_msgs));
  void'($value$plusargs("SVA_ENABLE_LOG=%b", m_sva_enable_log));
  void'($value$plusargs("SVA_NO_OUTSTANDING_DISABLE=%b", m_sva_no_outstanding_disable));
  void'($value$plusargs("SVA_ENABLE_OBJECTIONS=%b", m_sva_enable_objections));
  void'($value$plusargs("SVA_MAX_REPORT_COUNT=%b", m_sva_max_report_count));
  void'($value$plusargs("SVA_FORBID_DISABLE=%b", m_sva_forbid_disable));
  void'($value$plusargs("SVA_ENABLE_HARD_KILL=%b", m_sva_enable_permanent_kill));
endfunction
function void demo_config::setup_sva_control();
`ifdef CRUS_ASSERTION_CONTROL_DPI
  crus_assertion_control sva_control=crus_assertion_control::get();
`endif

  get_sva_control_plusargs();

`ifdef CRUS_ASSERTION_CONTROL_DPI
  crus_assertion_control::set_forbid_disable(m_sva_forbid_disable);
  crus_assertion_control::set_no_outstanding_disable(m_sva_no_outstanding_disable); // 2021_09_04, -cdemarco (see NOTE_on_outstanding_disable)
  crus_assertion_control::set_enable_permanent_kill(m_sva_enable_permanent_kill);
  crus_assertion_control::set_enable_objection_count(m_sva_enable_objections);
  crus_assertion_control::set_max_report_count(m_sva_max_report_count);

  // 2021_09_04, -cdemarco (see NOTE_or_error_severity_settings)
  crus_assertion_control::set_actbdn_bad_ref_severity(.severity(m_sva_actbdn_bad_ref_severity), .fname(`__FILE__), .lineno(`__LINE__));
  crus_assertion_control::set_regex_no_match_severity(.severity(m_sva_regex_no_match_severity), .fname(`__FILE__), .lineno(`__LINE__));

  crus_assertion_control::set_default_report_id_verbosity(.id("SVA_CONTROL"), .verbosity(m_sva_enable_msgs ? UVM_HIGH : UVM_NONE));
  crus_assertion_control::set_default_report_id_verbosity(.id("SVA_CTRL_DEBUG"), .verbosity(UVM_NONE));

  crus_assertion_control::set_shorten_filename(.remove_workdir(1), .remove_path(0));
  if (m_sva_enable_log) begin
    crus_assertion_control::set_output_log_filename(.filename("sva_control.log"),    .id("SVA_CONTROL"),    .action(UVM_LOG));
    crus_assertion_control::set_output_log_filename(.filename("sva_ctrl_debug.log"), .id("SVA_CTRL_DEBUG"), .action(UVM_LOG));
  end

  // 2021_09_04, -cdemarco (see NOTE_on_allowed_control_file)
  crus_assertion_control::add_allowed_control_file(.filename("demo_assertion_control.sv"));
  crus_assertion_control::add_allowed_control_file(.filename("demo_temp_disable_failing_assertions.sv"));
  crus_assertion_control::add_allowed_control_file(.filename("demo_disable_assertions_with_waivers.sv"));

`endif
endfunction

// 2022_07_02, -cdemarco
// For config variables of type uvm_severity_type (eg- UVM_ERROR), we cannot print them directly from the dump() function
// below. Jobman will see the UVM_ERROR and fail the test. So, we have a helper function here to translate it to a form
// that won't trigger jobman failure binning when printed (UVM_WARNING -> warning, UVM_ERROR -> error, UVM_FATAL -> fatal).
function string demo_config::dump_severity(uvm_severity_type sev);
  string text=sev.name();
  return ((text.substr(0,3)=="UVM_")? text.substr(4, text.len()-1).tolower(): text);
endfunction

// Dump all options to stdout
function void demo_config::dump(uvm_verbosity verbosity=UVM_MEDIUM);
  `uvm_info(get_name(), "*** demo_config options ***" , verbosity)
  `uvm_info(get_name(), $sformatf("m_timeout_us                    = %0s"                                    , m_timeout_us)                                 , verbosity)
  `uvm_info(get_name(), $sformatf("m_default_map                   = %0s (+MAP=%%s)"                         , m_default_map)                                , verbosity)
  `uvm_info(get_name(), $sformatf("m_bindir                        = %0s"                                    , m_bindir)                                     , verbosity)
  `uvm_info(get_name(), $sformatf("m_debug_dump                    = %0b"                                    , m_debug_dump)                                 , verbosity)
  `uvm_info(get_name(), $sformatf("m_max_id_count                  = %0d"                                    , m_max_id_count)                               , verbosity)
  `uvm_info(get_name(), $sformatf("m_sva_enable_msgs               = %0b (+SVA_ENABLE_MSGS=%%b)"             , m_sva_enable_msgs)                            , verbosity)
  `uvm_info(get_name(), $sformatf("m_sva_enable_log                = %0b (+SVA_ENABLE_LOG=%%b)"              , m_sva_enable_log)                             , verbosity)
  `uvm_info(get_name(), $sformatf("m_sva_enable_objections         = %0b (+SVA_ENABLE_OBJECTIONS=%%b)"       , m_sva_enable_objections)                      , verbosity)
  `uvm_info(get_name(), $sformatf("m_sva_forbid_disable            = %0b (+SVA_FORBID_DISABLE=%%b)"          , m_sva_forbid_disable)                         , verbosity)
  `uvm_info(get_name(), $sformatf("m_sva_max_report_count          = %0b (+SVA_MAX_REPORT_COUNT=%%b)"        , m_sva_max_report_count)                       , verbosity)
  `uvm_info(get_name(), $sformatf("m_sva_no_outstanding_disable    = %0b (+SVA_NO_OUTSTANDING_DISABLE=%%b)"  , m_sva_no_outstanding_disable)                 , verbosity)
  `uvm_info(get_name(), $sformatf("m_sva_enable_permanent_kill     = %0b (+SVA_ENABLE_HARD_KILL=%%b)"        , m_sva_enable_permanent_kill)                  , verbosity)
  `uvm_info(get_name(), $sformatf("m_sva_actbdn_bad_ref_severity   = %0s"                                    , dump_severity(m_sva_actbdn_bad_ref_severity)) , verbosity)
  `uvm_info(get_name(), $sformatf("m_sva_regex_no_match_severity   = %0s"                                    , dump_severity(m_sva_regex_no_match_severity)) , verbosity)
  `uvm_info(get_name(), $sformatf("m_reg_access_timeout_duration   = %0d"                                    , m_reg_access_timeout_duration)                , verbosity)
  `uvm_info(get_name(), $sformatf("m_timeout_wheel_verbosity       = %0s"                                    , m_timeout_wheel_verbosity.name())             , verbosity)
  `uvm_info(get_name(), $sformatf("m_enable_isr_handling           = %0b"                                    , m_enable_isr_handling)                        , verbosity)
  `uvm_info(get_name(), $sformatf("m_startup_reset                 = %0d (+STARTUP_RESET=%%d)"               , m_startup_reset)                              , verbosity)
  `uvm_info(get_name(), $sformatf("m_shutdown_reset                = %0d (+SHUTDOWN_RESET=%%d)"              , m_shutdown_reset)                             , verbosity)
  `uvm_info(get_name(), $sformatf("m_test_iterations               = %0d (+ITERATIONS=%%d)"                  , m_test_iterations)                            , verbosity)
  `uvm_info(get_name(), $sformatf("m_enable_default_vseq_timeouts  = %0b (+ENABLE_DEFAULT_VSEQ_TIMEOUTS=%%b)", m_enable_default_vseq_timeouts)               , verbosity)
  `uvm_info(get_name(), $sformatf("m_enable_watchdog_timer         = %0b (+ENABLE_WATCHDOG_TIMER=%%b)"       , m_enable_watchdog_timer)                      , verbosity)
  `uvm_info(get_name(), $sformatf("m_use_stim_for_cov              = %0b (+USE_STIM_FOR_COV=%%b)"            , m_use_stim_for_cov)                           , verbosity)
  `uvm_info(get_name(), $sformatf("m_dumping_waves                 = %0b"                                    , m_dumping_waves)                              , verbosity)
  `uvm_info(get_name(), $sformatf("m_stim_cov_enabled = %b (+STIM_COV=%%b)", m_stim_cov_enabled), verbosity)
  `uvm_info(get_name(), $sformatf("m_stim_cov_loops = %d (+STIM_COV_LOOPS=%%d)", m_stim_cov_loops), verbosity)
  `uvm_info(get_name(), $sformatf("m_max_runtime_after_error = %d (+MAX_RUNTIME_AFTER_ERROR=%%d)", m_max_runtime_after_error), verbosity)
endfunction

`endif // __DEMO_CONFIG_SV__

// ----------------------------------------
// 2021_09_04, -cdemarco (NOTE_on_outstanding_disable)
// ----------------------------------------
// Set m_sva_no_outstanding_disable to enable a check that requires that all assertions disabled with
// $assertoff or $assertkill be eventually re-enabled (ie- not left in a purpetually disabled state),
// unless those asserted were disabled permanently.
// eg:
//   $assertoff(0, tb_top.top_testbench.top_gasket.some_check, "permanently");
//   $assertkill(0, tb_top.top_testbench.top_gasket.some_check, "permanently");

// ----------------------------------------
// 2021_09_04, -cdemarco (NOTE_on_allowed_control_file)
// ----------------------------------------
// Uncomment add_allowed_control_file to enforce that $assertoff/$assertkill can only be called from
// ${PROJ}_assertion_control.sv (and whatever additional files are specified here) Multiple calls can
// be made each specifying an additional file (relative to $WORK).

// ----------------------------------------
// 2021_09_04, -cdemarco (NOTE_or_error_severity_settings)
// ----------------------------------------
// set_actbdn_bad_ref_severity to manually assign error severity when assertion references are not valid
// scopes. This is automatically determined by the ACTBDN tool code severity (xmwarning, xmerror, etc.)
// if this function is not called to explicitly configure it.
//
// set_regex_no_match_severity determines error severity when a regular expressions specified to
// identify an assertion(s) fails to match any.

// ----------------------------------------
// 2022_07_21, -cdemarco (NOTE_on_allowed_control_files_for_devtb)
// ----------------------------------------
// The additional paths added to the allowed_control_files list are added to accommodate DevTB smoke only.
// This is for in-situ use, prior to TB-deployment, where tbname would not match to dv_dev_tb prior to TB deployment.
// The stitchers would otherwise substitute tbname in rename-project via deploy-tb.
// These can be deleted after TB deployment to a chip-TB/sys-TB, where ${PROJ} will not be "dv_dev_tb".

