"""
    add_first_click_state(Cells)

Adds first click state to the Cells dictionary, updating Trials and spike time fields.
"""
function add_first_click_state(Cells::Dict)
    Cells["Trials"] = add_first_click_state_to_Trials(Cells["Trials"])
    Cells["nTrials"] = length(Cells["Trials"]["is_hit"])
    if haskey(Cells, "spike_time_s")
        if haskey(Cells, "kSpikeWindowS")
            Cells["kSpikeWindowS"]["first_click"] = Cells["kSpikeWindowS"]["clicks_on"]
        else
            Cells["kSpikeWindowS"] = Dict("first_click" => [-0.5, 1])
        end
        window_s = Cells["kSpikeWindowS"]["first_click"]
        event_times = Cells["Trials"]["stateTimes"]["first_click"]
        Cells["spike_time_s"]["first_click"] = Vector{Any}(undef, Cells["n_clusters"])
        raw = Cells["raw_spike_time_s"]
        spkt = Vector{Any}(undef, Cells["n_clusters"])
        Threads.@threads for c in 1:Cells["n_clusters"]
            spkt[c] = group_spike_times(raw[c], event_times, window_s)
        end
        Cells["spike_time_s"]["first_click"] = spkt
    end
    return Cells
end


