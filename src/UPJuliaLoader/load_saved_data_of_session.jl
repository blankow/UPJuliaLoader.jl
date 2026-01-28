"""
    load_saved_data_of_session(sessid, jukebox_prefix="")

Load the trial-by-trial task data for a session.

Arguments:
    sessid: Session ID
    jukebox_prefix: Optional path prefix for data location

Returns:
    S: Dict containing the trial-by-trial data ("saved_history")
"""

function load_saved_data_of_session(sessid, jukebox_prefix="")
    # Determine jukebox_prefix if not provided
    if isempty(jukebox_prefix)
        if Sys.iswindows()
            jukebox_prefix = "X:"
        elseif Sys.isapple()
            jukebox_prefix = "/Volumes/brody"
        else
            jukebox_prefix = "/jukebox/brody"
        end
        if !isdir(jukebox_prefix)
            error("Attempt at finding jukebox (guessed '%s') failed.", jukebox_prefix)
        end
    elseif !isdir(jukebox_prefix)
        error("%s is not a valid directory.", jukebox_prefix)
    end

    # Hardcoded session exceptions
    if sessid == 506165
        data_path = "X:/RATTER/SoloData/Data/Chuck/K215/"
        data_file = "data_@PBups_Chuck_K215_170516a"
    elseif sessid == 702016
        data_path = "X:/RATTER/SoloData/Data/Adrian/A242/"
        data_file = "data_@PBups_Adrian_A242_190606a"
    elseif sessid == 516861
        data_path = "X:/RATTER/SoloData/Data/peter/Z119/"
        data_file = "data_@PBupsFC_Peter_Z119_170628a"
    else
        # Placeholder: Replace with actual DB query logic
        error("Database query for session not implemented. Please provide data_path and data_file for sessid $sessid.")
    end

    # Path adjustments
    data_path = replace(data_path, "C:", jukebox_prefix)
    data_path = replace(data_path, "ratter", "RATTER")
    full_path = joinpath(data_path, data_file * ".mat")
    if !occursin(jukebox_prefix, full_path)
        full_path = joinpath(jukebox_prefix, full_path)
    end
    full_path = replace(full_path, ".mat.mat", ".mat")
    if !Sys.iswindows()
        full_path = replace(full_path, "\\", "/")
    end
    @assert isfile(full_path) "Data file does not exist: $full_path"
    # Load .mat file
    mat = matread(full_path)
    S = Dict("saved_history" => mat["saved_history"])
    return S
end
