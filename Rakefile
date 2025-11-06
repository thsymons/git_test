# TBFIXME GLOBALLY REPLACE "tbname" with PROJ using correct syntax (ie. #{PROJ} )
# TBFIXME CRUS_BUILDTOOLS libdir = "#{ENV['WORK']}/DesignLibs/ScriptLib/Generic/crus_buildtools"
# TBFIXME CRUS_BUILDTOOLS $LOAD_PATH.unshift(libdir) unless $LOAD_PATH.include?(libdir)
# TBFIXME CRUS_BUILDTOOLS require 'crus_buildtools'
require 'rake/clean'
require 'yaml'
require 'timeout'
require 'open3'
#Rake.application.options.trace = true

def ruby3?
  ruby_vers = RUBY_VERSION.split('.').map(&:to_i)
  (ruby_vers <=> [3,0,0]) >= 1
end

# Load a YAML file safely in both RH7 and RH8
def yaml_load_file(file)
  if ruby3?
    YAML.unsafe_load_file(file)
  else
    YAML.load_file(file)
  end
end

#Rake.application.options.trace = true

$stdout.sync = true   # Set STDOUT to unbuffered mode
$stderr.sync = true   # Set STDERR to unbuffered mode

#############
# CONSTANTS #
#############

# Project environment variables:
PROJ    = ENV['PROJ']
WORK    = ENV['WORK']
DEMO  = ENV['DEMO']
VARIANT = ENV['VARIANT']
# Command-line set environment variables:
NO_LSF = true
TIMESTAMP = ENV['TIMESTAMP'] # Timestamp for IPX files in publish.
PUBLISH_EDITION = ENV['PUBLISH_EDITION'] # The publish edition we're generating for, if in post-publish
DIFF      = ENV.fetch('DIFFMODE', false) # DIFF mode for generated files.
PROGRESS = ENV.fetch('PROGRESS', false)
POST_PUBLISH = ENV.fetch('POST_PUBLISH', false)
SMOKE = ENV.fetch('SMOKE', false)
PREVIEW = ENV.fetch('PREVIEW', false)
DEBUG = ENV.fetch('DEBUG', false)
USE_IPX3 = ENV.fetch('USE_IPX3', false)

# Major directories:
DEPLOY      = "#{DEMO}/verification/deploy"

# UK build constants:
MAX_THREADS   = 3
LOG_DIR       = "#{WORK}/build_logs/"
GENFILES_LIST = "#{WORK}/setup/cis/generated_files.txt"

# Load the IPX filenames from the setup YAML:
IPX_YAML          = yaml_load_file("#{WORK}/setup/ipx/ipx.yml")

# IPX Constants:
IPX_DESIGN_FILE = "#{DEMO}/ipx/demo.regs.yml"
# 2023_07_31, -cdemarco (see NOTE_on_ipx3)
IPX3_BIN_DIR = "/tools/common/sw/ipx/3.54.0/bin"

# DV Reg Constants
DV_BLOCK_TEMPLATE   = "#{DEMO}/templates/template_each_instance.rb"
DV_CFG_ITEM_ERB     = "#{DEMO}/templates/cfg_item_base.sv.erb"
DV_CFG_ITEM_DIR     = "#{DEMO}/sequences/cfg_items/generated"
DV_REG_GEN_DIR      = "#{DEMO}/uvm/generated"
DV_REG_CLASS_ERB    = "#{DEMO}/templates/reg_classes_pkg.sv.erb"
DV_REG_STRUCT_ERB   = "#{DEMO}/templates/reg_structs_pkg.sv.erb"
DV_REG_ISR_ERB      = "#{DEPLOY}/templates/interrupt_builder.sv.erb"
CPMAP_TEMPLATE      = "#{DEMO}/templates/cpmap_verif.txt.erb"
DEBUG_TEMPLATE       = "#{DEMO}/templates/ipx_debug.txt.erb"

# TB Lint
BASIC_RULESET = "#{WORK}/Utilities/DVT/Verissimo_rules/cirrus_basic_custom_ruleset.xml"
EXT_RULESET   = "#{WORK}/Utilities/DVT/Verissimo_rules/cirrus_basic_custom_ruleset_ext.xml"
STYLE_RULESET = "#{WORK}/Utilities/DVT/Verissimo_rules/cirrus_basic_custom_ruleset_style.xml"
VIP_RULESET   = "#{WORK}/Utilities/DVT/Verissimo_rules/vip_ruleset.xml"
PROJ_RULESET  = "#{DEMO}/tools/verissimo/ruleset.xml"

