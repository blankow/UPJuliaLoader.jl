"""
    get_c2s_pun2_end_time(PEH)

Return the time when the state "c2s_pun2" ends for each trial.

Arguments:
    PEH: Array of Dicts, each representing a trial's parsed event history.

Returns:
    t: Vector of end times for the "c2s_pun2" state in each trial.
"""
function get_c2s_pun2_end_time(PEH)
    t = [haskey(x[:states], :c2s_pun2) ? x[:states][:c2s_pun2] : [] for x in PEH]
    t = [isempty(x) ? NaN : maximum(x) for x in t]
    return t
end
