

"""
    get_brain_regions()

Return a DataFrame indicating the brain region of each electrode on each implanted probe.
Reads the 'uberphys_brain_regions.csv' file from the expected location.
The DataFrame will have a column 'serial' as Int, matching the usage in lookup_brainregion.
"""
function get_brain_regions()
    # Try to find the CSV file in the expected locations
    path = pkgdir(UPJuliaLoader, "src", "uberphys_brain_regions.csv") #joinpath(@__DIR__, "..", "..", "anatomy", "uberphys_brain_regions.csv")
    if !isfile(path)
        error("Cannot find the table of brain regions at $path")
    end
    # Read the CSV file, force serial to String then convert to Int
    df = CSV.read(path, DataFrame; types=Dict(:serial => String))
    df.serial = parse.(Int, df.serial)
    return df
end
