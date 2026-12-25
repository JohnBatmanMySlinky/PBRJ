#############
### UTILS ###
#############

# center of a shape's bounding sphere, in the space of the shape's parent
bounding_center(s::AbstractImplicitSurface)::Pnt3 = s.core.object_to_world(s.bounding_sphere.core.object_to_world(Pnt3(0, 0, 0)))

# NOTE: child transforms are assumed rigid (no scale) when carrying radii over
function union_bounding_spheres(left::AbstractImplicitSurface, right::AbstractImplicitSurface)::RayTracing.Sphere
    sphere1, sphere2 = left.bounding_sphere, right.bounding_sphere
    center1 = bounding_center(left)
    center2 = bounding_center(right)

    # Get the vector between the centers
    center_vector = center2 - center1
    center_distance = RayTracing.norm(center_vector)
    
    # If one sphere contains the other, return the larger one
    if center_distance + sphere2.radius <= sphere1.radius
        # sphere1 completely contains sphere2
        return RayTracing.Sphere(center1, sphere1.radius)
    elseif center_distance + sphere1.radius <= sphere2.radius
        # sphere2 completely contains sphere1
        return RayTracing.Sphere(center2, sphere2.radius)
    end
    
    # Otherwise, create a new sphere that encloses both
    # The new center is along the line between the centers
    # weighted by the radii
    new_center = center1 + center_vector * 0.5
    
    # The new radius must reach the furthest point of either sphere
    new_radius = (center_distance + sphere1.radius + sphere2.radius) * 0.5
    
    return RayTracing.Sphere(new_center, new_radius)
end

##################
### OPERATIONS ###
##################

# Define specific operation types
struct SDFUnion <: AbstractSDFOperation
    k::Float64  # Smoothing parameter
    left::Handle{:Shape}
    right::Handle{:Shape}
    bounding_sphere::RayTracing.Sphere
    core::ShapeCore

    function SDFUnion(k::Float64, left::AbstractImplicitSurface, right::AbstractImplicitSurface, core::ShapeCore)
        return new(k, to_shape_handle(left), to_shape_handle(right), union_bounding_spheres(left, right), core)
    end
end

#####################
### OBJECT BOUNDS ###
#####################
function ObjectBounds(s::Union{AbstractSDFPrimitive, AbstractSDFOperation})::Bounds3
    c = s.bounding_sphere.core.object_to_world(Pnt3(0, 0, 0))
    r = s.bounding_sphere.radius
    return Bounds3(
        c - Vec3(r, r, r),
        c + Vec3(r, r, r),
    )
end

##################
### PRIMITIVES ###
##################
# https://iquilezles.org/articles/distfunctions/

struct SDFSphere <: AbstractSDFPrimitive
    radius::Float64
    core::RayTracing.ShapeCore
    bounding_sphere::RayTracing.Sphere

    function SDFSphere(radius::Float64, core::ShapeCore)
        return new(
            radius,
            core,
            Sphere(Pnt3(0, 0, 0), radius * 1.01) # radius * buffer
        )
    end
end

struct SDFDisplacedSphere <: AbstractSDFPrimitive
    radius::Float64
    core::RayTracing.ShapeCore
    bounding_sphere::RayTracing.Sphere
    frequency::Pnt3
    scale::Float64

    function SDFDisplacedSphere(radius::Float64, core::ShapeCore, frequency::Pnt3, scale::Float64)
        return new(
            radius,
            core,
            Sphere(Pnt3(0, 0, 0), (radius + scale) * 1.01),
            frequency,
            scale
        )
    end
end

struct SDFBox <: AbstractSDFPrimitive
    half_extents::RayTracing.Pnt3  # half-width, half-height, half-depth
    core::RayTracing.ShapeCore
    bounding_sphere::RayTracing.Sphere

    function SDFBox(half_extents::Pnt3, core::ShapeCore)
        return new(
            half_extents,
            core,
            Sphere(Pnt3(0, 0, 0), maximum(half_extents) * 2.0 * sqrt(2.0) * 1.01) # max half extent * double it * square * buffer
        )
    end
end

struct SDFTorus <: AbstractSDFPrimitive
    t::Vec2
    core::RayTracing.ShapeCore
    bounding_sphere::RayTracing.Sphere

    function SDFTorus(t::Vec2, core::ShapeCore)
        return new(
            t,
            core,
            Sphere(Pnt3(0, 0, 0), maximum(t) * 1.01) # maximum radius * buffer
        )
    end
end

