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
 * @file   demo_generic_reg_test_vseq.sv
 * Replace this line with a description for file demo_generic_reg_test_vseq
 *
 * Initial submission (creation) of this file
 * @author tsymons
 * @date   2017/12/22
 *
 * Latest submission of this file
 * $Revision: #1 $
 * $DateTime: 2019/02/18 15:13:09 $
 * $Author: tsymons $
 *
 */

`ifndef __DEMO_GENERIC_REG_TEST_VSEQ_SV__
`define __DEMO_GENERIC_REG_TEST_VSEQ_SV__

/**
 * An example sequence demonstrating register accesses.
 *
 */
class demo_generic_reg_test_vseq extends demo_base_vseq;

  `uvm_object_utils(demo_generic_reg_test_vseq)

  extern function new(string name="demo_generic_reg_test_vseq");
  extern virtual task body();
endclass // demo_generic_reg_test_vseq

//////////////////////////////////////////////
// BEGIN EXTERN METHOD IMPLEMENTATION HERE. //
//////////////////////////////////////////////

function demo_generic_reg_test_vseq::new(string name="demo_generic_reg_test_vseq");
  super.new(name);
endfunction // new()

task demo_generic_reg_test_vseq::body();
  uvm_status_e status;
  uvm_reg_field fields_q[$], rw_fields_q[$];
  cuvm_reg creg;
  uvm_reg_data_t data, xdata, mask;
  bit all_maps;
  string reg_maps[$] = {"APB", "I2C", "SPI", "AHB"};
  string default_map = m_reg_model.get_default_map().get_name();

  super.body();
  `uvm_info(get_name(), "Executing Generic Register Test sequence", UVM_LOW)

  // TEMPLATE-INSERT SETUP-CODE

  void'($value$plusargs("ALL_MAPS=%b", all_maps));
  forever begin

    // Drive txns via reg model
    m_reg_model.get_fields(fields_q);
    foreach (fields_q[i]) begin
      cuvm_reg_field cfield;
      uvm_reg rg;
      bit test_field;

      $cast(cfield, fields_q[i]);
      rg = cfield.get_register();
      test_field = (cfield.exist_bool_attr("test") && cfield.get_bool_attr("test")) || (cfield.exist_bool_attr("user") && cfield.get_bool_attr("user"));

      if (!test_field && fields_q[i].get_access() == "RW" && rg.get_name() != "types")
        rw_fields_q.push_back(fields_q[i]);
    end
    repeat (3) begin
      int i = $urandom_range(0, rw_fields_q.size()-1);
      uvm_reg_field field = rw_fields_q[i];

      mask = (1 << field.get_n_bits()) - 1;
      xdata = ~field.get() & mask;
      field.set(xdata);
      $cast(creg, field.get_register());
      creg.cupdate();// write it
      `uvm_info("TS-DEBUG", $sformatf("Wrote reg=%s addr='h%0h data='h%0h", creg.get_full_name(), creg.get_offset(), creg.get()), UVM_LOW)

      #10us;
      data = field.get();
      if (data != xdata)
        `uvm_error("INVALID-FIELD-GET", $sformatf("Reg model get() after update() field=%s returned='h%0h, expected='h%0d", field.get_full_name(), data, xdata))

      creg.cmirror();// read DUT
      #10us;
      `uvm_info("TS-DEBUG", $sformatf("Read reg=%s addr='h%0h data='h%0h", creg.get_full_name(), creg.get_offset(), creg.get_mirrored_value()), UVM_LOW)
      data = field.get();
      if (data != xdata)
        `uvm_error("INVALID-FIELD-GET", $sformatf("Reg model cmirror() field=%s returned='h%0h, expected='h%0d", field.get_full_name(), data, xdata))
    end

    #10us;

    if (all_maps) begin
      if (reg_maps.size() > 0)
        m_register_env.set_default_map(reg_maps.pop_front());
      else
        break;
    end else
      break;
  end
endtask // body

`endif // __DEMO_GENERIC_REG_TEST_VSEQ
// DEV-TB-INSERT-FILE ral-setup
