# MAST-F: Multi-Agent System Failure Taxonomy, Formal Extension

*From Chapter 2 of the full manuscript.*

## 2.7 MAST-F Taxonomy Extension

### 2.7.1 Introduction to MAST-F

The Multi-Agent System Failure Taxonomy (MAST), introduced by Cemri et al., represents a landmark achievement in understanding why multi-agent LLM systems fail. Through rigorous grounded theory analysis of over 200 execution traces across seven popular MAS frameworks, MAST identifies 14 distinct failure modes organized into three primary categories: Specification Issues (FC1), Inter-Agent Misalignment (FC2), and Task Verification (FC3). The taxonomy achieves high inter-annotator agreement (Cohen's Kappa = 0.88), establishing its reliability as an empirical framework.

However, MAST is fundamentally a descriptive taxonomy—it describes what failures occur and with what frequency, but provides limited guidance on how to detect, classify severity, or mitigate these failures in operational systems. This section presents MAST-F: Multi-Agent System Failure Taxonomy — Formal Extension, an original contribution that extends MAST with:

```
  27.Formal mathematical characterizations of each failure mode
  28.Detection criteria enabling automated identification
  29.Severity classification framework for prioritization
  30.Mitigation strategy mapping linking failures to interventions
```

MAST-F transforms MAST from a post-hoc analytical tool into a prescriptive engineering framework for building survivable multi-agent systems.

### 2.7.2 Taxonomy Hierarchy

MAST-F maintains the three-level hierarchy of MAST while adding formal structure at each level:

```
MAST-F: Multi-Agent System Failure Taxonomy — Formal Extension
│
├── FAILURE CATEGORY 1: Specification Issues (FC1)
│   ├── FM-1.1: Disobey Task Specification
│   ├── FM-1.2: Disobey Role Specification
│   ├── FM-1.3: Step Repetition
│   ├── FM-1.4: Loss of Conversation History
│   └── FM-1.5: Unaware of Termination Conditions
│
├── FAILURE CATEGORY 2: Inter-Agent Misalignment (FC2)
│   ├── FM-2.1: Unexpected Conversation Reset
│   ├── FM-2.2: Proceed with Wrong Assumptions
│   ├── FM-2.3: Task Derailment
│   ├── FM-2.4: Withholding Crucial Information
│   ├── FM-2.5: Ignoring Inputs from Other Agents
│   └── FM-2.6: Mismatch between Reasoning and Action
│
└── FAILURE CATEGORY 3: Task Verification (FC3)
    ├── FM-3.1: Premature Termination
    ├── FM-3.2: No or Incomplete Verification
    └── FM-3.3: Incorrect Verification
```

Each failure mode in MAST-F is characterized by a formal definition, detection criteria, severity classification, and mitigation strategies.

### 2.7.3 Formal Definitions

We present formal definitions for selected failure modes that illustrate the MAST-F approach. Complete definitions for all 14 modes are provided in Appendix A.

```
 Definition 2.7 (FM-1.1: Disobey Task Specification — Formal). Let T be a
 task specification consisting of requirements R = r1, r2, …, rm and constraints C =
 c1, c2, …, cn. An agent A disobeys task specification if there exists an output o
 produced by A such that:

                 ∃ ri ∈ R : \negsatisfies(o, ri) ∨ ∃ cj ∈ C : violates(o, cj)
```

Detection Criterion 1.1: Monitor agent outputs against formalized requirements and constraints. Flag violation when:

```
             detect(o) = veer_i ∈ R \negverify(o, ri) ∨ veec_j ∈ C check\violation(o, cj)
```

Severity Classification:

- Critical: Violation of safety-critical requirements

- High: Violation of functional requirements affecting task completion

- Medium: Violation of non-critical constraints

- Low: Minor deviations from preferred specifications

Mitigation Strategies:

```
  31.Prevention: Formal specification with machine-checkable requirements
  32.Detection: Runtime monitoring with automated verification
  33.Recovery: Rollback to last valid state with constraint re-enforcement

 Definition 2.8 (FM-2.3: Task Derailment — Formal). Let G be the task goal
 and St be the system state at time t. Task derailment occurs when the sequence
 of states S0, S1, …, Sk exhibits:

                      limt \to ∞ progress(St, G) = 0 ∧ \negachieved(Sk, G)
```

where progress(St, G) measures progress toward goal G from state St.

Detection Criterion 2.3: Monitor progress metric over time. Flag derailment when:

```
                 detect(St) = (1/w∑i=k-wk progress(Si, G)) < θprogress ∧ t > tmax
```

where w is a sliding window size, θprogress is a progress threshold, and tmax is maximum allowed time.

Severity Classification:

- Critical: Derailment in safety-critical tasks

- High: Derailment preventing task completion

- Medium: Temporary derailment with potential recovery

- Low: Minor deviation from optimal path

Mitigation Strategies:

```
  34.Prevention: Explicit goal-tracking with progress checkpoints
  35.Detection: Continuous progress monitoring with early warning
     thresholds
  36.Recovery: Goal re-clarification and path replanning

 Definition 2.9 (FM-3.3: Incorrect Verification — Formal). Let V be a
 verification function that maps outputs to judgments J ∈ correct, incorrect.
 Incorrect verification occurs when:

       V(o) = correct ∧ \negground\truth(o) ∨ V(o) = incorrect ∧ ground\truth(o)
```

Detection Criterion 3.3: Cross-validate verification using multiple independent verifiers. Flag incorrect verification when:

```
         detect(V(o)) = (1/n∑i=1n 1[Vi(o) = correct]) < θagreement ∧ V(o) = correct
```

where Vi are independent verifiers and θagreement is an agreement threshold.

Severity Classification:

- Critical: Incorrect verification of safety-critical outputs

- High: Incorrect verification leading to task failure

- Medium: Incorrect verification with limited impact

- Low: Incorrect verification of minor outputs

Mitigation Strategies:

```
  37.Prevention: Multiple independent verification mechanisms
  38.Detection: Cross-validation with disagreement flagging
  39.Recovery: Re-verification with alternative methods
```

### 2.7.4 Mathematical Characterization of Failure Types

MAST-F provides mathematical characterizations that enable quantitative analysis of failure modes. We define several key metrics:

Failure Probability: For a failure mode FM-i.j, the probability of occurrence in a system execution:

```
      P(FM-i.j) = (Number of executions with FM-i.j) / (Total number of executions)
```

Failure Impact: The severity-weighted impact of a failure mode:

```
                  I(FM-i.j) = ∑s ∈ Critical, High, Medium, Low P(severity=s | FM-i.j) · ws
```

where ws are severity weights (e.g., wCritical=10, wHigh=5, wMedium=2, wLow=1).

Failure Detectability: The probability of detecting a failure when it occurs:

```
                                D(FM-i.j) = P(detected | FM-i.j)
```

Risk Score: A composite metric combining probability, impact, and detectability:

```
                     R(FM-i.j) = P(FM-i.j) · I(FM-i.j) · (1 - D(FM-i.j))
```

This risk score enables prioritization of mitigation efforts. Failure modes with high risk scores (high probability, high impact, low detectability) should receive priority attention.

### 2.7.5 Detection Criteria Framework

MAST-F provides systematic detection criteria for each failure mode. These criteria are organized into three detection levels:

Level 1: Static Analysis

- Code review of agent implementations

- Specification compliance checking

- Architecture analysis

Level 2: Runtime Monitoring

- State transition monitoring

- Communication pattern analysis

- Progress tracking

Level 3: Post-Hoc Analysis

- Execution trace analysis

- Failure mode classification

- Root cause identification

The detection framework enables automated identification of failure modes during development, deployment, and operation.

### 2.7.6 Severity Classification Framework

MAST-F extends MAST with a formal severity classification framework based on two dimensions:

Impact Dimension: Measures the consequences of failure

- Safety Impact: Potential for harm to humans or environment

- Functional Impact: Effect on task completion

- Economic Impact: Financial consequences of failure

Recoverability Dimension: Measures the difficulty of recovery

- Automatic: System can recover without intervention

- Supervised: Recovery requires human oversight

- Manual: Recovery requires direct human intervention

- Irreversible: Failure cannot be recovered from

The severity matrix combines these dimensions:

Impact \                   Automatic     Supervised       Manual         Irreversible Recoverability ------------------------   -----------   ------------     --------       -------------- Critical Safety            High          Critical         Critical       Critical High Functional            Medium        High             Critical       Critical Medium Economic            Low           Medium           High           Critical Low Impact                 Low           Low              Medium         High

### 2.7.7 Mitigation Strategy Mapping

MAST-F provides explicit mapping from failure modes to mitigation strategies. Each failure mode is associated with:

Prevention Strategies: Design-time interventions that prevent the failure mode from occurring Detection Strategies: Runtime mechanisms that identify

when the failure mode occurs Recovery Strategies: Procedures for recovering from the failure when detected

For example, the mitigation mapping for FM-2.3 (Task Derailment) includes:

Strategy Type                  Intervention               Implementation --------------                 --------------             ---------------- Prevention                     Goal decomposition         Break tasks into sub-goals with

```
                                                         clear success criteria
```

Prevention                     Progress checkpoints       Define intermediate milestones for

```
                                                         long tasks
```

Detection                      Progress monitoring        Track progress metrics with

```
                                                         alerting thresholds
```

Detection                      Timeout mechanisms         Terminate tasks that exceed time

```
                                                         limits
```

Recovery                       Goal re-clarification      Re-state task objectives and

```
                                                         constraints
```

Recovery                       Path replanning            Generate alternative approaches to

```
                                                         goal
```

### 2.7.8 Case Study Mapping

MAST-F enables systematic mapping of observed failures to failure modes and mitigation strategies. We illustrate this with the case studies from Section 2.2.3:

Case Study 1: ChatDev Specification Violations

- Primary Failure Mode: FM-1.1 (Disobey Task Specification)

- Contributing Modes: FM-1.4 (Loss of Conversation History), FM-3.2 (No

```
         or Incomplete Verification)
```

- Risk Score: High (high probability, high impact, medium detectability)

- Recommended Mitigations:

- Prevention: Machine-checkable requirement specifications

- Detection: Automated verification against specifications

- Recovery: Specification re-enforcement with clarification

Case Study 2: Multi-Agent Chess Derailment

- Primary Failure Mode: FM-2.3 (Task Derailment)

- Contributing Modes: FM-1.3 (Step Repetition), FM-2.5 (Ignoring Inputs)

- Risk Score: Medium (medium probability, medium impact, high

```
         detectability)
```

- Recommended Mitigations:

- Prevention: Progress checkpoints with convergence criteria

- Detection: Progress monitoring with stagnation alerts

- Recovery: Conversation reset with explicit goal restatement

Case Study 3: Enterprise Workflow Cascade Failure

- Primary Failure Mode: FM-2.6 (Mismatch between Reasoning and

```
         Action)
```

- Contributing Modes: FM-2.4 (Withholding Crucial Information), FM-3.1

```
         (Premature Termination)
```

- Risk Score: Critical (medium probability, critical impact, low

```
         detectability)
```

- Recommended Mitigations:

- Prevention: Formal handoff protocols with verification

- Detection: Cross-agent consistency checking

- Recovery: Rollback to last verified state

### 2.7.9 Integration with Five Fatal Flaws

MAST-F failure modes map directly to the five fatal flaws framework:

Fatal Flaw                      Primary MAST-F Categories        Key Failure Modes -----------                     --------------------------       ------------------- Orchestration Fallacy           FC2 (Inter-Agent Misalignment)   FM-2.1, FM-2.2, FM-2.5, FM-2.6 Capability-First Trap           FC1 (Specification Issues)       FM-1.1, FM-1.2, FM-1.5 LLM-as-Judge Delusion           FC3 (Task Verification)          FM-3.1, FM-3.2, FM-3.3 Explainability Impossibility    FC2 (Inter-Agent Misalignment)   FM-2.3, FM-2.4 Cost-Complexity Death Spiral    FC1, FC2, FC3                    FM-1.3, FM-2.3, FM-3.1

This mapping enables systematic diagnosis: when a system exhibits symptoms of a fatal flaw, MAST-F provides specific failure modes to investigate and mitigate.

### 2.7.10 Contributions of MAST-F

MAST-F makes the following original contributions:

```
  40.Formalization: Transforms descriptive failure taxonomy into
     mathematically precise framework
  41.Operationalization: Provides detection criteria enabling automated
     failure identification
  42.Prioritization: Introduces risk scoring for systematic mitigation
     prioritization
  43.Prescription: Maps failures to specific prevention, detection, and
     recovery strategies
  44.Integration: Connects failure modes to architectural flaws and design
     principles
```

These contributions enable MAST-F to serve as both an analytical tool for understanding failures and an engineering tool for preventing them.
