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




# setup workspace directory
switch -Regex -CaseSensitive (${env:XUANQI_DIRECTORY_WORKSPACE}) {
'^\z' {
	XUANQI_interactors_libraries_os_print_error @"
`${env:XUANQI_DIRECTORY_WORKSPACE} ('${env:XUANQI_DIRECTORY_WORKSPACE}') => !!!
"@ ${env:XUANQI_COLOR_MODE}
	$global:LASTEXITCODE = 1
	return
} '^/$' {
	XUANQI_interactors_libraries_os_print_error @"
`${env:XUANQI_DIRECTORY_WORKSPACE} ('${env:XUANQI_DIRECTORY_WORKSPACE}') => !!!
"@ ${env:XUANQI_COLOR_MODE}
	$global:LASTEXITCODE = 1
	return
} '^\\$' {
	XUANQI_interactors_libraries_os_print_error @"
`${env:XUANQI_DIRECTORY_WORKSPACE} ('${env:XUANQI_DIRECTORY_WORKSPACE}') => !!!
"@ ${env:XUANQI_COLOR_MODE}
	$global:LASTEXITCODE = 1
	return
} '^[A-Za-z]:\\?$' {
	XUANQI_interactors_libraries_os_print_error @"
`${env:XUANQI_DIRECTORY_WORKSPACE} ('${env:XUANQI_DIRECTORY_WORKSPACE}') => !!!
"@ ${env:XUANQI_COLOR_MODE}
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
		$global:LASTEXITCODE = 1
		return
	}
} catch {
	XUANQI_interactors_libraries_os_print_error @"
${_path} => !!!
"@ ${env:XUANQI_COLOR_MODE}
	$null = Remove-Variable -Name _path -ErrorAction SilentlyContinue
	$global:LASTEXITCODE = 1
	return
}
$null = Remove-Variable -Name _path -ErrorAction SilentlyContinue




