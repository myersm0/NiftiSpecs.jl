using NiftiSpecs
using Test

@testset "NiftiSpecs.jl" begin

	@testset "Common" begin
		temp = NiftiIntent("NIFTI_INTENT_TRIANGLE")
		@test temp isa NiftiIntent{:TRIANGLE}
		@test convert(Int, temp) == 1009
		@test convert(Symbol, temp) == :TRIANGLE

		temp = CiftiStructure("CIFTI_STRUCTURE_CORTEX_LEFT")
		@test temp isa CiftiStructure{:CORTEX_LEFT}
		@test convert(Symbol, temp) == :CORTEX_LEFT

		temp = NiftiType("BOOL")
		@test temp isa NiftiType{:BOOL}
		@test convert(Type, temp) == Bool
		@test convert(Int, temp) == 1
		@test convert(Symbol, temp) == :BOOL

		temp = Endianness("LittleEndian")
		@test temp isa Endianness{:LittleEndian}
		@test convert(Symbol, temp) == :LittleEndian

	end



end
