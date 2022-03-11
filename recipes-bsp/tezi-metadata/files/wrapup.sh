#!/bin/sh

# https://developer.toradex.com/knowledge-base/toradex-easy-installer-detailed-manual#Auto_Reboot
#
#   After flashing has finished, the dialog as with regular flashing will be shown. This is useful for the operator to
#   know that the image has been successfully installed. Note that although there are options to interact, there is no
#   interaction needed: The operator can safely turn off the module at that point. If an automatic reboot is required,
#   the wrapup_script can be extended with the reboot command or gracefull power off.

# Option 1 - Power off (Mainly for production, where after flashing the board, we will shutdown the board and send this
#            board to production floor to integrate this board in to physical product box. It will be rebooted there.
#poweroff --poweroff

# Option 2 - Development purpose, we will reboot instantly once flash is done.
#
reboot -f
exit 0
