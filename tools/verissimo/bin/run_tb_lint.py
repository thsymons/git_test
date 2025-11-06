#!/tools/common/sw/kitchen/1.1.9/venv_py37/bin/python37

import math
from math import pi
import sys
import argparse
import pprint
import re
import os
import multiprocessing
import datetime
import pathlib
import select
import subprocess, shlex
import logging
import xml.etree.ElementTree as ET

lib, script = os.path.split(os.path.realpath(__file__))

import yaml

#-------------------------------------------------------------------------------------------
class Shell(object):
  def __init__(self, dryrun=False):
    self._popen = None
    self.pid = None
    self.returncode = 0
    self.stat = 0 # alias for returncode
    self.stdout = None
    self.stderr = None
    self.dryrun = dryrun

  def error(*msglines):
    for msg in msglines:
      print('****** Error:', msg)
    traceback.print_stack()
    sys.exit(1)

  # Does not support |& in command
  # To redirect to a file, use 'tee_pipe.sh filename command'
  # This also properly returns the exit code from command
  # exit=True -> exits immediately after cmd issued
  # By default, script will exit on non-zero return code
  # Set exit_on_fail=False to disable this behaviour
  # =True -> exits with error if cmd returns non-zero exit code
  # write_file gives file to write stdout into
  # access for write file can be 'w', 'r', 'a', 'wb', etc.  Defaults to 'w'
  # FIXME: not setup correctly to read very large output - will store all output in memory and complete command before returning
  def run(self, cmd, quiet=False, read=False, verbose=True, stripblanks=False, always=False, exit=False, write_file=None, access='w', exit_on_fail=True, error_msg=True, cwd=None):
    if not quiet or self.dryrun:
      print(cmd)
    if not self.dryrun or always:
      if write_file is not None:
        with open(write_file, access) as target_file:
          self._popen = subprocess.Popen(shlex.split(cmd),stdout=target_file ,stderr=subprocess.PIPE, cwd=cwd)
      else:
        self._popen = subprocess.Popen(shlex.split(cmd),stdout=subprocess.PIPE ,stderr=subprocess.PIPE, cwd=cwd)
      if exit: sys.exit(0)
      self.pid = self._popen.pid
      self.stdout, self.stderr = self._popen.communicate()
      self.returncode = 0
      if self._popen.returncode is not None:
        self.returncode = self._popen.returncode
      self.stat = self.returncode
      if verbose:
        if not read:
          if self.stdout:
            for line in self.get_stdout():
              if not stripblanks or line != '':
                print(line)
            sys.stdout.flush()
        if self.stderr:
          for line in self.get_stderr():
            if not stripblanks or line != '':
              print(line)
          sys.stdout.flush()
      if exit_on_fail and self.returncode != 0:
        self.error(error_msg, 'Shell returncode=%d, aborted while executing: %s' % (self.returncode, cmd))
      return self.returncode
    else:
      return 0

  def has_stdout(self):
    return True if self.stdout else False

  def get_stdout(self):
    return self.stdout.decode().split('\n')

  def has_stderr(self):
    return True if self.stderr else False

  def get_stderr(self):
    return self.stderr.decode().split('\n')

#-------------------------------------------------------------------------------------------
def read_lines_from_file(filename, lines=[], append=False, debug=False):
  text=""
  readable=os.access(filename, os.R_OK)
  if (readable):
    with (open(filename, mode="r", encoding="utf-8")) as f:
      text=f.read().rstrip()
      if append:
        lines+=text.split("\n")
      else:
        lines[:]=text.split("\n")
      #lines[:]=list(map(lambda x: x.rstrip(), f.readlines()))
  elif debug:
    print("read_lines_from_file> filename=%s is not readable" % filename)
  if debug:
    print("read_lines_from_file> text=\n%s" % text)
  return text

#-------------------------------------------------------------------------------------------
def write_lines_to_file(filename="", lines=[], text="", append=False):
  if (len(lines)>0):
    text+= "\n".join(lines)+"\n"
  if (filename==""):
    print(text, end="")
  else:
    mo = re.search(r'(.+)/(.+)', filename)
    if mo:
      dir=mo.group(1)
      os.makedirs(dir, exist_ok=True)
      print('dir=%s' % dir)
    print('filename=%s' % filename)
    mode="a" if append else "w"
    with (open(filename, mode=mode, encoding="utf-8")) as f:
      f.write(text)

