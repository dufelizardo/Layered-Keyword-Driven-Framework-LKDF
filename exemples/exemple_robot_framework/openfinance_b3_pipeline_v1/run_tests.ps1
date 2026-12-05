# Runs this example's suite with all Robot Framework reports written to its own results/ folder,
# instead of wherever the command happens to be invoked from.
# HOST_URL has no default: pass --variable HOST_URL:<url> (or run with --dryrun).
param([string[]]$RobotArgs)
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
robot --outputdir "$here\results" @RobotArgs "$here\test"
