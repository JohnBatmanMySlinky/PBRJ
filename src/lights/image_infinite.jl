# PBR 12.6 Infinite Area Lights
struct InfiniteLight <: AbstractLight
    Lmap::MIPMap
    world_center::Pnt3
    world_radius::Float64
    distribution::Distribution2D
    light_to_world::Transformation
    world_to_light::Transformation
    medium::Maybe{AbstractMedium}
    flags::LightFlags
    do_octahedral::Bool

    function InfiniteLight(bounds::Bounds3, light_to_world::Transformation, LL::Spectrum, texmap::String, do_octahedral::Bool)
        if occursin("pbrt-v4", texmap) && !do_octahedral
            print("YOU SHOULD PROBABLY BE DOING OCTAHEDRAL=true")
        elseif occursin("pbrt-v3", texmap) && do_octahedral
            print("YOU SHOULD PROBABLY BE DOING OCTAHEDRAL=false")
        end

        dat2, L, W = read_image(texmap)
        i = 0
        for l in 1:L
            for w in 1:W
                i += 1
                dat2[i] = LL * dat2[i] # Scale by radiance scaling factor
            end
        end
        Lmap = MIPMap(Pnt2i(W, L), dat2, false) # NOTE THE FLIP HERE

        world_center, world_radius = bounding_sphere(bounds)
        # world_center = Pnt3( 0.0449999571, 1.04499996, -0.75000006 )
        # world_radius = 2.42487
        # @info "Infinite Light center: $(world_centeInfinite Light center: r), radius: $(world_radius)"

        # Initialize sampling PDFs for infinite area light
        # Compute scalar-valued image img from environment map
        # create im for pdf creation
        width::Int64 = 2 * Lmap.resolution.x
        height::Int64 = 2 * Lmap.resolution.y
        # @info "Infinite Light Sampling Dist ($(width), $(height))"
        fwidth = 0.5 / min(width, height)
        im = zeros(Float64, width, height)
        for v in 0:(height-1)
            vp = (v + 0.5) / height
            # equal-area octahedral texels all subtend the same solid angle; only lat-long needs sin θ
            sin_theta = do_octahedral ? 1.0 : sin(pi * (v + 0.5) / height)
            for u in 0:(width-1)
                up = (u + 0.5) / width
                im[u + 1, v + 1] = y_spectrum(lookup(Lmap, Pnt2(up, vp), fwidth)) * sin_theta
                # @info "Infinite Light PDF: $(u), $(v) = $(im[u + 1, v + 1]) = $(lookup(Lmap, Pnt2(up, vp), fwidth)) --- up: $(up) vp: $(vp) fwidth: $(fwidth)"
            end
        end
        distribution = Distribution2D(reshape(im, width, height)) 
        return new(
            Lmap,
            world_center,
            world_radius,
            distribution,
            light_to_world,
            Inv(light_to_world),
            nothing,
            LightInfinite,
            do_octahedral
        )
    end
end

# Phi = pi r^2 * integral of L over the sphere (pbrt-v4 ImageInfiniteLight::Phi)
function power(il::InfiniteLight)::Spectrum
    img = il.Lmap.pyramid[1]
    width, height = il.Lmap.pyrsize[1].x, il.Lmap.pyrsize[1].y
    sum_L = spectrum_from_float(0.0)
    for t in 0:(height-1)
        # solid angle of a texel in row t
        if il.do_octahedral
            d_omega = 4pi / (width * height)
        else
            d_omega = (2pi / width) * (pi / height) * sin(pi * (t + 0.5) / height)
        end
        for s in 0:(width-1)
            sum_L = sum_L .+ d_omega .* img[s + 1, t + 1]
        end
    end
    return pi * il.world_radius * il.world_radius * sum_L
end

function le(il::InfiniteLight, ray::AbstractRay)::Spectrum
    w = normalize(il.world_to_light(ray.direction))
    if il.do_octahedral
        st = equal_area_sphere_to_square(w)
    else
        st = Pnt2(
            spherical_phi(w) / 2pi,
            spherical_theta(w) / pi
        )
    end
    return lookup(il.Lmap, st)
end

function sample_li(il::InfiniteLight, interaction::Interaction, uvu::Pnt2)::Tuple{Spectrum, Vec3, Float64, VisibilityTester, Pnt3, Nml3}
    # Find $(u,v)$ sample coordinates in infinite light texture
    uv, map_pdf = sample_continuous(il.distribution, uvu)
    # @info "SampleLi: uv = $uv, map_pdf = $map_pdf"
    (map_pdf == 0) && return spectrum_from_float(0.0), Vec3(0), 0.0, VisibilityTester(Interaction(), Interaction()), Pnt3(0.0), Nml3(0)

    # Convert infinite light sample point to direction
    if il.do_octahedral
        wi = il.light_to_world(equal_area_square_to_sphere(uv))
    else
        theta = uv.y * pi
        phi = uv.x * 2 * pi
        cos_theta = cos(theta)
        sin_theta = sin(theta)
        sin_phi = sin(phi)
        cos_phi = cos(phi)
        # @info "sample_li::wi $(Vec3(sin_theta * cos_phi, sin_theta * sin_phi, cos_theta))"
        wi = il.light_to_world(Vec3(sin_theta * cos_phi, sin_theta * sin_phi, cos_theta))
        # @info "sample_li::wi $wi"
    end
    # @info "InfLight sample_li: uv $uv - map_pdf $map_pdf - wi $wi"

    # Compute PDF for sampled infinite light direction
    if il.do_octahedral
        pdf_val = map_pdf / (4 * pi)
    else
        pdf_val = map_pdf / (2 * pi * pi * sin_theta)
        (sin_theta == 0) && (pdf_val = 0.0)
    end

    # visibility
    visibility = VisibilityTester(
        interaction,
        Interaction(
            interaction.p + wi .* 2 * il.world_radius, 
            interaction.t, 
            Nml3(0, 0, 0), 
            Vec3(0, 0, 0),
            MediumInterface(il.medium)
        )
    )

    radiance = lookup(il.Lmap, uv)
    # @info "InfLight sample_li: Lmap $radiance Spectrum $(spectrum_from_RGB(radiance.a, radiance.b, radiance.c, Illuminant))"
    # JOHN HACK these aren't RGB they are RGBSpectrum. 
    # a little confusing but works with barcelona pavilion
    # radiance = spectrum_from_RGB(radiance.a, radiance.b, radiance.c, Illuminant)
    radiance = spectrum_from_float(radiance.a, radiance.b, radiance.c)

    return radiance, wi, pdf_val, visibility, Pnt3(0,0,0), Nml3(0,0,0)
