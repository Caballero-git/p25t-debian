# /etc/console-setup/p25t-shifts.inc - P25T card (repo:
# debian/common/files/p25t-shifts.inc), installed by debian/common/setup.sh
# when the card has two keyboard layouts and grp:shifts_toggle.
# In sway both Shift keys switch the layouts (grp:shifts_toggle in
# /etc/default/keyboard), but ckbcomp leaves that option out of the text
# console's key map. In that key map the second layout is the modifier
# ShiftL: these two lines make Right Shift, pressed while Left Shift is
# held, lock or unlock it. So on the text consoles: Left Shift, then Right
# Shift. Loaded at boot by p25t-console-keys.service, after console-setup
# has loaded its own map.
shift keycode 54 = ShiftL_Lock
shift shiftl keycode 54 = ShiftL_Lock
