# Slam_Rover: ROS 2 Jazzy + Gazebo Harmonic + slam_toolbox + Nav2

Host: Ubuntu 26.04 (too new for the ROS/Gazebo apt packages), so everything runs in a
Ubuntu 24.04 (Noble) container. Your own code lives in `./ws` on the host (mounted at `/ws`).

## First time

```bash
cd ~/VS_Code/Slam_Rover
bash up.sh          # builds the image (several GB, takes a while), starts it, opens a shell
```

## Daily use

```bash
cd ~/VS_Code/Slam_Rover
xhost +local:
docker compose up -d        # start the container
docker compose exec ros bash   # a shell inside (run again for more terminals)
docker compose stop         # stop it (state kept)
docker compose down         # remove it (./ws is safe, it's on the host)
```

Sanity check you're in Noble: `cat /etc/os-release` should say `VERSION_CODENAME=noble`.

## Step 1: prove the whole stack works (TurtleBot3 demo)

Terminal 1 (inside container):

```bash
ros2 launch nav2_bringup tb3_simulation_launch.py slam:=True headless:=False
```

This starts Gazebo, spawns the robot, starts slam_toolbox and Nav2, and opens RViz.
If the Gazebo window crashes, try `headless:=True` (RViz still works), or uncomment
`LIBGL_ALWAYS_SOFTWARE=1` in `compose.yaml` and `docker compose up -d` again.

Terminal 2 (second shell inside container), drive around and watch the map grow in RViz:

```bash
ros2 run teleop_twist_keyboard teleop_twist_keyboard
```

Or in RViz click "2D Pose Estimate" once, then "Nav2 Goal" to have it drive itself.

Save the map when you're happy:

```bash
ros2 run nav2_map_server map_saver_cli -f /ws/my_map
```

## Step 2: use your own rover

Put your rover package in `ws/src/`, then:

```bash
cd /ws
rosdep update && rosdep install --from-paths src -y --ignore-src
colcon build --symlink-install
source install/setup.bash
```

Your rover needs, as a minimum:
- a 2D lidar sensor in the SDF/URDF, bridged with `ros_gz_bridge` to `/scan`
- diff-drive plugin publishing `/odom` and the `odom -> base_link` TF, with `/cmd_vel` bridged in
- `/clock` bridged from Gazebo, and `use_sim_time:=true` on every node
- a static TF `base_link -> laser` (robot_state_publisher does this from your URDF)

Then run SLAM on its own:

```bash
ros2 launch slam_toolbox online_async_launch.py use_sim_time:=true
```

If the map doesn't appear, check the TF tree first:

```bash
ros2 run tf2_tools view_frames      # want: map -> odom -> base_link -> laser
ros2 topic hz /scan
```
## How to create your own package;

``
ros2 pkg create --build-type ament_python --node-name heartbeat_node heartbeat_pkg --dependencies rclpy
``


## Gotchas

- `./ws` must exist before first start (`up.sh` creates it). Otherwise Docker creates it as root.
- If your host UID isn't 1000, edit `.env`.
- NVIDIA GPU: install `nvidia-container-toolkit` on the host and add `gpus: all` to the service.
- No `/dev/dri` (e.g. in a VM): remove the `devices:` block in `compose.yaml`.
- Pure Wayland session: `xhost +local:` works through XWayland. If windows still don't appear,
  log in with the "Ubuntu on Xorg" session.
