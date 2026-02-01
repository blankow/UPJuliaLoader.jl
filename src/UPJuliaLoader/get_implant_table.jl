using CSV
using DataFrames

"""
    get_implant_table()

Return a DataFrame containing information on the UberPhys implants.
"""
# function get_implant_table()
#     # Try to find the CSV file in the path
#     path = Base.find_source_file("uberphys_implants.csv")
#     if path === nothing || !isfile(path)
#         # Try to find relative to this file's location
#         thisfile = @__FILE__
#         uberphysfolder = dirname(dirname(dirname(thisfile)))
#         path = joinpath(uberphysfolder, "logs", "uberphys_implants.csv")
#     end
#     if !isfile(path)
#         error("cannot find the implant table")
#     end
#     # Read CSV as DataFrame
#     df = CSV.read(path, DataFrame; dateformat="mm/dd/yyyy", types=Dict(:serial=>String))
#     return df
# end



function get_implant_table()
    # Try to find the CSV file in the path
    path = pkgdir(UPJuliaLoader, "src", "uberphys_implants.csv") #"/Users/benjaminlankow/.julia/dev/UPJuliaLoader/src/uberphys_implants.csv"
    
    if !isfile(path)
        error("cannot find the implant table")
    end
    # Read CSV as DataFrame
    df = CSV.read(path, DataFrame; dateformat="mm/dd/yyyy", types=Dict(:serial=>Int, :probe_type=>Int))
    return df
end
