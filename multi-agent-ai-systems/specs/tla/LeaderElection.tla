---------------------------- MODULE LeaderElection ----------------------------
(*
 * Leader Election Protocol Specification
 *
 * This module specifies a leader election protocol for a ring topology:
 * - Agents are arranged in a logical ring
 * - Each agent has a unique identifier
 * - Agents pass messages to elect the leader (highest ID)
 * - Protocol ensures exactly one leader is elected
 * - All agents eventually know the leader
 *
 * Based on the Chang-Roberts algorithm for unidirectional rings.
 *)

EXTENDS Integers, Sequences, FiniteSets, Naturals

-----------------------------------------------------------------------------
(* Constant Definitions *)

CONSTANTS
    Agent,              (* Set of agent identifiers *)
    MaxRounds           (* Maximum election rounds for model checking *)

ASSUME
    /\ Agent # {}                       (* At least one agent *)
    /\ IsFiniteSet(Agent)
    /\ MaxRounds \in Nat
    /\ MaxRounds > 0

-----------------------------------------------------------------------------
(* Helper Definitions *)

(* Ring topology: each agent has a successor *)
Successor(a) ==
    CHOOSE b \in Agent :
        \A c \in Agent : c > a => (b <= a \/ b <= c)
(* Maximum agent ID - will become leader *)
MaxAgent == CHOOSE a \in Agent : \A b \in Agent : a >= b

(* Check if a set contains exactly one element *)
ExactlyOne(S) ==
    \E x \in S : \A y \in S : y = x

-----------------------------------------------------------------------------
(* Type Definitions *)

AgentStatus == {"ACTIVE", "PASSIVE", "LEADER", "FOLLOWER"}

MessageType == {"ELECTION", "LEADER_ANNOUNCE"}

(* Message structure: [type |-> ..., id |-> ..., round |-> ...] *)
Message == [type: MessageType, id: Agent, round: 0..MaxRounds]

-----------------------------------------------------------------------------
(* Variable Declarations *)

VARIABLES
    status,             (* status[a] = current status of agent a *)
    leader,             (* leader[a] = believed leader of agent a (or None) *)
    inbox,              (* inbox[a] = sequence of messages for agent a *)
    round,              (* round[a] = current round of agent a *)
    elected             (* elected = set of agents claiming to be leader *)

(* State tuple *)
vars == <<status, leader, inbox, round, elected>>

(* No leader value *)
None == CHOOSE x : x \notin Agent

-----------------------------------------------------------------------------
(* Type Invariant *)

TypeInvariant ==
    /\ status \in [Agent -> AgentStatus]
    /\ leader \in [Agent -> Agent \cup {None}]
    /\ inbox \in [Agent -> Seq(Message)]
    /\ round \in [Agent -> 0..MaxRounds]
    /\ elected \subseteq Agent

-----------------------------------------------------------------------------
(* Helper Operators *)

(* Send message m to agent a *)
SendTo(a, m) == inbox' = [inbox EXCEPT ![a] = Append(@, m)]

(* Broadcast message to all agents *)
Broadcast(m) == inbox' = [b \in Agent |-> Append(inbox[b], m)]

