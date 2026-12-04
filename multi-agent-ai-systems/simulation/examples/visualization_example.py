"""C.5.3 Visualization Example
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
Visualization Example

"""

from agent_simulation_framework import (
    Environment, CostTracker, ComplexityAnalyzer,
    BehaviorVisualizer, CostVisualizer, PerformanceDashboard,
    VisualizationExporter
)
import matplotlib.pyplot as plt

def main():
    """Generate visualizations from simulation."""

    # Run simulation and collect data
    env = create_sample_simulation()
    cost_tracker = CostTracker()
    complexity_analyzer = ComplexityAnalyzer()

    # Simulate with data collection
    for step in range(50):
        env.step()
        cost_tracker.record_agent_cost('agent_step', len(env.agents))
        if step % 5 == 0:
            complexity_analyzer.compute_system_complexity(env)

    # Create visualizations
    print("Generating visualizations...")

    # 1. Behavior visualizations
    behavior_viz = BehaviorVisualizer()

    fig = behavior_viz.plot_agent_trajectories(env)
    fig.savefig('trajectories.png', dpi=150, bbox_inches='tight')
    plt.close(fig)
    print("- Saved: trajectories.png")

    fig = behavior_viz.plot_action_distribution(env)
    fig.savefig('action_distribution.png', dpi=150, bbox_inches='tight')
    plt.close(fig)
    print("- Saved: action_distribution.png")

    # 2. Cost visualizations
    cost_viz = CostVisualizer()

    fig = cost_viz.plot_cost_over_time(cost_tracker, cumulative=True)
    fig.savefig('cost_over_time.png', dpi=150, bbox_inches='tight')
    plt.close(fig)
    print("- Saved: cost_over_time.png")

    fig = cost_viz.plot_cost_breakdown(cost_tracker)
    fig.savefig('cost_breakdown.png', dpi=150, bbox_inches='tight')
    plt.close(fig)
    print("- Saved: cost_breakdown.png")

    # 3. Full dashboard
    dashboard = PerformanceDashboard()

    dashboard.create_full_dashboard(
        env, cost_tracker, complexity_analyzer,
        'full_dashboard.png'
    )
    print("- Saved: full_dashboard.png")

    # 4. Export all formats
    exporter = VisualizationExporter('./visualization_output')

    # Re-create figures for export
    fig = behavior_viz.plot_agent_trajectories(env)
    files = exporter.export_figure(fig, 'trajectories',
                                   ['png', 'pdf', 'svg'])
    plt.close(fig)
    print(f"- Exported {len(files)} trajectory formats")

    print("\nVisualization complete!")

if __name__ == "__main__":
    main()
