"""C.5.5 Complete Working Example
Companion code for "Multi-Agent AI Systems" (Appendix C).
"""

from __future__ import annotations

import os
import sys
from typing import Any, Dict, List, Optional

# Make the framework importable when running this file directly
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from agent_simulation_framework import *  # noqa: F401,F403

"""
Complete Working Example: Full Pipeline
"""

import os
from agent_simulation_framework import (
    SimulationConfig, Environment,
    ReactiveAgent, DeliberativeAgent, AgentState,
    MetricsCollector, CostTracker, ComplexityAnalyzer,
    MeasurementReport, MeasurementDecorator,
    BehaviorVisualizer, CostVisualizer, PerformanceDashboard,
    VisualizationExporter
)

def run_complete_pipeline():
    """
    Execute complete simulation pipeline with all components.

    Returns:
        Dictionary with results and output paths
    """
    # Setup
    output_dir = './simulation_output'
    os.makedirs(output_dir, exist_ok=True)

    print("=" * 60)
    print("AGENT SIMULATION FRAMEWORK - Complete Pipeline")
    print("=" * 60)

    # Phase 1: Setup and Configuration
    print("\n[Phase 1] Configuration...")
    config = SimulationConfig({
        'environment': {
            'dimensions': (200, 200),
            'initial_state': {
                'resources': {'food': 100, 'water': 100, 'energy': 100}
            }
        },
        'simulation': {
            'max_steps': 100,
            'random_seed': 42
        }
    })
    print("  - Configuration loaded")

    # Phase 2: Environment Creation
    print("\n[Phase 2] Environment Setup...")
    env = Environment(config.config['environment'])
    print(f"  - Environment created: {env.dimensions}")

    # Phase 3: Agent Creation
    print("\n[Phase 3] Agent Creation...")

    # Create reactive agents
    def seek_resources(perception):
        resources = perception.get('global_state', {}).get('resources', {})
        if resources.get('food', 0) > 10:
            return {'type': 'gather', 'params': {'resource': 'food'}}
        return {'type': 'explore', 'params': {}}

    for i in range(3):
        agent = ReactiveAgent(
            rules=[seek_resources],
            config={'effort': 1.0}
        )
        agent.state.beliefs['position'] = (
            50 + i * 50, 50 + i * 30
        )
        env.register_agent(agent)

    # Create deliberative agents
    for i in range(2):
        agent = DeliberativeAgent(
            initial_state=AgentState(
                goals=['maximize_resources', 'cooperate'],
                resources={'energy': 100}
            ),
            config={'effort': 1.5}
        )
        agent.state.beliefs['position'] = (
            100 + i * 30, 100 + i * 40
        )
        env.register_agent(agent)

    print(f"  - Created {len(env.agents)} agents")

    # Phase 4: Measurement Setup
    print("\n[Phase 4] Measurement Setup...")
    collector = MetricsCollector(sampling_interval=1.0)
    cost_tracker = CostTracker()
    complexity_analyzer = ComplexityAnalyzer()

    # Instrument agents
    decorator = MeasurementDecorator(collector, 'agent_execution')
    for agent in env.agents.values():
        agent.decide = decorator(agent.decide)

    print("  - Measurement infrastructure ready")

    # Phase 5: Simulation Execution
    print("\n[Phase 5] Running Simulation...")

    for step in range(50):
        # Execute step
        result = env.step()

        # Record costs
        cost_tracker.record_agent_cost('agent_step', len(env.agents))

        cost_tracker.record_computational_cost({
            'cpu_seconds': 0.01 * len(env.agents),
            'memory_gb_hours': 0.001
        })

        # Periodic complexity analysis
        if step % 10 == 0:
            complexity_analyzer.compute_system_complexity(env)

        if step % 10 == 0:
            print(f"  - Step {step}: {len(env.agents)} agents active")

    print(f"  - Simulation completed: {env.time_step} steps")

    # Phase 6: Report Generation
    print("\n[Phase 6] Generating Reports...")
    report_gen = MeasurementReport(cost_tracker, complexity_analyzer)

    report = report_gen.generate(env)

    report_gen.export_json(
        os.path.join(output_dir, 'measurement_report.json'),
        env
    )
    report_gen.export_markdown(
        os.path.join(output_dir, 'measurement_report.md'),
        env
    )
    print("  - Reports exported")

    # Phase 7: Visualization
    print("\n[Phase 7] Creating Visualizations...")

    behavior_viz = BehaviorVisualizer()
    cost_viz = CostVisualizer()
    dashboard = PerformanceDashboard()
    exporter = VisualizationExporter(output_dir)

    # Generate and export visualizations
    fig = behavior_viz.plot_agent_trajectories(env)
    exporter.export_figure(fig, 'trajectories', ['png', 'pdf'])
    plt.close(fig)

    fig = cost_viz.plot_cost_over_time(cost_tracker)
    exporter.export_figure(fig, 'cost_evolution', ['png', 'pdf'])
    plt.close(fig)

    dashboard.create_full_dashboard(
        env, cost_tracker, complexity_analyzer,
        os.path.join(output_dir, 'dashboard.png')
    )

    print("  - Visualizations created")

    # Summary
    print("\n" + "=" * 60)
    print("SIMULATION SUMMARY")
    print("=" * 60)
    print(f"Total steps: {env.time_step}")
    print(f"Active agents: {len(env.agents)}")
    print(f"Total cost: ${report['cost_analysis']['total_cost']:.6f}")
    print(f"State entropy: {report['complexity_analysis']['state_entropy']:.4f}")
    print(f"\nOutput directory: {output_dir}")
    print("=" * 60)

    return {
        'environment': env,
        'report': report,
        'output_dir': output_dir
    }

if __name__ == "__main__":
    results = run_complete_pipeline()
