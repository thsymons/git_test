
set current_chip_num 0
set max_chips 4

# Checks to see if given path exists, returns 1 if it does, else 0
# Path can start from current scope
proc find_path {path} {
  set result 0
  if {[catch {condition new -name "plugin_condition" -expr $path}] == 0} {
    condition delete "plugin_condition"
    set result 1
  }
  puts "Searching for $path, result=$result"
  return $result
}

# looks for $sig1$suffix in database
# if found returns sig1, else returns sig2
proc find_signal {sig1 sig2 suffix} {
  if {[find_path $sig1$suffix] == 1} {
    return $sig1
  } else {
    return $sig2
  }
}

# displays TCL proc that will add currently selected signals in wave window to new wave window group
proc create_signal_proc {} {
  set filename temp.tcl
  set fh [open $filename a+]
  puts $fh "proc NAME {} {"
  set signals [waveform curselection]
  set first 1
  foreach id $signals {
    if {$first == 1} {
      set sig [waveform signals -format path $id]
      set paths [split $sig .]
      set paths [lreplace $paths end end]
      set path [join $paths .]
      puts $fh "  scope set $path"
      set first 0
    }
    set sig [waveform signals path $id]
    puts $fh "  lappend signals $sig"
  }
  puts $fh "  set group GROUPNAME"
  puts $fh "  delete_group \$group"
  puts $fh "  group new -name \$group -contents \$signals"
  puts $fh "  waveform add -groups \$group"
  puts $fh "}"
  close $fh
  set cwd [pwd]
  puts "TCL proc written to $cwd/$filename"
}

# Deletes given group, if it exists
# Must delete groups before re-adding them
proc delete_group {group} {
  set group_list [group find -match exact -name $group]
  foreach grp $group_list {
    group delete $grp
  }
}

proc get_group {group} {
  global current_chip_num
  set grp_name ${group}_${current_chip_num}
  delete_group $grp_name
  return $grp_name
}

# Add just one signal
proc add_signal {signal} {
  waveform add -signals $signal
}

# Adds group of AHB signals at given path, using given suffix for each signal name
proc add_ahb_signals {group path suffix hclk} {
  scope set ${path}
  set base {htrans hburst hsize haddr hwrite hwdata hrdata hresp}
  set sig [find_signal hready hreadyout $suffix]
  puts "Using sig=$sig"
  lappend base $sig
  set signals $hclk
  foreach sig $base {
    lappend signals ${sig}${suffix}
  }
  foreach sig $signals {
    puts $sig
  }
  #waveform add -signals $signals
  set grp_name [get_group $group]
  group new -name $grp_name -contents $signals
  waveform add -groups $grp_name
}

proc add_ahb_if {group if_path} {
  scope set $if_path
  set signals {hclk hresetn hsel htrans hburst hsize haddr hwrite hwdata hrdata hreadyout hresp hready}
  set grp_name [get_group $group]
  group new -name $grp_name -contents $signals
  waveform add -groups $grp_name
}

proc add_ahb_from_source {} {
  set scp [srcbrowser get -scope]
  set sel [srcbrowser curselection]
  puts "Local scope = $scp"
  puts "Local selection = $sel"
}

proc add_i2c_if {group if_path} {
  scope set $if_path
  set grp_name [get_group $group]
  set signals {scl sda}
  if {[find_path scl_dut] == 1} {
    set signals [concat $signals {scl_dut sda_dut scl_tb sda_tb}]
  }
  group new -name $grp_name -contents $signals
  waveform add -groups $grp_name
  #waveform hierarchy expand -expandtype elements debug.debug
  #scope set $uvm:{uvm_test_top}
  #waveform add "$uvm:{uvm_test_top}.I2C0"
}

proc add_i2c_debug {group if_path} {
  scope set $if_path
  set grp_name [get_group $group]
  group new -name $grp_name -contents {dbg_state dbg_txn_cnt dbg_rw dbg_data dbg_bit_index dbg_addr scl_drv sda_drv}
  waveform add -groups $grp_name
  #waveform hierarchy expand -expandtype elements debug.debug
}

proc add_apb_if {group if_path} {
  scope set $if_path
  set signals {pclk presetn penable pwrite pready paddr pwdata prdata pstrb pslverr}
  set grp_name [get_group $group]
  group new -name $grp_name -contents $signals
  waveform add -groups $grp_name
}

