//------------------------------------------------------------------------------ {{{
//
// The following is Cirrus Logic Confidential Information. Copyright (c) 2009
// Cirrus Logic, Inc., all rights reserved.  This program is protected as an
// unpublished work under the Copyright Act of 1976 and the Computer Software
// Act of 1980.  This program is also considered a trade secret.  It is not to
// be disclosed or used by parties who have not received written authorization
// from Cirrus Logic, Inc.
//
/**
 * @file   demo_type_pkg.sv
 *
 * Type define for project
 *
 */
`ifndef __DEMO_TYPE_PKG__
`define __DEMO_TYPE_PKG__

//------------------------------------------------------------------------------
//
// Description: Tbname Type Package
//
//------------------------------------------------------------------------------ }}}

/** Type definitions for Tbname chip TB.*/
package demo_type_pkg;

  //UVM
  import uvm_pkg::*;
  import crus_util_pkg::*;
  `include "uvm_macros.svh"
  `include "crus_util_macros.svh"

  /** Unsigned 1 byte typedef.*/
  typedef bit unsigned [7:0]             ubyte1_t;

  /** Unsigned 2 byte typedef.*/
  typedef bit unsigned [15:0]            ubyte2_t;

  /** Unsigned 3 byte typedef.*/
  typedef bit unsigned [23:0]            ubyte3_t;

  /** Unsigned 4 byte typedef.*/
  typedef bit unsigned [31:0]            ubyte4_t;

  // TEMPLATE-INSERT CONSTANTS

  // Names of VIP CFG instance keys
  typedef enum {
    VIP_CFG_NO_KEY
  } demo_vip_instance_keys_e;

  /** Enumerate DUT reset methods. */
  typedef enum {
    RESET_RANDOM
    ,RESET_POR
  } demo_reset_type_e;

  class irritation_type_t extends crus_enum;
    `CRUS_ENUM(NO_IRRITATION);
    `CRUS_ENUM(POR);
    `CRUS_ENUM(SOFT_RESET);

    function new(string name="irriration_type_t");
      super.new(name);
    endfunction
  endclass

  /**
  * Utility to convert a string into an enum entry for any enum type
  * E.g.:
  * enum_converter#(some_enum_type) ec=new;
  * entry = ec.get_match("entry-name");
  */
  class enum_converter#(type T=int);
    function T get_match(string match);
      T result = result.first;
      do begin
        if (result.name() == match)
          break;
        result = result.next;
      end while (result != result.first);
      return result;
    endfunction
  endclass

endpackage

`endif //  `ifndef __DEMO_TYPE_PKG__

