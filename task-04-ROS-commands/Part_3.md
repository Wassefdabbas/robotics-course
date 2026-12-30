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