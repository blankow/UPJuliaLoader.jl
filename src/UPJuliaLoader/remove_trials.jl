"""
    remove_trials(Trials, remove_trial)

Removes trials from the Trials dictionary based on a logical vector remove_trial.
"""
function remove_trials(Trials::Dict, remove_trial::AbstractVector{Bool})
    fields = collect(keys(Trials))
    nt = length(remove_trial)
    for f in fields
        val = Trials[f]
        if length(val) == nt
            if isa(val, DataFrame)
                Trials[f] = val[.!remove_trial, :]
            else
                Trials[f] = val[.!remove_trial]
            end
        elseif f in ["pharma", "laser", "stateTimes"]
            Trials[f] = remove_trials(val, remove_trial)
        end
    end
    if "left_clicks" in fields
        inc_trials = findall(!, remove_trial)
        idx = Dict{Int, Int}()
        count = 0
        for i in inc_trials
            count += 1
            idx[i] = count
        end
        left_click_idx = in.(Trials["left_click_trial"], Ref(inc_trials))
        right_click_idx = in.(Trials["right_click_trial"], Ref(inc_trials))
        Trials["left_clicks"] = Trials["left_clicks"][left_click_idx]
        Trials["left_click_times"] = Trials["left_click_times"][left_click_idx]
        if haskey(Trials, "shuffled_left_clicks")
            Trials["shuffled_left_clicks"] = Trials["shuffled_left_clicks"][left_click_idx]
            Trials["shuffled_left_click_times"] = Trials["shuffled_left_click_times"][left_click_idx]
            Trials["shuffled_right_clicks"] = Trials["shuffled_right_clicks"][right_click_idx]
            Trials["shuffled_right_click_times"] = Trials["shuffled_right_click_times"][right_click_idx]
        end
        Trials["left_click_trial"] = [idx[x] for x in Trials["left_click_trial"][left_click_idx]]
        Trials["right_clicks"] = Trials["right_clicks"][right_click_idx]
        Trials["right_click_times"] = Trials["right_click_times"][right_click_idx]
        Trials["right_click_trial"] = [idx[x] for x in Trials["right_click_trial"][right_click_idx]]
    end
    return Trials
end
