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
# THE SOFTWARE IS PROVIDED “AS IS” AND THE AUTHOR DISCLAIMS ALL WARRANTIES WITH
# REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF MERCHANTABILITY
# AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY SPECIAL, DIRECT,
# INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES WHATSOEVER RESULTING FROM
# LOSS OF USE, DATA OR PROFITS, WHETHER IN AN ACTION OF CONTRACT, NEGLIGENCE OR
# OTHER TORTIOUS ACTION, ARISING OUT OF OR IN CONNECTION WITH THE USE OR
# PERFORMANCE OF THIS SOFTWARE.




# execute
switch -CaseSensitive ($args[2]) {
"XUANQI_COLOR_MODE" {
	$null = . "${env:XUANQI_DIRECTORY_ROOT}\presenters\help\config\XUANQI_COLOR_MODE\start.ps1" @args
	$global:LASTEXITCODE = 0
	return
} "XUANQI_DIRECTORY_BLUEPRINT" {
	$null = . "${env:XUANQI_DIRECTORY_ROOT}\presenters\help\config\XUANQI_DIRECTORY_BLUEPRINT\start.ps1" @args
	$global:LASTEXITCODE = 0
	return
} "XUANQI_DIRECTORY_PROJECT" {
	$null = . "${env:XUANQI_DIRECTORY_ROOT}\presenters\help\config\XUANQI_DIRECTORY_PROJECT\start.ps1" @args
	$global:LASTEXITCODE = 0
	return
} "XUANQI_DIRECTORY_PWD" {
	$null = . "${env:XUANQI_DIRECTORY_ROOT}\presenters\help\config\XUANQI_DIRECTORY_PWD\start.ps1" @args
	$global:LASTEXITCODE = 0
	return
} "XUANQI_DIRECTORY_ROOT" {
	$null = . "${env:XUANQI_DIRECTORY_ROOT}\presenters\help\config\XUANQI_DIRECTORY_ROOT\start.ps1" @args
	$global:LASTEXITCODE = 0
	return
} "XUANQI_DIRECTORY_WORKSPACE" {
	$null = . "${env:XUANQI_DIRECTORY_ROOT}\presenters\help\config\XUANQI_DIRECTORY_WORKSPACE\start.ps1" @args
	$global:LASTEXITCODE = 0
	return
} "XUANQI_LANG" {
	$null = . "${env:XUANQI_DIRECTORY_ROOT}\presenters\help\config\XUANQI_LANG\start.ps1" @args
	$global:LASTEXITCODE = 0
	return
} "XUANQI_LICENSE" {
	$null = . "${env:XUANQI_DIRECTORY_ROOT}\presenters\help\config\XUANQI_LICENSE\start.ps1" @args
	$global:LASTEXITCODE = 0
	return
} "XUANQI_MAX_RECURSION" {
	$null = . "${env:XUANQI_DIRECTORY_ROOT}\presenters\help\config\XUANQI_MAX_RECURSION\start.ps1" @args
	$global:LASTEXITCODE = 0
	return
} "XUANQI_OUTPUT_DIRECTORY" {
	$null = . "${env:XUANQI_DIRECTORY_ROOT}\presenters\help\config\XUANQI_OUTPUT_DIRECTORY\start.ps1" @args
	$global:LASTEXITCODE = 0
	return
} "XUANQI_OUTPUT_FILENAME" {
	$null = . "${env:XUANQI_DIRECTORY_ROOT}\presenters\help\config\XUANQI_OUTPUT_FILENAME\start.ps1" @args
	$global:LASTEXITCODE = 0
	return
} "XUANQI_OUTPUT_FILEPATH" {
	$null = . "${env:XUANQI_DIRECTORY_ROOT}\presenters\help\config\XUANQI_OUTPUT_FILEPATH\start.ps1" @args
	$global:LASTEXITCODE = 0
	return
} "XUANQI_OUTPUT_PATH" {
	$null = . "${env:XUANQI_DIRECTORY_ROOT}\presenters\help\config\XUANQI_OUTPUT_PATH\start.ps1" @args
	$global:LASTEXITCODE = 0
	return
} "XUANQI_OUTPUT_STDERR" {
	$null = . "${env:XUANQI_DIRECTORY_ROOT}\presenters\help\config\XUANQI_OUTPUT_STDERR\start.ps1" @args
	$global:LASTEXITCODE = 0
	return
} "XUANQI_OUTPUT_STDOUT" {
	$null = . "${env:XUANQI_DIRECTORY_ROOT}\presenters\help\config\XUANQI_OUTPUT_STDOUT\start.ps1" @args
	$global:LASTEXITCODE = 0
	return
} "XUANQI_OUTPUT_WORKSPACE" {
	$null = . "${env:XUANQI_DIRECTORY_ROOT}\presenters\help\config\XUANQI_OUTPUT_WORKSPACE\start.ps1" @args
	$global:LASTEXITCODE = 0
	return
} "XUANQI_PARALLEL" {
	$null = . "${env:XUANQI_DIRECTORY_ROOT}\presenters\help\config\XUANQI_PARALLEL\start.ps1" @args
	$global:LASTEXITCODE = 0
	return
} "XUANQI_RUN_WAIT_TIME" {
	$null = . "${env:XUANQI_DIRECTORY_ROOT}\presenters\help\config\XUANQI_RUN_WAIT_TIME\start.ps1" @args
	$global:LASTEXITCODE = 0
	return
} "XUANQI_VERSION" {
	$null = . "${env:XUANQI_DIRECTORY_ROOT}\presenters\help\config\XUANQI_VERSION\start.ps1" @args
	$global:LASTEXITCODE = 0
	return
} default {
	XUANQI_interactors_libraries_os_print_info @"
$(
	## trademark header
	XUANQI_interactors_responses_trademarks_get_header `
		${env:XUANQI_VERSION} `
		${env:XUANQI_LICENSE}
)
$(
	## content by language
	switch (${env:XUANQI_LANG}) {
	default {
		# default to 'en'
		XUANQI_interactors_libraries_encodings_text_read_file_with_license_header `
			"${env:XUANQI_DIRECTORY_ROOT}\entities\i18n\help\config\en.txt" `
	}}
)
"@ ${env:XUANQI_COLOR_MODE}
}}




# report status
$global:LASTEXITCODE = 0
return
