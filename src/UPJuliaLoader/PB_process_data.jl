"""
    PB_process_data(rats; dates=nothing, multi_sess_rule="ask", limit_to_log=false, sessids=nothing, min_trials=1, tnt_range=(0, Inf), jukebox_prefix="")

Wrapper for processing behavioral and electrophysiological data.
Returns: Trials, Sessions, (optionally other outputs)
"""
function PB_process_data(rats;
    dates=nothing,
    multi_sess_rule="ask",
    limit_to_log=false,
    sessids=nothing,
    min_trials=1,
    tnt_range=(0, Inf),
    jukebox_prefix=""
)
    # Placeholder for bdata connection
    bdata_status()

    # Set constants (PB_set_constants)
    # ...

    rats = collect(String.(rats))
    if sessids === nothing || isempty(sessids)
        if dates !== nothing && !isempty(dates)
            try
                dates = DateTime.(dates)
            catch
                dates = DateTime.(dates, dateformat"yyyy_mm_dd")
            end
            if limit_to_log
                Log = PB_import_opto_ephys_log(rats)
                sessids = Int[]
                for r in rats
                    append!(sessids, Log[r][:sessid][in.(Log[r][:Date], Ref(dates))])
                end
            else
                sessids = resolve_mult_sess_per_day(rats, dates; multi_sess_rule=multi_sess_rule)
            end
        else
            if limit_to_log
                Log = PB_import_opto_ephys_log(rats)
                sessids = Int[]
                for r in rats
                    append!(sessids, Log[r][:sessid])
                end
            end
        end
    end

    RawData = get_sessdata(sessids)
    if isempty(RawData[:sessiondate])
        error("All sessions have been removed. Did you fail to log the session you want to analyze?")
    end

    if limit_to_log
        for sessid in RawData[:sessid]
            for r in rats
                if sessid in Log[r][:sessid]
                    RawData[:ratname][RawData[:sessid] .== sessid] .= r
                end
            end
        end
    end

    # Check that peh and pd are aligned
    for i in 1:length(RawData[:pd])
        if !isempty(RawData[:pd][i][:hits])
            RawData[:peh][i] = correct_nan_pokes(RawData[:peh][i])
            RawData[:pd][i], RawData[:peh][i] = PB_align_pd_peh(RawData[:pd][i], RawData[:peh][i])
        end
    end
    PB_check_alignment_pd_peh(RawData)
    for s in 1:length(RawData[:sessid])
        RawData[:pd][s], RawData[:peh][s] = PB_align_stimdata(RawData[:pd][s], RawData[:peh][s])
    end

    # Remove trials outside of desired trialnumtime range (only for single sessions)
    if length(RawData[:sessid]) == 1 && !isempty(RawData[:peh][1]) && haskey(RawData[:peh][1][1][:states], :sending_trialnum)
        good_trials = trues(length(RawData[:peh][1]))
        trial_num_times = [x[:states][:sending_trialnum][1] for x in RawData[:peh][1]]
        good_trials = good_trials .& (trial_num_times .>= tnt_range[1]) .& (trial_num_times .<= tnt_range[2])
        RawData[:peh][1] = RawData[:peh][1][good_trials]
        fields = keys(RawData[:pd][1])
        for f in fields
            try
                RawData[:pd][1][f] = RawData[:pd][1][f][good_trials]
            catch e
                if f == :rightwatertime || f == :leftwatertime
                    # skip
                else
                    rethrow(e)
                end
            end
        end
    end
    if length(RawData[:sessid]) == 1
        if length(RawData[:pd][1][:hits]) < min_trials
            error("Less than $min_trials trials.")
        end
    end

    # Set jukebox_prefix if needed
    if jukebox_prefix == ""
        if Sys.iswindows()
            jukebox_prefix = "X:"
        elseif Sys.isapple()
            jukebox_prefix = "/Volumes/brody"
        else
            jukebox_prefix = "/jukebox/brody"
        end
        if !isdir(jukebox_prefix)
            error("Attempt at finding jukebox (guessed \"%s\") failed.", jukebox_prefix)
        end
    elseif !isdir(jukebox_prefix)
        error("%s is not a valid directory.", jukebox_prefix)
    end

    sessids = RawData[:sessid]
    S = Any[]
    for i in 1:length(RawData[:sessid])
        push!(S, load_saved_data_of_session(sessids[i], jukebox_prefix))
    end
    for i in 1:length(RawData[:sessid])
        S[i], RawData[:pd][i], RawData[:peh][i] = align_solodata_with_protocoldata(S[i], RawData[:pd][i], RawData[:peh][i])
    end

    stateTimes = PB_make_StateTimes(RawData, S)
    Sessions = PB_make_Sessions(RawData, S, stateTimes)
    Sessions = PB_sort_stimPeriods(Sessions)
    Trials = PB_make_Trials(Sessions)
    return Trials, Sessions
end


