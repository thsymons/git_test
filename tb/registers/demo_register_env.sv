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
 * @file   demo_register_env.sv
 * Replace this line with a description for file demo_register_env.sv
 *
 * Initial submission (creation) of this file
 * @author bhaduri
 * @date   Dec 8, 2017
 *
 * Latest submission of this file
 * $Revision: $
 * $DateTime: $
 * $Author:   $
 *
 */

`ifndef __DEMO_REGISTER_ENV_SV__
`define __DEMO_REGISTER_ENV_SV__

typedef class demo_env;

/**
 * Manages all UVM RAL related components in this wrapper.
 *
 * All register blocks agents and adapters are instantiated and managed here.
 * Connections from ENV level translators and predictors may be done here or in the ENV that
 * instantiates this component. All *_to_cri_translators are instantiated at the ENV level
 * and not here. reason for that is translators generate CRI instances that are useful beyond
 * just register RAL purposes. Scoreboards, coverage models and other components may use the
 * CRI instances to implement a code that reuses a single type across the ecosystem.
 *
 * ### Pre-requisites
 * - This class is instantiated in a demo_env
 * - Parameterized type REG_BLOCK_TYPE is a subclass of demo_base_reg_block
 * - Have the demo_env class invoke these steps -
 *   - In build_phase(), create instance of this class
 *   - In connect_phase(), invoke add_protocol_sequencer() method for each map defined in the string enum.
 *   .
 * - In this class -
 *   - Make sure the typical use case delivered off-the-shelf is suitable for DEMO verif
 *     environment. If not, modifications will be required
 *   .
 * .
 *
 */
class demo_register_env extends uvm_component;

  `uvm_component_utils(demo_register_env)

  /**Handle for top environment*/
  demo_env                          m_chip_env;
  /** Top level register block for the chip (this is the one that gets instantiated in the TB).
   *  Depending on the chip there could be more register block types that need
   *  instantiation in the TB or there could be more than one instance of the same
   *  register block. There is no one size fits all approach to this. Follow the hardware
   *  structure as much as possible but typically you can match the hardware structure 100%.*/
  demo_reg_model                m_reg_model;
  /** Top level PASSIVE register block for the chip (this is the one used for sensing on-chip activity).*/
  demo_reg_model                m_passive_reg_model;

  /**UVM REG Adapter collection (one adapter for each map).*/
  protected uvm_reg_adapter           m_reg_adapter_lut[string];
  /**UVM sequencer collection (one protocol sequencer for each map).*/
  protected uvm_sequencer_base        m_protocol_sequencer_lut[string];
  /** Most frequently used reg map in the chip/system*/
  protected string          m_preferred_reg_map;

  uvm_component             m_txn_logger;// for txn recording

  /***/

  extern         function      new(string name="demo_register_env", uvm_component parent);
  extern virtual function void set_env();
  extern virtual function void                    build_phase(uvm_phase phase);
  extern virtual function void connect_phase(uvm_phase phase);
  extern virtual function void build_reg_blocks();
  extern virtual function void build_adapters();
  extern virtual function void connect_sequencers();
  extern virtual function void connect_predictors();
  extern virtual function uvm_reg_map get_reg_map(string map_type);
  extern virtual function void set_default_map(string map_type);
  extern virtual function void                    add_reg_adapter(string map_label, uvm_reg_adapter adapter);
  extern virtual function uvm_reg_adapter         get_reg_adapter(string map_label);
  extern virtual function void                    add_protocol_sequencer(string map_label, uvm_sequencer_base sqr, uvm_reg_adapter adapter=null);
  extern virtual function uvm_sequencer_base      get_protocol_sequencer(string map_label);
  extern virtual function void build_frontdoor_sequences();
  extern virtual function void reset_reg_mirrors(string kind="HARD");
  extern virtual function void end_of_elaboration_phase(uvm_phase phase);
  extern virtual function void build_maps(demo_reg_model reg_model);
  extern virtual task          run_phase(uvm_phase phase);
endclass    // demo_register_env

function demo_register_env::new(string name="demo_register_env", uvm_component parent);
  super.new(name, parent);
  set_env();
endfunction // new()

/**The ENV must the uvm_env sub-class creating  this component
 * instance. Therefore, in most cases this method must be called
 * without any argument.*/
function void demo_register_env::set_env();
  demo_env chip_env;
  if (! $cast(m_chip_env, get_parent())) begin
    `uvm_fatal("DEMO_REGISTER_ENV", $sformatf("This register manager instance must be instantiated in demo_env (or a sub-class of demo_env) instance."))
  end
