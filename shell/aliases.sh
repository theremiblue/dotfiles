export CLICOLOR=1
export LSCOLORS=ExFxBxDxCxegedabagacad

alias ls='ls --color=auto -lt'

alias grep='grep --color=auto'

ls_base_="ls -lAh --time-style=long-iso"

alias lsl="$ls_base_ --sort=name --group-directories-first"
alias lslt="$ls_base_ -t"
unset ls_base_

