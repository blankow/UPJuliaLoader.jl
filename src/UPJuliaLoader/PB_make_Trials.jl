"""
    PB_make_Trials(Sessions)

Pool trials across sessions into a single Trials dictionary.
"""
function PB_make_Trials(Sessions)
    Trials = Dict{Symbol, Any}()
    if !haskey(Sessions, :nTrials)
        return Trials
    end
    skip_fields = Set([:nTrials, :num_complete_trials, :frac_viol, :free_choice, :power_mW, :power_mW_unique])
    for fie in keys(Sessions)
        if fie in skip_fields
            continue
        end
        try
            Trials[fie] = pool_or_repmat(Sessions[fie], Sessions[:nTrials])
        catch e
            @error "Error pooling field $fie: $e"
        end
    end
    return Trials
end

function pool_or_repmat(the_field, nTrials)
    # If it's a vector of arrays/cells
    if isa(the_field, Vector)
        if all(x -> isa(x, Number) || isa(x, AbstractArray) || isa(x, AbstractString) || isa(x, Bool), the_field)
            return vcat(the_field...)
        elseif all(x -> isa(x, String) || isa(x, Vector) || isa(x, CategoricalValue), the_field)
            the_field = [x' for x in the_field]
            return vcat(the_field...)'
        else
            error("pool_or_repmat error: unsupported cell content type")
        end
    # If it's a numeric, logical, string, or datetime array
    elseif isa(the_field, AbstractArray) || isa(the_field, Number) || isa(the_field, Bool) || isa(the_field, String) || isa(the_field, Dates.AbstractTime)
        if length(the_field) == nTrials
            return the_field
        elseif isempty(the_field)
            return fill(the_field, nTrials)
        else
            # Replicate each element according to nTrials
            nTrials_vec = collect(nTrials)
            fie_cell = [x for x in the_field]
            pooled = [repeat([X], inner=(Y,)) for (X, Y) in zip(fie_cell, nTrials_vec)]
            pooled = [x' for x in pooled]
            return vcat(pooled...)'
        end
    # If it's a Dict (structure), pool or repmat recursively
    elseif isa(the_field, Dict)
        pooled = Dict{Symbol, Any}()
        for sub_fie in keys(the_field)
            pooled[sub_fie] = pool_or_repmat(the_field[sub_fie], nTrials)
        end
        return pooled
    else
        error("pool_or_repmat error: unsupported type")
    end
end
