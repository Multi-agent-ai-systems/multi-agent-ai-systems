// Companion code for "Multi-Agent AI Systems" by Ankit Pathak (Business Expert Press)
// Appendix B: Verified Implementations in Dafny

// ===== B.3.1 Bound Representation =====


// Context provides values for evaluating dynamic bounds
datatype Context = Context(
    variables: map<string, int>,
    timestamp: nat
)

// A bound can be static or computed from context

datatype Bound =
    Static(value: int) |
    Dynamic(varName: string, defaultValue: int) |
    Computed(expr: Expression)

// Simple arithmetic expressions for computed bounds
datatype Expression =
    Const(value: int) |
    Var(name: string) |
    Add(left: Expression, right: Expression) |
    Sub(left: Expression, right: Expression) |
    Mul(left: Expression, right: Expression) |
    Div(left: Expression, right: Expression)

// Dynamic constraint with evaluable bounds
datatype DynamicConstraint = DynamicConstraint(
    name: string,
    lower: Bound,
    upper: Bound
)


// ===== B.3.2 Bound Evaluation =====


// Evaluate an expression in a context
function EvalExpression(expr: Expression, ctx: Context): int
    decreases expr
{
    match expr
    case Const(v) => v
    case Var(name) => if name in ctx.variables then ctx.variables[name] else 0
    case Add(l, r) => EvalExpression(l, ctx) + EvalExpression(r, ctx)
    case Sub(l, r) => EvalExpression(l, ctx) - EvalExpression(r, ctx)
    case Mul(l, r) => EvalExpression(l, ctx) * EvalExpression(r, ctx)
    case Div(l, r) =>
        var divisor := EvalExpression(r, ctx);
        if divisor != 0 then EvalExpression(l, ctx) / divisor else 0
}

// Evaluate a bound in a context
function EvalBound(bound: Bound, ctx: Context): int
{
    match bound
    case Static(v) => v
    case Dynamic(name, default) => if name in ctx.variables then ctx.variables[name] else default
    case Computed(expr) => EvalExpression(expr, ctx)
}

// Predicate for valid dynamic constraints
predicate ValidDynamicConstraint(dc: DynamicConstraint, ctx: Context)
{
    EvalBound(dc.lower, ctx) <= EvalBound(dc.upper, ctx)
}


// ===== B.3.3 Checking Algorithm =====


// Result of bound checking
datatype BoundCheckResult =
    WithinBounds |
    BelowLowerBound(actual: int, bound: int) |
    AboveUpperBound(actual: int, bound: int) |
    InvalidBound

// Check a value against dynamic bounds
function CheckDynamicBound(value: int, dc: DynamicConstraint, ctx: Context): BoundCheckResult
    requires ValidDynamicConstraint(dc, ctx)
    ensures CheckDynamicBound(value, dc, ctx) == WithinBounds ==>
        EvalBound(dc.lower, ctx) <= value <= EvalBound(dc.upper, ctx)
    ensures CheckDynamicBound(value, dc, ctx).BelowLowerBound? ==>
        value < EvalBound(dc.lower, ctx)
    ensures CheckDynamicBound(value, dc, ctx).AboveUpperBound? ==>
        value > EvalBound(dc.upper, ctx)
{
    var lower := EvalBound(dc.lower, ctx);
    var upper := EvalBound(dc.upper, ctx);

    if value < lower then
        BelowLowerBound(value, lower)
    else if value > upper then
        AboveUpperBound(value, upper)

    else
        WithinBounds
}

class BoundChecker {
    // Current context for bound evaluation
    var context: Context

    // Dynamic constraints being enforced
    var constraints: seq<DynamicConstraint>

    // Ghost tracking of checks
    ghost var checkLog: seq<(int, BoundCheckResult)>

    // Invariant: all constraints must be valid in current context
    ghost predicate Valid()
        reads this
    {
        forall i :: 0 <= i < |constraints| ==> ValidDynamicConstraint(constraints[i], context)
    }

