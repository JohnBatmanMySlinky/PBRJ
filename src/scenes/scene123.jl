function make_scene123(parsed_args::Dict)::Tuple{AbstractIntegrator, Scene}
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

    texture01 = Checker2DTexture(
        spectrum_from_float(0.325, 0.31, 0.25),  # tex1
        spectrum_from_float(0.725, 0.71, 0.68),  # tex2
        Vec2(20.0, 20.0),
        nothing
    )

    mat_floor = Matte(
        "mat_floor",
        texture01,
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_floor)

    mat_glass15 = Glass(
        "mat_glass15",
        ConstantTexture(spectrum_from_float(1.0)),
        ConstantTexture(spectrum_from_float(1.0)),
        ConstantTexture(0.0),
        ConstantTexture(0.0),
        ConstantTexture(1.5),
        nothing,
        false
    )
    push!(materials, mat_glass15)

    mat_glass133 = Glass(
        "mat_glass133",
        ConstantTexture(spectrum_from_float(1.0)),
        ConstantTexture(spectrum_from_float(1.0)),
        ConstantTexture(0.0),
        ConstantTexture(0.0),
        ConstantTexture(1.33),
        nothing,
        false
    )
    push!(materials, mat_glass133)

    mat_glass113 = Glass(
        "mat_glass113",
        ConstantTexture(spectrum_from_float(1.0)),
        ConstantTexture(spectrum_from_float(1.0)),
        ConstantTexture(0.0),
        ConstantTexture(0.0),
        ConstantTexture(1.13),
        nothing,
        false
    )
    push!(materials, mat_glass113)

    # one tea medium shared by both tea boundaries
    tea = HomogenousMedium(spectrum_from_float(0.1486, 0.321, 0.736), spectrum_from_float(0.0, 0.0, 0.0))
    # Mesh002, tea/air surface (eta 1.33): normals point up into the air, tea is inside
    tea_inside_mi = MediumInterface(tea, nothing)
    # Mesh000, glass/tea wall (eta 1.5/1.33 = 1.13): normals point into the tea, glass is inside
    tea_outside_mi = MediumInterface(nothing, tea)


    name_index = Dict(mat.name => i for (i, mat) in enumerate(materials))
    MATERIAL_REGISTRY[] = MaterialRegistry(materials, name_index)

    #########################
    #########################
    mat_dict = Dict{String, String}()

    mat_dict["Mesh001_ascii.obj"] = "mat_glass15"
    mat_dict["Mesh003_ascii.obj"] = "mat_glass15"


    commented_out = ["Mesh000_ascii.obj", "Mesh002_ascii.obj"] # --> loaded below with the tea medium
    
    dirpath = jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/teapot-full/models/")
    objs = String[]
    for (_, _, files) in walkdir(dirpath)
        # LAZILY ignoring nested folders
        for file in files
            if endswith(file, "_ascii.obj")
                push!(objs, file)
            end
        end
    end
    for obj_file in objs
        if !(obj_file in commented_out)
        # if obj_file in commented_in
            obj_path = joinpath(dirpath, obj_file)
            objects = parse_obj(
                obj_path,
                Translate(Pnt3(0,0,0)),
                false,
                false,
                nothing
            )
            for object in objects
                for mesh in object
                    if obj_file in keys(mat_dict)
                        tmp_mat = mat_dict[obj_file]
                    else
                        tmp_mat = "mat_gray"
                    end
                    push!(primitives, Primitive(mesh, tmp_mat, nothing))
                end
            end
        end
    end

    objects = parse_obj(
        jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/teapot-full/models/Mesh000_ascii.obj"),
        Translate(Pnt3(0,0,0)),
        false,
        false,
        nothing
    )
    for object in objects
        for mesh in object
            push!(primitives, Primitive(mesh, "mat_glass113", nothing, tea_outside_mi))
        end
    end

    objects = parse_obj(
        jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/teapot-full/models/Mesh002_ascii.obj"),
        Translate(Pnt3(0,0,0)),
        false,
        false,
        nothing
    )
    for object in objects
        for mesh in object
            push!(primitives, Primitive(mesh, "mat_glass133", nothing, tea_inside_mi))
        end
    end

    ground_tris = construct_triangle_mesh(
        ShapeCore(),
        2,
        Pnt3[
            Pnt3(-2.13123, 0, 70.0611), Pnt3(-71.502, -0.00000875425, -2.15457),
            Pnt3(0.713687, 0, -71.5254), Pnt3(70.0845, 0.00000875425, 0.690351)
        ],
        Int64[0, 1, 2, 0, 2, 3] .+ 1,
        nothing, nothing,
        Pnt2[Pnt2(0, 0), Pnt2(1, 0), Pnt2(1, 1), Pnt2(0, 1)],
        Int64[0, 1, 2, 0, 2, 3] .+ 1,
        nothing
    )
    for tri in ground_tris
        push!(primitives, Primitive(tri, "mat_floor", nothing))
    end

    # instantiate accelerator
    print("\nThere are " * num2str(length(primitives)) * " objects in the scene, building BVH\n")
    @time bvh = BVH(primitives)
    print("Done building BVH\n")

    l_2_w = Transformation(Mat4(-0.386527, 0, 0.922278, 0, -0.922278, 0, -0.386527, 0, 0, 1, 0, 0, 0, 0, 0, 1))
    light = InfiniteLight(
        world_bounds(bvh), 
        l_2_w, 
        Spectrum(1.0, 1.0, 1.0), 
        jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/teapot-full/textures/envmap.pfm"),
        true
    )
    push!(lights, light)

    # Instantiate a Filter
    filter = TriangleFilter(Pnt2(1.0, 1.0))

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
    world_to_camera = Mat4(
        -0.00561587, -0.488405, -0.872599, -0,
        -0, 0.872613, -0.488413, -0,
        -0.999984,0.00273835, 0.00489243, -0,
        -0.0423531, -2.39555, 27.8941, 1
    )
    C_t = Transformation(inv(world_to_camera))
    C = PerspectiveCamera(C_t, nothing, 0.0, 1.0, 0.0, 1e6, 20.114292, film)

    # Instantiate a Sampler
    S = SobolSampler(
        parsed_args["samples-per-pixel"],
        get_sample_bounds(film),
        Int8(2)
    )
    print("Using " * num2str(S.samples_per_pixel) * " samples per pixel\n")
    
    # Instantiate Scene
    print("There are " * num2str(length(lights)) * " lights in the scene\n")
    scene = Scene(lights, bvh)
    
    # Instantiate an Integrator (default: volpath)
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