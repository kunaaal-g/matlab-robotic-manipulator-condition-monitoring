# MATLAB-Based Virtual Prototype and Condition Monitoring of an Industrial Robotic Manipulator

A MATLAB-based virtual prototype of a four-degree-of-freedom (4-DOF) industrial robotic manipulator with 3D pick-and-place simulation and software-based condition monitoring.

## Project Overview

This project develops a virtual industrial robotic manipulator using MATLAB R2016a. The robot executes a predefined pick-and-place sequence while its joint motion and simulated operating conditions are monitored.

The system combines forward kinematics, joint-space trajectory generation, 3D animation, virtual sensor models, fault injection, threshold-based condition classification, and CSV data logging.

The project demonstrates how software-based virtual prototyping can be used to study robotic motion and basic machine-condition monitoring before implementing a physical system.

## Key Features

- 4-DOF serial robotic manipulator model.
- Three-dimensional robot visualization and animation.
- Forward kinematics for joint and end-effector position calculation.
- Seven-phase pick-and-place operation.
- Joint position, velocity, and acceleration analysis.
- Virtual motor current, temperature, and vibration models.
- Simulated Joint 3 motor fault injection.
- NORMAL, WARNING, and FAULT condition classification.
- Real-time monitoring dashboard.
- Automatic CSV data logging.

## System Specifications

| Parameter | Specification |
|---|---|
| Robot configuration | Serial manipulator |
| Degrees of freedom | 4 |
| Joint type | Revolute |
| Simulation platform | MATLAB R2016a |
| Simulation duration | 12 seconds |
| Sampling interval | 0.04 seconds |
| Motion type | Pick-and-place |
| Monitoring parameters | Current, temperature, vibration |
| Fault injection | Joint 3 |
| Fault injection time | 9 seconds |
| Data format | CSV |

## System Architecture

The software architecture consists of the following stages:

1. Joint-space trajectory generation.
2. Forward kinematics calculation.
3. Three-dimensional robot animation.
4. Joint motion analysis.
5. Virtual sensor signal generation.
6. Fault injection.
7. Threshold-based condition classification.
8. Dashboard visualization and data logging.

## Condition Monitoring Method

Three virtual operating parameters are monitored:

- **Motor Current:** Represents changes in simulated motor loading.
- **Motor Temperature:** Represents the simplified thermal response.
- **Vibration:** Represents acceleration-related and periodic vibration components.

A simulated fault is introduced into Joint 3 at t = 9 seconds by adding offsets to its monitoring signals.

The monitoring logic classifies the condition into three states:

| Condition | Motor Current | Temperature | Vibration |
|---|---:|---:|---:|
| Warning threshold | > 4.0 A | > 60 °C | > 0.30 g |
| Fault threshold | > 5.0 A | > 75 °C | > 0.60 g |

The system reports NORMAL, WARNING, or FAULT depending on the threshold violations.

## Software Requirements

- MATLAB R2016a or a compatible later version.
- No additional MATLAB toolbox is required by the reported implementation.
- Spreadsheet software is optional for viewing CSV output.

## How to Run

1. Install MATLAB.
2. Clone or download this repository.
3. Navigate to the `src` directory.
4. Open `ROBOT_MONITORING.m`.
5. Run the MATLAB script.
6. Observe the robot animation and condition-monitoring dashboard.
7. Inspect the generated CSV data file.

## Expected Outputs

- 3D robotic manipulator animation.
- Joint position, velocity, and acceleration plots.
- Motor current monitoring plots.
- Temperature monitoring plots.
- Vibration monitoring plots.
- Joint 3 fault indication.
- CSV monitoring dataset.

## Important Limitations

This project is a software-only proof of concept.

- No physical robot or sensors are connected.
- Motor current, temperature, and vibration are generated using simplified mathematical models.
- Fault injection is deliberately introduced for demonstration.
- Monitoring thresholds are illustrative and not safety-certified.
- The virtual sensor models have not been experimentally validated.
- The implementation does not include a complete robot dynamics model or physical actuator control.

Therefore, the results should be interpreted as simulation outputs rather than measurements from an industrial robot.

## Future Scope

- Integration of actual motor current and temperature sensors.
- Experimental validation of monitoring models.
- Improved trajectory generation using cubic and trapezoidal profiles.
- Development of a complete robot dynamic model.
- Hardware-in-the-loop testing.
- Integration with an embedded monitoring controller.

## Project Owner

**Kunal Nitin Gadhave**  


Department of Mechatronics Engineering  
SVPM's College of Engineering, Malegaon (Bk.), Baramati  
Academic Year: 2026–2027

## Acknowledgement

Developed as a mini-project for the subject Design of Mechatronics System under the guidance of Prof. S. R. Jagtap.

## License

This project is intended for educational and academic purposes. Refer to the repository license for reuse and distribution permissions.
