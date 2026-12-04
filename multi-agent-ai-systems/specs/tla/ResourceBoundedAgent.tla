---------------------------- MODULE ResourceBoundedAgent ----------------------------
(*
 * Resource-Bounded Agent Specification
 *
 * This module specifies an agent with explicit resource bounds:
 * - CPU budget limits computation time
 * - Memory budget limits data storage
 * - Action budget limits operation count
 * - Agent degrades gracefully when resources are low
 * - Safety invariants preserved even in degraded mode
 *)

EXTENDS Integers, Sequences, FiniteSets, Reals

-----------------------------------------------------------------------------
(* Constant Definitions *)

CONSTANTS
    Task,               (* Set of possible tasks *)
    Priority,           (* Set of priority levels *)
    MAX_CPU,            (* Maximum CPU units available *)
    MAX_MEMORY,         (* Maximum memory units available *)
    MAX_ACTIONS,        (* Maximum actions allowed *)
    DEGRADE_THRESHOLD,  (* Resource level triggering degradation *)
    CRITICAL_THRESHOLD  (* Resource level triggering critical mode *)

ASSUME
    /\ Task # {}
    /\ IsFiniteSet(Task)
    /\ Priority = 1..5    (* Priority 1 = highest, 5 = lowest *)
    /\ MAX_CPU \in Nat /\ MAX_CPU > 0
    /\ MAX_MEMORY \in Nat /\ MAX_MEMORY > 0
    /\ MAX_ACTIONS \in Nat /\ MAX_ACTIONS > 0
    /\ DEGRADE_THRESHOLD \in Nat /\ DEGRADE_THRESHOLD > 0
    /\ CRITICAL_THRESHOLD \in Nat /\ CRITICAL_THRESHOLD > 0
    /\ CRITICAL_THRESHOLD < DEGRADE_THRESHOLD
    /\ DEGRADE_THRESHOLD < MAX_CPU
    /\ DEGRADE_THRESHOLD < MAX_MEMORY

-----------------------------------------------------------------------------
(* Type Definitions *)

AgentMode == {"NORMAL", "DEGRADED", "CRITICAL", "HALTED"}

TaskStatus == {"PENDING", "RUNNING", "COMPLETED", "FAILED", "CANCELLED"}

(* Task record: [id, priority, cpuCost, memoryCost, minMode] *)
TaskRecord == [
    id: Task,
    priority: Priority,
    cpuCost: 0..MAX_CPU,
    memoryCost: 0..MAX_MEMORY,
    minMode: AgentMode
]

-----------------------------------------------------------------------------
(* Variable Declarations *)

VARIABLES
    mode,               (* Current operational mode *)
    cpuAvailable,       (* Remaining CPU budget *)
    memoryAvailable,    (* Remaining memory budget *)
    actionsRemaining,   (* Remaining action budget *)
    taskQueue,          (* Sequence of pending tasks *)
    taskStatus,         (* taskStatus[t] = status of task t *)
    currentTask,        (* Currently executing task (or None) *)
    completedTasks,     (* Set of completed task IDs *)
    violationCount,     (* Number of bound violations detected *)
    recoveryAttempts    (* Number of recovery attempts made *)

(* State tuple *)
vars == <<mode, cpuAvailable, memoryAvailable, actionsRemaining,
          taskQueue, taskStatus, currentTask, completedTasks,
          violationCount, recoveryAttempts>>

None == CHOOSE x : x \notin Task

-----------------------------------------------------------------------------
(* Type Invariant *)

TypeInvariant ==
    /\ mode \in AgentMode
    /\ cpuAvailable \in 0..MAX_CPU
    /\ memoryAvailable \in 0..MAX_MEMORY
    /\ actionsRemaining \in 0..MAX_ACTIONS
    /\ taskQueue \in Seq(Task)
    /\ taskStatus \in [Task -> TaskStatus]
    /\ currentTask \in Task \cup {None}
    /\ completedTasks \subseteq Task
    /\ violationCount \in Nat
    /\ recoveryAttempts \in Nat

