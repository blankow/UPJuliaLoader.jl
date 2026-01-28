"""
    remove_trials_from_spikes(spike_time_s, remove_trial)

Remove trials from spike_time_s fields according to the logical vector remove_trial.

Arguments:
    spike_time_s: Dict of spike times, each field is a Vector{Vector} (cell array in MATLAB)
    remove_trial: Vector{Bool} indicating which trials to remove

Returns:
    spike_time_s: Dict with trials removed from each field
"""
function remove_trials_from_spikes(spike_time_s, remove_trial)
    fields = collect(keys(spike_time_s))
    nt = length(remove_trial)
    for f in fields
        for c in 1:length(spike_time_s[f])
            if length(spike_time_s[f][c]) == nt
                spike_time_s[f][c] = spike_time_s[f][c][.!remove_trial]
            else
                error("spike_time_s.%s(%d) does not have the same length as the vector trials to remove.", String(f), c)
            end
        end
    end
    return spike_time_s
end
