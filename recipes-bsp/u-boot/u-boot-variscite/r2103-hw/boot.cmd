# This is the custom section of the boot script for Rialto

# GPIO Setting Section:
# Note: The IMX8MP uses a global numbering scheme for GPIOs. Each GPIO bank has 32 pins, and the numbering starts 
# from GPIO1_IO00. Thus global_gpio_num =(bank_num − 1) * 32 + pin_num

# Set PWMA pin (GPIO5_5) to high at boot for backlight control (((5-1)*32)+5=133)
gpio set 133

# Other Product specific commands:
# ToDo: Add any other product specific commands here

# This is the universal section of the boot script for all products
run loadimage
run mmcboot