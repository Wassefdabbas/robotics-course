# Part 2

## Q6. Moving the turtle without a keyboard
- we know that the turtle's movement is controlled by topic, so without a keyboard we can publish (send) messages to `/turtle1/cmd_vel` which the turtlesim node subscribes to

first we start the node by 'ros2 run turtlesim turtlesim_node'
- Move forward:
    - `ros2 topic pub /turtle1/cmd_vel geometry_msgs/msg/Twist "{linear: {x: 2.0}, angular: {z: 0.0}}"`
- Move backward:
    - `ros2 topic pub /turtle1/cmd_vel geometry_msgs/msg/Twist "{linear: {x: -2.0}, angular: {z: 0.0}}"`
- Rotate counterclockwise:
    - `ros2 topic pub /turtle1/cmd_vel geometry_msgs/msg/Twist "{linear: {x: 0.0}, angular: {z: 1.5}}"`
- Rotate clockwise:
    - `ros2 topic pub /turtle1/cmd_vel geometry_msgs/msg/Twist "{linear: {x: 0.0}, angular: {z: -1.5}}"`
- Move in a circle:
    - `ros2 topic pub /turtle1/cmd_vel geometry_msgs/msg/Twist "{linear: {x: 2.0}, angular: {z: 1.0}}"`
- Stop moving:
    - `ros2 topic pub /turtle1/cmd_vel geometry_msgs/msg/Twist "{linear: {x: 0.0}, angular: {z: 0.0}}"`


- these how many time publish in second
    - `--once` publish 1 time in second 1hz
    - `--rate 10` publish 10 times in second 10 hz
    - `--rate 5` publish 5 times in second 5 hz

--rate = -r

## Q7. Investigating live communication
- after run `ros2 run turtlesim turtlesim_node` and `ros2 run turtlesim turtle_teleop_key`

1. `ros2 run turtlesim turtle_teleop_key` on new terminal, every key on keyboard will print the motion.
2. 
``` 
linear:
  x: 2.0
  y: 0.0
  z: 0.0
angular:
  x: 0.0
  y: 0.0
  z: 0.0
```
3. 
```
linear:
  x: 0.0
  y: 0.0
  z: 0.0
angular:
  x: 0.0
  y: 0.0
  z: 2.0
```

4. `ros2 topic echo /turtle1/pose` 
    - this will print for infinity so to read one time we write in the end `--once` the output: 
    ```
    x: 7.560444355010986
    y: 5.544444561004639
    theta: 2.0160000324249268
    linear_velocity: 0.0
    angular_velocity: 0.0
    ```

5. `ros2 topic hz /turtle1/pose`
    - output:
    ```
    average rate: 62.548
	min: 0.015s max: 0.017s std dev: 0.00040s window: 64
    ```
    in avg 62.5 hz

6. 
- the possession of the turtle and its movment 2 different things 
- pose (it is a topic that publish continuously), even if the turtle stops but it keeps publish its posetion
- will keep publish the same postion.

## Q8. Exploring and calling services 
1. `ros2 services list`
2. `ros2 services list -t`
3. turtlesim/srv/Spawn
4. `ros2 service info /spawn`
5. `ros2 interface show turtlesim/srv/Spawn`
6. it separates the request structure from the response structure

`ros2 service call /spawn turtlesim/srv/Spawn "{x: 3.0, y: 7.0, theta: 1.57, name: 'robot2'}"`

proof of work: [image](/task-04-ROS-commands/Part_2_image_1.png)


## Q9. Managing multiple turtles
1. `ros2 topic list`
- output:
```
/parameter_events
/robot2/cmd_vel
/robot2/color_sensor
/robot2/pose
/rosout
/turtle1/cmd_vel
/turtle1/color_sensor
/turtle1/pose
```
2. `ros2 topic pub --once /robot2/cmd_vel geometry_msgs/msg/Twist "{linear: {x: 3.0}, angular: {z: 0.0}}"`
    - i used --once for move it 1 time

3. `ros2 topic echo /robot2/pose --once`
- output:
```
x: 3.002408027648926
y: 10.023999214172363
theta: 1.5700000524520874
linear_velocity: 0.0
angular_velocity: 0.0
```
4. `ros2 service call /kill turtlesim/srv/Kill "{name: 'turtle1'}"`

5. `ros2 service call /clear std_srvs/srv/Empty`

6. `ros2 service call /reset std_srvs/srv/Empty`


- from the questions 4, 5, 6 we see:
    - `/kill` will delete the entier object by its name
    - `/clear` will clear the background from the lines and draws the object draw, but the object still in same posetion
    - `/reset` will reset and the object will bach to the center and all lines and draws will removed also

 
## Q10. Reading ROS 2 message interfaces 
we can solve it by this command `ros2 interface show (interface)`

| Interface | Purpose | Main fields
| - | - | - 
| `std_msgs/msg/String` | Send text messages | string data 
| `std_msgs/msg/Float32` | Send a single 32-bit floating point number | float32 data 
| `geometry_msgs/msg/Twist` | Represent linear and angular velocity | linear (Vector3), angular (Vector3)
| `geometry_msgs/msg/Point` | Represent a 3D point in space | x, y, z (float64)
| `sensor_msgs/msg/LaserScan` |	Represent LiDAR laser scan measurements | angle_min, angle_max, angle_increment, range_min, range_max, ranges, intensities
| `sensor_msgs/msg/Imu` | Represent Inertial Measurement Unit data | orientation, angular_velocity, linear_acceleration
| `sensor_msgs/msg/Image` |	Represent camera image data | height, width, encoding, is_bigendian, step, data

- example output for `ros2 interface show sensor_msgs/msg/Imu`
```
# This is a message to hold data from an IMU (Inertial Measurement Unit)
#
# Accelerations should be in m/s^2 (not in g's), and rotational velocity should be in rad/sec
#
# If the covariance of the measurement is known, it should be filled in (if all you know is the
# variance of each measurement, e.g. from the datasheet, just put those along the diagonal)
# A covariance matrix of all zeros will be interpreted as "covariance unknown", and to use the
# data a covariance will have to be assumed or gotten from some other source
#
# If you have no estimate for one of the data elements (e.g. your IMU doesn't produce an
# orientation estimate), please set element 0 of the associated covariance matrix to -1
# If you are interpreting this message, please check for a value of -1 in the first element of each
# covariance matrix, and disregard the associated estimate.

std_msgs/Header header
	builtin_interfaces/Time stamp
		int32 sec
		uint32 nanosec
	string frame_id

geometry_msgs/Quaternion orientation
	float64 x 0
	float64 y 0
	float64 z 0
	float64 w 1
float64[9] orientation_covariance # Row major about x, y, z axes

geometry_msgs/Vector3 angular_velocity
	float64 x
	float64 y
	float64 z
float64[9] angular_velocity_covariance # Row major about x, y, z axes

geometry_msgs/Vector3 linear_acceleration
	float64 x
	float64 y
	float64 z
float64[9] linear_acceleration_covariance # Row major x, y z
```

1. `ros2 interface list`
2. ranges: contains distance measurements collected by a LiDAR sensor,  in meters
3. angular_velocity: contains the rotational velocity around the X, Y, and Z axes, in rad/s
4. 
    - float32: stores a single floating point number
    - float32[]: Stores an array (list) of floating point numbers
5. Because there are different types of data, they require different structures