# Add any custom SH/BASH alias you may want to be in Image.

#
# Cmmand LS
#
export LS_OPTIONS='--color=auto'
eval `dircolors`
alias ls='ls $LS_OPTIONS'
alias ll='ls $LS_OPTIONS -alF'
alias l='ls $LS_OPTIONS -lA'

#
# Some more alias to avoid making mistakes:
#
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'

#
# Aliases for development
#
alias inspect-ui='ssh -L 0.0.0.0:9223:localhost:9222 localhost -N'

