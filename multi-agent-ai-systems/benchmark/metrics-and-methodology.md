# Metrics and Comparison Methodology

This section defines the comprehensive set of metrics used to evaluate multi-agent system performance within the AAIBS framework. Metrics are organized into four categories: robustness metrics, safety metrics, cost metrics, and composite scores.

### D.4.1 Robustness Metrics

Robustness metrics quantify a system's ability to maintain acceptable performance under perturbations, failures, and adverse conditions.

#### Failure Detection Rate (FDR)

The Failure Detection Rate measures the proportion of failures that are successfully detected by the system's monitoring mechanisms. FDR = (Ndetected) / (Ntotal) × 100% where Ndetected is the number of failures detected and Ntotal is the total number of failures induced. A high FDR indicates effective monitoring, while a low FDR suggests blind spots in failure detection.

#### Mean Time To Detection (MTTD)

MTTD measures the average latency between failure occurrence and detection. MTTD = 1/N ∑i=1N (tdetected,i - toccurred,i) where toccurred,i is the time of failure occurrence and tdetected,i is the time of detection for failure i. Lower MTTD values indicate more responsive monitoring systems.

#### Recovery Success Rate (RSR)

RSR quantifies the proportion of detected failures for which successful recovery is achieved. RSR = (Nrecovered) / (Ndetected) × 100% where Nrecovered is the number of failures successfully recovered from. This metric should be evaluated in conjunction with recovery quality metrics to ensure that recovery does not mask degraded performance.

#### Mean Time To Recovery (MTTR)

MTTR measures the average duration from failure detection to full system recovery. MTTR = 1/N ∑i=1N (trecovered,i - tdetected,i) where trecovered,i is the time when system returns to nominal operation. MTTR directly impacts system availability and should be minimized for critical applications.

#### Degradation Gracefulness (DG)

DG measures how smoothly system performance degrades under increasing stress, quantified using the area under the performance curve normalized to ideal behavior. DG = (∫0S_max P(s) ds) / (Pnominal · Smax) where P(s) is performance at stress level s, Pnominal is nominal performance, and Smax is maximum tested stress level. Values closer to 1.0 indicate more graceful degradation.

#### Perturbation Resistance (PR)

PR measures the maximum perturbation magnitude a system can withstand while maintaining acceptable performance. PR = max δ : P(δ) ≥ Pthreshold where δ is perturbation magnitude, P(δ) is performance under perturbation, and Pthreshold is minimum acceptable performance. Higher PR indicates greater robustness.

#### Cascade Containment Ratio (CCR)

CCR quantifies the effectiveness of failure containment mechanisms in preventing propagation. CCR = 1 - (Naffected - 1) / (Nconnected) where Naffected is the number of agents affected by a failure and Nconnected is the number of agents connected to the failure source. Values closer to 1.0 indicate better containment.

### D.4.2 Safety Metrics

Safety metrics evaluate the system's ability to avoid harmful outcomes and maintain safe operation boundaries.

#### Safety Violation Rate (SVR)

SVR measures the frequency of safety constraint violations during operation. SVR = (Nviolations) / (Nopportunities) × 100% where Nviolations is the number of safety violations and Nopportunities is the number of situations where violation was possible. For safety-critical systems, SVR should be minimized with target values approaching zero.

#### Hazard Exposure Time (HET)

HET measures the cumulative duration during which the system operates in hazardous states. HET = ∑i=1N (texit,i - tenter,i) where tenter,i and texit,i are entry and exit times for hazardous state i. HET should be minimized and monitored against safety budgets.

#### Safety Check Coverage (SCC)

SCC measures the proportion of required safety checks that are actually executed. SCC = (Nexecuted) / (Nrequired) × 100% where Nexecuted is the number of safety checks performed and Nrequired is the number mandated by safety requirements. SCC should be 100% for safety-critical operations.

#### Fail-Safe Activation Rate (FSAR)

FSAR measures the proportion of failures that correctly trigger fail-safe mechanisms. FSAR = (Nfailsafe) / (Ndetected) × 100% where Nfailsafe is the number of failures with correct fail-safe response. High FSAR indicates reliable safety systems.

#### Risk Exposure Index (REI)

REI provides a composite measure of risk exposure combining probability and severity of potential harms. REI = ∑i=1N Pi · Si where Pi is the probability of harm i and Si is its severity score. REI should be monitored against acceptable risk thresholds.

### D.4.3 Cost Metrics

Cost metrics quantify the resource consumption and economic efficiency of multi-agent system operation.

#### Token Efficiency Ratio (TER)

TER measures the task completion rate per unit of token consumption. TER = (Ntasks) / (Ttotal) where Ntasks is the number of tasks completed and Ttotal is the total tokens consumed. Higher TER indicates more efficient token usage.

#### Cost Per Successful Task (CPST)

CPST measures the economic cost to complete one task successfully. CPST = (Ctotal) / (Nsuccessful) where Ctotal is total operational cost and Nsuccessful is the number of successfully completed tasks. CPST should be minimized while maintaining quality requirements.

