# ROS Fundamentals

# Part 1

## Q1. What is ROS? Why do robotics engineers use it instead of developing everything from scratch?

- ROS = Robotics Operating System, it is NOT a really OS is like a layer that connect between the software and hardware.
- building from scratch will cost a lot of time, for example we need to build the method of connection between 2 parts (like the sensors and the motors), but ROS gives us a built-in structure like ready to use methods for communication between parts (like topics and servicses)
- ROS split the system each part will represent as (node)

## Q2. What is a ROS node? Give three examples of nodes that could exist in a mobile robot.

- Node = we split the whole systems into parts each part has a specifc function or program, this funtion is Node, so we don't build all function in 1 full program.

- examples:
    - LiDAR Node: read distance measurements form the sensor
    - Camera Node: capture images from camera
    - Motor Control Node: controls the robot's motors (move forward, turn, and stop)

## Q3. What is the difference between a publisher and a subscriber in ROS?

- publisher: node that sends data on a Topic.
- subscriber: node that receives data from a Topic published by another node.

## Q4. Which communication mechanism is more suitable for each of the following, Topic or Service? Explain why.

- Topic: method for sending data continuously without waiting for a response / asynchronous
- Service: method for communication using **requset** and **respons**, send data (requset) and wait for the respns / can be both synchronous and asynchronous 


- **Topic:** Continuously publishing camera images. | Continuously data
- **Service:** Requesting the battery percentage once. | Request, Response
- **Topic:** Continuously publishing the robot's position. | Continuously data
- **Service:** Requesting a robot to reset its configuration. | Request, Response

## Q5. State whether each statement is True or False and correct the false statements.

- A ROS topic can have multiple subscribers
    - **True:** topic can have 1-to-1 / 1-to-many / many-to-many
- UDP guarantees the delivery of every packet
    -  **False:** UDP does not guarantee Or TCP guarantees
- TCP establishes a connection before transferring data
    - **True:** TCP makes sure there is a receiver ready to receive data before sending it.
- A ROS node can be both a publisher and a subscriber
    - **True:** node can send data on topic and receive data from anther topic.
- ROS services are designed primarily for continuous data streaming
    - **False:** topics are designed for continuous data streaming, while Services are designed for Request/Response communication.


# Part 2


## Q6. Explain the difference between topic-based communication and service-based communication in terms of:
| Point | Topics | Services |
| - | - | - |
| Communication | Publisher / Subscriber | Client / Server |
| Response | No direct response / continuous data | Request / Response |
| Applications | LiDAR, camera | Reset sensor, turn ON/OFF |


## Q7. Compare TCP and UDP by completing the following table.
| Feature | TCP | UDP |
| - | - | - |
| Connection establishment | Required / connection-oriented| Not required (connectionless) |
| Guaranteed delivery under normal connection operation | Yes | No |
| Packet ordering | Guaranteed | not guaranteed |
| Retransmission | Yes | No |
| Communication overhead | high | low |



## Q8. A LiDAR sensor generates 20 scans every second. Three different nodes need to receive these scans:

```
                 ( LiDAR Node )
                 publisher, 20 Hz
                        |
                        |  publishes
                        v
                  [topic /scan ]
                        |
        +---------------+---------------+
        |               |               |
        v               v               v
( Localization )   ( Mapping )   ( Obstacle Detection )
   subscriber       subscriber        subscriber

Each subscriber receives all 20 scans per second.
```


## Q9. What is DDS, and what role does it play in ROS 2? Can two ROS 2 nodes running on different computers communicate with each other? Explain.

1. DDS (Data Distribution Service) It is the layer that allows nodes to exchange data without needing to know the details of how they are connected to one another.

2. ROS 2 uses DDS as its communication middleware
- discovering nodes automatically
- transferring data between nodes.
- supporting communication between computers

3. yes because DDS works over the network so a node on computer A can publish and a node on computer B can subscribe
    - both computers are on the **same network**
    - both use the same `ROS_DOMAIN_ID`


## Q10. Live camera images over an unreliable wireless network

1. **TCP:**
    - TCP resends every lost packet and keeps the order
    - new images must wait until the lost one is resent
    - delay and freez 

2. **UDP**
    - UDP does not resend lost packets
    - some images are lost or broken but the next images arrive right away
    - less delay but some frame missing 

3. **Preferred: UDP**
    - for live video an old image is useless we want the **latest** one
    - losing one frame is OK because a new frame comes a few milliseconds later

# Part 3
## Q11: 
1. What happens if the mapping node crashes?
    - mapping node is no longer receiving data
    - localization and obstacle detection continue to work normally
    - each subscriber independentt so the failure of one does not cause the other node to stop

2. What happens if the LiDAR node crashes?
    - the publisher stops sending data
    - `/scan` no longer receives new data
    - all subscribers stop receiving new scans

3. Can another subscriber join the /scan topic while the system is running?
    - yes, DDS discovers the new node automatically
    - no need to restart the LiDAR node or the other nodes


## Q12: A robot continuously receives velocity commands from a controller. A network delay causes an old velocity command to arrive after a newer command.

1. Why could this be dangerous?
    - the robot executes an **old** command instead of the latest one

