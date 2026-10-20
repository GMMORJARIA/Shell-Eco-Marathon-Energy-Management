# WP04 — Vehicle Performance & Energy Management
## Model Requirements Specification (MRS)

**Project:** Warwick Eco Racing — Shell Eco-marathon Urban Concept, Battery Electric  
**Document:** WP04-MRS-001 | **Revision:** 0.1 | **Status:** Draft for team review  
**Date:** 20 October 2026 | **Owner:** WP04  
**Development milestones:** Requirements W3; sizing W3–4; MATLAB/Simulink W4–6; Python dashboard/optimisation W3–7; integration W7–13; validation W15–22.

> **Rule status and applicability:** [CI-2027] is the *2027 Official Rules, Chapter I*, applicable to the 2027 vehicle design. [CII-PL-2026] is *Poland 2026 Official Rules, Chapter II*, used **only as a provisional benchmark**. Its 14.6 km / 11 laps / 35 min / stop requirements are **not confirmed 2027 rules**. Chapter II 2026 expressly refers to Chapter I 2026; combining it with Chapter I 2027 here is a modelling planning exercise, not a legally authoritative combined rule set.

## 1. Purpose and boundaries

Develop a traceable and verifiable framework to (i) calculate vehicle road loads and motor/battery sizing requirements; (ii) simulate longitudinal vehicle behaviour and electrical energy; (iii) evaluate race-compliant driving profiles; (iv) optimise driving strategies; and (v) visualise results in a Python dashboard. The model informs, but does not replace, physical technical inspection, hardware safety design, or approval by the event organiser.

**Interfaces:** WP04 owns vehicle-level loads, speed profiles, energy accounting, strategy constraints, and integration. WP03 supplies verified motor, inverter/controller, gearing, battery and efficiency characteristics where available. The optimiser must not silently invent a motor efficiency map or assume that requested torque is always achievable.

**Priority definitions:** **M** mandatory for baseline / rule-constrained operation; **D** desirable for improved fidelity or later validation.  
**Verification codes:** **I** inspection/configuration check; **A** analytical calculation; **T** automated simulation test; **C** comparison with measured/component data.  
**Status:** Proposed until accepted by team; event-dependent requirements marked **Provisional**.

## 2. Source register

| Source ID | Document | Relevant provisions | Applicability |
|---|---|---|---|
| CI-2027 | Shell Eco-marathon 2027 Official Rules, Chapter I | Arts. 0, 14, 18, 20, 44–45, 51, 54, 56–57, 66 | 2027 global requirements |
| CII-PL-2026 | Shell Eco-marathon Poland 2026 Official Rules, Chapter II | Arts. 225–227, 231 | **Provisional benchmark only** |
| WP04-GANTT | WP04 activity/deliverable schedule, team-provided | Weeks 3–23 | Project plan, not a competition rule |
| WP04-DERIVED | WP04 engineering interpretation of rules | Dynamics, energy, numerical checks, interface | Model design decision, not quoted rule |

## 3. Competition and vehicle compliance requirements

