function make_scene121(parsed_args::Dict)::Tuple{AbstractIntegrator, Scene}
    primitives = Primitive[]
    lights = AbstractLight[]
    materials = AbstractMaterial[]

    # MATERIALS
    texture01 = ImageTexture(
        UVMapping2D(), 
        jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/veach-ajar/textures/landscape-with-a-lake.tga"), 
        false,
        nothing,
        0,
        true,
        8.0,
        Int8(0),
        1.0,
        true
    )
    texture02 = ImageTexture(
        UVMapping2D(), 
        jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/veach-ajar/textures/GoodTextures_005844.tga"), 
        false,
        nothing,
        0,
        true,
        8.0,
        Int8(0),
        1.0,
        true
    )
    texture03 = ImageTexture(
        UVMapping2D(), 
        jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/veach-ajar/textures/cherry-wood-texture.tga"), 
        false,
        nothing,
        0,
        true,
        8.0,
        Int8(0),
        1.0,
        true
    )

    mat_landscape = Matte(
        "mat_landscape",
        texture01,
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_landscape)

    mat_table = Matte(
        "mat_table",
        texture01,
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_table)

    mat_door = Matte(
        "mat_door",
        texture03,
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_door)

    mat_doorhandle = Metal(
        "mat_doorhandle",
        ConstantTexture(spectrum_from_float(1.65746, 0.880369, 0.521229)),   # eta
        ConstantTexture(spectrum_from_float(9.223869, 6.269523, 4.837001)),  # k
        nothing,                 # roughness: nothing when u/v are set
        ConstantTexture(0.25),    # u_roughness
        ConstantTexture(0.25),    # v_roughness
        nothing,                 # bump_map
        false                    # remap_roughness
    )
    push!(materials, mat_doorhandle)

    mat_diffuse = Matte(
        "mat_diffuse",
        ConstantTexture(spectrum_from_float(0.8, 0.8, 0.8)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_diffuse)

    mat_floor = Metal(
        "mat_floor",
        ConstantTexture(spectrum_from_float(1.65746, 0.880369, 0.521229)),   # eta
        ConstantTexture(spectrum_from_float(9.223869, 6.269523, 4.837001)),  # k
        nothing,                 # roughness: nothing when u/v are set
        ConstantTexture(0.1),    # u_roughness
        ConstantTexture(0.1),    # v_roughness
        nothing,                 # bump_map
        false                    # remap_roughness
    )
    push!(materials, mat_floor)

    mat_doorframe = Matte(
        "mat_doorframe",
        ConstantTexture(spectrum_from_float(0.247059, 0.168627, 0.090196)),
        ConstantTexture(0.0),
        nothing,
    )
    push!(materials, mat_doorframe)

    mat_pictureframe = Matte(
        "mat_pictureframe",
        ConstantTexture(spectrum_from_float(0.258824, 0.207843, 0.145098)),
        ConstantTexture(0.0),
        nothing,
    )
    push!(materials, mat_pictureframe)

    mat_hinge = Metal(
        "mat_hinge",
        ConstantTexture(spectrum_from_float(1.65746, 0.880369, 0.521229)),   # eta
        ConstantTexture(spectrum_from_float(9.223869, 6.269523, 4.837001)),  # k
        nothing,                 # roughness: nothing when u/v are set
        ConstantTexture(0.1),    # u_roughness
        ConstantTexture(0.1),    # v_roughness
        nothing,                 # bump_map
        false                    # remap_roughness
    )
    push!(materials, mat_hinge)

    mat_light = Matte(
        "mat_light",
        ConstantTexture(spectrum_from_float(0.0, 0.0, 0.0)),
        ConstantTexture(0.0),
        nothing,
    )
    push!(materials, mat_light)

    mat_glass = Glass(
        "mat_glass",
        ConstantTexture(spectrum_from_float(1.0)),
        ConstantTexture(spectrum_from_float(1.0)),
        ConstantTexture(0.0),
        ConstantTexture(0.0),
        ConstantTexture(1.5),
        nothing,
        false
    )
    push!(materials, mat_glass)

    mat_pot2 = Metal(
        "mat_pot2",
        ConstantTexture(spectrum_from_float(1.65746, 0.880369, 0.521229)),   # eta
        ConstantTexture(spectrum_from_float(9.223869, 6.269523, 4.837001)),  # k
        nothing,                 # roughness: nothing when u/v are set
        ConstantTexture(0.15),    # u_roughness
        ConstantTexture(0.15),    # v_roughness
        nothing,                 # bump_map
        false                    # remap_roughness
    )
    push!(materials, mat_pot2)

    mat_pot3 = Matte(
        "mat_pot3",
        ConstantTexture(spectrum_from_float(0.8, 0.8, 0.8)),
        ConstantTexture(0.0),
        nothing,
    )
    push!(materials, mat_pot3)

    name_index = Dict(mat.name => i for (i, mat) in enumerate(materials))
    MATERIAL_REGISTRY[] = MaterialRegistry(materials, name_index)

    #########################
    #########################
    mat_dict = Dict{String, String}()

    mat_dict["Mesh008_ascii.obj"] = "mat_landscape"

    mat_dict["Mesh013_ascii.obj"] = "mat_pictureframe"

    mat_dict["Mesh015_ascii.obj"] = "mat_doorhandle"

    mat_dict["Mesh010_ascii.obj"] = "mat_hinge"
    mat_dict["Mesh012_ascii.obj"] = "mat_hinge"
    mat_dict["Mesh016_ascii.obj"] = "mat_hinge"

    mat_dict["Mesh006_ascii.obj"] = "mat_door"

    mat_dict["Mesh005_ascii.obj"] = "mat_doorframe"

    mat_dict["Mesh001_ascii.obj"] = "mat_glass"
    mat_dict["Mesh002_ascii.obj"] = "mat_glass"
    mat_dict["Mesh003_ascii.obj"] = "mat_glass"
    mat_dict["Mesh007_ascii.obj"] = "mat_glass"
    mat_dict["Mesh014_ascii.obj"] = "mat_glass"

    mat_dict["Mesh004_ascii.obj"] = "mat_table"


    commented_out = [
        "Mesh011_ascii.obj",
        "Mesh000_ascii.obj",
        "Mesh009_ascii.obj"
    ]
    
    dirpath = jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/veach-ajar/models/")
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
        jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/veach-ajar/models/Mesh011_ascii.obj"),
        Transformation(Mat4(1.8, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 2.3, 0, 0, 1)),
        false,
        false,
        nothing
    )

    light_tris = construct_triangle_mesh(
        ShapeCore(),
        2,
        Pnt3[
            Pnt3(-5.16954, 2.82792, -4.44377), Pnt3(-3.70865, 2.82792, -4.44377),
            Pnt3(-3.70865, 0.185195, -4.44377), Pnt3(-5.16954, 0.185195, -4.44377)
        ],
        Int64[0, 1, 2, 0, 2, 3] .+ 1,
        nothing, nothing,
        nothing, nothing,
        nothing
    )
    light_L = spectrum_from_float(1000.0, 1000.0, 1000.0)
    for tri in light_tris
        area_light = DiffuseAreaLight(light_L, tri, false)
        push!(lights, area_light)
        push!(primitives, Primitive(tri, "mat_light", area_light))
    end

    asdf = [
        ("Mesh009_ascii.obj", "mat_pot2", Mat4(-0.0757886, 0, 0.0468591, 0, 0, 0.0891049, 0, 0, -0.0468591, 0, -0.0757886, 0, -1.95645, 0.648205, -1.77687, 1)),
        ("Mesh000_ascii.obj", "mat_pot2", Mat4(-0.0757886, 0, 0.0468591, 0, 0, 0.0891049, 0, 0, -0.0468591, 0, -0.0757886, 0, -1.95645, 0.648205, -1.77687, 1)),

        ("Mesh009_ascii.obj", "mat_pot3", Mat4(-0.0891049, 0, -7.7898e-9, 0, 0, 0.0891049, 0, 0, 7.7898e-9, 0, -0.0891049, 0, -1.95645, 0.648205, -2.67687, 1)),
        ("Mesh000_ascii.obj", "mat_pot3", Mat4(-0.0891049, 0, -7.7898e-9, 0, 0, 0.0891049, 0, 0, 7.7898e-9, 0, -0.0891049, 0, -1.95645, 0.648205, -2.67687, 1)),

        ("Mesh009_ascii.obj", "mat_glass", Mat4(-0.0837611, 0, -0.0303939, 0, 0, 0.0891049, 0, 0, 0.0303939, 0, -0.0837611, 0, -1.95645, 0.651268, -3.57687, 1)),
        ("Mesh000_ascii.obj", "mat_glass", Mat4(-0.0837611, 0, -0.0303939, 0, 0, 0.0891049, 0, 0, 0.0303939, 0, -0.0837611, 0, -1.95645, 0.651268, -3.57687, 1)),
        
    ]
    for (mesh, mat, tr) in asdf
        objects = parse_obj(
            jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/veach-ajar/models/" * mesh),
            Transformation(tr),
            false,
            false,
            nothing
        )
        for object in objects
            for tri in object
                push!(primitives, Primitive(tri, mat, nothing))
            end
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
    world_to_camera = Mat4(
        0.137285, -0.0319925, -0.990015, -0,
        -0, 0.999478, -0.0322983, -0,
        -0.990531, -0.00443405, -0.137212, -0,
        -2.84124, -1.49616, 3.74927, 1
    )
    C_t = Transformation(inv(world_to_camera))
    C = PerspectiveCamera(C_t, nothing, 0.0, 1.0, 0.0, 1e6, 35.9834, film)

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