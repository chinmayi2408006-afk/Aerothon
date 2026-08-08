"""
backend.py
==========
FastAPI bridge between the Hybrid-Electric UAV Mission Dashboard (dashboard.html)
and your Simulink model (aerothon_chinnu_backup.slx).

WHAT THIS DOES
--------------
1. Exposes POST /api/simulate — the dashboard's "Run Simulation" button posts the
   full set of user-editable variables (weights, aero, propulsion, mission) here
   as JSON.
2. Pushes each variable into the MATLAB base workspace under the SAME names your
   .slx model already expects (MTOW, Payload, FuelWeight, BatteryWeight, ...).
3. Runs the model with sim() / MATLAB Engine, waits for it to finish.
4. Pulls the logged signals back out of the Simulink "To Workspace" / logsout
   data and returns them as JSON in the exact shape the dashboard's
   computeOutputs() produces, so the frontend can swap from its local physics
   estimate to real Simulink output with zero UI changes.
5. Falls back to a pure-Python physics estimate (same formulas as the frontend)
   if MATLAB Engine isn't installed/licensed on this machine, so you can develop
   and demo the dashboard without MATLAB running.

SETUP
-----
    pip install fastapi uvicorn pydantic
    # Only if you want the real Simulink connection:
    #   cd "matlabroot/extern/engines/python"
    #   python setup.py install
    # (MATLAB Engine API for Python — must match your installed MATLAB version)

RUN
---
    uvicorn backend:app --reload --port 8000

Then in dashboard.html set:
    const USE_BACKEND = true;
    const BACKEND_URL = "http://localhost:8000/api/simulate";

MODEL WIRING (edit MODEL_NAME and the variable map below to match your .slx)
-----------------------------------------------------------------------
Your model already has a Mission Scheduler, Environment/Aero, ECMS energy
management, Engine/Generator, Battery and Electric Motor subsystems. This file
assumes each of those subsystems reads its parameters from MATLAB base-workspace
variables of the names listed in VARIABLE_MAP (left = dashboard field, right =
MATLAB/Simulink variable name). Rename the right-hand side to match whatever
your blocks actually reference (check block mask parameters / Model Explorer).
"""

from __future__ import annotations
import math
import time
from typing import Optional

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel

app = FastAPI(title="Hybrid-Electric UAV Mission Backend")

# Allow the dashboard (served from anywhere, incl. file:// during dev) to call this API.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

MODEL_NAME = "aerothon_chinnu_backup"   # the .slx file, without extension
MODEL_PATH = "./aerothon_chinnu_backup.slx"

# dashboard field -> MATLAB base-workspace variable name expected by the .slx model
VARIABLE_MAP = {
    "mtow":        "MTOW",
    "empty":       "EmptyWeight",
    "payload":     "Payload",
    "fuel":        "FuelWeight",
    "batt":        "BatteryWeight",
    "wingArea":    "WingArea",
    "wingSpan":    "WingSpan",
    "aspectRatio": "AspectRatio",
    "ldRatio":     "LiftDragRatio",
    "clCruise":    "ClCruise",
    "cdCruise":    "CdCruise",
    "propEff":     "PropEfficiency",
    "motorEff":    "MotorEfficiency",
    "engineEff":   "EngineEfficiency",
    "battCap":     "BatteryCapacity",
    "battV":       "BatteryVoltage",
    "engP":        "EnginePower",
    "motP":        "MotorPower",
    "sfc":         "SFC",
    "hybridSplit": "HybridRatio",
    "reserveFuel": "ReserveFuel",
    "reserveBatt": "ReserveBattery",
    "missionDist": "MissionDistance",
    "cruiseSpeed": "CruiseSpeed",
    "loiterTime":  "LoiterTime",
    "climbRate":   "ClimbRate",
    "cruiseAlt":   "CruiseAltitude",
}

