"""
    join_cells_files(Cells; min_trials=0)

Joins two or more cells files from simultaneously recorded probes.
Keeps only trials present in all files. Throws an error if there are fields not present in both Cells files.

Arguments:
    Cells: Vector of Dicts (each a Cells struct)
    min_trials: Minimum number of trials to include a file (default 0)

Returns:
    Cells_joined: Dict representing the joined Cells file
"""
function join_cells_files(Cells; min_trials=0)
    if !(Cells isa Vector)
        error("join_cells_files takes a single vector of Cells structs")
    end
    ntrials = Int[]
    for i in eachindex(Cells)
        if haskey(Cells[i], :Trials)
            push!(ntrials, length(Cells[i][:Trials][:is_hit]))
        else
            push!(ntrials, 0)
        end
        if !haskey(Cells[i], :probe_serial)
            Cells[i][:probe_serial] = Cells[i][:rec][:ap_meta][:imDatPrb_sn]
        end
    end
    if any(ntrials .> 0)
        idx = ntrials .> min_trials
        if !all(idx)
            @warn "Not joining $(sum(.!idx)) Cells files with fewer than $min_trials trials."
            Cells = Cells[idx]
        end
    end
    if length(Cells) > 2
        Cells_joined = Cells[1]
        for i in 2:length(Cells)
            Cells_joined = join_cells_files([Cells_joined, Cells[i]])
        end
        return Cells_joined
    end
    # rat, sessid, sess_date must match
    ids = [:rat, :sessid, :sess_date]
    for id in ids
        if !haskey(Cells[1], id) && !haskey(Cells[2], id)
            @warn "key field $id is not a field of either cells file. Skipping comparison."
            continue
        end
        val1 = string(Cells[1][id])
        val2 = string(Cells[2][id])
        if val1 != val2
            error("Cells files must have identical $id but instead we have $val1 and $val2.")
        end
    end
    # find matching trials and remove others
    if haskey(Cells[1], :Trials)
        remove = Vector{Vector{Bool}}(undef, 2)
        for i in 1:2
            a = round.(Cells[i][:Trials][:stateTimes][:sending_trialnum], digits=2)
            b = round.(Cells[3-i][:Trials][:stateTimes][:sending_trialnum], digits=2)
            remove[i] = .!in.(a, Ref(b))
            Cells[i][:Trials] = remove_trials(Cells[i][:Trials], remove[i])
            if haskey(Cells[i], :spike_time_s)
                Cells[i][:spike_time_s] = remove_trials_from_spikes(Cells[i][:spike_time_s], remove[i])
            end
        end
        println("$(sum(remove[1])) trials missing from Cells[2] trials structure.\n$(sum(remove[2])) trials missing from Cells[1] trials structure.")
        Cells_joined = Cells[1]
        Cells_joined[:nTrials] = length(Cells_joined[:Trials][:gamma])
        if !all(Cells[1][:Trials][:gamma] .== Cells[2][:Trials][:gamma])
            error("trial matching problem.")
        end
    else
        Cells_joined = Cells[1]
    end
    rem_fields = [:ncells, :removed_trials, :sess_idx]
    fields = [setdiff(Symbol.(keys(Cells[1])), rem_fields), setdiff(Symbol.(keys(Cells[2])), rem_fields)]
    if haskey(Cells[1], :ncells)
        Cells_joined[:ncells] = vcat(Cells[1][:ncells], length(Cells[2][:raw_spike_time_s]))
    else
        ncells = [length(Cells[1][:raw_spike_time_s]); length(Cells[2][:raw_spike_time_s])]
        Cells_joined[:ncells] = ncells
    end
    if any(x->!(x in fields[2]), fields[1]) || any(x->!(x in fields[1]), fields[2])
        error("Cells files do not have the same set of fields.")
    end
    if haskey(Cells_joined, :removed_trials)
        delete!(Cells_joined, :removed_trials)
    end
    fields = fields[1]
    for f in fields
        val = [Cells[1][f], Cells[2][f]]
        if isa(val[1], String) && isa(val[2], String)
            val = string.(val)
        end
        if f in [:Trials, :nTrials] || f in ids
            # do nothing, what's already in Cells[1] is correct
        elseif f == :spike_time_s
            spike_fields = intersect(Symbol.(keys(val[1])), Symbol.(keys(val[2])))
            for g in spike_fields
                Cells_joined[:spike_time_s][g] = vcat(val[1][g], val[2][g])
            end
        elseif isa(val[1], AbstractVector) && isa(val[2], AbstractVector) &&
                length(val[1]) == sum(Cells_joined[:ncells][1:end-1]) && length(val[2]) == Cells_joined[:ncells][end]
            Cells_joined[f] = vcat(val[1], val[2])
        else
            try
                Cells_joined[f] = vcat(val[1], val[2])
            catch
                Cells_joined[f] = [val[1], val[2]]
            end
        end
    end
    if haskey(Cells_joined, :quality_metrics)
        qual_fields = Symbol.(keys(Cells_joined[:quality_metrics]))
        metrics = Dict{Symbol, Any}()
        for f in qual_fields
            metrics[f] = vcat(Cells_joined[:quality_metrics][f])
        end
        Cells_joined[:quality_metrics] = metrics
    end
    Cells_joined[:sess_idx] = Int[]
    for i in 1:length(Cells_joined[:ncells])
        Cells_joined[:sess_idx] = vcat(Cells_joined[:sess_idx], fill(i, Cells_joined[:ncells][i]))
    end
    return Cells_joined
end

# Note: remove_trials and remove_trials_from_spikes must be implemented elsewhere in Julia codebase.
