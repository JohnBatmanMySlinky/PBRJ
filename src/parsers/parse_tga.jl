"""
    TGAParser

Truevision TGA (Targa) image parser in pure Julia, with no dependencies.

    include("TGAParser.jl")
    using .TGAParser

    img = read_tga("sprite.tga")
    img.pixels[1, 1]        # top-left pixel, as RGBA8

Supports image types 1, 2, 3 (raw) and 9, 10, 11 (RLE): colour-mapped,
true-colour and greyscale, all four pixel origins, and the TGA 2.0
footer/extension area.
"""

struct TGAError <: Exception
    msg::String
end
Base.showerror(io::IO, e::TGAError) = print(io, "TGAError: ", e.msg)

fail(msg...) = throw(TGAError(string(msg...)))

"""
    RGBA8(r, g, b, a)

8-bit-per-channel pixel. It has the same memory layout as
`ColorTypes.RGBA{N0f8}`, so a pixel matrix can be `reinterpret`ed to it.
"""
struct RGBA8
    r::UInt8
    g::UInt8
    b::UInt8
    a::UInt8
end

"The 18-byte TGA header, with fields in file order."
struct TGAHeader
    id_length::Int
    colormap_type::Int
    image_type::Int
    colormap_first::Int
    colormap_length::Int
    colormap_depth::Int
    x_origin::Int
    y_origin::Int
    width::Int
    height::Int
    depth::Int
    descriptor::UInt8
end

"Metadata from the optional TGA 2.0 extension area."
struct TGAExtension
    author::String
    comments::String
    "(month, day, year, hour, minute, second); all zero if unset"
    timestamp::NTuple{6,Int}
    job_name::String
    software::String
    "software version number, or `nothing` if unset"
    software_version::Union{Nothing,Float64}
    "pixel width / height, or `nothing` if unset"
    pixel_aspect::Union{Nothing,Float64}
    gamma::Union{Nothing,Float64}
    "0-2: no usable alpha, 3: straight alpha, 4: premultiplied alpha"
    attributes_type::Int
end

"""
Decoded image. `pixels` is a `height x width` matrix whose `[1, 1]` element is
the top-left pixel, whatever order the file stored them in.
"""
struct TGAImage
    header::TGAHeader
    "raw image ID field, often empty"
    id::Vector{UInt8}
    pixels::Matrix{RGBA8}
    extension::Union{Nothing,TGAExtension}
end

Base.size(img::TGAImage) = size(img.pixels)

function Base.show(io::IO, img::TGAImage)
    h = img.header
    kind = ("colour-mapped", "true-colour", "greyscale")[h.image_type & 7]
    print(io, "TGAImage(", h.width, "x", h.height, ", ", h.depth, "-bit ", kind,
          is_rle(h) ? ", RLE)" : ")")
end

is_rle(h::TGAHeader)       = h.image_type >= 9
base_type(h::TGAHeader)    = h.image_type & 7            # 1 mapped, 2 true, 3 grey
alpha_bits(h::TGAHeader)   = Int(h.descriptor & 0x0f)
right_to_left(h::TGAHeader) = (h.descriptor & 0x10) != 0
top_to_bottom(h::TGAHeader) = (h.descriptor & 0x20) != 0
bytes_for(bits::Integer)   = (bits + 7) >> 3

# ---------------------------------------------------------------------------
# Little-endian reads. Offsets are 0-based, matching the TGA specification.

u8(d, off)  = Int(d[off + 1])
u16(d, off) = u8(d, off) | u8(d, off + 1) << 8
u32(d, off) = u16(d, off) | u16(d, off + 2) << 16

"Fixed-width, NUL-terminated text field. Bytes are read as Latin-1."
function text(d, off, len)
    field = @view d[off+1:off+len]
    stop = something(findfirst(iszero, field), len + 1)
    return String(rstrip(join(Char(b) for b in @view field[1:stop-1])))
end

# ---------------------------------------------------------------------------
# Header

function parse_header(d::Vector{UInt8})
    length(d) >= 18 || fail("file is too short for a TGA header (", length(d), " bytes)")
    h = TGAHeader(u8(d, 0), u8(d, 1), u8(d, 2),
                  u16(d, 3), u16(d, 5), u8(d, 7),
                  u16(d, 8), u16(d, 10), u16(d, 12), u16(d, 14),
                  u8(d, 16), d[18])
    validate(h)
    return h
end

