struct Sphere <: AbstractShape
    core::ShapeCore
    radius::Float64
    # z ranges from [-r,r]
    zMin::Float64
    zMax::Float64
    # theta ranges from [0,2pi]
    thetaMin::Float64
    thetaMax::Float64
    # phi ranges from [0,2pi]
    phiMax::Float64

    function Sphere(core::ShapeCore, radius::Float64)
        theta_min = acos(clamp(min(-radius, radius) / radius, -1.0, 1.0))
        theta_max = acos(clamp(max(-radius, radius) / radius, -1.0, 1.0))
        new(
            core,
            radius,
            -radius,
            radius,
            theta_min,
            theta_max,
            2pi
        )
    end
    function Sphere(center::Pnt3, radius::Float64)
        theta_min = acos(clamp(min(-radius, radius) / radius, -1.0, 1.0))
        theta_max = acos(clamp(max(-radius, radius) / radius, -1.0, 1.0))
        new(
            ShapeCore(Translate(center), Inv(Translate(center)), false, false),
            radius,
            -radius,
            radius,
            theta_min,
            theta_max,
            2pi
        )
    end
    function Sphere(tr::Transformation, radius::Float64)
        theta_min = acos(clamp(min(-radius, radius) / radius, -1.0, 1.0))
        theta_max = acos(clamp(max(-radius, radius) / radius, -1.0, 1.0))
        new(
            ShapeCore(tr, Inv(tr), false, false),
            radius,
            -radius,
            radius,
            theta_min,
            theta_max,
            2pi
        )
    end
    # partial sphere clipped to z in [z_min, z_max] (object space), PBR 3.2
    function Sphere(tr::Transformation, radius::Float64, z_min::Float64, z_max::Float64, phi_max::Float64=360.0)
        zmin = clamp(min(z_min, z_max), -radius, radius)
        zmax = clamp(max(z_min, z_max), -radius, radius)
        new(
            ShapeCore(tr, Inv(tr), false, false),
            radius,
            zmin,
            zmax,
            acos(clamp(zmin / radius, -1.0, 1.0)),
            acos(clamp(zmax / radius, -1.0, 1.0)),
            deg2rad(clamp(phi_max, 0.0, 360.0))
        )
    end
end

# PBR 3.2.1
function ObjectBounds(s::Sphere)::Bounds3
    return Bounds3(
        Pnt3(-s.radius, -s.radius, s.zMin),
        Pnt3(s.radius, s.radius, s.zMax),
    )
end

