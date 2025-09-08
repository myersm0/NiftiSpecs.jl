module NiftiSpecs

using Bijections
using Memoize

include("typedefs.jl")
include("conversion.jl")
include("accessors.jl")
export data, metadata, header

end