| ID | Requirement — the model **shall**... | Priority | Source | Acceptance criterion / verification | Status |
|---|---|---|---|---|---|
| COMP-01 | Represent the Battery Electric Urban Concept class and report efficiency in km/kWh using simulated **joulemeter-boundary** electrical energy. | M | CI-2027 Art. 54(e), 56 | `efficiency_km_per_kWh = distance_km / measured_energy_kWh`; independently check units and sample calculation (A/T). | Proposed |
| COMP-02 | Include electrical energy of propulsion **and non-exempt auxiliary loads** on the measured side of the joulemeter. | M | CI-2027 Art. 56(c–d), 57(i) | At zero speed, non-exempt active auxiliaries still accumulate measured energy; exempt loads are documented separately (I/T). | Proposed |
| COMP-03 | Use total moving mass including vehicle, driver, driving equipment and any required ballast; apply a minimum 70.0 kg driver-plus-equipment allowance when assessing Urban Concept scenarios. | M | CI-2027 Art. 20 | `m_total = m_vehicle + m_driver_equipment + m_ballast`; effective driver weight ≥70.0 kg (A/T). | Proposed |
| COMP-04 | Flag vehicle configurations with vehicle mass above 225 kg **excluding driver**. | M | CI-2027 Art. 45(h) | 225 kg accepted, 225.01 kg flagged (T). Confirm treatment of ballast with team/rule interpretation. | Proposed |
| COMP-05 | Reject candidate propulsion electrical configurations exceeding 60 V anywhere on board **by design**, including maximum charged voltage. | M | CI-2027 Art. 57(a) | Check maximum cell/pack and other circuit voltages, not nominal voltage alone (I/T). | Proposed |
| COMP-06 | Reject lithium propulsion batteries with a rated capacity exceeding 1000 Wh, using nominal voltage × Ah where Wh is not specified. | M | CI-2027 Art. 57(d)(iv) | 1000 Wh accepted; >1000 Wh flagged (A/T). | Proposed |
| COMP-07 | Limit the propulsion architecture to one electric storage device and at most two electric motors; assume lithium-based propulsion storage. | M | CI-2027 Art. 66(a–b) | Architecture validation flags additional propulsion stores, >2 motors or non-lithium propulsion chemistry (I/T). | Proposed |
| COMP-08 | Flag the motor-controller procurement/design requirement for a purpose-built Shell Eco-marathon controller, rather than approving a purchased off-the-shelf controller or evaluation kit. | M | CI-2027 Art. 66(a) | Component checklist explicitly records controller compliance as **hardware evidence pending**; no simulation-only pass (I). | Proposed |
| COMP-09 | Represent battery voltage, current, SOC and operational limits provided by WP03, and flag demands outside those limits. | M | CI-2027 Arts. 57, 66; WP04-DERIVED | Over-current, under-voltage and SOC limit cases flagged; physical BMS isolation remains WP03 responsibility (T/I). | Proposed |
| COMP-10 | Support vehicle starts from rest and repeated full stops without assuming external propulsion assistance. | M | CI-2027 Arts. 14, 18, 44; CII-PL-2026 Art. 227 | Speed can reach exactly zero and restart using modelled propulsion; no push-assist energy (T). | Proposed |
| COMP-11 | Keep brake demand and deceleration within declared physical braking capability and flag unverified braking performance. | M | CI-2027 Art. 51; WP04-DERIVED | Requested braking beyond parameterised limit flagged; 20% incline brake inspection is a **hardware test**, not a model compliance certificate (T/I). | Proposed |

## 4. Event scenario requirements — **Poland 2026 benchmark, not confirmed 2027**

| ID | Requirement — the model **shall**... | Priority | Source | Acceptance criterion / verification | Status |
|---|---|---|---|---|---|
| RACE-01 | Accept a configurable target race distance; benchmark **14,600 m**. | M | CII-PL-2026 Art. 226 | Simulated attempt reaches configured distance within tolerance defined in verification plan (T). | Provisional |
| RACE-02 | Accept a configurable lap count; benchmark **11 consecutive laps**. | M | CII-PL-2026 Art. 226 | Completion logic verifies 11 laps, without assuming equal physical lap lengths if track data differs (T). | Provisional |
| RACE-03 | Reject attempts exceeding the configured maximum time; benchmark **2100 s (35 min)**. | M | CII-PL-2026 Art. 226 | 2100 s valid, 2100.1 s invalid (T). | Provisional |
| RACE-04 | Include one compulsory **complete** stop per lap at a configurable designated location. | M | CII-PL-2026 Art. 227 | 11 distinct compliant stops in benchmark; rolling stops flagged (T). | Provisional |
| RACE-05 | Keep compulsory-stop position configurable and not assume a mandatory dwell duration where none is stated. | M | CII-PL-2026 Art. 227 | Stop-position input can change; stationary dwell defaults to zero unless confirmed/assumed and labelled (I/T). | Provisional |
| RACE-06 | Flag unauthorised stationary periods as a strategy concern, with an explicit exception for safety/traffic events. | D | CI-2027 Art. 18; WP04-DERIVED | Strategy report distinguishes required stops from other stops; does not automatically judge real-world safety incidents (T/I). | Proposed |
| RACE-07 | Load track geometry/grade/speed limits when reliable data become available; allow a documented flat-track fallback. | M | CII-PL-2026 Art. 231; WP04-DERIVED | Track file schema checked; fallback clearly labelled an assumption (I/T). | Proposed |
| RACE-08 | Allow event-year and circuit parameters to be changed without editing governing equations. | M | CI-2027 Art. 0; WP04-DERIVED | Alternate configuration passes validation and runs unchanged code (T). | Proposed |

