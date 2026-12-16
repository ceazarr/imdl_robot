  
    # IMDL Robot
                 
    Unified Docker + ROS 2 Humble workspace for the IMDL robot. All subsystems live under `system_ws/src/` as
    Git submodules and build inside a single container.
                                                        
    ## Quick Start
    
    ### 1. Clone (with all submodules)
    ```bash
    git clone --recurse-submodules https://github.com/ceazarr/imdl_robot.git
    cd imdl_robot
  
  (If you already cloned without --recurse-submodules, run git submodule update --init --recursive.)
  
  2. Build & Start the Container 
  
    make build    # Build the unified ROS 2 Humble Docker image
    make up       # Start the container in the background
    make colcon   # Build all ROS 2 packages in system_ws/
    make bash     # Open a shell inside the container 
  
  Other useful commands: make stop, make down.
  
  Repository Layout
  
   Path                                           │ Submodule / Purpose
  ────────────────────────────────────────────────┼────────────────────────────────────────────────────────────
   Dockerfile, docker-compose.yml, Makefile, .env │ Unified ROS 2 Humble container & hardware passthrough
                                                  │ (ROS_DOMAIN_ID=4, rmw_fastrtps_cpp)
   system_ws/src/orchestration                    │ Behavior Trees (operation_tree + BehaviorTree.CPP)
   system_ws/src/perception                       │ RGB-D YOLO11n-seg cube detection (cube_vision_pkg)
   system_ws/src/navigation                       │ LiDAR mapping & Nav2 (navigation)
   system_ws/src/easy_dynamixel_control           │ 2-DoF arm + gripper Arduino/Dynamixel ROS 2 bridge
                                                  │ (servo_bridge)
  
  Notes
  
  • Submodule updates: Run git submodule update --remote --merge to pull the latest commits from submodules. 
  • Hardware access: USB/serial devices (/dev/ttyUSB*, /dev/ttyACM*, Orbbec camera) are passed through       
  automatically. For the Orbbec Gemini 2 camera, install host udev rules once (see 
  system_ws/src/perception/README.md).
  • GUI / RViz2: Linux X11 (/tmp/.X11-unix) is used by default. On WSL2/WSLg, set 
  X11_SOCKET=/run/desktop/mnt/host/wslg/.X11-unix in .env.
  • Subsystem docs: See each submodule's own README.md for package-specific launch commands and topics.
        
