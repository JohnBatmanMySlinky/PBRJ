function make_scene3(parsed_args::Dict)::Tuple{AbstractIntegrator, Scene}
    primitives = Primitive[]
    lights = AbstractLight[]
    materials = AbstractMaterial[]

    mat_white = Matte(
        "mat_white",
        ConstantTexture(spectrum_from_float(1.0, 1.0, 1.0)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_white)

    name_index = Dict(mat.name => i for (i, mat) in enumerate(materials))
    MATERIAL_REGISTRY[] = MaterialRegistry(materials, name_index)

    # instantiate objects
    floor_t = Translate(Pnt3(0, 0, -40))
    foor_sc = ShapeCore(
        floor_t,
        Inv(floor_t),
        false,
        false
    )
    floor = Rectangle(
        Pnt2(-1000, -1000), 
        Pnt2(1000, 1000), 
        0.0,
        3, 
        foor_sc,
        false,
        nothing
    )
    for tri in floor
        push!(primitives, Primitive(tri, "mat_white", nothing))
    end

    dragon_translate = RotateY(-53.0)
    dragon =  parse_obj(
        jmfp("/Users/johnmyslinski/Documents/pbrt-v3-scenes/dragon/geometry/dragon_remeshed_ascii.obj"),
        dragon_translate,
        false,
        false,
        nothing
    )
    for tris in dragon
        for tri in tris
            push!(primitives, Primitive(tri, "mat_white", nothing))
        end
    end


    # instantiate accelerator
    print("\nThere are " * num2str(length(primitives)) * " objects in the scene, building BVH\n")
    @time bvh = BVH(primitives)
    print("Done building BVH\n")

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
    look_from = Pnt3(277, -240, 250)
    look_at = Pnt3(0, 60, -30)
    up = Vec3(0, 0, 1)
    C = PerspectiveCamera(LookAt(look_from, look_at, up), nothing, 0.0, 1.0, 0.0, 1e6, 33.0, film)

    # Instantiate a Sampler
    S = SamplerFactory(parsed_args, get_sample_bounds(film))
    print("Using " * num2str(S.samples_per_pixel) * " samples per pixel\n")
    
    # Instantiate Scene
    print("There are " * num2str(length(lights)) * " lights in the scene\n")
    scene = Scene(lights, bvh)
    
    # Instantiate an Integrator (default: AO)
    integrator_arg = parsed_args["integrator"]
    if integrator_arg == "default"
        I = AOIntegrator(C, S, true)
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