"""
    import_implant_table_to_Cells(Cells)

Import anatomical data into a Cells dictionary from a .csv file at location "log_path".
The .csv file must have the following fields:
- hemisphere, serial, insertion_depth_mm, coronal_angle_deg, sagittal_angle_deg

Returns:
- Cells: updated dictionary with anatomical data
"""
function import_implant_table_to_Cells(Cells::Dict)
    # log = table2struct(uberphys.get_implant_table());
    log = get_implant_table()  # Returns a DataFrame

    probe_serial = haskey(Cells, "probe_serial") ? Cells["probe_serial"] :
        (haskey(Cells, "rec") ? Cells["rec"]["ap_meta"]["imDatPrb_sn"] :
        (haskey(Cells, "ap_meta") ? Cells["ap_meta"]["imDatPrb_sn"] : nothing))
    if probe_serial === nothing
        @warn "Could not determine probe_serial."
        return Cells
    end
    rat_val = haskey(Cells, "rec") ? Cells["rec"]["rat"] : unique(string(Cells["rat"]))
        # Convert probe_serial to string integer if needed
        if isa(probe_serial, Float64)
            probe_serial_str = string(Int(round(probe_serial)))
        else
            probe_serial_str = string(probe_serial)
        end
        log_serial_strs = [isa(s, Float64) ? string(Int(round(s))) : string(s) for s in log.serial]
        log_rat_strs = [string(r) for r in log.rat]
        serial_match_idx = [s == probe_serial_str for s in log_serial_strs]
        rat_match_idx = [r == rat_val for r in log_rat_strs]
        match_idx = [s && r for (s, r) in zip(serial_match_idx, rat_match_idx)]
    nmatch = count(identity, match_idx)
    if nmatch == 0
        @warn "Could not find a penetration matching the probe serial number and rat for this session."
        return Cells
    elseif nmatch == 1
        idx = findfirst(match_idx)
        Cells["penetration"] = Dict(
            "hemisphere" => log.hemisphere[idx],
            "serial" => log.serial[idx],
            "insertion_depth_mm" => log.insertion_depth_mm[idx],
            "coronal_angle_deg" => log.coronal_angle_deg[idx],
            "sagittal_angle_deg" => log.sagittal_angle_deg[idx],
            "ML_mm" => log.ML_mm[idx],
            "AP_mm" => log.AP_mm[idx]
        )
    elseif nmatch == 2
        error("Penetrations log has two entries with the same rat and probe serial!")
    end
    if haskey(Cells, "penetration")
        Cells["hemisphere"] = Cells["penetration"]["hemisphere"]
        Cells["probe_serial"] = Cells["penetration"]["serial"]
        if !haskey(Cells, "distance_from_tip")
            if haskey(Cells, "recording_site")
                dist_um = [209 + i * 20 for i in 0:191 for _ in 1:2]
                dist_um = dist_um[Cells["recording_site"]]
                dist_um = dist_um .+ Cells["bank"] * 20 * 192
                Cells["distance_from_tip"] = dist_um ./ 1000
                if !haskey(Cells, "electrode")
                    Cells["electrode"] = Cells["recording_site"] .+ 384 * Cells["bank"]
                end
            elseif haskey(Cells, "electrode")
                dist_um = [209 + i * 20 for i in 0:960 for _ in 1:2]
                dist_um = dist_um[Cells["electrode"]]
                Cells["distance_from_tip"] = dist_um ./ 1000
            else
                error("No recording_site or electrode field found.")
            end
        end
        depth_of_electrode = Cells["penetration"]["insertion_depth_mm"] .- Cells["distance_from_tip"]
        # Broadcast dual_angle_geometries over each depth_of_electrode
        coronal = Cells["penetration"]["coronal_angle_deg"]
        sagittal = Cells["penetration"]["sagittal_angle_deg"]
        tip_coords_list = [dual_angle_geometries(coronal, sagittal, d)[3] for d in depth_of_electrode]
        Cells["ML"] = [tc[:ML] + Cells["penetration"]["ML_mm"] for tc in tip_coords_list]
        Cells["AP"] = [tc[:AP] + Cells["penetration"]["AP_mm"] for tc in tip_coords_list]
        Cells["DV"] = [tc[:DV] for tc in tip_coords_list]
    end
    try
        mes = Cells["waveform"]["max_energy_site"]
        if isa(mes, AbstractArray)
            max_energy_site = Int(mes[1])
        else
            max_energy_site = Int(mes)
        end
        chan_idx = Int(Cells["chanMap"]["chanMap"][max_energy_site])
        Cells["electrode"] = Cells["rec"]["ap_meta"]["electrode"][chan_idx] + 1
    catch
        # skip if not present
    end
    if !haskey(Cells, "shank")
        mes = Cells["waveform"]["max_energy_site"]
        if isa(mes, AbstractArray)
            max_energy_site = Int(mes[1])
        else
            max_energy_site = Int(mes)
        end
        Cells["shank"] = Cells["chanMap"]["shankInd"][max_energy_site]
    end
    if length(unique(Cells["shank"])) > 1
        Cells["region"] = lookup_fourshank_brainregion(Cells, Cells["electrode"], Cells["rec"]["ap_meta"]["imDatPrb_sn"])
    else
        Cells["region"] = lookup_brainregion(Cells["electrode"], Cells["rec"]["ap_meta"]["imDatPrb_sn"])
    end
    return Cells
end