**Derived benchmark checks:** 14.6 km / (35/60 h) = **25.03 km/h** minimum overall average speed; 2100/11 = **190.91 s/lap** average time budget (including stops). These are *calculations*, not separate Shell regulations. A previous exploratory script used 14.5 km: its outputs must be relabelled or rerun for the 14.6 km benchmark before direct comparison.

## 5. Vehicle model, sizing and energy requirements

| ID | Requirement — the model **shall**... | Priority | Source | Acceptance criterion / verification | Status |
|---|---|---|---|---|---|
| MOD-01 | Calculate aerodynamic drag, rolling resistance, gradient resistance and longitudinal inertial force from explicit SI inputs. | M | WP04-DERIVED | Analytical steady-state and acceleration benchmarks agree within defined numerical tolerance (A/T). | Proposed |
| MOD-02 | Calculate wheel torque/speed, gear-adjusted motor torque/speed, and mechanical power for component sizing. | M | WP04-GANTT; WP04-DERIVED | Torque, angular-speed and power identities independently verified (A/T). | Proposed |
| MOD-03 | Simulate speed, acceleration, position and elapsed time for prescribed controls or velocity profiles, with explicit feasibility checking. | M | WP04-DERIVED | No impossible instantaneous acceleration; demanded torque/power checked against limits (T). | Proposed |
| MOD-04 | Calculate battery-side electrical power from mechanical power using a documented motoring/regeneration convention and measured or assumed efficiencies. | M | CI-2027 Art. 56; WP04-DERIVED | Energy-flow direction and efficiency conversions verified for motoring, coasting and braking (A/T). | Proposed |
| MOD-05 | Integrate measured-side electrical power over time to obtain energy in J, Wh and kWh, and calculate efficiency in km/kWh. | M | CI-2027 Arts. 54, 56 | Constant-power analytical test `E=P*t`; unit conversion 1 Wh=3600 J (A/T). | Proposed |
| MOD-06 | Track battery energy/SOC consistently with capacity and voltage assumptions, and flag infeasible demand. | M | CI-2027 Arts. 57, 66; WP04-DERIVED | SOC change agrees with energy accounting for constant-voltage baseline; limit tests (A/T). | Proposed |
| MOD-07 | Evaluate candidate motor, gearing and battery specifications against peak and continuous demands for early procurement. | M | WP04-GANTT; WP04-DERIVED | Produce min/peak torque, speed, power, energy and limit flags for each candidate (I/T). | Proposed |
| MOD-08 | Accept optional motor/controller efficiency maps and interpolate only within supported operating regions, identifying missing data. | D | WP04-DERIVED | Map boundaries tested; no fabricated efficiency data presented as measured (T/I). | Proposed |
| MOD-09 | Provide repeatable outputs for speed, distance, acceleration, torque, power, energy, SOC and feasibility. | M | WP04-DERIVED | Identical input produces matching numerical output within specified tolerance (T). | Proposed |

## 6. Driving strategy, dashboard and integration requirements

| ID | Requirement — the model **shall**... | Priority | Source | Acceptance criterion / verification | Status |
|---|---|---|---|---|---|
| STR-01 | Generate and evaluate at least constant-power and pulse-and-glide reference strategies on the same vehicle and race scenario. | M | WP04-GANTT; WP04-DERIVED | Both strategies use identical vehicle parameters, energy boundary and distance/time checks (T). | Proposed |
| STR-02 | Optimise measured energy subject to race time, distance, compulsory stops, speed, torque, power and battery constraints. | M | CI-2027 Art. 54; CII-PL-2026 Arts. 226–227; WP04-DERIVED | Every reported optimum passes all enabled constraint checks (T). | Proposed |
| STR-03 | Distinguish wheel power from battery electrical power and true zero-propulsion coasting from low-power driving. | M | CI-2027 Art. 56; WP04-DERIVED | Output labels and calculation checks distinguish power definitions (I/T). | Proposed |
| STR-04 | Provide a Python dashboard displaying velocity, distance, power, cumulative energy, SOC, completion time and constraint status. | M | WP04-GANTT | Each plot is driven by shared simulation results and labelled units (I/T). | Proposed |
| STR-05 | Support MATLAB–Python data exchange using a documented input/output schema and informative errors. | M | WP04-GANTT | Round-trip sample profile and results verified; invalid inputs rejected (T). | Proposed |
| STR-06 | Compare scenarios and export parameters, results and plots with reproducible run metadata. | D | WP04-DERIVED | Saved results include input configuration and model version (I/T). | Proposed |
| STR-07 | Support track-specific segment-based strategies and speed constraints when circuit data are available. | D | WP04-GANTT; WP04-DERIVED | Segment changes yield traceable local strategy changes without violating constraints (T). | Proposed |

