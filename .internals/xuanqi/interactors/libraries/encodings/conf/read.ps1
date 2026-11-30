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




# Description:
#	`XUANQI_interactors_libraries_encodings_conf_read` is to parse a given
#	configuration file or directory path into the current runtime for
#	extending environment variables in execution. This function will
#	judiciously reject the following cases:
#		(1) Incompatible file extension (e.g. not '.conf').
#		(2) Filename containing '_test[.ext]' test script suffix. The
#			'[.ext]' is optional so directory with '_test' suffix
#			is also affected.
#		(3) Filename containing '.' hidden file prefix.
#		(4) Filename containing '~' prefix, `.tmp` suffix, or '.temp'
#			suffix indicating a temporary file directory.
#		(5) Variable name begins with number (0-9).
#		(6) Variable name has lowercase 'a-z'.
#		(7) Variable name is not ASCII 'A-Z' and Underscore '_' only.
#		(8) Dangling entry (no closer) at the end-of-file (EOF).
#		(9) Variable name is one of the restricted list entry.
#
#	This function **ALWAYS** overwrite the existing variables including
#	among the '.conf' files themselves where the last one survives. Hence,
#	perform variable backups and restorations before calling this function.
#
#	The .conf file format is as follows:
#			# comment
#			[KEY_NAME_1] = """
#			[VALUE LINE 1]
#			[VALUE LINE 2]
#			...
#			"""
#
#			[KEY_NAME_2] = """
#			[VALUE LINE 1]
#			[VALUE LINE 2]
#			...
#			"""
#
#			...
#	*	Comment indicator is '#' and anything after are discarded except
#		when it is part of value.
#	*	The delimiter for opener is ' = """' (space included).
#	*	The delimiter for closer is '"""'.
#	*	A correct key name is uppercase ASCII 'A-Z', underscore
#		separator ('_'), and not begin with number ('0-9'). Example:
#			'LONG_NAME_HERE_1'
#	*	Value is the next line after a valid opener.
#	*	Multi-lines value is supported.
#	*	Any invalid character outside a valid entry is ignored.
#
#	A restricted list in a multi-line string format is accepted for
#	restricting one or more environment variables from being overwritten.
#	They are **STRICTLY** rejected as invalid. Only the following variables
#	are built-in for security measures:
#		* IFS (shell)
#		* UID (shell)
#		* EUID (shell)
#		* LD_PRELOAD (shell)
#		* BASH_ENV (shell)
#		* ENV (shell)
#		* PROMPT_COMMAND (shell)
#		* PATH (shell)
#		* HOME (shell)
#		* XDG_CONFIG_HOME (shell)
#		* XDG_DATA_HOME (shell)
#		* DOTNET_STARTUP_HOOKS (powershell)
#		* PSMODULEPATH (powershell)
#
#	When the given path is a directory, this function can scan it both
#	recursively and non-recursively with safety level.
#
#	This function's guarantees hold under the caller's default shell option
#	state. Callers running 'set -e', 'set -f', or non-default globbing
#	options are out of scope.
# Parameters:
#	(1) Path			REQUIRED.
#					The path to read from. It can be a file
#					or directory.
#	(2) Restricted List		OPTIONAL.
#					Restricted variable list. Only variable
#					name is suffice.
#
#					One variable per line. Each line is
#					separated by newline ('\n').
#	(3) Recursive Depth		OPTIONAL.
#					The depth of recursive levels below the
#					given path. in base-10 number data type.
#
#					Set '0' to disable recursiveness or '10'
#					for 10-levels deep.
#
#					Default is '10'.
# Outputs:
#	(1) Parsed Variables		The variables are implicitly parsed.
#	(2) Error Conf Path		The conf filepath containing an error.
#					Empty when successful.
# Exit Codes:
#	'0'
#		*	means ok.
#	'1'
#		*	means the given path is empty.
#	'2'
#		*	means the given path or the conf itself is invalid
#			(e.g. not a file or a directory).
#		*	means the given recursive depth is invalid (e.g. not a
#			valid whole number).
#	'3'
#		*	means there are errors in parsing execution.
function XUANQI_interactors_libraries_encodings_conf_read {
	param (
		[string]$____path,
		[string]$____restricted_list,
		[string]$____recursive_depth
	)


	$global:____xuanqi_load_nest = [int]$global:____xuanqi_load_nest + 1
	try {
		# validate inputs
		if ([string]::IsNullOrEmpty($____path)) {
			$global:LASTEXITCODE = 1
			return
		}

		$____runtime_parse_target = $____path
		$____runtime_node_info = Get-Item `
					-LiteralPath $____runtime_parse_target `
					-Force `
					-ErrorAction SilentlyContinue
		if (
			($null -ne $____runtime_node_info) -and
			($____runtime_node_info.LinkType -in @('SymbolicLink', 'Junction'))
		) {
			## resolve symbolic link
			$____runtime_link = $null
			try {
				$____runtime_link = $____runtime_node_info.Target |
							Select-Object -First 1
			} catch {
			}
			if ([string]::IsNullOrEmpty($____runtime_link)) {
				$global:LASTEXITCODE = 2
				return
			}

			if (-not [System.IO.Path]::IsPathRooted($____runtime_link)) {
				$____runtime_link = Join-Path `
					([System.IO.Path]::GetDirectoryName($____runtime_node_info.FullName)) `
					$____runtime_link
			}

			$____runtime_parse_target = [System.IO.Path]::GetFullPath($____runtime_link)
		}

		if (
			(-not ( Test-Path -LiteralPath $____runtime_parse_target `
						-PathType Container `
			)) -and
			(-not (Test-Path -LiteralPath $____runtime_parse_target `
						-PathType Leaf `
			))
		) {
			# not a file or directory
			$global:LASTEXITCODE = 2
			return
		}

		$____runtime_parse_target = $____runtime_parse_target -replace '[\\/]*$', ''
		if (
			([string]::IsNullOrEmpty($____runtime_parse_target)) -or
			($____runtime_parse_target -match '^[A-Za-z]:$')
		) {
			# '/' or drive root input - refuse to scan the filesystem root
			$global:LASTEXITCODE = 2
			return
		}

		switch -Regex -CaseSensitive ($____recursive_depth) {
		'\A\z' {
			# unspecified - use default
			$____runtime_depth = [int64]10
		} '[^0-9]|\A0[0-9]' {
			# not a whole number
			$global:LASTEXITCODE = 2
			return
		} default {
			# whole number value
			try {
				$____runtime_depth = [int64]$____recursive_depth
			} catch {
				# overflow
				$global:LASTEXITCODE = 2
				return
			}
		}}


		# execute
		:loop foreach ($____runtime_parse_item in (
			Get-ChildItem `
				-LiteralPath $____runtime_parse_target `
				-ErrorAction SilentlyContinue
		)) {
			if (-not (Test-Path -LiteralPath $____runtime_parse_item)) {
				## broken node
				continue loop
			}

			## resolve symbolic link
			$____runtime_parse_item_info = Get-Item `
				-Force `
				-LiteralPath $____runtime_parse_item `
				-ErrorAction SilentlyContinue
			if (
				($null -ne $____runtime_parse_item_info) -and
				($____runtime_parse_item_info.LinkType -in @('SymbolicLink', 'Junction'))
			) {
				$____runtime_parse_item_link = $null
				try {
					$____runtime_parse_item_link = `
						$____runtime_parse_item_info.Target `
							| Select-Object -First 1
				} catch {
				}
				if ([string]::IsNullOrEmpty($____runtime_parse_item_link)) {
					continue loop
				}

				if (-not [System.IO.Path]::IsPathRooted($____runtime_parse_item_link)) {
					$____runtime_parse_item_link = Join-Path `
						([System.IO.Path]::GetDirectoryName( `
							$____runtime_parse_item_info.FullName)) `
						$____runtime_parse_item_link
				}
				$____runtime_parse_item = `
					[System.IO.Path]::GetFullPath($____runtime_parse_item_link)
			}

			## reject common patterns
			$____runtime_parse_item_filename = Split-Path -Leaf $____runtime_parse_item
			switch -Wildcard -CaseSensitive ($____runtime_parse_item_filename) {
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
			if (
				Test-Path -PathType Container `
					-LiteralPath $____runtime_parse_item
			) {
				if ($____runtime_depth -le 0) {
					## arrived at limited level
					continue loop
				}

				$____runtime_error = . XUANQI_interactors_libraries_encodings_conf_read `
						$____runtime_parse_item `
						$____restricted_list `
						([string]($____runtime_depth - 1))
				$____runtime_depth = $____runtime_depth + 1
				switch ($global:LASTEXITCODE) {
				0 {
					### good - do nothing
				} 4 {
					Write-Output $____runtime_error
					$global:LASTEXITCODE = 4
					return
				} default {
					Write-Output $____runtime_error
					$global:LASTEXITCODE = 3
					return
				}}

				continue loop
			} elseif (
				-not (
					Test-Path -PathType Leaf `
						-LiteralPath $____runtime_parse_item
				)
			) {
				## not a file
				continue loop
			}

			## it is a file
			switch -Wildcard -CaseSensitive ($____runtime_parse_item) {
			'*.conf' {
				## accepted
			} default {
				### not a conf file
				continue loop
			}}

			## ensure the file is readable
			## IMPORTNAT: Windows does not have a way to check it.
			try {
				$____runtime_lines = @(
					Get-Content `
						-LiteralPath $____runtime_parse_item `
						-ErrorAction Stop
				)
			} catch {
				### error - unreadable file
				Write-Output $____runtime_parse_item
				$global:LASTEXITCODE = 3
				return
			}

			## all good - parse now
			$____runtime_parse_state = "opener"
			$____runtime_parsed_key = ""
			$____runtime_parsed_value = ""
			:loop foreach($____runtime_line in (
				Get-Content -LiteralPath $____runtime_parse_item
			)) {
				# clean CR if any
				$____runtime_line = $____runtime_line -replace '\r$', ''

				switch ($____runtime_parse_state) {
				"opener" {
					switch -Wildcard `
						-CaseSensitive (
							$____runtime_line `
								-replace `
								'#.*$', `
								''
					) {
					"" {
						### comment - do nothing
					} '* = """' {
						### opener
						$____runtime_parse_state = "content"
						$____runtime_parsed_key = $____runtime_line `
							-replace ' = .*$', ''

						switch -Regex `
							-CaseSensitive (
								$____runtime_parsed_key
						) {
						'^$' {
							### error - invalid name
							Write-Output $____runtime_parse_item
							$global:LASTEXITCODE = 3
							return
						} '[a-z]' {
							### error - invalid name
							Write-Output $____runtime_parse_item
							$global:LASTEXITCODE = 3
							return
						} '^[0-9].*' {
							### error - invalid name
							Write-Output $____runtime_parse_item
							$global:LASTEXITCODE = 3
							return
						} '[^A-Z_0-9]' {
							### error - invalid name
							Write-Output $____runtime_parse_item
							$global:LASTEXITCODE = 3
							return
						} '^IFS$' {
							### error - restricted variable
							Write-Output $____runtime_parse_item
							$global:LASTEXITCODE = 3
							return
						} '^UID$' {
							### error - restricted variable
							Write-Output $____runtime_parse_item
							$global:LASTEXITCODE = 3
							return
						} '^EUID$' {
							### error - restricted variable
							Write-Output $____runtime_parse_item
							$global:LASTEXITCODE = 3
							return
						} '^LD_PRELOAD$' {
							### error - restricted variable
							Write-Output $____runtime_parse_item
							$global:LASTEXITCODE = 3
							return
						} '^BASH_ENV$' {
							### error - restricted variable
							Write-Output $____runtime_parse_item
							$global:LASTEXITCODE = 3
							return
						} '^ENV$' {
							### error - restricted variable
							Write-Output $____runtime_parse_item
							$global:LASTEXITCODE = 3
							return
						} '^PROMPT_COMMAND$' {
							### error - restricted variable
							Write-Output $____runtime_parse_item
							$global:LASTEXITCODE = 3
							return
						} '^PATH$' {
							### error - restricted variable
							Write-Output $____runtime_parse_item
							$global:LASTEXITCODE = 3
							return
						} '^HOME$' {
							### error - restricted variable
							Write-Output $____runtime_parse_item
							$global:LASTEXITCODE = 3
							return
						} '^XDG_CONFIG_HOME$' {
							### error - restricted variable
							Write-Output $____runtime_parse_item
							$global:LASTEXITCODE = 3
							return
						} '^XDG_DATA_HOME$' {
							### error - restricted variable
							Write-Output $____runtime_parse_item
							$global:LASTEXITCODE = 3
							return
						} '^DOTNET_STARTUP_HOOKS$' {
							### error - restricted variable
							Write-Output $____runtime_parse_item
							$global:LASTEXITCODE = 3
							return
						} '^PSMODULEPATH$' {
							### error - restricted variable
							### (Windows: collides with the
							### case-insensitive 'PSModulePath')
							Write-Output $____runtime_parse_item
							$global:LASTEXITCODE = 3
							return
						} default {
							### good case - do nothing
						}}

						switch -WildCard -CaseSensitive ($____restricted_list) {
						"*${____runtime_parsed_key}*" {
							### error - restricted variable
							Write-Output $____runtime_parse_item
							$global:LASTEXITCODE = 3
							return
						} default {
							### good case - do nothing
						}}
					} default {
						### do nothing
					}}
				} "content" {
					switch -CaseSensitive ($____runtime_line) {
					'"""' {
						### closer
						### clean up value (additional newline)
						$____runtime_parsed_value = $____runtime_parsed_value `
							-replace '\n$', ''

						### export the environment variable
						[Environment]::SetEnvironmentVariable(
							$____runtime_parsed_key,
							$____runtime_parsed_value,
							'Process'
						)

						### all good - set to opener again for
						### chained values
						$____runtime_parse_state = "opener"
						$____runtime_parsed_key = ""
						$____runtime_parsed_value = ""
					} default {
						$____runtime_parsed_value = `
							"${____runtime_parsed_value}${____runtime_line}`n"
					}}
				} default {
				}}
			}

			## error - dangling entry
			switch ($____runtime_parse_state) {
			"content" {
				Write-Output $____runtime_parse_item
				$global:LASTEXITCODE = 3
				return
			} default {
			}}
		}
	} finally {
		if (-not (Test-Path Variable:\global:____xuanqi_load_nest)) {
			$global:____xuanqi_load_nest = 0
		}

		$global:____xuanqi_load_nest = [int]$global:____xuanqi_load_nest - 1
		if ($global:____xuanqi_load_nest -le 0) {
			## outermost call: parent still needs its variables
			Remove-Variable -ErrorAction SilentlyContinue -Name `
				____runtime_*,
				____test_path,
				____recursive_depth,
				____path
			Remove-Variable -ErrorAction SilentlyContinue `
				-Scope Global `
				-Name ____xuanqi_load_nest
		}
	}


	# report status
	$global:LASTEXITCODE = 0
	return
}




# report import status
$global:LASTEXITCODE = 0
return
