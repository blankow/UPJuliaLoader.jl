"""
    dual_angle_geometries(coronal_angle, sagittal_angle, insertion_mm=1)

Calculate stereotaxic arm rotations and tip coordinates for dual-angle insertions.
Returns: horizontal_rotation, orthogonal_rotation, tip_coords (Dict with :AP, :ML, :DV)
"""
function dual_angle_geometries(coronal_angle::Real, sagittal_angle::Real, insertion_mm::Real=1)
    if abs(coronal_angle) >= 90 || abs(sagittal_angle) >= 90
        error("Angles must be between -90 and 90 degrees (exclusive).")
    end
    if !isfinite(insertion_mm)
        error("insertion_mm must be finite.")
    end
    tip_coords = Dict{Symbol, Float64}()
    tip_coords[:DV] = sqrt(insertion_mm^2 / (1 + tan(deg2rad(coronal_angle))^2 + tan(deg2rad(sagittal_angle))^2))
    if insertion_mm < 0
        @warn "Input has a negative insertion depth?"
        tip_coords[:DV] = -tip_coords[:DV]
    end
    tip_coords[:ML] = tan(deg2rad(coronal_angle)) * tip_coords[:DV]
    tip_coords[:AP] = tan(deg2rad(sagittal_angle)) * tip_coords[:DV]
    horizontal_rotation = -atan(tip_coords[:AP] / tip_coords[:ML]) * 180 / pi
    dorsal_face_diagonal = sqrt(tip_coords[:AP]^2 + tip_coords[:ML]^2)
    orthogonal_rotation = atan(dorsal_face_diagonal / tip_coords[:DV]) * 180 / pi
    return horizontal_rotation, orthogonal_rotation, tip_coords
end