# execute path
$_cases_total = $null
$_xuanqi_engine = $null
try {
	$_xuanqi_engine = (Get-Process -Id $PID).Path
	if ([string]::IsNullOrEmpty($_xuanqi_engine)) {
		XUANQI_interactors_libraries_os_print_error @"
`${PID} ('${PID}') => ???
"@ ${env:XUANQI_COLOR_MODE}
		$null = Remove-Variable `
				-Name _xuanqi_engine `
				-ErrorAction SilentlyContinue
		$null = Remove-Variable `
				-Name _cases_total `
				-ErrorAction SilentlyContinue
		$global:LASTEXITCODE = 1
		return
	}
} catch {
	XUANQI_interactors_libraries_os_print_error @"
`${PID} ('${PID}') => !!!
"@ ${env:XUANQI_COLOR_MODE}
	$null = Remove-Variable `
			-Name _xuanqi_engine `
			-ErrorAction SilentlyContinue
	$null = Remove-Variable `
			-Name _cases_total `
			-ErrorAction SilentlyContinue
	$global:LASTEXITCODE = 1
	return
}

function _execute_routers {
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
				_execute_routers `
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
		}

		## all good - execute now
		try {
			$null = New-Item -Force `
				-ItemType Directory `
				-Path ${env:XUANQI_OUTPUT_WORKSPACE} `
				-ErrorAction Stop
		} catch {
			$null = XUANQI_interactors_libraries_os_print_error @"
${env:XUANQI_OUTPUT_WORKSPACE}
	└── => ???
"@ ${env:XUANQI_COLOR_MODE}
			$global:LASTEXITCODE = 1
			return $___spawned
		}

		try {
			$___child_pid = Start-Process `
				-FilePath $_xuanqi_engine `
				-ArgumentList @(
					"-NoProfile",
					"-NonInteractive",
					"-ExecutionPolicy RemoteSigned",
					"-File",
					"`"${__runtime_item}`""
				) `
				-WorkingDirectory ${env:XUANQI_DIRECTORY_PWD} `
				-RedirectStandardOutput ${env:XUANQI_OUTPUT_STDOUT} `
				-RedirectStandardError ${env:XUANQI_OUTPUT_STDERR} `
				-NoNewWindow `
				-PassThru `
				-ErrorAction Stop

			### cache the handle immediately. Otherwise '.ExitCode'
			### can be unavailable on PowerShell 5.1 for
			### fast-exiting routers
			$null = $___child_pid.Handle

			$___spawned += $___child_pid
		} catch {
			$null = XUANQI_interactors_libraries_os_print_error @"
${__runtime_item}
	└── => !!!
"@ ${env:XUANQI_COLOR_MODE}
			$global:LASTEXITCODE = 1
			return $___spawned
		}
	}


	# report status
	$global:LASTEXITCODE = 0
	return $___spawned
}


$_cases_total = @(
	_execute_routers `
		(Join-Path `
			-Path ${env:XUANQI_DIRECTORY_BLUEPRINT} `
			-ChildPath "routers\${env:XUANQI_RUNTIME_JOB}"
		) `
		${env:XUANQI_MAX_RECURSION}
)
if ($global:LASTEXITCODE -ne 0) {
	foreach ($_case in $_cases_total) {
		try {
			if (($_case -ne $null) -and (-not $_case.HasExited)) {
				$_case.Kill()
				$_case.WaitForExit()
			}
		} catch {
		}
	}

	$null = Remove-Item `
			-Path 'Function:\_execute_routers' `
			-ErrorAction SilentlyContinue
	$null = Remove-Variable `
			-Name _case `
			-ErrorAction SilentlyContinue
	$null = Remove-Variable `
			-Name _cases_total `
			-ErrorAction SilentlyContinue
	$null = Remove-Variable `
			-Name _xuanqi_engine `
			-ErrorAction SilentlyContinue
	$null = XUANQI_interactors_libraries_os_print_error @"
${env:XUANQI_DIRECTORY_BLUEPRINT}\routers\${env:XUANQI_RUNTIME_JOB} => !!!
	└── => !!!
"@ ${env:XUANQI_COLOR_MODE}
	$global:LASTEXITCODE = 1
	return
}
$null = Remove-Item `
	-Path 'Function:\_execute_routers' `
	-ErrorAction SilentlyContinue
$null = Remove-Variable -Name _case -ErrorAction SilentlyContinue
$null = Remove-Variable -Name _xuanqi_engine -ErrorAction SilentlyContinue




# exit early if nothing to be monitored
if ($_cases_total.Count -le 0) {
	$null = XUANQI_interactors_libraries_os_print_info @"
--------------------------
* = 0 (0)/0 | ${env:XUANQI_RUN_WAIT_TIME}s
X = 0
O = 0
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
				-Name _cases_total `
				-ErrorAction SilentlyContinue
			$global:LASTEXITCODE = 1
			return
		}
	} catch {
		XUANQI_interactors_libraries_os_print_error @"
${_path} => !!!
"@ ${env:XUANQI_COLOR_MODE}
		$null = Remove-Variable -Name _path -ErrorAction SilentlyContinue
		$null = Remove-Variable `
				-Name _cases_total `
				-ErrorAction SilentlyContinue
		$global:LASTEXITCODE = 1
		return
	}
	$null = Remove-Variable -Name _path -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _cases_total -ErrorAction SilentlyContinue


	# report status
	$null = XUANQI_interactors_libraries_os_print_success @"
=)
"@ ${env:XUANQI_COLOR_MODE}
	$global:LASTEXITCODE = 0
	return
}




