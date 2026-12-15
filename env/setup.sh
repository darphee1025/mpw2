#!/usr/bin/env bash
# Works when sourced by either bash or zsh, from any current directory.
if [[ -n ${ZSH_VERSION:-} ]]; then
    _setup_source=${(%):-%N}
else
    _setup_source=${BASH_SOURCE[0]}
fi
export PROJECT="$(cd "$(dirname "$_setup_source")/.." && pwd)"
alias cdtop='cd "$PROJECT";ll'
alias cdrtl='cd "$PROJECT/rtl";ll'
alias cdhdl='cd "$PROJECT/hdl";ll'
alias cdtb='cd "$PROJECT/tb";ll'
alias cddoc='cd "$PROJECT/doc";ll'
alias cdresult='cd "$PROJECT/build";ll'
unset _setup_source