#------------------------------------------------------------------------------------------
def get_dated_dir(path_prefix):
  date=str(datetime.datetime.now())
  date=re.sub(r'-|:|\.|\s+', '_', date)

  new_path=f'{path_prefix}/{date}'
  return new_path

#------------------------------------------------------------------------------------------
def create_path(new_path):
  if not os.path.exists(new_path):
    pathlib.Path(new_path).mkdir(parents=True, exist_ok=True)

#------------------------------------------------------------------------------------------
def merge_rulesets(input_filenames, output_filename, logger, debug=False):

  logger.debug("enter")
  for i,filename in enumerate(input_filenames):
    logger.debug("input_filenames[%0d]=%s" % (i, filename))
  logger.debug("output_filename=%s" % output_filename)

  lines=[]
  read_lines_from_file(input_filenames[0], lines)

  header_lines=[]
  for line in lines:
    if (re.search(r'\<category(\s|\>)', line)):
      break
    else:
      header_lines.append(line)

  output_lines = header_lines
  logger.debug("\n".join(header_lines))

  for filename in input_filenames:
    tree = ET.parse(filename)
    root = tree.getroot()
    tag = root.find('category')
    text = ET.tostring(tag, encoding='utf-8').decode('utf-8')
    text = "  "+text
    output_lines.append(text.rstrip("\n"))
    logger.debug(text)

  output_lines.append('</ruleset>')
  text="\n".join(output_lines)
  #logger.debug(text)

  write_lines_to_file(filename=output_filename, text=text)

#------------------------------------------------------------------------------------------
def send_email(to_address, subject="", from_address="", text="", lines=[], format="text", preview=False, logger=None):
  filename="temp_mail.txt"

  if (format=="text"):
    write_lines_to_file(filename, lines, text)

    cmd="/bin/mail"
    if from_address:
      cmd += f' -r {from_address}'
    if subject:
      cmd += f' -s {subject}'
    cmd += f' {to_address} < {filename}'

    if preview:
      logger.debug("cmd=%s" % cmd)
    else:
      os.system(cmd)

  elif (format=="html"):
    to_address = re.sub('\@.*$', '', to_address) # sendmail wants the @domain removed
    from_address = re.sub('\@.*$', '', from_address)

    text_in=text;
    text=""
    text += f'To: {to_address}'+"\n"
    if from_address:
     text += f'From: {from_address}'+"\n"
    if subject:
      text += f'Subject: {subject}'+"\n"
    text+='Content-Type: text/html; charset=ISO-8859-1'+"\n"
    text+=text_in

    write_lines_to_file(filename, lines, text)

    cmd=f'/usr/sbin/sendmail -t < {filename}'
    if preview:
      logger.debug("cmd=%s" % cmd)
    else:
      os.system(cmd)

  cmd=f'/bin/rm -rf {filename}'
  if not preview:
    os.system(cmd)

#------------------------------------------------------------------------------------------
def get_current_edition():
  work = os.environ["WORK"] if ("WORK" in os.environ) else ''
  cmd=f'c4 myedition'
  text=''
  edition=0
  sh=Shell()
  sh.run(cmd, always=True, exit_on_fail=False, cwd=work)
  if sh.has_stdout():
    lines=sh.get_stdout()
    text="\n".join(lines).rstrip()
    m=re.search(r'edition\s+([0-9]+)', text)
    if m:
      edition=m.group(1)
  return edition

#------------------------------------------------------------------------------------------
def is_log_passing(filename):
  result=False

  readable=os.access(filename, os.R_OK)

  lines=[]
  if (readable):
    with (open(filename, mode="r", encoding="utf-8")) as f:
      text=f.read().rstrip()
      lines=text.split("\n")

      for line in lines:
        mo=re.search(r'LINT PASSED', line)
        if mo:
          result=True
          break;

  return result

