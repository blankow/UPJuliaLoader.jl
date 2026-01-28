"""
    get_cpoke_in_time(PEH)

Return a numeric array of the times when the animal began fixating (cpoke in).

Arguments:
    PEH: Array of Dicts, each representing a trial's parsed event history.

Returns:
    t_cpoke_in: Vector of times when the animal began fixating.
"""
function get_cpoke_in_time(PEH)
    # Extract cpoke1 times or empty if missing
    t_cpoke_in = [haskey(x[:states], :cpoke1) ? x[:states][:cpoke1] : [] for x in PEH]
    # Replace empty with NaN
    t_cpoke_in = [isempty(x) ? [NaN] : x for x in t_cpoke_in]

    # Get c2s_pun2 end times
    t_c2s_pun2 = get_c2s_pun2_end_time(PEH)

    # Remove cpoke1 times that occur before c2s_pun2 for each trial
    for i in eachindex(t_cpoke_in)
        b4_pun = t_cpoke_in[i] .< t_c2s_pun2[i]
        t_cpoke_in[i] = t_cpoke_in[i][.!b4_pun]
        if isempty(t_cpoke_in[i])
            t_cpoke_in[i] = [NaN]
        end
    end

    # Take the first (remaining) time for each trial
    t_cpoke_in = [x[1] for x in t_cpoke_in]
    return t_cpoke_in
end

# Note: get_c2s_pun2_end_time(PEH) must be implemented elsewhere in Julia codebase.