# PBR 3.2.2
function intersect(s::Sphere, r::AbstractRay, ::Bool=false)::Tuple{Bool, Maybe{Float64}, Maybe{SurfaceInteraction}}
    # transform ray to object space 
    r = s.core.world_to_object(r)

    a = r.direction.x^2 + r.direction.y^2 + r.direction.z^2
    b = 2 * (r.direction.x * r.origin.x + r.direction.y * r.origin.y + r.direction.z * r.origin.z)
    c = r.origin.x^2 + r.origin.y^2 + r.origin.z^2- s.radius ^ 2

    # solve quadratic
    exists, t0, t1 = solve_quadratic(a, b, c)
    if !exists
        return false, nothing, nothing
    elseif t0 > r.tMax[] || t1 <= 0
        return false, nothing, nothing
    else
        t_shape_hit = t0
        if t_shape_hit <= 0
            t_shape_hit = t1
            if t_shape_hit > r.tMax[]
                return false, nothing, nothing
            end
        end
    end

    # calculate Interaction point
    p = at(r, t_shape_hit)

    # improve Interaction
    p *= s.radius ./ distance(p, Pnt3(0,0,0))
    if p.x == 0 && p.y == 0
        p = Pnt3(1e-5 * s.radius, p.y, p.z)
    end

    # compute phi
    phi = atan(p.y, p.x)
    if phi < 0 
        phi += 2 * pi
    end

    # test clipping
    if (s.zMin > -s.radius && p.z < s.zMin) || (s.zMax < s.radius && p.z > s.zMax) || phi > s.phiMax
        if t_shape_hit == t1
            return false, nothing, nothing
        end
        if t1 > r.tMax[]
            return false, nothing, nothing
        end
        t_shape_hit = t1
        p = at(r, t_shape_hit)

        # improve Interaction
        p *= s.radius ./ distance(p, Pnt3(0,0,0))
        if p.x == 0 && p.y == 0
            p = Pnt3(1e-5 * s.radius, p.y, p.z)
        end

        # compute phi
        phi = atan(p.y, p.x)
        if phi < 0 
            phi += 2 * pi
        end

        if (s.zMin > -s.radius && p.z < s.zMin) || (s.zMax < s.radius && p.z > s.zMax) || phi > s.phiMax
            return false, nothing, nothing
        end
    end

    # ok now we are certain we have a hit, so compute other crap
    u = phi / s.phiMax
    theta = acos(clamp(p.z/s.radius, -1, 1))
    v = (theta - s.thetaMin) / (s.thetaMax - s.thetaMin)  
    
    # compute partials
    z_radius = sqrt(p.x * p.x + p.y * p.y)
    inv_z_radius = 1.0 / z_radius
    cos_phi = p.x * inv_z_radius
    sin_phi = p.y * inv_z_radius    

    dpdu = Vec3(-s.phiMax * p.y, s.phiMax * p.x, 0f0)
    #TODO JOHN switch theta max and min?
    dpdv = (s.thetaMax - s.thetaMin) * Vec3(p.z * cos_phi, p.z * sin_phi, -s.radius * sin(theta))
    d2pdu2 = -s.phiMax * s.phiMax * Vec3(p.x, p.y, 0)
    d2pdudv = (s.thetaMin - s.thetaMax) * p.z * s.phiMax * Vec3(-sin_phi, cos_phi, 0)
    d2pdv2 = -(s.thetaMin - s.thetaMax) * (s.thetaMin - s.thetaMax) * p
    E = dot(dpdu, dpdu)
    F = dot(dpdu, dpdv)
    G = dot(dpdv, dpdv)
    n = normalize(cross(dpdu, dpdv))
    e = dot(n, d2pdu2)
    f = dot(n, d2pdudv)
    g = dot(n, d2pdv2)
    inv_egf = 1 / (E * G - F * F)
    dndu = Nml3((f * F - e * G) * inv_egf * dpdu + (e * F - f * E) * inv_egf * dpdv)
    dndv = Nml3((g * F - f * G) * inv_egf * dpdu + (f * F - g * E) * inv_egf * dpdv)

    # instantiate surface interaction
    interaction = InstantiateSurfaceInteraction(
        p,
        r.t,
        -r.direction,
        Pnt2(u, v),
        dpdu,
        dpdv,
        dndu,
        dndv,
        s
    )

    # transform back to world coordinates
    interaction = s.core.object_to_world(interaction)

    return true, t_shape_hit, interaction
end

function intersect_p(s::Sphere, r::AbstractRay)::Bool
    # transform ray to object space 
    r = s.core.world_to_object(r)

    a = norm(dot(r.direction, r.direction))
    b = 2 * dot(r.origin, r.direction)
    c = norm(dot(r.origin, r.origin)) - s.radius ^ 2

    # solve quadratic
    exists, t0, t1 = solve_quadratic(a, b, c)
    if !exists
        return false
    elseif t0 > r.tMax[] || t1 <= 0
        return false
    else
        t_shape_hit = t0
        if t_shape_hit <= 0
            t_shape_hit = t1
            if t_shape_hit > r.tMax[]
                return false
            end
        end
    end

    # calculate Interaction point
    p = at(r, t_shape_hit)

    # improve Interaction
    p = refine_Interaction(p, s)

    # compute phi
    phi = atan(p.y, p.x)
    if phi < 0 
        phi += 2 * pi
    end

    # test clipping
    if (s.zMin > -s.radius && p[3] < s.zMin) || (s.zMax < s.radius && p[3] > s.zMax) || phi > s.phiMax
        if t_shape_hit == t1
            return false
        end
        if t1 > r.tMax[]
            return false
        end
        t_shape_hit = t1
        p = at(r, t_shape_hit)
        p = refine_Interaction(p, s)
        phi = compute_phi(p)
        if (s.zMin > -s.radius && p[3] < s.zMin) || (s.zMax < s.radius && p[3] > s.zMax) || phi > s.phiMax
            return false
        end
    end

    return true
end

# PBR 3.2.5
function area(s::Sphere)::Float64
    return s.phiMax * s.radius * (s.zMax - s.zMin)
end

#################################
#### Sample surface of sphere ###
#################################

