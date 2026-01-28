"""
    get_clicks_off_time(PEH)

Return a numeric array of the times when the sound turned off for each trial.

Arguments:
    PEH: Array of Dicts, each representing a trial's parsed event history.

Returns:
    t: Vector of times when the sound turned off.
"""
function get_clicks_off_time(PEH)
    sound_on = [haskey(x[:waves], :sound_on) ? x[:waves][:sound_on] : [] for x in PEH]
    t_c2s_pun2 = get_c2s_pun2_end_time(PEH)
    t = fill(NaN, length(PEH))
    for i in eachindex(sound_on)
        # Remove sound_on times before t_c2s_pun2[i]
        b4_pun = sound_on[i] .< t_c2s_pun2[i]
        sound_on[i] = sound_on[i][.!b4_pun]
        if !isempty(sound_on[i])
            t[i] = maximum(sound_on[i])
        end
    end
    return t
end

# Note: get_c2s_pun2_end_time(PEH) must be implemented elsewhere in Julia codebase.
