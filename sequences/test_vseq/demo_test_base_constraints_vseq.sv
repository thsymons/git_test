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
 * @file   demo_test_base_constraints_vseq.sv
 * Description for file demo_test_base_constraints_vseq.sv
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

`ifndef __DEMO_TEST_BASE_CONSTRAINTS_VSEQ_SV__
`define __DEMO_TEST_BASE_CONSTRAINTS_VSEQ_SV__

/**
 * Base sequence which encapsulates all cross block constraints but with an empty body.
 * Use this as a base class for your test_vseq if you need your complete bespoke body implementation.
 * Otherwise use one of the demo_test_base_*_vseq classes which implement a base body
 * on top of this constraints class.
  */
class demo_test_base_constraints_vseq extends demo_base_vseq;

  rand demo_startup_vseq                   m_startup_vseq                  ;
  rand demo_shutdown_vseq                  m_shutdown_vseq                 ;
  // TEMPLATE-INSERT DECLARE-VSEQS


  typedef enum int {
    DEFINED_BY_BLOCK_VSEQ,
    DEFAULTS,
    BRINGUP,
    RANDOM
  } default_block_mode_t;

  rand irritation_type_t m_irritation_type = new("m_irritation_type");

  /// Defines the default block_vseq m_mode which will be constraint as a soft constraint
  rand default_block_mode_t m_default_block_mode;

  `uvm_object_utils_begin(demo_test_base_constraints_vseq)
    `uvm_field_enum(default_block_mode_t, m_default_block_mode, UVM_DEFAULT)
  `uvm_object_utils_end

  // ******************** Top system constraints *****************************


  // ******************** Cross block constraints *****************************

  `define default_block_mode_constraint(c_id, vseq_id, vseq_type_id)           \
    constraint c_id {                                                          \
      solve m_default_block_mode before vseq_id.m_mode;                        \
      if (solve_before_int(m_default_block_mode) != DEFINED_BY_BLOCK_VSEQ) {   \
        disable soft vseq_id.m_mode;                                           \
        if (solve_before_int(m_default_block_mode) == DEFAULTS) {              \
          soft vseq_id.m_mode == vseq_type_id::DEFAULTS;                       \
        }                                                                      \
        if (solve_before_int(m_default_block_mode) == BRINGUP) {               \
          soft vseq_id.m_mode == vseq_type_id::BRINGUP;                        \
        }                                                                      \
        if (solve_before_int(m_default_block_mode) == RANDOM) {                \
          soft vseq_id.m_mode == vseq_type_id::RANDOM;                         \
        }                                                                      \
      }                                                                        \
    }
  // end define

  //`default_block_mode_constraint(default_block_mode_wdog_c               , m_wdog_block_vseq               , demo_wdog_block_vseq               )
  // TEMPLATE-INSERT BLOCK-CONSTRAINTS

  constraint m_default_block_mode_c {
    m_default_block_mode == DEFINED_BY_BLOCK_VSEQ;
  }

  constraint m_irritation_type_c {
    soft m_irritation_type.value == m_irritation_type.NO_IRRITATION;
  }

  extern         function        new(string name="");
  extern         function void   pre_randomize();
  extern virtual function string convert2string();

endclass: demo_test_base_constraints_vseq

//////////////////////////////////////////////
// BEGIN EXTERN METHOD IMPLEMENTATION HERE. //
//////////////////////////////////////////////

function demo_test_base_constraints_vseq::new(string name="");
  super.new(name);
endfunction: new

function void demo_test_base_constraints_vseq::pre_randomize();
        `uvm_info(get_name(), $sformatf("In pre_randomize"), UVM_LOW)
  super.pre_randomize();
  m_startup_vseq                   = m_seq_lib.m_startup_vseq                  ;
  m_shutdown_vseq                  = m_seq_lib.m_shutdown_vseq                 ;

  if (test_plusarg("default_block_mode=")) begin
    string mode_s;

    m_default_block_mode.rand_mode(0);
    m_default_block_mode_c.constraint_mode(0);
    void'($value$plusargs("default_block_mode=%s", mode_s));
    case (mode_s.tolower())
      "defaults": m_default_block_mode = DEFAULTS;
      "bringup" : m_default_block_mode = BRINGUP;
      "random"  : m_default_block_mode = RANDOM;
      default   : `uvm_fatal({"PLUSARG_",get_name()}, $sformatf("Unsupported +default_block_mode=%s plusarg", mode_s))
    endcase
  end

endfunction: pre_randomize

function string demo_test_base_constraints_vseq::convert2string();
  return {
    super                           .convert2string(), "\n",
    "----------------------SYSTEM TOP------------------------",
    "--------------------------------------------------------",
    m_startup_vseq                  .convert2string(), "\n",
    m_shutdown_vseq                 .convert2string(), "\n"
  };
endfunction : convert2string


`endif // __DEMO_TEST_BASE_CONSTRAINTS_VSEQ_SV__