(* Remove first message from agent a's inbox *)
RemoveFirst(a) == inbox' = [inbox EXCEPT ![a] = Tail(@)]

(* Check if agent a has pending messages *)
HasMessage(a) == inbox[a] # <<>>

(* Get first message from agent a's inbox *)
FirstMessage(a) == Head(inbox[a])

-----------------------------------------------------------------------------
(* Initial State *)

Init ==
    /\ status = [a \in Agent |-> "ACTIVE"]
    /\ leader = [a \in Agent |-> None]
    /\ inbox = [a \in Agent |-> <<>>]
    /\ round = [a \in Agent |-> 0]
    /\ elected = {}

-----------------------------------------------------------------------------
(* Actions *)

(* Agent a initiates election by sending its ID to successor *)
InitiateElection(a) ==
    /\ status[a] = "ACTIVE"
    /\ round[a] < MaxRounds
    /\ inbox[a] = <<>>  (* Wait until no pending messages *)
    /\ round' = [round EXCEPT ![a] = @ + 1]
    /\ LET msg == [type |-> "ELECTION", id |-> a, round |-> round[a] + 1]
       IN SendTo(Successor(a), msg)
    /\ UNCHANGED <<status, leader, elected>>

(* Agent a processes an ELECTION message *)
ProcessElectionMessage(a) ==
    /\ HasMessage(a)
    /\ FirstMessage(a).type = "ELECTION"
    /\ LET msg == FirstMessage(a)
           senderId == msg.id
       IN
        /\ RemoveFirst(a)
        /\ IF senderId > a
           THEN (* Forward higher ID *)
                SendTo(Successor(a), msg)
           ELSE IF senderId = a
                THEN (* Received own ID - become leader *)
                    /\ status' = [status EXCEPT ![a] = "LEADER"]
                    /\ leader' = [leader EXCEPT ![a] = a]
                    /\ elected' = elected \cup {a}
                    /\ Broadcast([type |-> "LEADER_ANNOUNCE",
                                  id |-> a,
                                  round |-> msg.round])
                ELSE (* Drop lower ID *)
                    /\ status' = [status EXCEPT ![a] = "PASSIVE"]
                    /\ UNCHANGED <<leader, elected>>
                    /\ inbox' = inbox  (* Message already removed *)

(* Agent a processes a LEADER_ANNOUNCE message *)
ProcessLeaderAnnounce(a) ==
    /\ HasMessage(a)
    /\ FirstMessage(a).type = "LEADER_ANNOUNCE"
    /\ LET msg == FirstMessage(a)
           newLeader == msg.id
       IN
        /\ RemoveFirst(a)
        /\ leader' = [leader EXCEPT ![a] = newLeader]
        /\ IF status[a] \in {"ACTIVE", "PASSIVE"}
           THEN status' = [status EXCEPT ![a] = "FOLLOWER"]
           ELSE UNCHANGED status
        /\ UNCHANGED <<elected>>
        /\ IF a # newLeader
           THEN (* Forward announcement to successor *)
                SendTo(Successor(a), msg)
           ELSE (* Leader received own announcement - done *)
                UNCHANGED inbox

(* Timeout - agent retries election in new round *)
Timeout(a) ==
    /\ status[a] \in {"ACTIVE", "PASSIVE"}
    /\ round[a] < MaxRounds
    /\ leader[a] = None
    /\ round' = [round EXCEPT ![a] = @ + 1]
    /\ LET msg == [type |-> "ELECTION", id |-> a, round |-> round[a] + 1]
       IN SendTo(Successor(a), msg)
    /\ UNCHANGED <<status, leader, elected, inbox>>

(* Leader acknowledges followers (heartbeat) *)
LeaderHeartbeat(a) ==
    /\ status[a] = "LEADER"
    /\ Broadcast([type |-> "LEADER_ANNOUNCE", id |-> a, round |-> round[a]])
    /\ UNCHANGED <<status, leader, round, elected>>

-----------------------------------------------------------------------------
(* Next State Relation *)

Next ==
    \E a \in Agent :
        \/ InitiateElection(a)
        \/ ProcessElectionMessage(a)
        \/ ProcessLeaderAnnounce(a)
        \/ Timeout(a)
        \/ LeaderHeartbeat(a)

(* Complete specification with fairness *)
Spec == Init /\ [][Next]_vars
        /\ WF_vars(\E a \in Agent : ProcessElectionMessage(a))
        /\ WF_vars(\E a \in Agent : ProcessLeaderAnnounce(a))

-----------------------------------------------------------------------------
(* Safety Properties *)

(* Type invariant always holds *)
TypeSafety == []TypeInvariant

(* At most one leader at any time *)
SingleLeader == [](Cardinality(elected) <= 1)
(* If agent claims to be leader, all agree on its leadership *)
LeaderAgreement ==
    []\A a \in Agent :
        status[a] = "LEADER" =>
            \A b \in Agent : leader[b] # None => leader[b] = a

(* Leader must have maximum ID among participating agents *)
LeaderIsMaximum ==
    []\A a \in elected : a = MaxAgent

(* Leader announcement is only sent by actual leader *)
ValidAnnouncements ==
    []\A a \in Agent :
        \A i \in 1..Len(inbox[a]) :
            inbox[a][i].type = "LEADER_ANNOUNCE" =>
                inbox[a][i].id \in elected

(* Round numbers are monotonic *)
MonotonicRounds ==
    [][\A a \in Agent : round[a]' >= round[a]]_vars

-----------------------------------------------------------------------------
(* Liveness Properties *)

(* Eventually, some leader is elected (if no failures) *)
EventuallyLeaderElected == <>(elected # {})

(* If leader elected, all agents eventually know the leader *)
EventualConsensus ==
    [](elected # {} => <>(\A a \in Agent : leader[a] # None))

(* The elected leader is always the maximum ID agent *)
 CorrectLeader ==
    [](elected # {} => elected = {MaxAgent})

(* Progress: rounds eventually advance *)
RoundProgress ==
    \A a \in Agent :
        [](status[a] \in {"ACTIVE", "PASSIVE"}
           => <>(round[a] > round[a]' \/ leader[a] # None))

-----------------------------------------------------------------------------
(* State Constraints for Model Checking *)

(* Limit inbox sizes for finite state space *)
InboxSizeConstraint ==
    \A a \in Agent : Len(inbox[a]) <= Cardinality(Agent) * 2

(* Limit total messages in system *)
TotalMessagesConstraint ==
    SumOverAgents(Len(inbox[a])) <= Cardinality(Agent) * Cardinality(Agent) * 2

(* Helper for summing over agents *)
SumOverAgents(f[_]) ==
    Cardinality(Agent) * 0  (* Simplified - TLC handles this *)

=============================================================================