# Load the IPX filenames from the setup YAML:
# TBFIXME ADD SETUP/IPX DIRECTORY IPX_YAML          = YAML.load_file("#{WORK}/setup/ipx/ipx.yml")
# TBFIXME ADD SETUP/IPX DIRECTORY IPX_DESIGN_FILE   = IPX_YAML['design_yml']
# TBFIXME ADD SETUP/IPX DIRECTORY IPX_SYSTEMS_FILES = "#{IPX_YAML['systems_map']} #{IPX_YAML['systems_desc']}"

# Ensure we're running from the WORK root:
Dir.chdir(WORK)

###########
# IPX UVM #
###########

desc 'Generate the UVM register package'
multitask :uvm do
  ipxgen "uvm --variant design --unique_name_lookup --use_create --uvm_reg_block_class cuvm_reg_block --uvm_reg_class cuvm_reg --backdoor --header #{DEMO}/tb/registers/demo_uvm_reg_header.svh --directory #{DV_REG_GEN_DIR}" , true
end

#########################
# Verif Generated Files #
#########################

multitask :dv_base_cfg_items do
  require 'climate_control'
  ClimateControl.modify(USE_REG_CLASSES: "Y", PROJ_ALT: 'demo') do
    ipxgen "erb -t #{DV_CFG_ITEM_ERB} --each-instance --variant design --directory #{DV_CFG_ITEM_DIR} --prefix demo", true
  end
end

multitask :dv_cfg_items do
  require 'climate_control'
  pythonpath = "#{WORK}/bin/stitcher_lib"
  if ENV.has_key?('PYTHONPATH_BACKUP')
    pythonpath = ENV['PYTHONPATH_BACKUP']
  end
  if ENV.has_key?('PYTHONPATH') and ENV['PYTHONPATH'] != ''
    pythonpath = "#{ENV['PYTHONPATH']}:#{pythonpath}"
  end
  ClimateControl.modify(PYTHONPATH: pythonpath, PROJ_ALT: 'demo') do
    # Jenkins has problems corrupting PYTHONPATH, so reset it here
    cmd = "generate_cfg_items.py -D -variant design -tb demo -no_config_vseqs -create_block_vseqs #{IPX_DESIGN_FILE}"
    cmd += ' -diff' if DIFF
    sh cmd
  end
end

multitask :dv_reg_classes do
  require 'climate_control'
  ClimateControl.modify(PROJ: 'demo') do
  ipxgen "erb -t #{DV_REG_CLASS_ERB} --each-instance --variant design --directory #{DV_REG_GEN_DIR}/reg_classes --prefix demo", true
    end
end

multitask :dv_reg_structs do
  ipxgen "erb -t #{DV_REG_STRUCT_ERB} --each-instance --variant design --directory #{DV_REG_GEN_DIR}/reg_structs --prefix demo", true
end

multitask :dv_reg_structs_install do
  require 'climate_control'
  pythonpath = "#{WORK}/bin/stitcher_lib"
  if ENV.has_key?('PYTHONPATH_BACKUP')
    pythonpath = ENV['PYTHONPATH_BACKUP']
  end
  if ENV.has_key?('PYTHONPATH') and ENV['PYTHONPATH'] != ''
    pythonpath = "#{ENV['PYTHONPATH']}:#{pythonpath}"
  end
  ClimateControl.modify(PYTHONPATH: pythonpath, PROJ_ALT: 'demo') do
    # Jenkins has problems corrupting PYTHONPATH, so reset it here
    cmd = "generate_cfg_items.py -D -tb demo -use_reg_structs -no_config_vseqs #{IPX_DESIGN_FILE}"
    cmd += ' -diff' if DIFF
    sh cmd
  end
end

multitask :dv_reg_cov do
  require 'climate_control'
  ClimateControl.modify(USE_REG_CLASSES: "Y", PROJ_ALT: 'demo') do
    cmd = "generate_reg_cov.py -D -tbname demo -skip regshaustive #{IPX_DESIGN_FILE} -collateral"
    cmd += ' -diff' if DIFF
    sh cmd
  end
end