# logged Simulink signal name -> key expected by the dashboard's renderOutputs()
OUTPUT_SIGNAL_MAP = {
    "currentWeight":  "AircraftWeight",
    "fuelRemaining":  "FuelRemaining",
    "soc":            "BatterySOC",
    "batteryHealth":  "BatteryHealth",
    "enginePower":    "EnginePowerOut",
    "motorPower":     "MotorPowerOut",
    "totalPower":     "TotalPower",
    "engineRPM":      "EngineRPM",
    "motorRPM":       "MotorRPM",
    "propRPM":        "PropRPM",
    "lift":           "Lift",
    "drag":           "Drag",
    "thrust":         "Thrust",
    "airspeed":       "Airspeed",
    "groundSpeed":    "GroundSpeed",
    "mach":           "MachNumber",
    "wingLoading":    "WingLoading",
    "powerLoading":   "PowerLoading",
    "fuelBurnRate":   "FuelBurnRate",
    "systemEff":      "SystemEfficiency",
    "hybridEff":      "HybridEfficiency",
    "missionEff":     "MissionEfficiency",
    "range":          "EstimatedRange",
    "endurance":      "EstimatedEndurance",
    "missionSuccess": "MissionSuccessProbability",
    "predictedLandingFuel":    "PredictedLandingFuel",
    "predictedLandingBattery": "PredictedLandingBattery",
}


class SimInputs(BaseModel):
    mtow: float
    empty: float
    payload: float
    fuel: float
    batt: float
    wingArea: float
    wingSpan: float
    aspectRatio: Optional[float] = None
    ldRatio: float
    clCruise: float
    cdCruise: float
    propEff: float
    motorEff: float
    engineEff: float
    battCap: float
    battV: float
    engP: float
    motP: float
    sfc: float
    hybridSplit: float
    reserveFuel: float
    reserveBatt: float
    missionDist: float
    cruiseSpeed: float
    loiterTime: float
    climbRate: float
    cruiseAlt: float
    payloadType: Optional[str] = None
    optObjective: Optional[str] = None


# ---------------------------------------------------------------------------
# MATLAB Engine session (lazy singleton — starting MATLAB is slow, do it once)
# ---------------------------------------------------------------------------
_engine = None
_engine_error = None


def get_engine():
    """Start (or reuse) a MATLAB Engine session with the model pre-loaded."""
    global _engine, _engine_error
    if _engine is not None:
        return _engine
    if _engine_error is not None:
        return None
    try:
        import matlab.engine  # requires MATLAB Engine API for Python
        eng = matlab.engine.start_matlab()
        eng.load_system(MODEL_NAME, nargout=0)
        _engine = eng
        return eng
    except Exception as exc:  # MATLAB not installed / not licensed / model missing
        _engine_error = str(exc)
        print(f"[backend] MATLAB Engine unavailable, falling back to local model: {exc}")
        return None


def run_simulink(inputs: SimInputs) -> Optional[dict]:
    """Push inputs to the MATLAB workspace, run the model, pull outputs back."""
    eng = get_engine()
    if eng is None:
        return None

    import matlab.engine  # noqa: F401  (already confirmed importable by get_engine)

    data = inputs.dict()
    if not data.get("aspectRatio"):
        data["aspectRatio"] = (data["wingSpan"] ** 2) / data["wingArea"]

    # 1. push every dashboard variable into MATLAB's base workspace under the
    #    name your .slx model actually reads (see VARIABLE_MAP above).
    for field, matlab_name in VARIABLE_MAP.items():
        if field in data and data[field] is not None:
            eng.workspace[matlab_name] = float(data[field])

    # 2. run the model. simOut carries logged signals if the model uses a
    #    "To Workspace" block set to output a Simulink.SimulationOutput, or
    #    logs signals via signal logging (logsout).
    sim_out = eng.sim(MODEL_NAME, nargout=1)

    # 3. pull each logged signal back out. Adjust this extraction to match
    #    how your model actually logs data (Dataset / timeseries / struct).
    outputs = {}
    try:
        logsout = eng.eval("out.logsout", nargout=1)
        for dash_key, signal_name in OUTPUT_SIGNAL_MAP.items():
            try:
                val = eng.eval(f"out.logsout.get('{signal_name}').Values.Data(end)", nargout=1)
                outputs[dash_key] = float(val)
            except Exception:
                pass
    except Exception as exc:
        print(f"[backend] could not read logsout, check model logging config: {exc}")

    return outputs or None


