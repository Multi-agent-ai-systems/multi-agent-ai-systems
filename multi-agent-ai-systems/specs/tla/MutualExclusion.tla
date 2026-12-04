---------------------------- MODULE MutualExclusion ----------------------------
(*
 * Token-Based Mutual Exclusion Protocol
 *
 * Agents compete for access to a shared critical resource.
 * A unique token grants exclusive access rights.
 * Protocol ensures:
 * - Mutual exclusion (at most one agent in critical section)
 * - No starvation (fair access to all agents)
 * - Deadlock freedom
 *)

EXTENDS Integers, FiniteSets, Sequences

CONSTANTS
    Agent,              (* Set of competing agents *)
    MAX_ACCESSES        (* Maximum accesses per agent for model checking *)

ASSUME
    /\ Agent # {}
    /\ IsFiniteSet(Agent)
    /\ MAX_ACCESSES \in Nat

VARIABLES
    tokenHolder,        (* Current holder of the access token *)
    accessCount,        (* accessCount[a] = times agent a accessed resource *)
    waitingQueue,       (* Sequence of agents waiting for token *)
    inCriticalSection   (* Set of agents currently in critical section *)

vars == <<tokenHolder, accessCount, waitingQueue, inCriticalSection>>

None == CHOOSE x : x \notin Agent

TypeInvariant ==
    /\ tokenHolder \in Agent \cup {None}
    /\ accessCount \in [Agent -> Nat]
    /\ waitingQueue \in Seq(Agent)
    /\ inCriticalSection \subseteq Agent

(* Initial state - token held by arbitrary agent *)
Init ==
    /\ tokenHolder \in Agent
    /\ accessCount = [a \in Agent |-> 0]
    /\ waitingQueue = <<>>
    /\ inCriticalSection = {}

(* Agent requests token *)
RequestToken(a) ==
    /\ tokenHolder # a
    /\ a \notin Range(waitingQueue)
    /\ waitingQueue' = Append(waitingQueue, a)
    /\ UNCHANGED <<tokenHolder, accessCount, inCriticalSection>>

(* Token holder enters critical section *)
EnterCritical(a) ==
    /\ tokenHolder = a
    /\ a \notin inCriticalSection
    /\ accessCount[a] < MAX_ACCESSES
    /\ inCriticalSection' = inCriticalSection \cup {a}
    /\ UNCHANGED <<tokenHolder, accessCount, waitingQueue>>

(* Token holder exits critical section and passes token *)
ExitCritical(a) ==
    /\ a \in inCriticalSection
    /\ inCriticalSection' = inCriticalSection \ {a}
    /\ accessCount' = [accessCount EXCEPT ![a] = @ + 1]
    /\ IF waitingQueue # <<>>
       THEN (* Pass to next waiting agent *)
            /\ tokenHolder' = Head(waitingQueue)
            /\ waitingQueue' = Tail(waitingQueue)
       ELSE (* Keep token, no one waiting *)
            UNCHANGED <<tokenHolder, waitingQueue>>

(* Next state relation *)
Next ==
    \E a \in Agent :
        \/ RequestToken(a)
        \/ EnterCritical(a)
        \/ ExitCritical(a)

Spec == Init /\ [][Next]_vars /\ WF_vars(Next)

(* Safety: Mutual exclusion *)
MutualExclusion == [](Cardinality(inCriticalSection) <= 1)

(* Safety: Only token holder can enter critical section *)
TokenRequired == [](inCriticalSection \subseteq {tokenHolder})

(* Liveness: No starvation - every waiting agent eventually gets token *)
NoStarvation ==
    \A a \in Agent :
        [](a \in Range(waitingQueue) => <>(tokenHolder = a))

=============================================================================
