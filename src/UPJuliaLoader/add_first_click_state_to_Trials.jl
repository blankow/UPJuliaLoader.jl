function add_first_click_state_to_Trials(Trials)
    # If Trials is a Vector of Dicts, take the first element
    if isa(Trials, Vector)
        Trials = Trials[1]
    end
    nTrials = length(Trials["is_hit"])
    Trials["stateTimes"]["first_click"] = fill(NaN, nTrials)
    for i in 1:nTrials
        bups = union(Trials["leftBups"][i], Trials["rightBups"][i])
        if length(bups) > 0
            Trials["stateTimes"]["first_click"][i] = Trials["stateTimes"]["clicks_on"][i] + minimum(bups)
        end
    end
    return Trials
end