end

function pdf_li(il::InfiniteLight, isect::SurfaceInteraction, w::Vec3)::Float64
    wi = il.world_to_light(w)
    if il.do_octahedral
        uv = equal_area_sphere_to_square(wi)
        pdf_val = pdf(il.distribution, uv) / (4 * pi)
    else
        theta = spherical_theta(wi)
        phi = spherical_phi(wi)
        sin_theta = sin(theta)
        (sin_theta == 0.0) && return 0.0
        uv = Pnt2(phi / 2pi, theta / pi)
        try
            pdf_val = pdf(il.distribution, uv) / (2 * pi * pi * sin_theta)
        catch e
            # println("UV: $uv")
            # println("w: $w")
            # println("wi: $wi")
            @assert false
        end
    end
    return pdf_val
end

function pdf_li(il::InfiniteLight, isect::Interaction, w::Vec3)::Float64
    wi = il.world_to_light(w)
    if il.do_octahedral
        uv = equal_area_sphere_to_square(wi)
        return pdf(il.distribution, uv) / (4 * pi)
    else
        theta = spherical_theta(wi)
        phi = spherical_phi(wi)
        sin_theta = sin(theta)
        (sin_theta == 0.0) && return 0.0
        uv = Pnt2(phi / 2pi, theta / pi)
        return pdf(il.distribution, uv) / (2 * pi * pi * sin_theta)
    end
end

################
#### 16.1.2 BDPT 
################

function sample_le(il::InfiniteLight, u1::Pnt2, u2::Pnt2, t::Float64)::Tuple{Spectrum, RayDifferential, Nml3, Float64, Float64}
    u = u1
    uv, map_pdf = sample_continuous(il.distribution, u)
    # @info "Sampling Light: UV: $(uv), map_pdf: $(map_pdf)"
    (map_pdf == 0.0) && return spectrum_from_float(0.0), RayDifferential(Ray()), Nml3(0), 0.0, 0.0

    if il.do_octahedral
        d = -il.light_to_world(equal_area_square_to_sphere(uv))
    else
        theta = uv.y * pi
        phi = uv.x * 2.0 * pi
        cos_theta = cos(theta)
        sin_theta = sin(theta)
        sin_phi = sin(phi)
        cos_phi = cos(phi)
        d = -il.light_to_world(Vec3(sin_theta * cos_phi, sin_theta * sin_phi, cos_theta))
    end
    # @info "Sampling Light: d: $d"
    nlight = Nml3(d)

    _, v1, v2 = orthonormal_basis(-d)
    cd = random_in_concentric_disk(u2)
    p_disk = il.world_center + il.world_radius * (cd.x * v1 + cd.y * v2)
    # @info "world_center: $(il.world_center)  world_radius: $(il.world_radius)"
    # @info "Sampling Light: p_disk: $p_disk"
    ray = RayDifferential(Ray(p_disk + il.world_radius * -d, d, t, typemax(Float64)))

    if il.do_octahedral
        pdf_dir = map_pdf / ( 4 * pi)
    else
        pdf_dir = sin_theta == 0.0 ? 0.0 : map_pdf / (2 * pi * pi * sin_theta)
    end

    pdf_pos = 1.0 / (pi * il.world_radius * il.world_radius)
    radiance = lookup(il.Lmap, uv)
    # @info "Radiance raw: $radiance"
    # radiance = spectrum_from_RGB(radiance.a, radiance.b, radiance.c, Illuminant)
    radiance = spectrum_from_float(radiance.a, radiance.b, radiance.c) #JOHN HACK - NO ILLUMINANT
    # @info "Radiance spectrum: $radiance"
    return radiance, ray, nlight, pdf_pos, pdf_dir
end

function pdf_le(il::InfiniteLight, ray::RayDifferential, n::Nml3)::Tuple{Float64, Float64}
    d = -il.world_to_light(ray.direction)
    if il.do_octahedral
        uv = equal_area_sphere_to_square(d)
    else
        theta = spherical_theta(d)
        phi = spherical_phi(d)
        uv = Pnt2(phi / 2pi, theta / pi)
    end

    map_pdf = pdf(il.distribution, uv)

    # JOHN HACK
    if il.do_octahedral
        pdf_dir = map_pdf / (4 * pi)
    else
        pdf_dir = map_pdf / (2.0 * pi * pi * sin(theta))
    end
    pdf_pos = 1.0 / (pi * il.world_radius * il.world_radius)
    return pdf_dir, pdf_pos
end