#------------------------------------------------------------------------------------------
# TRUE, if set with no value.
# But, FALSE if set with the following values...otherwise, TRUE for all other values.
def get_boolean_env_var(env_var):
  result = env_var in os.environ
  if result:
    value=os.environ.get(env_var, False).upper()
    if value in ['0', 'N', 'NO', 'FALSE']:
      result = False
  return result

#------------------------------------------------------------------------------------------
def annotate_pass_fail_signature(rundir):

  log_filename = f'{rundir}/sim.log'
  log_exists = os.access(log_filename, os.R_OK)

  #is_passing=is_log_passing(log_filename)
  if log_exists:
    if (log_exists):
      lines=['Simulation complete via $finish(1) at time 0 FS + 0'];
      write_lines_to_file(log_filename, lines, append=True)

#------------------------------------------------------------------------------------------
def email_report(work, proj, user, rundir, mail_requested, no_mail, user_email, tb_lead_email, dv_team_email, exit_code, from_rake, from_jobman, progress, post_publish, smoke, edition, preview, logger):

  log_filename = f'{rundir}/sim.log'
  report_filename = f'{rundir}/verissimo_html_report/index.html'

  log_exists = os.access(log_filename, os.R_OK)
  report_exists = os.access(report_filename, os.R_OK)

  is_passing=is_log_passing(log_filename)

  passed=True if ((exit_code==0) and log_exists and is_passing and report_exists) else False
  failed = not passed
  result = "PASSED" if passed else "FAILED"

  run_by_user = (user != proj)
  run_by_proj = (user == proj)

  manually_run = (from_rake or from_jobman) and not (progress or post_publish or smoke)
  logger.debug("manually_run=%s" % manually_run)

  email_passes_enabled = get_boolean_env_var('TB_LINT_EMAIL_PASSES')

  # assess whether to email a report for TB-lint runs initiated from progress, post_publish,
  # or smoke runs (other than when running TB-lint manually thru a rake call from the terminal)
  email_fails  =manually_run or ((progress or post_publish or smoke) and failed)
  email_passes =manually_run or ((progress or post_publish or smoke) and passed and email_passes_enabled)

  do_email = (mail_requested or email_fails or email_passes) and not no_mail

  cis_email_address = 'cis@cirrus.com'

  tag1='' if run_by_user else 'CIS '

  if progress:
    tag2='progress, '
  elif post_publish:
    tag2='post_publish, '
  elif smoke:
    tag2='smoke, ' if run_by_user else 'publish '
  else:
    tag2=''

  subject = '[%s%s] %sVerissimo TB-lint #%s %s' % (tag1, proj, tag2, edition, result)

  if run_by_user:
    to_address = user_email
    from_address = user_email
  else:
    to_address = tb_lead_email if passed else dv_team_email
    from_address = cis_email_address

  report_line=''
  if report_exists:
    report_line='<p>HTML report available at:&nbsp;&nbsp;<a href="https://simsweb.ad.cirrus.com{REPORT}">tb_lint_report_edition_{EDITION}</a></p>'.format(REPORT=report_filename, EDITION=edition)

  log_line=''
  if log_exists:
    log_line='<p>compile log available at:&nbsp;&nbsp;<a href="https://simsweb.ad.cirrus.com{LOG}">tb_lint_log_edition_{EDITION}</a></p>'.format(LOG=log_filename, EDITION=edition)

  header='''<!doctype html>
<html>
<body>
<h3>Verissimo TB-lint</h3>
<p>Lint run {RESULT} on edition #{EDITION}.</p>
'''.format(RUNDIR=rundir, EDITION=edition, RESULT=result.lower())

  footer='''<p>run at path:  {RUNDIR}</p>
<p></p>
</body>
</html>
'''.format(RUNDIR=rundir, EDITION=edition, RESULT=result.lower())
  text = header + report_line + log_line + footer

  if do_email:
    send_email(to_address=to_address, subject=subject, from_address=from_address, text=text, format="html", preview=preview, logger=logger)

  # for debug
  logger.debug("exit_code            =%s" % exit_code)
  logger.debug("log_filename         =%s" % log_filename)
  logger.debug("report_filename      =%s" % report_filename)
  logger.debug("log_exists           =%s" % log_exists)
  logger.debug("report_exists        =%s" % report_exists)
  logger.debug("is_passing           =%s" % is_passing)
  logger.debug("passed               =%s" % passed)
  logger.debug("failed               =%s" % failed)
  logger.debug("result               =%s" % result)
  logger.debug("user                 =%s" % user)
  logger.debug("proj                 =%s" % proj)
  logger.debug("run_by_user          =%s" % run_by_user)
  logger.debug("run_by_proj          =%s" % run_by_proj)
  logger.debug("mail_requested       =%s" % mail_requested)
  logger.debug("manually_run         =%s" % manually_run)
  logger.debug("from_rake            =%s" % from_rake)
  logger.debug("from_jobman          =%s" % from_jobman)
  logger.debug("progress             =%s" % progress)
  logger.debug("post_publish         =%s" % post_publish)
  logger.debug("smoke                =%s" % smoke)
  logger.debug("email_passes_enabled =%s" % email_passes_enabled)
  logger.debug("email_fails          =%s" % email_fails)
  logger.debug("email_passes         =%s" % email_passes)
  logger.debug("no_mail              =%s" % no_mail)
  logger.debug("do_email             =%s" % do_email)
  logger.debug("to_address           =%s" % to_address)
  logger.debug("from_address         =%s" % from_address)
  logger.debug("tag1                 =%s" % tag1)
  logger.debug("tag2                 =%s" % tag2)
  logger.debug("subject              =%s" % subject)
  logger.debug("cis_email_address    =%s" % cis_email_address)
  logger.debug("user_email           =%s" % user_email)
  logger.debug("tb_lead_email        =%s" % tb_lead_email)
  logger.debug("dv_team_email        =%s" % dv_team_email)
  logger.debug("text                 =%s" % text)

