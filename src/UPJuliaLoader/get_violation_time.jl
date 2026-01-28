"""
    get_violation_time(PEH)

Return a numeric array of the times when the animal broke fixation (violation_state).

Arguments:
    PEH: Array of Dicts, each representing a trial's parsed event history.

Returns:
    t: Vector of times when the animal broke fixation.
"""
function get_violation_time(PEH)
    t = [haskey(x[:states], :violation_state) ? x[:states][:violation_state] : [] for x in PEH]
    t = [isempty(x) ? NaN : minimum(x) for x in t]
    return t
end
