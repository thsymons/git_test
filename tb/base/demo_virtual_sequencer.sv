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
 * @file   demo_virtual_sequencer.sv
 * Top-level Virtual Sequencer for the TB
 *
 * Initial submission (creation) of this file
 * @author bhaduri
 * @date   2016-05-10
 *
 * Latest submission of this file
 * $Revision: #36 $
 * $DateTime: 2024/09/05 10:45:14 $
 * $Author: tsymons $
 *
 */

`ifndef __DEMO_VIRTUAL_SEQUENCER__
`define __DEMO_VIRTUAL_SEQUENCER__

typedef class demo_env;

/**
 * Chip level virtual sequencer.
 *
 * This is a collection of all non-virtual sequencers provided by the UVC
 * instances used in the UVM env for this chip. This class also provides these features -
 *   - switching register access sequencers
 *   - switching register blocks
 *   - access to the interface handler demo_if_handler
  *   .
 * More information is provided by the API documentation in this class.
 *
 * ### Pre-requisites
 * This virtual sequencer must be instantiated only by the demo_env class.
 *
 * ### Operation
 * All chip level virtual sequences are expected to run on this virtual
 * sequencer. This allows sequences to share a common root via the p_sequencer
 * reference.
 *
 *
 */
class demo_virtual_sequencer extends crus_base_virtual_sequencer #(uvm_sequence_item);

  //-------------------------------------------------------------------------------------
  // Factory Registration
  //-------------------------------------------------------------------------------------
  `uvm_component_utils(demo_virtual_sequencer)

  //-------------------------------------------------------------------------------------
  // Declare members
  //-------------------------------------------------------------------------------------
  /**Top level virtual interface.*/
  virtual demo_if                   m_chip_vif;

  /**Handle for top environment*/
  demo_env                          m_chip_env;

  demo_config                       m_chip_cfg;

  /**Top level interface handler.*/
  demo_if_handler                   m_chip_if_handler;

  int m_chip_num=0;

  /** Tbname register env*/

  /** Tracks the test sequence iteration, set by demo_base_test */
  int m_iteration;

  demo_register_env m_register_env;
  //-------------------------------------------------------------------------------------
  // Declare methods
  //-------------------------------------------------------------------------------------
  extern function                                 new(string name, uvm_component parent);
  extern virtual function void                    initialize();
  extern virtual function void                    set_env(demo_env env=null);
  extern virtual function demo_env              get_env();

endclass : demo_virtual_sequencer

//-------------------------------------------------------------------------------------
// Constructor
//-------------------------------------------------------------------------------------
function demo_virtual_sequencer::new(string name, uvm_component parent);
  super.new(name, parent);
  initialize();
endfunction : new

function void demo_virtual_sequencer::initialize();
  if(!uvm_config_db#(demo_if_handler)::get(this, "", "if_handler", m_chip_if_handler))
    `uvm_error(get_name(),"Failed to get demo_if_handler")

  if(!uvm_config_db#(virtual demo_if)::get(this, "", "demo_if", m_chip_vif))
    `uvm_error(get_name(),"Failed to get demo_vif")

  set_env();
endfunction // initialize

/**The ENV must the uvm_env sub-class creating  this virtual sequencer
 * instance. Therefore, in most cases this method must be called
 * without any argument.*/
function void demo_virtual_sequencer::set_env(demo_env env=null);
  demo_env chip_env;
  $cast(chip_env, get_parent());
  m_chip_env = env==null?chip_env:env;
endfunction // set_env

function demo_env demo_virtual_sequencer::get_env();
  return m_chip_env;
endfunction // get_env

`endif //  `ifndef __DEMO_VIRTUAL_SEQUENCER__

