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
 * @file   demo_seq_lib.sv
 * Replace this line with a description for file demo_seq_lib.sv
 *
 * Initial submission (creation) of this file
 * @author bhaduri
 * @date   2017/09/12
 *
 * Latest submission of this file
 * $Revision: #1 $
 * $DateTime: 2017/09/12 13:32:02 $
 * $Author: bhaduri $
 *
 */

`ifndef __DEMO_SEQ_LIB_SV__
`define __DEMO_SEQ_LIB_SV__

/**
 * Collection of sequences used in this environment.
 *
 * This class contains references to all virtual
 * sequences provided in this package that are intended to be used by
 * users.
 *
 * ### Pre-requisites
 *   -# must have a handle to the demo_virtual_sequencer before
 *      creating and instance of this class
 *   .
 *
 * ### Operation
 * This class creates all the sequences managed by this sequence library and then
 * uses the reference to the demo_virtual_sequencer to bind the sequences to the
 * appropriate sequencers and register blocks.
 *
 * The collection of sequences in this library is documented by the user member
 * variable documentation provided later in this class.
 *
 * It is required that the build_sequences() method be called after the connect_phase().
 * An example code snippet creating the sequence library instance will look like this -
 * ~~~~~(.cpp)
 *   // Member vars declare din the class
 *   demo_seq_lib           m_seq_lib;
 *   demo_virtual_sequencer m_vsqr;
 *   .
 *   .
 *   .
 *   // Following code appears in the start-of-simulation phase.
 *   // Instance creation for sequence lib (assumes virtual sequencer
 *   // is already assigned by user code)
 *   m_seq_lib=demo_seq_lib::type_id::create("m_seq_lib");
 *   m_seq_lib.set_virtual_sequencer(m_vsqr);
 *   m_seq_lib.build_sequences();
 *   .
 *   .
 * ~~~~~
 *
 * When using the sequence library, the code may look like this -
 * ~~~~~(.cpp)
 *   m_seq_lib.m_example_a_vseq.start(m_seq_lib.m_vsqr);
 * ~~~~~
 *
 */
class demo_seq_lib extends uvm_object;

  `uvm_object_utils(demo_seq_lib)

/**
   * @name User Tunable Parameters
   * Users can access these member variables to affect the behavior
   * of the sequence.
   */
  ///@{
  demo_virtual_sequencer              m_vsqr;
  ///@}

  /** */
  /** */
  demo_reset_vseq                     m_reset_vseq;
  /** */
  demo_shutdown_vseq                  m_shutdown_vseq;
  /** */
  demo_startup_vseq                   m_startup_vseq;

  /** */
  // TEMPLATE-INSERT DECLARE-SEQ
  ///@}

  /**
   * @name Developer Tunable Parameters
   * Following parameters can be modified as part of developing
   * and implementing this process.
   */
  ///@{

  ///@}

  demo_register_env m_register_env;

  demo_reg_model m_reg_model;
  extern         function                           new(string name="demo_seq_lib");
  extern virtual function void                      initialize();
  extern virtual function void                      set_virtual_sequencer(demo_virtual_sequencer vsqr);
  extern virtual function demo_virtual_sequencer  get_virtual_sequecner();
  extern virtual function void                      build_sequences(demo_virtual_sequencer vsqr=null);
  extern virtual function void                      create_seqs();
  extern virtual function string                    get_default_map();
  extern virtual function void                      bind_seq(demo_base_vseq vseq,
                                                             uvm_reg_block reg_block=null,
                                                             string reg_map="",
                                                             longint timeout_duration=-99);
  extern virtual function void bind_block_vseq(demo_block_base_vseq vseq, uvm_reg_block reg_block);
  extern virtual function void                      bind_seqs();

  extern virtual task launch_seq_by_name(string seq_type, uvm_object ref_obj=null, bit do_randomize=0, bit reapply_plusargs=1);
  extern virtual task set_ckpoint_and_launch_seq(uvm_object ref_obj=null, string checkpoint="debug", string seq_type="demo_dtl_debug_vseq", bit do_randomize=0);
    extern virtual function void set_reg_env(demo_register_env reg_env);
    extern virtual function demo_register_env get_reg_env();
endclass // demo_seq_lib

//////////////////////////////////////////////
// BEGIN EXTERN METHOD IMPLEMENTATION HERE. //
//////////////////////////////////////////////

function demo_seq_lib::new(string name="demo_seq_lib");
  super.new(name);
  initialize();
endfunction // new()

function void demo_seq_lib::initialize();
endfunction // initialize

/**
 * Setter for virtual sequencer reference.
 */
function void demo_seq_lib::set_virtual_sequencer(demo_virtual_sequencer vsqr);
  m_vsqr=vsqr;
endfunction // set_virtual_sequencer

/**
 * Getter for virtual sequencer reference.
 */
function demo_virtual_sequencer demo_seq_lib::get_virtual_sequecner();
  return m_vsqr;
endfunction // get_virtual_sequecner

/**
 * Create all sequences in this library and bind them to register sequencers and register blocks.
 *
 * As a convenience a virtual sequencer handle may be provided in case the virtual sequencer is
 * not already set by calling its setter.
 *
 * The virtual sequencer must be set prior to or with this method call.
 */
function void demo_seq_lib::build_sequences(demo_virtual_sequencer vsqr=null);
  string map = get_default_map();

  if (vsqr!=null) set_virtual_sequencer(vsqr);
  if (m_vsqr==null) begin
    `uvm_fatal(get_name(),$sformatf("The virtual sequencer is not set for this instance. Please use the setter or pass it as an argument to the build_sequences() method call."))
  end
  create_seqs();
  bind_seqs();
