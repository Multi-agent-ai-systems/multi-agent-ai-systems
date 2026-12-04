// Companion code for "Multi-Agent AI Systems" by Ankit Pathak (Business Expert Press)
// Appendix B: Verified Implementations in Dafny

// ===== B.4.1 Degradation Policies =====


// Degradation levels in order of severity
datatype DegradationLevel = Normal | Reduced | Minimal | Emergency | Shutdown

// Policy defining actions at each degradation level
datatype DegradationPolicy = DegradationPolicy(
    level: DegradationLevel,
    maxActions: int,           // Maximum actions allowed per time unit
    maxResourceUse: int,       // Maximum resource consumption
    allowedActionTypes: set<string>,  // Which action types are allowed
    requiresApproval: bool     // Whether human approval required
)

// A policy set defines policies for all levels
datatype PolicySet = PolicySet(policies: map<DegradationLevel, DegradationPolicy>)

// Valid policy set has a policy for each level and decreasing capabilities
predicate ValidPolicySet(ps: PolicySet)
{
    // Each level has a policy
    Normal in ps.policies &&
    Reduced in ps.policies &&
    Minimal in ps.policies &&
    Emergency in ps.policies &&
    Shutdown in ps.policies &&

    // Capabilities decrease with severity
    ps.policies[Normal].maxActions >= ps.policies[Reduced].maxActions &&
    ps.policies[Reduced].maxActions >= ps.policies[Minimal].maxActions &&
    ps.policies[Minimal].maxActions >= ps.policies[Emergency].maxActions &&
    ps.policies[Emergency].maxActions >= ps.policies[Shutdown].maxActions &&

    ps.policies[Normal].maxResourceUse >= ps.policies[Reduced].maxResourceUse &&
    ps.policies[Reduced].maxResourceUse >= ps.policies[Minimal].maxResourceUse &&
    ps.policies[Minimal].maxResourceUse >= ps.policies[Emergency].maxResourceUse &&
    ps.policies[Emergency].maxResourceUse >= ps.policies[Shutdown].maxResourceUse &&

    // Allowed actions decrease with severity
    ps.policies[Normal].allowedActionTypes >= ps.policies[Reduced].allowedActionTypes &&
    ps.policies[Reduced].allowedActionTypes >= ps.policies[Minimal].allowedActionTypes &&
    ps.policies[Minimal].allowedActionTypes >= ps.policies[Emergency].allowedActionTypes &&
    ps.policies[Emergency].allowedActionTypes >= ps.policies[Shutdown].allowedActionTypes
}


// ===== B.4.2 Degradation Manager Implementation =====


class DegradationManager {
    // Current degradation level
    var currentLevel: DegradationLevel

    // Policy set being enforced
    var policies: PolicySet

    // Current resource usage
    var currentResourceUse: int

    // Action counts per type in current period
    var actionCounts: map<string, int>

    // Ghost tracking for verification
    ghost var levelHistory: seq<(nat, DegradationLevel)>  // (timestamp, level)
    ghost var totalActions: nat

    // Invariant: policy set must be valid
    ghost predicate Valid()
        reads this
    {
        ValidPolicySet(policies) &&
        currentResourceUse >= 0 &&
        (forall actionType :: actionType in actionCounts ==> actionCounts[actionType] >= 0)
    }

    // Safety invariant: resource use within current policy limits
    ghost predicate ResourceInvariant()
        reads this
    {
        currentResourceUse <= policies.policies[currentLevel].maxResourceUse
    }

    // Constructor
    constructor(ps: PolicySet)
        requires ValidPolicySet(ps)
        ensures policies == ps && currentLevel == Normal
        ensures currentResourceUse == 0 && actionCounts == map[]
        ensures levelHistory == [(0, Normal)] && totalActions == 0
        ensures Valid()
    {
        policies := ps;
        currentLevel := Normal;
        currentResourceUse := 0;
        actionCounts := map[];
        levelHistory := [(0, Normal)];
        totalActions := 0;

    }

    // Degrade to a more severe level
    method Degrade(newLevel: DegradationLevel, timestamp: nat)
        requires Valid()
        requires newLevel >= currentLevel  // Can only degrade (increase severity)
        modifies this
        ensures Valid()
        ensures currentLevel == newLevel
        ensures levelHistory == old(levelHistory) + [(timestamp, newLevel)]
        ensures currentResourceUse == 0  // Reset resource use on degradation
        ensures actionCounts == map[]    // Reset action counts on degradation
    {
        currentLevel := newLevel;
        levelHistory := levelHistory + [(timestamp, newLevel)];
        currentResourceUse := 0;
        actionCounts := map[];
    }

