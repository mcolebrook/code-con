#FROM ubuntu:bionic
#FROM ubuntu:18.04
FROM ubuntu:24.04

ARG DEBIAN_FRONTEND="noninteractive"
ARG TIME_ZONE="Atlantic/Canary"
ARG USERNAME=user
#ARG UID=1000
ARG UID=1001
#ARG GID=1000
ARG GID=1001
#ARG CODE_SERVER_VER=3.12.0
#ARG CODE_SERVER_VER=4.2.0
ARG CODE_SERVER_VER=4.106.3

LABEL authors="Marcos Colebrook" 
#LABEL description="Container image for VS Code and CDR code-server with Development Tools"
LABEL description="Container image for VS Code, CDR code-server and Codium with Development Tools"

WORKDIR /root
ENV TZ=$TIME_ZONE \
    TEMP=/tmp 
#   DBUS_SESSION_BUS_ADDRESS="autolaunch:" \
#   LANG="en_US.UTF-8" \
#	LANGUAGE="en_US.UTF-8"

# System dependencies
RUN apt update && \
    apt install -y wget software-properties-common apt-transport-https gpg && \
    add-apt-repository universe && \
    apt update && \
    apt upgrade -y && \
    apt install -y --no-install-recommends \
        build-essential \
        dbus \
        dbus-x11 \
        gdb \
        git \
        gnome-keyring \
        iproute2 \
        # libasound2 \
        libasound2t64 \
        libatk-bridge2.0-0 \
        libcurl4 \
        libfuse2 \
        # libgconf-2-4 \
        libgdk-pixbuf2.0-0 \
        libgl1 \
        # libgl1-mesa-glx \
        libgl1-mesa-dri \ 
        # libgtk-3.0 \
        libgtk-3-0 \
        libnotify-bin \
        libsecret-1-dev \
        libssl-dev \
        libx11-dev \
        libx11-xcb-dev \
        libx11-xcb1 \
        libxkbfile-dev \
        libxft-dev \
        libxshmfence1 \
        lsb-release \
        openssh-client \
        # python-dbus \
        # python-gtk2 \
        #  python-pip \
        python3-pip \
        sudo \
        tzdata \
        unzip \
        yasm &&\
    apt autoremove -y && \
    apt clean -y && \
    rm -rf /var/lib/apt/lists/*
        
# VS Code
RUN wget -qO - https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > microsoft.gpg && \
    sudo install -D -o root -g root -m 644 microsoft.gpg /usr/share/keyrings/microsoft.gpg && \
    rm -f microsoft.gpg && \
    #echo "deb [arch=amd64 signed-by=/usr/share/keyrings/microsoft.gpg] https://packages.microsoft.com/repos/code stable main" | tee /etc/apt/sources.list.d/vscode.sources && \
    echo "Types: deb\nURIs: https://packages.microsoft.com/repos/code\nSuites: stable\nComponents: main\nArchitectures: amd64,arm64,armhf\nSigned-by: /usr/share/keyrings/microsoft.gpg" | tee /etc/apt/sources.list.d/vscode.sources && \
    apt update && \
    apt install -y code && \
    apt clean -y && \
    rm -rf /var/lib/apt/lists/* 

# wget -qO https://packages.microsoft.com/keys/microsoft.asc | apt-key add - \
# && add-apt-repository "deb [arch=amd64] https://packages.microsoft.com/repos/vscode stable main" \
#    && wget -q  https://gitlab.com/paulcarroty/vscodium-deb-rpm-repo/raw/repos/apt/pub.gpg -O- | apt-key add - \
#    && wget -q https://packages.microsoft.com/keys/microsoft.asc -O- | apt-key add - \
#    && echo 'deb [arch=amd64] https://paulcarroty.gitlab.io/vscodium-deb-rpm-repo/debs/ stable main' | tee /etc/apt/sources.list.d/vscodium.list \    
#    && add-apt-repository "deb [arch=amd64] https://paulcarroty.gitlab.io/vscodium-deb-rpm-repo/debs/ stable main" \    


# VSCodium
RUN wget -qO - https://gitlab.com/paulcarroty/vscodium-deb-rpm-repo/raw/master/pub.gpg | gpg --dearmor | dd of=/usr/share/keyrings/vscodium-archive-keyring.gpg && \
    echo "Types: deb\nURIs: https://download.vscodium.com/debs\nSuites: vscodium\nComponents: main\nArchitectures: amd64 arm64\nSigned-by: /usr/share/keyrings/vscodium-archive-keyring.gpg" | tee /etc/apt/sources.list.d/vscodium.sources && \
    apt update && \
    apt install -y codium && \
    apt clean -y && \
    rm -rf /var/lib/apt/lists/*

#    && wget -qO https://gitlab.com/paulcarroty/vscodium-deb-rpm-repo/raw/master/pub.gpg | gpg --dearmor | tee /usr/share/keyrings/vscodium-archive-keyring.gpg > /dev/null \
#    && echo 'deb [arch=amd64 signed-by=/usr/share/keyrings/vscodium-archive-keyring.gpg] https://download.vscodium.com/debs vscodium main' > /etc/apt/sources.list.d/vscodium.list \
#    && wget -qO - https://gitlab.com/paulcarroty/vscodium-deb-rpm-repo/raw/master/pub.gpg | gpg --dearmor | dd of=/usr/share/keyrings/vscodium-archive-keyring.gpg \
#    && echo -e 'Types: deb\nURIs: https://download.vscodium.com/debs\nSuites: vscodium\nComponents: main\nArchitectures: amd64 arm64\nSigned-by: /usr/share/keyrings/vscodium-archive-keyring.gpg' | tee /etc/apt/sources.list.d/vscodium.sources \

# code-server
RUN ARCH="$(dpkg --print-architecture)" && \
    wget -q "https://github.com/coder/code-server/releases/download/v${CODE_SERVER_VER}/code-server_${CODE_SERVER_VER}_${ARCH}.deb" && \
    apt install -y "./code-server_${CODE_SERVER_VER}_${ARCH}.deb" && \
    rm "code-server_${CODE_SERVER_VER}_${ARCH}.deb"
#RUN wget -q "https://github.com/cdr/code-server/releases/download/v${CODE_SERVER_VER}/code-server_${CODE_SERVER_VER}_amd64.deb"  && \
#rm "code-server_${CODE_SERVER_VER}_amd64.deb"
#    apt install "./code-server_${CODE_SERVER_VER}_amd64.deb" && \
    
COPY init-dbus.sh /usr/local/share/

RUN mkdir -p /var/run/dbus && \
    chmod 755 /usr/local/share/init-dbus.sh
#	chmod +x /usr/local/share/init-dbus.sh

RUN groupadd --gid $GID $USERNAME && \
    useradd --uid $UID --gid $GID --groups root,staff --create-home --shell /bin/bash --comment 'code user' $USERNAME && \
    echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers.d/nopasswd && \
    echo 'Defaults    env_keep += "DEBIAN_FRONTEND"' >> /etc/sudoers.d/env_keep

USER $USERNAME
ENV HOME=/home/$USERNAME
WORKDIR $HOME
ENV PATH=$PATH:$HOME/scripts

COPY --chown=user:user scripts/*.sh scripts/

ENV DONT_PROMPT_WSL_INSTALL=1
RUN code --extensions-dir .config/vscode/extensions --install-extension ms-vscode.cpptools --install-extension ms-vscode.cpptools-extension-pack && \
    codium --extensions-dir .config/vscodium/extensions --install-extension kylinideteam.cppdebug && \
    mkdir -p .config/code-server .local/share/code-server/User && \
    chmod a+x scripts/*.sh && \
    sh -c 'echo "eval \`dbus-launch --auto-syntax\`" >> /home/${USERNAME}/.bashrc'
    
    # test out this new line in next build
    #&& sh -c 'echo "export DONT_PROMPT_WSL_INSTALL=1" >> /home/${USERNAME}/.bashrc' 
    #&& sh -c 'echo "export $(dbus-launch)" >> /home/${USERNAME}/.bashrc' 
    #&& sh -c 'echo "export "$(dbus-launch)"; export NSS_USE_SHARED_DB=ENABLED" >> /home/${USERNAME}/.bashrc' 

# remove unnecessary tools to prevent cyberattacks
# https://www.docker.com/wp-content/uploads/2022/04/cheat-sheet-docker-snyk-log4shell.pdf
RUN sudo apt remove wget -y

WORKDIR $HOME/src

ENTRYPOINT [ "/usr/local/share/init-dbus.sh" ]
CMD [ "/bin/bash" ]