proc add_txn_record {} {
  global current_chip_num
  set leaf "I2C${current_chip_num}"
  set path [subst {\$uvm:{uvm_test_top.m_sys_env.m_chip_env\[${current_chip_num}\].m_register_env}.$leaf}]
  #puts "path=$path"
  set id [waveform add -signals [subst  { {$path}} ]]
  # good
  #set path {uvm_test_top.m_chip_env[0].m_register_env}
  #set x [subst {\$uvm:{$path}.I2C0}]
  #set x {$uvm:{uvm_test_top.m_chip_env[0].m_register_env}.I2C0}
  #set x [format {$uvm:{uvm_test_top.m_chip_env[0].m_register_env}.I2C0}]
  #set id [waveform add -signals [subst  { {$x}} ]]
  # good
  #set path {$uvm:{uvm_test_top.m_chip_env[0].m_register_env}.I2C0}
  #set id [waveform add -signals [subst  { {[format $path]}} ]]
  # set id [waveform add -signals [subst  {
  #         {[format {$uvm:{uvm_test_top.m_chip_env[0].m_register_env}.I2C0}]}
  #         } ]]
  waveform format $id -height 200
}

set proj_if earl_if
# declare globals
set last_chip_num -1
set top_gasket sys_tb_top.top_testbench.chip0.top_gasket
set chip_if ${top_gasket}.chip_if_inst
set sys_if sys_tb_top.top_testbench.sys_if_inst
set digtop ${top_gasket}.Itop.Idigtop.digtop_no_swrap
set mcutop ${digtop}.mcu_top
set mcu ${mcutop}.CORTEXM4INTEGRATION
set busmatrix ${mcutop}.ahb_busmatrix_wrap
set always_on ${digtop}.always_on

proc set_chip_id { } {
  global current_chip_num
  global last_chip_num
  global max_chips
  for {set cn 0} {$cn < $max_chips} {incr cn} {
    if {![catch {window extensions menu delete -type waveform "chip#${cn}"} issue]} { }
  }
  set last_chip_num $current_chip_num
  window extensions menu create -type waveform "chip#${current_chip_num}" cascade
  window extensions menu create -type waveform "chip#${current_chip_num}>chip0" command -command {set_globals 0}
  for {set cn 1} {$cn < $max_chips} {incr cn} {
    if {[find_path [chip_path $cn]] == 1} {
      window extensions menu create -type waveform "chip#${current_chip_num}>chip${cn}" command -command "set_globals ${cn}"
    }
  }
}

proc set_globals {chip_num} {
  global current_chip_num
  global top_gasket
  global chip_if
  global digtop
  global mcutop
  global mcu
  global busmatrix
  global always_on
  set current_chip_num $chip_num
  set top_gasket sys_tb_top.top_testbench.chip${chip_num}.top_gasket
  set chip_if ${top_gasket}.chip_if_inst
  set sys_if sys_tb_top.top_testbench.sys_if_inst
  set digtop ${top_gasket}.Itop.Idigtop.digtop_no_swrap
  set mcutop ${digtop}.mcu_top
  set mcu ${mcutop}.CORTEXM4INTEGRATION
  set busmatrix ${mcutop}.ahb_busmatrix_wrap
  set always_on ${digtop}.always_on
  set_chip_id
}
set tcldir $env(DEMO)/tools/bin/waves

proc chip_path {chip_num} {
  return sys_tb_top.top_testbench.chip${chip_num}.top_gasket
}

# This doesn't seem to work ???
proc source_tcl {} {
  global tcldir
  source $tcldir/waves_menu.tcl
}

# Sets browser scope in design browser main window and sub-window in waveform window
proc set_browser_scopes {menu scop} {
  global proj_if
  window extensions menu create -type browser $menu command -command {browser set -scope $scop}
  window extensions menu create -type waveform $menu command -command {waveform sidebar access designbrowser scope ${scop}}
}

