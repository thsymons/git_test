#!/bin/bash
# Run given command
# Allows any command to be called for -after-sim options in jobman
# Always exits with 0, to prevent jobman termination

show_help() {
  echo "Syntax: run0.sh [options] cmdline"
  echo "Executes given command line"
  echo "Options:"
  echo "--LOG filename  Redirects output to given filename"
  echo "-h              Display help"
  exit
}

logfile=
case "$1" in
  --LOG) # write log
    logfile="$2"
    shift 2
    ;;

  -h|-help) # help
    show_help
    ;;
esac

if [ -n "$logfile" ]; then
  $* &> $logfile
else
  $*
fi
exit 0
