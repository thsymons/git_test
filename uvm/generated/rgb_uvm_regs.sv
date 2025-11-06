// ########################################################################## //
// # Cirrus Confidential, Unpublished Work Copyright (c)                    # //
// # Cirrus Logic, Inc., all rights reserved.                               # //
// #========================================================================# //
// # UVM Instance Register Include File                                     # //
// # Generated with IPX. Do not modify manually.                            # //
// ########################################################################## //

//--------------------------------------------------------------------
// Register instance class: rgb_reg1_reg
//--------------------------------------------------------------------
class rgb_reg1_reg extends rgb_reg1_base_reg;

   // Constructor
   function new(string name = "reg1");
      super.new(name, 32);
   endfunction : new

   // Creates instance class objects:
   static function rgb_reg1_reg get_inst(string name);
      rgb_reg1_reg new_reg = new(name);
      return new_reg;
   endfunction : get_inst

   // Override function. Build the register's fields:
   virtual function void build();
      field1 = new("field1");
      field1.configure(
         .parent                  (this),
         .size                    (2),
         .lsb_pos                 (0), // [1:0]
         .access                  ("RW"),
         .volatile                (0),
         .reset                   (2'h0),
         .has_reset               (1),
         .is_rand                 (1),
         .individually_accessible (1)
      );
      field1.set_bool_attr("dynamic", 1);

   endfunction : build

endclass : rgb_reg1_reg

//--------------------------------------------------------------------
// Register instance class: rgb_reg2_reg
//--------------------------------------------------------------------
class rgb_reg2_reg extends rgb_reg2_base_reg;

   // Constructor
   function new(string name = "reg2");
      super.new(name, 32);
   endfunction : new

   // Creates instance class objects:
   static function rgb_reg2_reg get_inst(string name);
      rgb_reg2_reg new_reg = new(name);
      return new_reg;
   endfunction : get_inst

   // Override function. Build the register's fields:
   virtual function void build();
      fa = new("fa");
      fa.configure(
         .parent                  (this),
         .size                    (6),
         .lsb_pos                 (0), // [5:0]
         .access                  ("RW"),
         .volatile                (0),
         .reset                   (6'h00),
         .has_reset               (1),
         .is_rand                 (1),
         .individually_accessible (0)
      );
      fa.set_bool_attr("dynamic", 1);

      fb = new("fb");
      fb.configure(
         .parent                  (this),
         .size                    (2),
         .lsb_pos                 (6), // [7:6]
         .access                  ("RW"),
         .volatile                (0),
         .reset                   (2'h0),
         .has_reset               (1),
         .is_rand                 (1),
         .individually_accessible (0)
      );
      fb.set_bool_attr("dynamic", 1);

   endfunction : build

endclass : rgb_reg2_reg

//--------------------------------------------------------------------
// Block instance class: rgb_reg_block
//--------------------------------------------------------------------
class rgb_reg_block extends rgb_base_reg_block;
   `uvm_object_utils(rgb_reg_block)

   // Elaborated registers:

   function new(string name = "rgb_reg_block");
      super.new(name);
   endfunction : new

   // Override function. Initialize the members.
   virtual function void build();

      reg1 = rgb_reg1_reg::get_inst("reg1");
      reg1.configure(this, null, "");
      // Backdoor access:
      reg1.add_hdl_path_slice(.name("field1"), .offset(0), .size(2));
      reg1.build();

      reg2 = rgb_reg2_reg::get_inst("reg2");
      reg2.configure(this, null, "");
      // Backdoor access:
      reg2.add_hdl_path_slice(.name("fa"), .offset(0), .size(6));
      reg2.add_hdl_path_slice(.name("fb"), .offset(6), .size(2));
      reg2.build();
   endfunction : build

   // Override function. Initialize the given map.
   virtual function void build_map(uvm_reg_map map);
      map.add_reg(reg1, `UVM_REG_ADDR_WIDTH'h0, "RW");
      map.add_reg(reg2, `UVM_REG_ADDR_WIDTH'h4, "RW");
   endfunction : build_map

endclass : rgb_reg_block