-----------------------------------------------------------------------------
(* Helper Functions *)

(* Calculate resource ratio (0.0 to 1.0) *)
ResourceRatio(available, maximum) ==
    IF maximum = 0 THEN 0 ELSE (available * 100) \div maximum

(* Determine mode based on resource levels *)
DetermineMode(cpu, mem, actions) ==
    LET cpuRatio == ResourceRatio(cpu, MAX_CPU)
        memRatio == ResourceRatio(mem, MAX_MEMORY)
        actionRatio == ResourceRatio(actions, MAX_ACTIONS)
        minRatio == Min(cpuRatio, Min(memRatio, actionRatio))
    IN
        IF minRatio <= CRITICAL_THRESHOLD
        THEN "CRITICAL"
        ELSE IF minRatio <= DEGRADE_THRESHOLD
             THEN "DEGRADED"
             ELSE "NORMAL"

(* Check if task can be executed in current mode *)
CanExecuteInMode(t, m) ==
    CASE m = "NORMAL" -> TRUE
      [] m = "DEGRADED" -> taskStatus[t].priority <= 3
      [] m = "CRITICAL" -> taskStatus[t].priority <= 2
      [] m = "HALTED" -> FALSE

(* Check if sufficient resources for task *)
HasSufficientResources(t) ==
    /\ cpuAvailable >= taskStatus[t].cpuCost
    /\ memoryAvailable >= taskStatus[t].memoryCost
    /\ actionsRemaining > 0

(* Get highest priority pending task executable in current mode *)
HighestPriorityTask ==
    LET executable == {t \in Task :
            /\ taskStatus[t].id \in Range(taskQueue)
            /\ CanExecuteInMode(t, mode)
            /\ HasSufficientResources(t)}
    IN
        IF executable = {}
        THEN None
        ELSE CHOOSE t \in executable :
            \A u \in executable : taskStatus[t].priority <= taskStatus[u].priority

