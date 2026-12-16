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
# Permission to use, copy, modify, and/or distribute this software for
# any purpose with or without fee is hereby granted.
#
# THE SOFTWARE IS PROVIDED “AS IS” AND THE AUTHOR DISCLAIMS ALL
# WARRANTIES WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES
# OF MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE
# FOR ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY
# DAMAGES WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN
# AN ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT
# OF OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.




# check $XUANQI_DIRECTORY_JOBS validity
if ([string]::IsNullOrEmpty(${env:XUANQI_DIRECTORY_BLUEPRINT})) {
	$null = XUANQI_interactors_libraries_os_print_error @"
`$XUANQI_DIRECTORY_BLUEPRINT => ???
"@ ${env:XUANQI_COLOR_MODE}
	$global:LASTEXITCODE = 1
	return
}




# check [JOB] validity
if ([string]::IsNullOrEmpty($args[1])) {
	$null = XUANQI_interactors_libraries_os_print_error @"
[JOB] => ???
"@ ${env:XUANQI_COLOR_MODE}
	$global:LASTEXITCODE = 1
	return
}
${env:XUANQI_RUNTIME_JOB} = $args[1]




# test job path
$____job_path = "${env:XUANQI_DIRECTORY_BLUEPRINT}\routers\${env:XUANQI_RUNTIME_JOB}"
if (-not (Test-Path -PathType Container -LiteralPath $____job_path)) {
	$null = XUANQI_interactors_libraries_os_print_error @"
${env:XUANQI_DIRECTORY_BLUEPRINT}\routers\${env:XUANQI_RUNTIME_JOB} => ???
"@ ${env:XUANQI_COLOR_MODE}
	$global:LASTEXITCODE = 1
	return
}
$null = Remove-Variable -Name ____job_path -ErrorAction SilentlyContinue




# test init path
foreach ($_path in @(
	"${env:XUANQI_DIRECTORY_BLUEPRINT}\scripts\start_up\index.sh",
	"${env:XUANQI_DIRECTORY_BLUEPRINT}\scripts\start_up\index.ps1",
	"${env:XUANQI_DIRECTORY_BLUEPRINT}\scripts\clean_up\index.sh",
	"${env:XUANQI_DIRECTORY_BLUEPRINT}\scripts\clean_up\index.ps1"
)) {
	if (-not (Test-Path -PathType Leaf -LiteralPath $_path)) {
		$null = XUANQI_interactors_libraries_os_print_error @"
${_path} => ???
"@ ${env:XUANQI_COLOR_MODE}
		$null = Remove-Variable `
			-Name _path `
			-ErrorAction SilentlyContinue
		$global:LASTEXITCODE = 1
		return
	}
}
$null = Remove-Variable -Name _path -ErrorAction SilentlyContinue




# setup graceful shutdown
$_xuanqi_pids = @()


function __kill {
	param (
		$___process
	)

	try {
		if (-not $___process.HasExited) {
			if ($PSVersionTable.PSVersion.Major -ge 7) {
				### .NET Core: Kill(entireProcessTree)
				$___process.Kill($true)
			} else {
				### Windows PowerShell 5.1: taskkill /T
				$null = & "$env:windir\system32\taskkill.exe" `
					/T `
					/F `
					/PID `
					$___process.Id `
					2> $null
			}

			try {
				$___process.WaitForExit()
			} catch {
			}
		}
	} catch {
		## already exited - nothing to do
	}

	return
}


