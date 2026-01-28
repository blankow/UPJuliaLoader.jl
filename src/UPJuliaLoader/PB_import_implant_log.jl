"""
    PB_import_implant_log()

Import the implant log, format columns, and sort by implant date (descending).

Returns:
    Log: DataFrame with formatted implant log
"""

function PB_import_implant_log()
    kPaths = PB_get_constant("path")
    Log = CSV.read(kPaths["implant_log"], DataFrame)
    # Formatting
    for fie in names(Log)
        if eltype(Log[!, fie]) <: AbstractString || eltype(Log[!, fie]) <: Union{Missing, AbstractString}
            Log[!, fie] = string.(Log[!, fie])
        end
    end
    Log.implant_date = Date.(Log.implant_date, dateformat"yyyy-mm-dd")
    Log.date_explanted = Date.(Log.date_explanted, dateformat"yyyy-mm-dd")
    Log.acute = Bool.(Log.acute)
    Log.hemisphere = categorical(Log.hemisphere)
    Log.reference = categorical(Log.reference)
    # Sort by implant_date descending
    Log = sort(Log, :implant_date, rev=true)
    return Log
end

# Note: PB_get_constant must be implemented elsewhere in Julia codebase.