# TGA has no magic number at the start, so these checks are also what rejects
# files that are not TGA at all.
function validate(h::TGAHeader)
    h.image_type == 0 && fail("file contains no image data (image type 0)")
    h.image_type in (1, 2, 3, 9, 10, 11) ||
        fail("unsupported image type ", h.image_type, "; this may not be a TGA file")
    h.colormap_type in (0, 1) || fail("invalid colour map type ", h.colormap_type)
    (h.width > 0 && h.height > 0) || fail("empty image (", h.width, "x", h.height, ")")
    (h.descriptor & 0xc0) == 0 || fail("interleaved pixel data is not supported")

    depths = ((8, 15, 16), (15, 16, 24, 32), (8, 16))[base_type(h)]
    h.depth in depths ||
        fail("unsupported pixel depth ", h.depth, " for image type ", h.image_type)

    if base_type(h) == 1
        (h.colormap_type == 1 && h.colormap_length > 0) ||
            fail("colour-mapped image has no colour map")
        h.colormap_depth in (15, 16, 24, 32) ||
            fail("unsupported colour map depth ", h.colormap_depth)
    end
    return nothing
end

# ---------------------------------------------------------------------------
# TGA 2.0 footer and extension area

const SIGNATURE = codeunits("TRUEVISION-XFILE")
const EXTENSION_SIZE = 495

"""
Read the extension area, or return `nothing` if it is absent or its offset is
bad. The metadata is optional, so damage here never stops the image decoding.
"""
function parse_extension(d::Vector{UInt8})
    n = length(d)
    n >= 18 + 26 || return nothing
    @view(d[n-17:n-2]) == SIGNATURE || return nothing
    o = u32(d, n - 26)
    (o >= 18 && o + EXTENSION_SIZE <= n) || return nothing
    u16(d, o) >= EXTENSION_SIZE || return nothing

    ratio(off) = u16(d, off + 2) == 0 ? nothing : u16(d, off) / u16(d, off + 2)
    comments = rstrip(join((text(d, o + 43 + 81i, 81) for i in 0:3), '\n'))
    version = u16(d, o + 467)

    return TGAExtension(text(d, o + 2, 41), String(comments),
                        ntuple(i -> u16(d, o + 367 + 2(i - 1)), 6),
                        text(d, o + 379, 41), text(d, o + 426, 41),
                        version == 0 ? nothing : version / 100,
                        ratio(o + 474), ratio(o + 478), u8(d, o + 494))
end

# ---------------------------------------------------------------------------
# Pixel formats. Each function decodes one pixel at 0-based byte offset `o`.

expand5(v) = (v << 3 | v >> 2) % UInt8

function px16(d, o, alpha::Bool)                          # ARRRRRGG GGGBBBBB
    v = u16(d, o)
    a = (!alpha || v & 0x8000 != 0) ? 0xff : 0x00
    return RGBA8(expand5(v >> 10 & 31), expand5(v >> 5 & 31), expand5(v & 31), a)
end
px24(d, o) = @inbounds RGBA8(d[o+3], d[o+2], d[o+1], 0xff)
px32(d, o, alpha::Bool) =
    @inbounds RGBA8(d[o+3], d[o+2], d[o+1], alpha ? d[o+4] : 0xff)
grey8(d, o) = @inbounds RGBA8(d[o+1], d[o+1], d[o+1], 0xff)
grey16(d, o, alpha::Bool) =                               # luminance, alpha
    @inbounds RGBA8(d[o+1], d[o+1], d[o+1], alpha ? d[o+2] : 0xff)

"Decide whether the file's alpha channel is meaningful."
function use_alpha(h::TGAHeader, ext, mode::Symbol)
    mode === :keep && return true
    mode === :ignore && return false
    mode === :auto || throw(ArgumentError("alpha must be :auto, :keep or :ignore"))
    ext !== nothing && ext.attributes_type in (1, 2) && return false
    return alpha_bits(h) > 0
end

function parse_colormap(d, offset, h::TGAHeader, alpha::Bool, mode::Symbol)
    bits = h.colormap_depth
    step = bytes_for(bits)
    at(i) = offset + i * step
    idx = 0:h.colormap_length-1
    bits == 24 && return [px24(d, at(i)) for i in idx]
    bits == 15 && return [px16(d, at(i), false) for i in idx]
    bits == 16 && return [px16(d, at(i), alpha) for i in idx]
    # The descriptor describes pixels rather than palette entries, so writers
    # often leave its alpha count at 0 even when a 32-bit palette has alpha.
    # Trust the palette unless every entry is transparent.
    if mode === :auto && !alpha
        alpha = any(i -> d[at(i)+4] != 0, idx)
    end
    return [px32(d, at(i), alpha) for i in idx]
end

# ---------------------------------------------------------------------------
# RLE

