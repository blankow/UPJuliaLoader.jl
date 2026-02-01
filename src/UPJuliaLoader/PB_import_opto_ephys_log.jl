using XLSX
using DataFrames
using Dates

"""
    PB_import_opto_ephys_log(; rat_subset="", date_subset=nothing)

Return a dictionary of optogenetics experiment logs, optionally filtered by rat and/or date.
"""
function PB_import_opto_ephys_log(; rat_subset="", date_subset=nothing)
    kFibers = ["AL", "AR", "PL", "PR", "sham"]
    kPaths = PB_get_constant("path")
    kBrain_areas = PB_get_constant("brain_area")
    # Import the spreadsheet
    Log = Dict{String, DataFrame}()
    xlsx = XLSX.readxlsx(kPaths["opto_ephys_log"])
    Rats = collect(keys(xlsx))
    if rat_subset != ""
        if isa(rat_subset, String)
            Rats = filter(r -> r == rat_subset, Rats)
        else
            Rats = filter(r -> any(r .== rat_subset), Rats)
        end
    end
    for rat in Rats
        df = DataFrame(XLSX.gettable(xlsx[rat])...)
        df.Date = DateTime.(df.Date)
        if :sessid in names(df)
            df.sessid = Int.(df.sessid)
        end
        Log[rat] = df
    end
    # Delete rows without a date
    for rat in Rats
        Log[rat] = Log[rat][.!ismissing.(Log[rat].Date), :]
        if nrow(Log[rat]) == 0
            delete!(Log, rat)
        end
    end
    Rats = collect(keys(Log))
    # Reorder the dates
    for rat in Rats
        Log[rat] = sort(Log[rat], :Date)
    end
    # Change some columns from 1 & missing to true/false
    for rat in Rats
        if :isAnesthetized in names(Log[rat])
            Log[rat].isAnesthetized .= .!ismissing.(Log[rat].isAnesthetized)
        else
            Log[rat].isAnesthetized = falses(nrow(Log[rat]))
        end
        if :noEphys in names(Log[rat])
            Log[rat].noEphys .= .!ismissing.(Log[rat].noEphys)
        else
            Log[rat].noEphys = trues(nrow(Log[rat]))
        end
        if :isConcerning in names(Log[rat])
            if eltype(Log[rat].isConcerning) <: AbstractString
                Log[rat].isConcerning .= .!ismissing.(Log[rat].isConcerning) .& .!isempty.(Log[rat].isConcerning)
            else
                Log[rat].isConcerning .= .!ismissing.(Log[rat].isConcerning)
            end
        else
            Log[rat].isConcerning = falses(nrow(Log[rat]))
        end
    end
    # Delete rows with isConcerning == true
    for rat in Rats
        Log[rat] = Log[rat][.!Log[rat].isConcerning, :]
    end
    # Prune rats
    if rat_subset != ""
        Rats_to_include = rat_subset isa String ? [rat_subset] : rat_subset
        for rat in setdiff(Rats, Rats_to_include)
            delete!(Log, rat)
        end
    end
    # Prune dates
    if date_subset !== nothing
        Dates_to_include = DateTime.(date_subset)
        for rat in keys(Log)
            Log[rat] = Log[rat][in.(Log[rat].Date, Ref(Dates_to_include)), :]
        end
    end
    # right_power_multiplier
    for rat in keys(Log)
        if :right_power_multiplier in names(Log[rat])
            Log[rat].right_power_multiplier[ismissing.(Log[rat].right_power_multiplier)] .= 1
        else
            Log[rat].right_power_multiplier = fill(NaN, nrow(Log[rat]))
        end
    end
    # Remove isConcerning sessions again (redundant, but for safety)
    for rat in keys(Log)
        Log[rat] = Log[rat][.!Log[rat].isConcerning, :]
    end
    return Log
end


