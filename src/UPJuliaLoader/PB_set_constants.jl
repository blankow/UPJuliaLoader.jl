"""
    PB_set_constants()

Loads the constants for analyses for Pbups.
Returns a dictionary of all constants.
"""
function PB_set_constants()
    # Experimenter names
    Experimenter = Dict(
        :T => "Thomas",
        :K => "Chuck",
        :X => "Diksha",
        :A => "Adrian"
    )

    # Colors
    kColor = Dict(
        :blue => [60, 80, 160] ./ 255,
        :oran => [220, 120, 30] ./ 255,
        :none => zeros(3),
        :isofluorane => [80, 140, 255] ./ 255,
        :control => [80, 140, 255] ./ 255,
        :saline => [30, 30, 200] ./ 255,
        :bilateral => [220, 120, 30] ./ 255,
        :right_hemi => [220, 30, 30] ./ 255,
        :left_hemi => [30, 180, 30] ./ 255,
        :laser => [0, 0, 1.0],
        :laser_on => [0, 168, 255] ./ 255,
        :laser_off => [0, 0, 0],
        :ctrl => [0, 0, 0]
    )
    kColor[:default] = vcat([
        [0,        0.447,        0.741],
        [0.85,     0.325,        0.098],
        [0.929,    0.694,        0.125],
        [0.494,    0.184,        0.556],
        [0.466,    0.674,        0.188],
        [0.301,    0.745,        0.933],
        [0.635,    0.078,        0.184]
    ]...,)
    kColor[:default] = repeat(kColor[:default], 10, 1)
    kColor[:L] = kColor[:default][1,:]
    kColor[:R] = kColor[:default][2,:]
    kColor[:B] = kColor[:default][3,:]
    kColor[:trubetskoy] = repeat([
        [230,  25,  75], [60, 180,  75], [255, 225,  25], [0, 130, 200],
        [245, 130,  48], [145,  30, 180], [70, 240, 240], [240,  50, 230],
        [210, 245,  60], [250, 190, 190], [0, 128, 128], [230, 190, 255],
        [170, 110,  40], [255, 250, 200], [128,   0,   0], [170, 255, 195],
        [128, 128,   0], [255, 215, 180], [0,   0, 128]
    ] ./ 255..., 10, 1)
    for (c, per) in enumerate([:two_s, :full, :fixation, :early, :late, :move])
        kColor[per] = kColor[:trubetskoy][c,:]
    end
    Color = kColor

    # Minimum injector length
    Min_injector_mm = Dict(:K214 => 1.5, :K215 => 1.5, :K216 => 2.0)

    # Excluded sessions
    Excluded_sessions = Dict(
        :K213 => ["2017-01-16", "2017-01-17", "2017-01-18", "2017-01-21", "2017-01-25"],
        :K214 => ["2017-01-16"],
        :K215 => ["2017-01-16"],
        :K216 => ["2017-01-16"]
    )

    # Brain area
    Brain_area = Dict(
        :A182 => Dict(:AL => "ADS", :AR => "ADS", :PL => "ADS", :PR => "ADS"),
        :A188 => "left PS",
        :A185 => "left ADS",
        :A183 => "left PS",
        :A226 => "left PS",
        :A211 => "right ADS",
        :A200 => "right ADS"
    )

    # kPETH
    kPETH = Dict()
    kPETH[:binS] = 0.001
    kPETH[:timeS] = Dict(
        :cpoke_in => collect(-1.5 + kPETH[:binS]:kPETH[:binS]:5),
        :iti => collect(-1.5 + kPETH[:binS]:kPETH[:binS]:3.5),
        :cpoke_out => collect(-3 + kPETH[:binS]:kPETH[:binS]:3),
        :clicks_on => collect(-1 + kPETH[:binS]:kPETH[:binS]:2),
        :wait_for_spoke => collect(-1 + kPETH[:binS]:kPETH[:binS]:1),
        :spoke => collect(-3 + kPETH[:binS]:kPETH[:binS]:3),
        :feedback => collect(-1 + kPETH[:binS]:kPETH[:binS]:2),
        :left_clicks => collect(-0.1 + kPETH[:binS]:kPETH[:binS]:1),
        :right_clicks => collect(-0.1 + kPETH[:binS]:kPETH[:binS]:1),
        :shuffled_left_clicks => collect(-0.1 + kPETH[:binS]:kPETH[:binS]:1),
        :shuffled_right_clicks => collect(-0.1 + kPETH[:binS]:kPETH[:binS]:1)
    )
    kPETH[:refEvents] = collect(keys(kPETH[:timeS]))
    kPETH[:stdS] = Dict(
        :cpoke_in => 0.05, :iti => 0.05, :cpoke_out => 0.05, :clicks_on => 0.014,
        :wait_for_spoke => 0.05, :spoke => 0.05, :feedback => 0.05,
        :left_clicks => 0.014, :right_clicks => 0.014,
        :shuffled_left_clicks => 0.014, :shuffled_right_clicks => 0.014
    )
    kPETH[:type] = Dict((e, "LGAUSS") for e in kPETH[:refEvents])
    kPETH[:timeLimS] = Dict()
    kPETH[:timeTickS] = Dict()
    for eve in kPETH[:refEvents]
        t_min = floor(minimum(kPETH[:timeS][eve])*2)/2
        t_max = ceil(maximum(kPETH[:timeS][eve])*2)/2
        kPETH[:timeLimS][eve] = [t_min, t_max]
        kPETH[:timeTickS][eve] = collect(t_min:0.5:t_max)
    end

    # kSpikeWindowS
    kSpikeWindowS = Dict()
    for eve in kPETH[:refEvents]
        kSpikeWindowS[eve] = [minimum(kPETH[:timeS][eve]) - 5*kPETH[:stdS][eve],
                              maximum(kPETH[:timeS][eve]) + 5*kPETH[:stdS][eve]]
    end

    # kCountingWindow
    kCountingWindow = Dict(
        :epoch => ["full", "early", "late", "move"],
        :time_s_from => [0.5, 0.5, 1.0, 1.5],
        :time_s_to => [1.5, 1.0, 1.5, 2.0],
        :reference_event => fill("cpoke_in", 4)
    )

    # kLightArtifact
    kLightArtifact = Dict(
        :K236 => false, :K238 => false, :T168 => false, :T181 => true,
        :T182 => true, :T183 => false, :T188 => false
    )

    # kStimPeriods
    kStimPeriods = Dict(
        :full => Dict(:triggerEvent => "cpoke_in", :latencyMS => 500, :durMS => 1000),
        :early => Dict(:triggerEvent => "cpoke_in", :latencyMS => 500, :durMS => 500),
        :late => Dict(:triggerEvent => "cpoke_in", :latencyMS => 1000, :durMS => 500),
        :move => Dict(:triggerEvent => "cpoke_in", :latencyMS => 1500, :durMS => 500),
        :two_s => Dict(:triggerEvent => "cpoke_in", :latencyMS => 0, :durMS => 2000),
        :fixation => Dict(:triggerEvent => "cpoke_in", :latencyMS => 0, :durMS => 500)
    )
    stim_periods = collect(keys(kStimPeriods))

    return Dict(
        :Experimenter => Experimenter,
        :kColor => kColor,
        :Color => Color,
        :Min_injector_mm => Min_injector_mm,
        :Excluded_sessions => Excluded_sessions,
        :Brain_area => Brain_area,
        :kPETH => kPETH,
        :kSpikeWindowS => kSpikeWindowS,
        :kCountingWindow => kCountingWindow,
        :kLightArtifact => kLightArtifact,
        :kStimPeriods => kStimPeriods,
        :stim_periods => stim_periods
    )
end