# sample w.r.t. the surface area
function sample(s::Sphere, u::Pnt2)::Tuple{Pnt3, Nml3, Pnt2, Float64}
    pobj = Pnt3(s.radius .* random_on_sphere(u))
    n = normalize(
        s.core.object_to_world(Nml3(pobj.x, pobj.y, pobj.z))
    )
    p = s.core.object_to_world(pobj)
    pdf_val = 1 / area(s)

    # Compute $(u,v)$ coordinates for sampled point on sphere
    theta = safe_acos(pobj.z / s.radius)
    sphere_phi = atan(pobj.y, pobj.x)
    if sphere_phi < 0.0
        sphere_phi += 2.0 * pi
    end
    theta_z_min = acos(clamp(min(s.zMin, s.zMax)/s.radius, -1.0, 1.0))
    theta_z_max = acos(clamp(max(s.zMin, s.zMax)/s.radius, -1.0, 1.0))
    uv = Pnt2(sphere_phi / s.phiMax, (theta - theta_z_min)/(theta_z_max - theta_z_min))

    return p, n, uv, pdf_val
end

# sample w.r.t. the solid anglefrom reference point interaction
function sample(s::Sphere, interaction::Interaction, u::Pnt2)::Tuple{Pnt3, Nml3, Pnt2, Float64}
    # compute coordinate system for sphere sampling
    pcenter = s.core.object_to_world(Pnt3(0,0,0))
    wc = Vec3(normalize(pcenter - interaction.p))
    wc, wcX, wcY = orthonormal_basis(wc)

    # sample uniformly on sphere if p is inside it
    # TODO offsetrayorigin?
    porigin = pcenter - interaction.p
    if distance(porigin, pcenter)^2 <= s.radius^2
        p, n, uv, pdf_val = sample(s, u)
        wi = Vec3(p - interaction.p)
        if length_squared(wi) == 0.0
            pdf_val = 0.0
        else
            wi = normalize(wi)
            pdf_val *= distance_squared(interaction.p, p) / abs(dot(n, -wi))
        end
        return p, n, uv, pdf_val
    end

    # sample sphere uniformly inside subtended cone
    # compute theta and phi values for sample in cone
    sin_theta_max2 = s.radius ^ 2 / distance(interaction.p, pcenter) ^2 
    cos_theta_max = sqrt(max(0, 1- sin_theta_max2))
    cos_theta = (1-u[1]) + u[1] * cos_theta_max
    sin_theta = sqrt(max(0,1-cos_theta^2))
    phi::Float64 = u[2] * 2 * pi

    # compute angle alpha from center of sphere to sampled point on surface
    dc::Float64 = distance(interaction.p, pcenter)
    ds::Float64 = dc * cos_theta - sqrt(max(0, s.radius^2 - dc^2 * sin_theta^2))
    cos_alpha::Float64 = (dc^2 + s.radius^2 - ds^2) / (2 * dc * s.radius)
    sin_alpha::Float64 = sqrt(max(0, 1-cos_alpha^2))

    # compute surface normal and sampled point on sphere
    nobj = Nml3(spherical_direction(sin_alpha, cos_alpha, phi, -wcX, -wcY, -wc))
    pobj = Pnt3(s.radius * Pnt3(nobj.x, nobj.y, nobj.z))

    # return interaction for sampleed point on sphere
    p = s.core.object_to_world(pobj)
    n = s.core.object_to_world(nobj)

    pdf_val = 1.0 / (2.0 * pi * (1 - cos_theta_max))


    # Compute $(u,v)$ coordinates for sampled point on sphere
    theta = safe_acos(pobj.z / s.radius)
    sphere_phi = atan(pobj.y, pobj.x)
    if sphere_phi < 0.0
        sphere_phi += 2.0 * pi
    end
    theta_z_min = acos(clamp(min(s.zMin, s.zMax)/s.radius, -1.0, 1.0))
    theta_z_max = acos(clamp(max(s.zMin, s.zMax)/s.radius, -1.0, 1.0))
    uv = Pnt2(sphere_phi / s.phiMax, (theta - theta_z_min)/(theta_z_max - theta_z_min))

    return (p, n, uv, pdf_val)
end

function refine_Interaction(p::Pnt3, s::Sphere)
    p *= s.radius ./ distance(Pnt3(0,0,0), p)
    p[1] ≈ 0 && p[2] ≈ 0 && (p = Pnt3(1f-6 * s.radius, p[2], p[3]))
    return p
end