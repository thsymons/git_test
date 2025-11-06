#!/bin/bash
# Execute given command, redirecting results to given file
# Needed because 'run cmd > log' will not work
# run_log.sh filename command-line
logfile=$1
shift
$* &> $logfile


