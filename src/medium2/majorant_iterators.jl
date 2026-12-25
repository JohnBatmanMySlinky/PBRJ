struct HomogeneousMajorantIterator <: AbstractMajorantIterator
    seg::RayMajorantSegment

    function HomogeneousMajorantIterator(t_min::Float64, t_max::Float64, sigma_as::Spectrum)
        return new(
            RayMajorantSegment(t_min, t_max, sigma_as),
        )
    end
end

function Base.iterate(hmi::HomogeneousMajorantIterator, i::Int = 1)::Union{Nothing, Tuple{RayMajorantSegment, Int}}
    if i > 1
        return nothing
    end

    return hmi.seg, i + 1
end

struct MajorantGrid
    bounds::Bounds3
    voxels::Vector{Float64}
    res::Pnt3i

    # collect() so CxxWrap's StdVector (NanoVDB) becomes a plain Vector{Float64}
    MajorantGrid(bounds::Bounds3, voxels::AbstractVector, res::Pnt3i) = new(bounds, collect(Float64, voxels), res)
end

# Immutable (stack allocated): the per-step state (t_min, voxel, next_crossing_T)
# is threaded through Base.iterate's state argument instead of being mutated.
struct DDAMajorantIterator <: AbstractMajorantIterator
    sigma_t::Spectrum
    t_min::Float64
    t_max::Float64
    voxels::Vector{Float64}
    res::SVector{3, Int64}
    next_crossing_T::SVector{3, Float64}
    delta_T::SVector{3, Float64}
    step::SVector{3, Int64}
    voxel_limit::SVector{3, Int64}
    voxel::SVector{3, Int64}

    function DDAMajorantIterator(
        ray::AbstractRay,
        sigma_t::Spectrum,
        grid::MajorantGrid,
        t_min::Float64=typemax(Float64),
        t_max::Float64=-typemax(Float64)
    )
        diag = diagonal(grid.bounds)
        o = offset(grid.bounds, ray.origin)
        d = SVector(ray.direction.x / diag.x, ray.direction.y / diag.y, ray.direction.z / diag.z)
        res = SVector(grid.res.x, grid.res.y, grid.res.z)
        grid_intersect = SVector(o[1], o[2], o[3]) + t_min * d

        voxel = ntuple(Val(3)) do a
            clamp(unsafe_trunc(Int64, floor(grid_intersect[a] * res[a])), 0, res[a] - 1)
        end
        delta_T = ntuple(a -> 1.0 / (abs(d[a]) * res[a]), Val(3))
        step = ntuple(a -> d[a] >= 0 ? 1 : -1, Val(3))
        voxel_limit = ntuple(a -> d[a] >= 0 ? res[a] : -1, Val(3))
        next_crossing_T = ntuple(Val(3)) do a
            next_voxel_pos = Float64(d[a] >= 0 ? voxel[a] + 1 : voxel[a]) / res[a]
            t_min + (next_voxel_pos - grid_intersect[a]) / d[a]
        end

        return new(
            sigma_t,
            t_min, t_max,
            grid.voxels, res,
            SVector(next_crossing_T), SVector(delta_T),
            SVector(step), SVector(voxel_limit), SVector(voxel)
        )
    end
end

const DDAState = Tuple{Float64, SVector{3, Int64}, SVector{3, Float64}}

@inline function lookup(ddami::DDAMajorantIterator, v::SVector{3, Int64})::Float64
    @inbounds return ddami.voxels[v[1] + ddami.res[1] * (v[2] + ddami.res[2] * v[3]) + 1]
end

function voxel_bounds(res::Pnt3i, x::Int64, y::Int64, z::Int64)::Bounds3
    p0 = Pnt3(
        Float64(x) / res.x,
        Float64(y) / res.y,
        Float64(z) / res.z
    )
    p1 = Pnt3(
        Float64(x+1) / res.x,
        Float64(y+1) / res.y,
        Float64(z+1) / res.z
    )
    return Bounds3(p0, p1)
end

@inline Base.iterate(ddami::DDAMajorantIterator) = iterate(ddami, (ddami.t_min, ddami.voxel, ddami.next_crossing_T))

@inline function Base.iterate(ddami::DDAMajorantIterator, state::DDAState)::Union{Nothing, Tuple{RayMajorantSegment, DDAState}}
    t_min, voxel, next_crossing_T = state
    t_max = ddami.t_max
    if t_min >= t_max
        return nothing
    end

    bits = ((next_crossing_T[1] < next_crossing_T[2]) << 2) +
        ((next_crossing_T[1] < next_crossing_T[3]) << 1) +
        (next_crossing_T[2] < next_crossing_T[3])
    cmp_to_axis = (3, 2, 3, 2, 3, 3, 1, 1)
    @inbounds ax = cmp_to_axis[bits+1]
    t_cross = next_crossing_T[ax]
    t_voxel_exit = min(t_max, t_cross)

    sigma_maj = ddami.sigma_t * lookup(ddami, voxel)
    seg = RayMajorantSegment(t_min, t_voxel_exit, sigma_maj)

    new_t_min = t_voxel_exit
    if t_cross > t_max
        new_t_min = t_max
    end
    new_v = voxel[ax] + ddami.step[ax]
    if new_v == ddami.voxel_limit[ax]
        new_t_min = t_max
    end
    voxel = setindex(voxel, new_v, ax)
    next_crossing_T = setindex(next_crossing_T, t_cross + ddami.delta_T[ax], ax)

    return seg, (new_t_min, voxel, next_crossing_T)
end
