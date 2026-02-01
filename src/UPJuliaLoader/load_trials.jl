using MAT
using Dates
using Glob

"""
    load_trials(recording_id; jukebox_prefix="")

Get a Trials structure associated with UberPhys session given by `recording_id`.
Optionally specify your local path to jukebox/cup if it cannot be guessed.

Returns:
- Trials: Array or Dict containing the set of Trials loaded or built
"""
function load_trials(recording_id::String; jukebox_prefix::String="")
    jukebox_prefix = get_jukebox_prefix(jukebox_prefix)
    println("Loading Trial structure.")
    # try
    #     # Placeholder for bdata connection and PB_process_data logic
    #     # Replace with actual implementation if available
    #     rat = extract_rat_from_path(recording_id)
    #     sess_date = extract_sessiondate_from_path(recording_id)
    #     sessid = resolve_mult_sess_per_day([rat], [sess_date]; multi_sess_rule="ask")
    #     Trials = PB_process_data([rat]; dates=[sess_date], limit_to_log=false, sessids=sessid, jukebox_prefix=jukebox_prefix)
    #     println("Successfully built new Trial structure from raw protocol data for sessid $sessid.")
    #     return Trials
    # catch e
    #     @warn "Could not build new Trial structure from raw protocol data. Looking instead on jukebox for newer Trials.mat file." exception=(e, catch_backtrace())
        cells_path = locate_Cells_files(recording_id; duplicate_resolution_mode="return_most_recent", jukebox_prefix=jukebox_prefix)
        Trials = Any[]
        for cp in cells_path
            push!(Trials, get_trials_for_spike_sort_run(dirname(cp)))
        end
        return Trials
    # end
end

function extract_rat_from_path(path::String)
    m = match(r"([A-Z][0-9][0-9][0-9])", path)
    if m === nothing
        @warn "Could not extract rat name from path: $path"
        return ""
    else
        return m.captures[1]
    end
end

function extract_sessiondate_from_path(path::String)
    m = match(r"(20[0-9][0-9][_-][0-9][0-9][_-][0-9][0-9])", path)
    if m === nothing
        @warn "Could not extract session date from path: $path"
        return ""
    else
        sessiondate = m.captures[1]
        if occursin("_", sessiondate)
            dt = Date(sessiondate, "yyyy_mm_dd")
        else
            dt = Date(sessiondate, "yyyy-mm-dd")
        end
        return Dates.format(dt, "yyyy-mm-dd")
    end
end

function get_trials_for_spike_sort_run(spike_sort_run::String)
    trials_path, date = list_files_by_pattern(dirname(spike_sort_run), "*Trials.mat")
    if length(trials_path) == 1
        return matread(trials_path[1])
    elseif length(trials_path) > 1
        maxi = findmax(date)[2]
        println("more than one putative trial.mat file in spike sorting run $spike_sort_run. Loaded most recent.")
        return matread(trials_path[maxi])
    else
        return Dict()
    end
end

function list_files_by_pattern(path::String, pattern::String)
    files = glob(pattern, path)
    if isempty(files)
        return String[], Date[], Int[]
    else
        files = filter(f -> isfile(f), files)
        dates = [unix2datetime(stat(f).mtime) for f in files]
        bytes = [stat(f).size for f in files]
        return files, dates, bytes
    end
end


