"""
    get_wait_for_cpoke_time(PEH)

Return a vector of the time in each trial when the state "wait_for_cpoke" begins.
"""
function get_wait_for_cpoke_time(PEH)
    t = [haskey(x[:states], :wait_for_cpoke1) ? x[:states][:wait_for_cpoke1] : [] for x in PEH]
    t = [isempty(x) ? NaN : x[1] for x in t]
    return t
end