endfunction // set_env

/** Returns UVM reg map object for given reg map enum */
function uvm_reg_map demo_register_env::get_reg_map(string map_type);
  return m_reg_model.get_map_by_name(map_type);
endfunction

/** Set default reg map in active reg model for all blocks */
function void demo_register_env::set_default_map(string map_type);
  uvm_reg_block blocks[$];
  uvm_reg_map map;
  bit skip_check = (map_type=="NONE");
  // skipping this check allows for testing insert-ral-setup before a bus VIP is installed (I2C, SPI, etc)
  // by a subsequent stitcher call, without failing the test as we would otherwise as a safety precaution

  `uvm_info(get_full_name(), $sformatf("map_type=%0s", map_type), UVM_HIGH)
  if (skip_check)
    `uvm_warning("DVTEST_REGISTER_ENV", "skipping default_map check and setup")
  else if (map_type=="") // sanity check that we're not trying to run without a bus integrated
    `uvm_error("DEMO_REGISTER_ENV", "No map_type specified. Check that m_chip_config.m_default_map is not an empty string due to no active-VIP installed with RAL support")
  else begin
    map = get_reg_map(map_type);

    `uvm_info(get_name(), $sformatf("Setting default register map to: %s", map_type), UVM_LOW)
    m_reg_model.set_default_map(map);
    m_reg_model.get_blocks(blocks);
    foreach (blocks[i])
      blocks[i].set_default_map(map);
  end
endfunction

function void demo_register_env::add_reg_adapter(string map_label, uvm_reg_adapter adapter);
  m_reg_adapter_lut[map_label]=adapter;
endfunction // add_reg_adapter

function uvm_reg_adapter demo_register_env::get_reg_adapter(string map_label);
  uvm_reg_adapter adapter=null;

  if (m_reg_adapter_lut.exists(map_label))
    adapter = m_reg_adapter_lut[map_label];
  return adapter;
endfunction // get_reg_adapter

function uvm_sequencer_base demo_register_env::get_protocol_sequencer(string map_label);
  return m_protocol_sequencer_lut[map_label];
endfunction // get_protocol_sequencer

