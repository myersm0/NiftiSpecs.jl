module NiftiSpecs

using Bijections
using Memoize

include("typedefs.jl")
export parse_intent, parse_brainstructure, parse_datatype

include("accessors.jl")
export data, metadata, header

end
