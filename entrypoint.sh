#!/bin/bash

sudo /etc/init.d/ssh start

export DISPLAY=:1
Xvnc :1 -geometry 1920x1080 -depth 24 -SecurityTypes VncAuth -rfbport 5901 -localhost no -PasswordFile /home/ubuntu/.vnc/passwd &
sleep 2
sudo -u ubuntu bash -c /home/ubuntu/.xinitrc &
tail -f /dev/null
