# Copyright 2026 The (Holloway) Chew, Kean Ho's XuanQi Project Team (https://doi.org/10.5281/zenodo.24331455)
#
# The above unified aliases have one or more actual legal entities listed
# outside of this document: (1) 'CREATORS.txt' or 'AUTHORS.txt'; and
# (2) 'CONTRIBUTORS.txt'. They are located usually placed next to this document
# in their respective project repository. Please refer to them for compiling the
# complete list accordingly.
#
#
# Zero-Clause BSD
# ===============
#
# Permission to use, copy, modify, and/or distribute this software for any
# purpose with or without fee is hereby granted.
#
# THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES WITH
# REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF MERCHANTABILITY
# AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY SPECIAL, DIRECT,
# INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES WHATSOEVER RESULTING FROM
# LOSS OF USE, DATA OR PROFITS, WHETHER IN AN ACTION OF CONTRACT, NEGLIGENCE OR
# OTHER TORTIOUS ACTION, ARISING OUT OF OR IN CONNECTION WITH THE USE OR
# PERFORMANCE OF THIS SOFTWARE.




# This is the PowerShell equivalent of the POSIX async-subshell + EXIT trap:
# a router may end via all kinds of method (e.g. 'return', 'exit', or a
# terminating error). PowerShell has no signal trap, and a 'finally' block
# cannot capture an 'exit N' code because 'exit' bypasses it. Therefore, this
# executor runs the router in a SACRIFICIAL CHILD PROCESS and watches it:
#
#	1. spawn 'pwsh -File <router>' with stdout/stderr redirected to the
#	   workspace logs;
#	2. wait for it to end - whatever end method it used;
#	3. mkdir the 'xuanqi-sync-done' or 'xuanqi-sync-error' marker inside the
#	   running marker's workspace;
#	4. 'exit' the bootstrap with the router's exit code (for callers that
#	   read it).
param (
	[string]$RouterPath,
	[string]$OutputStdout,
	[string]$OutputStderr,
	[string]$SyncWorkspace
)


# sanitize inputs for the command line; every path argument is wrapped in
# embedded quotes because 'Start-Process' does NOT quote ArgumentList
# elements.
$___arguments = @(
	"-NoProfile",
	"-NonInteractive",
	"-ExecutionPolicy", "Bypass",
	"-File", ('"' + ($RouterPath -replace '"', '') + '"')
)


# execute the router
$___process = Start-Process `
	-FilePath (Get-Process -Id $PID).Path `
	-ArgumentList $___arguments `
	-PassThru `
	-NoNewWindow `
	-RedirectStandardOutput $OutputStdout `
	-RedirectStandardError $OutputStderr
try {
	$___process.WaitForExit()
} catch {
}


# determine the router's verdict
$___exit_code = $___process.ExitCode
if ($null -eq $___exit_code) {
	$___exit_code = 1
}


# write the sync marker - this is the EXIT trap equivalent and runs in every
# end scenario EXCEPT a hard kill of this bootstrap process itself (POSIX
# mirrors this: its EXIT trap does not run when the subshell is SIGKILLed).
if ($___exit_code -eq 0) {
	$null = New-Item `
		-ItemType Directory `
		-Path (Join-Path $SyncWorkspace "xuanqi-sync-done") `
		-Force -ErrorAction SilentlyContinue
} else {
	$null = New-Item `
		-ItemType Directory `
		-Path (Join-Path $SyncWorkspace "xuanqi-sync-error") `
		-Force -ErrorAction SilentlyContinue
}


# report the router's exit code to the monitor
exit $___exit_code