function void demo_register_env::add_protocol_sequencer(string map_label, uvm_sequencer_base sqr, uvm_reg_adapter adapter=null);
  uvm_reg_map map;

  if (m_current_phase.is(uvm_build_phase::get()))
    `uvm_error("REG-ENV-WRONG-PHASE", "add_protocol_sequencer must not be called in build phase")
  m_protocol_sequencer_lut[map_label]=sqr;
  map = m_reg_model.get_map_by_name(map_label);
  if (adapter == null)
    map.set_sequencer(sqr, get_reg_adapter(map_label));
  else
    map.set_sequencer(sqr, adapter);
endfunction

function void demo_register_env::build_phase(uvm_phase phase);
  super.build_phase(phase);
  build_reg_blocks();
  build_adapters();
  build_frontdoor_sequences();
endfunction

function void demo_register_env::connect_phase(uvm_phase phase);
  super.connect_phase(phase);
  connect_sequencers();
  connect_predictors();
endfunction

function void demo_register_env::build_reg_blocks();

  m_reg_model  = demo_reg_model::type_id::create($sformatf("%0s.m_reg_model", get_full_name()));
  if (m_reg_model.has_hdl_path() == 0)
    m_reg_model.set_hdl_path_root(.path("tb_top.top_testbench"));
  m_reg_model.build();
  build_maps(m_reg_model);
  m_reg_model.lock_model();
  m_reg_model.reset();
  set_default_map(m_chip_env.m_chip_cfg.m_default_map);

  m_passive_reg_model  = demo_reg_model::type_id::create($sformatf("%0s.m_passive_reg_model", get_full_name()));
  m_passive_reg_model.build();
  build_maps(m_passive_reg_model);
  m_passive_reg_model.lock_model();
  m_passive_reg_model.reset();
endfunction

function void demo_register_env::build_adapters();

 // no adapter for passive maps/agents
endfunction

function void demo_register_env::connect_sequencers();

  // Using protocol sqr LUT makes us iterate over maps that are ACTIVE.
  // Assumption is, for PASSIVE maps there is no protocol sequencer
  // associated with it because we will not drive anything to the passive map.
  // Passive maps will only be used, with and for, prediction.
  // This ALSO means, the chip ENV shall initialize the protocol LUT during
  // build_phase() or earlier so this LUT is available to be used in connect phase.
  // The chip ENV shall use define_active_maps() method to do so.
  // Extract reg SQR's for ACTIVE maps

endfunction

function void demo_register_env::connect_predictors();

  // Predictors will be used for ACTIVE and PASSIVE agents/blocks/maps.
  // Set map for the predictor in the corresponding agent.
  // If and when needed, this loop may be replaced by custom code for each reg agent and map.
  // In its current form, this implementation is for a typical case where there is one top level active model
  // and one top level passive model
  //
  // Hooking up the CRUS REG AGENT
  //
  // - For each physical interface, able to drive reg transaction, instantitate one reg agent.
  //   Even in cases, when only one of the many available physical interfaces will be active
  //   at any point in time, make sure there is one agent instance per interface. regardless
  //   of howmany interfaces can be actie at any point in time, the TB shall allow for
  //   stressing the DUT to the full extent. For exampl, one would want to verify that
  //   interfaces that should not be active, are in fact not active and ignoring the
  //   transcations issued via the corresponding agent.
  // - Each interface shall have its own dedicated VIP_MONITOR, UVM_REG_MAP, REG_AGENT and
  //   VIP_TO_CRI_TRANSLATOR instances. Each reg agent has a dedicated PREDICTOR instance.
  //   The hookups should route each interface's transaction through the VIP_MONITOR -> TRANSLATOR -> PREDICTOR.
  //   In addition,the PREDICTOR map shall be set to, via set_map(), to the correct interface's
  //   UVM_REG_MAP instance.
  //
endfunction

function void demo_register_env::build_frontdoor_sequences();
  cuvm_frontdoor_mapper mapper = cuvm_frontdoor_mapper::type_id::create("fd_mapper");

endfunction

function void demo_register_env::end_of_elaboration_phase(uvm_phase phase);
  super.end_of_elaboration_phase(phase);

endfunction

// Reset register mirror values to defined reset values
function void demo_register_env::reset_reg_mirrors(string kind="HARD");
  `uvm_info(get_name(), "Resetting UVM Register Mirrored Values in Register Models", UVM_MEDIUM);
  m_reg_model.reset(kind);
  m_passive_reg_model.reset(kind);
endfunction

function void demo_register_env::build_maps(demo_reg_model reg_model);
  uvm_reg_map map;

endfunction

task demo_register_env::run_phase(uvm_phase phase);
  fork
    begin
      @(negedge m_chip_env.m_chip_vif.reset_n);
      forever begin
        @(negedge m_chip_env.m_chip_vif.reset_n);
        reset_reg_mirrors();
      end
    end
  join_none
endtask: run_phase

// DEV-TB-INSERT-FILE

`endif      // __DEMO_REGISTER_ENV_SV__
