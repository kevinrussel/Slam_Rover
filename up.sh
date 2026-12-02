#!/usr/bin/env bash
# Build (first time), start the container, and drop into a shell.
# Run from the project folder:  bash up.sh
set -e
cd "$(dirname "$0")"

mkdir -p ws/src                 # create as YOU, so Docker doesn't make it root-owned
xhost +local: >/dev/null        # let container GUI apps (Gazebo, RViz) draw on your display

HOST_UID=$(id -u) HOST_GID=$(id -g) docker compose up -d --build
docker compose exec ros bash