# ---------------------------------------------------------------------------
# Local physics fallback — mirrors the frontend's computeOutputs() so the
# dashboard behaves identically whether or not MATLAB is connected.
# ---------------------------------------------------------------------------
def local_physics_model(inp: SimInputs, t: float = 0.5) -> dict:
    g = 9.81
    rho_sl = 1.225
    rho = rho_sl * math.exp(-inp.cruiseAlt * 1000 / 8500)
    current_weight = inp.mtow - (inp.fuel * t * 0.65 + inp.batt * t * 0.02)
    vc = inp.cruiseSpeed / 3.6
    q = 0.5 * rho * vc * vc
    lift = q * inp.wingArea * inp.clCruise
    drag = lift / inp.ldRatio
    thrust = drag
    total_power_kw = (thrust * vc) / 1000 / (inp.propEff / 100)
    elec_share = inp.hybridSplit / 100
    motor_power = total_power_kw * elec_share
    engine_power = total_power_kw * (1 - elec_share)
    soc_start = 100 - inp.reserveBatt * 0.2
    soc = max(inp.reserveBatt, soc_start - t * (soc_start - inp.reserveBatt))
    fuel_remaining = max(inp.fuel * inp.reserveFuel / 100, inp.fuel * (1 - t * 0.85))
    fuel_burn_rate = (engine_power * inp.sfc) / 1000
    specific_energy = (total_power_kw * 1000) / (vc * 3.6) if total_power_kw > 0 else 0
    range_km = (
        inp.battCap * (1 - inp.reserveBatt / 100) * 1000 * (inp.propEff / 100) * (inp.motorEff / 100)
    ) / max(specific_energy, 1) + (
        inp.fuel * (1 - inp.reserveFuel / 100) / max(fuel_burn_rate, 0.01)
    ) * inp.cruiseSpeed
    endurance = range_km / max(inp.cruiseSpeed, 1)
    hybrid_eff = (inp.motorEff / 100) * elec_share + (inp.engineEff / 100) * (1 - elec_share)
    system_eff = hybrid_eff * (inp.propEff / 100)

    return {
        "currentWeight": current_weight,
        "fuelRemaining": fuel_remaining,
        "soc": soc,
        "batteryHealth": 98 - t * 2,
        "enginePower": engine_power,
        "motorPower": motor_power,
        "totalPower": engine_power + motor_power,
        "engineRPM": 4500 - t * 300,
        "motorRPM": (2200 - t * 150) * 3.1,
        "propRPM": 2200 - t * 150,
        "lift": lift,
        "drag": drag,
        "thrust": thrust,
        "airspeed": inp.cruiseSpeed,
        "groundSpeed": inp.cruiseSpeed * 0.98,
        "mach": vc / 340.3,
        "wingLoading": inp.mtow / inp.wingArea,
        "powerLoading": inp.mtow / max(total_power_kw, 0.1),
        "fuelBurnRate": fuel_burn_rate,
        "systemEff": system_eff * 100,
        "hybridEff": hybrid_eff * 100,
        "missionEff": max(40, 95 - t * 10),
        "range": range_km,
        "endurance": endurance,
        "missionSuccess": min(99, 80 + (15 if range_km > inp.missionDist else 0) + (4 if soc > inp.reserveBatt else 0)),
        "predictedLandingFuel": inp.fuel * inp.reserveFuel / 100,
        "predictedLandingBattery": inp.reserveBatt,
        "source": "local_python_fallback",
    }


@app.post("/api/simulate")
def simulate(inputs: SimInputs):
    started = time.time()
    result = run_simulink(inputs)
    if result is not None:
        result["source"] = "matlab_simulink"
    else:
        result = local_physics_model(inputs)
    result["elapsed_s"] = round(time.time() - started, 3)
    return result


@app.get("/api/status")
def status():
    eng_ok = get_engine() is not None
    return {
        "matlab_connected": eng_ok,
        "matlab_error": _engine_error,
        "model": MODEL_NAME,
    }


@app.on_event("shutdown")
def shutdown():
    global _engine
    if _engine is not None:
        try:
            _engine.quit()
        except Exception:
            pass
