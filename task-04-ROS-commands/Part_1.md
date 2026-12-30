# Part 1

## Q1. Starting your first simulation

1. `ros2 run turtlesim turtlesim_node`
2. `ros2 run turtlesim turtle_teleop_key`
3. both terminal important
    - `turtle_teleop_key` this is for control and motion by keyboard
    - but this `turtlesim_node` for see the motion and see the turtle
4. will complete the last motion order and stop, we cannot control and move it again, but we still see it becaouse `turtlesim_node`

## Q2. Exploring ROS 2 nodes

1. `ros2 node list`
    - output: 
        - /teleop_turtle
        - /turtlesim
2. `ros2 node info /turtlesim`
    - output will containt info about:
        - Subscribers
        - Publishers
        - Service Servers
        - Service Clients
        - Action Servers
        - Action Clients

3. from the outputs of this `ros2 node info /turtlesim`:
- publisher: 
    - /turtle1/pose: the position and orientation of the turtle
- subscriber: 
    - /turtle1/cmd_vel: velocity command to control turtle

4. yes from the outputs of this `ros2 node info /turtlesim`
- we can see `/turtlesim` node it is a 
    - publisher like: /turtle1/pose
    - subscriber like: /turtle1/cmd_vel
    - service server like: /clear (erases the drawings and lines on the screen)
    - action server like: /turtle1/rotate_absolute (rotates the turtle to a specified angle)
at the same time

## Q3. Understanding ROS 2 topics
| tast | command |
|- | - |
| Display all available topics | `ros2 topic list`
| Display all topics with their message types | `ros2 topic list -t`
| Display information about /turtle1/cmd_vel | `ros2 topic info /turtle1/cmd_vel`
| Print messages published on /turtle1/cmd_vel | `ros2 topic echo /turtle1/cmd_vel`
| Measure the frequency of /turtle1/pose | ` ros2 topic hz /turtle1/pose`

proof of commands : [image](/task-04-ROS-commands/Part1_image_1.png)

## Q4. Understanding ROS 2 interfaces
1. `geometry_msgs/msg/Twist`
2. `ros2 interface show geometry_msgs/msg/Twist`
3. mean the speed on X axis "linear velocity"
    - so here we have x = 2 mean go forward in 2 m/s on x axis
4. mean the speed of rotatin on Z axis "angular velocity"
    - so here we have z = 1 mean rotate counter-clockwise(positive dir) in 1 rad/s around Z axis
5. The turtle will move forward on X axis while rotating counter-clockwise around the Z axis
    - in general the turtle moves in a circle because it has both linear and angular velocity at same time

## Q5. True or False

| Statement	| Answer | Explanation
| - | - | - 
| A ROS 2 action can provide feedback before completing its goal | True	|actions provide continuous feedback while pursuing a goal
| `ros2 topic echo` publishes messages to a topic. | False | it subscribes to a topic and displays received messages
| A ROS 2 topic can have multiple publishers. | True | many nodes can publish to the same topic
| `ros2 node list` displays all available topics. | False | `ros2 topic list` displays available topics or `ros2 node list` display all available nodes.
| A ROS 2 service supports continuous intermediate feedback as part of a single request. | False | Services work on (request response) communication method / Actions support continuous feedback
| Multicast sends data to a group of receivers. |True | in a group send can work 1 to many
| Every ROS 2 node must run on the same computer. | False | ROS 2 nodes can run on different computers and communicate over a network
| ros2 interface show can display a service interface. | True | it displays the service request and response structure