trap {
	## execute
	### announce before any potentially slow step
	$null = Write-Host "`r"
	$null = XUANQI_interactors_libraries_os_print_error @"
↓↓↓ ('INT')...
"@ "${env:XUANQI_COLOR_MODE}"

	### signal and wait for any existing pids to end
	foreach ($___process in $_xuanqi_pids) {
		__kill $___process
	}

	### clean up variables
	$null = Remove-Variable -Name ___process -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _case -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _count_total -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _cases_running -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _cases_pending -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _cases_error -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _cases_done -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _channel -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _countdown -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _is_completed -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _xuanqi_bootstrap -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _xuanqi_pids -ErrorAction SilentlyContinue
	$null = Remove-Item -Path 'Function:\__kill' -ErrorAction SilentlyContinue
	$null = Remove-Item -Path 'Function:\__scan_router' -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _cases_list -ErrorAction SilentlyContinue


	## report status
	$global:LASTEXITCODE = 1
	return
}


# bridge OS signals into the shutdown contract
# !!! IMPORTANT !!!
# The 'trap' above only catches PowerShell terminating errors (see:
# about_Trap). Actual INT/TERM/HUP never reach it (INT kills the engine
# silently rc=0; TERM/HUP die by default action with the children
# orphaned). POSIX signals therefore enter through this compiled .NET
# hook instead (Unix, pwsh 7+), which replicates the trap's contract:
# announce, kill every tracked child tree, and exit with the 128+n code.
# A script block cannot run on the signal thread (no Runspace there), so
# this bridge is necessarily C# and duplicates the trap's kill loop - the
# price for signal coverage.
$__xuanqi_signal_source = @"
using System;
using System.Runtime.InteropServices;

namespace XuanqiRuntime
{
	public static class Signal
	{
		public static System.Diagnostics.Process[] Procs =
			new System.Diagnostics.Process[0];

		public static void Track(System.Diagnostics.Process p)
		{
			var n = new System.Diagnostics.Process[Procs.Length + 1];
			Procs.CopyTo(n, 0);
			n[Procs.Length] = p;
			Procs = n;
		}

		public static void Register()
		{
			PosixSignalRegistration.Create(PosixSignal.SIGHUP, (ctx) => {
				Halt(129, "HUP");
			});
			PosixSignalRegistration.Create(PosixSignal.SIGTERM, (ctx) => {
				Halt(143, "TERM");
			});
			PosixSignalRegistration.Create(PosixSignal.SIGINT, (ctx) => {
				ctx.Cancel = true;
				Halt(130, "INT");
			});
		}

		static void Halt(int code, string name)
		{
			Console.Error.Write("\r");
			Console.Error.WriteLine("E: ↓↓↓ ('" + name + "')...");
			Console.Error.Flush();
			foreach (var p in Procs) {
				try { p.Kill(true); } catch {}
			}
			Environment.Exit(code);
		}
	}
}
"@
if ($PSVersionTable.PSVersion.Major -ge 7 -and $IsWindows -ne $true) {
	$null = Add-Type `
		-TypeDefinition $__xuanqi_signal_source `
		-Language CSharp
	[XuanqiRuntime.Signal]::Register()
}
$null = Remove-Variable -Name __xuanqi_signal_source -ErrorAction SilentlyContinue




