"""
    PB_align_stimdata(PD, PEH)

Aligns stimulation data between PD and PEH. Returns possibly trimmed/adjusted PD and PEH.
"""
function PB_align_stimdata(PD::Dict, PEH)
    if !haskey(PD, :stimdata)
        return PD, PEH
    end
    pd_stim = [x[:ison] > 0 for x in PD[:stimdata]]
    peh_stim = [!isempty(x[:waves][:laser_stim_on]) for x in PEH]
    pd_stim = round.(Float64.(pd_stim))
    peh_stim = round.(Float64.(peh_stim))
    violated = Bool.(PD[:violations])
    no_cpoke = [isempty(x[:pokes]["C"]) for x in PEH]
    incomplete = violated .| no_cpoke
    pd_stim_compl = pd_stim[.!incomplete]
    peh_stim_compl = peh_stim[.!incomplete]
    if !all(pd_stim_compl .== peh_stim_compl)
        new_pd_stim = pd_stim[2:end]
        new_peh_stim = peh_stim[1:end-1]
        is_matching = new_pd_stim .== new_peh_stim
        is_matching = is_matching[.!incomplete[1:end-1]]
        if all(is_matching)
            # Known misalignment issue
            PD[:stimdata] = PD[:stimdata][2:end]
            for k in keys(PD)
                if length(PD[k]) == length(pd_stim)
                    PD[k] = PD[k][1:end-1]
                end
            end
            PEH = PEH[1:end-1]
        else
            @warn "Unknown misalignment problem between pd and peh."
        end
    end
    return PD, PEH
end