struct SDFFrameBox <: AbstractSDFPrimitive
    b::Pnt3
    e::Float64
    core::ShapeCore
    bounding_sphere::Sphere

    function SDFFrameBox(b::Pnt3, e::Float64, core::ShapeCore)
        return new(
            b,
            e,
            core,
            Sphere(Pnt3(0, 0, 0), maximum(b) * 2.0 * sqrt(2.0) * 1.01) # max half extent * double it * square * buffer
        )
    end
end

struct SDFRoundedCone <: AbstractSDFPrimitive
    r1::Float64
    r2::Float64
    h::Float64
    core::ShapeCore
    bounding_sphere::Sphere

    function SDFRoundedCone(r1::Float64, r2::Float64, h::Float64, core::ShapeCore)
        return new(
            r1,
            r2,
            h,
            core,
            Sphere(Pnt3(0, 0, 0), max(r1, r2, h) * 2.0 * 1.5) # max size * double * buffer
        )
    end
end

struct SDFHexagonalPrism <: AbstractSDFPrimitive
    h::Vec2
    core::ShapeCore
    bounding_sphere::Sphere

    function SDFHexagonalPrism(h::Vec2, core::ShapeCore)
        return new(
            h,
            core,
            Sphere(Pnt3(0, 0, 0), maximum(h) * 2.0 * 1.5) # maximum height * double * buffer
        )
    end
end

struct SDFQuad <: AbstractSDFPrimitive
    a::Vec3
    b::Vec3
    c::Vec3
    d::Vec3
    core::ShapeCore
    bounding_sphere::Sphere

    function SDFQuad(a::Vec3, b::Vec3, c::Vec3, d::Vec3, core::ShapeCore)::SDFQuad
        ba = b - a
        ad = a - d
        nor = cross(ba, ad)
        plane_tolerance = 1e-10
        nor_normalized = nor / norm(nor)
    
        # let's make sure your vertices aren't ordered incorrectly
        @assert abs(dot(nor_normalized, b - a)) < plane_tolerance "Vertices are not coplanar - check vertex ordering"
        @assert abs(dot(nor_normalized, c - a)) < plane_tolerance "Vertices are not coplanar - check vertex ordering"  
        @assert abs(dot(nor_normalized, d - a)) < plane_tolerance "Vertices are not coplanar - check vertex ordering"
        @assert norm(nor) > plane_tolerance "Degenerate quadrilateral - vertices are collinear or coincident"

        MAX = max(maximum(a), maximum(b), maximum(d), maximum(d))
        MIN = min(minimum(a), minimum(b), minimum(d), minimum(d))
        CENTER = Pnt3((a + b + c + d) ./ 4.0)

        return new(
            a, 
            b, 
            c, 
            d, 
            core, 
            Sphere(CENTER, (MAX - MIN) * 1.01) # extent * buffer
        )
    end
end

###################
### EVALUTATION ###
###################

# Primitive evaluations
function evaluate_local(shape::SDFSphere, local_p::Pnt3)::Float64
    return RayTracing.norm(local_p) - shape.radius
end

function evaluate_local(shape::SDFDisplacedSphere, local_p::Pnt3)::Float64
    d1 = RayTracing.norm(local_p) - shape.radius
    d2 = shape.scale * sin(local_p.x * shape.frequency.x) * sin(local_p.y * shape.frequency.y) * sin(local_p.z * shape.frequency.z)
    return d1 + d2
end

function evaluate_local(shape::SDFBox, local_p::Pnt3)::Float64
    # Box SDF implementation
    q = abs.(local_p) .- shape.half_extents
    return RayTracing.norm(max.(q, 0.0)) + min(maximum(q), 0.0)
end

function evaluate_local(shape::SDFTorus, local_p::Pnt3)::Float64
    q = Vec2(sqrt(local_p.x^2 + local_p.z^2) - shape.t.x, local_p.y)
    return sqrt(q.x^2 + q.y^2) - shape.t.y
end

function evaluate_local(shape::SDFFrameBox, local_p::Pnt3)::Float64
    local_p = abs.(local_p) .- shape.b
    q = abs.(local_p .+ shape.e) .- shape.e
    
    case1 = length_pbrt(max.(Pnt3(local_p.x, q.y, q.z), 0.0)) + min(max(local_p.x, max(q.y, q.z)), 0.0)
    case2 = length_pbrt(max.(Pnt3(q.x, local_p.y, q.z), 0.0)) + min(max(q.x, max(local_p.y, q.z)), 0.0)
    case3 = length_pbrt(max.(Pnt3(q.x, q.y, local_p.z), 0.0)) + min(max(q.x, max(q.y, local_p.z)), 0.0)
    
    return min(min(case1, case2), case3)
end