# setup workspace directory
switch -Regex -CaseSensitive (${env:XUANQI_DIRECTORY_WORKSPACE}) {
'^\z' {
	XUANQI_interactors_libraries_os_print_error @"
`${env:XUANQI_DIRECTORY_WORKSPACE} ('${env:XUANQI_DIRECTORY_WORKSPACE}') => !!!
"@ ${env:XUANQI_COLOR_MODE}
	$null = Remove-Variable -Name _xuanqi_pids -ErrorAction SilentlyContinue
	$null = Remove-Item -Path 'Function:\__kill' -ErrorAction SilentlyContinue
	$global:LASTEXITCODE = 1
	return
} '^/$' {
	XUANQI_interactors_libraries_os_print_error @"
`${env:XUANQI_DIRECTORY_WORKSPACE} ('${env:XUANQI_DIRECTORY_WORKSPACE}') => !!!
"@ ${env:XUANQI_COLOR_MODE}
	$null = Remove-Variable -Name _xuanqi_pids -ErrorAction SilentlyContinue
	$null = Remove-Item -Path 'Function:\__kill' -ErrorAction SilentlyContinue
	$global:LASTEXITCODE = 1
	return
} '^\\$' {
	XUANQI_interactors_libraries_os_print_error @"
`${env:XUANQI_DIRECTORY_WORKSPACE} ('${env:XUANQI_DIRECTORY_WORKSPACE}') => !!!
"@ ${env:XUANQI_COLOR_MODE}
	$null = Remove-Variable -Name _xuanqi_pids -ErrorAction SilentlyContinue
	$null = Remove-Item -Path 'Function:\__kill' -ErrorAction SilentlyContinue
	$global:LASTEXITCODE = 1
	return
} '^[A-Za-z]:\\?$' {
	XUANQI_interactors_libraries_os_print_error @"
`${env:XUANQI_DIRECTORY_WORKSPACE} ('${env:XUANQI_DIRECTORY_WORKSPACE}') => !!!
"@ ${env:XUANQI_COLOR_MODE}
	$null = Remove-Variable -Name _xuanqi_pids -ErrorAction SilentlyContinue
	$null = Remove-Item -Path 'Function:\__kill' -ErrorAction SilentlyContinue
	$global:LASTEXITCODE = 1
	return
} default {
	try {
		if (Test-Path -LiteralPath ${env:XUANQI_DIRECTORY_WORKSPACE}) {
			$null = Remove-Item -Recurse -Force `
				-LiteralPath ${env:XUANQI_DIRECTORY_WORKSPACE} `
				-ErrorAction Stop
		}

		$null = New-Item -Force `
				-ItemType Directory `
				-Path ${env:XUANQI_DIRECTORY_WORKSPACE} `
				-ErrorAction Stop
	} catch {
		XUANQI_interactors_libraries_os_print_error @"
`${env:XUANQI_DIRECTORY_WORKSPACE} ('${env:XUANQI_DIRECTORY_WORKSPACE}') => !!!
"@ ${env:XUANQI_COLOR_MODE}
		$null = Remove-Variable -Name _xuanqi_pids `
					-ErrorAction SilentlyContinue
		$null = Remove-Item -Path 'Function:\__kill' `
					-ErrorAction SilentlyContinue
		$global:LASTEXITCODE = 1
		return
	}

	if (-not (
		Test-Path `
			-PathType Container `
			-LiteralPath ${env:XUANQI_DIRECTORY_WORKSPACE}
	)) {
		XUANQI_interactors_libraries_os_print_error @"
`${env:XUANQI_DIRECTORY_WORKSPACE} ('${env:XUANQI_DIRECTORY_WORKSPACE}') => !!!
"@ ${env:XUANQI_COLOR_MODE}
		$null = Remove-Variable -Name _xuanqi_pids `
					-ErrorAction SilentlyContinue
		$null = Remove-Item -Path 'Function:\__kill' `
					-ErrorAction SilentlyContinue
		$global:LASTEXITCODE = 1
		return
	}
}}




# execute start up
$_path = Join-Path `
		-Path ${env:XUANQI_DIRECTORY_BLUEPRINT} `
		-ChildPath 'scripts\start_up\index.ps1'
try {
	$null = . $_path
	if ($global:LASTEXITCODE -ne 0) {
		$null = Remove-Variable `
			-Name _path `
			-ErrorAction SilentlyContinue
		$null = Remove-Variable `
			-Name _xuanqi_pids `
			-ErrorAction SilentlyContinue
		$null = Remove-Item `
			-Path 'Function:\__kill' `
			-ErrorAction SilentlyContinue
		$global:LASTEXITCODE = 1
		return
	}
} catch {
	XUANQI_interactors_libraries_os_print_error @"
${_path} => !!!
"@ ${env:XUANQI_COLOR_MODE}
	$null = Remove-Variable -Name _path -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _xuanqi_pids -ErrorAction SilentlyContinue
	$null = Remove-Item -Path 'Function:\__kill' -ErrorAction SilentlyContinue
	$global:LASTEXITCODE = 1
	return
}
$null = Remove-Variable -Name _path -ErrorAction SilentlyContinue




# execute path
function __scan_routers {
	param (
		[string]$___path,
		[int]$___recursive_depth
	)


	# execute
	$___spawned = @()
	:loop foreach ($__runtime_item in (
		Get-ChildItem -Force `
			-LiteralPath $___path `
			-ErrorAction SilentlyContinue `
		| Sort-Object -Property Name `
	)) {
		$__runtime_item = $__runtime_item.FullName


		## reject common patterns
		switch -Wildcard -CaseSensitive (
			Split-Path -Leaf -Path $__runtime_item
		) {
		".*" {
			## do not import hidden node
			continue loop
		} '*_test' {
			## do not import test node
			continue loop
		} '*_test.*' {
			## do not import test node
			continue loop
		} '~*' {
			## do not import temporary node
			continue loop
		} '*.tmp' {
			## do not import temporary node
			continue loop
		} '*.temp' {
			## do not import temporary node
			continue loop
		} default {
			## accepted
		}}

		## it is a directory
		if (Test-Path -PathType Container -LiteralPath $__runtime_item) {
			if ($___recursive_depth -le 0) {
				### arrived at limited level
				continue loop
			}

			$___spawned += @( `
				__scan_routers `
					$__runtime_item `
					($___recursive_depth - 1) `
			)
			switch ($global:LASTEXITCODE) {
			0 {
				### good - do nothing
			} default {
				$global:LASTEXITCODE = 1
				return $___spawned
			}}

			continue loop
		} elseif (-not (
			Test-Path -PathType Leaf -LiteralPath $__runtime_item
		)) {
			## not a file
			continue loop
		}

		## it is a file
		switch -CaseSensitive (
			Split-Path -Leaf -Path $__runtime_item
		) {
		'index.ps1' {
			## accepted
		} default {
			### not a relevant powershell script
			continue loop
		}}

		## ensure the file is readable
		try {
			$__xuanqi_stream = [System.IO.File]::Open(
				$__runtime_item,
				[System.IO.FileMode]::Open,
				[System.IO.FileAccess]::Read,
				[System.IO.FileShare]::Read
			)
			$__xuanqi_stream.Close()
			$__xuanqi_stream = $null
		} catch {
			XUANQI_interactors_libraries_os_print_error @"
${__runtime_item}
	└── => ???
"@ ${env:XUANQI_COLOR_MODE}
			$global:LASTEXITCODE = 1
			return $___spawned
		} finally {
			if ($__xuanqi_stream -ne $null) {
				$__xuanqi_stream.Close()
			}
		}

		## all good - output now
		$___spawned += @($__runtime_item)
	}


	# report status
	$global:LASTEXITCODE = 0
	return $___spawned
}


$_cases_list = @(
	__scan_routers `
		(Join-Path `
			-Path ${env:XUANQI_DIRECTORY_BLUEPRINT} `
			-ChildPath "routers\${env:XUANQI_RUNTIME_JOB}"
		) `
		${env:XUANQI_MAX_RECURSION}
)
$null = Remove-Item `
		-Path 'Function:\__scan_routers' `
		-ErrorAction SilentlyContinue
if ($global:LASTEXITCODE -ne 0) {
	$null = XUANQI_interactors_libraries_os_print_error @"
${env:XUANQI_DIRECTORY_BLUEPRINT}\routers\${env:XUANQI_RUNTIME_JOB} => !!!
	└── => !!!
"@ ${env:XUANQI_COLOR_MODE}

	$null = Remove-Variable `
			-Name _case `
			-ErrorAction SilentlyContinue
	$null = Remove-Variable `
			-Name _cases_list `
			-ErrorAction SilentlyContinue
	$null = Remove-Variable `
			-Name _xuanqi_pids `
			-ErrorAction SilentlyContinue
	$null = Remove-Item `
			-Path 'Function:\__kill' `
			-ErrorAction SilentlyContinue
	$global:LASTEXITCODE = 1
	return
}




# exit early if nothing to be monitored
if ($_cases_list.Count -le 0) {
	$null = Remove-Variable -Name _cases_list -ErrorAction SilentlyContinue


	## output progress status
	$null = XUANQI_interactors_libraries_os_print_info @"
--------------------------
*: 0|0|0 (${env:XUANQI_RUN_WAIT_TIME}s)
X: 0
O: 0
--------------------------
"@ ${env:XUANQI_COLOR_MODE}


	## execute clean up
	$_path = Join-Path `
			-Path ${env:XUANQI_DIRECTORY_BLUEPRINT} `
			-ChildPath 'scripts\clean_up\index.ps1'
	try {
		$null = . $_path
		if ($global:LASTEXITCODE -ne 0) {
			$null = Remove-Variable `
				-Name _path `
				-ErrorAction SilentlyContinue
			$null = Remove-Variable `
				-Name _xuanqi_pids `
				-ErrorAction SilentlyContinue
			$null = Remove-Item `
				-Path 'Function:\__kill' `
				-ErrorAction SilentlyContinue
			$global:LASTEXITCODE = 1
			return
		}
	} catch {
		XUANQI_interactors_libraries_os_print_error @"
${_path} => !!!
"@ ${env:XUANQI_COLOR_MODE}
		$null = Remove-Variable `
			-Name _path `
			-ErrorAction SilentlyContinue
		$null = Remove-Variable `
			-Name _xuanqi_pids `
			-ErrorAction SilentlyContinue
		$null = Remove-Item `
			-Path 'Function:\__kill' `
			-ErrorAction SilentlyContinue
		$global:LASTEXITCODE = 1
		return
	}
	$null = Remove-Variable -Name _path -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _xuanqi_pids -ErrorAction SilentlyContinue
	$null = Remove-Item -Path 'Function:\__kill' -ErrorAction SilentlyContinue


	# report status
	$null = XUANQI_interactors_libraries_os_print_success @"
=)
"@ ${env:XUANQI_COLOR_MODE}
	$global:LASTEXITCODE = 0
	return
}




# execute routers list
$_xuanqi_pids = @()
$_xuanqi_bootstrap = "${env:XUANQI_DIRECTORY_ROOT}\presenters\run\_bootstrap.ps1"
$_countdown = [int]${env:XUANQI_RUN_WAIT_TIME}
$_channel = [int]${env:XUANQI_PARALLEL}
$_is_completed = $false
:loop while ($_countdown -gt 0) {
	## reset sentinel and scan again
	$_count_total = 0
	$_cases_pending = 0
	$_cases_running = 0
	$_cases_error = 0
	$_cases_done = 0


	## scan cases list
	:scan_loop foreach ($__runtime_item in $_cases_list) {
		## process output metadata
		### !!! IMPORTANT !!!
		### This setup all sync-related directories and dependencies. A
		### router is visible to the monitor from the first scan onward
		### so no blind window between fork marker creation.
		${env:XUANQI_OUTPUT_PATH} = $__runtime_item.Substring(
			(Join-Path -Path ${env:XUANQI_DIRECTORY_BLUEPRINT} `
				-ChildPath 'routers'
			).Length
		).TrimStart('\', '/')
		${env:XUANQI_OUTPUT_PATH} = ${env:XUANQI_OUTPUT_PATH} `
			-replace '(?:[\\/])?index\.ps1$', ''
		${env:XUANQI_OUTPUT_FILEPATH} = Join-Path `
			-Path ${env:XUANQI_DIRECTORY_PROJECT} `
			-ChildPath ${env:XUANQI_OUTPUT_PATH}
		${env:XUANQI_OUTPUT_FILENAME} = Split-Path `
			-Leaf ${env:XUANQI_OUTPUT_FILEPATH}
		${env:XUANQI_OUTPUT_DIRECTORY} = Split-Path `
			-Parent ${env:XUANQI_OUTPUT_FILEPATH}
		${env:XUANQI_OUTPUT_WORKSPACE} = Join-Path `
			-Path ${env:XUANQI_DIRECTORY_WORKSPACE} `
			-ChildPath ${env:XUANQI_OUTPUT_PATH}
		${env:XUANQI_OUTPUT_STDOUT} = Join-Path `
			-Path ${env:XUANQI_OUTPUT_WORKSPACE} `
			-ChildPath 'STDOUT.log'
		${env:XUANQI_OUTPUT_STDERR} = Join-Path `
			-Path ${env:XUANQI_OUTPUT_WORKSPACE} `
			-ChildPath 'STDERR.log'


		## check current status
		$_count_total += 1
		if (
			Test-Path -PathType Container `
				-LiteralPath "${env:XUANQI_OUTPUT_WORKSPACE}\xuanqi-sync-running"
		) {
			## running
			if (
				Test-Path -PathType Container `
					-LiteralPath "${env:XUANQI_OUTPUT_WORKSPACE}\xuanqi-sync-done"
			) {
				$null = Remove-Item -Recurse -Force `
						-LiteralPath "${env:XUANQI_OUTPUT_WORKSPACE}\xuanqi-sync-running" `
						-ErrorAction SilentlyContinue
				$_channel += 1
				$_cases_done += 1
			} elseif (
				Test-Path -PathType Container `
					-LiteralPath "${env:XUANQI_OUTPUT_WORKSPACE}\xuanqi-sync-error"
			) {
				$null = Remove-Item -Recurse -Force `
						-LiteralPath "${env:XUANQI_OUTPUT_WORKSPACE}\xuanqi-sync-running" `
						-ErrorAction SilentlyContinue
				$_channel += 1
				$_cases_error += 1
			} else {
				$_cases_running += 1
			}
		} elseif (
			Test-Path -PathType Container `
				-LiteralPath "${env:XUANQI_OUTPUT_WORKSPACE}\xuanqi-sync-done"
		) {
			## done
			$_cases_done += 1
		} elseif (
			Test-Path -PathType Container `
				-LiteralPath "${env:XUANQI_OUTPUT_WORKSPACE}\xuanqi-sync-error"
		) {
			## error
			$_cases_error += 1
		} elseif ($_channel -gt 0) {
			## waiting for execution
			$_cases_running += 1
			$_channel -= 1

			### setup workspace
			$null = New-Item -ItemType Directory `
					-Force `
					-Path ${env:XUANQI_OUTPUT_WORKSPACE} `
					-ErrorAction SilentlyContinue
			$null = New-Item -ItemType Directory `
					-Force `
					-Path "${env:XUANQI_OUTPUT_WORKSPACE}\xuanqi-sync-running" `
					-ErrorAction SilentlyContinue
			if (-not (
				Test-Path -PathType Container `
					-LiteralPath "${env:XUANQI_OUTPUT_WORKSPACE}\xuanqi-sync-running"
			)) {
				$null = XUANQI_interactors_libraries_os_print_error @"
${env:XUANQI_OUTPUT_WORKSPACE}\xuanqi-sync-running
	└── => !!!
"@ ${env:XUANQI_COLOR_MODE}

				foreach ($___process in $_xuanqi_pids) {
					__kill $___process
				}

				$null = Remove-Variable -Name ___process `
						-ErrorAction SilentlyContinue
				$null = Remove-Variable -Name __runtime_item `
						-ErrorAction SilentlyContinue
				$null = Remove-Variable -Name _count_total `
						-ErrorAction SilentlyContinue
				$null = Remove-Variable -Name _cases_running `
						-ErrorAction SilentlyContinue
				$null = Remove-Variable -Name _cases_pending `
						-ErrorAction SilentlyContinue
				$null = Remove-Variable -Name _cases_error `
						-ErrorAction SilentlyContinue
				$null = Remove-Variable -Name _cases_done `
						-ErrorAction SilentlyContinue
				$null = Remove-Variable -Name _channel `
						-ErrorAction SilentlyContinue
				$null = Remove-Variable -Name _countdown `
						-ErrorAction SilentlyContinue
				$null = Remove-Variable -Name _is_completed `
						-ErrorAction SilentlyContinue
				$null = Remove-Variable -Name _xuanqi_bootstrap `
						-ErrorAction SilentlyContinue
				$null = Remove-Variable -Name _xuanqi_pids `
						-ErrorAction SilentlyContinue
				$null = Remove-Item -Path 'Function:\__kill' `
						-ErrorAction SilentlyContinue
				$global:LASTEXITCODE = 1
				return
			}

			### !!! IMPORTANT !!!
			### PowerShell has no signal trap and 'finally' cannot
			### capture 'exit N' codes. Therefore, the router is
			### executed by a separate 'bootstrap.ps1' executor
			### process, which mirrors the POSIX '( subshell ) &' +
			### EXIT trap combo:
			###   1. spawn a sacrificial pwsh child that dot-sources
			###      the router and 'exit's the router's code.
			###   2. the bootstrap reads the code and mkdirs the
			###      done/error marker - in ALL end methods.
			###
			### 'Start-Process' does NOT quote ArgumentList elements
			### so every path argument is wrapped in embedded
			### quotes.
			$___xuanqi_process = Start-Process `
				-FilePath (Get-Process -Id $PID).Path `
				-ArgumentList @(
					"-NoProfile",
					"-NonInteractive",
					"-ExecutionPolicy RemoteSigned",
					"-File `"${_xuanqi_bootstrap}`"",
					"-RouterPath `"${__runtime_item}`"",
					"-OutputStdout `"${env:XUANQI_OUTPUT_STDOUT}`"",
					"-OutputStderr `"${env:XUANQI_OUTPUT_STDERR}`"",
					"-SyncWorkspace `"${env:XUANQI_OUTPUT_WORKSPACE}`""
				) `
				-PassThru `
				-NoNewWindow `
				-WorkingDirectory ${env:XUANQI_DIRECTORY_PWD}

			$_xuanqi_pids += @($___xuanqi_process)
			if ('XuanqiRuntime.Signal' -as [type]) {
				$null = [XuanqiRuntime.Signal]::Track($___xuanqi_process)
			}
			$null = Remove-Variable `
				-Name ___xuanqi_process `
				-ErrorAction SilentlyContinue
		} else {
			## no available channel for execution - skip
			$_cases_pending += 1
		}
	}
	$null = Remove-Variable `
			-Name __runtime_item `
			-ErrorAction SilentlyContinue


	## output progress status
	XUANQI_interactors_libraries_os_print_info @"
--------------------------
*: ${_cases_running}|${_cases_pending}|${_count_total} (${_countdown}s)
X: ${_cases_error}
O: ${_cases_done}
--------------------------
"@ ${env:XUANQI_COLOR_MODE}


	## reduce countdown timer
	$_countdown -= 1


	## handles currently running state
	if (
		($_cases_running -gt 0) -or
		($_cases_pending -gt 0) -or
		($_count_total -le 0)
	) {
		$null = Start-Sleep -Seconds 1
		continue loop
	}


	## verdict for completion
	if (
		(($_cases_error + $_cases_done - $_count_total) -ne 0) -or
		($_cases_error -gt 0)
	) {
		### completed but with error
		foreach ($___process in $_xuanqi_pids) {
			__kill $___process
		}

		$null = Remove-Variable -Name ___process `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _count_total `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _cases_running `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _cases_pending `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _cases_error `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _cases_done `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _channel `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _countdown `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _is_completed `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _xuanqi_bootstrap `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _xuanqi_pids `
					-ErrorAction SilentlyContinue
		$null = Remove-Item -Path 'Function:\__kill' `
					-ErrorAction SilentlyContinue
		$global:LASTEXITCODE = 1
		return
	} elseif (
		($_cases_error -eq 0) -and
		($_cases_done -eq $_count_total)
	) {
		### completed with no error
		$_is_completed = $true

		foreach ($___process in $_xuanqi_pids) {
			__kill $___process
		}

		$null = Remove-Variable -Name ___process `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _count_total `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _cases_running `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _cases_pending `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _cases_error `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _cases_done `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _channel `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _countdown `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _xuanqi_bootstrap `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _xuanqi_pids `
					-ErrorAction SilentlyContinue
		$null = Remove-Item -Path 'Function:\__kill' `
					-ErrorAction SilentlyContinue
		break loop
	} else {
		### fallback - implementation error
		foreach ($___process in $_xuanqi_pids) {
			__kill $___process
		}

		$null = Remove-Variable -Name ___process `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _count_total `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _cases_running `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _cases_pending `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _cases_error `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _cases_done `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _channel `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _countdown `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _is_completed `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _xuanqi_bootstrap `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _xuanqi_pids `
					-ErrorAction SilentlyContinue
		$null = Remove-Item -Path 'Function:\__kill' `
					-ErrorAction SilentlyContinue
		$global:LASTEXITCODE = 1
		return
	}
}


if ($_is_completed -ne $true) {
	# hit timeout
	foreach ($___process in $_xuanqi_pids) {
		__kill $___process
	}

	XUANQI_interactors_libraries_os_print_error @"
`${env:XUANQI_RUN_WAIT_TIME} (${env:XUANQI_RUN_WAIT_TIME}) => !!!
"@ ${env:XUANQI_COLOR_MODE}

	$null = Remove-Variable -Name ___process -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _case -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _count_total -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _cases_running -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _cases_pending -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _cases_error -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _cases_done -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _channel -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _countdown -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _is_completed -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _xuanqi_bootstrap -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _xuanqi_pids -ErrorAction SilentlyContinue
	$null = Remove-Item -Path 'Function:\__kill' -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _cases_list -ErrorAction SilentlyContinue
	$global:LASTEXITCODE = 1
	return
}
$null = Remove-Variable -Name _is_completed -ErrorAction SilentlyContinue
$null = Remove-Variable -Name _case -ErrorAction SilentlyContinue
$null = Remove-Variable -Name _cases_list -ErrorAction SilentlyContinue




# execute clean up
$_path = Join-Path `
		-Path ${env:XUANQI_DIRECTORY_BLUEPRINT} `
		-ChildPath 'scripts\clean_up\index.ps1'
try {
	$null = . $_path
	if ($global:LASTEXITCODE -ne 0) {
		$null = Remove-Variable `
			-Name _path `
			-ErrorAction SilentlyContinue
		$null = Remove-Variable `
			-Name _xuanqi_pids `
			-ErrorAction SilentlyContinue
		$null = Remove-Item `
			-Path 'Function:\__kill' `
			-ErrorAction SilentlyContinue
		$global:LASTEXITCODE = 1
		return
	}
} catch {
	XUANQI_interactors_libraries_os_print_error @"
${_path} => !!!
"@ ${env:XUANQI_COLOR_MODE}
	$null = Remove-Variable -Name _path -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _xuanqi_pids -ErrorAction SilentlyContinue
	$null = Remove-Item -Path 'Function:\__kill' -ErrorAction SilentlyContinue
	$global:LASTEXITCODE = 1
	return
}
$null = Remove-Variable -Name _path -ErrorAction SilentlyContinue
$null = Remove-Variable -Name _xuanqi_pids -ErrorAction SilentlyContinue
$null = Remove-Item -Path 'Function:\__kill' -ErrorAction SilentlyContinue




# report status
$null = XUANQI_interactors_libraries_os_print_success @"
=)
"@ ${env:XUANQI_COLOR_MODE}
$global:LASTEXITCODE = 0
return
