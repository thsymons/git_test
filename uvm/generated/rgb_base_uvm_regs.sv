// ########################################################################## //
// # Cirrus Confidential, Unpublished Work Copyright (c)                    # //
// # Cirrus Logic, Inc., all rights reserved.                               # //
// #========================================================================# //
// # UVM Base Register Include File                                         # //
// # Generated with IPX. Do not modify manually.                            # //
// ########################################################################## //

//--------------------------------------------------------------------
// Register base class: rgb_reg1_base_reg
//--------------------------------------------------------------------
virtual class rgb_reg1_base_reg extends cuvm_reg;

   rand cuvm_reg_field field1;

   // Default constructor
   function new(string name = "reg1", int unsigned size = 32);
      super.new(name, size, UVM_NO_COVERAGE);
   endfunction : new

   // Builds the register fields:
   virtual function void build();
   endfunction : build

endclass : rgb_reg1_base_reg

//--------------------------------------------------------------------
// Register base class: rgb_reg2_base_reg
//--------------------------------------------------------------------
virtual class rgb_reg2_base_reg extends cuvm_reg;

   rand cuvm_reg_field fa;
   rand cuvm_reg_field fb;

   // Default constructor
   function new(string name = "reg2", int unsigned size = 32);
      super.new(name, size, UVM_NO_COVERAGE);
   endfunction : new

   // Builds the register fields:
   virtual function void build();
   endfunction : build

endclass : rgb_reg2_base_reg

//--------------------------------------------------------------------
// Block base class: rgb_base_reg_block
//--------------------------------------------------------------------
virtual class rgb_base_reg_block extends cuvm_reg_block;

   // Children members:
   rand rgb_reg1_base_reg reg1;
   rand rgb_reg2_base_reg reg2;

   function new(string name = "rgb");
      super.new(name);
   endfunction : new

   // Build:
   virtual function void build();
   endfunction : build

   // Initialize the given map:
   virtual function void build_map(uvm_reg_map map);
   endfunction : build_map
endclass : rgb_base_reg_block