endfunction // build_sequences

/**
* bind sequence to register env, seq_lib and dedicated reg seq.
* Convenience function to setup new sequence.
* Given sequence must be already constructed, and must be extended from demo_base_vseq.
*/
function void demo_seq_lib::bind_seq(demo_base_vseq vseq,
                                       uvm_reg_block reg_block=null,
                                       string reg_map="",
                                       longint timeout_duration=-99);
  if (reg_block == null) reg_block = m_register_env.m_reg_model;

  if (reg_map == "")
    reg_map = get_default_map();
  vseq.set_seq_lib(this);
  vseq.set_sequencer(m_vsqr);
  vseq.set_if_handler(m_vsqr.m_chip_if_handler);
  vseq.set_reg_env(m_register_env);
  vseq.set_reg_block(reg_block);
  vseq.set_reg_map(m_register_env.get_reg_map(reg_map));
endfunction

function void demo_seq_lib::bind_block_vseq(demo_block_base_vseq vseq, uvm_reg_block reg_block);
  bind_seq(vseq, reg_block);
endfunction

function void demo_seq_lib::create_seqs();
  // Done at TB development time
  m_startup_vseq      = demo_startup_vseq::type_id::create("m_startup_vseq");
  m_shutdown_vseq     = demo_shutdown_vseq::type_id::create("m_shutdown_vseq");
  m_reset_vseq        = demo_reset_vseq::type_id::create("m_reset_vseq");
  // TEMPLATE-INSERT CREATE-SEQ ALIGN==
endfunction // create_seqs

function string demo_seq_lib::get_default_map();
  string map;

  map = m_vsqr.m_chip_cfg.m_default_map;
  return map;
endfunction

function void demo_seq_lib::bind_seqs();
  string map = get_default_map();

  // Replace member names and labels with the correct label
  bind_seq(m_startup_vseq         , m_reg_model, map);
  bind_seq(m_shutdown_vseq        , m_reg_model, map);
  bind_seq(m_reset_vseq           , m_reg_model, map);
  // TEMPLATE-INSERT BIND-SEQ APPEND=(", m_reg_model%s, map);") ALIGN=,

  // TEMPLATE-INSERT BIND-BLOCK-VSEQ APPEND=(", m_reg_model.%s);") ALIGN=,

endfunction // create_seqs

