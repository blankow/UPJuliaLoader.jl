"""
    correct_nan_pokes(PEH)

Replace NaN elements of pokes with sensible values based on the start and end of the trial.
"""
function correct_nan_pokes(PEH)
    if isempty(PEH)
        @warn "PEH is empty."
        return PEH
    end
    trial_start_time = get_trial_start_time(PEH)
    trial_end_time = get_trial_end_time(PEH)
    for i in 1:length(PEH)
        for port in ["C", "L", "R"]
            if haskey(PEH[i][:pokes], port) && !isempty(PEH[i][:pokes][port])
                if isnan(PEH[i][:pokes][port][1])
                    PEH[i][:pokes][port][1] = trial_start_time[i]
                end
                if isnan(PEH[i][:pokes][port][end])
                    PEH[i][:pokes][port][end] = trial_end_time[i]
                end
                if any(isnan.(PEH[i][:pokes][port]))
                    error("Only start and end pokes should be NaN.")
                end
                pokes = PEH[i][:pokes][port]
                if any(diff(pokes) .< -2e-3) # allow 1ms of slop
                    error("Pokes are not in temporal order.")
                end
            end
        end
    end
    return PEH
end
