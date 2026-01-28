"""
    PB_make_StateTimes(RawData, S)

Make a structure containing the times of important trial events.
Returns: StateTimes (Dict)
"""
function PB_make_StateTimes(RawData, S)
    StateTimes = Dict{Symbol, Any}()
    for s in 1:length(RawData[:sessid])
        PD = RawData[:pd][s]
        if isempty(PD[:hits])
            continue
        end
        PEH = correct_nan_pokes(RawData[:peh][s])
        ntrials = length(PEH)
        StateTimes[:iti] = getindex!(StateTimes, :iti, Vector{Any}(undef, length(RawData[:sessid])))
        StateTimes[:sending_trialnum] = getindex!(StateTimes, :sending_trialnum, Vector{Any}(undef, length(RawData[:sessid])))
        StateTimes[:sync_flash] = getindex!(StateTimes, :sync_flash, Vector{Any}(undef, length(RawData[:sessid])))
        StateTimes[:wait_for_cpoke] = getindex!(StateTimes, :wait_for_cpoke, Vector{Any}(undef, length(RawData[:sessid])))
        StateTimes[:cpoke_in] = getindex!(StateTimes, :cpoke_in, Vector{Any}(undef, length(RawData[:sessid])))
        StateTimes[:cpoke_req_end] = getindex!(StateTimes, :cpoke_req_end, Vector{Any}(undef, length(RawData[:sessid])))
        StateTimes[:break] = getindex!(StateTimes, :break, Vector{Any}(undef, length(RawData[:sessid])))
        StateTimes[:clicks_on] = getindex!(StateTimes, :clicks_on, Vector{Any}(undef, length(RawData[:sessid])))
        StateTimes[:clicks_off] = getindex!(StateTimes, :clicks_off, Vector{Any}(undef, length(RawData[:sessid])))
        StateTimes[:wait_for_spoke] = getindex!(StateTimes, :wait_for_spoke, Vector{Any}(undef, length(RawData[:sessid])))
        StateTimes[:feedback] = getindex!(StateTimes, :feedback, Vector{Any}(undef, length(RawData[:sessid])))
        StateTimes[:error] = getindex!(StateTimes, :error, Vector{Any}(undef, length(RawData[:sessid])))
        StateTimes[:left_reward] = getindex!(StateTimes, :left_reward, Vector{Any}(undef, length(RawData[:sessid])))
        StateTimes[:right_reward] = getindex!(StateTimes, :right_reward, Vector{Any}(undef, length(RawData[:sessid])))
        StateTimes[:spoke] = getindex!(StateTimes, :spoke, Vector{Any}(undef, length(RawData[:sessid])))
        StateTimes[:change_of_mind] = getindex!(StateTimes, :change_of_mind, Vector{Any}(undef, length(RawData[:sessid])))
        StateTimes[:cpoke_out] = getindex!(StateTimes, :cpoke_out, Vector{Any}(undef, length(RawData[:sessid])))
        StateTimes[:cleaned_up] = getindex!(StateTimes, :cleaned_up, Vector{Any}(undef, length(RawData[:sessid])))
        StateTimes[:laser_on] = getindex!(StateTimes, :laser_on, Vector{Any}(undef, length(RawData[:sessid])))
        StateTimes[:laser_off] = getindex!(StateTimes, :laser_off, Vector{Any}(undef, length(RawData[:sessid])))
        StateTimes[:laser_pulses] = getindex!(StateTimes, :laser_pulses, Vector{Any}(undef, length(RawData[:sessid])))
        StateTimes[:iti][s] = [x[:iti][1] for x in getfield.(PEH, :states)]
        StateTimes[:sending_trialnum][s] = get_sending_trialnum_time(PEH)
        StateTimes[:sync_flash][s] = get_sync_flash_time(PEH)
        StateTimes[:wait_for_cpoke][s] = get_wait_for_cpoke_time(PEH)
        StateTimes[:cpoke_in][s] = get_cpoke_in_time(PEH)
        nose_in_center_s = get_nose_in_center_time(S[s])
        StateTimes[:cpoke_req_end][s] = StateTimes[:cpoke_in][s] .+ nose_in_center_s
        StateTimes[:break][s] = get_violation_time(PEH)
        StateTimes[:clicks_on][s] = get_clicks_on_time(PEH)
        StateTimes[:clicks_off][s] = get_clicks_off_time(PEH)
        StateTimes[:wait_for_spoke][s] = get_wait_for_spoke_time(PEH)
        StateTimes[:feedback][s], StateTimes[:error][s], StateTimes[:left_reward][s], StateTimes[:right_reward][s] = get_feedback_time(PEH)
        StateTimes[:spoke][s], StateTimes[:change_of_mind][s] = get_spoke_time(PEH, PD, StateTimes[:cpoke_req_end][s])
        StateTimes[:cpoke_out][s] = get_cpoke_out_time(PEH, PD, StateTimes[:spoke][s])
        StateTimes[:cleaned_up][s] = fill(NaN, ntrials)
        for t in 1:ntrials
            if !isempty(PEH[t][:states][:clean_up_state])
                StateTimes[:cleaned_up][s][t] = PEH[t][:states][:clean_up_state][1]
            end
        end
        # ****** laser ******
        StateTimes[:laser_on][s] = fill(NaN, ntrials)
        StateTimes[:laser_off][s] = fill(NaN, ntrials)
        StateTimes[:laser_pulses][s] = Vector{Any}(undef, ntrials)
        for t in 1:ntrials
            waves = PEH[t][:waves]
            if haskey(waves, :laser_stim_on) && !isempty(waves[:laser_stim_on])
                if haskey(waves, :laser_stim_pulse) && !isempty(waves[:laser_stim_pulse])
                    StateTimes[:laser_pulses][s][t] = waves[:laser_stim_pulse]
                    pulse_on = waves[:laser_stim_pulse][:,1]
                    pulse_off = waves[:laser_stim_pulse][:,2]
                    StateTimes[:laser_on][s][t] = pulse_on[1]
                    StateTimes[:laser_off][s][t] = pulse_off[end]
                elseif haskey(PD[:stimdata][t], :analog_output)
                    if !isempty(waves[:laser_stim_on])
                        StateTimes[:laser_on][s][t] = waves[:laser_stim_on][1]
                        StateTimes[:laser_off][s][t] = waves[:laser_stim_on][2] - PD[:stimdata][t][:analog_output][:off_ramp_dur_s]
                        waveform_V = PD[:stimdata][t][:analog_output][:voltage]
                        waveform_V = vcat(0, waveform_V...)
                        # findpeaks logic needed here
                        vi_rising = findpeaks(waveform_V) .- 1
                        laser_pulses_on_s = vi_rising ./ 2000
                        laser_pulses_on_s = laser_pulses_on_s .+ StateTimes[:laser_on][s][t]
                        laser_pulses_off_s = laser_pulses_on_s .+ PD[:stimdata][t][:pulse] / 1000
                        StateTimes[:laser_pulses][s][t] = hcat(laser_pulses_on_s, laser_pulses_off_s)
                    else
                        is_incomplete = PD[:violations][t] || isempty(RawData[:peh][s][t][:pokes]["C"])
                        if !is_incomplete
                            error("no laser stim wave")
                        end
                    end
                else
                    if !isempty(waves[:laser_stim_on])
                        StateTimes[:laser_on][s][t] = waves[:laser_stim_on][1]
                        StateTimes[:laser_off][s][t] = waves[:laser_stim_on][2]
                    else
                        is_incomplete = PD[:violations][t] || isempty(RawData[:peh][s][t][:pokes]["C"])
                        if !is_incomplete
                            error("no laser stim wave")
                        end
                    end
                end
            end
        end
    end
    return StateTimes
end


