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
#	`XUANQI_interactors_libraries_os_format_lang` is to format a given
#	language code to a compliant format.
#
#	This function always return in '[ISO639-SET1/2]{-[ISO15924-CODE]}'
#	format. When the ISO15924-CODE is made available, the dash '-' prefix
#	is chosen instead of the underscore. The decision is mainly for
#	complying to the complete locale standardization format:
#		'[ISO639-SET1/2]{-[ISO15924-CODE]}{_[ISO3166-1-A2]}'
#
#	Since this function is always about the language code, the optional
#	'{_[ISO3166-1-A2]}' is always stripped.
# Parameters:
#	(1) Language ID		The input language ID to format.
# Outputs:
#	(1) Language ID		The formatted language ID in
#				'[ISO639-SET1/2]{-[ISO15924-CODE]}' format.
# Exit Codes:
#	'0' means ok; error or mismatched otherwise.
#	'0'
#		* means ok.
function XUANQI_interactors_libraries_os_format_lang {
	param(
		[string]$____language_id
	)


	# execute
	$____runtime_lang = $____language_id
	switch -Regex -CaseSensitive ($____runtime_lang) {
	"^$" {
		## ''
		$____runtime_lang="en"
		break
	} "^[a-zA-Z][a-zA-Z]_[a-zA-Z][a-zA-Z][a-zA-Z][a-zA-Z]_[a-zA-Z][a-zA-Z]$" {
		## e.g. 'zh_Hans_MY'
		$____runtime_lang = $____runtime_lang -creplace '_[^_]*$', ''
		$____runtime_lang = $____runtime_lang -creplace '_', '-'
		break
	} "^.*_.*_.*$" {
		## e.g. 'zh_Hans_MY'
		$____runtime_lang = $____runtime_lang -creplace '_[^_]*$', ''
		$____runtime_lang = $____runtime_lang -creplace '_', '-'
		break
	} "^[a-zA-Z][a-zA-Z]-[a-zA-Z][a-zA-Z][a-zA-Z][a-zA-Z]_[a-zA-Z][a-zA-Z]$" {
		## e.g. 'zh-Hans_MY'
		$____runtime_lang = $____runtime_lang -creplace '_[^_]*$', ''
		break
	} "^.*-.*_.*$" {
		## e.g. 'zh-Hans_MY'
		$____runtime_lang = $____runtime_lang -creplace '_[^_]*$', ''
		break
	} "^[a-zA-Z][a-zA-Z]_[a-zA-Z][a-zA-Z]$" {
		## e.g. 'zh_MY'
		$____runtime_lang = $____runtime_lang -creplace '_[^_]*$', ''
		break
	} "^.*_[A-Z][A-Z]$" {
		## e.g. 'zh_MY'
		$____runtime_lang = $____runtime_lang -creplace '_[^_]*$', ''
		break
	} "^[a-zA-Z][a-zA-Z]_[a-zA-Z][a-zA-Z][a-zA-Z][a-zA-Z]$" {
		## e.g. 'zh_Hans'
		$____runtime_lang = $____runtime_lang -creplace '_', '-'
		break
	} "^.*_.*$" {
		## e.g. 'zh_Hans'
		$____runtime_lang = $____runtime_lang -creplace '_', '-'
		break
	} "^[a-zA-Z][a-zA-Z]-[a-zA-Z][a-zA-Z][a-zA-Z][a-zA-Z]-[a-zA-Z][a-zA-Z]$" {
		## e.g. 'zh-Hans-MY'
		$____runtime_lang = $____runtime_lang -creplace '-[^-]*$', ''
		break
	} "^.*-.*-.*$" {
		## e.g. 'zh-Hans-MY'
		$____runtime_lang = $____runtime_lang -creplace '-[^-]*$', ''
		break
	} "^[a-zA-Z][a-zA-Z]-[a-zA-Z][a-zA-Z][a-zA-Z][a-zA-Z]$" {
		## e.g. 'zh-Hans'
		break
	} "^[a-zA-Z][a-zA-Z]-[a-zA-Z][a-zA-Z]$" {
		## e.g. 'zh-MY'
		$____runtime_lang = $____runtime_lang -creplace '-[^-]*$', ''
		break
	} "^.*-[A-Z][A-Z]$" {
		## e.g. 'zh-MY'
		$____runtime_lang = $____runtime_lang -creplace '-[^-]*$', ''
		break
	} "^.*-.*$" {
		## e.g. 'zh-Hans'
		break
	} "^C$" {
		## 'C'
		$____runtime_lang="en"
		break
	} "^POSIX$" {
		## 'POSIX'
		$____runtime_lang="en"
		break
	} "^[a-zA-Z][a-zA-Z]$" {
		## e.g. 'zh'
		break
	} default {
		## random string
		$____runtime_lang="en"
		break
	}}


	# report status
	$global:LASTEXITCODE = 0
	return $____runtime_lang
}




# report import status
$global:LASTEXITCODE = 0
return
