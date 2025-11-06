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
 * @file   demo_block_base_vseq.sv
 * Description for file demo_block_base_vseq.sv
 *
 * Initial submission (creation) of this file
 * @author tsymons
 * @date   2017-12-21

 *
 * Latest submission of this file
 * $Revision: #2 $
 * $DateTime: 2017/12/21 16:01:34 $
 * $Author: tsymons $
 *
 */

`ifndef __DEMO_BLOCK_base_vseq_SV__
`define __DEMO_BLOCK_base_vseq_SV__

/**
 * <brief description of class demo_block_base_vseq, ends with a period.>
 *
 *
 */
class demo_block_base_vseq extends demo_base_vseq;

  `uvm_object_utils(demo_block_base_vseq)

  extern function new(string name="demo_block_base_vseq");
  extern virtual function void initialize();
  extern function void pre_randomize();
  extern function void post_randomize();
  extern virtual task body();
endclass // demo_block_base_vseq


//////////////////////////////////////////////
// BEGIN EXTERN METHOD IMPLEMENTATION HERE. //
//////////////////////////////////////////////


function demo_block_base_vseq::new(string name="demo_block_base_vseq");
  super.new(name);
endfunction // new()

function void demo_block_base_vseq::pre_randomize();

    super.pre_randomize();
endfunction // pre_randomize

function void demo_block_base_vseq::post_randomize();

  super.post_randomize();
endfunction // post_randomize


function void demo_block_base_vseq::initialize();

  super.initialize();
endfunction // initialize


task demo_block_base_vseq::body();

  super.body();
endtask : body


`endif // __DEMO_BLOCK_base_vseq_SV__
