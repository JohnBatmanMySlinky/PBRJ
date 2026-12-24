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

    mat_dark_gray = Matte(
        "mat_dark_gray",
        ConstantTexture(spectrum_from_float(.1, .1, .1)),
        ConstantTexture(0.0),
        nothing
    )
    push!(materials, mat_dark_gray)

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

    # dark glossy tabletop with a fine stippled bump (see 116_reference.HEIC)
    # bump = amplitude * fbm noise in world space; slope ~ amplitude * frequency
    # a lower table_bump_freq (around 20) if you want the grain readable from farther away
    table_bump_freq = 40.0
    table_bump_amp = 0.002
    # roughness is a raw microfacet alpha (remap_roughness=false); with remap on,
    # 0.05 became alpha ~0.31 which reads as satin, not glossy
    table_alpha = 0.03
    mat_table = Plastic(
        "mat_table",
        ConstantTexture(spectrum_from_float(0.05, 0.05, 0.055)),
        ConstantTexture(spectrum_from_float(1.0)),
        ConstantTexture(table_alpha),
        nothing,
        nothing,
        MixMultTexture(
            NoiseTexture(1.0, table_bump_freq, 0.5, 3, "fbm"),
            ConstantTexture(table_bump_amp)
        ),
        false
    )
    push!(materials, mat_table)

    mat_chair = Plastic(
        "mat_chair",
        ConstantTexture(spectrum_from_float(0.04, 0.04, 0.045)),
        ConstantTexture(spectrum_from_float(0.3)),
        ConstantTexture(0.3),
        nothing,
        nothing,
        nothing,
        true
    )
    push!(materials, mat_chair)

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
        Pnt3[Pnt3(-8.4, 0, -10), Pnt3(-8.4, 0, 10), Pnt3(-8.4, 6, 10), Pnt3(-8.4, 3, -10)],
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

    # lunatic.obj spans x in [-1, 1]; keep its front face behind backwall_ext (x=-8.4)
    # or it pokes through the wall into the room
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

    # CEILING: flat at y=10, picking up where the slanted cove ends (x=-8)
    ceiling = Rectangle(
        Pnt2(-8, -10),
        Pnt2(10, 10),
        10.0,
        2,
        identity_shape_core,
        false,
        nothing
    )
    for tri in ceiling
        push!(primitives, Primitive(tri, "mat_white", nothing))
    end

    # RAFTERS: beams at the top of the walls running out from the back wall
    # across the room (along x), spaced along z
    rafter_top = 10.0
    rafter_depth = 0.8   # height of the beam
    rafter_width = 0.6   # thickness along z
    rafter_zs = -8.0:4.0:8.0
    for rafter_z in rafter_zs
        rafter = Box(
            identity_shape_core,
            Pnt3(-10.0, rafter_top - rafter_depth, rafter_z - rafter_width / 2),
            Pnt3(10.0, rafter_top, rafter_z + rafter_width / 2),
            "mat_dark_gray"
        )
        append!(primitives, rafter)
    end

    # TABLES along the short back wall, each with a lamp
    # +z is screen-right from the camera
    table_r = 1.5
    table_x = -8.0 + table_r   # edge nearest the wall at x=-8, 0.4 gap to backwall_ext
    table_y = 3.0
    table_thick = 0.2
    table_leg_r = table_r / 2
    table_zs = [4.0, -4.0]

    lamp_base_r = 0.2
    lamp_base_h = 0.5
    lamp_bowl_r = 0.5
    lamp_bulb_r = 0.25

    for table_z in table_zs
        table_top_t = Translate(Pnt3(table_x, table_y, table_z)) * RotateX(90.0)
        table_top = Cylindar(
            table_top_t,
            table_r,
            0.0,
            table_thick
        )
        push!(primitives, Primitive(table_top, "mat_table", nothing))

        table_top = Disk(
            table_top_t,
            0.0,
            table_r,
            0.0,
            360.0,
            false,
            false
        )
        push!(primitives, Primitive(table_top, "mat_table", nothing))

        # underside of the top, so the ring around the leg isn't open
        table_bottom = Disk(
            table_top_t,
            table_thick,
            table_r,
            0.0,
            360.0,
            false,
            false
        )
        push!(primitives, Primitive(table_bottom, "mat_table", nothing))

        # leg: floor up to the underside of the top
        table_leg_t = Translate(Pnt3(table_x, 0.0, table_z)) * RotateX(-90.0)
        table_leg = Cylindar(
            table_leg_t,
            table_leg_r,
            0.0,
            table_y - table_thick
        )
        push!(primitives, Primitive(table_leg, "mat_table", nothing))

        # LAMP: cylinder base -> half sphere dome shade -> emissive bulb
        # RotateX(-90) maps object +z to world +y
        lamp_base_t = Translate(Pnt3(table_x, table_y, table_z)) * RotateX(-90.0)
        lamp_base = Cylindar(
            lamp_base_t,
            lamp_base_r,
            0.0,
            lamp_base_h
        )
        push!(primitives, Primitive(lamp_base, "mat_dark_gray", nothing))

        # dome shade centered on top of the base, open side down
        lamp_bowl_y = table_y + lamp_base_h
        lamp_bowl_t = Translate(Pnt3(table_x, lamp_bowl_y, table_z)) * RotateX(-90.0)
        lamp_bowl = Sphere(
            lamp_bowl_t,
            lamp_bowl_r,
            0.0,
            lamp_bowl_r
        )
        push!(primitives, Primitive(lamp_bowl, "mat_dark_gray", nothing))

        # bulb sits in the top of the base, under the dome
        lamp_bulb_y = lamp_bowl_y + 0.2
        lamp_bulb_t = Translate(Pnt3(table_x, lamp_bulb_y, table_z))
        lamp_bulb = Sphere(lamp_bulb_t, lamp_bulb_r)
        lamp_bulb_alight = DiffuseAreaLight(
            spectrum_from_float(30.0, 20.0, 10.0),
            lamp_bulb,
            false
        )
        push!(lights, lamp_bulb_alight)
        push!(primitives, Primitive(lamp_bulb, "mat_white", lamp_bulb_alight))
    end

    # CHAIRS: tub chair = round seat on 4 thin legs + curved back wrapping part way round
    # one on each side of every table, facing it
    chair_seat_r = 0.9
    chair_seat_y = 1.8         # top of seat cushion
    chair_seat_thick = 0.25
    chair_back_top = 3.0       # top of the curved back
    chair_back_thick = 0.15
    chair_back_phi = 220.0     # how far the back wraps around, in degrees
    chair_leg_r = 0.06
    chair_leg_offset = 0.45    # leg distance from center along x and z
    chair_gap = table_r + 1.0  # chair center distance from table center

    function add_chair!(cx::Float64, cz::Float64, yaw::Float64)
        # RotateX(-90): object z -> world +y, object y -> world -z
        # RotateZ centers the back's arc on object +y, so the back sits at -z and the chair faces +z
        # RotateY(yaw) then turns the chair; facing direction becomes (sin(yaw), 0, cos(yaw))
        up_t = Translate(Pnt3(cx, 0.0, cz)) * RotateY(yaw) * RotateX(-90.0)
        back_t = up_t * RotateZ(90.0 - chair_back_phi / 2)
        seat_bottom = chair_seat_y - chair_seat_thick

        # seat
        push!(primitives, Primitive(Cylindar(up_t, chair_seat_r, seat_bottom, chair_seat_y), "mat_chair", nothing))
        push!(primitives, Primitive(Disk(up_t, chair_seat_y, chair_seat_r, 0.0, 360.0, false, false), "mat_chair", nothing))
        push!(primitives, Primitive(Disk(up_t, seat_bottom, chair_seat_r, 0.0, 360.0, false, false), "mat_chair", nothing))

        # back: outer + inner shell, capped with a partial annulus on top
        push!(primitives, Primitive(Cylindar(back_t, chair_seat_r, chair_seat_y, chair_back_top, chair_back_phi), "mat_chair", nothing))
        push!(primitives, Primitive(Cylindar(back_t, chair_seat_r - chair_back_thick, chair_seat_y, chair_back_top, chair_back_phi), "mat_chair", nothing))
        push!(primitives, Primitive(Disk(back_t, chair_back_top, chair_seat_r, chair_seat_r - chair_back_thick, chair_back_phi, false, false), "mat_chair", nothing))

        # legs
        for (dx, dz) in ((1, 1), (1, -1), (-1, 1), (-1, -1))
            leg_t = Translate(Pnt3(cx + dx * chair_leg_offset, 0.0, cz + dz * chair_leg_offset)) * RotateX(-90.0)
            push!(primitives, Primitive(Cylindar(leg_t, chair_leg_r, 0.0, seat_bottom), "mat_chair", nothing))
        end
    end

    for table_z in table_zs
        add_chair!(table_x, table_z + chair_gap, 180.0)  # screen-right of table, facing -z
        add_chair!(table_x, table_z - chair_gap, 0.0)    # screen-left of table, facing +z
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
        jmfp("/Users/johnmyslinski/Documents/pbrt-v4-scenes/clouds/textures/sky.exr"),
        true
    )
    # push!(lights, light)

    N_LIGHTS = 10.0
    WIDTH = 18.0
    light_scale = 0.2
    for x in 1:N_LIGHTS
        light_p_z = -10.0 + WIDTH * x / N_LIGHTS
        light_p_y = 1.0 + x / N_LIGHTS * 3.0
        spot_light = SpotLight(
            LookAt(Pnt3(-9.5, light_p_y, light_p_z), Pnt3(-13.0, 10.0, light_p_z), Vec3(0, 1, 0)), 
            light_scale * spectrum_from_float(139.8113403320, 118.6366500854, 105.3887557983), 
            30.0, 
            5.0
        )
        push!(lights, spot_light)
    end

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
    look_from = Pnt3(4, 6, 2)
    look_at = Pnt3(-10, 5, 0)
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