"""
    get_trial_start_time(PEH)

Return a vector of trial start times for each trial in PEH.
"""
function get_trial_start_time(PEH)
    trial_start_time = zeros(length(PEH))
    for i in 1:length(PEH)
        starting_state = PEH[i][:states][:starting_state]
        trial_start_time[i] = minimum(PEH[i][:states][starting_state])
    end
    return trial_start_time
end
