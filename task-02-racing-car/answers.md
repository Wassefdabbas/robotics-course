# Research questions

## 1. How does the robot tell free space from obstacles?
- LiDAR gives a distance for each direction (1081 numbers over 270°)
- **small number** -> wall is close -> obstacle
- **big number** -> nothing close -> free space
- we use a threshold: a direction is **free** only if its distance > **1.5 m**

## 2. How does the robot choose the safest direction?
- first make the walls "fatter" by the car size (disparity extender + safety bubble)
- then find the **largest gap**: the longest sequence of free directions
- target = the **middle of the deepest part** of this gap
- example:
    - free gap: from 10 degree to 40 degree (all distances > 1.5 m)
    - deepest part of the gap: from 18 to 26 (distances close to the maximum, 9 m)
    - target = middle of the deepest part = 22

## 3. Is the farthest point always safe?
- **NO**
    - **corners and edges:** the farthest beam often passes right next to a wall corner, the beam fits but the car doesn't
    - **narrow gaps:** one far beam can pass through a hole smaller than the car

## 4. How does the robot account for the car's width?
- when two beams next to each other suddenly jump (more than 0.4 m), it means a wall corner
- we make this corner look **bigger**, by 0.4 m (half the car width 0.15 + safety 0.25)
- so the car never aims too close to the corner
    - example: `1.2 | 1.2 | 7.0 | 7.0 | 7.0` -> `1.2 | 1.2 | 1.2 | 1.2 | 7.0`

## 5. How is speed adjusted in sharp turns?
- speed = the **smaller** of 2 rules:
- **turning:** the more we turn the wheels, the slower we drive
    - going straight -> 5 m/s
    - turning the wheels all the way -> 2 m/s
    - why: if you turn fast at high speed, the tyres slide.

- **stopping:** never faster than we can stop before the wall ahead
    - $v_2 = \sqrt{2 \cdot a_b \cdot (d - 0.8)}$
    - example: wall $d = 2$ m ahead -> $v_2 = \sqrt{2 \times 7 \times 1.2} \approx 4.1$ m/s

    $a_b$ = braking deceleration = for example 7 m/s^2 (how fast the car loses speed when braking hard)
- result: the car slows down **before** the turn, not inside it

## 6. How does the robot drive without a map?
- **reactive** decision making: every decision uses only the **latest scan**
- no map, no memory, no GPS
- on a closed track, "always go toward the largest free gap" is enough to follow the track
- works on **any track layout**, because nothing is made for one track

## 7. How are the decisions updated in real time?
- the LiDAR sends **40 scans per second** (40 Hz)
- every new scan runs the full loop: **Sense -> Think -> Act**