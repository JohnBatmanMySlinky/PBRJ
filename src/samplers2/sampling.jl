function get_camera_sample!(sampler::AbstractSampler, p_raster::Pnt2i)
    p_film = p_raster .+ get_pixel_2D!(sampler) # 1,2
    timesample = get_1D!(sampler)         # 3
    p_lens = get_2D!(sampler)             # 4,5
    return CameraSample(
        p_film,
        p_lens,
        timesample
    )
end

# samplers carry mutable per-pixel state (pixel, dimension, index...), so every
# tile/thread needs its own copy
function clone(as::AbstractSampler, ::Int64)
    return deepcopy(as)
end