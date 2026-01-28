"""
    PB_align_pd_peh(pd, peh)

Aligns the fields of pd and peh to have the same length and removes certain fields if they are row vectors.
Returns: pd_aligned, peh_aligned
"""
function PB_align_pd_peh(pd::Dict, peh)
    # Remove 'leftwatertime' and 'rightwatertime' if they are row vectors
    if haskey(pd, :leftwatertime) && ndims(pd[:leftwatertime]) == 2 && size(pd[:leftwatertime], 1) == 1
        delete!(pd, :leftwatertime)
    end
    if haskey(pd, :rightwatertime) && ndims(pd[:rightwatertime]) == 2 && size(pd[:rightwatertime], 1) == 1
        delete!(pd, :rightwatertime)
    end
    min_num_pd = [length(v) for v in values(pd)]
    if length(unique(min_num_pd)) != 1
        @warn "Fields of PD have different number of elements. You should inspect manually."
    end
    min_num_pd = min_num_pd[1]
    min_num = min(min_num_pd, length(peh))
    pd_aligned = Dict(k => v[1:min_num] for (k, v) in pd)
    peh_aligned = peh[1:min_num]
    return pd_aligned, peh_aligned
end