    // Attempt recovery to a less severe level
    method Recover(newLevel: DegradationLevel, timestamp: nat)
        requires Valid()
        requires newLevel <= currentLevel  // Can only recover (decrease severity)
        modifies this
        ensures Valid()
        ensures currentLevel == newLevel
        ensures levelHistory == old(levelHistory) + [(timestamp, newLevel)]
    {
        currentLevel := newLevel;
        levelHistory := levelHistory + [(timestamp, newLevel)];
    }

    // Check if an action is allowed under current policy
    method IsActionAllowed(actionType: string, resourceCost: int) returns (allowed: bool)
        requires Valid()
        ensures allowed ==>
            actionType in policies.policies[currentLevel].allowedActionTypes &&
            currentResourceUse + resourceCost <=
policies.policies[currentLevel].maxResourceUse &&
            (actionType in actionCounts ==>
                actionCounts[actionType] < policies.policies[currentLevel].maxActions)
    {
        var policy := policies.policies[currentLevel];

        if actionType !in policy.allowedActionTypes {
            allowed := false;
            return;
        }

        if currentResourceUse + resourceCost > policy.maxResourceUse {
            allowed := false;
            return;
        }

        var currentCount := if actionType in actionCounts then actionCounts[actionType] else 0;
        if currentCount >= policy.maxActions {
            allowed := false;

            return;
        }

        allowed := true;
    }

    // Record an executed action
    method RecordAction(actionType: string, resourceCost: int)
        requires Valid()
        requires actionType in policies.policies[currentLevel].allowedActionTypes
        requires currentResourceUse + resourceCost <=
policies.policies[currentLevel].maxResourceUse
        modifies this`currentResourceUse, this`actionCounts, this`totalActions
        ensures Valid()
        ensures currentResourceUse == old(currentResourceUse) + resourceCost
        ensures totalActions == old(totalActions) + 1
        ensures actionType in actionCounts
        ensures actionCounts[actionType] == (if actionType in old(actionCounts)
            then old(actionCounts)[actionType] + 1 else 1)
    {
        currentResourceUse := currentResourceUse + resourceCost;
        totalActions := totalActions + 1;

        var currentCount := if actionType in actionCounts then actionCounts[actionType] else 0;
        actionCounts := actionCounts[actionType := currentCount + 1];
    }
}


// ===== B.4.4 Recovery Mechanism =====


// Conditions that must hold for recovery
datatype RecoveryConditions = RecoveryConditions(
    consecutiveStablePeriods: nat,  // Number of periods with no violations
    violationFreeTicks: nat,        // Continuous violation-free time
    resourceHeadroom: real,         // Percentage of resources available
    confidenceScore: real           // Confidence in system stability )

// Recovery thresholds for each level transition
const RecoveryThresholds: map<(DegradationLevel, DegradationLevel), RecoveryConditions> := map[
    (Reduced, Normal) := RecoveryConditions(3, 100, 0.5, 0.8),
    (Minimal, Reduced) := RecoveryConditions(2, 50, 0.4, 0.7),
    (Emergency, Minimal) := RecoveryConditions(1, 20, 0.3, 0.6),
    (Shutdown, Emergency) := RecoveryConditions(1, 10, 0.2, 0.5)
]

// Check if recovery conditions are met
function CanRecover(
    fromLevel: DegradationLevel,
    toLevel: DegradationLevel,
    conditions: RecoveryConditions
): bool
    requires toLevel < fromLevel
{
    if (fromLevel, toLevel) in RecoveryThresholds then
        var threshold := RecoveryThresholds[(fromLevel, toLevel)];
        conditions.consecutiveStablePeriods >= threshold.consecutiveStablePeriods &&
        conditions.violationFreeTicks >= threshold.violationFreeTicks &&
        conditions.resourceHeadroom >= threshold.resourceHeadroom &&
        conditions.confidenceScore >= threshold.confidenceScore
    else
        false
}

// Verified recovery method
method AttemptRecovery(
    dm: DegradationManager,
    targetLevel: DegradationLevel,
    conditions: RecoveryConditions,
    timestamp: nat
) returns (success: bool)
    requires dm.Valid()
    requires targetLevel < dm.currentLevel
    modifies dm
    ensures dm.Valid()
    ensures success ==> dm.currentLevel == targetLevel
    ensures !success ==> dm.currentLevel == old(dm.currentLevel)
{
    if CanRecover(dm.currentLevel, targetLevel, conditions) {
        dm.Recover(targetLevel, timestamp);
        success := true;
    } else {
        success := false;

    }
}
