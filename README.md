# Active Vehicle Suspension System

Comparative analysis of PID, Pole Placement and Linear Quadratic Regulator (LQR) controllers using MATLAB and Simulink.

**Developer:** Anushka Yadav

## Overview

This project models a two-degree-of-freedom quarter-car suspension and compares three active control strategies against a passive baseline under bump and random-road disturbances. The study evaluates ride comfort, suspension travel, tire deflection and actuator effort.

## System design

- Sprung mass: 250 kg; unsprung mass: 40 kg
- Suspension stiffness: 16,000 N/m; damping: 1,000 N s/m
- Tire stiffness: 190,000 N/m
- Four-state model: body displacement, body velocity, wheel displacement and wheel velocity
- Controllability rank: 4/4
- PID tuning using `pidtune`, pole placement using `place`, and optimal state feedback using `lqr`
- Bump: 50 mm, from 1.0 to 1.2 s; random road: seeded, smoothed Gaussian disturbance
- Eight Simulink models, each tested over 5 seconds

## Verified simulation results

### Bump disturbance

| Controller | Peak acceleration (m/s²) | RMS acceleration (m/s²) | Peak suspension (mm) | Peak tire (mm) |
|---|---:|---:|---:|---:|
| Passive | 13.332 | 1.4826 | 79.315 | 50.609 |
| PID | 13.727 | 1.5341 | 67.345 | 51.630 |
| Pole Placement | 14.785 | 1.5354 | 72.884 | 51.384 |
| LQR | 13.334 | 1.4819 | 79.279 | 50.609 |
### Simulation graphs

![Body Acceleration](Comparison_Graph_1.png)

![Suspension Deflection](Comparison_Graph_2.png)

![Tire Deflection](Comparison_Graph_3.png)

### Random road

| Controller | RMS acceleration (m/s²) | RMS suspension (mm) | RMS tire (mm) | Peak actuator force (N) |
|---|---:|---:|---:|---:|
| Passive | 0.38534 | 2.7975 | 1.1660 | 0 |
| PID | 0.40258 | 2.3939 | 1.1733 | 86.367 |
| Pole Placement | 0.41673 | 2.4315 | 1.0995 | 56.701 |
| LQR | 0.38648 | 2.7902 | 1.1597 | 0.30306 |

### Simulation graphs

![Body Acceleration](Random_Body_Acceleration.png)

![Suspension Deflection](Random_Suspension_Deflection.png)

![Tire Deflection](Random_Tire_Deflection.png)

![Actuator Force](Actuator_Force_Comparison.png)
## Key findings

- PID reduced peak bump suspension deflection by approximately 15.1% and random-road RMS suspension deflection by 14.4% relative to passive suspension.
- Pole placement reduced random-road RMS tire deflection by approximately 5.7%.
- Passive suspension achieved the lowest random-road RMS body acceleration under the selected tuning.
- LQR generated very little actuator force and retained poles close to the passive system. Optimality applies to its selected quadratic cost, not every physical performance metric.
- No controller was superior across all metrics.

## Reproducing the study

Requirements: MATLAB R2025b, Simulink and Control System Toolbox.

1. Download or clone the repository and set it as the MATLAB current folder.
2. Run `parameters.m` to initialise the plant and controller gains.
3. Run `random_road.m` before running random-road models.
4. Open and run the desired `.slx` model. Each simulation logs performance signals to the workspace.
5. Run `final_comparison.m`, `random_comparison.m` or `force_comparison.m` to analyse the included saved MAT results. These scripts use archived data rather than automatically collecting fresh simulation outputs; generated exports may appear in the repository root.

## Repository contents

- MATLAB scripts (.m)
- Eight Simulink models (.slx)
- Saved simulation data (.mat)
- Comparison graphs (.png)
- Performance comparison tables (.xlsx)
- Technical project report (.pdf)

## Limitations and future work

The tested peak/RMS bump metrics, random-road RMS metrics and actuator force metrics were reproduced in MATLAB R2025b. Some models still emit algebraic-loop warnings but completed their tested runs. The LQR random-road model separates acceleration calculation from state feedback to avoid direct feedthrough in the state-output block. The model assumes ideal actuation, noise-free sensing and full-state availability for state-feedback controllers. No physical vehicle testing was performed. Recovery-time metrics were not reverified. Future work includes LQR retuning, actuator saturation, robustness testing and experimental validation.

## Technical report

See [project report](Active_Suspension_GitHub_Report.pdf) for the mathematical model, controller methodology and detailed discussion.
