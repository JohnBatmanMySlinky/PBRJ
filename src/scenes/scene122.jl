function make_scene122(parsed_args::Dict)::Tuple{AbstractIntegrator, Scene}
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

    texture01 = ImageTexture(
        UVMapping2D(), 
        jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/classroom/textures/wood1.tga"), 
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
        jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/classroom/textures/wood2.tga"), 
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
        jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/classroom/textures/blackboard.tga"), 
        false,
        nothing,
        0,
        true,
        8.0,
        Int8(0),
        1.0,
        true
    )

    mat_walls = Matte(
        "mat_walls",
        ConstantTexture(spectrum_from_float(0.654071, 0.67408, 0.8)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_walls)

    mat_lectern = Matte(
        "mat_lectern",
        texture01,
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_lectern)

    mat_flagred = Matte(
        "mat_flagred",
        ConstantTexture(spectrum_from_float(0.8, 0.008214, 0.8)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_flagred)

    mat_flagwhite = Matte(
        "mat_flagwhite",
        ConstantTexture(spectrum_from_float(1.0, 1.0, 1.0)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_flagwhite)

    mat_flagbase = Matte(
        "mat_flagbase",
        ConstantTexture(spectrum_from_float(0.779661, 0.653162, 0.349188)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_flagbase)

    mat_chalkholder = Matte(
        "mat_chalkholder",
        ConstantTexture(spectrum_from_float(0.8, 0.644901, 0.412119)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_chalkholder)

    mat_projectorscreen = Matte(
        "mat_projectorscreen",
        ConstantTexture(spectrum_from_float(1.0, 1.0, 1.0)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_projectorscreen)

    mat_stickynote = Matte(
        "mat_stickynote",
        ConstantTexture(spectrum_from_float(0.612066, 0.612066, 0.612066)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_stickynote)

    mat_whiteboard = Matte(
        "mat_whiteboard",
        ConstantTexture(spectrum_from_float(1.0, 1.0, 1.0)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_whiteboard)

    mat_stickynote7 = Matte(
        "mat_stickynote7",
        ConstantTexture(spectrum_from_float(0.612066, 0.612066, 0.612066)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_stickynote7)

    mat_stickynote8 = Matte(
        "mat_stickynote8",
        ConstantTexture(spectrum_from_float(0.612066, 0.612066, 0.612066)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_stickynote8)

    mat_bin2 = Matte(
        "mat_bin2",
        ConstantTexture(spectrum_from_float(0.8, 0.717509, 0.190456)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_bin2)

    mat_boxes2 = Matte(
        "mat_boxes2",
        ConstantTexture(spectrum_from_float(0.8, 0.791642, 0.388399)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_boxes2)

    mat_boxes1 = Matte(
        "mat_boxes1",
        ConstantTexture(spectrum_from_float(0.64, 0.472188, 0.319233)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_boxes1)

    mat_stickynote4 = Matte(
        "mat_stickynote4",
        ConstantTexture(spectrum_from_float(0.612066, 0.612066, 0.612066)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_stickynote4)

    mat_whiteboard2 = Matte(
        "mat_whiteboard2",
        ConstantTexture(spectrum_from_float(0.79311, 0.79311, 0.79311)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_whiteboard2)

    mat_bluepencil = Matte(
        "mat_bluepencil",
        ConstantTexture(spectrum_from_float(0.0, 0.030764, 0.8)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_bluepencil)

    mat_greenpencil = Matte(
        "mat_greenpencil",
        ConstantTexture(spectrum_from_float(0.145676, 0.64, 0.0)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_greenpencil)

    mat_redpencil = Matte(
        "mat_redpencil",
        ConstantTexture(spectrum_from_float(0.626651, 0.0, 0.0)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_redpencil)

    mat_bookshelf = Matte(
        "mat_bookshelf",
        ConstantTexture(spectrum_from_float(0.491301, 0.305177, 0.8)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_bookshelf)

    mat_hallway = Matte(
        "mat_hallway",
        ConstantTexture(spectrum_from_float(0.784314, 0.784314, 0.784314)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_hallway)

    mat_ceilinglight = Plastic(
        "mat_ceilinglight",
        ConstantTexture(spectrum_from_float(0.647814, 0.647814, 0.647814)),  # Kd
        ConstantTexture(spectrum_from_float(1.0)),                           # Ks
        ConstantTexture(0.1),    # roughness
        nothing,                 # u_roughness
        nothing,                 # v_roughness
        nothing,                 # bump_map
        false                    # remap_roughness
    )
    push!(materials, mat_ceilinglight)

    mat_black = Matte(
        "mat_black",
        ConstantTexture(spectrum_from_float(0.00631, 0.00631, 0.00631)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_black)

    mat_blackplastic = Plastic(
        "mat_blackplastic",
        ConstantTexture(spectrum_from_float(0.00631, 0.00631, 0.00631)),  # Kd
        ConstantTexture(spectrum_from_float(1.0)),                        # Ks
        ConstantTexture(0.1),    # roughness
        nothing,                 # u_roughness
        nothing,                 # v_roughness
        nothing,                 # bump_map
        false                    # remap_roughness
    )
    push!(materials, mat_blackplastic)

    mat_projector = Matte(
        "mat_projector",
        ConstantTexture(spectrum_from_float(0.00631, 0.00631, 0.00631)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_projector)

    mat_screenends = Matte(
        "mat_screenends",
        ConstantTexture(spectrum_from_float(0.028991, 0.028991, 0.028991)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_screenends)

    mat_foameraser = Matte(
        "mat_foameraser",
        ConstantTexture(spectrum_from_float(0.684615, 0.684615, 0.684615)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_foameraser)

    mat_whiteboard3 = Plastic(
        "mat_whiteboard3",
        ConstantTexture(spectrum_from_float(0.908, 0.908, 0.908)),  # Kd, v4 reflectance = 1.0
        ConstantTexture(spectrum_from_float(1.0)),                  # Ks
        ConstantTexture(0.05),   # roughness
        nothing,                 # u_roughness
        nothing,                 # v_roughness
        nothing,                 # bump_map
        false                    # remap_roughness
    )
    push!(materials, mat_whiteboard3)

    mat_chairwood = Plastic(
        "mat_chairwood",
        texture02,                              # Kd, must be an AbstractTexture{Spectrum}
        ConstantTexture(spectrum_from_float(1.0)),   # Ks
        ConstantTexture(0.05),   # roughness
        nothing,                 # u_roughness
        nothing,                 # v_roughness
        nothing,                 # bump_map
        false                    # remap_roughness
    )
    push!(materials, mat_chairwood)

    mat_chairframe = Metal(
        "mat_chairframe",
        ConstantTexture(spectrum_from_float(1.65746, 0.880369, 0.521229)),   # eta
        ConstantTexture(spectrum_from_float(9.223869, 6.269523, 4.837001)),  # k
        nothing,                 # roughness: nothing when u/v are set
        ConstantTexture(0.1),    # u_roughness
        ConstantTexture(0.1),    # v_roughness
        nothing,                 # bump_map
        false                    # remap_roughness
    )
    push!(materials, mat_chairframe)

    mat_chairstainless = Metal(
        "mat_chairstainless",
        ConstantTexture(spectrum_from_float(1.65746, 0.880369, 0.521229)),   # eta
        ConstantTexture(spectrum_from_float(9.223869, 6.269523, 4.837001)),  # k
        nothing,                 # roughness
        ConstantTexture(0.001),  # u_roughness, v4 default is 0
        ConstantTexture(0.001),  # v_roughness
        nothing,                 # bump_map
        false                    # remap_roughness
    )
    push!(materials, mat_chairstainless)

    mat_floor = Matte(
        "mat_floor",
        ConstantTexture(spectrum_from_float(0.659224, 0.592438, 0.517401)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_floor)

    mat_woodframe = Matte(
        "mat_woodframe",
        texture03,
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_woodframe)

    mat_flourescenttube = Plastic(
        "mat_flourescenttube",
        ConstantTexture(spectrum_from_float(0.353, 0.353, 0.353)),  # Kd = coat_kd(0.612066)
        ConstantTexture(spectrum_from_float(1.0)),                  # Ks
        ConstantTexture(0.001),  # roughness
        nothing,                 # u_roughness
        nothing,                 # v_roughness
        nothing,                 # bump_map
        false                    # remap_roughness
    )
    push!(materials, mat_flourescenttube)

    mat_whiteboardframe = Matte(
        "mat_whiteboardframe",
        ConstantTexture(spectrum_from_float(0.056173, 0.056173, 0.056173)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_whiteboardframe)

    mat_stickynote3 = Matte(
        "mat_stickynote3",
        ConstantTexture(spectrum_from_float(0.612066, 0.612066, 0.612066)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_stickynote3)

    mat_stickynote5 = Matte(
        "mat_stickynote5",
        ConstantTexture(spectrum_from_float(0.612066, 0.612066, 0.612066)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_stickynote5)

    mat_stickynote6 = Matte(
        "mat_stickynote6",
        ConstantTexture(spectrum_from_float(0.612066, 0.612066, 0.612066)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_stickynote6)

    mat_speakers = Matte(
        "mat_speakers",
        ConstantTexture(spectrum_from_float(0.03598, 0.03598, 0.03598)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_speakers)

    mat_wall = Matte(
        "mat_wall",
        ConstantTexture(spectrum_from_float(0.450837, 0.453663, 0.499605)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_wall)

    mat_windowframe = Metal(
        "mat_windowframe",
        ConstantTexture(spectrum_from_float(1.65746, 0.880369, 0.521229)),   # eta
        ConstantTexture(spectrum_from_float(9.223869, 6.269523, 4.837001)),  # k
        nothing,                 # roughness
        ConstantTexture(0.1),    # u_roughness
        ConstantTexture(0.1),    # v_roughness
        nothing,                 # bump_map
        false                    # remap_roughness
    )
    push!(materials, mat_windowframe)

    mat_bin1 = Matte(
        "mat_bin1",
        ConstantTexture(spectrum_from_float(0.327125, 0.578596, 0.280561)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_bin1)

    mat_rubber = Matte(
        "mat_rubber",
        ConstantTexture(spectrum_from_float(0.687031, 0.715465, 0.560499)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_rubber)

    mat_fluorescenttube = Plastic(
        "mat_fluorescenttube",
        ConstantTexture(spectrum_from_float(0.353, 0.353, 0.353)),  # Kd = coat_kd(0.612066)
        ConstantTexture(spectrum_from_float(1.0)),                  # Ks
        ConstantTexture(0.001),  # roughness
        nothing,                 # u_roughness
        nothing,                 # v_roughness
        nothing,                 # bump_map
        false                    # remap_roughness
    )
    push!(materials, mat_fluorescenttube)

    mat_stickynote1 = Matte(
        "mat_stickynote1",
        ConstantTexture(spectrum_from_float(0.612066, 0.612066, 0.612066)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_stickynote1)

    mat_stickynote2 = Matte(
        "mat_stickynote2",
        ConstantTexture(spectrum_from_float(0.612066, 0.612066, 0.612066)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_stickynote2)

    name_index = Dict(mat.name => i for (i, mat) in enumerate(materials))
    MATERIAL_REGISTRY[] = MaterialRegistry(materials, name_index)

    #########################
    #########################
    mat_dict = Dict{String, String}()

    mat_dict["Mesh023_ascii.obj"] = "mat_walls"
    mat_dict["Mesh027_ascii.obj"] = "mat_walls"
    mat_dict["Mesh036_ascii.obj"] = "mat_walls"
    mat_dict["Mesh040_ascii.obj"] = "mat_walls"
    mat_dict["Mesh042_ascii.obj"] = "mat_walls"

    mat_dict["Mesh048_ascii.obj"] = "mat_fluorescenttube"
    mat_dict["Mesh038_ascii.obj"] = "mat_fluorescenttube"

    mat_dict["Mesh062_ascii.obj"] = "mat_ceilinglight"

    mat_dict["Mesh022_ascii.obj"] = "mat_black"
    mat_dict["Mesh028_ascii.obj"] = "mat_black"
    mat_dict["Mesh029_ascii.obj"] = "mat_black"
    mat_dict["Mesh051_ascii.obj"] = "mat_black"
    mat_dict["Mesh057_ascii.obj"] = "mat_black"
    mat_dict["Mesh061_ascii.obj"] = "mat_black"
    mat_dict["Mesh077_ascii.obj"] = "mat_black"

    mat_dict["Mesh052_ascii.obj"] = "mat_blackplastic"

    mat_dict["Mesh031_ascii.obj"] = "mat_projector"
    mat_dict["Mesh030_ascii.obj"] = "mat_projector"

    mat_dict["Mesh047_ascii.obj"] = "mat_bin2"

    mat_dict["Mesh033_ascii.obj"] = "mat_whiteboard"

    mat_dict["Mesh076_ascii.obj"] = "mat_projectorscreen"

    mat_dict["Mesh050_ascii.obj"] = "mat_screenends"

    mat_dict["Mesh055_ascii.obj"] = "mat_flagbase"

    mat_dict["Mesh053_ascii.obj"] = "mat_foameraser"

    mat_dict["Mesh058_ascii.obj"] = "mat_chalkholder"

    mat_dict["Mesh060_ascii.obj"] = "mat_chairwood"
    mat_dict["Mesh037_ascii.obj"] = "mat_chairwood"
    mat_dict["Mesh067_ascii.obj"] = "mat_chairwood"
    mat_dict["Mesh073_ascii.obj"] = "mat_chairwood"
    mat_dict["Mesh024_ascii.obj"] = "mat_chairwood"
    mat_dict["Mesh041_ascii.obj"] = "mat_chairwood"
    mat_dict["Mesh069_ascii.obj"] = "mat_chairwood"

    mat_dict["Mesh063_ascii.obj"] = "mat_chairstainless"

    mat_dict["Mesh064_ascii.obj"] = "mat_chairframe"

    mat_dict["Mesh026_ascii.obj"] = "mat_rubber"

    mat_dict["Mesh043_ascii.obj"] = "mat_woodframe"

    mat_dict["Mesh072_ascii.obj"] = "mat_whiteboard2"
    mat_dict["Mesh046_ascii.obj"] = "mat_whiteboard2"

    mat_dict["Mesh045_ascii.obj"] = "mat_stickynote1"

    mat_dict["Mesh044_ascii.obj"] = "mat_stickynote2"

    mat_dict["Mesh059_ascii.obj"] = "mat_redpencil"
    mat_dict["Mesh074_ascii.obj"] = "mat_redpencil"

    mat_dict["Mesh008_ascii.obj"] = "mat_bluepencil"
    mat_dict["Mesh070_ascii.obj"] = "mat_bluepencil"
    mat_dict["Mesh012_ascii.obj"] = "mat_bluepencil"

    mat_dict["Mesh009_ascii.obj"] = "mat_greenpencil"
    mat_dict["Mesh010_ascii.obj"] = "mat_greenpencil"
    mat_dict["Mesh011_ascii.obj"] = "mat_greenpencil"
    mat_dict["Mesh078_ascii.obj"] = "mat_greenpencil"

    mat_dict["Mesh021_ascii.obj"] = "mat_whiteboard3"

    mat_dict["Mesh018_ascii.obj"] = "mat_whiteboardframe"

    mat_dict["Mesh017_ascii.obj"] = "mat_lectern"
    mat_dict["Mesh066_ascii.obj"] = "mat_lectern"
    mat_dict["Mesh056_ascii.obj"] = "mat_lectern"
    mat_dict["Mesh016_ascii.obj"] = "mat_lectern"
    mat_dict["Mesh015_ascii.obj"] = "mat_lectern"
    mat_dict["Mesh014_ascii.obj"] = "mat_lectern"

    mat_dict["Mesh054_ascii.obj"] = "mat_woodframe"

    mat_dict["Mesh065_ascii.obj"] = "mat_bookshelf"

    mat_dict["Mesh032_ascii.obj"] = "mat_stickynote3"

    mat_dict["Mesh007_ascii.obj"] = "mat_stickynote4"

    mat_dict["Mesh075_ascii.obj"] = "mat_stickynote5"

    mat_dict["Mesh071_ascii.obj"] = "mat_stickynote6"

    mat_dict["Mesh039_ascii.obj"] = "mat_stickynote7"

    mat_dict["Mesh006_ascii.obj"] = "mat_stickynote8"

    mat_dict["Mesh013_ascii.obj"] = "mat_flagred"

    mat_dict["Mesh005_ascii.obj"] = "mat_flagwhite"

    mat_dict["Mesh003_ascii.obj"] = "mat_speakers"

    mat_dict["Mesh020_ascii.obj"] = "mat_flourescenttube"

    mat_dict["Mesh002_ascii.obj"] = "mat_ceilinglight"

    mat_dict["Mesh019_ascii.obj"] = "mat_wall"

    mat_dict["Mesh068_ascii.obj"] = "mat_windowframe"

    mat_dict["Mesh001_ascii.obj"] = "mat_bin1"


    commented_out = [
        "Mesh049_ascii.obj", "Mesh035_ascii.obj", 
        "Mesh035_ascii.obj", "Mesh035_ascii.obj", 
        "Mesh035_ascii.obj"
    ]
    
    dirpath = jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/classroom/models/")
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
        jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/classroom/models/Mesh049_ascii.obj"),
        Transformation(Mat4(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, -0.0734223, 0, 1)),
        false,
        false,
        nothing
    )
    for object in objects
        for mesh in object
            push!(primitives, Primitive(mesh, "mat_boxes1", nothing))
        end
    end

    objects = parse_obj(
        jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/classroom/models/Mesh035_ascii.obj"),
        Transformation(Mat4(11.6517, 0, 0, 0, 0, 11.6517, 0, 0, 0, 0, 11.6517, 0, 0, 0, 0, 1)),
        false,
        false,
        nothing
    )
    for object in objects
        for mesh in object
            push!(primitives, Primitive(mesh, "mat_floor", nothing))
        end
    end

    objects = parse_obj(
        jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/classroom/models/Mesh004_ascii.obj"),
        Transformation(Mat4(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, -0.0734223, 0, 1)),
        false,
        false,
        nothing
    )
    for object in objects
        for mesh in object
            push!(primitives, Primitive(mesh, "mat_boxes1", nothing))
        end
    end

    objects = parse_obj(
        jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/classroom/models/Mesh034_ascii.obj"),
        Transformation(Mat4(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, -0.0734223, 0, 1)),
        false,
        false,
        nothing
    )
    for object in objects
        for mesh in object
            push!(primitives, Primitive(mesh, "mat_boxes2", nothing))
        end
    end

    objects = parse_obj(
        jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/classroom/models/Mesh000_ascii.obj"),
        Transformation(Mat4(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, -0.0734223, 0, 1)),
        false,
        false,
        nothing
    )
    for object in objects
        for mesh in object
            push!(primitives, Primitive(mesh, "mat_boxes1", nothing))
        end
    end

    # instantiate accelerator
    print("\nThere are " * num2str(length(primitives)) * " objects in the scene, building BVH\n")
    @time bvh = BVH(primitives)
    print("Done building BVH\n")

    
    wb = world_bounds(bvh)
    world_center, world_radius = bounding_sphere(wb)
    distance_light = DistantLight(
        spectrum_from_float(10.0, 10.0, 10.0),
        Vec3(-0.865804, 0.416766, -0.276929),
        Vec3(0,0,0),
        world_center,
        world_radius,
        Translate(Pnt3(0,0,0))
    )
    push!(lights, distance_light)

    l_2_w = Transformation(Mat4(-1, 0, 8.74228e-8, 0, -8.74228e-8, 0, -1, 0, 0, 1, 0, 0, 0, 0, 0, 1))
    light = InfiniteLight(
        world_bounds(bvh), 
        l_2_w, 
        Spectrum(1.0, 1.0, 1.0), 
        jmfp("/Users/johnmyslinski/random_stuff/pbrt-v4-scenes/bunny-cloud/textures/sky.exr"),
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
    world_to_camera = Mat4(
        0.988479, -0.00428443, 0.151294, -0,
        -0, 0.999599, 0.0283071, -0,
        0.151355, 0.027981, -0.988083, -0,
        0.780055, -1.44302, 6.03615, 1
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