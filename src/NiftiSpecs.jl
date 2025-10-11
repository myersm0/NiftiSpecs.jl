
module NiftiSpecs

include("Common/Common.jl")
include("Nifti/Nifti.jl")
include("Cifti/Cifti.jl")
#include("Gifti/Gifti.jl")

using .Common
using .Nifti
using .Cifti
#using .Gifti

export data, metadata, header

end