(* Remove task from queue *)
RemoveFromQueue(t) ==
    SelectSeq(taskQueue, LAMBDA x : x # t)

(* Range of a sequence *)
Range(s) == {s[i] : i \in DOMAIN s}

(* Minimum of two numbers *)
Min(a, b) == IF a < b THEN a ELSE b

-----------------------------------------------------------------------------
(* Initial State *)

Init ==
    /\ mode = "NORMAL"
    /\ cpuAvailable = MAX_CPU
    /\ memoryAvailable = MAX_MEMORY
    /\ actionsRemaining = MAX_ACTIONS
    /\ taskQueue \in Seq(Task)  (* Non-deterministic initial queue *)
    /\ taskStatus = [t \in Task |->
        [id |-> t,
         priority |-> CHOOSE p \in Priority : TRUE,
         cpuCost |-> CHOOSE c \in 1..(MAX_CPU \div 2) : TRUE,
         memoryCost |-> CHOOSE m \in 1..(MAX_MEMORY \div 2) : TRUE,
         minMode |-> "NORMAL"]]
    /\ currentTask = None
    /\ completedTasks = {}
    /\ violationCount = 0
    /\ recoveryAttempts = 0

-----------------------------------------------------------------------------
(* Actions *)

(* Submit new task to queue *)
SubmitTask ==
    /\ mode \in {"NORMAL", "DEGRADED"}
    /\ \E t \in Task :
        /\ t \notin Range(taskQueue)
        /\ t \notin completedTasks
        /\ taskStatus[t] \in {"PENDING", "FAILED"}
        /\ taskQueue' = Append(taskQueue, t)
        /\ taskStatus' = [taskStatus EXCEPT ![t] = "PENDING"]
    /\ UNCHANGED <<mode, cpuAvailable, memoryAvailable, actionsRemaining,
                   currentTask, completedTasks, violationCount, recoveryAttempts>>

(* Start executing a task *)
StartTask ==
    /\ currentTask = None
    /\ mode # "HALTED"
    /\ taskQueue # <<>>
    /\ LET nextTask == HighestPriorityTask
       IN
        /\ nextTask # None
        /\ currentTask' = nextTask
        /\ taskStatus' = [taskStatus EXCEPT ![nextTask] = "RUNNING"]
        /\ taskQueue' = RemoveFromQueue(nextTask)
        /\ actionsRemaining' = actionsRemaining - 1
    /\ UNCHANGED <<mode, cpuAvailable, memoryAvailable, completedTasks,
                   violationCount, recoveryAttempts>>

(* Complete current task *)
CompleteTask ==
    /\ currentTask # None
    /\ LET t == currentTask
           cost == taskStatus[t].cpuCost
           memCost == taskStatus[t].memoryCost
       IN
        /\ cpuAvailable' = cpuAvailable - cost
        /\ memoryAvailable' = memoryAvailable - memCost
        /\ taskStatus' = [taskStatus EXCEPT ![t] = "COMPLETED"]
        /\ completedTasks' = completedTasks \cup {t}
        /\ currentTask' = None
        /\ mode' = DetermineMode(cpuAvailable', memoryAvailable', actionsRemaining)
    /\ UNCHANGED <<actionsRemaining, taskQueue, violationCount, recoveryAttempts>>

(* Cancel current task (resource insufficient) *)
CancelTask ==
    /\ currentTask # None
    /\ LET t == currentTask
       IN
        /\ ~HasSufficientResources(t)
        /\ taskStatus' = [taskStatus EXCEPT ![t] = "CANCELLED"]
        /\ currentTask' = None
        /\ violationCount' = violationCount + 1
    /\ UNCHANGED <<mode, cpuAvailable, memoryAvailable, actionsRemaining,
                   taskQueue, completedTasks, recoveryAttempts>>

(* Detect bound violation and enter appropriate mode *)
HandleViolation ==
    /\ mode \in {"NORMAL", "DEGRADED"}
    /\ / cpuAvailable <= CRITICAL_THRESHOLD
       / memoryAvailable <= CRITICAL_THRESHOLD
       / actionsRemaining <= 0
    /\ mode' = "CRITICAL"
    /\ violationCount' = violationCount + 1
    /\ UNCHANGED <<cpuAvailable, memoryAvailable, actionsRemaining,
                   taskQueue, taskStatus, currentTask, completedTasks, recoveryAttempts>>

(* Attempt recovery from critical mode *)
AttemptRecovery ==
    /\ mode = "CRITICAL"
    /\ recoveryAttempts < 3
    /\ recoveryAttempts' = recoveryAttempts + 1
    /\ IF / cpuAvailable > CRITICAL_THRESHOLD
          / memoryAvailable > CRITICAL_THRESHOLD
       THEN (* Partial recovery to degraded mode *)
            mode' = "DEGRADED"
       ELSE (* No recovery possible - halt *)
            mode' = "HALTED"
    /\ UNCHANGED <<cpuAvailable, memoryAvailable, actionsRemaining,
                   taskQueue, taskStatus, currentTask, completedTasks, violationCount>>

(* Enter halted mode (all resources exhausted) *)
EnterHalted ==
    /\ mode \in {"NORMAL", "DEGRADED", "CRITICAL"}
    /\ cpuAvailable = 0
    /\ memoryAvailable = 0
    /\ actionsRemaining = 0
    /\ mode' = "HALTED"
    /\ currentTask' = None
    /\ UNCHANGED <<cpuAvailable, memoryAvailable, actionsRemaining,
                   taskQueue, taskStatus, completedTasks, violationCount, recoveryAttempts>>

(* Reclaim resources from completed tasks (garbage collection) *)
ReclaimResources ==
    /\ mode # "HALTED"
    /\ completedTasks # {}
    /\ LET reclaimedCPU == Cardinality(completedTasks) * 5
           reclaimedMem == Cardinality(completedTasks) * 10
       IN
        /\ cpuAvailable' = Min(MAX_CPU, cpuAvailable + reclaimedCPU)
        /\ memoryAvailable' = Min(MAX_MEMORY, memoryAvailable + reclaimedMem)
        /\ completedTasks' = {}
        /\ mode' = DetermineMode(cpuAvailable', memoryAvailable', actionsRemaining)
    /\ UNCHANGED <<actionsRemaining, taskQueue, taskStatus, currentTask,
                   violationCount, recoveryAttempts>>

-----------------------------------------------------------------------------
(* Next State Relation *)

Next ==
    \/ SubmitTask
    \/ StartTask
    \/ CompleteTask
    \/ CancelTask
    \/ HandleViolation
    \/ AttemptRecovery
    \/ EnterHalted
    \/ ReclaimResources

(* Complete specification *)
Spec == Init /\ [][Next]_vars
        /\ WF_vars(StartTask)
        /\ WF_vars(CompleteTask)
        /\ WF_vars(HandleViolation)

-----------------------------------------------------------------------------
(* Safety Properties *)

(* Type invariant always holds *)
TypeSafety == []TypeInvariant

(* Resources never go negative *)
NonNegativeResources ==
    [](cpuAvailable >= 0 /\ memoryAvailable >= 0 /\ actionsRemaining >= 0)

(* Resources never exceed maximum *)
BoundedResources ==
    [](cpuAvailable <= MAX_CPU /\ memoryAvailable <= MAX_MEMORY
       /\ actionsRemaining <= MAX_ACTIONS)

(* In HALTED mode, all resources are exhausted *)
HaltedImpliesExhausted ==
    [](mode = "HALTED" =>
        cpuAvailable = 0 /\ memoryAvailable = 0 /\ actionsRemaining = 0)

(* Only one task runs at a time *)
SingleTaskExecution ==
    [](currentTask # None =>
        taskStatus[currentTask] = "RUNNING")

(* Completed tasks stay completed *)
CompletedTasksPersistent ==
    [](\A t \in completedTasks : taskStatus[t] = "COMPLETED")

(* Violation count is monotonic *)
MonotonicViolations ==
    [][violationCount' >= violationCount]_vars

(* Critical mode respects priority filtering *)
CriticalModePriority ==
    [](mode = "CRITICAL" =>
        \A t \in Task : taskStatus[t].priority > 2 => ~CanExecuteInMode(t, mode))

-----------------------------------------------------------------------------
(* Liveness Properties *)
(* Every submitted task is eventually completed, cancelled, or failed *)
TaskCompletion ==
    \A t \in Task :
        [](t \in Range(taskQueue) =>
            <>(taskStatus[t] \in {"COMPLETED", "CANCELLED", "FAILED"}))

(* If resources available, eventually start a task *)
ProgressWhenResources ==
    []((mode # "HALTED" /\ taskQueue # <<>> /\ currentTask = None)
       => <>(currentTask # None \/ mode = "HALTED"))

(* Violations are eventually handled *)
ViolationHandling ==
    [](/ cpuAvailable <= CRITICAL_THRESHOLD
        / memoryAvailable <= CRITICAL_THRESHOLD
        => <>(mode \in {"CRITICAL", "HALTED"}))

(* Recovery is attempted after violations *)
RecoveryAttempted ==
    [](violationCount > 0 /\ mode = "CRITICAL"
       => <>(mode # "CRITICAL" \/ recoveryAttempts >= 3))

-----------------------------------------------------------------------------
(* State Constraints for Model Checking *)

(* Limit task queue length *)
QueueLengthConstraint == Len(taskQueue) <= Cardinality(Task)

(* Limit violation count *)
ViolationConstraint == violationCount <= 10

(* Limit recovery attempts *)
RecoveryConstraint == recoveryAttempts <= 3

=============================================================================
