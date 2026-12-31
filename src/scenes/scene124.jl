function make_scene124(parsed_args::Dict)::Tuple{AbstractIntegrator, Scene}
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
        jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/staircase2/textures/wood5.tga"), 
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
        jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/staircase2/textures/Tiles.tga"), 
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
        jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/staircase2/textures/Wallpaper.tga"), 
        false,
        nothing,
        0,
        true,
        8.0,
        Int8(0),
        1.0,
        true
    )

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

    mat_wood = Substrate(
        "mat_wood",
        texture01,
        ConstantTexture(spectrum_from_float(0.04, 0.04, 0.04)),
        ConstantTexture(0.1),
        ConstantTexture(0.1),
        nothing,
        false
    )
    push!(materials, mat_wood)

    mat_floortiles = Substrate(
        "mat_floortiles",
        texture02,
        ConstantTexture(spectrum_from_float(0.04, 0.04, 0.04)),
        ConstantTexture(0.01),
        ConstantTexture(0.01),
        nothing,
        false
    )
    push!(materials, mat_floortiles)

    mat_wall = Matte(
        "mat_wall",
        ConstantTexture(spectrum_from_float(.893289, .893289, .893289)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_wall)

    mat_wallpaper = Matte(
        "mat_wallpaper",
        texture03,
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_wallpaper)

    mat_spotholder = Matte(
        "mat_spotholder",
        ConstantTexture(spectrum_from_float(1.0, 1.0, 1.0)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_spotholder)

    mat_white = Matte(
        "mat_white",
        ConstantTexture(spectrum_from_float(1.0, 1.0, 1.0)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_white)

    mat_metal = Metal(
        "mat_metal",
        ConstantTexture(spectrum_from_float(1.65746, 0.880369, 0.521229)),   # eta
        ConstantTexture(spectrum_from_float(9.223869, 6.269523, 4.837001)),  # k
        nothing,                 # roughness: must be nothing when u/v are set
        ConstantTexture(0.1),    # u_roughness
        ConstantTexture(0.1),    # v_roughness
        nothing,                 # bump_map
        false                    # remap_roughness
    )
    push!(materials, mat_metal)

    mat_chrome = Metal(
        "mat_chrome",
        ConstantTexture(spectrum_from_float(4.369683, 2.916703, 1.654701)),   # eta
        ConstantTexture(spectrum_from_float(5.206434, 4.231365, 3.754947)),  # k
        nothing,                 # roughness: must be nothing when u/v are set
        ConstantTexture(0.1),    # u_roughness
        ConstantTexture(0.1),    # v_roughness
        nothing,                 # bump_map
        false                    # remap_roughness
    )
    push!(materials, mat_chrome)

    name_index = Dict(mat.name => i for (i, mat) in enumerate(materials))
    MATERIAL_REGISTRY[] = MaterialRegistry(materials, name_index)

    #########################
    #########################
    mat_dict = Dict{String, String}()

    mat_dict["Mesh008_ascii.obj"] = "mat_spotholder"
    mat_dict["Mesh004_ascii.obj"] = "mat_spotholder"
    mat_dict["Mesh003_ascii.obj"] = "mat_spotholder"
    mat_dict["Mesh006_ascii.obj"] = "mat_spotholder"
    mat_dict["Mesh013_ascii.obj"] = "mat_spotholder"

    mat_dict["Mesh012_ascii.obj"] = "mat_wall"
    mat_dict["Mesh000_ascii.obj"] = "mat_wall"
    mat_dict["Mesh009_ascii.obj"] = "mat_wall"

    mat_dict["Mesh010_ascii.obj"] = "mat_chrome"
    mat_dict["Mesh015_ascii.obj"] = "mat_chrome"
    mat_dict["Mesh002_ascii.obj"] = "mat_chrome"
    mat_dict["Mesh007_ascii.obj"] = "mat_chrome"

    mat_dict["Mesh005_ascii.obj"] = "mat_metal"

    mat_dict["Mesh001_ascii.obj"] = "mat_wood"
    mat_dict["Mesh016_ascii.obj"] = "mat_wood"
    mat_dict["Mesh017_ascii.obj"] = "mat_wood"

    mat_dict["Mesh018_ascii.obj"] = "mat_wallpaper"

    mat_dict["Mesh011_ascii.obj"] = "mat_floortiles"

    commented_out = ["Mesh0114_ascii.obj"] # --> Medium
    
    dirpath = jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/staircase2/models/")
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

    green_mi = MediumInterface(
        HomogenousMedium(spectrum_from_float(0.5, 0.2, 0.4), spectrum_from_float(0.0, 0.0, 0.0)),
        nothing
    )
    objects = parse_obj(
        jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/staircase2/models/Mesh014_ascii.obj"),
        Translate(Pnt3(0,0,0)),
        false,
        false,
        nothing
    )
    for object in objects
        for mesh in object
            push!(primitives, Primitive(mesh, "mat_glass", nothing))
            push!(primitives, Primitive(mesh, nothing, nothing, green_mi))
        end
    end

    disk_t = Transformation(Mat4(
        1, -1.50996e-7, -1.50996e-7, 0,
        1.50996e-7, 1, 8.74227e-8, 0,
        1.50996e-7, -8.74228e-8, 1,
        0, 1.80703, 5.61029, 1.498, 1
    ))
    disk = Disk(
        disk_t,
        0.0,
        0.104916,
        0.0,
        360.0,
        false,
        false
    )
    area_light = DiffuseAreaLight(spectrum_from_float(1.5, 1.5, 1.5), disk, false)
    push!(lights, area_light)
    push!(primitives, Primitive(disk, "mat_white", area_light))

    disk_t = Transformation(Mat4(
        1, -1.50996e-7, -1.50996e-7, 0,
        1.50996e-7, 1, 8.74228e-8, 0,
        1.50996e-7, -8.74228e-8, 1, 0,
        -4.82824, 5.61029, 1.498, 1
    ))
    disk = Disk(
        disk_t,
        0.0,
        0.104916,
        0.0,
        360.0,
        false,
        false
    )
    area_light = DiffuseAreaLight(spectrum_from_float(1.5, 1.5, 1.5), disk, false)
    push!(lights, area_light)
    push!(primitives, Primitive(disk, "mat_white", area_light))

    disk_t = Transformation(Mat4(
        1, -1.50996e-7, -1.50996e-7, 0,
        1.50996e-7, 1, 8.74227e-8, 0,
        1.50996e-7, -8.74228e-8, 1, 0,
        -8.14588, 5.61029, 1.498, 1
    ))
    disk = Disk(
        disk_t,
        0.0,
        0.104916,
        0.0,
        360.0,
        false,
        false
    )
    area_light = DiffuseAreaLight(spectrum_from_float(1.5, 1.5, 1.5), disk, false)
    push!(lights, area_light)
    push!(primitives, Primitive(disk, "mat_white", area_light))

    disk_t = Transformation(Mat4(
        1, -1.50996e-7, -1.50996e-7, 0, 
        1.50996e-7, 1, 8.74227e-8, 0,
        1.50996e-7, -8.74228e-8, 1, 0,
        -11.4635, 5.61029, 1.498, 1
    ))
    disk = Disk(
        disk_t,
        0.0,
        0.104916,
        0.0,
        360.0,
        false,
        false
    )
    area_light = DiffuseAreaLight(spectrum_from_float(1.5, 1.5, 1.5), disk, false)
    push!(lights, area_light)
    push!(primitives, Primitive(disk, "mat_white", area_light))


    light_dict = Dict(
        # four small quads, facing +z (reordered)
        "small_1" => (
            L = spectrum_from_float(1.5, 1.5, 1.5),
            verts = Pnt3[
                Pnt3(-4.85856, 5.61051, -2.99324), Pnt3(-4.99564, 5.61051, -2.99324),
                Pnt3(-4.99564, 5.47343, -2.99324), Pnt3(-4.85856, 5.47343, -2.99324)
            ]
        ),
        "small_2" => (
            L = spectrum_from_float(1.5, 1.5, 1.5),
            verts = Pnt3[
                Pnt3(-2.27376, 4.03771, -2.99324), Pnt3(-2.41084, 4.03771, -2.99324),
                Pnt3(-2.41084, 3.90063, -2.99324), Pnt3(-2.27376, 3.90063, -2.99324)
            ]
        ),
        "small_3" => (
            L = spectrum_from_float(1.5, 1.5, 1.5),
            verts = Pnt3[
                Pnt3(0.16807, 2.58933, -2.99324), Pnt3(0.03099, 2.58933, -2.99324),
                Pnt3(0.03099, 2.45225, -2.99324), Pnt3(0.16807, 2.45225, -2.99324)
            ]
        ),
        "small_4" => (
            L = spectrum_from_float(1.5, 1.5, 1.5),
            verts = Pnt3[
                Pnt3(2.61918, 1.1688, -2.99324), Pnt3(2.4821, 1.1688, -2.99324),
                Pnt3(2.4821, 1.03172, -2.99324), Pnt3(2.61918, 1.03172, -2.99324)
            ]
        ),
        # large tilted quad, facing down and -z (original order)
        "large_tilted" => (
            L = spectrum_from_float(1.598913, 1.598913, 1.598913),
            verts = Pnt3[
                Pnt3(-13.0774, 8.46932, 4.35663), Pnt3(-13.0774, 11.385, 3.41418),
                Pnt3(-0.083652, 11.385, 3.41418), Pnt3(-0.083652, 8.46932, 4.35663)
            ]
        ),
        # warm quad, facing -z (original order)
        "warm_back" => (
            L = spectrum_from_float(4.575005, 3.590758, 1.549771),
            verts = Pnt3[
                Pnt3(-5.62738, 5.07771, 3.44375), Pnt3(0.835596, 5.07771, 3.44375),
                Pnt3(0.835596, -0.0414891, 3.44375), Pnt3(-5.62738, -0.0414891, 3.44375)
            ]
        ),
        # warm quad, facing +x (reordered)
        "warm_side" => (
            L = spectrum_from_float(4.575005, 3.590758, 1.549771),
            verts = Pnt3[
                Pnt3(-14.0938, 0.0809031, 0.0890168), Pnt3(-14.0938, 4.98968, 0.089017),
                Pnt3(-14.0938, 4.98968, 2.99816), Pnt3(-14.0938, 0.0809031, 2.99816)
            ]
        ),
        # low quad, facing up (reordered)
        "low_up" => (
            L = spectrum_from_float(3.265813, 3.265813, 3.265813),
            verts = Pnt3[
                Pnt3(-4.61443, -2.85631, 0.210778), Pnt3(1.74718, -2.85631, 0.210778),
                Pnt3(1.74718, -2.85631, -2.85345), Pnt3(-4.61443, -2.85631, -2.85345)
            ]
        )
    )

    for (_, quad) in light_dict
        tris = construct_triangle_mesh(
            ShapeCore(),
            2,
            quad.verts,
            Int64[0, 1, 2, 0, 2, 3] .+ 1,
            nothing, nothing,
            nothing, nothing,
            nothing
        )
        for tri in tris
            area_light = DiffuseAreaLight(quad.L, tri, false)
            push!(lights, area_light)
            push!(primitives, Primitive(tri, "mat_white", area_light))
        end
    end

    # instantiate accelerator
    print("\nThere are " * num2str(length(primitives)) * " objects in the scene, building BVH\n")
    @time bvh = BVH(primitives)
    print("Done building BVH\n")

    l_2_w = Translate(Pnt3(0,0,0))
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
        0.435523, -4.21474e-8, -0.900177, -0,
        -0,        1,          -4.68212e-8, -0,
        -0.900177, -2.03917e-8, -0.435524, -0,
        -0.711083, -1.65163, 7.33425, 1
    )
    C_t = Transformation(inv(world_to_camera))
    C = PerspectiveCamera(C_t, nothing, 0.0, 1.0, 0.0, 1e6, 70.0, film)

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