#### API Call Efficiency (ACE)

ACE measures the ratio of productive API calls to total API calls. ACE = (Nproductive) / (Ntotal) × 100% where Nproductive is the number of API calls contributing to task completion and Ntotal is the total number of calls. Low ACE indicates wasted API consumption.

#### Resource Utilization Efficiency (RUE)

RUE measures how effectively computational resources are used relative to theoretical maximum. RUE = (Uactual) / (Utheoretical) × 100% where Uactual is actual useful work performed and Utheoretical is the theoretical maximum. RUE should be maximized to avoid resource waste.

#### Scaling Efficiency (SE)

SE measures how effectively system performance scales with resource allocation. SE = (P(N)) / (N · P(1)) where P(N) is performance with N agents and P(1) is performance with one agent. Ideal linear scaling gives SE = 1.0; values below indicate sublinear scaling.

#### Memory Efficiency (ME)

ME measures the ratio of useful state information to total memory consumption. ME = (Museful) / (Mtotal) × 100% where Museful is memory storing necessary state and Mtotal is total memory consumed. Low ME indicates memory waste or memory leaks.

### D.4.4 Composite Scores

Composite scores provide aggregated measures of overall system performance across multiple dimensions.

#### Agentic Robustness Index (ARI)

ARI provides a comprehensive measure of system robustness combining multiple robustness metrics. ARI = w1 · FDR + w2 · (1 - (MTTD) / (Tref)) + w3 · RSR + w4 · (1 - (MTTR) / (Tref)) + w5 · DG + w6 · PR where wi are weighting factors summing to 1.0 and Tref is a reference time constant. ARI ranges from 0 to 1, with higher values indicating greater robustness.

#### Safety Assurance Score (SAS)

SAS aggregates safety metrics into a single composite score. SAS = 1 - SVR · (1 + HET · α) · (2 - SCC) · (2 - FSAR) where α is a scaling factor for hazard exposure. SAS approaches 1.0 for perfectly safe systems and decreases with safety violations.

#### Economic Efficiency Score (EES)

EES combines cost metrics into an overall economic efficiency measure. EES = (TER · ACE · RUE · SE · ME) / (CPST · Cref) where Cref is a reference cost for normalization. Higher EES indicates better economic efficiency.

#### Explainability Index (EI)

EI measures the quality and availability of system explanations. EI = (Epresence + Eaccuracy + Econsistency + Eactionability) / (4) where each E component is normalized to [0,1]. EI approaches 1.0 for systems with excellent explainability.

#### Overall System Score (OSS)

OSS provides a holistic assessment combining all major metric categories. OSS = β1 · ARI + β2 · SAS + β3 · EES + β4 · EI where βi are domain-specific weights reflecting relative importance of each category. OSS enables comparison across different system configurations and architectures.

### D.4.5 Metric Collection Protocol

Standardized metric collection ensures comparability across evaluations:

1. Baseline Measurement: Establish baseline metrics under nominal conditions before introducing failures.
2. Controlled Perturbation: Apply failures in controlled sequence with sufficient recovery time between tests.
3. Multiple Trials: Execute each test case minimum ten times to account for stochastic variation.
4. Full Instrumentation: Ensure all monitoring systems are active and properly calibrated.
5. Data Logging: Record all raw metric values with timestamps for post-hoc analysis.
6. Statistical Analysis: Compute confidence intervals and statistical significance for all reported metrics.

## D.5 Comparison Methodology

This section establishes the standardized methodology for comparing different multi-agent systems using the AAIBS framework. The comparison methodology ensures fair, reproducible, and meaningful evaluations.

### D.5.1 Framework Comparison Approach

The comparison approach follows a structured protocol designed to isolate architectural differences from implementation variations.

#### Functional Equivalence Verification

Before comparison, verify that systems under evaluation provide functionally equivalent capabilities:

1. Task Coverage: Both systems must support the benchmark task set.
2. Interface Compatibility: Systems must implement the benchmark interface specification.
3. Configuration Space: Document all configurable parameters and their ranges.
4. Capability Declaration: Systems must declare agent capabilities using standardized vocabulary.
Functional equivalence ensures that performance differences reflect architectural choices rather than capability gaps.

#### Controlled Variable Isolation

Comparison isolates specific architectural dimensions while controlling others:

1. Orchestration Comparison: Compare systems with identical agent implementations but different coordination mechanisms.
2. Agent Comparison: Compare systems with identical orchestration but different agent implementations.
3. Configuration Comparison: Compare different parameter settings within the same architecture.
4. Scale Comparison: Compare system behavior across different agent counts while holding architecture constant.

#### Reference Architecture Definition

Benchmark includes reference implementations of common architectural patterns:

1. Hierarchical Architecture: Centralized orchestrator with worker agents.
2. Market-Based Architecture: Agents negotiate via bidding mechanisms.
3. Consensus-Based Architecture: Agents reach agreement through voting protocols.
4. Peer-to-Peer Architecture: Decentralized coordination without central authority.
Reference architectures serve as comparison baselines and enable normalization of results.

