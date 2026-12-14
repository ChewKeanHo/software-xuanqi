# Copyright 2026 The Automaton Project Team (https://doi.org/10.5281/zenodo.23129070)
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




foreach ($_config in @(
	"XUANQI_COLOR_MODE",
	"XUANQI_DIRECTORY_BLUEPRINT",
	"XUANQI_DIRECTORY_PROJECT",
	"XUANQI_DIRECTORY_PWD",
	"XUANQI_DIRECTORY_ROOT",
	"XUANQI_DIRECTORY_WORKSPACE",
	"XUANQI_LANG",
	"XUANQI_LICENSE",
	"XUANQI_MAX_RECURSION",
	"XUANQI_OUTPUT_DIRECTORY",
	"XUANQI_OUTPUT_FILENAME",
	"XUANQI_OUTPUT_FILEPATH",
	"XUANQI_OUTPUT_PATH",
	"XUANQI_OUTPUT_STDERR",
	"XUANQI_OUTPUT_STDOUT",
	"XUANQI_OUTPUT_WORKSPACE",
	"XUANQI_RUN_WAIT_TIME",
	"XUANQI_VERSION",
	"fallback"
)) {
	switch -CaseSensitive ($_config) {
	"fallback" {
		$null = Write-Host @"
I: Testing XuanQi's Config Help API...
"@
		.\.internals\xuanqi\Start.sh.ps1 help config
		if ($LASTEXITCODE -ne 0) {
			$null = Write-Host @"
E: Execution Failed.
E: Unable to Proceed.
E: Bailing Out...
"@
			$global:LASTEXITCODE = 1
			return
		}
	} default {
		$null = Write-Host @"
I: Testing XuanQi's ${_config} Config Help API...
"@
		.\.internals\xuanqi\Start.sh.ps1 help config $_config
		if ($LASTEXITCODE -ne 0) {
			$null = Write-Host @"
E: Execution Failed.
E: Unable to Proceed.
E: Bailing Out...
"@
			$global:LASTEXITCODE = 1
			return
		}
	}}
}




# report status
$global:LASTEXITCODE = 0
return
