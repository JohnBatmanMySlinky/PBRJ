"""
requires the cow.obj from here
https://github.com/Libbum/spherical-cow#
"""
function make_scene108(parsed_args::Dict)::Tuple{AbstractIntegrator, Scene}
    primitives = Primitive[]
    lights = AbstractLight[]
    materials = AbstractMaterial[]

    # # Create container (sphere of radius 2)
    # container = RayTracing.SimpleSphere(RayTracing.Pnt3(0, 0, 0), 2.0)

    # # Pack with uniform distribution
    # dist = Uniform(0.5, 0.6)
    # packed = PackedVolume(container, dist)

    println("Packing spheres...")
    triangles = RayTracing.parse_obj(
        jmfp("/home/jmyslinski/random_stuff/spherical-cow/examples/objects/cow.obj"),
        RayTracing.Translate(RayTracing.Pnt3(0, 0, 0)),
        false,
        false,
        nothing
    )
    mesh_container = TriangleMesh(triangles[1])
    packed = PackedVolume(mesh_container, Uniform(0.005, 0.055))
    println("Done.")

    for (i, sphere) in enumerate(packed.spheres)
        tmp_mat = Matte(
            "mat_$i",
            ConstantTexture(spectrum_from_float(rand(), rand(), rand())),
            ConstantTexture(0.0),
            nothing
        )
        push!(materials, tmp_mat)
        push!(primitives, Primitive(Sphere(sphere.p, sphere.r), "mat_$i", nothing))
    end


    name_index = Dict(mat.name => i for (i, mat) in enumerate(materials))
    MATERIAL_REGISTRY[] = MaterialRegistry(materials, name_index)

    # instantiate accelerator
    print("\nThere are " * num2str(length(primitives)) * " objects in the scene, building BVH\n")
    @time bvh = BVH(primitives)
    print("Done building BVH\n")

    l_2_w_matrix = Mat4([-0.224951, 0.0, -0.97437, 0.0, -0.97437, 0.0, 0.224951, 0.0, 0.0, 1.0, 0.0, 8.87, 0.0, 0.0, 0.0, 1.0])
    l_2_w = Transformation(l_2_w_matrix, inv(l_2_w_matrix))
    light = InfiniteLight(
        world_bounds(bvh),
        l_2_w,
        spectrum_from_float(1.0),
        jmfp("/Users/johnmyslinski/Documents/pbrt-v3-scenes/sssdragon/textures/envmap.exr"),
        false
    )
    push!(lights, light)

    # Instantiate a Filter
    filter = BoxFilter(Pnt2(.5, .5))

    # Instantiate a Film
    film = Film(
        Pnt2i(parsed_args["image-dim"][1], parsed_args["image-dim"][2]),
        Bounds2(Pnt2(parsed_args["crop-window"][1], parsed_args["crop-window"][2]), Pnt2(parsed_args["crop-window"][3], parsed_args["crop-window"][4])),
        filter,
        1.0,
        1.0,
        parsed_args["file-name"]
    )

    # Instantiate a Camera
    look_from = Pnt3(11.0, 7.0, 11.0)
    look_at = centroid(world_bounds(bvh))
    up = Vec3(0, 1, 0)
    C = PerspectiveCamera(LookAt(look_from, look_at, up) * Scale(-1.0, 1.0, 1.0), nothing, 0.0, 1.0, 0.0, 1e6, 37.0, film)

    # Instantiate a Sampler
    S = SamplerFactory(parsed_args, get_sample_bounds(film))
    print("Using " * num2str(S.samples_per_pixel) * " samples per pixel\n")
    
    # Instantiate Scene
    print("There are " * num2str(length(lights)) * " lights in the scene\n")
    scene = Scene(lights, bvh)
    
    # Instantiate an Integrator (default: VolPath)
    integrator_arg = parsed_args["integrator"]
    if integrator_arg == "default"
        I = VolPathIntegratorv3(C, S, parsed_args["max-depth"])
    elseif integrator_arg == "bdpt"
        I = BDPTIntegrator(C, S, parsed_args["max-depth"])
    elseif integrator_arg == "volpath"
        I = VolPathIntegratorv3(C, S, parsed_args["max-depth"])
    elseif integrator_arg == "sppm"
        I = SPPMIntegrator(C, S, C.film, parsed_args["max-depth"], parsed_args["n-iterations"], parsed_args["photons-per-iteration"], 1.0)
    else
        error("Unknown integrator: $(integrator_arg)")
    end

    return I, scene
end
