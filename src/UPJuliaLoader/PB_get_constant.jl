"""
    PB_get_constant(constant_type, constant_field="")

Return a dictionary of constants for analysis, or a specific field if provided.
"""
function PB_get_constant(constant_type::AbstractString, constant_field::AbstractString="")
    K = Dict{String, Any}()
    # Paths (example, adjust as needed for your system)
    if Sys.iswindows()
        K["path"] = Dict(
            "repositories" => "C:/github",
            "repository_tzluo" => "C:/github/tzluo",
            "analysis_scripts" => "V:/Documents/tzluo/analysis_scripts",
            "analysis_data" => "X:/tzluo/analysis_data",
            "np_sorted_fldr" => "X:/RATTER/PhysData/NP_sorted",
            "np_processed_fldr" => "X:/tzluo/Cut phys data",
            "logs" => "C:/github/tzluo/Logs",
            "opto_ephys_log" => "C:/github/tzluo/Logs/Opto-ephys log.xlsx"
        )
    else
        K["path"] = Dict(
            "repositories" => "/Users/Thomas/Documents",
            "repository_tzluo" => "/Users/Thomas/Documents/tzluo",
            "analysis_scripts" => "",
            "analysis_data" => "/Volumes/brody/tzluo/analysis_data",
            "np_sorted_fldr" => "/Volumes/RATTER/PhysData/NP_sorted/Thomas",
            "np_processed_fldr" => "/Volumes/Cut phys data",
            "logs" => "/Users/Thomas/Documents/tzluo/Logs",
            "opto_ephys_log" => "/Users/Thomas/Documents/tzluo/Logs/Opto-ephys log.xlsx"
        )
    end
    # Add more constants as needed, e.g. color, experimenter, etc.
    # Example for color:
    K["color"] = Dict(
        "blue" => [60, 80, 160] ./ 255,
        "oran" => [220, 120, 30] ./ 255,
        "none" => zeros(3),
        "default" => vcat([
            0 0.447 0.741;
            0.85 0.325 0.098;
            0.929 0.694 0.125;
            0.494 0.184 0.556;
            0.466 0.674 0.188;
            0.301 0.745 0.933;
            0.635 0.078 0.184
        ], fill([0 0.447 0.741], 10, 1))
    )
    # Add more fields as needed...
    # Return the constant
    constant_type = lowercase(constant_type)
    if haskey(K, constant_type)
        if !isempty(constant_field)
            return K[constant_type][constant_field]
        else
            return K[constant_type]
        end
    else
        @warn "Cannot find the constants of the type $constant_type"
        return nothing
    end
end
