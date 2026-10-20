# syntax=docker/dockerfile:1

# Base image: official OSRF image with Ubuntu 22.04 + ROS 2 Humble desktop (rviz2, rqt, ...)
# Alternatives: ros:humble-ros-base (smaller, no GUI), osrf/ros:humble-desktop-full (adds Gazebo Classic etc.)
FROM osrf/ros:humble-desktop

# Pass these at build time so the container user matches your host user
ARG USERNAME=ros
ARG USER_UID=1000
ARG USER_GID=1000

ENV DEBIAN_FRONTEND=noninteractive
SHELL ["/bin/bash", "-c"]

# --- Dev tools ---------------------------------------------------------------
RUN apt-get update && apt-get install -y --no-install-recommends \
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

# --- User with the same UID/GID as the host ----------------------------------
# Ubuntu 24.04 based images ship a default user "ubuntu" with UID/GID 1000 (22.04 does not).
# The guard below removes it if present, so it cannot clash with a host user that has UID 1000.
RUN set -eux; \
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

# The ROS images already ran "rosdep init"; the user only needs the update
RUN rosdep update

# Source ROS and the workspace overlay (if it has been built) in every shell
RUN echo "source /opt/ros/${ROS_DISTRO}/setup.bash" >> ~/.bashrc && \
    echo "source /usr/share/colcon_argcomplete/hook/colcon-argcomplete.bash" >> ~/.bashrc && \
    echo 'if [ -f "$ROS_WS/install/setup.bash" ]; then source "$ROS_WS/install/setup.bash"; fi' >> ~/.bashrc

CMD ["bash"]