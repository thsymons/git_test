/**
 * @file   demo_defines.sv
 * This file is ONLY intended to be included in the
 * demo_instance.sv file.
 *
 * @author bhaduri
 * @date   2015-12-04
 *
 */

`ifndef CHIP_TB
`define CHIP_TB         top_testbench
`endif

`ifndef CHIP_TOP
`define CHIP_TOP        `CHIP_TB.top_gasket
`endif

`ifndef DEMO_IF
`define DEMO_IF        `CHIP_TB.chip_if_inst
`endif

`ifndef CHIP_CFG
`define CHIP_CFG        `DEMO_IF.chip_cfg
`endif

`ifndef DIGTOP
`define DIGTOP          `CHIP_TOP.Idigtop.Idigtop_no_swrap
`endif

`ifndef ANATOP
`define ANATOP          `CHIP_TOP.Ianatop
`endif

`ifndef DIGTOP_UVM
`define DIGTOP_UVM      `DIGTOP
`endif

`ifndef ANATOP_UVM
`define ANATOP_UVM      `ANATOP
`endif

// Utility macros
// Surrounds arg with quotes
`define STRINGIFY(x) `"x`"

`ifdef GATESIM
  `define GATESIM_SWAP(rtl, gates) gates
`else
  `define GATESIM_SWAP(rtl, gates) rtl
`endif

// Define OR condition
// Example:
// `DEFINE_OR(A_OR_B, A) // determines if A is defined
// `DEFINE_OR(A_OR_B, B) // determines if B is defined
// `ifdef A_OR_B // true if A or B defined
`define DEFINE_OR(LHS, RHS) \
  `ifdef RHS                \
    `ifndef LHS             \
      `define LHS           \
    `endif                  \
  `endif

// One line `ifdef:  `IFDEF(D, line)
// Same as:
// `ifdef D
//    line
//  `endif
`define IFDEF(DEF, LINE) \
  `ifdef IF             \
    LINE                \
`endif

// One line `ifndef:  `IFNDEF(D, line)
// Same as:
// `ifndef D
//    line
//  `endif
`define IFNDEF(DEF, LINE) \
  `ifndef IF             \
    LINE                 \
  `endif