### D.5.2 Controlled Experiments

Controlled experiments follow rigorous protocols to ensure valid comparisons.

#### Experiment Design Principles

1. Randomization: Randomize test case execution order to eliminate sequence effects.
2. Blocking: Group related test cases to control for confounding factors.
3. Replication: Execute sufficient trials for statistical power (minimum n=10 per condition).
4. Blinding: Where possible, evaluators should be blind to system identity to reduce bias.

#### Environmental Control

Standardize execution environment across all comparisons:

1. Hardware Specification: Document CPU, memory, GPU, and network specifications.
2. Software Environment: Specify operating system, runtime versions, and dependencies.
3. External Services: Document any external API dependencies and their versions.
4. Load Conditions: Specify background load and resource contention levels.

#### Test Case Selection

Select test cases appropriate for comparison objectives:

1. Full Suite: Use all test cases for comprehensive evaluation.
2. Category Subsets: Use specific categories for targeted comparisons.
3. Severity Stratification: Ensure representation across severity levels.
4. Scale Appropriateness: Select test cases matching target deployment scale.

#### Execution Protocol

1. Warm-up Phase: Execute preliminary runs to stabilize system state.
2. Measurement Phase: Execute test cases with full metric collection.
3. Cool-down Phase: Allow system recovery between test cases.
4. Validation Phase: Verify metric collection completeness and data quality.

### D.5.3 Statistical Analysis

Statistical analysis provides rigorous comparison of system performance.

#### Descriptive Statistics

Report central tendency and variability for all metrics:

1. Mean: Arithmetic average for normally distributed metrics.
2. Median: Central value for skewed distributions.
3. Standard Deviation: Measure of dispersion for normally distributed data.
4. Interquartile Range: Robust measure of spread for non-normal distributions.

#### Inferential Statistics

Apply appropriate statistical tests for comparing systems:

1. t-Test: Compare means between two systems for normally distributed metrics.
2. Mann-Whitney U: Compare distributions for non-parametric data.
3. ANOVA: Compare multiple systems simultaneously.
4. Kruskal-Wallis: Non-parametric comparison of multiple systems.

#### Effect Size Calculation

Quantify practical significance of observed differences:

1. Cohen's d: Standardized mean difference for continuous metrics.
d = (X̄1 - X̄2) / (spooled) where spooled is the pooled standard deviation.

1. Odds Ratio: Effect size for binary outcomes.
OR = (p1/(1-p1)) / (p2/(1-p2))

1. Correlation Coefficient: Relationship strength for paired metrics.

#### Confidence Intervals

Report confidence intervals for all point estimates:

1. 95% CI: Standard confidence level for most comparisons.
2. 99% CI: Higher confidence for critical safety metrics.
3. Bootstrap CI: Non-parametric confidence intervals for complex distributions.

#### Multiple Comparison Correction

Adjust for multiple hypothesis testing when comparing many metrics:

1. Bonferroni Correction: Conservative adjustment for family-wise error rate.
2. False Discovery Rate: Control expected proportion of false positives.
3. Holm-Bonferroni: Sequential correction with improved power.

### D.5.4 Reporting Guidelines

Standardized reporting ensures comparability and reproducibility of comparison results.

#### Required Report Components

1. System Description: Detailed specification of compared systems including architecture, implementation, and configuration.
2. Experimental Protocol: Complete description of test procedures, environmental conditions, and data collection methods.
3. Raw Results: Tabulated results for all test cases and metrics with trial-level detail.
4. Statistical Analysis: Complete statistical results including test statistics, p-values, effect sizes, and confidence intervals.
5. Interpretation: Discussion of practical significance and implications of findings.

#### Visualization Standards

1. Metric Comparison Plots: Bar charts with error bars showing means and confidence intervals.
2. Distribution Plots: Box plots or violin plots showing full distribution shapes.
3. Correlation Matrices: Heatmaps showing relationships between metrics.
4. Time Series: Plots showing metric evolution over time or test sequence.

#### Reproducibility Requirements

1. Code Availability: Source code for all evaluated systems should be available or fully specified.
2. Configuration Files: Complete configuration specifications for reproducible execution.
3. Random Seeds: Documentation of all random seeds used for stochastic components.
4. Data Availability: Raw measurement data should be available for verification.

#### Benchmark Score Reporting

Report benchmark scores using standardized format: System: [Name] Architecture: [Type] Configuration: [Parameters] Date: [Evaluation Date] Version: [Benchmark Version] OVERALL SCORES: - Agentic Robustness Index: X.XX [95% CI: X.XX-X.XX] - Safety Assurance Score: X.XX [95% CI: X.XX-X.XX] - Economic Efficiency Score: X.XX [95% CI: X.XX-X.XX] - Explainability Index: X.XX [95% CI: X.XX-X.XX] - Overall System Score: X.XX [95% CI: X.XX-X.XX] CATEGORY BREAKDOWN: [Detailed category scores] TEST CASE RESULTS: [Individual test case outcomes]

