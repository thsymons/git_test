// ########################################################################## //
// # Cirrus Confidential, Unpublished Work Copyright (c)                    # //
// # Cirrus Logic, Inc., all rights reserved.                               # //
// #========================================================================# //
// # UVM Top-level Register Package                                         # //
// # Generated with IPX. Do not modify manually.                            # //
// ########################################################################## //

`ifndef __DEMO_UVM_REG_PKG_SV__
`define __DEMO_UVM_REG_PKG_SV__

package demo_uvm_reg_pkg;

   // Header text included from $WORK/chip/dv_dev_tb/verification/demo/tb/registers/demo_uvm_reg_header.svh
   
   import uvm_pkg::*;
   `include "uvm_macros.svh"
   
   // This custom package includes the custom uvm_reg_field extension, cuvm_reg_field.
   // It must be imported from //ip-clregs or provided by the verification team:
   import crus_cuvm_pkg::*;
   //import demo_type_pkg::demo_reg_map_e;
   //import demo_type_pkg::demo_base_reg_block;
   
   //`include "registers/demo_reg_block_path_defines.sv"
   // End header text

   //--------------------------------------------------------------------
   // Children include files
   //--------------------------------------------------------------------

   `include "rgb_base_uvm_regs.sv"
   `include "rgb_uvm_regs.sv"


   //--------------------------------------------------------------------
   // Regmap instance class: demo_top_reg_block
   //--------------------------------------------------------------------
   class demo_top_reg_block extends cuvm_reg_block;
      `uvm_object_utils(demo_top_reg_block)

      // Children declaration:
      rand rgb_reg_block rgb;

      // Constructor:
      function new(input string name = "demo");
         super.new(name);
      endfunction : new

      // Build:
      virtual function void build();

         rgb = rgb_reg_block::type_id::create("rgb");
         `ifdef RGB_REGS_PATH_STRING
            // Backdoor path:
            rgb.configure(this, `RGB_REGS_PATH_STRING);
         `else
            rgb.configure(this, "");
         `endif
         rgb.build();
      endfunction : build

      // Initialize the given map:
      virtual function void build_map(uvm_reg_map map);
         if (map == null)
            `uvm_error(get_full_name(), "null map passed to build_map method")
         else begin
            // Create the children maps:
            uvm_reg_map rgb_map = rgb.create_map(map.get_name(), 0, map.get_n_bytes(.hier(UVM_NO_HIER)), map.get_endian(), (map.get_addr_unit_bytes() == 1));

            // Build the maps:
            rgb.build_map(rgb_map);

            // Add them to the map:
            map.add_submap(rgb_map, `UVM_REG_ADDR_WIDTH'h1000);
         end
      endfunction : build_map

   endclass : demo_top_reg_block
endpackage : demo_uvm_reg_pkg

`endif // __DEMO_UVM_REG_PKG_SV__