/**
* Launch sequence by name.  Constructing seq from factory.
* Useful when using Dynamic test loading
*
* if reapply_plusargs == 1:
*   Will reapply plusargs in m_chip_cfg. So new plusarg values will be reflected in m_chip_cfg.
*   Will also reapply verbosity setting an verbosity control settings and max_quit count.
* reapply_plusargs should be set to 1 just for first dynamic sequence launched.
*/
task demo_seq_lib::launch_seq_by_name(string seq_type, uvm_object ref_obj=null, bit do_randomize=0, bit reapply_plusargs=1);
  uvm_factory      factory = uvm_factory::get();
  uvm_reg_block    reg_block=null;
  string           reg_blockname;
  demo_base_vseq seq;
  uvm_object       obj;
  string           edl, verbo="None";
  int              max_quit_count;

  if (reapply_plusargs && $value$plusargs("ENABLE_DYNAMIC_LOADING=%s", edl) && edl == "Y") begin
    uvm_root root = uvm_root::get();

    void'($value$plusargs("UVM_VERBOSITY=%s", verbo));
    `uvm_info(get_name(), $sformatf("Launch sequence=%s for dynamic loading with UVM_VERBOSITY=%s", seq_type, verbo), UVM_NONE)
    m_vsqr.m_chip_cfg.parse_cmd_line();
    m_vsqr.m_chip_cfg.dump();
    if (verbo != "None") begin
      uvm_verbosity verbosity;
      case (verbo.tolower())
        "uvm_none", "none", "no": verbosity = UVM_NONE;
        "uvm_low", "low", "lo": verbosity = UVM_LOW;
        "uvm_medium", "medium", "med": verbosity = UVM_MEDIUM;
        "uvm_high", "high", "hi": verbosity = UVM_HIGH;
        "uvm_debug", "debug", "dbg": verbosity = UVM_DEBUG;
        "uvm_full", "full": verbosity = UVM_FULL;
      endcase
      root.set_report_verbosity_level_hier(verbosity);
    end
    m_vsqr.m_chip_env.m_verbo_control.apply();
    if ($value$plusargs("UVM_MAX_QUIT_COUNT=%d", max_quit_count)) begin
      // demo_report_server server = demo_report_server::get();
      // `uvm_info(get_name(), $sformatf("Set UVM_MAX_QUIT_COUNT=%0d", max_quit_count), UVM_LOW)
      // server.set_max_quit_count(max_quit_count);
    end
  end

  obj = factory.create_object_by_name(seq_type, .name(seq_type));
  $cast(seq, obj);
  if (seq == null)
    `uvm_fatal("NO-LAUNCH-SEQ", $sformatf("Cannot launch requested sequence=%s", seq_type))
  `uvm_info("Bind Seq",$sformatf("Binding sequence: %s reg_block=%s",seq_type, reg_block==null?"NULL":reg_block.get_full_name()), UVM_LOW)
  bind_seq(seq, reg_block);
  seq.m_dtl_object = ref_obj;
  if (do_randomize==1)
    if (!seq.randomize())
      `uvm_error("NO-RAND", $sformatf("Randomization failed for sequence: %s", seq_type))
  seq.start(m_vsqr);

    if ($value$plusargs("reg_block=%s", reg_blockname)) begin
    reg_block = m_reg_model.find_block(reg_blockname, m_reg_model);
    if (reg_block == null)
      `uvm_error("INVALID-REG-BLOCK-NAME", $sformatf("Could not find reg_block=%s in reg_model=%s", reg_blockname, m_reg_model.get_full_name()))
    `uvm_info(get_name(), $sformatf("Connecting reg_block=%s", reg_blockname), UVM_MEDIUM)
  end
endtask

/**
* Convenience function to set checkpoint and launch sequence
*/
task demo_seq_lib::set_ckpoint_and_launch_seq(uvm_object ref_obj=null, string checkpoint="debug", string seq_type="demo_dtl_debug_vseq", bit do_randomize=0);
  `ifdef ENABLE_SAVE_AND_RESTORE
    $save(checkpoint);
    #0 launch_seq_by_name(seq_type, ref_obj, do_randomize);
  `endif
endtask

  /** set register env instance */
function void demo_seq_lib::set_reg_env(demo_register_env reg_env);

      m_register_env = reg_env;
      m_reg_model = reg_env.m_reg_model;

endfunction
  /** get register env instance */
function demo_register_env demo_seq_lib::get_reg_env();
  return m_register_env;
endfunction
`endif // __DEMO_SEQ_LIB_SV__
