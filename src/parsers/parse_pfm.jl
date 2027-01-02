"""
    read_pfm(path) -> Matrix{RGB{Float32}}

Read a Portable FloatMap (`PF` colour or `Pf` greyscale). The result is
`height x width` with `[1, 1]` at the top left. Greyscale values are copied to
all three channels. Values are linear and may exceed 1.

Expects `RGB` (ColorTypes / Colors / Images) to be in scope.
"""
function read_pfm(path::AbstractString)::Matrix{RGB{Float32}}
    d = read(path)

    # Header: magic, width, height, scale, then one whitespace before the data.
    # Clamping to ASCII keeps the binary data that follows from upsetting the regex.
    # At most 8 digits per dimension, so the size check below cannot overflow.
    head = String(min.(d[1:min(end, 256)], 0x7f))
    m = match(r"^(PF|Pf)\s+(\d{1,8})\s+(\d{1,8})\s+([-+.\deE]+)(?:\r\n|\s)", head)
    m === nothing && error("not a valid PFM file: $path")

    channels = m[1] == "PF" ? 3 : 1
    w, h = parse(Int, m[2]), parse(Int, m[3])
    scale = tryparse(Float32, m[4])
    (w > 0 && h > 0) || error("empty PFM image ($(w)x$(h)): $path")
    (scale !== nothing && isfinite(scale) && scale != 0) ||
        error("bad PFM scale \"$(m[4])\": $path")

    start = ncodeunits(m.match)
    nbytes = 4 * channels * w * h
    start + nbytes <= length(d) || error("PFM pixel data is truncated: $path")

    # The sign of the scale gives the byte order, its magnitude a multiplier.
    raw = reinterpret(Float32, d[start+1:start+nbytes])
    little, k = scale < 0, abs(scale)
    value(i) = k * (little ? ltoh(raw[i]) : ntoh(raw[i]))

    pixels = Matrix{RGB{Float32}}(undef, h, w)
    for row in 1:h, col in 1:w
        i = ((row - 1) * w + col - 1) * channels + 1
        # PFM stores the bottom row first
        pixels[h-row+1, col] = channels == 3 ?
            RGB{Float32}(value(i), value(i + 1), value(i + 2)) :
            RGB{Float32}(value(i), value(i), value(i))
    end
    return pixels
end