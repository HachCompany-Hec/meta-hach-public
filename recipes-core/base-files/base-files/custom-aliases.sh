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

lsdevport ()
{
  if [ -z ${1} ]; then
    echo -e "Error: no CDI port specified. Should be ${FUNCNAME} [cdi_p1|cdi_p2]."
  else
    PORT=${1}
    if [ "cdi_p1" == ${PORT} ] || [ "cdi_p2" == ${PORT} ]; then
    #show the device connected to the port argument
      for MAC_ADDR in `bridge fdb show dev ${PORT} | grep 'self' | cut -c -17`
      do
        echo -e " "
        echo -e "Device at ${MAC_ADDR} "
        IP_ADDR=$(ip neigh show dev br_cdi | grep ${MAC_ADDR} | cut -d " " -f 1)
        if [ -z ${IP_ADDR} ]; then
          echo -e "is a pass-through device (switch|bridge|etc)"
        else
          echo -e "IPv4: ${IP_ADDR}"
          lsdevtable | grep ${IP_ADDR}
        fi
      done
    else
      echo -e "${PORT} is not a CDI port. Should be ${FUNCNAME} [cdi_p1|cdi_p2]."
    fi
  fi
}
