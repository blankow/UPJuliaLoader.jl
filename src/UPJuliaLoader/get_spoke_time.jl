"""
    get_spoke_time(PEH, PD, cpoke_req_end_s)

Return the time when the animal entered the side poke and whether there was a change of mind.

Arguments:
    PEH: Array of Dicts, each representing a trial's parsed event history.
    PD: Protocol data (not used in this function, but included for parity)
    cpoke_req_end_s: Vector of times for each trial when the required duration for cpoke in has ended

Returns:
    t: Vector of times when the animal side-poked
    change_of_mind: Vector indicating if both left and right pokes occurred between stimulus end and feedback
"""
function get_spoke_time(PEH, PD, cpoke_req_end_s)
    t_feedback, _, _, _ = get_feedback_time(PEH)
    ntrials = length(PEH)
    t = fill(NaN, ntrials)
    change_of_mind = fill(NaN, ntrials)
    for i in 1:ntrials
        if isnan(t_feedback[i])
            continue
        end
        r_pokes = copy(PEH[i][:pokes][:R])
        l_pokes = copy(PEH[i][:pokes][:L])
        c_pokes = copy(PEH[i][:pokes][:C])
        # Fill missing poke end times with start times
        for pokes in (r_pokes, l_pokes, c_pokes)
            idx = findall(isnan.(pokes[:,2]))
            for j in idx
                pokes[j,2] = pokes[j,1]
            end
        end
        earliest_valid_spoke_time = cpoke_req_end_s[i]
        # Find pokes that occur after the end of clicks off and before feedback
        idx = (r_pokes[:,2] .>= earliest_valid_spoke_time) .& (r_pokes[:,1] .<= t_feedback[i])
        r_pokes = r_pokes[idx, :]
        idx = (l_pokes[:,2] .>= earliest_valid_spoke_time) .& (l_pokes[:,1] .<= t_feedback[i])
        l_pokes = l_pokes[idx, :]
        idx = (c_pokes[:,2] .>= earliest_valid_spoke_time) .& (c_pokes[:,1] .<= t_feedback[i])
        c_pokes = c_pokes[idx, :]
        if !isempty(l_pokes) && !isempty(r_pokes)
            change_of_mind[i] = true
        else
            change_of_mind[i] = false
        end
        if !isempty(r_pokes)
            t[i] = minimum(r_pokes[:,1])
        elseif !isempty(l_pokes)
            t[i] = minimum(l_pokes[:,1])
        end
        # Exclude pokes before last cpoke out during valid spoke period
        if !isempty(r_pokes)
            r_pokes = r_pokes[r_pokes[:,1] .>= maximum(c_pokes[:,2]), :]
            if !isempty(r_pokes)
                t[i] = minimum(r_pokes[:,1])
            end
        elseif !isempty(l_pokes)
            l_pokes = l_pokes[l_pokes[:,1] .>= maximum(c_pokes[:,2]), :]
            if !isempty(l_pokes)
                t[i] = minimum(l_pokes[:,1])
            end
        end
    end
    change_of_mind[isnan.(t)] .= NaN
    inexplicable_feedback = .!isnan.(t_feedback) .& isnan.(t)
    if any(inexplicable_feedback)
        u = findall(inexplicable_feedback)
        @warn "$(length(u)) Trial(s) with feedback but no side pokes before feedback? Something is wrong." u
    end
    return t, change_of_mind
end

# Note: get_feedback_time(PEH) must be implemented elsewhere in Julia codebase.
