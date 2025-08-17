FROM ubuntu:plucky

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Europe/Ljubljana

RUN apt update && apt install -y tzdata && \
    rm /etc/localtime && \
    ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && \
    dpkg-reconfigure -f noninteractive tzdata

RUN apt install -y openssh-server tigervnc-standalone-server tigervnc-common xinit sudo \
    xfce4 xfce4-goodies

RUN apt install -y dbus-x11

RUN id -u ubuntu >/dev/null 2>&1 || useradd -ms /bin/bash ubuntu && \
    echo 'ubuntu:ubuntu' | chpasswd && \
    echo "ubuntu ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

RUN mkdir -p /home/ubuntu/.config/tigervnc
RUN mkdir -p /home/ubuntu/.vnc
RUN touch /home/ubuntu/.Xauthority
RUN echo ${VNC_PASSWORD:-ubuntu} | vncpasswd -f > /home/ubuntu/.vnc/passwd
RUN chmod 600 /home/ubuntu/.vnc/passwd && chown -R ubuntu:ubuntu /home/ubuntu/.vnc

COPY entrypoint.sh /usr/bin/entrypoint.sh

RUN sudo chmod +x /usr/bin/entrypoint.sh

EXPOSE 22 5901

ENTRYPOINT [ "/usr/bin/entrypoint.sh" ]