multitask :dv_reg_isr do
  cmd = "generate_irq_pkg.py -reg_model chip_soundwire_apb_reg_block -keep chip_i2c_isr_builder.sv"
  cmd += ' -diff' if DIFF
  cmd += " irq1 irq2"
  sh cmd
end

task :cpmap do
  ipxgen "erb -t #{CPMAP_TEMPLATE} --variant design --output #{DEMO}/verification/generated/cpmap_verif.txt --prefix demo", false
end

task :ipx_debug do
  ipxgen "erb -t #{DEBUG_TEMPLATE} --variant design --output ipx_dump.txt", false
end

multitask :dv_reg_wrapup do
end

multitask :dv_reg_if do
  cmd = "generate_reg_blk_if.py -D -tbname demo #{IPX_DESIGN_FILE} -collateral"
  cmd += ' -diff' if DIFF
  sh cmd
end

# Generate UVM TB sequence items
desc 'Generate the custom verification reg-config items'
multitask dv_regs: %i[dv_base_cfg_items dv_cfg_items dv_reg_classes] do
  Rake::Task[:dv_reg_wrapup].invoke
  sh "cd #{WORK}; p4 revert -a ..."
  puts "\nDV Register Collateral generation complete\n"
end

# verilog-AUTOS (Veripool Verilog-Mode)
desc 'Updates the search paths via BOM to any source files referenced by the Verilog-Mode LISP macro expansions.'
multitask :dv_update_va_paths do
  cmd = "#{DEMO}/tools/verilog_autos/verilog_autos.pl --update_paths"
  sh cmd
end

################################
# Verification UNR Constraints #
################################

EXCLUDE_UNR = %w[
# TBFIXME LEFT HERE FOR REFERENCE  digtop.regs.yml
]

desc 'Generate the verification UNR-constraints for register RTL'
multitask :unr_constraints => :get_ipx_design_files do
  ip_files = ipx_design_files.values.reject do |file|
    EXCLUDE_UNR.include?(File.basename(file))
  end
  # Create rake tasks for each one:
  ip_files.each do |source|
    name = File.basename(source, '.*')
    unr_file = "#{DEMO}/unr_constraint/generated/unr_constraint_#{name}_regs.csv"
    file unr_file => source do
      ipxgen3 "#{source} #{DEMO}/templates/unr_constraint.csv.erb --out #{unr_file}", true
    end
    multitask unr_files: unr_file
  end
  # Call the multitask to execute them in parallel:
  Rake::Task[:unr_files].invoke
end

#################
# Register HTML #
#################

desc 'Generate the register HTML'
multitask :html do
  if ("#{USE_IPX3}".downcase=="true")
    puts "Generating HTML in the IPX/3 format"
    ipxgen3 "html #{IPX_DESIGN_FILE} --no_threads", false
  else
    puts "Generating HTML in the IPX/4 format"
    ipxgen "html #{IPX_DESIGN_FILE}", false
  end
end

##################
# HELPER METHODS #
##################

def print_failure
  puts '###############'
  puts '# RAKE FAILED #'
  puts '###############'
end

desc 'Build all default formats'
task :default do
  # Manually invoke the tasks so that we can catch any error:
  begin
    Rake::Task[:run_default].invoke
  rescue Exception => e
    print_failure
    raise e
  end
end

desc 'Build the register-related collateral'
task :regs do
  begin
    Rake::Task[:default_regs].invoke
  rescue Exception => e
    print_failure
    raise e
  end
end

# Task to print a pass message:
task :print_pass do
  puts '###############'
  puts '# RAKE PASSED #'
  puts '###############'
end
# Setup Rake to run "print_pass" after everything else, on any task run:
Rake.application.top_level_tasks << :print_pass

# Helper method to add default arguments to every ipxgen command:
def ipxgen(opts, p4)
  cmd = NO_LSF ? '' : 'bsub -I '
  cmd += "ipx gen #{opts}"
  cmd += " --timestamp \"#{TIMESTAMP}\"" unless TIMESTAMP.nil?
  cmd += " --edition \"#{PUBLISH_EDITION}\"" unless PUBLISH_EDITION.nil?
  if DIFF
    # If it's not checked in, only check whether it CAN generate:
    cmd += p4 ? ' --diff' : ' -n'
  elsif p4
    cmd += ' --add'
  end
  sh cmd
end

