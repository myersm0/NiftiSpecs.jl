module Common

using Bijections
using Memoize

include("maps.jl")

include("constants.jl")
export NiftiConstant, NiftiIntent, CiftiStructure, NiftiType
export AnatomicalStructurePrimary, AnatomicalStructureSecondary
export EncodingType, Endianness, IndexingOrder
export CoordinateSystem, GeometricType, TopologicalType

include("conversion.jl")
include("headers.jl")
include("filetypes.jl")

include("accessors.jl")
export data, metadata, header

# compile-time generation of all specification-defined strings
# and their mappings to types
include("generators.jl")

end
