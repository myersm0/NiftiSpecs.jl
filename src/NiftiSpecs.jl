module NiftiSpecs

using Bijections
using Memoize

include("maps.jl")
include("specs.jl")
include("conversion.jl")
include("accessors.jl")
export data, metadata, header

end
