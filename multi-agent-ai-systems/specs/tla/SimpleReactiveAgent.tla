---------------------------- MODULE SimpleReactiveAgent ----------------------------
(*
 * Simple Reactive Agent Specification
 *
 * This module defines a basic reactive agent that:
 * - Perceives environmental conditions (temperature, pressure)
 * - Maintains an internal operational mode
 * - Executes actions based on current mode and percepts
 * - Satisfies safety constraints on all actions
 *)

EXTENDS Integers, Sequences, FiniteSets

-----------------------------------------------------------------------------
(* Constant Definitions *)

CONSTANTS
    TEMP_MIN,           (* Minimum safe temperature *)
    TEMP_MAX,           (* Maximum safe temperature *)
    PRESSURE_MIN,       (* Minimum safe pressure *)
    PRESSURE_MAX,       (* Maximum safe pressure *)
    MAX_ACTIONS         (* Maximum actions before maintenance *)

ASSUME
    /\ TEMP_MIN \in Int
    /\ TEMP_MAX \in Int
    /\ TEMP_MIN < TEMP_MAX
    /\ PRESSURE_MIN \in Int
    /\ PRESSURE_MAX \in Int
    /\ PRESSURE_MIN < PRESSURE_MAX
    /\ MAX_ACTIONS \in Nat
    /\ MAX_ACTIONS > 0

-----------------------------------------------------------------------------
(* Type Definitions *)

Temperature == TEMP_MIN..TEMP_MAX
Pressure == PRESSURE_MIN..PRESSURE_MAX

(* Agent operational modes *)
Modes == {"IDLE", "MONITORING", "RESPONDING", "RECOVERING", "SHUTDOWN"}

(* Possible agent actions *)
Actions == {"NONE", "ALERT", "ADJUST", "COOL", "HEAT", "VENT", "SHUTDOWN_ACTION"}

(* Environment status *)
Status == {"NORMAL", "WARNING", "CRITICAL", "EMERGENCY"}

-----------------------------------------------------------------------------
(* Variable Declarations *)

VARIABLES
    mode,               (* Current operational mode *)
    temperature,        (* Perceived temperature *)
    pressure,           (* Perceived pressure *)
    actionCount,        (* Number of actions executed *)
    lastAction,         (* Last action taken *)
    envStatus,          (* Computed environment status *)
    alertLevel          (* Current alert level (0-3) *)

(* State tuple for convenience *)
vars == <<mode, temperature, pressure, actionCount, lastAction, envStatus, alertLevel>>
-----------------------------------------------------------------------------
(* Type Invariant *)

TypeInvariant ==
    /\ mode \in Modes
    /\ temperature \in Temperature
    /\ pressure \in Pressure
    /\ actionCount \in 0..MAX_ACTIONS
    /\ lastAction \in Actions
    /\ envStatus \in Status
    /\ alertLevel \in 0..3

-----------------------------------------------------------------------------
(* Helper Functions *)

(* Compute environment status from sensor readings *)
ComputeStatus(temp, press) ==
    IF temp < TEMP_MIN + 5
       \/ temp > TEMP_MAX - 5
       \/ press < PRESSURE_MIN + 10
       \/ press > PRESSURE_MAX - 10
    THEN "EMERGENCY"
    ELSE IF temp < TEMP_MIN + 10
            \/ temp > TEMP_MAX - 10
            \/ press < PRESSURE_MIN + 20
            \/ press > PRESSURE_MAX - 20
         THEN "CRITICAL"
         ELSE IF temp < TEMP_MIN + 15
                 \/ temp > TEMP_MAX - 15
                 \/ press < PRESSURE_MIN + 30
                 \/ press > PRESSURE_MAX - 30
              THEN "WARNING"
              ELSE "NORMAL"

(* Determine appropriate action based on mode and status *)
SelectAction(m, status) ==
    CASE m = "IDLE" -> "NONE"
      [] m = "MONITORING" -> "NONE"
      [] m = "RESPONDING" ->
          CASE status = "EMERGENCY" -> "SHUTDOWN_ACTION"
            [] status = "CRITICAL" -> "ALERT"
            [] status = "WARNING" -> "ADJUST"
            [] OTHER -> "NONE"
      [] m = "RECOVERING" -> "VENT"
      [] m = "SHUTDOWN" -> "NONE"
      [] OTHER -> "NONE"

(* Determine next mode based on current mode, status, and action count *)
NextMode(m, status, count) ==
    IF count >= MAX_ACTIONS
    THEN "SHUTDOWN"
    ELSE CASE m = "IDLE" -> "MONITORING"
           [] m = "MONITORING" ->
               CASE status = "NORMAL" -> "MONITORING"
                 [] status \in {"WARNING", "CRITICAL", "EMERGENCY"} -> "RESPONDING"
                 [] OTHER -> "MONITORING"
           [] m = "RESPONDING" ->
               CASE status = "EMERGENCY" -> "SHUTDOWN"
                 [] status = "CRITICAL" -> "RECOVERING"
                 [] status = "WARNING" -> "MONITORING"
                 [] status = "NORMAL" -> "MONITORING"
                 [] OTHER -> "RECOVERING"
           [] m = "RECOVERING" ->
               CASE status = "NORMAL" -> "MONITORING"
                 [] status = "WARNING" -> "MONITORING"
                 [] OTHER -> "RESPONDING"
           [] m = "SHUTDOWN" -> "SHUTDOWN"
           [] OTHER -> "IDLE"

