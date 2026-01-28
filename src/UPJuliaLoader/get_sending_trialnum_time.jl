"""
    get_sending_trialnum_time(PEH)

Return a vector of the time in each trial when the trial number information is output.
"""
function get_sending_trialnum_time(PEH)
    if haskey(PEH[1][:states], :sending_trialnum)
        t = [x[:states][:sending_trialnum][1] for x in PEH]
    else
        @warn "Setting trial num times to NaN because this field does not exist. Probably a BPod rig."
        t = fill(NaN, length(PEH))
    end
    return t
end
