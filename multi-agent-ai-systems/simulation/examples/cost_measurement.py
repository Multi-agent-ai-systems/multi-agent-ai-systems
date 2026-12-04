"""C.5.2 Cost Measurement Example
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
Cost Measurement Example
"""

from agent_simulation_framework import (
    Environment, CostTracker, ComplexityAnalyzer,
    MeasurementReport, MetricsCollector, MeasurementDecorator
)

def main():
    """Run simulation with cost measurement."""

    # Create measurement infrastructure
    collector = MetricsCollector(sampling_interval=0.5)
    cost_tracker = CostTracker()
    complexity_analyzer = ComplexityAnalyzer()

    # Create and configure environment
    env = create_sample_simulation()

    # Instrument agent methods
    decorator = MeasurementDecorator(collector, 'agent_operations')
    for agent in env.agents.values():
        original_decide = agent.decide
        original_act = agent.act

        agent.decide = decorator(original_decide)
        agent.act = decorator(original_act)

    # Run simulation with measurement
    print("Running measured simulation...")
    for step in range(100):
        # Execute simulation step
        result = env.step()

        # Record costs

        cost_tracker.record_agent_cost(
            'agent_step',
            count=len(env.agents)
        )

        # Record message costs if messages were exchanged
        if result.get('messages_exchanged', 0) > 0:
            cost_tracker.record_agent_cost(
                'message_sent',
                count=result['messages_exchanged']
            )

        # Record computational costs (simulated)
        cost_tracker.record_computational_cost({
            'cpu_seconds': 0.01 * len(env.agents),
            'memory_gb_hours': 0.001
        })

        # Periodic complexity analysis
        if step % 10 == 0:
            complexity_analyzer.compute_system_complexity(env)

    # Generate and export report
    report_gen = MeasurementReport(cost_tracker, complexity_analyzer)
    report = report_gen.generate(env)

    # Print summary
    print("\n=== Cost Analysis ===")
    print(f"Total cost: ${report['cost_analysis']['total_cost']:.6f}")
    print(f"Cost per step: ${report['cost_analysis']['cost_per_step']:.6f}")
    print(f"Cost per agent: ${report['cost_analysis']['cost_per_agent']:.6f}")

    print("\n=== Complexity Analysis ===")
    print(f"State entropy: {report['complexity_analysis']['state_entropy']:.4f}")

    print("\n=== Recommendations ===")
    for rec in report['recommendations']:
        print(f"- {rec}")

    # Export report
    report_gen.export_json('cost_report.json', env)
    report_gen.export_markdown('cost_report.md', env)
    print("\nReports exported to cost_report.json and cost_report.md")

if __name__ == "__main__":
    main()
