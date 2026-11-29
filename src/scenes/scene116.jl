function make_scene116(parsed_args::Dict)::Tuple{AbstractIntegrator, Scene}
    primitives = Primitive[]
    lights = AbstractLight[]
    materials = AbstractMaterial[]

    # MATERIALS
    mat_gray = Matte(
        "mat_gray",
        ConstantTexture(spectrum_from_float(.4, .4, .4)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_gray)

    mat_white = Matte(
        "mat_white",
        ConstantTexture(spectrum_from_float(1.0, 1.0, 1.0)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_white)

    mat_glass = Glass(
        "mat_glass",
        ConstantTexture(spectrum_from_float(1.0, 1.0, 1.0)),
        ConstantTexture(spectrum_from_float(1.0, 1.0, 1.0)),
        ConstantTexture(0.0),
        ConstantTexture(0.0),
        ConstantTexture(1.25),
        nothing,
        true
    )
    push!(materials, mat_glass)

    mat_blue = Matte(
        "mat_blue",
        ConstantTexture(spectrum_from_float(0.0, 0.0, 1.0)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_blue)

    name_index = Dict(mat.name => i for (i, mat) in enumerate(materials))
    MATERIAL_REGISTRY[] = MaterialRegistry(materials, name_index)

    identity_shape_core = ShapeCore(
        Translate(Pnt3(0.0)),
        Translate(Pnt3(0.0)),
        false,
        false
    )

    floor = Rectangle(
        Pnt2(-10, -10),
        Pnt2(10, 10),
        0.0,
        2, 
        identity_shape_core,
        false,
        nothing
    )
    for tri in floor
        push!(primitives, Primitive(tri, "mat_gray", nothing))
    end

    backwall = Rectangle(
        Pnt2(-10, -10),
        Pnt2(10, 10),
        -10.0,
        1, 
        identity_shape_core,
        false,
        nothing
    )
    for tri in backwall
        push!(primitives, Primitive(tri, "mat_gray", nothing))
    end

    leftwall = Rectangle(
        Pnt2(-10, -10),
        Pnt2(10, 10),
        -10.0,
        3, 
        identity_shape_core,
        false,
        nothing
    )
    for tri in leftwall
        push!(primitives, Primitive(tri, "mat_gray", nothing))
    end

    # # corresponding to the indices in the Pnt3 array
    # 4 --> 3
    # |     ^ 
    # v     |
    # 1 --> 2
    backwall_ext = BilinearPatchGenerator(
        identity_shape_core,
        1,
        Pnt3[Pnt3(-9, 0, -10), Pnt3(-9, 0, 10), Pnt3(-9, 6, 10), Pnt3(-9, 3, -10)],
        Int64[1, 2, 4, 3],

        nothing, 
        nothing, 
        
        nothing,
        nothing,

        nothing
    )
    for each in backwall_ext
        push!(primitives, Primitive(each, "mat_white", nothing))
    end

    glass = parse_obj(
        jmfp("/home/jmyslinski/random_stuff/PBRJ/ref/lunatic.obj"),
        RotateX(-asind(3.0/sqrt(3.0^2 + 20.0^2))) * Translate(Pnt3(-9.5, 4.0, 0)),
        false,
        false,
        nothing
    )
    for tris in glass
        for tri in tris
            push!(primitives, Primitive(tri, "mat_glass", nothing))
        end
    end

    ceiling_angle = BilinearPatchGenerator(
        identity_shape_core,
        1,
        Pnt3[Pnt3(-10, 8, -10), Pnt3(-10, 8, 10), Pnt3(-8, 10, 10), Pnt3(-8, 10, -10)],
        Int64[1, 2, 4, 3],

        nothing, 
        nothing, 
        
        nothing,
        nothing,

        nothing
    )
    for each in ceiling_angle
        push!(primitives, Primitive(each, "mat_white", nothing))
    end

    table_1_top = Cylindar(
        Translate(Pnt3(0, 4, 0)),
        3.0,
        0.0,
        3.0
    )
    push!(primitives, Primitive(table_1_top, "mat_blue", nothing))

    # instantiate accelerator
    print("\nThere are " * num2str(length(primitives)) * " objects in the scene, building BVH\n")
    @time bvh = BVH(primitives)
    print("Done building BVH\n")

    l_2_w = Translate(Pnt3(0,0,0))
    light = InfiniteLight(
        world_bounds(bvh), 
        l_2_w, 
        Spectrum(1.0, 1.0, 1.0), 
        jmfp("/Users/johnmyslinski/Documents/pbrt-v4-scenes/clouds/textures/sky.exr"),
        true
    )
    push!(lights, light)

    # N_LIGHTS = 10.0
    # WIDTH = 18.0
    # light_scale = 0.2
    # for x in 1:N_LIGHTS
    #     light_p_z = -10.0 + WIDTH * x / N_LIGHTS
    #     light_p_y = 1.0 + x / N_LIGHTS * 3.0
    #     spot_light = SpotLight(
    #         LookAt(Pnt3(-9.5, light_p_y, light_p_z), Pnt3(-10.0, 10.0, light_p_z), Vec3(0, 1, 0)), 
    #         light_scale * spectrum_from_float(139.8113403320, 118.6366500854, 105.3887557983), 
    #         30.0, 
    #         5.0
    #     )
    #     push!(lights, spot_light)
    # end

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
    look_from = Pnt3(10, 6, 10)
    look_at = Pnt3(0, 0, 0)
    up = Vec3(0, 1, 0)
    C = PerspectiveCamera(LookAt(look_from, look_at, up), nothing, 0.0, 1.0, 0.0, 1e6, 75.0, film)

    # Instantiate a Sampler
    S = StratifiedSampler(parsed_args["samples-per-pixel"], parsed_args["jitter"])
    print("Using " * num2str(S.samples_per_pixel) * " samples per pixel\n")
    
    # Instantiate Scene
    print("There are " * num2str(length(lights)) * " lights in the scene\n")
    scene = Scene(lights, bvh)
    
    # Instantiate an Integrator (default: BDPT)
    integrator_arg = parsed_args["integrator"]
    if integrator_arg == "default"
        I = BDPTIntegrator(C, S, parsed_args["max-depth"])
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