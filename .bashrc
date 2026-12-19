#!/usr/bin/env bash

# Load dotfiles
for file in ~/.{aliases,exports,completions,dotfilesrc,functions}; do
	if [[ -r "$file" ]] && [[ -f "$file" ]]; then
		# shellcheck source=/dev/null
		source "$file"
	fi
done
unset file

# .path needs HOMEBREW_PREFIX and JAVA_HOME from .exports, so it's sourced
# separately, after the loop.
# shellcheck source=/dev/null
source ~/.path

# Enable SDKMAN. Guarded: on a fresh machine the init script only exists
# once brew bundle has installed the sdkman-cli formula.
if [[ -s "${SDKMAN_DIR}/bin/sdkman-init.sh" ]]; then
	# sdkman-init.sh is not nounset-safe (it tests unset SDKMAN_* variables),
	# and install.sh sources this file under `set -u` - relax nounset while
	# sourcing it, then restore the previous state.
	_sdkman_restore_nounset=0
	if [[ $- == *u* ]]; then
		_sdkman_restore_nounset=1
		set +u
	fi
	# shellcheck source=/dev/null
	source "${SDKMAN_DIR}/bin/sdkman-init.sh"
	if [[ $_sdkman_restore_nounset -eq 1 ]]; then
		set -u
	fi
	unset _sdkman_restore_nounset
fi

# Enable direnv. Safe to run after loading dotfiles above: .exports's own
# PROMPT_COMMAND already calls _direnv_hook, and direnv's hook checks for
# that exact call before appending its own, regardless of order.
if command -v direnv > /dev/null
then
  eval "$(direnv hook bash)"
fi

# Disable automatic history appending - we'll write manually to have full
# control and only save successful commands
shopt -u histappend
