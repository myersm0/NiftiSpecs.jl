
module NiftiSpecs

include("Common/src/Common.jl")
include("Nifti/src/Nifti.jl")
include("Cifti/src/Cifti.jl")
#include("Gifti/src/Gifti.jl")

using .Common
using .Nifti
using .Cifti
#using .Gifti

export data, metadata, header

end



