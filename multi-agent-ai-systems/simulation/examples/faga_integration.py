"""C.5.4 Integration with FAGA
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
FAGA Integration Example
"""

from agent_simulation_framework import (
    Agent, AgentState, Environment, Message
)
from typing import Optional

class FAGAAgent(Agent):
    """
    Agent implementation with FAGA governance integration.

    This agent type incorporates fault-aware governance mechanisms
    including health monitoring, circuit breakers, and recovery
    procedures.
    """

    def __init__(self, **kwargs):
        """Initialize FAGA agent."""
        super().__init__(agent_type="faga", **kwargs)

        # FAGA-specific state
        self.health_score = 1.0
        self.failure_count = 0

        self.circuit_open = False
        self.recovery_attempts = 0

        # Governance parameters
        self.max_failures = self.config.get('max_failures', 3)
        self.recovery_timeout = self.config.get('recovery_timeout', 5)

    def perceive(self, environment_state: Dict[str, Any]) -> None:
        """Process perception with health monitoring."""
        # Update beliefs
        for key, value in environment_state.items():
            self.state.update_belief(key, value)

        # Check for governance signals
        if 'governance_command' in environment_state:
            self._handle_governance_command(
                environment_state['governance_command']
            )

        self.state.add_observation(environment_state)

    def decide(self) -> Dict[str, Any]:
        """Generate action with fault awareness."""
        # Check circuit breaker
        if self.circuit_open:
            return {'type': 'wait', 'params': {'reason': 'circuit_open'}}

        # Check health
        if self.health_score < 0.5:
            return {'type': 'recover', 'params': {'health': self.health_score}}

        # Normal decision making
        return self._normal_decide()

    def act(self, action: Dict[str, Any]) -> Dict[str, Any]:
        """Execute action with outcome tracking."""
        try:
            outcome = self._execute_action(action)

            # Update health based on success
            if outcome.get('success', False):
                self.health_score = min(1.0, self.health_score + 0.1)
                self.failure_count = max(0, self.failure_count - 1)
            else:
                self._handle_failure()

            self._record_action(action, outcome)
            return outcome

        except Exception as e:
            self._handle_failure()
            return {
                'success': False,
                'error': str(e),
                'health': self.health_score
            }

    def _handle_failure(self) -> None:
        """Process action failure."""
        self.failure_count += 1
        self.health_score = max(0.0, self.health_score - 0.3)

        # Open circuit if too many failures
        if self.failure_count >= self.max_failures:
            self.circuit_open = True
            self.status = AgentStatus.SUSPENDED

    def _handle_governance_command(self, command: Dict[str, Any]) -> None:
        """Process governance command."""
        cmd_type = command.get('type')

        if cmd_type == 'recover':
            self._attempt_recovery()
        elif cmd_type == 'terminate':
            self.status = AgentStatus.TERMINATED
        elif cmd_type == 'reset_circuit':
            self.circuit_open = False
            self.failure_count = 0
            self.status = AgentStatus.ACTIVE

    def _attempt_recovery(self) -> None:
        """Attempt agent recovery."""
        self.recovery_attempts += 1
        self.health_score = min(1.0, self.health_score + 0.5)

        if self.health_score > 0.7:
            self.circuit_open = False
            self.status = AgentStatus.ACTIVE

    def _normal_decide(self) -> Dict[str, Any]:
        """Normal decision logic."""
        goals = self.state.goals
        if goals:
            return {'type': 'work_toward', 'params': {'goal': goals[0]}}
        return {'type': 'explore', 'params': {}}

    def _execute_action(self, action: Dict[str, Any]) -> Dict[str, Any]:
        """Execute action and return outcome."""
        # Simulate action execution
        import random
        success = random.random() > 0.1  # 90% success rate

        return {
            'success': success,
            'effects': [f"Executed {action['type']}"],
            'timestamp': datetime.now()
        }

    def _handle_message(self, message: Message) -> Optional[Dict[str, Any]]:
        """Process incoming message."""
        if message.message_type == 'health_check':
            return {
                'recipient': message.sender_id,

                'type': 'health_status',
                'payload': {
                    'health_score': self.health_score,
                    'status': self.status.value
                }
            }
        return None

def create_faga_simulation():
    """Create simulation with FAGA agents."""
    env = Environment({
        'dimensions': (150, 150),
        'initial_state': {'resources': {}}
    })

    # Create FAGA agents with different configurations
    for i in range(5):
        agent = FAGAAgent(
            initial_state=AgentState(
                goals=['maintain_health', 'perform_tasks'],
                resources={'energy': 100}
            ),
            config={
                'max_failures': 3,
                'recovery_timeout': 5
            }
        )
        agent.state.beliefs['position'] = (
            75 + (i - 2) * 20,
            75 + (i % 2) * 20
        )
        env.register_agent(agent)

    return env
