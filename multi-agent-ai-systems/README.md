# Multi-Agent AI Systems: Companion Code Repository

Companion repository for **_Multi-Agent AI Systems: Building Reliable and Scalable Enterprise AI_** by Ankit Pathak (Business Expert Press, 2027).

The book explains the ideas; this repository holds the formal specifications, verified components, simulation framework, and benchmark material that the book describes in its Technical Appendixes.

## What is in this repository

| Folder | Book reference | Contents |
|---|---|---|
| `specs/tla/` | Appendix A | Five TLA+ specifications with TLC model-checker configurations: simple reactive agent, leader election, resource-bounded agent, mutual exclusion, Byzantine consensus |
| `verified/dafny/` | Appendix B | Dafny implementations of constraint enforcement, bound checking, and graceful degradation |
| `simulation/` | Appendix C | Python simulation framework (`agent_simulation_framework.py`) and five runnable examples |
| `benchmark/` | Appendix D | The Agentic-AI Failure Benchmark Suite: 60 test cases in five families, metric definitions, and comparison methodology |
| `docs/` | Chapters 2, 9, 12 | MAST-F failure taxonomy, FAGA reference architecture specification (FAGA-RAS), and the Agent Adversarial Testing Framework (AATF) |

## Running the Python simulation framework

Requires Python 3.9 or later.

```bash
cd simulation
pip install -r requirements.txt
python examples/basic_simulation.py
```

Other examples: `cost_measurement.py`, `visualization_example.py`, `faga_integration.py`, and `complete_pipeline.py` (end-to-end run that writes reports and charts to `./simulation_output`).

## Checking the TLA+ specifications

Install the [TLA+ tools](https://github.com/tlaplus/tlaplus), then run the TLC model checker on any specification with its configuration file, for example:

```bash
cd specs/tla
java -cp tla2tools.jar tlc2.TLC -config SimpleReactiveAgent.cfg SimpleReactiveAgent.tla
```

## Verifying the Dafny components

Install [Dafny](https://github.com/dafny-lang/dafny) 4.x, then:

```bash
cd verified/dafny
dafny verify ConstraintEnforcement.dfy BoundChecking.dfy GracefulDegradation.dfy
```

## Benchmark suite

`benchmark/test-cases/` lists every test case with its preconditions, execution steps, expected failure mode, severity, and evaluation criteria. `benchmark/metrics-and-methodology.md` defines the robustness, safety, cost, and composite metrics and the protocol for comparing systems.

## Corrections

The printed book cannot be updated, so this repository is the authoritative source for all code. Corrections and improvements are welcome through issues and pull requests.