## 7. Verification and validation requirements

| ID | Requirement — the model **shall**... | Priority | Source | Acceptance criterion / verification | Status |
|---|---|---|---|---|---|
| VER-01 | Maintain documented assumptions, units, sources and parameter confidence for all baseline inputs. | M | WP04-GANTT; WP04-DERIVED | Every non-derived baseline numerical parameter has a source or is explicitly marked assumed (I). | Proposed |
| VER-02 | Pass independent hand-calculation tests for road loads, torque/power, energy integration and race-time logic before optimisation claims. | M | WP04-GANTT; WP04-DERIVED | Defined reference test suite passes; tolerances recorded in `verification_plan.md` (A/T). | Proposed |
| VER-03 | Record and investigate simulation constraint violations rather than silently clipping or accepting them. | M | WP04-DERIVED | Infeasible test profile produces explicit failure reason (T). | Proposed |
| VER-04 | Compare model predictions with available WP03 component data and later experimental measurements; quantify residuals. | D | WP04-GANTT | Validation plots and error metrics documented when test data exist (C). | Proposed |
| VER-05 | Carry out parameter sensitivity/robustness studies for mass, CdA, rolling resistance and efficiency assumptions. | D | WP04-GANTT | Document sensitivity ranges and effect on energy/feasibility (T). | Proposed |

## 8. Minimum deliverables and Gantt traceability

| Gantt milestone | Planned weeks | Required evidence / files |
|---|---|---|
| Vehicle requirements and preliminary parameters | W3 | `docs/model_requirements.md`, `docs/assumptions_and_sources.md`, `config/*.json` |
| Road loads, torque/power, candidate components | W3–4 | `matlab/calculate_road_loads.m`, `matlab/calculate_powertrain_requirements.m`, `matlab/evaluate_components.m` |
| MATLAB longitudinal and Simulink powertrain model | W4–6 | MATLAB numerical model, `simulink/vehicle_powertrain_model.slx` (created later), verification results |
| Dashboard, baseline strategies and Python–MATLAB link | W3–7 | `python/dashboard.py`, `track_processing.py`, `driving_strategies.py`, `optimisation.py`, `matlab_interface.py` |
| Integration issue resolution and stability | W7–13 | End-to-end test reports, issue log, updated assumptions |
| Sensitivity, telemetry comparison, multi-track optimisation | W15–22 | `tests/`, `results/`, validation and robustness plots |
| Documentation | W3–23 | Versioned docs, traceability and final report evidence |

**Verification planning note:** The Gantt includes baseline verification in W3, ahead of W4–6 implementation. Interpret W3 as analytical reference calculations and verification-plan definition; run executable baseline verification as each model component is implemented.

## 9. Decisions and missing data to resolve

- [ ] Confirm 2027 Chapter II event, distance, lap count, time allowance and compulsory stop details.
- [ ] Obtain official track coordinates, elevation and designated stop positions (if available).
- [ ] Agree mass accounting with chassis team; determine driver/equipment/ballast values and interpretation of ballast in the vehicle-mass check.
- [ ] Confirm vehicle wheel radius, CdA, Crr, gear ratio, motor torque–speed envelope and efficiency information.
- [ ] Agree WP03 motor-controller compliance ownership, battery pack voltage range, rated Wh, current limits and BMS protection thresholds.
- [ ] Define measured versus exempt auxiliary electrical loads and regenerative energy treatment at the joulemeter boundary.
- [ ] Define numerical acceptance tolerances and MATLAB–Python input/output schema.
- [ ] Obtain and review the original pulse-and-glide MATLAB script before using its results as a verified benchmark.

## 10. References

- **[CI-2027]** Shell Eco-marathon, *2027 Official Rules, Chapter I* (team-provided PDF). Relevant articles listed in Section 2.
- **[CII-PL-2026]** Shell Eco-marathon, *Poland 2026 Official Rules, Chapter II* (team-provided PDF). Articles 225–227, 231.
- **[WP04-GANTT]** Warwick Eco Racing WP04, *Activity/Deliverable Gantt Chart*, provided 20 October 2026.

**Change control:** When the applicable 2027 Chapter II becomes available, revise the source register, `config/competition_rules.json`, all RACE requirements and affected tests before describing a strategy as 2027-compliant.
