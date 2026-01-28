"""
    get_feedback_time(PEH)

Return the time in each trial when feedback is given, and the times when error, left_reward, and right_reward states begin.

Arguments:
    PEH: Array of Dicts, each representing a trial's parsed event history.

Returns:
    t_feedback: Vector of feedback times per trial
    t_error: Vector of error state times per trial
    t_left_reward: Vector of left reward state times per trial
    t_right_reward: Vector of right reward state times per trial
"""
function get_feedback_time(PEH)
    t_left_reward = [haskey(x[:states], :left_reward) ? x[:states][:left_reward] : [] for x in PEH]
    t_right_reward = [haskey(x[:states], :right_reward) ? x[:states][:right_reward] : [] for x in PEH]
    t_error = [haskey(x[:states], :error_state1) ? x[:states][:error_state1] : [] for x in PEH]

    t_left_reward = [isempty(x) ? NaN : minimum(x) for x in t_left_reward]
    t_right_reward = [isempty(x) ? NaN : minimum(x) for x in t_right_reward]
    t_error = [isempty(x) ? NaN : minimum(x) for x in t_error]

    # Stack the three feedback times for each trial
    tmat = hcat(t_left_reward, t_right_reward, t_error)
    n_feedback_per_trial = sum(.!isnan.(tmat), dims=2)
    @assert all(n_feedback_per_trial .<= 1) "More than one feedback event per trial detected!"
    t_feedback = mapslices(x -> minimum(x), tmat, dims=2)[:]

    return t_feedback, t_error, t_left_reward, t_right_reward
end
