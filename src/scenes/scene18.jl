function make_scene18(parsed_args::Dict)::Tuple{AbstractIntegrator, Scene}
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

    mat_blue = Matte(
        "mat_blue",
        ConstantTexture(spectrum_from_float(0.05, 0.05, .9)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_blue)

    mat_red = Matte(
        "mat_red",
        ConstantTexture(spectrum_from_float(0.9, 0.05, 0.1)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_red)

    mat_green = Matte(
        "mat_green",
        ConstantTexture(spectrum_from_float(0.1, 0.92, 0.15)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_green)

    mat_orange = Matte(
        "mat_orange",
        ConstantTexture(spectrum_from_float(0.95, 0.45, 0.05)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_orange)

    mat_purple = Matte(
        "mat_purple",
        ConstantTexture(spectrum_from_float(0.5, 0.1, 0.85)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_purple)

    name_index = Dict(mat.name => i for (i, mat) in enumerate(materials))
    MATERIAL_REGISTRY[] = MaterialRegistry(materials, name_index)

    # instantiate objects
    identity_shape_core = ShapeCore()

    spot_light1 = SpotLight(
        LookAt(Pnt3(8, 8, 8), Pnt3(0, 0, 0), Vec3(0,-1,0)), 
        spectrum_from_float(245.8113403320, 258.6366500854, 200.3887557983 ), 
        30.0, 
        5.0
    )
    push!(lights, spot_light1)

    spot_light2 = SpotLight(
        LookAt(Pnt3(-10, 5, -10), Pnt3(0, 0, 0), Vec3(0,-1,0)), 
        spectrum_from_float(200.8113403320, 200.0, 250.3887557983 ), 
        30.0, 
        5.0
    )
    push!(lights, spot_light2)

    spot_light3 = SpotLight(
        LookAt(Pnt3(-15, 7, 8), Pnt3(0, 0, 0), Vec3(0,-1,0)), 
        spectrum_from_float(350.8113403320, 167.6366500854, 297.3887557983 ), 
        30.0, 
        5.0
    )
    push!(lights, spot_light3)

    spot_light4 = SpotLight(
        LookAt(Pnt3(5, 20, -5), Pnt3(0, 0, 0), Vec3(0,-1,0)), 
        spectrum_from_float(260.8113403320, 250.6366500854, 290.3887557983 ), 
        30.0, 
        5.0
    )
    push!(lights, spot_light4)

    #########################
    ########## SDFTree ##########
    #########################

    ##############
    ### Part 1 ###
    ##############
    sphere0 = SDFDisplacedSphere(
        1.0,
        ShapeCore(
            Translate(Pnt3(0, 0, 0)),
            Inv(Translate(Pnt3(0, 0, 0))),
            false,
            false
        ),
        Pnt3(7.0, 7.0, 7.0),
        0.25
    )

    sphere1 = SDFSphere(
        1.0,
        ShapeCore(
            Translate(Pnt3(0, 1, 0)),
            Inv(Translate(Pnt3(0, 1, 0))),
            false,
            false
        )
    )
    sphere2 = SDFSphere(
        1.0,
        ShapeCore(
            Translate(Pnt3(1, 0, 0)),
            Inv(Translate(Pnt3(1, 0, 0))),
            false,
            false
        )
    )
    sphere3 = SDFSphere(
        1.0,
        ShapeCore(
            Translate(Pnt3(0, 0, 1)),
            Inv(Translate(Pnt3(0, 0, 1))),
            false,
            false
        )
    )
    sphere4 = SDFSphere(
        1.0,
        ShapeCore(
            Translate(Pnt3(-1, 0, 0)),
            Inv(Translate(Pnt3(-1, 0, 0))),
            false,
            false
        )
    )
    sphere5 = SDFSphere(
        1.0,
        ShapeCore(
            Translate(Pnt3(0, 0, -1)),
            Inv(Translate(Pnt3(0, 0, -1))),
            false,
            false
        )
    )
    box = SDFBox(
        RayTracing.Pnt3(1, 1, 1), 
        RayTracing.ShapeCore()
    )

    ##############
    ### Part 2 ###
    ##############
    u_t = Translate(Pnt3(-1.8, 0, 3.6))
    union_shape = SDFUnion(
        0.1,
        sphere1,
        SDFUnion(
            0.1,
            sphere2,
            SDFUnion(
                0.1,
                sphere3,
                SDFUnion(
                    0.1,
                    sphere4,
                    SDFUnion(
                        0.1,
                        sphere5,
                        box,
                        ShapeCore()
                    ),
                    ShapeCore()
                ),
                ShapeCore()
            ),
            ShapeCore()
        ),
        ShapeCore(u_t, Inv(u_t), false, false)
    )
    push!(primitives, Primitive(union_shape, "mat_blue", nothing))
    push!(primitives, Primitive(sphere0, "mat_red", nothing))

    # Parts 1-3 sit in a row on the far side of sphere0, along (1, 0, -2)

    ##############
    ### Part 1 ###
    ##############

    # Create two primitive shapes
    p1_sphere = SDFSphere(
        1.0, 
        RayTracing.ShapeCore(
            Translate(Pnt3(0, 1, 0)),
            Inv(Translate(Pnt3(0, 1, 0))),
            false,
            false
        )
    )
    p1_box = SDFBox(
        RayTracing.Pnt3(1.0, 1.0, 1.0), 
        RayTracing.ShapeCore()
    )

    # Create a union of the two shapes
    p1_t = Translate(Pnt3(1.35, 0, -2.7))
    p1_union = SDFUnion(
        0.1, 
        p1_sphere, 
        p1_box, 
        ShapeCore(
            p1_t,
            Inv(p1_t),
            false,
            false
        )
    )
    push!(primitives, Primitive(p1_union, "mat_orange", nothing))

    #############
    ## PART 2 ###
    #############

    torus = SDFTorus(
        Vec2(2.0, 1.0),
        ShapeCore()
    )
    frame_box = SDFFrameBox(
        Pnt3(2.0, 3.0, 2.0),
        0.1,
        ShapeCore()
    )
    p2_t = Translate(Pnt3(3.6, 0, -7.2))
    p2_union = SDFUnion(0.5, torus, frame_box, ShapeCore(p2_t, Inv(p2_t), false, false))
    push!(primitives, Primitive(p2_union, "mat_purple", nothing))

    #############
    ## PART 3 ###
    #############

    rounded_cone = SDFRoundedCone(
        2.0,
        1.0,
        3.0,
        ShapeCore(),
    )
    h_t = RotateY(-90.0)
    hexagonal_prism = SDFHexagonalPrism(
        Vec2(1.0, 8.0),
        ShapeCore(h_t, Inv(h_t), false, false)
    )
    p3_t = Translate(Pnt3(7.2, 0, -14.4))
    p3_union = SDFUnion(0.5, rounded_cone, hexagonal_prism, ShapeCore(p3_t, Inv(p3_t), false, false))
    push!(primitives, Primitive(p3_union, "mat_green", nothing))

    #############
    ## PART 4 ###
    #############

    s = 100
    quad = SDFQuad(
        Vec3(-s, -3, -s),
        Vec3(s, -3, -s),
        Vec3(s, -3, s),
        Vec3(-s, -3, s),
        ShapeCore(),
    )
    push!(primitives, Primitive(quad, "mat_gray", nothing))

    #########################
    #########################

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
    look_at = Pnt3(4.0, 0.5, -8.0)
    look_from = look_at + 2.5 * Vec3(5, 3.5, 2.5)
    up = Vec3(0, 1, 0)
    C = PerspectiveCamera(LookAt(look_from, look_at, up), nothing, 0.0, 1.0, 0.0, 1e6, 60.0, film)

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