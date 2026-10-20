# Warwick Eco Racing — Vehicle Performance & Energy Management (WP04)

## Purpose
Modular MATLAB/Simulink vehicle-performance model and Python driving-strategy optimiser/dashboard for a battery-electric Shell Eco-marathon Urban Concept vehicle.

## Development streams (aligned with WP04 Gantt)
- Weeks 3–4: Requirements, preliminary vehicle parameters, road-load and motor sizing calculations, initial dashboard/track import.
- Weeks 4–6: MATLAB longitudinal model, Simulink motor/drivetrain/battery model, integration and baseline strategy studies.
- Weeks 6–7: Track-specific optimisation demonstration.
- Weeks 7–13: Resolve integration issues and refine model stability.
- Weeks 15–22: Sensitivity analysis, test-data correlation, multi-track evaluation and optimisation refinement.
- Weeks 3–23: Documentation and evidence.

## Repository conventions
- `config/` is the single source of truth for input assumptions and rules.
- Numerical values in configuration are **not yet approved**; null means data needed. Check `docs/assumptions_and_sources.md`.
- Poland 2026 event rules are a **provisional benchmark**, not verified 2027 rules.
- MATLAB numerical model is for fast calculations; Simulink model for dynamic evaluation; Python for track processing, optimisation and dashboard.
- The supporting teammate's pulse-and-glide work should be preserved with attribution when its source is added. No teammate source code is included in this scaffold.
- All outputs must state units and whether values are wheel-side, battery-side or measured at the competition joulemeter.

## Getting started
1. Complete `docs/model_requirements.md` and `docs/assumptions_and_sources.md`.
2. Agree inputs and outputs with the powertrain work package using `docs/model_architecture.md`.
3. Populate configuration JSON files with traceable values.
4. Implement MATLAB functions, then Simulink and Python integrations according to the Gantt.

**Status:** Repository scaffold only. Scripts are intentionally placeholders, not working simulations.