    // Constructor
    constructor(ctx: Context, dcs: seq<DynamicConstraint>)
        requires forall i :: 0 <= i < |dcs| ==> ValidDynamicConstraint(dcs[i], ctx)
        ensures context == ctx && constraints == dcs && checkLog == []
        ensures Valid()
    {
        context := ctx;
        constraints := dcs;
        checkLog := [];
    }

    // Update context
    method UpdateContext(newCtx: Context)
        requires forall i :: 0 <= i < |constraints| ==>
ValidDynamicConstraint(constraints[i], newCtx)
        modifies this
        ensures context == newCtx
        ensures Valid()
    {
        context := newCtx;
    }

    // Check value against single constraint
    method CheckSingle(value: int, dc: DynamicConstraint) returns (result:

BoundCheckResult)
        requires ValidDynamicConstraint(dc, context)
        ensures result == CheckDynamicBound(value, dc, context)
    {
        var lower := EvalBound(dc.lower, context);
        var upper := EvalBound(dc.upper, context);

        if value < lower {
            result := BelowLowerBound(value, lower);
        } else if value > upper {
            result := AboveUpperBound(value, upper);
        } else {
            result := WithinBounds;
        }
    }

    // Check value against all constraints
    method CheckAll(value: int) returns (result: BoundCheckResult)
        requires Valid()
        modifies this`checkLog
        ensures Valid()
        ensures result == FirstViolation(value, constraints, context)
        ensures checkLog == old(checkLog) + [(value, result)]
    {
        result := WithinBounds;
        var i := 0;

        while i < |constraints|
            invariant 0 <= i <= |constraints|
            invariant result == FirstViolation(value, constraints[..i], context)
            invariant Valid()
        {
            var check := CheckSingle(value, constraints[i]);
            if check != WithinBounds {
                result := check;
                checkLog := checkLog + [(value, result)];
                return;
            }
            i := i + 1;
        }

        checkLog := checkLog + [(value, result)];
    }
}

// Find first constraint violation
function FirstViolation(value: int, dcs: seq<DynamicConstraint>, ctx: Context): BoundCheckResult
    requires forall i :: 0 <= i < |dcs| ==> ValidDynamicConstraint(dcs[i], ctx)
{
    FirstViolationRecursive(value, dcs, ctx, 0)
}

function FirstViolationRecursive(value: int, dcs: seq<DynamicConstraint>, ctx: Context, idx: nat): BoundCheckResult
    requires idx <= |dcs|
    requires forall i :: idx <= i < |dcs| ==> ValidDynamicConstraint(dcs[i], ctx)
    decreases |dcs| - idx

{
    if idx == |dcs| then
        WithinBounds
    else
        match CheckDynamicBound(value, dcs[idx], ctx)
        case WithinBounds => FirstViolationRecursive(value, dcs, ctx, idx + 1)
        case other => other
}


// ===== B.3.4 Error Handling and Reporting =====


// Detailed violation report
datatype ViolationReport = ViolationReport(
    constraintName: string,
    value: int,
    expectedLower: int,
    expectedUpper: int,
    context: Context,
    timestamp: nat
)

// Generate report from check result
method GenerateReport(value: int, dc: DynamicConstraint, ctx: Context, ts: nat)
    returns (report: ViolationReport)
    requires ValidDynamicConstraint(dc, ctx)
    ensures report.constraintName == dc.name
    ensures report.value == value
    ensures report.expectedLower == EvalBound(dc.lower, ctx)
    ensures report.expectedUpper == EvalBound(dc.upper, ctx)
    ensures report.context == ctx
    ensures report.timestamp == ts
{
    var lower := EvalBound(dc.lower, ctx);
    var upper := EvalBound(dc.upper, ctx);
    report := ViolationReport(dc.name, value, lower, upper, ctx, ts);
}
