using DataFrames

"""
    lookup_brainregion(electrode, probeserial)

Look up the brain region for one or more electrodes on a probe.
Returns a vector of brain region strings.
"""
function lookup_brainregion(electrode, probeserial)
    # Validate input
    if any(electrode .<= 0) || any(electrode .!= round.(electrode))
        error("Electrode indices must be positive integers.")
    end
    probeserial_num = parse(Int, string(probeserial))
    T = get_brain_regions()
    T.serial = parse.(Int, string.(T.serial))
    brainregion = fill("", size(electrode))
    if !(probeserial_num in T.serial)
        @warn "Probe #$probeserial_num has not yet been documented in the table of brain regions"
    end
    T = T[T.serial .== probeserial_num, :]
    for i in 1:size(T, 1)
        indices = (electrode .>= T.min_electrode[i]) .& (electrode .<= T.max_electrode[i])
        brainregion[indices] .= T.region[i]
    end
    return brainregion
end

# # Helper stub
# function get_brain_regions()
#     # Should return a DataFrame with columns: serial, min_electrode, max_electrode, region
#     return DataFrame(serial=Int[], min_electrode=Int[], max_electrode=Int[], region=String[])
# end
