# Model Architecture and Interfaces

## Data flow
`config/` → MATLAB road loads and powertrain sizing → fast drive-cycle energy evaluation ↔ Python strategy optimiser → dashboard.

Simulink provides a more detailed dynamic model for selected cases. Agree with WP03 which subsystem owns motor/controller/battery calculations.

## Interface contract to define
- Strategy representation: time or distance samples, target speed, stop events
- Inputs: vehicle/track/rule parameters and candidate components
- Outputs: achieved speed/distance/time, wheel torque/power, electrical energy, SOC and feasibility flags
- Sign convention: motoring vs braking/regen; joulemeter measurement boundary
- Units, timestamps, interpolation and failure handling

## Collaboration
Preserve and credit the supporting teammate's existing pulse-and-glide script as an exploratory baseline when shared; integrate rather than duplicate.
