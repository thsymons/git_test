
//--------------------------------------------------------------------------------------
//
// The following is Cirrus Logic Confidential Information. Copyright (c) 2009
// Cirrus Logic, Inc., all rights reserved.  This program is protected as an
// unpublished work under the Copyright Act of 1976 and the Computer Software
// Act of 1980.  This program is also considered a trade secret.  It is not to
// be disclosed or used by parties who have not received written authorization
// from Cirrus Logic, Inc.
//
//--------------------------------------------------------------------------------------
//

    /**
    * Top-level reg model.  Avoids use of IPX specific reg block names.
    * Container to top-level memory models.
    *
    */
    class demo_reg_model extends demo_top_reg_block;

      `uvm_object_utils(demo_reg_model)

      extern         function      new(string name="demo_reg_model");
      extern virtual function void build();
      extern virtual function void build_map(uvm_reg_map map);
    endclass

    function demo_reg_model::new(string name="demo_reg_model");
      super.new(name);
    endfunction // new()

    function void demo_reg_model::build();
      super.build();
    endfunction

    // Special build function that supports multiple maps.
    // Base addresses used in the calls below will be added to the base address
    // provided to the build() for this class.
    function void demo_reg_model::build_map(uvm_reg_map map);

      super.build_map(map);

    endfunction

