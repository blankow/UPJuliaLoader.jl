"""
    get_wait_for_spoke_time(PEH)

Return a vector of the time in each trial when the state "wait_for_spoke" begins.

Arguments:
    PEH: Array of Dicts, each representing a trial's parsed event history.

Returns:
    t: Vector of the time in each trial when the state "wait_for_spoke" begins.
"""
function get_wait_for_spoke_time(PEH)
    t = [haskey(x[:states], :wait_for_spoke) ? x[:states][:wait_for_spoke] : [] for x in PEH]
    t = [isempty(x) ? NaN : minimum(x) for x in t]
    return t
end
