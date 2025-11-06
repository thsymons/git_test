#!/tools/site/common/bin/perl

use Getopt::Long qw(:config no_ignore_case);
use Data::Dumper;
use Carp;
use List::MoreUtils qw(uniq);
use Capture::Tiny ':all';

#-------------------------------------------------------------------------------------------
sub die_with_stacktrace{
  my $args=shift;
  my $msg=(defined $args->{msg})?$args->{msg}:"";

  printf("\nERROR: %s\n\n", $msg) if ($msg=~m/\S/);
  croak;
  }

#-------------------------------------------------------------------------------------------
sub read_lines_from_file{
  my $args=shift;
  my $filename=(defined $args->{filename})?$args->{filename}:"";
  my $lines=(defined $args->{lines})?$args->{lines}:[];
  my $filter_regex=(defined $args->{filter_regex})?$args->{filter_regex}:"";
  my $filter_comments=(defined $args->{filter_comments})?$args->{filter_comments}:0;
  my $trim_whitespace=(defined $args->{trim_whitespace})?$args->{trim_whitespace}:0;
  my $filter_blank_lines=(defined $args->{filter_blank_lines})?$args->{filter_blank_lines}:0;
  my $append=(defined $args->{append})?$args->{append}:0;
  my $prepend=(defined $args->{prepend})?$args->{prepend}:0;
  my $uniq=(defined $args->{uniq})?$args->{uniq}:0;

  my $cmd;
  my $line;
  my @read_lines=();

  $filter_regex='^#|(\/\/)' if ($filter_comments);

  #printf("read_lines_from_file> filename=%s\n", $filename);
  if ($filename=~m/\S/) {
    if (!(-r $filename)) {
      printf("\n\nERROR: cannot read $filename\n");
      die();
      }

    $cmd="cat $filename";
    #printf("%s\n", $cmd);

    @read_lines=`$cmd`;
    map {chomp} @read_lines;
    #printf("read_lines_from_file> read_lines:\n%s\n", Dumper(\@read_lines));

    @read_lines=map {/$filter_regex/?():$_} @read_lines if ($filter_regex=~m/\S/);

    @read_lines=map {/\S/?$_:()} @read_lines if ($filter_blank_lines);

    map {$_=~s/^\s+//; $_=~s/\s+$//;} @read_lines if ($trim_whitespace);
    }

  #printf("read_lines_from_file> read_lines:\n%s\n", Dumper(\@read_lines));
  if (scalar(@read_lines)>0) {
    @{$lines}=(@read_lines, @{$lines}) if ($prepend);
    @{$lines}=(@{$lines}, @read_lines) if ($append);
    @{$lines}=@read_lines unless ($prepend || $append);
    @{$lines}=uniq(@{$lines}) if ($uniq);
    #printf("read_lines_from_file> lines:\n%s\n", Dumper($lines));
    }
  }

#-------------------------------------------------------------------------------------------
sub write_lines_to_file{
  my $args=shift;
  my $lines=(defined $args->{lines})?$args->{lines}:[];
  my $text=(defined $args->{text})?$args->{text}:"";
  my $filename=(defined $args->{filename})?$args->{filename}:"";
  my $append=(defined $args->{append})?$args->{append}:0;
  my $prepend=(defined $args->{prepend})?$args->{prepend}:0;

  my $do_write_file=0;
  my $mode;
  my $cmd;

  if ($filename=~m/\S/) {
    if ( ((-e $filename) && (-w $filename)) || (!(-e $filename)) ) {
      $do_write_file=1;
      }
    }

  # default text suitable for STDOUT and appended or newly-written files
  # prepend requires of recomputation of this text (assuming do_write_file==1)
  if ($text!~m/\S/) {
    $text=join("\n", @{$lines});
    $text.="\n";
    }

  if ($do_write_file) {
    if ($prepend) {
      $cmd="cat $filename";
      $text.=`$cmd`;
      $mode=">"; # newly-written file
      }
    else {
      $mode=$append?">>":">";
      }
    open (OUTFILE, "$mode", "$filename");
    print OUTFILE $text;
    close (OUTFILE);
    }
  else {
    printf("%s\n", $text);
    }
  }

#-------------------------------------------------------------------------------------------
sub get_verilog_autos_dir{
  my $args=shift;

  my $verilog_autos_dir="";

  my $DEMO=(defined $ENV{DEMO})? $ENV{DEMO}: "";
  my $JOBMAN_PROJ_FLOW_PATH=(defined $ENV{JOBMAN_PROJ_FLOW_PATH})? $ENV{JOBMAN_PROJ_FLOW_PATH}: "";
  my $VERILOG_AUTOS_HOME=(defined $ENV{VERILOG_AUTOS_HOME})? $ENV{VERILOG_AUTOS_HOME}: "";

  $verilog_autos_dir="$VERILOG_AUTOS_HOME"                  if ($verilog_autos_dir eq "") and (-r "$VERILOG_AUTOS_HOME");
  $verilog_autos_dir="$JOBMAN_PROJ_FLOW_PATH/verilog_autos" if ($verilog_autos_dir eq "") and (-r "$JOBMAN_PROJ_FLOW_PATH/verilog_autos");
  $verilog_autos_dir="$DEMO/tools/verilog_autos"          if ($verilog_autos_dir eq "") and (-r "$DEMO/tools/verilog_autos");

  die_with_stacktrace({msg=>"verilog_autos path $verilog_autos_dir is not readable"}) unless (-r $verilog_autos_dir);
  return $verilog_autos_dir;
  }

#-------------------------------------------------------------------------------------------
sub get_paths_from_bom{
  my $args=shift;
  my $paths=(defined $args->{paths})?$args->{paths}:[];

  my $PROJ="";
  $PROJ=$ENV{PROJ} if (defined $ENV{PROJ});

  my @lines=();
  my $cmd;
  $cmd="bom $PROJ -c compile";
  push(@lines, `$cmd`);
  $cmd="bom $PROJ/verification -c compile_uvmtb";
  push(@lines, `$cmd`);
  map {chomp} @lines;

  #my $filename="input.txt";
  #read_lines_from_file({filename=>$filename, lines=>\@lines, filter_comments=>1, filter_blank_lines=>1, trim_whitespace=>1});
  #printf("lines=%s\n", Dumper(\@lines));

  my @paths=();
  my @tokens=();
  my $href_seen={};
  foreach my $line(@lines) {
    @tokens=split(/\s+/, $line);
    foreach my $token(@tokens) {
      if ($token=~m/\//) {
        my $path=$1 if ($token=~m/(.*)\//);
        push(@paths, $path) if ((-r $path) and (!(defined $href_seen->{$path})));
        $href_seen->{$path}=1;
        }
      }
    }
  #printf("paths=%s\n", Dumper(\@paths));
  @{$paths}=@paths;
  }

#-------------------------------------------------------------------------------------------
sub get_random_filename{
my $args=shift;
my $prefix=(defined $args->{prefix})?$args->{prefix}:"";
my $absolute_path=(defined $args->{absolute_path})?$args->{absolute_path}:0;

$prefix="temp" if ($prefix!~m/\S/);
my $suffix=`date '+%Y_%m_%d_%H_%M_%S_%N'`;
my $rand_num=rand;
my $pwd=$ENV{PWD};

chomp($suffix);
$rand_num=$1 if ($rand_num=~m/(\d{10})/);
my $filename=$prefix."_".$suffix."_".$rand_num.".txt";
$filename=$pwd."/".$filename if ($absolute_path);

return $filename;
}

#-------------------------------------------------------------------------------------------
sub build_verilog_library_directories{
  my $args=shift;
  my $paths=(defined $args->{paths})?$args->{paths}:[];
  my $filename=(defined $args->{filename})?$args->{filename}:"";

  my @lines=();

  my $text=<<DELIM
; This file is auto-generated by verilog_auto.pl using calls to BOM to obtain
; needed paths to RTL and DV source files. Any hand-editted configuration should
; be added to the config.el file rather than here.

DELIM
;
  chomp($text);
  push(@lines, $text);
  push(@lines, "(add-to-list 'verilog-library-directories \".\")");
  foreach my $path(@{$paths}) {
    my $line="(add-to-list 'verilog-library-directories \"$path\")";
    push(@lines, $line);
    }
  #printf("lines=%s\n", Dumper(\@lines));

  #printf("build_verilog_library_directories> filename=%s\n", $filename);
  write_lines_to_file({filename=>$filename, lines=>\@lines});
  }
#-------------------------------------------------------------------------------------------
sub update_paths_el_file{
  my $args=shift;
  my $filename=(defined $args->{filename})?$args->{filename}:"";

  my @paths=();
  get_paths_from_bom({paths=>\@paths});
  build_verilog_library_directories({paths=>\@paths, filename=>$filename});
  printf("\nupdated paths file $filename\n\n");
  }

#-------------------------------------------------------------------------------------------
sub print_help{
  my $text;
  my $script_name;

  $script_name=$0;
  $script_name=$1 if ($script_name=~m/([^\/]+)$/);

  $text=<<HELP

USAGE:

   $script_name -i input1.sv ... -i inputN.sv [options]
     OR
   $script_name -F filelist.txt [options]
     OR
   cat input.sv | $script_name [options] >! output.sv (for stream-filtering inside editors)

OPTIONS:

   -i,--input:
      systemverilog input files with LISP markup to be evaluated

   -F,--filelist:
      list of input files to process

   -d,--delete:
      invokes delete via verilog-batch-delete-auto LISP function to collapse the
      source code. This collapse leaves the embedded macros in place, but removes
      their SystemVerilog expansion.

   -f,--function <LISP-function>
      runs a user-specified LISP function from the verilog-mode.el file
      (default: verilog-batch-auto)

   -u,--update_paths:
      calls BOM on the design and TB to recompute the paths.el file used to provide
      the search paths needed to to resolve the references to the source files.

   -D,--debug:
      enable debug prints

   -n,--preview:
      dryrun, doesn't modify the source files, but does print the emacs command
      which would be issued.

   -h,--help:
      usage help
HELP
;

  print($text);
  exit(1);
  }

#-------------------------------------------------------------------------------------------
my @filenames=();
my $filelist="";
my $function_to_call="";
my $user_function="";
my $delete_autos=0;
my $update_paths=0;
my $debug=0;
my $verbose=1;
my $dryrun=0;
my $help=0;
my $emacs;

my $num_args=scalar(@ARGV); # before GetOptions starts pruning the ARGV array
GetOptions(
   "input|i=s@" => \@filenames,
   "filelist|F=s" => \$filelist,
   "delete|d" => \$delete_autos,
   "function|f=s" => \$user_function,
   "update_paths|u" => \$update_paths,
   "debug|D" => \$debug,
   "preview|n" => \$dryrun,
   "help|h" => \$help);

# assume that any remaining options not starting with hyphen and which exists must be
# filenames not passed in using the -i input.sv option format
foreach my $argv(@ARGV) {
  push(@filenames, $argv) if ((-r $argv) and ($argv!~m/^\-/))
  }
read_lines_from_file({filename=>$filelist, lines=>\@filenames, append=>1, uniq=>1, filter_comments=>1, filter_blank_lines=>1, trim_whitespace=>1});
@filenames=map {(-r $_)?$_:()} @filenames;

my $stdin_available=0;
$stdin_available=1 if (-p STDIN); # works for piping STDIN from the cmd-line
$stdin_available=1 if (!(-t STDIN)); # needed for GVIM to recognize the buffer as STDIN

my $no_stdin = (!$stdin_available);
my $no_args = ($num_args==0);
$help=1 if ($no_args && $no_stdin);
print_help() if $help;

$verbose=0 if ($stdin_available);

my $run_autos=((scalar(@filenames)>0) || $stdin_available);

my $verilog_autos_dir=get_verilog_autos_dir();

my $verilog_mode_file="$verilog_autos_dir/verilog-mode-2020.08.20.el"; #default assignment
$verilog_mode_file="$verilog_autos_dir/".$ENV{VERILOG_AUTOS_MODE_FILE} if (defined $ENV{VERILOG_AUTOS_MODE_FILE});
printf("verilog_mode_file=%s\n", $verilog_mode_file) if ($debug);

my $paths_el_file="$verilog_autos_dir/paths.el";
$paths_el_file=$ENV{VERILOG_AUTOS_PATHS_FILE} if (defined $ENV{VERILOG_AUTOS_PATHS_FILE});
printf("paths_el_file=%s\n", $paths_el_file) if ($debug);

my $config_el_file="$verilog_autos_dir/config.el";
$config_el_file=$ENV{VERILOG_AUTO_CONFIG_FILE} if (defined $ENV{VERILOG_AUTO_CONFIG_FILE});
printf("config_el_file=%s\n", $config_el_file) if ($debug);

#---------------------
$update_paths=1 if (!(-r $paths_el_file));
if ($update_paths) {
  update_paths_el_file({filename=>$paths_el_file});
  }

#---------------------
if ($run_autos) {
  $function_to_call="verilog-batch-auto"; # by default
  $function_to_call="verilog-batch-delete-auto" if ($delete_autos);
  $function_to_call=$user_function if ($user_function=~m/\S/);

  my $cmd;
  my $filename;
  my $stdin_tempfile="";

  if ($stdin_available) {
    $stdin_tempfile="/tmp/".get_random_filename({prefix=>"stdin_"});
    printf("stdin_tempfile=%s\n", $stdin_tempfile) if ($debug);
    write_lines_to_file({filename=>$stdin_tempfile, lines=>[map {chomp; $_} (<STDIN>)] });
    push(@filenames, $stdin_tempfile);
    }

  printf("filenames:\n%s\n", Dumper(\@filenames)) if ($debug);
  printf("%s\n", $function_to_call) if ($debug);

  if (scalar(@filenames)==0) {
    die_with_stacktrace({msg=>"No files have been specified, which are also exist and are readable"});
    }

  $emacs="/usr/bin/emacs";

  die_with_stacktrace({msg=>"$emacs is not found"}) unless (-r $emacs);

  die_with_stacktrace({msg=>"LISP file $verilog_mode_file is not readable"}) unless (-r $verilog_mode_file);

  foreach $filename(@filenames) {
     $cmd="cp -a $filename $filename.bak";
     printf("$cmd\n") if ($verbose || $debug);
     system($cmd) unless $dryrun;

     $cmd="$emacs --load $verilog_mode_file --load $paths_el_file";
     $cmd.=" --load $config_el_file" if (-r $config_el_file);
     $cmd.=" --batch $filename -funcall $function_to_call";
     printf("$cmd\n") if ($verbose || $debug);
     #system($cmd) unless $dryrun;
     my ($stdout, $stderr, @results)=capture(sub {system($cmd);}) unless $dryrun;
     printf("stdout=%s\n", $stdout) if (!$stdin_available || $debug);
     printf("stderr=%s\n", $stderr) if (!$stdin_available || $debug);
     }

  if ($stdin_available) {
    my $cmd="cat $stdin_tempfile";
    my $text=`$cmd`;
    system("/bin/rm -f $stdin_tempfile*");
    print($text);
    }
  }
