// Companion code for "Multi-Agent AI Systems" by Ankit Pathak (Business Expert Press)
// Appendix B: Verified Implementations in Dafny

// Helper added for the companion repository: Dafny has no built-in
// int-to-string conversion, so the error messages below use this function.
function NatToString(n: nat): string
    decreases n
{
    if n < 10 then ["0123456789"[n]]
    else NatToString(n / 10) + ["0123456789"[n % 10]]
}

function IntToString(n: int): string
{
    if n < 0 then "-" + NatToString(-n) else NatToString(n)
}

// ===== B.2.1 Constraint Data Structures =====


// Core definitions for constraint types
datatype ConstraintType = ResourceLimit | ActionBound | StateInvariant

// Represents a constraint with a name, type, and bound value
datatype Constraint = Constraint(
    name: string,
    ctype: ConstraintType,
    lowerBound: int,
    upperBound: int
)

// A constraint set maintains multiple constraints
datatype ConstraintSet = ConstraintSet(constraints: seq<Constraint>)

// Result of constraint checking
datatype CheckResult = Satisfied | Violated(violation: string) | Unknown

// Predicate defining valid constraints
predicate ValidConstraint(c: Constraint)
{
    // Upper bound must be at least as large as lower bound
    c.upperBound >= c.lowerBound &&
    // Bounds should be reasonable (not extreme values that suggest errors)
    c.lowerBound >= -1000000 && c.upperBound <= 1000000
}

// All constraints in a set must be valid
predicate ValidConstraintSet(cs: ConstraintSet)
{
    forall i :: 0 <= i < |cs.constraints| ==> ValidConstraint(cs.constraints[i])
}

// Constraint names must be unique within a set
predicate UniqueConstraintNames(cs: ConstraintSet)
{
    forall i, j :: 0 <= i < j < |cs.constraints| ==>
        cs.constraints[i].name != cs.constraints[j].name
}


// ===== B.2.2 Enforcement Algorithm =====


// Check if a value satisfies a single constraint
function CheckConstraint(value: int, c: Constraint): CheckResult
    requires ValidConstraint(c)
    ensures CheckConstraint(value, c) == Satisfied ==> c.lowerBound <= value <= c.upperBound
    ensures CheckConstraint(value, c).Violated? ==> value < c.lowerBound || value > c.upperBound
{
    if value < c.lowerBound then

        Violated("Value " + IntToString(value) + " below lower bound " + IntToString(c.lowerBound))
    else if value > c.upperBound then
        Violated("Value " + IntToString(value) + " above upper bound " + IntToString(c.upperBound))
    else
        Satisfied
}

// Check a value against all constraints in a set
function CheckAllConstraints(value: int, cs: ConstraintSet): CheckResult
    requires ValidConstraintSet(cs)
    ensures CheckAllConstraints(value, cs) == Satisfied ==>
        forall i :: 0 <= i < |cs.constraints| ==>
            CheckConstraint(value, cs.constraints[i]) == Satisfied
{
    CheckAllConstraintsRecursive(value, cs.constraints, 0)
}

// Recursive helper with accumulator pattern
function CheckAllConstraintsRecursive(value: int, constraints: seq<Constraint>, idx: nat): CheckResult
    requires idx <= |constraints|
    requires forall i :: idx <= i < |constraints| ==> ValidConstraint(constraints[i])
    ensures CheckAllConstraintsRecursive(value, constraints, idx) == Satisfied ==>
        forall i :: idx <= i < |constraints| ==>
            CheckConstraint(value, constraints[i]) == Satisfied
    decreases |constraints| - idx
{
    if idx == |constraints| then
        Satisfied
    else
        match CheckConstraint(value, constraints[idx])
        case Satisfied => CheckAllConstraintsRecursive(value, constraints, idx + 1)
        case Violated(msg) => Violated(msg)
        case Unknown => Unknown
}


// ===== B.2.3 Imperative Enforcement with Mutable State =====


class ConstraintEnforcer {
    // Ghost variable tracking constraint history for verification
    ghost var history: seq<(int, CheckResult)>

    // Current constraint set
    var constraints: ConstraintSet

    // Invariant: constraint set must always be valid
    ghost predicate Valid()
        reads this
    {
        ValidConstraintSet(constraints) && UniqueConstraintNames(constraints)
    }

    // Constructor
    constructor(cs: ConstraintSet)
        requires ValidConstraintSet(cs) && UniqueConstraintNames(cs)
        ensures Valid() && constraints == cs && history == []
    {
        constraints := cs;
        history := [];
    }

    // Update the constraint set
    method UpdateConstraints(newConstraints: ConstraintSet)
        requires ValidConstraintSet(newConstraints) &&
UniqueConstraintNames(newConstraints)
        modifies this
        ensures Valid() && constraints == newConstraints
    {
        constraints := newConstraints;
    }

    // Enforce constraints on a value, returns true if allowed
    method Enforce(value: int) returns (allowed: bool)
        requires Valid()
        modifies this`history
        ensures Valid()
        ensures allowed ==> CheckAllConstraints(value, constraints) == Satisfied
        ensures !allowed ==> CheckAllConstraints(value, constraints).Violated?
        ensures history == old(history) + [(value, if allowed then Satisfied else CheckAllConstraints(value, constraints))]
    {
        var result := CheckAllConstraints(value, constraints);
        allowed := result == Satisfied;
        history := history + [(value, result)];
    }

    // Check without modifying history
    method Check(value: int) returns (result: CheckResult)
        requires Valid()
        ensures Valid()

        ensures result == CheckAllConstraints(value, constraints)
    {
        result := CheckAllConstraints(value, constraints);
    }
}
