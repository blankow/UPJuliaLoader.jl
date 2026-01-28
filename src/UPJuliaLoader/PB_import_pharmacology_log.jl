"""
    PB_import_pharmacology_log()

Import the pharmacology log, process columns, and annotate brain areas for each rat.

Returns:
    Log: DataFrame with pharmacology log and annotated brain areas
"""

function PB_import_pharmacology_log()
    # Get paths
    kPaths = PB_get_constant("path")
    # Read table
    Log = CSV.read(kPaths["pharmacology_log"], DataFrame)

    # Extract dates of pharmacological manipulation
    pharma_dates = Date.(Log.Date, dateformat"yyyymmdd")
    pharma_dates = pharma_dates[.!ismissing.(pharma_dates)]
    pharma_dates = parse.(Int, string.(pharma_dates))
    pharma_dates = unique(pharma_dates)

    # Convert certain columns to string arrays
    Log.Manipulation = string.(Log.Manipulation)
    Log.Hemisphere = string.(Log.Hemisphere)
    Log.Rat = string.(Log.Rat)

    # Replace NaN with 1 in multipliers
    if hasproperty(Log, :RightDoseMultipler)
        Log.RightDoseMultipler = coalesce.(Log.RightDoseMultipler, 1)
    end
    if hasproperty(Log, :RightVolumeMultipler)
        Log.RightVolumeMultipler = coalesce.(Log.RightVolumeMultipler, 1)
    end

    # Find the correct brain_areas
    Log.brain_area = fill("", nrow(Log))
    rats_that_got_drugs = unique(Log.Rat)
    Implant_log = PB_import_implant_log()
    for rat in rats_that_got_drugs
        idx = (Implant_log.rat .== rat) .& (Implant_log.implant_type .== "cannula")
        if sum(idx) < 1
            error("Cannot find implant information for $rat")
        end
        implanted_area = unique(Implant_log.brain_area[idx])
        if length(implanted_area) > 1
            error("The code cannot handle cannulas in different brain areas")
        end
        idx_infused = (Log.Rat .== rat) .& ((Log.Manipulation .== "muscimol") .| (Log.Manipulation .== "saline"))
        Log.brain_area[idx_infused] .= implanted_area[1]
    end
    Log.brain_area = string.(Log.brain_area)
    return Log
end

# Note: PB_get_constant and PB_import_implant_log must be implemented elsewhere in Julia codebase.
