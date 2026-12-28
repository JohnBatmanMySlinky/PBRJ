struct NanoVDBMedium <: AbstractMedium
    sigma_a::Spectrum
    sigma_s::Spectrum
    phase::PhaseFunction
    majorant_grid::MajorantGrid
    nanovdb_grid::NanoVDB.NanoVDBWrapperAllocated
    sigma_t::Float64
    bounds::Bounds3
    render_from_medium::Transformation
    Le_scale::Float64
    temperature_offset::Float64
    temperature_scale::Float64
    is_emissive::Bool  # false => skip the per-sample temperature lookup
    Le_table::Vector{Spectrum}  # Le_scale * blackbody(T), T = BB_TABLE_T_MIN + i*BB_TABLE_DT

    function NanoVDBMedium(
        render_from_medium::Transformation,
        sigma_a::Spectrum,
        sigma_s::Spectrum, 
        g::Float64, 
        sigma_scale::Float64,
        fpath::String,
        majorant_grid_res::Pnt3i,
        Le_scale::Float64=1.0,
        temperature_offset::Float64=0.0,
        temperature_scale::Float64=1.0
    )
        sigma_a *= sigma_scale
        sigma_s *= sigma_scale
        nanovdb_grid = NanoVDB.make_NanoVDBWrapper(fpath)
        a, b, c, d, e, f = NanoVDB.get_WorldBBox(nanovdb_grid)

        # println("CONSTRUCTOR: renderFromMedium $render_from_medium") 

        bounds = Bounds3(Pnt3(a, b, c), Pnt3(d, e, f))
        @info "World Medium Bounds: $(bounds)"
        # println("Coonstructor BOUNDS: $bounds")

        # println("Starting MajorantGridBuild")
        majorant_grid_d = NanoVDB.build_majorant_grid(
            nanovdb_grid,
            majorant_grid_res.x, 
            majorant_grid_res.y, 
            majorant_grid_res.z,
        )

        majorant_grid_size = majorant_grid_res.x * majorant_grid_res.y * majorant_grid_res.z

        @assert length(majorant_grid_d) == majorant_grid_size

        # for index in 0:(majorant_grid_size-1)
        #     x::Int64 = trunc(index % majorant_grid_res.x)
        #     y::Int64 = trunc((index / majorant_grid_res.x) % majorant_grid_res.y)
        #     z::Int64 = trunc(index / (majorant_grid_res.x * majorant_grid_res.y))

        #     println("MajorantGridDensities: $x, $y, $z = $(majorant_grid_d[index+1])")
        # end

        is_emissive = NanoVDB.has_temperature(nanovdb_grid) && Le_scale > 0.0
        Le_table = is_emissive ? build_blackbody_table(Le_scale) : Spectrum[]

        return new(
            sigma_a, sigma_s, 
            HenyeyGreenstein(g), 
            MajorantGrid(bounds, majorant_grid_d, majorant_grid_res),
            nanovdb_grid, 
            y_spectrum(sigma_a + sigma_s), 
            bounds, 
            render_from_medium,
            Le_scale,
            temperature_offset,
            temperature_scale,
            is_emissive,
            Le_table
        )
    end
end

function sample_point(nvdbm::NanoVDBMedium, p::Pnt3)::MediumProperties
    # Scale scattering coefficients by medium density at _p_
    p = Inv(nvdbm.render_from_medium)(p)

    if nvdbm.is_emissive
        d, temp = NanoVDB.get_sampled_density_temperature(nvdbm.nanovdb_grid, p.x, p.y, p.z)
        LL = le(nvdbm, Float64(temp))
    else
        d = NanoVDB.get_sampled_point(nvdbm.nanovdb_grid, p.x, p.y, p.z)
        LL = spectrum_from_float(0.0)
    end

    return MediumProperties(nvdbm.sigma_a * d, nvdbm.sigma_s * d, nvdbm.phase, LL)
end

function sample_ray(nvdbm::NanoVDBMedium, ray::AbstractRay, ray_t_max::Float64)::Maybe{AbstractMajorantIterator}
    # Transform ray to medium's space and compute bounds overlap
    # JOHN HACK: WHAT IS ray_t_max DOING HERE???
    ray = Inv(nvdbm.render_from_medium)(ray)
    # println("SAMPLE RAY: RAY: $ray")
    # println("SAMPLE RAY: BOUNDS: $(gm.bounds)")
    check, t_min, t_max = intersect_p(nvdbm.bounds, ray, ray_t_max)
    if !check
        return nothing
    end

    return DDAMajorantIterator(ray, nvdbm.sigma_a + nvdbm.sigma_s, nvdbm.majorant_grid, t_min, t_max)
end

# Blackbody emission lookup table: building a blackbody Spectrum costs ~nCIESamples
# exp()s + an allocation + a CIE integration, far too much to do per medium sample.
const BB_TABLE_T_MIN = 100.0
const BB_TABLE_T_MAX = 20_000.0
const BB_TABLE_DT = 1.0

function blackbody_spectrum(temp::Float64)::Spectrum
    # pbrt-v4's sensor does not divide by CIE_Y_integral (lights instead divide by
    # SpectrumToPhotometric), so un-normalized medium Le is ~CIE_Y_integral brighter there
    # than spectrum_from_sampled gives us. Scale up to match pbrt-v4 Lescale values.
    return CIE_Y_integral * spectrum_from_sampled(CIE_lambda, blackbody(CIE_lambda, temp), length(CIE_lambda))
end

function build_blackbody_table(Le_scale::Float64)::Vector{Spectrum}
    n = Int(round((BB_TABLE_T_MAX - BB_TABLE_T_MIN) / BB_TABLE_DT)) + 1
    table = Vector{Spectrum}(undef, n)
    Threads.@threads for i in 1:n
        table[i] = Le_scale * blackbody_spectrum(BB_TABLE_T_MIN + (i - 1) * BB_TABLE_DT)
    end
    return table
end

function le(nvdbm::NanoVDBMedium, temp::Float64)::Spectrum
    temp = (temp - nvdbm.temperature_offset) * nvdbm.temperature_scale
    if (temp <= BB_TABLE_T_MIN)
        return spectrum_from_float(0.0)
    end

    x = (temp - BB_TABLE_T_MIN) / BB_TABLE_DT
    i = unsafe_trunc(Int64, x) + 1
    table = nvdbm.Le_table
    if i >= length(table)
        # above the table: compute exactly (rare)
        return nvdbm.Le_scale * blackbody_spectrum(temp)
    end
    t = x - (i - 1)
    @inbounds return (1.0 - t) * table[i] + t * table[i+1]
end