#------------------------------------------------------------------------------------------
def main():
  script_name=__file__
  script_name=re.sub(r'^\.\/', '', script_name)

  parser = argparse.ArgumentParser(
    #description="this is the start of my script",
    #epilog="this is the end of my script",
    prog=script_name,
    allow_abbrev=True,
    add_help=True,
    fromfile_prefix_chars='@',
    formatter_class=argparse.RawTextHelpFormatter)

  parser.add_argument('-r', '--rundir', metavar='RUNDIR_PATH', type=str, help='rundir for the jobman call running tb_lint', default='')

  parser.add_argument('--ruleset', nargs='+', type=str, action='append', help='ruleset XML file')
  parser.add_argument('--tb_lead_email', type=str, help='email address of the TB-lead')
  parser.add_argument('--dv_team_email', type=str, help='email address of the DV-team')

  parser.add_argument('--post_publish', action='store_true', help='run was from CIS-post_publish', default=False)
  parser.add_argument('--smoke', action='store_true', help='run was from smoke', default=False)
  parser.add_argument('--progress', action='store_true', help='run was from CIS-progress', default=False)
  parser.add_argument('--rake', action='store_true', help='run was initiated from the Rakefile', default=False)
  parser.add_argument('--jobman', action='store_true', help='run was initiated from the Jobman ProjMakefile', default=False)

  parser.add_argument('-e', '--edition', metavar='EDITION', type=str, help='edition number this was run on', default='')
  parser.add_argument('-m', '--mail', action='store_true', help='send email with links to the reports', default=False)
  parser.add_argument('--no_mail', action='store_true', help='do not send email with links to the reports', default=False)

  parser.add_argument('-n', '--preview', action='store_true', help='preview without calling jobman or sending email', default=False)
  parser.add_argument('-D', '--debug', action='store_true', help='debug options', default=False)

  parser.add_argument('--path', metavar='PATH', type=str, help='path', default='NOT_SPECIFIED')

  parser.add_argument('remaining_args', nargs=argparse.REMAINDER)

  opts=parser.parse_args()

  pp = pprint.PrettyPrinter(width=100000)
  #pp.pprint(opts)

  # store all arguments in objects/variables of the local namespace
  locals().update(vars(opts))

  #------------------------------------
  # get env vars
  work = os.environ["WORK"] if ("WORK" in os.environ) else ''
  dv_dir = os.environ["DEMO"] if ("DEMO" in os.environ) else ''
  user = os.environ["USER"] if ("USER" in os.environ) else ''
  proj = os.environ["PROJ"] if ("PROJ" in os.environ) else ''
  resultsdir = os.environ["RESULTSDIR"] if ("RESULTSDIR" in os.environ) else ''

  user_email=user+'@cirrus.com';
  tb_lead_email=opts.tb_lead_email if opts.tb_lead_email else os.environ["TB_LEAD_EMAIL"] if "TB_LEAD_EMAIL" in os.environ else 'chris.demarco@cirrus.com'
  dv_team_email=opts.dv_team_email if opts.dv_team_email else os.environ["DV_TEAM_EMAIL"] if "DV_TEAM_EMAIL" in os.environ else tb_lead_email

  smoke       =True if (opts.smoke and ("TLC_LOGDIR" in os.environ)) else False
  progress    =True if (opts.progress) else False
  post_publish=True if (opts.post_publish) else False
  from_rake   =True if (opts.rake) else False
  from_jobman =True if (opts.jobman) else False

  if opts.rundir:
    rundir=opts.rundir
  else:
    rundir = f'{resultsdir}/jobman_sessions/single_tests/verissimo'

  if progress:
    rundir += '/combined_run'

  if not opts.preview:
    os.makedirs(rundir, exist_ok=True)

  log_filename = f'{rundir}/tb_lint.log'
  if os.access(log_filename, os.R_OK):
    os.system(f'/bin/rm -rf {log_filename}')
    os.system(f'touch {log_filename}')

  #------------------------------------
  logger = logging.getLogger()
  logger.setLevel(logging.DEBUG)

  logging_format = '%(asctime)s [%(levelname)s] %(message)s, method=%(funcName)s(), file=%(filename)s:%(lineno)s'
  formatter = logging.Formatter(logging_format)

  logging_level=logging.INFO
  if (opts.debug):
    logging_level=logging.DEBUG

  sh = logging.StreamHandler(sys.stdout)
  sh.setLevel(logging_level)
  sh.setFormatter(formatter)
  logger.addHandler(sh)

  if os.path.exists(rundir):
    fh = logging.FileHandler(log_filename)
    fh.setLevel(logging.DEBUG)
    fh.setFormatter(formatter)
    logger.addHandler(fh)

  #------------------------------------
  logger.debug("opts=%s" % opts)
  for opt in vars(opts):
    logger.debug(f"opt[{opt}] = {getattr(opts, opt)}")

  # check env vars setup as expected
  if not os.path.exists(work):
    logger.error("$WORK not defined")
    sys.exit(1)

  if not os.path.exists(dv_dir):
    logger.error("$DEMO not defined")
    sys.exit(1)

  if (user == ''):
    logger.error("$USER not defined")
    sys.exit(1)

  if (proj == ''):
    logger.error("$PROJ not defined")
    sys.exit(1)

  logger.debug("user_email=%s" % user_email)
  logger.debug("tb_lead_email=%s" % tb_lead_email)
  logger.debug("dv_team_email=%s" % dv_team_email)

  logger.debug("smoke=%s" % smoke)
  logger.debug("progress=%s" % progress)
  logger.debug("post_publish=%s" % post_publish)
  logger.debug("opts.edition=%s" % opts.edition)

  #------------------------------------
  smoke_yaml=f"{work}/setup/cis/smoke.yaml"
  progress_cfg=f"{dv_dir}/tests/lists/progress.cfg"

  logger.debug("rundir=%s" % rundir)
  logger.debug("log_filename=%s" % log_filename)

  logger.debug("path=%s" % opts.path)

  #------------------------------------
  # combine all source XML ruleset files into a single merged file, since verissimo.sh appears
  # to permit only a single -ruleset switch.

  if opts.ruleset:
    input_rulesets = [item for sublist in opts.ruleset for item in sublist] # flatten the list in case we have a list of lists in the cmd-line opts
  else:
    input_rulesets=[
      f'{work}/Utilities/DVT/Verissimo_rules/cirrus_basic_custom_ruleset.xml',
      f'{dv_dir}/tools/verissimo/ruleset.xml'
      ]
  output_ruleset=f'{rundir}/merged_ruleset.xml'

  logger.debug("begin")
  logger.debug(input_rulesets)
  logger.debug("emd")

  merge_rulesets(input_rulesets, output_ruleset, logger=logger)

  #------------------------------------
  elab_log=f'{proj}_elaboration.log'
  write_lines_to_file(filename=elab_log, text='')

  # do the heavy lifting of the checks now
  jobman_exit_code=0 # success, until failure determined

  cmd = f'jobman -r {rundir} -t verissimo -T run_tb_lint --tb_lint -clean -make-opts-sim "TB_LINT_RULESET={rundir}/merged_ruleset.xml"'
