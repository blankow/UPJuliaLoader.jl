"""
    patch_trials(Trials, newTrials=nothing, check_flag=true)

Return a Trials structure updated to reflect latest changes to code parsing the protocol data.
Trial indices will be the same, as determined by matching trialnumindicator state times.
"""
function patch_trials(Trials::Dict; newTrials=nothing, check_flag=true)
    if newTrials === nothing
        newTrials = PB_process_data(Trials["rat"][1], Trials["sess_date"][1]; limit_to_log=false, sessids=Trials["sessid"][1])
    end
    tnts_new = round.(newTrials["stateTimes"]["sending_trialnum"], digits=3)
    tnts_old = round.(Trials["stateTimes"]["sending_trialnum"], digits=3)
    idx1 = vec(.!in.(tnts_new, Ref(tnts_old)))
    newTrials = remove_trials(newTrials, idx1)
    if check_flag
        check_agreement(Trials, newTrials)
    end
    Trials = newTrials
    idx2 = .!in.(tnts_old, Ref(tnts_new))
    if any(idx2)
        error("Some trials in Cells files could not be matched to a trial in the protocol data.")
    end
    return Trials
end

function check_agreement(old::Dict, new::Dict)
    fields = union(collect(keys(new)), collect(keys(new["stateTimes"])))
    fields = filter(f -> f != "stateTimes", fields)
    for field in fields
        match = trues(1)
        if haskey(old, field)
            new_val = new[field]
            old_val = old[field]
            if length(old_val) != length(new_val)
                if field == "trial_type"
                    @warn "old and new trials have different sizes for field $field."
                    match = trues(1)
                else
                    error("old and new trials have different sizes for field $field.")
                end
            else
                if (isa(old_val, AbstractArray) && isa(new_val, AbstractArray))
                    match = [isequal(old_val[i], new_val[i]) for i in 1:length(new_val)]
                else
                    match = [isequal(old_val, new_val)]
                end
            end
        elseif haskey(old["stateTimes"], field)
            new_val = new["stateTimes"][field]
            old_val = old["stateTimes"][field]
            if length(old_val) != length(new_val)
                error("old and new trials have different sizes for field $field.")
            else
                if (isa(old_val, AbstractArray) && isa(new_val, AbstractArray))
                    match = [isequal(old_val[i], new_val[i]) for i in 1:length(new_val)]
                else
                    match = [isequal(old_val, new_val)]
                end
            end
        elseif haskey(new, field) || haskey(new["stateTimes"], field)
            # warning("$field is not a field of old Trials or stateTimes.")
            match = trues(1)
        else
            error("$field is not a field of new or old Trials or stateTimes.")
        end
        m = mean(match)
        if m < 0.8
            @warn "$field field in Cells file only agrees on $(round(Int, 100*m))% of trials with the latest code. This may require further inspection."
        elseif m < 1
            @info "$field field in Cells file agrees on $(round(Int, 100*m))% of trials with the latest code."
        end
    end
end