# wait for completion
$_is_completed = $false
$_countdown = [int]${env:XUANQI_RUN_WAIT_TIME}
while ($_countdown -gt 0) {
	$_count_total = 0
	$_cases_running = 0
	$_cases_error = 0
	$_cases_done = 0

	foreach ($_case in $_cases_total) {
		try {
			$_count_total += 1

			if (-not $_case.HasExited) {
				$_cases_running += 1
				continue
			}

			$_case.WaitForExit()
			if ($_case.ExitCode -eq 0) {
				$_cases_done += 1
			} else {
				$_cases_error += 1
			}
		} catch {
			### untrackable process - treat as error
			$_cases_error += 1
		}
	}


	## output progress status
	XUANQI_interactors_libraries_os_print_info @"
--------------------------
*: ${_cases_running} (${_count_total})/$($_cases_total.Count) | ${_countdown}s
X: ${_cases_error}
O: ${_cases_done}
--------------------------
"@ ${env:XUANQI_COLOR_MODE}


	## reduce countdown timer
	$_countdown -= 1

	## handles currently running state
	if (
		($_cases_total.Count -le 0) -or
		($_cases_running -gt 0) -or
		($_count_total -ne $_cases_total.Count)
	) {
		$null = Start-Sleep -Seconds 1
		continue
	}

	## verdict for completion
	if (
		(($_cases_error + $_cases_done - $_cases_total.Count) -ne 0) -or
		($_cases_error -gt 0)
	) {
		### completed but with error
		$null = Remove-Variable -Name _countdown `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _count_total `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _cases_running `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _cases_error `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _cases_done `
					-ErrorAction SilentlyContinue
		$global:LASTEXITCODE = 1
		return
	} elseif (
		($_cases_error -eq 0) -and
		($_cases_done -eq $_cases_total.Count)
	) {
		### completed with no error
		$_is_completed = $true

		break
	} else {
		### fallback - implementation error
		$null = Remove-Variable -Name _countdown `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _count_total `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _cases_running `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _cases_error `
					-ErrorAction SilentlyContinue
		$null = Remove-Variable -Name _cases_done `
					-ErrorAction SilentlyContinue
		$global:LASTEXITCODE = 1
		return
	}
}
$null = Remove-Variable -Name _countdown -ErrorAction SilentlyContinue
$null = Remove-Variable -Name _count_total -ErrorAction SilentlyContinue
$null = Remove-Variable -Name _cases_running -ErrorAction SilentlyContinue
$null = Remove-Variable -Name _cases_error -ErrorAction SilentlyContinue
$null = Remove-Variable -Name _cases_done -ErrorAction SilentlyContinue


if ($_is_completed -ne $true) {
	# hit timeout
	foreach ($_case in $_cases_total) {
		try {
			if (($_case -ne $null) -and (-not $_case.HasExited)) {
				$_case.Kill()
			}
		} catch {
		}
	}

	foreach ($_case in $_cases_total) {
		try {
			if ($_case -ne $null) {
				$_case.WaitForExit()
			}
		} catch {
		}
	}

	XUANQI_interactors_libraries_os_print_error @"
`${env:XUANQI_RUN_WAIT_TIME} (${env:XUANQI_RUN_WAIT_TIME}) => !!!
"@ ${env:XUANQI_COLOR_MODE}

	$null = Remove-Variable -Name _is_completed -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _case -ErrorAction SilentlyContinue
	$null = Remove-Variable -Name _cases_total -ErrorAction SilentlyContinue
	$global:LASTEXITCODE = 1
	return
}
$null = Remove-Variable -Name _is_completed -ErrorAction SilentlyContinue
$null = Remove-Variable -Name _case -ErrorAction SilentlyContinue
$null = Remove-Variable -Name _cases_total -ErrorAction SilentlyContinue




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
		$global:LASTEXITCODE = 1
		return
	}
} catch {
	XUANQI_interactors_libraries_os_print_error @"
${_path} => !!!
"@ ${env:XUANQI_COLOR_MODE}
	$null = Remove-Variable -Name _path -ErrorAction SilentlyContinue
	$global:LASTEXITCODE = 1
	return
}
$null = Remove-Variable -Name _path -ErrorAction SilentlyContinue




# report status
$null = XUANQI_interactors_libraries_os_print_success @"
=)
"@ ${env:XUANQI_COLOR_MODE}
$global:LASTEXITCODE = 0
return
