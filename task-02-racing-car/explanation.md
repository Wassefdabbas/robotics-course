# flowchart explanation:
## the basic robot operating model: each robot has these 3 phases to do:

- ## Sense: clean the scan
- ## Think: choose the direction
- ## Act: set speed and motion


Note: we choose a fast LiDAR that read 40 scans in 1 second (40 Hz) Because the project about a race at 5 m/s, and the distance the car travels between one state and the next makes a significant difference

## 1. Sense:
- **1. receive LiDAR scan:** 
    - LiDAR sends a vector of numbers (distances from the walls in direction)
- **2. pre process:** 
    - we keep only the degrees from -90 to +90 (we don't care about what behind the car)
    - replace (inf: when a beam hits nothing) with big number like 10 m 
    - smoothing the number with avg for each number with its neighbors, because a single reading containing noise could be bad effect on final decision 
- **3. disparity extender:** 
    - when LiDAR detects a sudden difference in distance > 0.5 m between two consecutive readings, it mostly mean there is an object edge (wall's boundary)
    - the car is NOT a point, it has a width like 30 cm
    - we identify the edge then extend the shorter distance across neighboring readings to account for the car's width
- **4. safety bubble:** 
    - find the closest point in the scan
    - set to 0 every reading within 0.45 m of that point, marking those directions as forbidden
    - this keeps the car away from the nearest wall


## 2. Think:
- **1. find the largest gap:**
    - pass through all number and find the longest sequence that all numbers > threshold (like 1.5 m)
- **2. Is there enough space?**
    - NO -> Stop the car / V = 0 m/s
    - YES -> **3**

- **3. pick target and steer:** 
    - after we detect the available gaps (space to move), 
    - now we pick the best one (area with the biggest available distance in front of the car)
    - we take the middle of this point so we do not touch the walls
    - angle = atan2(x, y) / (x, y) target pos
    - apply the limit -0.4 < angle < 0.4 rad (about 23°), the maximum angle the wheels can turn.    
    - smooth : avg between old and new angle so the car doesn't shake.


## 3. Act:
- **1. Nearly straight and clear ahead?**
    - YES -> go full speed V = 5 m/s
    - NO -> Slow down 
        - Reduce speed slower when steering more,and slow enough to stop before the wall ahead
- **2.publish drive command:** 
    - send speed and steering to the car on
    - the car moves, the next scan changes, and the loop starts again


<br><br>


# Decision-making process

We chose a **reactive** decision-making process based on the **Sense -> Think -> Act** loop,
using the **Follow the Gap** algorithm with a **disparity extender**.

- **Reactive:** every decision uses only the latest LiDAR scan. There is no map, no memory.
- **Follow the Gap:** the car steers toward the largest free gap that is wide enough for the car.
- **Rate:** the full loop runs on every scan, 40 times per second.

**Why:** we cannot use maps, SLAM, so the robot must decide from what it sees right now.
This approach works on any track layout, is fast enough for 40 decisions per second,
and accounts for the car's width.