# 2023_07_31, -cdemarco (see NOTE_on_ipx3)
# Helper method to add default arguments to every IPXGEN command:
def ipxgen3(opts, p4)
  puts "ERROR: ipxgen3 not implemented. Contact methodology..."
  # cmd = NO_LSF ? '' : 'bsub -I '
  # cmd += "#{IPX3_BIN_DIR}/ipxgen --overwrite #{opts}"
  # cmd += " --timestamp \"#{TIMESTAMP}\"" unless TIMESTAMP.nil?
  # if DIFF
  #   # If it's not checked in, only check whether it CAN generate:
  #   cmd += p4 ? ' --diff' : ' -n'
  # end
  # sh cmd
end

# Helper method to add default arguments to every IPXMERGE command:
def ipxmerge3(opts, p4)
  cmd = NO_LSF ? '' : 'bsub -I '
  cmd += "#{IPX3_BIN_DIR}/ipxmerge --overwrite #{opts}"
  cmd += " --timestamp \"#{TIMESTAMP}\"" unless TIMESTAMP.nil?
  if DIFF
    # If it's not checked in, only check whether it generates without errors:
    cmd += p4 ? ' --diff' : ' -n'
  end
  sh cmd
end

# Gets the list of input design files:
task :get_ipx_design_files do
  cmd = "#{IPX3_BIN_DIR}/ipxgen --hierarchy #{IPX_DESIGN_FILE}"
  puts cmd
  files = `#{cmd}`
  abort unless $?.exitstatus.zero?
  ipx_design_files = {}
  files.split("\n").uniq.each do |line|
    next unless line =~ /(\S+)\s*=>\s*(\w+)/
    unit = $2
    file = $1
    ipx_design_files[unit] = file
  end
end

#####################
# Verissimo TB-Lint #
#####################
# dispatching task with exception catcher
desc 'Run AMIQ Verissimo TB-lint on DV files'
task :tb_lint do
  # Manually invoke tb_lint so that we can catch any error:
  begin
    Rake::Task[:run_tb_lint].invoke
  rescue RuntimeError => e
    published_edition = ENV['_EDITION']
    if (published_edition == nil)  #----- meaning tb_lint was run manually, rather then from CIS-post_publish
      print_failure
      raise e
    end
  end
end

#####################
# Verissimo TB-Lint #
#####################
task :run_tb_lint do
  rundir=ENV['RUNDIR']
  rundir_opts = (rundir != nil)? "-r #{rundir}": ""
  #rundir_opts = (rundir != nil)? "-r /sims/dv_dev_tb/results/cdemarco/trunk1/run12 --path #{rundir}": ""

  published_edition = ENV['_EDITION']
  edition_opts = (published_edition != nil)? "-e #{published_edition} --post_publish": ""

  ruleset_opts  = "--ruleset #{BASIC_RULESET} #{PROJ_RULESET}"
  RULES = ENV.fetch('RULES', '')
  ruleset_opts += RULES.include?("ext")? " #{EXT_RULESET}": ""
  ruleset_opts += RULES.include?("style")? " #{STYLE_RULESET}": ""
  ruleset_opts += RULES.include?("vip")? " #{VIP_RULESET}": ""

  run_from = "--rake"
  run_from += "#{SMOKE}"=="true" ? " --smoke": ""
  run_from += "#{POST_PUBLISH}"=="true" ? " --post_publish": ""
  run_from += "#{PROGRESS}"=="true" ? " --progress": ""

  preview_opts = "#{PREVIEW}"=="true" ? "-n" : ""
  debug_opts = "#{DEBUG}"=="true" ? "--debug" : ""
  cmd = "#{DEMO}/tools/verissimo/bin/run_tb_lint.py #{rundir_opts} #{edition_opts} #{ruleset_opts} #{run_from} #{debug_opts} #{preview_opts}"
  puts "cmd=#{cmd}"
  sh cmd
end

# ----------------------------------------
# 2023_07_31, -cdemarco (NOTE_on_ipx3)
# ----------------------------------------
# The DevTB are is being updated from ipx/3.54.0 to ipx/4.20.1 to accommodate rework
# in the way WO/one_to_pulse reg-fields are handled.
# The IPX/3 usage allows some of the targets to remain on ipx/3, while the Rakefile
# is progressively converted over to ipx/4 fully. ERB templates and IPX usage are
# being updated to the ipx/4 standard one by one.
