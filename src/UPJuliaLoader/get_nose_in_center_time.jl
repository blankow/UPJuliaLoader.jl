"""
    get_nose_in_center_time(sessid)

Return the required fixation time in each trial for a given session.

Arguments:
    sessid: Session ID (or session struct/dict)

Returns:
    t: Vector of required fixation times in each trial
"""
function get_nose_in_center_time(sessid)
    if !(sessid isa Dict)
        S = load_saved_data_of_session(sessid)
    else
        S = sessid
    end
    t = S["saved_history"]["StimulusSection_nose_in_center"]
    t = collect(t)  # ensure it's a standard Julia array
    return t
end

# Note: load_saved_data_of_session(sessid) must be implemented elsewhere in Julia codebase.
