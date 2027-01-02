function make_scene125(parsed_args::Dict)::Tuple{AbstractIntegrator, Scene}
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

    mat_diffuse = Matte(
        "mat_diffuse",
        ConstantTexture(spectrum_from_float(.5, .5, .5)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_diffuse)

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

    mat_lamp = Metal(
        "mat_lamp",
        ConstantTexture(spectrum_from_float(2.865601, 2.119182, 1.940077)),  # eta
        ConstantTexture(spectrum_from_float(3.032326, 2.056108, 1.616293)),  # k
        nothing,                  # roughness: must be nothing when u/v are set
        ConstantTexture(0.25),    # u_roughness
        ConstantTexture(0.25),    # v_roughness
        nothing,                  # bump_map
        false                     # remap_roughness
    )
    push!(materials, mat_lamp)

    mat_wood = Matte(
        "mat_wood",
        ConstantTexture(spectrum_from_float(0.32963, 0.257976, 0.150292)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_wood)

    name_index = Dict(mat.name => i for (i, mat) in enumerate(materials))
    MATERIAL_REGISTRY[] = MaterialRegistry(materials, name_index)

    #########################
    #########################
    mat_dict = Dict{String, String}()

    mat_dict["Mesh004_ascii.obj"] = "mat_diffuse"
    mat_dict["Mesh008_ascii.obj"] = "mat_diffuse"
    mat_dict["Mesh003_ascii.obj"] = "mat_diffuse"
    mat_dict["Mesh006_ascii.obj"] = "mat_diffuse"
    mat_dict["Mesh009_ascii.obj"] = "mat_diffuse"
    mat_dict["Mesh011_ascii.obj"] = "mat_diffuse"
    mat_dict["Mesh010_ascii.obj"] = "mat_diffuse"

    mat_dict["Mesh007_ascii.obj"] = "mat_lamp"
    mat_dict["Mesh001_ascii.obj"] = "mat_lamp"
    mat_dict["Mesh005_ascii.obj"] = "mat_lamp"

    mat_dict["Mesh002_ascii.obj"] = "mat_glass"

    mat_dict["Mesh000_ascii.obj"] = "mat_wood"

    commented_out = []

    dirpath = jmfp("/Users/johnmyslinski/Documents/benedikt-bitterli/veach-bidir/models/")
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

    #########################
    # AREA LIGHTS
    #########################
    light_dict = Dict(
        # big, dimmer quad facing up
        "light_up" => (
            L = Spectrum(523.2578, 523.2578, 523.2578),
            verts = Pnt3[
                Pnt3(-2.75736, 6, 2.31365), Pnt3(-2.75736, 6, 2.86515),
                Pnt3(-2.20586, 6, 2.86515), Pnt3(-2.20586, 6, 2.31365)
            ]
        ),
        # tiny, very bright quad
        "light_spot" => (
            L = Spectrum(12048.179, 8605.842, 6196.206),
            verts = Pnt3[
                Pnt3(-2.74778, 5.17227, -3.73363), Pnt3(-2.768, 5.05027, -3.7902),
                Pnt3(-2.63386, 5.03607, -3.80751), Pnt3(-2.61364, 5.15807, -3.75094)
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
            push!(primitives, Primitive(tri, "mat_diffuse", area_light))
        end
    end

    # instantiate accelerator
    print("\nThere are " * num2str(length(primitives)) * " objects in the scene, building BVH\n")
    @time bvh = BVH(primitives)
    print("Done building BVH\n")

    # l_2_w = Translate(Pnt3(0,0,0))
    # light = InfiniteLight(
    #     world_bounds(bvh), 
    #     l_2_w, 
    #     Spectrum(1.0, 1.0, 1.0), 
    #     jmfp("/Users/johnmyslinski/random_stuff/pbrt-v4-scenes/bunny-cloud/textures/sky.exr"),
    #     true
    # )
    # push!(lights, light)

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
        0.00502469, -0.00467005,   -0.999977,   0,
        0,           0.999989,     -0.00467011, 0,
        -0.999987,   -0.0000233837, -0.00500703, 0,
        -0.0699916,  -3.9759,       16.2341,     1
    )
    C_t = Transformation(inv(world_to_camera))
    C = PerspectiveCamera(C_t, nothing, 0.0, 1.0, 0.0, 1e6, 35.0, film)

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