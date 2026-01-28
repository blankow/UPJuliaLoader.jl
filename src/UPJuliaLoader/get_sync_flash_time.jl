"""
    get_sync_flash_time(PEH)

Return a vector of the time in each trial at the middle of the sync flash.
"""
function get_sync_flash_time(PEH)
    if haskey(PEH[1][:states], :sync_flash)
        t = [x[:states][:sync_flash][1] for x in PEH]
    else
        @warn "Setting sync flash time to NaN because this field does not exist. Probably an older session."
        t = fill(NaN, length(PEH))
    end
    return t
end
