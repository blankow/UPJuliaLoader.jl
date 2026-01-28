"""
    get_cpoke_out_time(PEH, PD, t_spoke_or_sessid)

Return the time when the animal withdrew from the center poke (cpoke out).

Arguments:
    PEH: Array of Dicts, each representing a trial's parsed event history.
    PD: Protocol data (Dict)
    t_spoke_or_sessid: Either a vector of spoke times or a session ID

Returns:
    t: Vector of times when the animal stopped fixating (cpoke out)
"""
function get_cpoke_out_time(PEH, PD, t_spoke_or_sessid)
    if length(t_spoke_or_sessid) == length(PD["hits"])
        t_spoke = t_spoke_or_sessid
    else
        sessid = t_spoke_or_sessid
        nose_in_center_s = get_nose_in_center_time(sessid)
        t_cpoke_in = get_cpoke_in_time(PEH)
        cpoke_req_end = t_cpoke_in .+ unique(nose_in_center_s)
        t_spoke, _ = get_spoke_time(PEH, PD, cpoke_req_end)
    end
    t_break = get_violation_time(PEH)
    t = fill(NaN, length(PEH))
    for i in 1:length(PEH)
        if haskey(PEH[i][:pokes], :C) && !isempty(PEH[i][:pokes][:C])
            t_cpoke = vec(PEH[i][:pokes][:C])
            if isnan(t_cpoke[end]) # never left center port
                continue
            end
            my_side_pokes = t_spoke[i]
            post_center_side_pokes = my_side_pokes[my_side_pokes .> minimum(t_cpoke)]
            if !isnan(t_spoke[i]) && !isempty(post_center_side_pokes) # made a response side poke
                t_cpoke_out = maximum(t_cpoke[t_cpoke .< minimum(post_center_side_pokes)])
                if isempty(t_cpoke_out)
                    error("Cannot identify cpoke_out time")
                end
                t[i] = t_cpoke_out
            elseif !isnan(t_break[i]) # violation
                t[i] = t_break[i]
            else # no response side poke, no violation
                t[i] = maximum(t_cpoke)
            end
        end
    end
    return t
end

# Note: get_nose_in_center_time, get_cpoke_in_time, get_spoke_time, and get_violation_time must be implemented elsewhere in Julia codebase.
