#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[ \W]\$ '


# Added by Antigravity CLI installer
export PATH="/home/qrh/.local/bin:$PATH"
