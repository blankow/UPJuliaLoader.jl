using NPZ
using DataFrames

"""
    lookup_fourshank_brainregion(Cells, electrode, probeserial)

Look up the brain region for one or more electrodes on a 4-shank probe.
Returns a vector of brain region strings.
"""
function lookup_fourshank_brainregion(Cells::Dict, electrode, probeserial)
    # Load probe info and region table
    # Assume Cells["mat_file_name"] exists
    fullpath = Cells["mat_file_name"]
    gpfs_path = dirname(fullpath)
    smb_path = gpfs_to_smb(gpfs_path)
    # Load numpy/tsv files
    SC_path = joinpath(smb_path, "spike_clusters.npy")
    ST_path = joinpath(smb_path, "spike_times.npy")
    CL_path = joinpath(smb_path, "cluster_KSLabel.tsv")
    temps_path = joinpath(smb_path, "templates.npy")
    CP_path = joinpath(smb_path, "channel_positions.npy")
    winv_path = joinpath(smb_path, "whitening_mat_inv.npy")
    spike_clusters = NPZ.npzread(SC_path) .+ 1
    # spike_times = NPZ.npzread(ST_path) ./ 30000.0  # Not used here
    # cluster_labels = CSV.read(CL_path, DataFrame, delim='\t')
    cluster_temps = NPZ.npzread(temps_path)
    cluster_winv = NPZ.npzread(winv_path)
    channel_pos = NPZ.npzread(CP_path)
    channel_electrode = Cells["rec"]["ap_meta"]["electrode"]
    # --- get unit to channel info ---
    yc = channel_pos[:,2]
    xc = channel_pos[:,1]
    spikepositions = templatePositions(cluster_temps, cluster_winv, yc, xc)
    xs = unique(xc)
    ys = [yc[xc .== x] for x in xs]
    n_spikes = size(spikepositions, 1)
    xpos = [findmin(abs.(spikepositions[i,1] .- xs))[2] for i in 1:n_spikes]
    ypos = [ys[xpos[i]][findmin(abs.(ys[xpos[i]] .- spikepositions[i,2]))[2]] for i in 1:n_spikes]
    chs = [findfirst((xc .== xs[xpos[i]]) .& (yc .== ypos[i])) for i in 1:n_spikes]
    spikechannels = chs
    # --- ---
    # --- Then grab probe info ---
    probeserial_num = parse(Int, string(probeserial))
    T = get_brain_regions()
    T.serial = parse.(Int, string.(T.serial))
    brainregion = fill("", length(electrode))
    if !(probeserial_num in T.serial)
        @warn "Probe #$probeserial_num has not yet been documented in the table of brain regions"
    end
    T = T[T.serial .== probeserial_num, :]
    T.shank = parse.(Int, string.(T.shank))
    unitshank = [Cells["chanMap"]["shankInd"][spikechannels[i]] for i in 1:length(spikechannels)]
    unitshank = unitshank[unique(spike_clusters)]
    shankvec = unique(T.shank)
    for shank in shankvec
        subT = T[T.shank .== shank, :]
        for region in 1:size(subT, 1)
            indices = (electrode .>= subT.min_electrode[region]) .&
                      (electrode .<= subT.max_electrode[region]) .&
                      (unitshank' .== (shank + 1))
            brainregion[indices] .= subT.region[region]
        end
    end
    return brainregion
end

# Helper functions (stubs)
function gpfs_to_smb(gpfs_path::String)
    gpfs_root = "/scratch/gpfs/BRODY"
    smb_root = "/Volumes/brody/RATTER/PhysData/NP_sorted"
    if startswith(gpfs_path, gpfs_root)
        return replace(gpfs_path, gpfs_root => smb_root)
    else
        error("Input path does not start with expected GPFS root.")
    end
end

function templatePositions(temps, winv, ycoords, xcoords)
    # Implement as needed, see MATLAB comments for details
    return zeros(size(temps,1), 2)
end

