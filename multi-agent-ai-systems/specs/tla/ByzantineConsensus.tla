---------------------------- MODULE ByzantineConsensus ----------------------------
(*
 * Byzantine Fault Tolerant Consensus - Simplified Specification
 *
 * Agents must agree on a value despite up to f Byzantine faults.
 * Based on the Dolev-Strong protocol for authenticated broadcast.
 *)

EXTENDS Integers, FiniteSets, Sequences

CONSTANTS
    Agent,              (* Set of agents *)
    Value,              (* Set of possible values *)
    F,                  (* Maximum Byzantine faults tolerated *)
    MaxRound            (* Maximum rounds for model checking *)

ASSUME
    /\ Agent # {}
    /\ IsFiniteSet(Agent)
    /\ Cardinality(Agent) > 3 * F  (* Required for Byzantine tolerance *)
    /\ F >= 0
    /\ Value # {}

VARIABLES
    proposal,           (* proposal[a] = value proposed by agent a (or None) *)
    decision,           (* decision[a] = value decided by agent a (or None) *)
    round,              (* Current protocol round *)
    msgCount            (* Messages received by each agent *)

vars == <<proposal, decision, round, msgCount>>

None == CHOOSE x : x \notin Value

TypeInvariant ==
    /\ proposal \in [Agent -> Value \cup {None}]
    /\ decision \in [Agent -> Value \cup {None}]
    /\ round \in 0..MaxRound
    /\ msgCount \in [Agent -> Nat]

(* Initial state - one agent proposes a value *)
Init ==
    /\ \E a \in Agent, v \in Value : proposal = [b \in Agent |-> IF b = a THEN v ELSE None]
    /\ decision = [a \in Agent |-> None]
    /\ round = 0
    /\ msgCount = [a \in Agent |-> 0]

(* Agent broadcasts its proposal *)
Broadcast(a) ==
    /\ proposal[a] # None
    /\ round < MaxRound
    /\ round' = round + 1
    /\ msgCount' = [b \in Agent |-> msgCount[b] + 1]
    /\ UNCHANGED <<proposal, decision>>

(* Agent decides based on received proposals *)
Decide(a) ==
    /\ decision[a] = None
    /\ msgCount[a] >= Cardinality(Agent) - F  (* Received enough messages *)
    /\ \E v \in Value :
        (* Decide on value with majority support *)
        Cardinality({b \in Agent : proposal[b] = v}) > Cardinality(Agent) \div 2
    /\ decision' = [decision EXCEPT ![a] = proposal[a]]
    /\ UNCHANGED <<proposal, round, msgCount>>

Next ==
    \E a \in Agent : Broadcast(a) \/ Decide(a)

Spec == Init /\ [][Next]_vars /\ WF_vars(Next)

(* Safety: All correct agents decide the same value *)
Agreement ==
    []\A a, b \in Agent :
        (decision[a] # None /\ decision[b] # None) => decision[a] = decision[b]

(* Safety: Decided value was proposed by some agent *)
Validity ==
    []\A a \in Agent :
        decision[a] # None =>
            \E b \in Agent : proposal[b] = decision[a]

(* Liveness: All correct agents eventually decide *)
Termination ==
    <>(\A a \in Agent : decision[a] # None)

=============================================================================
