"""C.5.1 Basic Simulation Example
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
Basic Simulation Example
"""

from agent_simulation_framework import (
    Agent, AgentState, Environment, SimulationConfig,
    ReactiveAgent, DeliberativeAgent
)
import numpy as np

def main():
    """Run basic simulation example."""

    # Step 1: Configure simulation
    config = SimulationConfig({
        'environment': {
            'dimensions': (100, 100),
            'initial_state': {
                'resources': {'food': 50, 'water': 50}
            }
        },
        'simulation': {
            'max_steps': 100
        }
    })

    # Step 2: Create environment
    env = Environment(config.config['environment'])

    # Step 3: Define agent behaviors
    def resource_seeking_behavior(perception):
        """Simple behavior that seeks resources."""
        resources = perception.get('global_state', {}).get('resources', {})
        if resources.get('food', 0) > 0:
            return {'type': 'gather', 'params': {'resource': 'food'}}
        return {'type': 'explore', 'params': {}}

    # Step 4: Create and register agents
    for i in range(5):
        if i < 3:
            # Reactive agents
            agent = ReactiveAgent(
                rules=[resource_seeking_behavior],
                config={'effort': 1.0}
            )
        else:
            # Deliberative agents
            agent = DeliberativeAgent(
                initial_state=AgentState(
                    goals=['gather_resources', 'explore'],
                    resources={'energy': 100}
                )
            )

        # Set initial position
        agent.state.beliefs['position'] = (
            np.random.random() * 100,
            np.random.random() * 100
        )

        env.register_agent(agent)

    # Step 5: Run simulation
    print("Starting simulation...")
    results = env.run(num_steps=50)

    # Step 6: Analyze results
    print(f"Simulation completed: {len(results)} steps")
    print(f"Final agent count: {len(env.agents)}")
    print(f"Final resources: {env.state.get('resources', {})}")

    # Print agent statistics
    for agent_id, agent in env.agents.items():
        history = agent.get_action_history()
        print(f"Agent {agent_id[:8]}: {len(history)} actions")

if __name__ == "__main__":
    main()
