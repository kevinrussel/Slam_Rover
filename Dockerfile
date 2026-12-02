# ROS 2 Jazzy (Ubuntu 24.04 Noble) + Gazebo Harmonic + slam_toolbox + Nav2
# Host is Ubuntu 26.04, which is too new for these apt packages, so everything
# ROS/Gazebo related lives in this container.
FROM osrf/ros:jazzy-desktop

ARG USERNAME=dev
ARG UID=1000
ARG GID=1000

ENV DEBIAN_FRONTEND=noninteractive

# Core: Gazebo <-> ROS bridge, SLAM, navigation, teleop, TF debugging
RUN apt-get update && apt-get install -y --no-install-recommends \
    ros-jazzy-ros-gz \
    ros-jazzy-slam-toolbox \
    ros-jazzy-navigation2 \
    ros-jazzy-nav2-bringup \
    ros-jazzy-robot-state-publisher \
    ros-jazzy-joint-state-publisher \
    ros-jazzy-xacro \
    ros-jazzy-teleop-twist-keyboard \
    ros-jazzy-tf2-tools \
    ros-jazzy-rqt-tf-tree \
    python3-colcon-common-extensions \
    python3-rosdep \
    python3-pip \
    sudo git nano mesa-utils x11-apps \
    && rm -rf /var/lib/apt/lists/*

# Sample TurtleBot3 sim assets used by the Nav2 SLAM demo.
# Separate step and non-fatal: if the package name differs, the image still builds.
RUN apt-get update \
    && (apt-get install -y --no-install-recommends ros-jazzy-nav2-minimal-tb3-sim || true) \
    && rm -rf /var/lib/apt/lists/*

# Non-root user matching your host UID/GID so files in ./ws aren't owned by root
RUN (userdel -r ubuntu 2>/dev/null || true) \
    && (groupdel ubuntu 2>/dev/null || true) \
    && groupadd -g ${GID} ${USERNAME} \
    && useradd -m -u ${UID} -g ${GID} -s /bin/bash ${USERNAME} \
    && (usermod -aG video,render ${USERNAME} || true) \
    && echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/${USERNAME} \
    && chmod 0440 /etc/sudoers.d/${USERNAME} \
    && mkdir -p /ws/src && chown -R ${UID}:${GID} /ws

RUN echo 'source /opt/ros/jazzy/setup.bash' >> /home/${USERNAME}/.bashrc \
    && echo '[ -f /ws/install/setup.bash ] && source /ws/install/setup.bash' >> /home/${USERNAME}/.bashrc \
    && echo 'export TURTLEBOT3_MODEL=waffle' >> /home/${USERNAME}/.bashrc

USER ${USERNAME}
WORKDIR /ws
CMD ["bash"]
