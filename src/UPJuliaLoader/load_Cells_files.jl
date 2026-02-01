using MAT

"""
    load_Cells_files(recording_id; duplicate_resolution_mode="return_most_recent", jukebox_prefix="", patch=true)

Return an array of structs containing each `Cells.mat` file associated with a recording session.

Arguments:
- recording_id: String uniquely identifying a recording session
- duplicate_resolution_mode: What to return when there are multiple Cells files ('return_most_recent' or 'return_all')
- jukebox_prefix: Path to Brody share on jukebox/cup
- patch: Whether to update the trials structure to match the latest code parsing

Returns:
- Cells: Array of structs containing the set of Cells.mat files
"""
function load_Cells_files(recording_id::String;
    duplicate_resolution_mode::String="return_most_recent",
    jukebox_prefix::String="",
    patch::Bool=true)
    # Placeholder for locating files and loading trials
    filepaths = isempty(jukebox_prefix) ?
        locate_Cells_files(recording_id; duplicate_resolution_mode=duplicate_resolution_mode) :
        locate_Cells_files(recording_id; duplicate_resolution_mode=duplicate_resolution_mode, jukebox_prefix=jukebox_prefix)
    Trials = isempty(jukebox_prefix) ?
        load_trials(recording_id) :
        load_trials(recording_id, jukebox_prefix)
    Cells = Vector{Any}(undef, length(filepaths))
    for (i, fp) in enumerate(filepaths)
        println("Loading $fp.")
            Cells[i] = matread(fp) # Use MAT.jl to load .mat file

        # Fix probe_serial if it is a Float64 in scientific notation
        if haskey(Cells[i], "probe_serial") && isa(Cells[i]["probe_serial"], Float64)
            Cells[i]["probe_serial"] = round(Int, Cells[i]["probe_serial"]) #string(round(Int, Cells[i]["probe_serial"]))
        end
        if haskey(Cells[i], "rec") && haskey(Cells[i]["rec"], "ap_meta") && haskey(Cells[i]["rec"]["ap_meta"], "imDatPrb_sn")
                Cells[i]["rec"]["ap_meta"]["imDatPrb_sn"] = round(Int, Cells[i]["rec"]["ap_meta"]["imDatPrb_sn"])
        end
        

        Cells[i] = import_implant_table_to_Cells(Cells[i])
        if !haskey(Cells[i], "Trials") && isempty(jukebox_prefix)
            Cells[i]["Trials"] = Trials
        end
        Cells[i] = add_first_click_state(Cells[i])
    end
    if patch
        for (i, fp) in enumerate(filepaths)
            these_trials = isa(Trials, Vector) ? Trials[i] : Trials
            if isa(these_trials, Dict) && haskey(these_trials, "Trials")
                these_trials = these_trials["Trials"]
            end
            if haskey(Cells[i], "Trials")
                check_agreement_flag = get(Cells[i]["Trials"], :sessid, [0])[1] == 941681 ? false : true
                Cells[i]["Trials"] = patch_trials(Cells[i]["Trials"]; newTrials=these_trials, check_flag=check_agreement_flag)
            else
                Cells[i]["Trials"] = these_trials
            end
        end
    end
    return Cells
end


