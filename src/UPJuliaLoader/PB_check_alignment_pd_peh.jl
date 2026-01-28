"""
    PB_check_alignment_pd_peh(RawData)

Checks alignment between protocol data (PD) and parsed event history (PEH) in RawData.
Throws an error if alignment fails.
"""
function PB_check_alignment_pd_peh(RawData)
    n_sess = length(RawData[:pd])
    for s in 1:n_sess
        PEH = RawData[:peh][s]
        PD = RawData[:pd][s]
        peh_hit = [!isempty(x[:waves][:hitstatetimer]) for x in PEH]
        if haskey(PD, :leftwatertime) && haskey(PD, :rightwatertime)
            pd_hit = .!isnan.(PD[:leftwatertime]) .| .!isnan.(PD[:rightwatertime])
        else
            pd_hit = PD[:hits] .== 1
        end
        pd_hit = pd_hit[1:length(peh_hit)]
        if any(peh_hit .!= pd_hit)
            has_rw = [haskey(x[:waves], :rewarded_wave) for x in PEH]
            for i in 1:length(PEH)
                if !has_rw[i]
                    PEH[i][:waves][:rewarded_wave] = []
                end
            end
            peh_hit = [!isempty(x[:waves][:rewarded_wave]) || !isempty(x[:waves][:hitstatetimer]) for x in PEH]
            if any(peh_hit .!= pd_hit)
                error("Protocol data and parsed event history don't align for %s on %s.", RawData[:ratname][s], RawData[:sessiondate][s])
            end
        end
        # Additional checks (commented out in MATLAB)
        # peh_viol = [!isempty(x[:states][:violation_state]) for x in PEH]
        # pd_viol = PD[:violations]
        # @assert all(peh_viol .== pd_viol) "Protocol data and parsed event history don't align."
        # peh_sound_dur = [isempty(x[:waves][:sound_on]) ? NaN : (maximum(x[:waves][:sound_on]) - minimum(x[:waves][:sound_on])) for x in PEH]
        # dur_diff = abs.(peh_sound_dur .- PD[:samples])
        # dur_diff = dur_diff[.!isnan.(dur_diff)]
        # dur_diff[Bool.(pd_viol)] .= 0
        # @assert maximum(dur_diff) < 0.001 "Protocol data and parsed event history don't align."
    end
end
