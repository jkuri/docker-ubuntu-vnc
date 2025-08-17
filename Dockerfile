FROM ubuntu:plucky

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Europe/Ljubljana

RUN apt update && apt install -y tzdata && \
    rm /etc/localtime && \
    ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && \
    dpkg-reconfigure -f noninteractive tzdata

RUN apt install -y openssh-server tigervnc-standalone-server tigervnc-common cinnamon sudo primus mesa-utils mesa-vulkan-drivers dbus-x11 xterm

RUN apt install -y xinit dconf-gsettings-backend

RUN id -u ubuntu >/dev/null 2>&1 || useradd -ms /bin/bash ubuntu && \
    echo 'ubuntu:ubuntu' | chpasswd && \
    echo "ubuntu ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

RUN mkdir -p /home/ubuntu/.config/tigervnc
RUN mkdir -p /home/ubuntu/.vnc
RUN touch /home/ubuntu/.Xauthority
RUN echo ${VNC_PASSWORD:-ubuntu} | vncpasswd -f > /home/ubuntu/.vnc/passwd
RUN chmod 600 /home/ubuntu/.vnc/passwd && chown -R ubuntu:ubuntu /home/ubuntu/.vnc

RUN echo "#!/bin/sh\n\
export XDG_SESSION_DESKTOP=cinnamon\n\
export XDG_SESSION_TYPE=x11\n\
export XDG_CURRENT_DESKTOP=X-Cinnamon\n\
export LIBGL_ALWAYS_INDIRECT=0\n\
exec cinnamon-session" > /home/ubuntu/.xinitrc && \
    chown ubuntu:ubuntu /home/ubuntu/.xinitrc && chmod +x /home/ubuntu/.xinitrc

RUN mkdir -p /home/ubuntu/.config/dconf && \
    chown -R ubuntu:ubuntu /home/ubuntu/.config

COPY entrypoint.sh /usr/bin/entrypoint.sh

RUN sudo chmod +x /usr/bin/entrypoint.sh

EXPOSE 22 5901

ENTRYPOINT [ "/usr/bin/entrypoint.sh" ]
