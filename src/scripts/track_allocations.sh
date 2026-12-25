#!/bin/bash
# Per-line allocation tracking for a scene.
#   1. deletes stale .mem files under src/
#   2. renders once to compile, clears malloc counters, renders again (measured)
#   3. ranks the worst lines with Coverage.analyze_malloc and writes a report
#
# Usage (from anywhere):
#   sh scripts/track_allocations.sh [scene] [dim] [spp] [top_n]
#   sh scripts/track_allocations.sh 7 50 4 40

SCENE=${1:-7}
DIM=${2:-50}
SPP=${3:-4}
TOP_N=${4:-40}

SRC_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$SRC_DIR" || exit 1  # scenes load assets relative to src/

REPORT="alloc_report_scene${SCENE}.txt"

echo "Cleaning stale .mem files"
find "$SRC_DIR" -name "*.mem" -delete

echo "Tracking allocations: scene $SCENE, ${DIM}x${DIM}, $SPP spp"
julia --track-allocation=user -e '
include("RayTracing.jl")
using Profile

parsed_args = RayTracing.parse_commandline()
parsed_args["scene-number"] = '"$SCENE"'
parsed_args["image-dim"] = Int['"$DIM"', '"$DIM"']
parsed_args["samples-per-pixel"] = '"$SPP"'
parsed_args["file-name"] = "alloc_scene'"$SCENE"'.exr"

RayTracing.global_logger(RayTracing.setup_logging(parsed_args["debug"]))
RayTracing.Random.seed!(parsed_args["seed"])
I, scene = RayTracing.build_scene(parsed_args)

println("Run once for compile")
RayTracing.render(I, scene, parsed_args)

println("Clearing malloc data")
Profile.clear_malloc_data()

println("Measured run")
@time RayTracing.render(I, scene, parsed_args)
' || exit 1

echo "Analyzing"
julia -e '
using Coverage, Printf
allocs = filter(a -> a.bytes > 0, analyze_malloc("'"$SRC_DIR"'"))
total = sum(a -> a.bytes, allocs; init=0)
top = reverse(allocs[max(1, end-'"$TOP_N"'+1):end])

open("'"$REPORT"'", "w") do io
    for out in (stdout, io)
        @printf(out, "Total tracked: %.2f MiB across %d lines\n\n", total / 2^20, length(allocs))
        @printf(out, "%12s  %6s  %s\n", "bytes", "%", "location")
        for a in top
            file = relpath(replace(a.filename, r"\.\d+\.mem$" => ""), "'"$SRC_DIR"'")
            @printf(out, "%12d  %5.1f%%  %s:%d\n", a.bytes, 100a.bytes / total, file, a.linenumber)
        end
    end
end
println("\nReport saved to '"$SRC_DIR/$REPORT"'")
'

echo "Removing .mem files"
find "$SRC_DIR" -name "*.mem" -delete