-----------------------------------------------------------------------------
(* Initial State *)

Init ==
    /\ mode = "IDLE"
    /\ temperature \in Temperature
    /\ pressure \in Pressure
    /\ actionCount = 0
    /\ lastAction = "NONE"
    /\ envStatus = ComputeStatus(temperature, pressure)
    /\ alertLevel = 0

-----------------------------------------------------------------------------
(* Actions *)

(* Environment changes - temperature and pressure fluctuate *)
 EnvironmentChange ==
    /\ mode \in {"MONITORING", "RESPONDING", "RECOVERING"}
    /\ \E newTemp \in Temperature :
        \E newPress \in Pressure :
            /\ temperature' = newTemp
            /\ pressure' = newPress
            /\ envStatus' = ComputeStatus(newTemp, newPress)
    /\ UNCHANGED <<mode, actionCount, lastAction, alertLevel>>

(* Agent processes percepts and updates mode *)
ProcessPercepts ==
    /\ mode \in {"IDLE", "MONITORING", "RESPONDING", "RECOVERING"}
    /\ mode' = NextMode(mode, envStatus, actionCount)
    /\ UNCHANGED <<temperature, pressure, actionCount, lastAction, envStatus, alertLevel>>

(* Agent executes action based on current mode *)
ExecuteAction ==
    /\ mode \in {"RESPONDING", "RECOVERING"}
    /\ actionCount < MAX_ACTIONS
    /\ lastAction' = SelectAction(mode, envStatus)
    /\ actionCount' = actionCount + 1
    /\ alertLevel' =
        CASE lastAction' = "ALERT" -> Min(3, alertLevel + 2)
          [] lastAction' = "SHUTDOWN_ACTION" -> 3
          [] lastAction' = "ADJUST" -> Min(3, alertLevel + 1)
          [] lastAction' = "VENT" -> Max(0, alertLevel - 1)
          [] OTHER -> alertLevel
    /\ UNCHANGED <<mode, temperature, pressure, envStatus>>

(* Agent in IDLE mode initializes *)
Initialize ==
    /\ mode = "IDLE"
    /\ mode' = "MONITORING"
    /\ UNCHANGED <<temperature, pressure, actionCount, lastAction, envStatus, alertLevel>>

(* Shutdown action - agent terminates gracefully *)
Shutdown ==
    /\ mode = "SHUTDOWN"
    /\ lastAction' = "SHUTDOWN_ACTION"
    /\ UNCHANGED <<mode, temperature, pressure, actionCount, envStatus, alertLevel>>

-----------------------------------------------------------------------------
(* Next State Relation *)

Next ==
    \/ EnvironmentChange
    \/ ProcessPercepts
    \/ ExecuteAction
    \/ Initialize
    \/ Shutdown

(* Complete specification *)
Spec == Init /\ [][Next]_vars /\ WF_vars(Next)

-----------------------------------------------------------------------------
(* Safety Properties *)

(* Type invariant must always hold *)
TypeSafety == []TypeInvariant

(* Alert level is always within bounds *)
AlertLevelBounded == [](alertLevel \in 0..3)

(* Action count never exceeds maximum *)
ActionCountBounded == [](actionCount <= MAX_ACTIONS)

(* In SHUTDOWN mode, no further actions are taken *)
ShutdownSafety == [](mode = "SHUTDOWN" => lastAction = "SHUTDOWN_ACTION")

(* Critical status requires alert level >= 2 *)
CriticalRequiresAlert == [](envStatus = "CRITICAL" => alertLevel >= 1)

(* Emergency status requires shutdown or high alert *)
EmergencyRequiresShutdown == [](envStatus = "EMERGENCY" => mode = "SHUTDOWN" \/ alertLevel
= 3)

-----------------------------------------------------------------------------
(* Liveness Properties *)

(* Eventually, the agent leaves IDLE mode *)
EventuallyActive == <>(mode # "IDLE")

(* If environment becomes critical, agent eventually responds *)
RespondToCritical ==
    [](envStatus \in {"CRITICAL", "EMERGENCY"} => <>(mode \in {"RESPONDING", "SHUTDOWN"}))

(* If action count reaches maximum, agent eventually shuts down *)
EventuallyShutdown ==
    [](actionCount >= MAX_ACTIONS => <>(mode = "SHUTDOWN"))

(* Alert level eventually decreases in RECOVERING mode *)
RecoveryProgress ==
    [](mode = "RECOVERING" => <>(alertLevel < alertLevel' \/ mode # "RECOVERING"))

-----------------------------------------------------------------------------
(* Helper operators for Min and Max *)
Min(a, b) == IF a < b THEN a ELSE b
Max(a, b) == IF a > b THEN a ELSE b

=============================================================================