2. How could TCP and UDP behave differently
    - TCP: 
        - keeps the order so the old command can't arrive after the new one
        - but if pucket lost, will wait until resend -> delay and late.

    - UDP:
        - does not keep the order command  the old command can arrive after the new one

3. Why might guaranteed delivery alone be insufficient?
    - in real-time robots, a command that arrives **late** is a **wrong** command
    - newest command on right time more important
    - some ideas to solve this problems:
        - add a **timestamp** to each command and ignore old ones
        - if no new command arrives for a short time stop the robot


## Q13: Two ROS 2 robots are connected to the same Wi-Fi network. Each robot runs its own camera, localization and navigation nodes


1. How can nodes on different robots discover each other?
    - DDS finds nodes automatically on the same network
    - both robots use the same `ROS_DOMAIN_ID` (default 0) so they see each other with no setup

2. What problem could occur if both publish to the same topic name?
    - the data of the two robots gets **mixed** on one topic
    - worse: robot 1 can execute a  command meant for robot 2

3. How would you organize their communication?
    - give each robot its own **namespace**:
        - robot 1: `/robot1/scan`
        - robot 2: `/robot2/scan`
    - if the robots don't need to talk at all: give each one a **different `ROS_DOMAIN_ID`** (for example 1 and 2)
    - if they need to share something (for example their positions) we will use one shared topic




## Q14. Incorrect or oversimplified statements
1. Topics are always asynchronous -> **mostly true, but oversimplified**
    - the publisher usually sends and continues without waiting
    - if the subscriber is slow and the queue is full, the publisher has to wait, so it is not fully asynchronous

2. Services are always synchronous -> **false**
    - in ROS 2 a client can send a request and continue working, then get the answer later
    - it can also wait for the answer if needed, so it can be sync **or** async

3. TCP is always better than UDP -> **false**
    - it depends on the use case
    - TCP is better when every message must arrive (for example a file)
    - UDP is better when speed matters more (for example live video)

4. DDS is another transport protocol like TCP-> **false**
    - DDS is **middleware**, a layer **on top of** transport protocols (TCP, UDP) 
    - it usually uses **UDP**
    - it adds things TCP doesn't have automatic discovery, QoS (settings for topic), publish/subscribe

## Q15. Autonomous delivery robot: system design

### 1. ROS nodes
- **camera_node:** publishes camera images
- **lidar_node:** publishes LiDAR scans
- **imu_node:** publishes acceleration and rotation
- **localization_node:** calculates where the robot is
- **navigation_node:** plans the path and sends velocity commands
- **motor_controller_node:** moves the wheels, and reports how far they turned
- **battery_monitor_node:** publishes the battery level
- **emergency_stop_node:** stops the robot when something is dangerous

### 2. Topics and services
**Topics** (continuous data):
| Topic | Data |
|---|---|
| `/camera/image` | camera images |
| `/scan` | LiDAR scans |
| `/imu` | acceleration and rotation |
| `/odom` | wheel movement |
| `/pose` | robot position |
| `/cmd_vel` | velocity commands |
| `/battery_state` | battery level |
| `/emergency_stop` | stop signal (true / false) |

**Services** (one request, one answer):
| Service | Use |
|---|---|
| `/get_battery_percentage` | ask the battery level once |
| `/reset_localization` | reset the robot position |
| `/reset_emergency_stop` | release the stop after the danger is gone |

### 3. Publishers and subscribers
| Topic | Publisher | Subscribers |
|---|---|---|
| `/camera/image` | camera_node | navigation_node |
| `/scan` | lidar_node | localization_node, navigation_node, emergency_stop_node |
| `/imu` | imu_node | localization_node |
| `/odom` | motor_controller_node | localization_node |
| `/pose` | localization_node | navigation_node |
| `/cmd_vel` | navigation_node | motor_controller_node |
| `/battery_state` | battery_monitor_node | navigation_node, emergency_stop_node |
| `/emergency_stop` | emergency_stop_node | motor_controller_node, navigation_node |

### 4. [diagram.png](diagram.png)

### 5. Reliable vs low latency
- **reliable is more important** (every message must arrive):
    - `/emergency_stop`: a lost stop message can cause a crash
    - `/cmd_vel`: but keep only the **last** command (see Q12)
    - `/battery_state`: slow data, but it must not be lost
    - all **services**: the client waits for an answer
- **low latency is more important** (the newest data matters and old data is useless):
    - `/camera/image`, `/scan`, `/imu`: fast data, many messages per second
    - if one is lost, a new one comes a few milliseconds later → **best effort**
- note: the emergency stop needs **both** (reliable and fast). In real robots it also has a **hardware button** that cuts the motor power, so it works even if the software or network fails

### 6. Role of DDS
- **discovery:** all 8 nodes find each other automatically, no master needed
- **data transfer:** moves all the messages between nodes
- **network:** nodes can run on different computers (for example camera processing on a stronger computer)
- **many robots:** with `ROS_DOMAIN_ID` or namespaces, many delivery robots can share the same Wi-Fi (see Q13)
- **QoS:** lets us set settings for each topic differently