#   cmd =  f'verissimo_launch.rb'
#   cmd += f' --rules {output_ruleset}'
#   cmd += f' --result_dir       {rundir}'
#   cmd += f' --add_custom_cmd   "{dv_dir}/tb/base/tb_top.sv {dv_dir}/tb/base/demo_instance.sv -v {work}/chip/dv_dev_tb/netlist/top/config_sv/netlist.vams"'
#   cmd += f' --add_raw_switches "-include_html_code -heap_size 8G -fail_on_severity error -dead_code"'
#   cmd += f' --compile_waivers  {dv_dir}/tools/verissimo/compile_waivers.xml'
#   cmd += f' --lint_waivers     {dv_dir}/tools/verissimo/lint_waivers.xml'

  # CHECKRUN={dv_dir}/tools/verissimo/bin/checkrun.py"'
  logger.debug(f'jobman cmd={cmd}')

  if not opts.preview:
    jobman_exit_code=os.system(cmd)
    #sh=Shell()
    #jobman_exit_code=sh.run(cmd, always=True, exit_on_fail=False)

  logger.debug("jobman exit_code=0x%x (%d)" % (jobman_exit_code, jobman_exit_code))

  #if progress:
  annotate_pass_fail_signature(rundir)

  if progress:
    cmd=f'cp {rundir}/sim.log {rundir}/..'
    os.system(cmd)

  edition = opts.edition if opts.edition else get_current_edition()
  logger.debug("edition=%s" % edition)

  no_mail = opts.no_mail or get_boolean_env_var('TB_LINT_NO_EMAIL')
  email_report(work, proj, user, rundir, opts.mail, no_mail, user_email, tb_lead_email, dv_team_email, jobman_exit_code, from_rake, from_jobman, progress, post_publish, smoke, edition, opts.preview, logger)

  if (post_publish):
    exit_code=0  # 2023_05_18, -cdemarco (see NOTE_on_post_publish_exit_code)
  else:
    exit_code=0 if (jobman_exit_code==0) else 1

  logger.debug("exit_code=0x%x (%d)" % (exit_code, exit_code))

  sys.exit(exit_code)

