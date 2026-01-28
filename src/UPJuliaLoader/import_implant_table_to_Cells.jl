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
    log = get_implant_table()  # Should return a Vector of Dicts or DataFrame

    probe_serial = haskey(Cells, :probe_serial) ? Cells[:probe_serial] :
        (haskey(Cells, :rec) ? Cells[:rec][:ap_meta][:imDatPrb_sn] :
        (haskey(Cells, :ap_meta) ? Cells[:ap_meta][:imDatPrb_sn] : nothing))
    if probe_serial === nothing
        @warn "Could not determine probe_serial."
        return Cells
    end
    serial_match_idx = [string(row[:serial]) == string(probe_serial) for row in log]
    rat_val = haskey(Cells, :rec) ? Cells[:rec][:rat] : unique(string(Cells[:rat]))
    rat_match_idx = [string(row[:rat]) == string(rat_val) for row in log]
    match_idx = [s && r for (s, r) in zip(serial_match_idx, rat_match_idx)]
    nmatch = count(identity, match_idx)
    if nmatch == 0
        @warn "Could not find a penetration matching the probe serial number and rat for this session."
        return Cells
    elseif nmatch == 1
        Cells[:penetration] = log[findfirst(match_idx)]
    elseif nmatch == 2
        error("Penetrations log has two entries with the same rat and probe serial!")
    end
    if haskey(Cells, :penetration)
        Cells[:hemisphere] = Cells[:penetration][:hemisphere]
        Cells[:probe_serial] = Cells[:penetration][:serial]
        if !haskey(Cells, :distance_from_tip)
            if haskey(Cells, :recording_site)
                dist_um = [209 + i * 20 for i in 0:191 for _ in 1:2]
                dist_um = dist_um[Cells[:recording_site]]
                dist_um = dist_um .+ Cells[:bank] * 20 * 192
                Cells[:distance_from_tip] = dist_um ./ 1000
                if !haskey(Cells, :electrode)
                    Cells[:electrode] = Cells[:recording_site] .+ 384 * Cells[:bank]
                end
            elseif haskey(Cells, :electrode)
                dist_um = [209 + i * 20 for i in 0:960 for _ in 1:2]
                dist_um = dist_um[Cells[:electrode]]
                Cells[:distance_from_tip] = dist_um ./ 1000
            else
                error("No recording_site or electrode field found.")
            end
        end
        depth_of_electrode = Cells[:penetration][:insertion_depth_mm] - Cells[:distance_from_tip]
        _, _, tip_coords = dual_angle_geometries(Cells[:penetration][:coronal_angle_deg],
                                                 Cells[:penetration][:sagittal_angle_deg],
                                                 depth_of_electrode)
        Cells[:ML] = tip_coords[:ML] + Cells[:penetration][:ML_mm]
        Cells[:AP] = tip_coords[:AP] + Cells[:penetration][:AP_mm]
        Cells[:DV] = tip_coords[:DV]
    end
    try
        Cells[:electrode] = Cells[:rec][:ap_meta][:electrode][Cells[:chanMap][:chanMap][Cells[:waveform][:max_energy_site]]] + 1
    catch
        # skip if not present
    end
    if !haskey(Cells, :shank)
        Cells[:shank] = Cells[:chanMap][:shankInd][Cells[:waveform][:max_energy_site]]
    end
    if length(unique(Cells[:shank])) > 1
        Cells[:region] = lookup_fourshank_brainregion(Cells, Cells[:electrode], Cells[:rec][:ap_meta][:imDatPrb_sn])
    else
        Cells[:region] = lookup_brainregion(Cells[:electrode], Cells[:rec][:ap_meta][:imDatPrb_sn])
    end
    return Cells
end


