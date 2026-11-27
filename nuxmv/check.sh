#!/bin/bash
# check.sh - runs nuXmv on a model (default: agv.smv) with the commands in cmds.txt
# and prints a sorted table of the properties: result vs expected
# (expected False for *_strong and fail_* properties, True otherwise).
# Usage: ./check.sh [model.smv]
MODEL="${1:-agv.smv}"
cd "$(dirname "$0")"
nuXmv -source cmds.txt "$MODEL" > run_output.txt 2>&1
awk '
/^ *\[(LTL|CTL|INVAR|PSL|COMPUTE)/ {
  gsub(/[\[\]]/, "")
  ptype = $1; res = $2; cex = $3; name = $4
  want = "True"
  if (name ~ /_strong$/ || name ~ /^fail_/) want = "False"
  mark = "ok"
  if (res != want) mark = "<-- CHECK"
  grp = 2
  if (name ~ /^r[0-9]/) grp = 1
  n = name
  sub(/^(nv_)?r/, "", n)
  num = n + 0
  if (cex == "N/A") cex = "-"
  printf "%d %03d %-16s|%-16s %-4s %-6s %-6s %-4s %s\n", grp, num, name, name, ptype, res, want, cex, mark | "sort > run_sorted.tmp"
  total++
  if (res == want) good++
}
END {
  close("sort > run_sorted.tmp")
  print ""
  printf "%-16s %-4s %-6s %-6s %-4s\n", "PROPERTY", "TYPE", "RESULT", "EXPECT", "CEX"
  print "-------------------------------------------------------"
  while ((getline l < "run_sorted.tmp") > 0) { split(l, p, "|"); print p[2] }
  print "-------------------------------------------------------"
  printf "%d/%d as expected\n\n", good, total
}
' run_output.txt
