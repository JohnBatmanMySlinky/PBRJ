struct Scene{B<:AbstractBVHAccel}
    lights::Vector{Handle{:Light}}
    b::B
    bounds::Bounds3

    function Scene(lights::Vector{AbstractLight}, b::B) where B<:AbstractBVHAccel
        new{B}(to_light_handle.(lights), b, world_bounds(b))
    end
end
