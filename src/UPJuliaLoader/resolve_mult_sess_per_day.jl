using Dates

"""
    resolve_mult_sess_per_day(rats, dates; multi_sess_rule="ask")

Checks for multiple sessions per day and resolves according to the rule:
- "ask": prompts user to select sessid
- "take first": takes the first session
- "take all": takes all sessions from the same day

Returns:
- selected_sessid: Vector of selected sessids
"""
function resolve_mult_sess_per_day(rats, dates; multi_sess_rule="ask")
    rats = collect(String.(rats))
    try
        dates = DateTime.(dates)
    catch
        dates = DateTime.(dates, dateformat"yyyy_mm_dd")
    end
    rats = collect(rats)
    dates = collect(dates)
    selected_sessid = Int[]
    for r in rats
        for d in dates
            date_str = Dates.format(d, "yyyy-mm-dd")
            # Placeholder: Replace with actual DB query
            sessid, starttime = bdata_query(r, date_str)
            if length(sessid) == 1
                push!(selected_sessid, sessid[1])
            elseif length(sessid) > 1
                if multi_sess_rule == "ask"
                    println("There are multiple sessids for rat $r on $date_str!")
                    println("sessid: ", sessid)
                    println("starttime: ", starttime)
                    input_sessid = parse(Int, readline(stdin, "Please type the sessid that you want to process: "))
                    if input_sessid in sessid
                        push!(selected_sessid, input_sessid)
                        println("Thanks, got it. The sessid is $input_sessid.")
                    else
                        println("You made a typo. Please try again.")
                        # Could loop, but for now just skip
                    end
                elseif multi_sess_rule == "take first"
                    starttime_dt = DateTime.(starttime, dateformat"HH:MM:SS")
                    idx = argmin(starttime_dt)
                    push!(selected_sessid, sessid[idx])
                elseif multi_sess_rule == "take all"
                    append!(selected_sessid, sessid)
                end
            end
        end
    end
    return selected_sessid
end