#------------------------------------------------------------------------------------------
if (__name__=="__main__"):
  main()

# ----------------------------------------
# 2023_05_18, -cdemarco (NOTE_on_post_publish_exit_code)
# ----------------------------------------
# When run_tb_lint.py is called as a dependency of the Rake post_publish multitask, then a
# failing  exit code from this script may cause all other dependencies of the Rake post_publish
# multitask to be aborted early.
#
# Therefore, when run as past of a CIS-launched post_publish job following a successful publish,
# then we force an exit_code=0 (success) return code to keep Rake from aborting post_publish.
# Otherwise, if the user calls Rake -B tb_lint outside of post_publish context, then the actual
# exit_code determine from the Verissimo run will be return to the Rake call.

# ----------------------------------------
# 2023_06_23, -cdemarco (NOTE_on_emailing_report_links)
# ----------------------------------------
# Assumption about emailing out the links to the reports
#
# - if running manually thru Rake -B tb_lint, then the report would be emailed to the user
#   regardless of whether the lint run passed or failed
#
# - if running automatically thru CIS-progress or CIS-post_publish, then the report would
#   be emailed to the DV team only if the lint run failed
#
# - if running thru smoke, then the report would be emailed to the user only if it was a
#   local smoke and only if the lint run failed
#
# - if running thru central smoke (publish smoke) then no email would go out (since that
#   would have been handled by the first state local smoke.
