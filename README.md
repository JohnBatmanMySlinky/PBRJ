# PBRJ
Physically Based Rendering - in Julia

An implementation of [Physically Based Rendering: From Theory to Implementation](https://www.pbr-book.org/) in the Julia programming language. Based off the 3rd edition, but with some 4th edition sprinkled in.

# Why? 
Because I like ray tracing. 

# Why Julia?
Because python is too slow and c++ is too hard

# Usage
Example command line usage. See `src/args.jl` for a full specification of command line options.
```
julia -t 4 RayTracing.jl \
--scene-number 2 \
--samples-per-pixel 16 \
--image-dim 250 \
--n-spectral-samples 10 \
--file-name "test.png"
```
## Live Preview
Pass `--render-viz true` to watch the render fill in tile by tile via GLMakie. Window stays open when done.

## NanoVDB Bindings

If you want to use [NanoVDB](https://github.com/AcademySoftwareFoundation/openvdb/tree/master/nanovdb/nanovdb), you'll need to `cd src/nanovdb && sh INSTALL.sh`. 

## Scene Files
For an overview of scene's I have built, check out: `src/scene_builder.jl`.

# Example Renders

| | | |
|:---:|:---:|:---:|
| **1 — Office Scene** | **2 — Caustic Glass** | **3 — AO Dragon** |
| ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/1-office-scene.png?raw=true) | ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/2-caustic-glass.png?raw=true) | ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/3-AO-dragon.png?raw=true) |
| **4 — Cornell Box** | **5 — Soft Bodies** | **6 — Goursat Surface** |
| ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/4-cornell-box.png?raw=true) | ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/5-soft-bodies.png?raw=true) | ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/6-goursat.png?raw=true) |
| **7 — Julia Logo** | **8 — Anemic Tree** | **9 — LTE Orb** |
| ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/7-julia-logo.png?raw=true) | ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/8-anemic-tree.png?raw=true) | ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/9-lte-orb.png?raw=true) |
| **10 — Cloud** | **11 — Dragon** | **12 — Smoke Plume** |
| ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/10-cloud.png?raw=true) | ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/11-dragon.png?raw=true) | ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/12-smoke-plume.png?raw=true) |
| **13 — Disney Cloud** | **14 — Anemone** | **16 — Elevator Lobby** |
| ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/13-disney-cloud.png?raw=true) | ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/14-anemone.png?raw=true) | ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/16-elevator-lobby.png?raw=true) |
| **17 — Barcelona Pavilion** | **18 — SDFs** | **19 — Bunny Cloud** |
| ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/17-barcelona-pavillion.png?raw=true) | ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/18-SDFs.png?raw=true) | ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/19-bunny-cloud.png?raw=true) |
| **20 — Explosion** | **21 — San Miguel** | **22 — Ground Explosion** |
| ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/20-explosion.png?raw=true) | ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/21-san-miguel.png?raw=true) | ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/22-ground-explosion.png?raw=true) |
| **100 — Fuzzy Bunny** | **105 — Head** | **106 — Dragon** |
| ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/100-fuzzy-bunny.png?raw=true) | ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/105-head.png?raw=true) | ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/106-dragon_10.png?raw=true) |
| **107 — Train Station** | **108 — Spherical Cow** | **109 — Voxel Cow** |
| ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/107-train-station.png?raw=true) | ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/108-spherical-cow.png?raw=true) | ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/109-voxel-cow.png?raw=true) |
| **110 — Floating Lanterns** | **113 — Matchbulb** | **116 — Lunatic** |
| ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/110-floating_lanterns.png?raw=true) | ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/113-matchbulb.png?raw=true) | ![](https://github.com/JohnBatmanMySlinky/PBRJ/blob/main/renders/116-lunatic.png?raw=true) |

# A couple little janky bits (mainly so that I don't forget about 'em)
1. src/notebooks/TEST_nanovdb_indexing.ipynb    
    - couldn't get the nanovdb bindings to work in the test directory...
2. src/party_blob.ipynb
    - no easy way to animate via CLI so NB it is. Should make scene102-ish.
3. Some scene files that read geometry or mediums from pbrt-v{3,4} require you to modify the target .pbrt file because my regex's are lazy.


# Features Implemented
- Accelerators: BVH
- Cameras: Perspective
- Integrators: BDPT, ambient occlusion, simple volumetric path (v4), and volumetric path (v3)

| Integrator | Surfaces | Mediums | Emissive Mediums | BSSRDF |
|---|:---:|:---:|:---:|:---:|
| BDPT | ✅ | ✅  | ❌ | ❌ |
| SimpleVolPath (v4) | ❌ | ✅ | ✅ | ❌ |
| VolPath (v3) | ✅ | ✅ | ✅ | ✅ |
- Lights: Area, distant, image infinite, uniform infinite, point, and spot
    - Uniform, Power, and Spatial (Voxel) light distributions
- Materials: Glass, matte, metal, mirror, plastic, substrate, fourier, and subsurface materials
- Samplers: LCG, Stratified, z-sobol, and sobol
- Shapes: Box, cylindar, disk, rectangle, sphere, and triangle
    - Very very very very basic L-system
    - Implicit surfaces: Goursat surface & metaballs
    - SDFs: Sphere, Box, Torus, FrameBox, RoundedCone, and HexagonalPrism
- Participating mediums: Homogenous, Grid, and NanoVDB
    - with DDA Majorant Iterator
- RGB and spectral rendering
- Textures: Constant, image, mixed, procedural and mixed
- Other Stuff
    - MIPMap
    - Logging
    - Edge-avoiding a-trous denoising
- [A high volume fraction sphere packing](https://docs.rs/spherical-cow/latest/spherical_cow/) (scene108.jl)
- Voxelization: voxelize ya meshes (scene109.jl)
- macro to do function call counting
- Handle/MultiSet pattern (`src/handle.jl`): replaces abstract-type dispatch (boxing + dynamic dispatch on hot struct fields) with a small isbits `Handle{Category}` + per-type `MultiSet` storage, resolved via `dispatch`. Registered for Shape, Light, Material, Medium, and AlphaTexture.

# Profiling
Rule of thumb: hunt allocations in the hot loop first, and keep profiling renders tiny (~50x50, 1-4 spp).

## Built-in timing (`@prof`)
- `@prof "label" expr` instruments a code section with call counts + total time. Single-threaded only (errors if `nthreads() > 1`).
- Turned on by passing `--profile-output`; writes a per-label table plus overall `@time` stats (time, MiB allocated, GC %).
- `julia -t 1 RayTracing.jl --scene-number 4 --samples-per-pixel 4 --image-dim 50 50 --profile-output profiling.txt`

## Per-line allocations: `scripts/track_allocations.sh`
- `sh scripts/track_allocations.sh [scene=7] [dim=50] [spp=4] [top_n=40]`
- Deletes stale `.mem` files, runs with `--track-allocation=user`, renders once to compile, `Profile.clear_malloc_data()`, renders again (measured), then ranks lines with `Coverage.analyze_malloc`.
- Report goes to `src/alloc_report_scene<N>.txt`; `.mem` files are cleaned up afterwards.
- Manual version: `julia --track-allocation=user RayTracing.jl ...` then `find . -name "*.mem" -delete` when done.
- Benchmark gotcha: alias the module with `const R = RayTracing` before `@ballocated R.f(...)`. A non-const global makes every call look like it allocates.

## Flamegraph: `scripts/PROFILE.jl`
- `cd src/scripts && julia PROFILE.jl`: builds the scene (edit scene/dims/integrator at the top), renders once to compile, then `@profile`s a second render and writes `flamegraph.html` via ProfileCanvas.

## Wall-clock benchmarking: `scripts/benchmark.sh`
- `sh scripts/benchmark.sh <iterations> <command...>`: runs a command N times, reports mean / std dev / per-run times.
- e.g. `sh scripts/benchmark.sh 5 julia -t 4 RayTracing.jl --scene-number 1`

## Regression suite: `test/test_suite.jl`
- `julia test/test_suite.jl --run-name <name>`: renders every scene in `DEFAULT_SUITE` (64x64, 4 spp, seed 1234) and records time, MiB allocated and GC % per scene.
- Results: `test/test_suite_results_<name>.txt`; images: `test/benchmark_renders/<name>/`. Diff against an earlier results file (e.g. `test_suite_results_baseline_august_2026.txt`) to see if a branch actually helped.

## Zero-allocation tests: `test/allocation_tests.jl`
- `cd test && julia allocation_tests.jl`: ~60 `@ballocated(...) == 0` checks on hot-path helpers (sampling routines, math utils, geometry ops). Add a test here when you make a function allocation-free so it stays that way.
- `scripts/test_isbits.jl`: prints `isbits` for BxDF / Fresnel / Spectrum types. Non-isbits types get heap-allocated in the hot loop.

## Debugging / comparison helpers
- `scripts/allocations_per_pixel.sh`: renders each pixel of a tiny image separately via `--crop-window` and saves the output per pixel.
- `scripts/compare_pixels.py`: diffs per-pixel debug values logged by PBRJ against PBRT C++.
- `scripts/rmse.jl`: `julia scripts/rmse.jl a.png b.png`, RMSE between two renders.

## Experimenting
julia -t 4 RayTracing.jl --scene-number 4 --image-dim 250 250 --samples-per-pixel 6 --file-name "yeehaw.exr" --integrator volpath

## This `@assert` Hurt Me
Thanks Claude. Emissive NanoVDB scenes (20, 22) were slow. Scene 113 (matchbulb) was preposterously slow. Turns out an assert statement was causing massive allocations.

```
le(nanovdb, temp)
 └─ blackbody(CIE_lambda, T)          ← allocate a 470-element array, 470 exp()s
 └─ spectrum_from_sampled(...)        ← convert that spectrum into RGB
      └─ loop over 470 wavelengths:
           └─ interpolate_spectrum_samples(lambda, v, λ)
                └─ @assert all(diff(lambda) .> 0) <- :(
```

That "are the wavelengths sorted?" sanity check builds a fresh 470-element array via `diff(lambda)`, and it ran 470 times per conversion. Per medium sample that's about **470 heap allocations (~3.5 MB)** and about **220k operations** spent re-checking a constant list. Oof.

The fix:
1. Check monotonicity **once** in `spectrum_from_sampled`, without allocating (`spectrum/spectrum.jl`).
2. Blackbody color depends only on temperature, so precompute a **lookup table** (100–20000 K, 1 K steps, `Le_scale` baked in) when the medium is built, and lerp it per sample (`medium2/nanovdb.jl`). It matches the exact calculation within 0.02%, apparently.

| Scene 20, 1 spp | Render time |
|---|---|
| Before (150×150) | didn't finish in 5.5 min |
| Assert fix only (300×300) | 23s |
| Assert fix + blackbody table (300×300) | **8s** |

I feel like `--track-allocation=user` would have caught this immediately. But alas, at least Claude found it. 

# JOHNS WORK LOG
- set up a profiling sweet to measure if branch `profiling` fuckin does anything
- compare results against `profiling`
- Medium was a clear giant win. Ray stuff maybe OK? 
- my materials are so parameterized... do I roll that back? 
- shapes looks like it dropped BVH allocations by a bajillion....
- BSDF needs more thinking. some improvements made?
- bssdrf. nothing to do ?
- textures? did some stuff
- #####
- label all abstract classes, abstract. 
- find thr abstract containers and HANDLE them

# TODO's
## Benedikt Bitterli scenes (121–125) — after the beach
- [ ] Brightness vs `TungstenRender.exr`: 121 veach-ajar is ~1.4x too bright (BDPT and volpath agree), 122 classroom ~1.25x (256 spp; chairs 1.5–2x). 123 teapot-full matches, so suspect multi-bounce diffuse, not the scene files
    - 122: render sun only / sky only to see which is off
    - check for energy gain over many diffuse bounces (white furnace / Cornell box vs a reference)
- [ ] Full renders of 121–125 with the `scene_builder.jl` commands, compare against `TungstenRender.exr`
- [ ] Re-render env-lit volpath scenes: fixed env light double count in `vol_path_v3.jl`, diffuse surfaces were up to ~2x too bright
- [x] `ZSobolSampler` / `StratifiedSampler` share one mutable instance across threads (generic `clone()`, commit `cce738a`). Give them per-tile copies like `SobolSampler`
- [x] `SamplerFactory` `"sobol"` still uses the full-resolution constructor, crashes with filter radius > 0.5. Pass `get_sample_bounds(film)`
- [ ] No `coateddiffuse` material: 122 ChairWood (textured Kd) not `coat_kd` converted, 124 Wood/FloorTiles use `Substrate`
- [ ] 122 ChairStainless uses roughness 0.001, pbrt-v4 default is 0 (specular conductor)
- [ ] `InfiniteLight` sampling distribution uses lat-long `sin θ` weighting even for octahedral maps (unbiased, but poor importance sampling)
- [ ] `test/unit_tests.jl` stops at `Failed to parse grid dimensions` (after the new infinite light tests). Check whether it was already failing

## General
- visibility tester Tr needs to be updated
- Revisit parameterization of abstract types. Primitive?
- FunctionWrappers.jl 
- Refactor MaterialRegistry to use MaterialPool: https://claude.ai/chat/2009132e-080d-46ff-9330-bde0cd084006
- ~~use GLMakie as an image viewer to view renders as they progress~~
- make sure samplers are working as intended...
- BDPT pixels and tiles... I got it working for volumetric path (v3)
- SDF scene
    - idea 1
        - Torus
        - 4 subtracted spheres at (1,0), (0, 1), (-1,0), (0, -1)
        - 4 unioned spheres at (1,1), (1,-1), (-1,-1), (-1,1)
    - revisit SDF tree to create my tree from my presentation
        - Union(Sphere, Substract(Box, Intersect(FrameBox, Torus)))
    - displacements!!! https://iquilezles.org/articles/distfunctions/
        - try again with quad!
- stochastic alpha test re pbrtv4 and move to primitive???
- add a python jmfp to python utils in src/scripts
- Improve scene build descriptive statistics and printing
- Fourier to use immutable struct
- Fourier BSDF convergence is hacked
- get rid of deep copys in parser
    - use clone()?
- i see some Mat3([]) that need to re factored in bilinear patch
- parse_obj's FIN::Vector{Any} is gong to kill performance
- Time to make my OBJ parser suck less
    - Pre-allocate arrays within parse_obj
    - Bilinear patch support for quads
- Fix Mediums
    - Grid medium is more sensitive to SampledGrid resolution than it should be
- Tests
    - Analytic scenes from pbrt-v3
    - bash script to efficiently test all scenes
    - Finish adding glass tests from pxl-th and look at more pbrt-v4 tests
- Set up CI and unit tests
    - https://www.youtube.com/watch?v=Vi4Ntd_Vf4A&t=353s
- New stuff
    - Tidy up implicit Surfaces
        - Add kiss surface (https://mathworld.wolfram.com/KissSurface.html) aka $ x^2 + y^2 = (1-z)x^4 $
        - Improve goursat scene
    - Add leafs to l-systems
- combine `scratch/` and `src/notebooks`
- PBRT Features
    - LightBVH from pbrt-v4

# Squashing Vectors
## materials/bsdf.jl
    - making this MVector is hard
    - even if everything is isbits - still seems to not like it?
    - because isbitstype(Union{A, B}) is false even if A and B are isbitstype.
## integrators/bdpt.jl
    - Bump allocator giving dumb errors that should be fixable
    - Turns out they aren't dumb errors. structs need to be isbits
## distributions.jl
## Fourier

## DeadEnds

### LightBVH
- doesnt fit well with my API - i pass around a Distribution1D but that's workable?
- LightBVH has two methods: Sample(ctx, u) & Sample(u) ctx has a Pnt3 member but that method is only used by direct lighting estimators. aka nothing in BDPT

### Integrators
- SimpleVolPathv4 doesnt do surface intersections - why amenome won't work
- VolPathv4 requires v4 material APIs
- in theory VolPath v3 should work but I can't figure out...

# Bugs
- IF FILM FILTER < 0.5 I GET BLACK LINES
- how is path accessible to my callback?
- remove clamp from Distribution
    - remember my wonky plot for Sobol from work show off? Is that problematic?
- ~~My world is upside down! Use real pbrt to debug (or pxl-th's)~~
- ~~Sometimes objects are see through (ie when they have a really bright light behind them)~~
- ShapeCore specification bug. what if you spec only a translate? inverse is wrong!
- Wait do I need to be using ::Radiance and ::Reflectance??? See spectrum
- ~~General Rotation is fucked. Cloud scene bounding box with rotation dont match. AHHHHHHHH~~
    - ~~Maybe not... might have been that hidden `data2medium` transformation. recheck this.~~

# PBRT Gotcha's
```
AIGHT SO YOURE FUCKING TELLING ME
THIS
    Scale -1 1 1
    LookAt 0.0715308 -4.17677 5.33558 0.0720194 -3.62456 4.50187 -0.000323605 0.833706 0.552208
EQUALS

THIS
camera_transform = LookAt(look_from, look_at, up) * Scale(-1.0, 1.0, 1.0)


BUT 
THIS
TransformBegin
    Translate -1 0 -1.2
    Rotate 90 1 0 0
    Include "/Users/johnmyslinski/Documents/pbrt-v3-scenes/cloud/geometry/density_render.70.pbrt"
    "color sigma_a" [90 90 90] "color sigma_s" [10 10 10]
TransformEnd

EQUALS
THIS
smoke_t = Translate(Pnt3(-1.0, 0.0, -1.2)) * RotateX(90.0)
```

# Ideas
- ~~Triangles using UInt16 when small enough?~~ I get a very small pay off when I did a quick test.
- ~~can I make rays immutable and re-instantiate when mutation is needed?~~ No performance boost observed.

# Beyond PBRT
- Denoiser. Opportunity for ML here?

# Sources
- Based on [Physically Based Rendering: From Theory to Implementation by Matt Pharr, Wenzel Jakob, and Greg Humphreys](https://www.pbr-book.org/).
- [This implementation of PBRT in Julia](https://github.com/pxl-th/Trace.jl) repo has been an invaluable reference.
- [3dtextures.com](https://3dtextures.me/2021/12/15/stone-floor-006/) Has some wonderful free texture maps.

# Misc Notes
## SDF Displacement
- The realization was that if you displace with S * sin(F * p.x) * sin(F * p.y) * sin(F * p.z)
    - S is the scale of height of displacement
    - F is the frequency - which doesnt impact bounding sphere
    - S * sin(x)^3 ranges from -S,S so you need to adjust bounding sphere radius by S

## The pain of matching PBRT *exactly*
- Sampler: The threee options here are
    - StratifiedSampler with jitter = false. The catch is that if you have more than 1 spp, the order of which the samples is taken matters. So going with 1 spp removes one more thing to account for.
    - RandomSampler overridden to just return 0.5's. Very nice.
    - Some of the pseudo random ones are complicated and I haven't implemented them yet. But in theory are good options too. 
    - Write my own simple pseudo random algorithm (aka LCG). Perks of above with less pain to implement.
- Geometry: It matters! When you sample a light or a piece of geometry you need to make sure the order of Primitives in your arrays is the same. I had to reverse some loops in my scene_builder.jl.
- The combination of geometry ordering and Sampler ordering is also not something I have broached yet.
- `julia -t 4 RayTracing.jl --scene-number 4 --samples-per-pixel 1 --jitter false --image-dim 250 --crop-window 0.964 0.452 0.965 0.453 --debug true`
- Finding Fireflies
    - I ran three experiments. 1) 1 spp + jitter off, 2) 1 spp + jitter on, 3) 25 spp + jitter on
    - Then I realized that looking at experiment #1, the light on the back wall was much too bright in my version. Nice. 
    - Using a NB I found that to be pixel (58, 67). which translates into `--crop-window 0.232 0.268 0.233 0.269`
- to expand we go to `--crop-window 0.232 0.268 0.237 0.273`

- Logging this too since im lazy and can never remember the logging args / params: `/Users/johnmyslinski/Documents/pbrt-v3/not_debug/pbrt ../scenes/cornell_box_not_debug.pbrt --logdir . --v 3`


## Metaball learnings
- To start, I want to talk about **Functions**. The function $f(x,y,z) = x^2 + y^2 + z^2$ takes in 3 numbers, $x, y, z$ and returns one number. Since I am only really interested in 3D rendering, let's equate these three numbers to a single point in space. Swithing to points let's re-write $f(p) = p_x^2 + p_y^2 + p_z^2$. Now the intuition is that for any point in 3D space, this function returns a single number. For instance at the origin $(0,0,0)$ this function returns $0$ and for any other point it returns the distance from the origin.
- Functions are nice, but we want to render Shapes, aka Surfaces. One way to think about Surfaces, is as a collection of specific points (very 3D rendering view of the world here...). Functions return an unconstrained collection of points, where Surfaces are a collection of specific points. The trick to go from Functions to Surfaces is thresholding aka root finding. With our previous example, let's find the collection of points that is the solution to $f(p) = 0.5$ (0.5 being the threshold here). In this particular example the collection of points that is the solution to our constrained function is a sphere! I also like the note that this setup gives us a very easy check to determine if a point is in fact on the surface, but gives us zilch in terms of programmatic ways of finding those points that make up the surface.
- I really like the following images because they made the idea that thresholding a continuous function turns it into a surface. 
    - http://www.geisswerks.com/ryan/BLOBS/blobs.html

- Let's introduce the Ray. Our ray is specified by an Origin and a Direction and when we give our Ray a time $t$, it will return a point. We will write $r(t) = o + t*d = p$ or equivalently and verbosely $p_x = o_x + t * d_x, \quad p_y = o_y + t * d_y, \quad p_z = o_z + t * d_z$. At the core of RayTracing, we shoot rays from our camera into a 3D world, find stuff they intersect with and evaluate the lighting at that 3D point. So we need to figure out where, in 3D space, our Ray will intersect our Surface. Turns out this is pretty easy and a univariate problem. If we have $r(t) = p$ and $f(p)=0.5$ then our problem is to find $f(r(t))=0.5$, again more verbosely, $(o_x + t*d_x)^2 + (o_y + t*d_y)^2 + (o_z + t*d_z)^2 = 0.5$ with our one unknown $t$. 
    - I liked how this paper drove home why it is a single variable problem: https://graphicsinterface.org/wp-content/uploads/gi1990-8.pdf.
    - PBRT was also helpful here.
- Now it turns out that for this example we can find a closed form solution to the above problem, since it is quadratic. But what happens if our $f(p)$ ain't so nice? Well the problem is the same, find solutions to the equality, but we will have to use more general root finding algorithms.

- In comes the MetaBall. 
    - Definitions to start (because notation is hard.)
        - $||\bm{p}||$ represents the **norm** of that point. Component wise, this looks like $\sqrt{p_x^2 + p_y^2 + p_z^2}$. It's *like* a distance.
    - https://people.computing.clemson.edu/~dhouse/courses/405/notes/implicit-parametric.pdf
    - How to parameterize a metaball? 
        - Wyvill and Wyvill 1989a  use the following formulation
            - $f_i(r_i) = -\frac{4}{9} * (\frac{r_i}{R})^6 + \frac{17}{9}*(\frac{r_i}{R})^4 - \frac{22}{9}*(\frac{r_i}{R})^2$ if $r_i \leq R $ else $f_i(r_i)=0$
            - $F(r(t))=\sum{f_i(||r(t)-k_i||)}^n_{i=1}-\text{magic}=0$
            - Where there are $n$ key points $k_i$ in space (so 3D points) that parameterize the meta ball, think of these as the origins of the Balls.
            - R is also a parameter that does something...
        - For me, trying to visualize this hurts my brain. The sphere I can do, it is like a point light at the origin and it glows, and the glowing fades uniformly in 3D with space. But wtf is this?
        - The lovely part is that it doesn't matter wtf this is. Just shoot some rays, see if they intersect and if they do calculate a normal then on to the next. Stop over thinking it. For now. 


    - Normals
        - normals can be empirically approximated using this black magic: http://rodolphe-vaillant.fr/entry/87/normal-to-an-implicit-surface
        - though I suppose this is pretty easily derived by hand in this case. 

- How to fit into PBRT.
    - Easy (if we assume they cannot be emmissive). We only need the two following methods.
        - Intersect (+ IntersectP)
        - ObjectBounds
    - Intersect is also made easy if we assume that they surface will not be UV textured. Because our surface interaction really just needs p, t, n at it's core (pun intended)
    - The actual ray object intersection is the fun part. 
- Ray object intersection
    - Naive algorithm. Use a generic Solver library to calculate at what t, our ray will intersect the surface of the metaball. This is a pretty straightforward single variable root finding problem.
    - My first catch was that using that generic Solvier library wasn't so easy. 
    - I needed to define bounds in which the ray intersection could exist. My initial heuristic to get an upper bound on my solution space by looking at my world radius and using a mean magnitude of the ray distance vector. Lower bound of $t=0.0$
    - Apparently, this wasn't good enough. My root solver wasn't good enough and frequently wouldn't converge.
    - It was a real pain to diagnose this issue. My root solver is a 3rd party black box and it's not like I know which rays should intersect. I eventually logged all my rays, their intersection and validated some manually until I realized that sometimes (read; often) would have a ray that didn't intersect that my manual calculations indicate it should have.
    - Second move was to calculate a bounding sphere of our metaball, re-use sphere intersection code and use the solutions to the bounding sphere-ray intersection as bounds for the root solve.
    - Now i have something that 'works' enough that I can do some test renders
        - IMAGE HERE
    - my guess is that is going to be slow because intersection grows linearly with # of balls. yeah so I was right...
        - `julia -t 4 RayTracing.jl --scene-number 5 --samples-per-pixel 4 --image-dim 150` on my personal mac not plugged in (if that matters)
        - 1: 13s
        - 9: 23s
        - 49: 33s
        - 100: 42s
        - 484: 100s
    - Let's use the idea that some balls are far away and will never influence the f(). Extreme example
        - IMAGE HERE: balls in a line from left to right
        - if I hit the right most ball only, I still must evaluate f() at every key point. Lame.
    - first BVH idea
        - I think the idea is to figure out the subset of key points which are **active** and only evaluate f() for that active subset. 
        - create BVH of balls (AABB for each key point & it's R_i)
        - shoot ray all the way through the BVH until you don't hit any more balls. 
        - every ball that is hit, could be active
            - we can prune at the end. we will see the closest hit and then can remove balls too far away
        - with active balls, go about your normal business
        - Results:
            - horrendously slow! 10x slower than my naive approach! What???
            - So what I realized is that in f() isn't THAT inefficient, the norm() < R essentially just finds the active balls and compared to the whole BVH stuff, the norm() < R is apparently pretty good!
                - The other thing, my test of generating many spheres in a tight space, is biased against BVH. It isn't realistic to have so many overlapping metaballs and results in excess BVH traversals. 
                - BVH results look less bad when I use a grid of balls instead of a random smattering. 
            - So then why does that ray tracing gems article have a BVH?
                - anisotropy! if you want non-spherical balls, you can't use norm() < R!!!! so then how do you find active balls? BVH is how. 
                - or can you get away with norm() < R ... ???
            - Thoughts to improve BVH
                - within intersect!(bvh): don't intersect spheres, just return leaf's whose AABB are hit and t
                - MB intersect will collect leafs and t's
                - this will include more spheres in activeset when hit aabb but not bounding sphere BUT save lots of traversal time?
    - second BVH idea 
        - ray tracing gems 2 approach with inner and outer bounding spheres

### Metaballs TODO
- Test out how bad this scales
- break out balls into their own shapes with key point level parameters then have MetaBalls be a container of Balls
- meta ball BVH
- Blending materials and colors
- ellipsoid balls
- negative balls
