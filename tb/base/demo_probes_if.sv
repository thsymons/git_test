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
 * Initial submission (creation) of this file
 * @author Tsymons
 * @date   2016-05-10
 *
 * Latest submission of this file
 * $Revision: #300 $
 * $DateTime: 2018/09/25 20:19:02 $
 * $Author: ndsouza $
 *
 */

/**
* This file defines all cross-module-references (XMRs) that need to be remapped for gate sims.
* The top half of the file defines the signal names, and assigns them an XMR for RTL sims.
* The second half of the file reassigns the signals with the XMR for gate sims.
* The testbench itself should only reference the local signal name, which will be assigned to the correct DUT signal
* during RTL or Gate sims.
*
* This interface is instantiated into demo_if.
*/

interface demo_probes_if;
  `include "demo_defines.sv"

`ifndef GATESIM
  `define RTLSIG(sig) = sig
`else
  `define RTLSIG(sig)
`endif


//wire       gatesim_net_1  `RTLSIG(`CHIP_TOP.Idigtop.digtop_no_swrap.mcu_top.wdog_timer.warn_err_sts);

// TEMPLATE-INSERT PROBE-SIGNALS

`ifdef GATESIM

  assign gatesim_net_1 = `CHIP_TOP.Idigtop.digtop_no_swrap.mcu_top.wdog_timer.genblk1_int_gen.u_irq_channels.gen_u_irq_channel_0__u_irq_channel.u_irq_channel_common.irq_err_hold_reg.Q;
  assign gatesim_net_2 = {
                `CHIP_TOP.Idigtop.digtop_no_swrap.mcu_top.event_timer.timer_val_reg_0__3_.Q,
                `CHIP_TOP.Idigtop.digtop_no_swrap.mcu_top.event_timer.timer_val_reg_0__2_.Q,
                `CHIP_TOP.Idigtop.digtop_no_swrap.mcu_top.event_timer.timer_val_reg_0__1_.Q,
                `CHIP_TOP.Idigtop.digtop_no_swrap.mcu_top.event_timer.timer_val_reg_0__0_.Q};

`endif
endinterface
