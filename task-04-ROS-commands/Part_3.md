# Part 3

## Q11. ROS 2 Actions

1. action is a clinet-server interatin used for 
    - task need long time to complete
    - need continuous feedback during execution
    - allow cancle in the mid of execution

- rotating the turtle takes time, using an "Action" allows us to send a target and receive continuous feedback while the rotation process is in the mid of execution

2. `ros2 action list`
3. `ros2 action list -t`
4. `ros2 action info /turtle1/rotate_absolute`
5. `![alt text](image.png)`
6. 
- Goal: `theta` target orientation (rad)
- Result: `delta` angular displacement achieved
- feedback: `remaining` remaining rotation (rad)
7. `ros2 action send_goal /turtle1/rotate_absolute turtlesim/action/RotateAbsolute "{theta: 3.14}" --feedback`
8. 
- Feedback: Continuously updated during the execution of an action,  the remaining  rotation
- Result: The final information once an action is completed.


our example output:
```
Feedback:
    remaining: 0.020000219345092773

Feedback:
    remaining: 0.004000186920166016

Result:
    delta: -3.119999885559082

Goal finished with status: SUCCEEDED
```

proof of work: [image](/task-04-ROS-commands/Part_3_image_1.png)


## Q12. Topic, Service or Action?
| Situation | Topic / Service / Action | Reason
| - | - | - 
| Streaming camera images at 30 FPS | Topic | continuse data realtime and we care about the latest data (last update)
| Requesting the current battery percentage once | Service | sends a request and receives a response
| Navigating to a destination 100 meters away with progress updates | Action | task with long distenc and may cancle it in the mid
| Continuously publishing IMU measurements | Topic | continuously publishes sensor measurements 
| Resetting the robot's configuration | Sevice | sends a request to reset the configuration and receives conformation
| Moving a robotic arm while monitoring progress | Action | the movement takes time with continuous feedback and can be cancelled
| Publishing velocity commands continuously | Topic | continuously publishes velocity commands 
| Creating a new turtle in Turtlesim | Service | sends a request to create a turtle and receives a response
| Rotating a turtle to a target orientation with cancellation support | Action | rotation takes time woth feedback and can be cancelled
| Continuously monitoring the robot's position | Topic | Continuously publishes position updates

I think we can do longtime task with services but we cannot cancle it, or see the feedback, with action we can now where the rbotot fail, but using services we cannot


## Q13. DDS Discovery and Networking 
first we should know these 2 methods to send data through network:
- Unicast: send just to 1 specific device (1 to 1), we must have the ip of the recived device.
    - like sending message on private chat on whatsapp.
- Multicast: send to many devices (1 to many)
    - like sending message on whatsapp gorup

1. by DDS automatic discovery, it's need 2 steps
    - discove all devices: each device send a message to `Multicast` address, so in this way `B` knows that `A` address is `192.168.1.10`
    - endpoints, they know publisher and subscriber information (topic name, message type, and setting QoS)  

    - but must be same network and same `ROS_DOMAIN_ID`

2. at first `A` does NOT know `B` IP, can not communicate directly, so will send message to all devices to group Ip, will recevied to all devices in same group, like `B` will say (i got it, and this is my IP).

3. 
| type | who receives it? | relation |
|---|---|---|
| Unicast | 1 specific device | 1 to 1 |
| Multicast | All devices in the same group | 1 to many |
| Broadcast | All devices on the local network | 1 to all |

4. no, discover the devices and sending data 2 differnt things, in our example mostly we will use `unicast` on UDP because we have images `/camera/image_raw`from `192.168.1.10` to  `192.168.1.20`

5. the devices may not see (discover) each other, so there is no way to connect and receive images (data)

6. cannot discover each others and data cannot received, even if they are on same network, this will helps if there are many teams on the same network, but we do not want to connect them together

7. غes, the main goal of Multicast is to discover the devices, so we can use another method to let devices discover each other, like writing the IP of the other device manually

## Q14. Troubleshooting a ROS 2 system

- from this 
```
ros2 topic info /turtle/cmd_vel 

Type: geometry_msgs/msg/Twist 
Publisher count: 1 
Subscription count: 0 
```
we can see there is a publisher but these is no subscriber receiving data

- and from this
```
ros2 topic info /turtle1/cmd_vel 

Type: geometry_msgs/msg/Twist 
Publisher count: 0 
Subscription count: 1 
```
there is a turtle that subscribeس on this topic but no publisher that publish on this topic 

1. we can notice that the student used the wrong turtle name, he must use `turtle1`
    - so the publisher publishes on `/turtle/cmd_vel` and subscriber listen to `/turtle1/cmd_vel`

2. publisher does not need a subscriber to start publishing, so we can publish even if the subscriber does not subscribe

3. creating topic depends on its name and message type, so `/turtle/cmd_vel` is different from `/turtle1/cmd_vel`, so we have 2 different topics

4. `ros2 topic pub --rate 10 /turtle1/cmd_vel geometry_msgs/msg/Twist "{linear: {x: 2.0}, angular: {z: 1.0}}"`
    - now publisher and subscriber have same topic

5. we can use `ros2 topic echo /turtle1/cmd_vel` and display the received message on the topic

6. this `ros2 topic info /turtle1/cmd_vel --verbose` show the publisher and subscriber name