"""
Expand RLE packets into `n` raw pixels of `bpp` bytes each. Packets may cross
scanlines: TGA 2.0 forbids it, but TGA 1.0 writers do it.
"""
function unpack_rle(d::Vector{UInt8}, pos::Int, n::Int, bpp::Int)
    # One packet yields at most 128 pixels from 1 + bpp bytes. Checking this
    # first stops a tiny corrupt file from forcing a multi-gigabyte allocation.
    cld(n, 128) * (1 + bpp) <= length(d) - pos || fail("RLE data is truncated")

    out = Vector{UInt8}(undef, n * bpp)
    o = 0
    while o < length(out)
        pos < length(d) || fail("RLE data is truncated")
        packet = d[pos+1]
        pos += 1
        len = (Int(packet & 0x7f) + 1) * bpp              # output bytes
        o + len <= length(out) || fail("RLE packet runs past the end of the image")
        if packet & 0x80 != 0                             # one pixel, repeated
            pos + bpp <= length(d) || fail("RLE data is truncated")
            @inbounds for k in 0:len-1
                out[o+k+1] = d[pos+k%bpp+1]
            end
            pos += bpp
        else                                              # literal pixels
            pos + len <= length(d) || fail("RLE data is truncated")
            copyto!(out, o + 1, d, pos + 1, len)
            pos += len
        end
        o += len
    end
    return out
end

# ---------------------------------------------------------------------------
# Assembly

"Decode every pixel with `decode(offset)`, placing `[1, 1]` at the top left."
function assemble(decode::F, h::TGAHeader, base::Int, bpp::Int) where {F}
    w, ht = h.width, h.height
    pixels = Matrix{RGBA8}(undef, ht, w)
    for row in 0:ht-1
        y = top_to_bottom(h) ? row + 1 : ht - row
        for col in 0:w-1
            x = right_to_left(h) ? w - col : col + 1
            pixels[y, x] = decode(base + (row * w + col) * bpp)
        end
    end
    return pixels
end

function decode_pixels(raw::Vector{UInt8}, base::Int, h::TGAHeader,
                       palette::Vector{RGBA8}, alpha::Bool)
    bpp = bytes_for(h.depth)
    kind = base_type(h)
    if kind == 1
        first = h.colormap_first
        wide = bpp == 2
        return assemble(h, base, bpp) do o
            i = (wide ? u16(raw, o) : u8(raw, o)) - first + 1
            checkbounds(Bool, palette, i) ||
                fail("pixel refers to missing colour map entry ", i + first - 1)
            @inbounds palette[i]
        end
    elseif kind == 3
        h.depth == 8 && return assemble(o -> grey8(raw, o), h, base, bpp)
        return assemble(o -> grey16(raw, o, alpha), h, base, bpp)
    end
    h.depth == 24 && return assemble(o -> px24(raw, o), h, base, bpp)
    h.depth == 32 && return assemble(o -> px32(raw, o, alpha), h, base, bpp)
    a16 = alpha && h.depth == 16
    return assemble(o -> px16(raw, o, a16), h, base, bpp)
end

"""
    parse_tga(data::AbstractVector{UInt8}; alpha = :auto) -> TGAImage

Parse a TGA file held in memory. Throws [`TGAError`](@ref) on malformed input.

`alpha` controls the alpha channel:
- `:auto` uses it only if the file declares one, and is opaque otherwise
- `:keep` always uses the stored bits, for files that forget to declare alpha
- `:ignore` makes every pixel opaque

Premultiplied alpha (`extension.attributes_type == 4`) is returned as stored.
"""
function parse_tga(data::AbstractVector{UInt8}; alpha::Symbol = :auto)
    d = convert(Vector{UInt8}, data)
    h = parse_header(d)
    ext = parse_extension(d)
    keep = use_alpha(h, ext, alpha)

    # Layout: header | image ID | colour map | pixels | optional 2.0 areas
    map_start = 18 + h.id_length
    map_bytes = h.colormap_type == 1 ? h.colormap_length * bytes_for(h.colormap_depth) : 0
    start = map_start + map_bytes
    start <= length(d) || fail("file is truncated before the pixel data")

    id = d[19:map_start]
    palette = base_type(h) == 1 ? parse_colormap(d, map_start, h, keep, alpha) : RGBA8[]

    n = h.width * h.height
    bpp = bytes_for(h.depth)
    if is_rle(h)
        raw, base = unpack_rle(d, start, n, bpp), 0
    else
        start + n * bpp <= length(d) ||
            fail("pixel data is truncated: need ", n * bpp, " bytes, found ", length(d) - start)
        raw, base = d, start
    end
    return TGAImage(h, id, decode_pixels(raw, base, h, palette, keep), ext)
end

"""
    read_tga(path_or_io; alpha = :auto) -> TGAImage

Read and parse a TGA file. See [`parse_tga`](@ref) for `alpha`.
"""
read_tga(src::Union{AbstractString,IO}; alpha::Symbol = :auto) =
    parse_tga(read(src); alpha = alpha)
