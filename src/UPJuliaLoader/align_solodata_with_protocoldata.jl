"""
    align_solodata_with_protocoldata(S, PD, PEH)

Aligns solodata (S) with protocol data (PD) and parsed event history (PEH).
Returns possibly trimmed S, PD, and PEH.
"""
function align_solodata_with_protocoldata(S, PD, PEH)
    S_gammas = vcat(S["saved_history"]["PBupsSection_ThisGamma"]...)
    PD_gammas = [x.gamma for x in PD["bupsdata"]]
    keep = trues(length(S_gammas))
    keep[end] = false
    if length(S_gammas) == length(PD_gammas)
        PD = keep_solodata_trials(PD, keep, 0)
        PEH = PEH[keep]
        PD_gammas = [x.gamma for x in PD["bupsdata"]]
    elseif length(S_gammas) - length(PD_gammas) == 2
        S["saved_history"] = keep_solodata_trials(S["saved_history"], keep, 0)
        S_gammas = vcat(S["saved_history"]["PBupsSection_ThisGamma"]...)
        keep = keep[2:end]
    end
    if !all(PD_gammas .== S_gammas[1:end-1])
        error("more sophisticated alignment needed")
    end
    S["saved_history"] = keep_solodata_trials(S["saved_history"], keep, 1)
    if haskey(S["saved_history"], "AdLibGUISection_left_volume")
        S["saved_history"]["AdLibGUISection_left_volume"] = S["saved_history"]["AdLibGUISection_left_volume"][2:end, :]
        S["saved_history"]["AdLibGUISection_right_volume"] = S["saved_history"]["AdLibGUISection_right_volume"][2:end, :]
    end
    return S, PD, PEH
end

function keep_solodata_trials(S, keep, spare_volume)
    fields = collect(keys(S))
    if spare_volume == 1
        fields = setdiff(fields, ["AdLibGUISection_right_volume", "AdLibGUISection_left_volume"])
    end
    for f in fields
        d = size(S[f], 1)
        if d == length(keep)
            S[f] = S[f][keep, :]
        elseif f == "SidesSection_ThisSound"
            error("This field should be the right size so sth has gone wrong.")
        end
    end
    return S
end
