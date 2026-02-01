"""
    get_inclusion_criteria()

Return a DataFrame containing the UberPhys unit inclusion criteria table.
Searches for 'uberphys_unit_inclusion_criteria.csv' in the logs directory relative to this file.
"""
function get_inclusion_criteria()
    
    path = pkgdir(UPJuliaLoader, "src", "uberphys_unit_inclusion_criteria.csv")
    if !isfile(path)
        error("Cannot find the inclusion criteria table at $(path)")
    end
    T = CSV.read(path, DataFrame)
    return T
end
