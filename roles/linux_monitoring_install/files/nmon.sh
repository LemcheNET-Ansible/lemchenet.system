# shellcheck shell=sh
# This starts monitors:
#  c = CPU by processor
#  m = Memory & Swap stats
#  d = Disk I/O Graphs
#  n = Network stats
#  t = Top Process Stats
#  . = Only busy disks and processes
export NMON="cmdnt."

# For terminals such as PuTTY that show line-drawing characters as letters.
alias nmon="TERM=linux nmon"
