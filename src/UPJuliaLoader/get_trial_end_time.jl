"""
    get_trial_end_time(PEH)

Return a vector of trial end times for each trial in PEH.
"""
function get_trial_end_time(PEH)
    trial_end_time = zeros(length(PEH))
    for i in 1:length(PEH)
        ending_state = PEH[i][:states][:ending_state]
        trial_end_time[i] = maximum(PEH[i][:states][ending_state])
    end
    return trial_end_time
end
