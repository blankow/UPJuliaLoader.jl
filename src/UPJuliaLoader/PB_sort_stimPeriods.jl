"""
    PB_sort_stimPeriods(Sessions)

Assigns stimulation period labels to each trial in Sessions based on laser parameters.
Returns: Sessions (modified in place)
"""
function PB_sort_stimPeriods(Sessions)
    if !haskey(Sessions, :sessid)
        return Sessions
    end
    kStimPeriods = PB_set_constants()
    all_periods = collect(keys(kStimPeriods))
    for s in 1:length(Sessions[:sessid])
        ntrials = size(Sessions[:laser][:isOn][s], 1)
        Sessions[:laser][:stim_per][s] = fill("", ntrials)
        for per in all_periods
            period = kStimPeriods[per]
            trial_idx = (Sessions[:laser][:isOn][s] .== true) .&
                        (Sessions[:laser][:triggerEvent][s] .== period[:triggerEvent]) .&
                        (Sessions[:laser][:latencyMS][s] .== period[:latencyMS]) .&
                        (Sessions[:laser][:durMS][s] .== period[:durMS])
            Sessions[:laser][:stim_per][s][trial_idx] .= per
        end
        two_s = kStimPeriods["two_s"]
        idx_two_s_extended = (Sessions[:laser][:isOn][s]) .&
                             (Sessions[:laser][:triggerEvent][s] .== two_s[:triggerEvent]) .&
                             (Sessions[:laser][:latencyMS][s] .== two_s[:latencyMS]) .&
                             (Sessions[:laser][:durMS][s] .>= two_s[:durMS])
        Sessions[:laser][:stim_per][s][idx_two_s_extended] .= "two_s"
        idx_misc = (Sessions[:laser][:isOn][s]) .& (Sessions[:laser][:stim_per][s] .== "")
        Sessions[:laser][:stim_per][s][idx_misc] .= "misc"
    end
    return Sessions
end
