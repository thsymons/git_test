/** @file demo_tb_cfg.sv */

//------------------------------------------------------------------------------ {{{
//
// The following is Cirrus Logic Confidential Information. Copyright (c) 2009
// Cirrus Logic, Inc., all rights reserved.  This program is protected as an
// unpublished work under the Copyright Act of 1976 and the Computer Software
// Act of 1980.  This program is also considered a trade secret.  It is not to
// be disclosed or used by parties who have not received written authorization
// from Cirrus Logic, Inc.
//------------------------------------------------------------------------------
//
/** Configuration Class that holds all VIP configurations and any configurations
    needed for TB */
//
//------------------------------------------------------------------------------ }}}

`ifndef __DEMO_TB_CFG
`define __DEMO_TB_CFG

/**
 * Collection of all VIP/UVC configs.
 *
 * All VIP/UVC level settings and connections are initiated from this class.
 *
 */
  class demo_tb_cfg extends uvm_object;

  //-------------------------------------------------------------------------------------
  // Factory Registration
  //-------------------------------------------------------------------------------------
  `uvm_object_utils(demo_tb_cfg)

  //-------------------------------------------------------------------------------------
  // Declare members
  //-------------------------------------------------------------------------------------
  /**Configuration object for VIP*/

  demo_env                  m_chip_env;
  demo_config               m_chip_cfg;
  bit                         m_vip_disable[demo_vip_instance_keys_e];

  //-------------------------------------------------------------------------------------
  // Declare methods
  //-------------------------------------------------------------------------------------
  /**Constructor and creation of all configuration objects that user may want to modify
     from test*/

  extern function new(string name="demo_tb_cfg");

  /**Creates all objects that user may want to modify. The name of each object should be
     unique because this name will be used to create the targeted component.  The user
     will hierarchically reference the configuration object created by this method.*/
  extern virtual function void create_cfg();

  /**SHALL NOT EDIT THIS CODE.
     Commits all configurations that were created in create_cfg to configDB. This should
     be called after all modifications to the configuration objects are complete. This
     method shall also set appropriate scoping in the interfaces - ie. linking configuration
     object with the agent and interface of that agent through name.*/
  extern virtual function void config_vip();

  /**SHALL NOT EDIT THIS CODE.
     Returns a string containing information about this class.*/
  extern virtual function string convert2string();

  /**Returns string for configDB scoping.*/
  extern virtual function string get_string(string t_name);

  extern virtual function void set_env(demo_env env);
endclass : demo_tb_cfg

//-------------------------------------------------------------------------------------
// Constructor
//-------------------------------------------------------------------------------------
function demo_tb_cfg::new(string name="demo_tb_cfg");
  super.new(name);
endfunction : new

function void demo_tb_cfg::set_env(demo_env env);
  m_chip_env = env;
endfunction

//-------------------------------------------------------------------------------------
// Create CFG
//-------------------------------------------------------------------------------------
function void demo_tb_cfg::create_cfg();
  string chip_num_str = m_chip_cfg.m_chip_num_str;

  //These members can have any name but they have to be unique
endfunction : create_cfg

//-------------------------------------------------------------------------------------
// Configure VIPs
// Set default configuration values for all VIPs
//-------------------------------------------------------------------------------------
function void demo_tb_cfg::config_vip();
  virtual demo_if chip_vif;
  string chip_num_str = m_chip_cfg.m_chip_num_str;

  if (!uvm_config_db#(virtual demo_if)::get(null, get_name(), "demo_if", chip_vif))
    `uvm_error("CHK_TB_CFG", {"Failed to get demo_vif in ",get_full_name()});
endfunction : config_vip

//-------------------------------------------------------------------------------------
// Get string
//-------------------------------------------------------------------------------------
function string demo_tb_cfg::get_string(string t_name);
  //return string of the form "*<class_name>.<cfg_name>*
  get_string = {"*",get_name(),".",t_name,"*"};
endfunction : get_string

//-------------------------------------------------------------------------------------
// Convert2string. SHALL NOT EDIT THIS CODE.
//-------------------------------------------------------------------------------------
function string demo_tb_cfg::convert2string;
  string tmp;
  return tmp;
endfunction

 `endif