7. `ros2 topic echo` this create another subscriber, so teh number of subscriber will increased by 1

## Q15. Final Practical Challenge – Multi-Robot Mission

### Mission 1 – Initialize the environment
- `ros2 run turtlesim  turtlesim_node`
- `ros2 service call /spawn turtlesim/srv/Spawn "{x: 2.0, y: 8.0, theta: 0.0, name: 'robot2'}"`
- `ros2 service call /spawn turtlesim/srv/Spawn "{x: 8.0, y: 2.0, theta: 1.57, name: 'robot3'}"`

Proof - [Mission-1-Image](Mission1.png)

### Mission 2 – Explore the system
1. `ros2 node list`
2. `ros2 topic list -t`
3. `ros2 service list`
4. `ros2 action list`
5. NO, spawning two additional turtles does not create two additional ROS 2 nodes.
- we can see that `ros2 node list` shows only one node `/turtlesim`
- each turtle has its own topics, services and actions
- all turtles are managed by the same `/turtlesim` node

Proof - [Mission-2-Image](Mission2.png)

### Mission 3 – Control the robots 
- `ros2 run turtlesim turtle_teleop_key`
- `ros2 topic pub /robot2/cmd_vel geometry_msgs/msg/Twist "{linear: {x: 2.0}, angular: {z: 1.0}}"`
- `ros2 action send_goal /robot3/rotate_absolute turtlesim/action/RotateAbsolute "{theta: 3.14}" --feedback`

Proof - [Mission-3-Image](Mission3.png)

### Mission 4 – Monitor the robots 
- `ros2 topic echo /robot2/pose`
- `ros2 topic hz /robot2/pose`
- `ros2 topic echo /turtle1/cmd_vel`
- we use it in Mission 3 `ros2 action send_goal /robot3/rotate_absolute turtlesim/action/RotateAbsolute "{theta: 3.14}" --feedback`
- `ros2 topic info /robot2/cmd_vel --verbose`

### Mission 5 – Recover and clean up
- if we want to stop `robot2` we have to stop the publishing on the topic, we can use `ctrl+c` to stop it
- but if we use `ros2 topic pub /robot2/cmd_vel geometry_msgs/msg/Twist "{linear: {x: 0.0}, angular: {z: 0.0}}"` or even use it with `--once`:
    - the first publisher will keep sending `angular z = 1`.
    - at the same time, the second publisher sends `angular z = 0`.
    - so the robot will keep switching between moving and stopping (glitching).

- `ros2 service call /kill turtlesim/srv/Kill "{name: 'robot3'}"`
- `ros2 service call /clear std_srvs/srv/Empty "{}"`
    - clear the lines and backdround
- `ros2 service call /reset std_srvs/srv/Empty "{}"`
    - reset everythings and all other turtules will delete, just the default will stay

### Mission 6 – Explain the architecture 

```

                    ROS 2 ARCHITECTURE

+------------------------------------------------+
|                 /turtlesim                     |
|                  NODE                          |
|                                                |
|  +----------------+  +----------------------+  |
|  | Topic          |  | Topic                |  |
|  | /robot2/pose   |  | /robot3/pose         |  |
|  | Publisher      |  | Publisher            |  |
|  +-------+--------+  +----------+-----------+  |
|          |                      |              |
|  +-------v--------+  +----------v-----------+  |
|  | Topic          |  | Topic                |  |
|  | /robot2/cmd_vel|  | /robot3/cmd_vel      |  |
|  | Subscriber     |  | Subscriber           |  |
|  +----------------+  +----------------------+  |
|                                                |
|  Services:                                     |
|  /spawn, /kill, /clear, /reset                 |
|  Service Servers                               |
|                                                |
|  Actions:                                      |
|  /robot2/rotate_absolute                       |
|  /robot3/rotate_absolute                       |
|  /turtle1/rotate_absolute                      |
|  Action Servers                                |
+------------------------------------------------+

          ^                         |
          |                         |
          | Topic messages          | Topic messages
          |                         v

+----------------------+   +----------------------+
| Publisher:           |   | Subscriber:          |
| /robot2/cmd_vel      |   | /robot2/pose         |
|                      |   |                      |
| Publisher:           |   | Subscriber:          |
| /turtle1/cmd_vel     |   | /robot3/pose         |
+----------------------+   +----------------------+

+----------------------+       +----------------------+
|   Service Client     | ----> |   Service Server     |
|                      |       |   /turtlesim         |
|   /spawn             | <---- |   Response           |
+----------------------+       +----------------------+

+----------------------+       +----------------------+
|    Action Client     | ----> |    Action Server     |
|                      |       |    /robot3/rotate    |
|    Goal (theta)      |       |                      |
|                      | <---- |    Feedback          |
|                      | <---- |    Result            |
+----------------------+       +----------------------+

```


- DDS is the middleware that enables the various components of ROS 2 (nodes) communicate with one another

1. when a "publisher" sends a message to the topic `/robot2/cmd_vel`, the DDS system delivers that message to the "subscriber" in our example `/turtlesim`
2. when `/turtlesim` publishes data to the topic `/robot2/pose`, DDS routes this message to any nodes subscribed to that topic

- This system allows nodes to communicate without needing to know the internal implementation details of one another