proc build_custom_menus {} {
  global proj_if
  set cn 0
  global max_chips
  global last_chip_num

  if {![catch {window extensions menu delete -type waveform "Custom>Hierarchy"} issue]} {
    # Delete child menus first (cascades only)
    window extensions menu delete -type browser "Custom"
    window extensions menu delete -type source "Custom"
    window extensions menu delete -type waveform "Custom>${proj_if}"
    window extensions menu delete -type waveform "Custom>busmatrix"
    window extensions menu delete -type waveform "Custom>MCU_TOP"
    #window extensions menu delete -type waveform "Custom>Hierarchy"
    window extensions menu delete -type waveform "Custom"
  }

  # spaces in menu names don't work
  # Browser Window Menu
  window extensions menu create -type browser "Custom" cascade
  window extensions menu create -type browser "Custom>Hierarchy" cascade

  # Source Browser Menu - does not work ???
  window extensions menu create -type source "Custom" cascade
  window extensions menu create -type source "Custom>Select_AHB" command -command {add_ahb_from_source}

  # Waves Window Menu
  window extensions menu create -type waveform "Custom" cascade
  #window extensions button create -type waveform chip1

  set_globals $cn

  # Design browser menus
  window extensions menu create -type waveform "Custom>Hierarchy" cascade
  window extensions menu create -type browser "Custom>Hierarchy>${proj_if}" command -command {browser set -scope $top_gasket.chip_if_inst}
  window extensions menu create -type browser "Custom>Hierarchy>sys_if" command -command {browser set -scope $sys_if}
  window extensions menu create -type browser "Custom>Hierarchy>digtop" command -command {browser set -scope $digtop}
  window extensions menu create -type browser "Custom>Hierarchy>always_on" command -command {browser set -scope $always_on}
  window extensions menu create -type browser "Custom>Hierarchy>ao_mem" command -command {browser set -scope $always_on.ao_mem_wrap}
  window extensions menu create -type browser "Custom>Hierarchy>ao_mem_ap" command -command {browser set -scope $always_on.ao_mem_ap_wrap}
  window extensions menu create -type browser "Custom>Hierarchy>mcu_top" command -command {browser set -scope $mcutop}
  window extensions menu create -type browser "Custom>Hierarchy>mcu_mem" command -command {browser set -scope $mcutop.mcu_mem_wrap}
  window extensions menu create -type browser "Custom>Hierarchy>msm" command -command {browser set -scope $always_on.u_msm}
  window extensions menu create -type browser "Custom>Hierarchy>m4_cores" command -command {browser set -scope $mcutop.u_dual_cortexm4_with_debug_wrap}
  window extensions menu create -type browser "Custom>Hierarchy>sys_config" command -command {browser set -scope $mcutop.sys_config_wrap}
  # Design browser in waveform window
  window extensions menu create -type waveform "Custom>Hierarchy>${proj_if}" command -command {waveform sidebar access designbrowser scope $top_gasket.chip_if_inst}
  window extensions menu create -type waveform "Custom>Hierarchy>sys_if" command -command {waveform sidebar access designbrowser scope $sys_if}
  window extensions menu create -type waveform "Custom>Hierarchy>digtop" command -command {waveform sidebar access designbrowser scope $digtop}
  window extensions menu create -type waveform "Custom>Hierarchy>always_on" command -command {waveform sidebar access designbrowser scope $always_on}
  window extensions menu create -type waveform "Custom>Hierarchy>ao_mem" command -command {waveform sidebar access designbrowser scope $always_on.ao_mem_wrap}
  window extensions menu create -type waveform "Custom>Hierarchy>ao_mem_ap" command -command {waveform sidebar access designbrowser scope $always_on.ao_mem_ap_wrap}
  window extensions menu create -type waveform "Custom>Hierarchy>mcu_top" command -command {waveform sidebar access designbrowser scope $mcutop}
  window extensions menu create -type waveform "Custom>Hierarchy>mcu_mem" command -command {waveform sidebar access designbrowser scope $mcutop.mcu_mem_wrap}
  window extensions menu create -type waveform "Custom>Hierarchy>msm" command -command {waveform sidebar access designbrowser scope $always_on.u_msm}
  window extensions menu create -type waveform "Custom>Hierarchy>m4_cores" command -command {waveform sidebar access designbrowser scope $mcutop.u_dual_cortexm4_with_debug_wrap}
  window extensions menu create -type waveform "Custom>Hierarchy>sys_config" command -command {waveform sidebar access designbrowser scope $mcutop.sys_config_wrap}
  window extensions menu create -type waveform "Custom>Hierarchy>hwsw_if" command -command {waveform sidebar access designbrowser scope $chip_if.hwsw_if}
  window extensions menu create -type waveform "Custom>Hierarchy>i2c_if" command -command {waveform sidebar access designbrowser scope $chip_if.u_i2c_if_harness}
  window extensions menu create -type waveform "Custom>Hierarchy>msm_if" command -command {waveform sidebar access designbrowser scope $chip_if.msm_if}

  #can't get this to work
  #set_browser_scopes "Custom>Hierarchy>${proj_if}" ${top_gasket}.chip_if_inst
  #set_browser_scopes "Custom>Hierarchy>Digtop" $digtop
  #set_browser_scopes "Custom>Hierarchy>MCU_TOP" $mcutop

  window extensions menu create -type waveform "Custom>${proj_if}" cascade
  window extensions menu create -type waveform "Custom>${proj_if}>ahb_cmsys" command -command {add_ahb_if ahb_cmsys ${chip_if}.ahb_cmsys_if}
  window extensions menu create -type waveform "Custom>${proj_if}>ahb_cmicode" command -command {add_ahb_if ahb_cmicode ${chip_if}.ahb_cmicode_if}
  window extensions menu create -type waveform "Custom>${proj_if}>ahb_cmdcode" command -command {add_ahb_if ahb_cmdcode ${chip_if}.ahb_cmdcode_if}
  window extensions menu create -type waveform "Custom>${proj_if}>ahb_mcu_apb" command -command {add_ahb_if ahb_mcu_apb ${chip_if}.ahb_mcu_apb_if}
  window extensions menu create -type waveform "Custom>${proj_if}>ahb_sram1" command -command {add_ahb_if ahb_sram1 ${chip_if}.ahb_sram1_if}
  window extensions menu create -type waveform "Custom>${proj_if}>ahb_sram2" command -command {add_ahb_if ahb_sram2 ${chip_if}.ahb_sram2_if}
  window extensions menu create -type waveform "Custom>${proj_if}>ahb_slave_sram1" command -command {add_ahb_if ahb_slave_sram1 ${chip_if}.ahb_slave_sram1_if}
  window extensions menu create -type waveform "Custom>${proj_if}>ahb_ao_apb" command -command {add_ahb_if ahb_ao_apb ${chip_if}.ahb_ao_apb_if}
  window extensions menu create -type waveform "Custom>${proj_if}>ahb_ao_mem" command -command {add_ahb_if ahb_ao_mem ${chip_if}.ahb_ao_mem_if}
  window extensions menu create -type waveform "Custom>${proj_if}>apb_ao_slave" command -command {add_apb_if apb_ao_slave ${chip_if}.apb_ao_slave_if}
  window extensions menu create -type waveform "Custom>${proj_if}>apb_efuse_master" command -command {add_apb_if apb_efuse_master ${chip_if}.apb_efuse_master_if}
  window extensions menu create -type waveform "Custom>${proj_if}>apb_efuse_slave" command -command {add_apb_if apb_efuse_slave ${chip_if}.apb_efuse_slave_if}
  window extensions menu create -type waveform "Custom>${proj_if}>ahb_i2c" command -command {add_ahb_if ahb_i2c_if ${chip_if}.ahb_i2c_if}
  window extensions menu create -type waveform "Custom>${proj_if}>ctrl_if_i2c" command -command {add_apb_if ctrl_i2c ${always_on}.CTRL_IF_I2C}

  window extensions menu create -type waveform "Custom>busmatrix" cascade
  window extensions menu create -type waveform "Custom>busmatrix>busx_ahb_cmicode" command \
    -command {add_ahb_signals ahb_buxx_cmicode ${busmatrix} _m_cmicode clk_sys_dsp}
  window extensions menu create -type waveform "Custom>busmatrix>busx_ahb_cmdcode" command \
    -command {add_ahb_signals busx_ahb_cmdcode ${busmatrix} _m_cmdcode clk_sys_dsp}
  window extensions menu create -type waveform "Custom>busmatrix>busx_ahb_ao2mcu" command \
    -command {add_ahb_signals busx_ahb_ao2mcu ${busmatrix} _m_ao2mcu clk_sys_dsp}
  window extensions menu create -type waveform "Custom>busmatrix>busx_ahb_dma_inp" command \
    -command {add_ahb_signals busx_ahb_dma_inp ${busmatrix} _m_dma_inp clk_sys_dsp}
  window extensions menu create -type waveform "Custom>busmatrix>busx_ahb_dma_out" command \
    -command {add_ahb_signals busx_ahb_dma_out ${busmatrix} _m_dma_out clk_sys_dsp}
  window extensions menu create -type waveform "Custom>busmatrix>busx_ahb_cmsys" command \
    -command {add_ahb_signals busx_ahb_cmsys ${busmatrix} _m_cmsys clk_sys_dsp}
  window extensions menu create -type waveform "Custom>busmatrix>busx_ahb_rom" command \
    -command {add_ahb_signals busx_ahb_rom ${busmatrix} _s_rom clk_sys_dsp}
  window extensions menu create -type waveform "Custom>busmatrix>busx_ahb_ram1" command \
    -command {add_ahb_signals busx_ahb_ram1 ${busmatrix} _s_ram1 clk_sys_dsp}
  window extensions menu create -type waveform "Custom>busmatrix>busx_ahb_ram2" command \
    -command {add_ahb_signals busx_ahb_ram2 ${busmatrix} _s_ram2 clk_sys_dsp}
  window extensions menu create -type waveform "Custom>busmatrix>busx_ahb_apbmcu" command \
    -command {add_ahb_signals busx_ahb_apbmcu ${busmatrix} _s_apbmcu clk_sys_dsp}
  window extensions menu create -type waveform "Custom>busmatrix>busx_ahb_code2ao" command \
    -command {add_ahb_signals busx_ahb_code2ao ${busmatrix} _s_code2ao clk_sys_dsp}
  window extensions menu create -type waveform "Custom>busmatrix>busx_ahb_sys2a0" command \
    -command {add_ahb_signals busx_ahb_sys2a0 ${busmatrix} _s_sys2a0 clk_sys_dsp}

  window extensions menu create -type waveform "Custom>MCU_TOP" cascade
  window extensions menu create -type waveform "Custom>MCU_TOP>ahb_ao2mcu" command \
    -command {add_ahb_signals ahb_ao2mcu ${mcutop} _m_ao2mcu clk_cm4_hclk}
  window extensions menu create -type waveform "Custom>MCU_TOP>ahb_sys2ao" command \
    -command {add_ahb_signals ahb_sys2ao ${mcutop} _s_sys2ao clk_cm4_hclk}
  window extensions menu create -type waveform "Custom>MCU_TOP>ahb_code2ao" command \
    -command {add_ahb_signals ahb_code2ao ${mcutop} _s_code2ao clk_cm4_hclk}
  window extensions menu create -type waveform "Custom>MCU_TOP>ahb_apbmcu" command \
    -command {add_ahb_signals ahb_apbmcu ${mcutop} _s_apb_mcu clk_s_apbmcu}

  window extensions menu create -type waveform "Custom>Sys_I2C" command  -command {add_i2c_if SYS_I2C ${sys_if}.u_i2c_if_harness}
  window extensions menu create -type waveform "Custom>Sys_I2C_debug" command -command {add_i2c_debug SYS_I2C_debug ${sys_if}.u_i2c_if_harness.vif_master}
  window extensions menu create -type waveform "Custom>I2C" command -command {add_i2c_if I2C ${chip_if}.u_i2c_if_harness}
  window extensions menu create -type waveform "Custom>I2C_debug" command -command {add_i2c_debug I2C_debug ${chip_if}.u_i2c_if_harness.vif_master}
  window extensions menu create -type waveform "Custom>I2C_txns" command -command {add_txn_record}

  window extensions menu create -type browser "Custom>Source_TCL" command -command {source $tcldir/waves_menu.tcl}
  window extensions menu create -type waveform "Custom>Source_TCL" command -command {source $tcldir/waves_menu.tcl}
  window extensions menu create -type source "Custom>Source_TCL" command -command {source $tcldir/waves_menu.tcl}

  window extensions menu create -type waveform "Custom>Create_Proc" command -command {create_signal_proc}
}

build_custom_menus
puts "Sourced signal_menu.tcl"
