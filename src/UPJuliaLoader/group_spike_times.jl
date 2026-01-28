"""
    group_spike_times(spike_times, event_times, interval; mode="times")

Groups spike times relative to event times within a given interval.
Returns either counts or times, depending on mode.
"""
function group_spike_times(spike_times, event_times, interval; mode="times")
    @assert isnumeric(event_times)
    @assert length(interval) == 2 && interval[1] < interval[2] && all(isfinite, interval) && !any(isnan, interval)
    if isa(spike_times, Vector{Any})
        SpkT = Vector{Any}(undef, length(spike_times))
        Threads.@threads for c in 1:length(spike_times)
            SpkT[c] = group_spike_times(spike_times[c], event_times, interval; mode=mode)
        end
        return SpkT
    end
    @assert isnumeric(spike_times)
    spike_times = collect(skipmissing(spike_times))
    event_times = collect(skipmissing(event_times))
    nans = isnan.(event_times)
    spike_times = spike_times[spike_times .>= (minimum(event_times) + interval[1]) .&& spike_times .< (maximum(event_times) + interval[2])]
    if mode == "counts"
        SpkT = zeros(length(event_times))
        for i in findall(.!nans)
            SpkT[i] = sum((spike_times .>= event_times[i] + interval[1]) .& (spike_times .< event_times[i] + interval[2]))
        end
    elseif mode == "times"
        SpkT = Vector{Any}(undef, length(event_times))
        for i in findall(.!nans)
            SpkT[i] = spike_times[(spike_times .>= event_times[i] + interval[1]) .& (spike_times .< event_times[i] + interval[2])] .- event_times[i]
        end
    else
        error("Unknown mode: $mode")
    end
    return SpkT
end
