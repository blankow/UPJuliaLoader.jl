"""
    apply_inclusion_criteria(Cells; min_value_field="min_value", max_value_field="max_value", quiet=false)

Determine which cells in a Cells dictionary satisfy the Uberphys inclusion criteria.
Returns a Bool vector with true for units satisfying all criteria, false otherwise.

Arguments:
    Cells: Dictionary output by load_Cells_files
    min_value_field: Column in inclusion criteria table for minimum allowed values
    max_value_field: Column in inclusion criteria table for maximum allowed values
    quiet: Suppress warnings and output if true
"""
function apply_inclusion_criteria(Cells::Dict{String,Any}; min_value_field::String="min_value", max_value_field::String="max_value", quiet::Bool=false)
    # Load inclusion criteria table (assume get_inclusion_criteria returns a DataFrame)
    T = get_inclusion_criteria()
    nparam = nrow(T)
    min_value = T[!, min_value_field]
    max_value = T[!, max_value_field]
    if any(min_value .> max_value)
        error("Values of 'min_value' must be less than or equal to corresponding elements of 'max_value'")
    end
    qm = Cells["quality_metrics"]
    if !(qm isa Dict)
        error("quality_metrics must be a Dict.")
    end
    ncells = unique([length(v) for v in values(qm)])
    if length(ncells) != 1
        error("All fields in quality_metrics must have the same number of elements.")
    end
    ncells = ncells[1]
    include = trues(ncells)
    for i in 1:nparam
        param = T.parameter[i]
        if !haskey(qm, param)
            if !quiet
                @warn "$(param) is a unit inclusion parameter but is not a field of the quality_metrics dict. This criterion will be skipped."
            end
            continue
        end
        vals = qm[param]
        out_of_range = (vals .< min_value[i]) .| (vals .> max_value[i])
        if any(out_of_range)
            include[out_of_range] .= false
            if !quiet
                println("$(sum(out_of_range)) units out of necessary range [$(min_value[i]),$(max_value[i])] for parameter $(param).")
            end
        end
    end
    if !quiet
        println("$(sum(.!include)) of $(length(include)) units ($(100*sum(.!include)/length(include))%) DO NOT satisfy inclusion criteria.")
    end
    return include
end
