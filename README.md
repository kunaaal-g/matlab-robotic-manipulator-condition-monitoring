# MATLAB-Based Virtual Prototype and Condition Monitoring of an Industrial Robotic Manipulator

A MATLAB virtual prototype of a 4-DOF serial robotic manipulator performing a programmed pick-and-place sequence, with software-generated operating signals and threshold-based condition classification.

## Project overview

The MATLAB script creates a 3D visualization of a four-joint serial manipulator, executes a predefined joint-space pick-and-place sequence, calculates joint position/velocity/acceleration, generates simplified virtual current/temperature/vibration signals, injects a software fault into Joint 3, displays a monitoring dashboard, and exports the sampled data to CSV.

This is an educational simulation and proof of concept. It is not a physical robot controller or a validated industrial predictive-maintenance system.

## Implemented features

- 4-DOF serial manipulator visualization using MATLAB graphics.
- Programmed joint-space pick-and-place sequence with home return.
- Geometric forward-kinematics calculations for link and tool-point positions.
- Numerical joint velocity and acceleration estimates using finite differences.
- Simplified virtual motor-current, temperature, and vibration signal models.
- Software fault injection on Joint 3 from simulation time 9 s.
- Threshold-based NORMAL / WARNING / FAULT status classification.
- Live plots and CSV data export.

## Repository layout

```text
.
├── README.md
├── LICENSE
├── .gitignore
├── src/
│   └── ROBOT_MONITORING.m
├── results/
│   └── robot_monitoring_data.csv
├── figures/
├── screenshots/
└── docs/
```

The `figures/`, `screenshots/`, and `docs/` directories are reserved for project diagrams, genuine simulation screenshots, and the project report respectively. Add these only when the corresponding files are available.

## Requirements

- MATLAB R2016a or later is the intended environment.
- The supplied script uses core MATLAB language and graphics functions.
- No physical sensors, motors, robot hardware, or external data-acquisition device are required to run the virtual demonstration.

## Run the simulation

1. Clone or download this repository.
2. Open MATLAB.
3. Set the current folder to the repository root.
4. Open `src/ROBOT_MONITORING.m`.
5. Run the script.
6. Observe the robot animation and monitoring dashboard.
7. The script attempts to write `robot_monitoring_data.csv` to the current working directory. If that fails, it attempts the system temporary directory.

The supplied dataset is included separately under `results/` for inspection. Running the script may generate a new CSV in MATLAB's current working directory; move or copy that output into `results/` if you intend to replace the committed dataset.

## Simulation configuration

| Parameter | Value |
|---|---:|
| Degrees of freedom | 4 |
| Link lengths L1–L4 | 0.30, 0.42, 0.32, 0.18 m |
| Simulation interval | 0 to 12 s |
| Sampling interval | 0.04 s |
| Number of samples | 301 |
| Injected fault | Joint 3 virtual motor fault |
| Fault activation time | 9 s |

## Monitoring logic

The script forms virtual signals using simplified mathematical relationships:

- Current depends on a baseline term and the absolute joint velocity and acceleration.
- Temperature is updated using a first-order discrete thermal-like expression.
- Vibration contains an acceleration-dependent term and a periodic component.

The script adds offsets to Joint 3 current, temperature, and vibration signals at and after 9 s. The classifier uses these thresholds:

| State | Current (A) | Temperature (°C) | Vibration (g) |
|---|---:|---:|---:|
| WARNING | > 4.0 | > 60 | > 0.30 |
| FAULT | > 5.0 | > 75 | > 0.60 |

The logic uses an OR condition: exceeding any one threshold is sufficient to raise the corresponding state. Status codes in the CSV are `0 = NORMAL`, `1 = WARNING`, and `2 = FAULT`.

## Dataset

`results/robot_monitoring_data.csv` contains 301 samples and 26 columns:

- Time.
- Four joint positions.
- Four joint velocities.
- Four joint accelerations.
- Four virtual motor-current values.
- Four virtual temperature values.
- Four virtual vibration values.
- Condition status code.

Column names have been added for readability; recorded numeric values are unchanged.

## Important interpretation and limitations

- Sensor channels are software-generated, not measured from physical sensors.
- The injected fault is deterministic and manually programmed.
- The threshold values are illustrative and are not validated alarm limits.
- The thermal and vibration equations are simplified models.
- The implementation does not include a complete rigid-body dynamic model, actuator electrical model, calibrated sensor model, or hardware-in-the-loop validation.
- Finite-difference derivatives can be sensitive to abrupt changes in the programmed joint trajectory.
- The project demonstrates virtual prototyping and rule-based condition monitoring; it should not be described as experimentally validated predictive maintenance.

### Dataset/code consistency note

The supplied MATLAB source applies a +45 °C offset to Joint 3 after fault activation, while the supplied CSV's recorded Joint 3 temperature peak is approximately 60.159 °C. These two artifacts therefore do not fully agree on that channel. Verify that the CSV was generated by this exact source version before presenting the temperature result as a reproducible output. The repository preserves both supplied artifacts rather than silently modifying the source or recorded measurements.

## Future work

- Validate the virtual sensor models against measured data.
- Refine trajectory profiles to reduce abrupt velocity changes.
- Develop a rigid-body dynamics and actuator model.
- Evaluate threshold selection using a documented validation procedure.
- Integrate physical sensors and an embedded monitoring platform.
- Explore model-based fault diagnosis after collecting representative datasets.

## Contributors

- Kunal Nitin Gadhave
- Shankar Bharat Bhoite
- Sahil Vijay Kadam

Department of Mechatronics Engineering  
SVPM's College of Engineering, Malegaon (Bk.), Baramati

## Academic acknowledgement

Mini-project developed under the guidance of Prof. S. R. Jagtap. Confirm the exact subject title and academic-year details before final publication.

## License

See [LICENSE](LICENSE). The repository is shared for educational and academic use; confirm contributor and institutional permissions before redistributing third-party material.
