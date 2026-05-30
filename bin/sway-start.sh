#!/usr/bin/env zsh

# /etc/greetd/config.toml
#
# [terminal]
# vt = 1
#
# [default_session]
# command = "tuigreet --time --remember --asterisks --cmd '/home/nd/.local/bin/sway-start.sh 2>&1 | tee /tmp/swaylog'"
# user = "greeter"

exec sway > /tmp/swaylog 2>&1
