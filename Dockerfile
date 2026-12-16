# syntax=docker/dockerfile:1

FROM ros:humble-ros-base

ARG USERNAME=ros
ARG USER_UID=1000
ARG USER_GID=1000

ENV DEBIAN_FRONTEND=noninteractive
SHELL ["/bin/bash", "-c"]

# --- Dev tools ---------------------------------------------------------------
RUN apt-get update && apt-get install -y --no-install-recommends \
    ros-humble-desktop \
    sudo \
    git \
    build-essential \
    cmake \
    gdb \
    python3-pip \
    python3-colcon-common-extensions \
    python3-rosdep \
    python3-vcstool \
    bash-completion \
    nano \
    less \
    && rm -rf /var/lib/apt/lists/*

# --- Robot, Vision, Navigation & BehaviorTree dependencies -------------------
RUN apt-get update && apt-get install -y --no-install-recommends \
    libgflags-dev \
    libgoogle-glog-dev \
    nlohmann-json3-dev \
    libdw-dev \
    libssl-dev \
    libsqlite3-dev \
    libzmq3-dev \
    libusb-1.0-0-dev \
    libudev-dev \
    mesa-utils \
    libgl1 \
    usbutils \
    python3-opencv \
    python3-yaml \
    ros-humble-cv-bridge \
    ros-humble-image-transport \
    ros-humble-image-transport-plugins \
    ros-humble-compressed-image-transport \
    ros-humble-image-publisher \
    ros-humble-camera-info-manager \
    ros-humble-diagnostic-updater \
    ros-humble-diagnostic-msgs \
    ros-humble-statistics-msgs \
    ros-humble-xacro \
    ros-humble-backward-ros \
    ros-humble-orbbec-camera \
    ros-humble-orbbec-description \
    ros-humble-navigation2 \
    ros-humble-nav2-bringup \
    ros-humble-cartographer \
    ros-humble-cartographer-ros \
    ros-humble-turtlebot3 \
    ros-humble-irobot-create-msgs \
    && rm -rf /var/lib/apt/lists/*

# --- User with the same UID/GID as the host ----------------------------------
RUN set -eux; \
    if [ "${USER_UID}" = "0" ]; then \
        echo "USER_UID=0 (did you run with sudo?). Use a non-root UID." >&2; exit 1; \
    fi; \
    if id -u ubuntu >/dev/null 2>&1; then userdel -r ubuntu; fi; \
    if ! getent group "${USER_GID}" >/dev/null; then \
        groupadd --gid "${USER_GID}" "${USERNAME}"; \
    fi; \
    useradd --uid "${USER_UID}" --gid "${USER_GID}" \
            --create-home --shell /bin/bash "${USERNAME}"; \
    usermod -aG dialout,video "${USERNAME}"; \
    echo "${USERNAME} ALL=(root) NOPASSWD:ALL" > "/etc/sudoers.d/${USERNAME}"; \
    chmod 0440 "/etc/sudoers.d/${USERNAME}"

# --- Workspace ---------------------------------------------------------------
USER ${USERNAME}
ENV HOME=/home/${USERNAME}
WORKDIR ${HOME}/projects

# Update rosdep as the user (the cache lives in ~/.ros)
RUN rosdep update

# Source ROS and the workspace overlay (if it has been built) in every shell
RUN echo "source /opt/ros/${ROS_DISTRO}/setup.bash" >> ~/.bashrc && \
    echo "source /usr/share/colcon_argcomplete/hook/colcon-argcomplete.bash" >> ~/.bashrc && \
    echo 'if [ -f "$ROS_WS/install/setup.bash" ]; then source "$ROS_WS/install/setup.bash"; fi' >> ~/.bashrc

# Lightweight ONNX Runtime for YOLO11n-seg inference (pin numpy<2 for ROS Humble cv_bridge/python3-opencv)
RUN sudo pip3 install --no-cache-dir "numpy<2" onnxruntime

CMD ["bash"]