function evaluate_local(shape::SDFRoundedCone, local_p::Pnt3)::Float64
    # Sampling independent computations
    b = (shape.r1 - shape.r2) / shape.h
    a = sqrt(1.0 - b * b)
    
    # Sampling dependent computations
    q = Vec2(sqrt(local_p.x^2 + local_p.z^2), local_p.y)
    k = dot(q, Vec2(-b, a))
    
    if k < 0.0
        return length_pbrt(q) - shape.r1
    elseif k > a * shape.h
        return length_pbrt(q - Vec2(0.0, shape.h)) - shape.r2
    else
        return dot(q, Vec2(a, b)) - shape.r1
    end
end

function evaluate_local(shape::SDFHexagonalPrism, local_p::Pnt3)::Float64
    k = Vec3(-0.8660254, 0.5, 0.57735)
    
    p_abs = abs.(local_p)
    
    xy = Vec2(p_abs.x, p_abs.y)
    k_xy = Vec2(k.x, k.y)
    dot_product = dot(k_xy, xy)
    offset = 2.0 * min(dot_product, 0.0) * k_xy
    xy_projected = xy - offset
    
    clamped_x = clamp(xy_projected.x, -k.z * shape.h.x, k.z * shape.h.x)
    target_point = Vec2(clamped_x, shape.h.x)
    
    d1 = length_pbrt(xy_projected - target_point) * sign(xy_projected.y - shape.h.x)
    d2 = p_abs.z - shape.h.y
    
    d = Vec2(d1, d2)
    
    # Return final distance
    return min(max(d.x, d.y), 0.0) + length_pbrt(max.(d, 0.0))
end

function evaluate_local(shape::SDFQuad, local_p::Pnt3)::Float64
    ba = shape.b - shape.a
    pa = local_p       - shape.a
    cb = shape.c - shape.b
    pb = local_p       - shape.b  
    dc = shape.d - shape.c
    pc = local_p       - shape.c
    ad = shape.a - shape.d
    pd = local_p       - shape.d
    
    nor = cross(ba, ad)

    dot2(v) = dot(v, v)
    
    inside_test = (sign(dot(cross(ba, nor), pa)) +
                   sign(dot(cross(cb, nor), pb)) + 
                   sign(dot(cross(dc, nor), pc)) +
                   sign(dot(cross(ad, nor), pd)))
    
    if inside_test < 3
        dist_ba = dot2(ba * clamp(dot(ba, pa) / dot2(ba), 0.0, 1.0) - pa)
        dist_cb = dot2(cb * clamp(dot(cb, pb) / dot2(cb), 0.0, 1.0) - pb)
        dist_dc = dot2(dc * clamp(dot(dc, pc) / dot2(dc), 0.0, 1.0) - pc)
        dist_ad = dot2(ad * clamp(dot(ad, pd) / dot2(ad), 0.0, 1.0) - pd)
        
        return sqrt(min(dist_ba, dist_cb, dist_dc, dist_ad))
    else
        return sqrt(dot(nor, pa)^2 / dot2(nor))
    end
end

# OK NOTE THIS...
function normal(shape::SDFQuad, ::Pnt3)::Nml3
    edge1 = shape.b - shape.a
    edge2 = shape.d - shape.a
    normal = cross(edge1, edge2)
    return normalize(normal)
end

# Operation evaluations
# p is in the union's object space; children apply their own transforms
function evaluate_local(op::SDFUnion, p::Pnt3)::Float64
    a = evaluate(op.left, p)
    b = evaluate(op.right, p)
    
    # Smooth union formula
    # https://iquilezles.org/articles/smin/
    if op.k > 0
        k2 = op.k * 6.0
        h = max( k2-abs(a-b), 0.0 )/k2
        return min(a,b) - h*h*h*k2*(1.0/6.0)
    else
        # Regular union
        return min(a, b)
    end
end

#################
### INTERFACE ###
#################

# Evaluate in the parent's space: apply this shape's transform exactly once
function evaluate(shape::Union{AbstractSDFPrimitive, AbstractSDFOperation}, p::Pnt3)::Float64
    return evaluate_local(shape, shape.core.world_to_object(p))
end

# Main evaluation function - dispatches to specialized methods
function f(element::AbstractImplicitSurface, p::RayTracing.Pnt3)::Float64
    return evaluate(element, p)
end

# intersect() already moved the ray into the top-level SDF's object space, so don't transform again
function f(element::Union{AbstractSDFPrimitive, AbstractSDFOperation}, p::Pnt3)::Float64
    return evaluate_local(element, p)
end

# Compatibility with ray evaluation
function f(element::AbstractImplicitSurface, t::Float64, r::RayTracing.AbstractRay)::Float64
    return f(element, RayTracing.at(r, t))
end