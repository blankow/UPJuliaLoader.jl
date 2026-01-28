using Dates
using Glob
using Printf

"""
    locate_Cells_files(recording_id; duplicate_resolution_mode="return_most_recent", jukebox_prefix="")

Return the file path of each `Cells.mat` file associated with a recording session.

Arguments:
- recording_id: String uniquely identifying a recording session
- duplicate_resolution_mode: What to return when there are multiple Cells files ('return_most_recent' or 'return_all')
- jukebox_prefix: Path to Brody share on jukebox/cup

Returns:
- filepaths: Vector of Strings containing the absolute path of each Cells file
"""
function locate_Cells_files(recording_id::String;
    duplicate_resolution_mode::String="return_most_recent",
    jukebox_prefix::String="")
    # Validate arguments
    ratname = recording_id[1:4]
    jukebox_prefix = get_jukebox_prefix(jukebox_prefix)
    folderpath = begin
        if recording_id == "A324_2023_07_28_supercat"
            joinpath(jukebox_prefix, "RATTER", "PhysData", "NP_sorted", "UberPhys", ratname, recording_id, "supercat_A324_2023_07_28_g0")
        elseif recording_id == "A324_2023_07_29_supercat"
            joinpath(jukebox_prefix, "RATTER", "PhysData", "NP_sorted", "UberPhys", ratname, recording_id, "supercat_A324_2023_07_29_g0")
        else
            joinpath(jukebox_prefix, "RATTER", "PhysData", "NP_sorted", "UberPhys", ratname, recording_id * "_g0")
        end
    end
    if !isdir(folderpath)
        error("\"%s\" is not a valid directory.", folderpath)
    end
    list = filter(x -> occursin(ratname, x) && isdir(joinpath(folderpath, x)), readdir(folderpath))
    filepaths = String[]
    for subdir in list
        subfolder = joinpath(folderpath, subdir)
        sublist = filter(x -> occursin("spikesort", x) && isdir(joinpath(subfolder, x)), readdir(subfolder))
        these_paths = String[]
        for spikesort_dir in sublist
            spikesort_path = joinpath(subfolder, spikesort_dir)
            cells_files = glob("*Cells.mat", spikesort_path)
            append!(these_paths, cells_files)
        end
        if !isempty(these_paths)
            if duplicate_resolution_mode == "return_most_recent"
                dates = [stat(f).mtime for f in these_paths]
                most_recent_idx = findmax(dates)[2]
                push!(filepaths, these_paths[most_recent_idx])
            elseif duplicate_resolution_mode == "return_all"
                append!(filepaths, these_paths)
            else
                error("Unknown duplicate_resolution_mode: %s", duplicate_resolution_mode)
            end
        end
    end
    return filepaths
end


# Helper: ReadMeta (Julia version)
function ReadMeta(meta_path::String)
    meta = Dict{String, String}()
    open(meta_path, "r") do io
        for line in eachline(io)
            if occursin("=", line)
                k, v = split(line, "=", limit=2)
                k = strip(replace(k, "~" => ""))
                v = strip(v)
                meta[k] = v
            end
        end
    end
    return meta
end

# Helper: list_files_by_pattern
