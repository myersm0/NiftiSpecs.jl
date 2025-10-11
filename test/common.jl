using NiftiSpecs.Common
using Test

using NiftiSpecs.Common: validate

@testset "Common" begin

	@testset "NiftiIntent" begin
		temp = NiftiIntent("NIFTI_INTENT_TRIANGLE")
		@test temp isa NiftiIntent{:TRIANGLE}
		@test convert(Int32, temp) == Int32(1009)
		@test convert(Int16, temp) == Int16(1009)  # Test other integer types
		@test convert(Symbol, temp) == :TRIANGLE

		temp = NiftiIntent("TRIANGLE")
		@test temp isa NiftiIntent{:TRIANGLE}
		@test convert(Symbol, temp) == :TRIANGLE

		temp = NiftiIntent(1009)
		@test temp isa NiftiIntent{:TRIANGLE}
		@test convert(Symbol, temp) == :TRIANGLE

		temp = NiftiIntent(Int32(2))
		@test temp isa NiftiIntent{:CORREL}
		@test convert(Int32, temp) == Int32(2)

		@test NiftiIntent("NONE") isa NiftiIntent{:NONE}
		@test NiftiIntent("NIFTI_INTENT_NONE") isa NiftiIntent{:NONE}
		@test NiftiIntent(0) isa NiftiIntent{:NONE}
		
		@test NiftiIntent("TIME_SERIES") isa NiftiIntent{:TIME_SERIES}
		@test NiftiIntent(2001) isa NiftiIntent{:TIME_SERIES}
		
		@test NiftiIntent(-999) isa NiftiIntent{:UNKNOWN}
		@test convert(Int32, NiftiIntent{:UNKNOWN}()) == Int32(-1)
		
		@test_throws ErrorException NiftiIntent("INVALID_INTENT")
		@test_throws ErrorException NiftiIntent("NIFTI_INTENT_INVALID")
	end

	@testset "NiftiType" begin
		temp = NiftiType("NIFTI_TYPE_FLOAT32")
		@test temp isa NiftiType{:FLOAT32}
		@test convert(Type, temp) == Float32
		@test convert(Int16, temp) == Int16(16)
		@test convert(Symbol, temp) == :FLOAT32

		temp = NiftiType("BOOL")
		@test temp isa NiftiType{:BOOL}
		@test convert(Type, temp) == Bool
		@test convert(Int16, temp) == Int16(1)

		temp = NiftiType(16)
		@test temp isa NiftiType{:FLOAT32}
		@test convert(Type, temp) == Float32

		temp = NiftiType(Int16(256))
		@test temp isa NiftiType{:INT8}
		@test convert(Type, temp) == Int8

		@test convert(Type, NiftiType("COMPLEX64")) == ComplexF32
		@test convert(Type, NiftiType("COMPLEX128")) == ComplexF64
		
		@test convert(Type, NiftiType("RGB24")) == Nothing
		
		@test NiftiType(-999) isa NiftiType{:UNKNOWN}
		@test convert(Type, NiftiType{:UNKNOWN}()) == Nothing
		
		@test_throws ErrorException NiftiType("INVALID_TYPE")
	end

	@testset "CiftiStructure" begin
		temp = CiftiStructure("CIFTI_STRUCTURE_CORTEX_LEFT")
		@test temp isa CiftiStructure{:CORTEX_LEFT}
		@test convert(Symbol, temp) == :CORTEX_LEFT

		temp = CiftiStructure("CORTEX_LEFT")
		@test temp isa CiftiStructure{:CORTEX_LEFT}
		
		@test CiftiStructure("CORTEX_RIGHT") isa CiftiStructure{:CORTEX_RIGHT}
		@test CiftiStructure("CEREBELLUM") isa CiftiStructure{:CEREBELLUM}
		@test CiftiStructure("BRAIN_STEM") isa CiftiStructure{:BRAIN_STEM}
		@test CiftiStructure("HIPPOCAMPUS_LEFT") isa CiftiStructure{:HIPPOCAMPUS_LEFT}
		
		@test_throws ErrorException CiftiStructure("INVALID_STRUCTURE")
	end

	@testset "AnatomicalStructurePrimary" begin
		temp = AnatomicalStructurePrimary("ANATOMICAL_STRUCTURE_PRIMARY_CortexLeft")
		@test temp isa AnatomicalStructurePrimary{:CortexLeft}
		@test convert(Symbol, temp) == :CortexLeft

		temp = AnatomicalStructurePrimary("CortexLeft")
		@test temp isa AnatomicalStructurePrimary{:CortexLeft}
		
		@test AnatomicalStructurePrimary("CortexRight") isa AnatomicalStructurePrimary{:CortexRight}
		@test AnatomicalStructurePrimary("Cerebellum") isa AnatomicalStructurePrimary{:Cerebellum}
		
		@test_throws ErrorException AnatomicalStructurePrimary("InvalidStructure")
	end

	@testset "AnatomicalStructureSecondary" begin
		temp = AnatomicalStructureSecondary("ANATOMICAL_STRUCTURE_SECONDARY_GrayWhite")
		@test temp isa AnatomicalStructureSecondary{:GrayWhite}
		
		temp = AnatomicalStructureSecondary("Pial")
		@test temp isa AnatomicalStructureSecondary{:Pial}
		
		@test AnatomicalStructureSecondary("MidThickness") isa AnatomicalStructureSecondary{:MidThickness}
		
		@test_throws ErrorException AnatomicalStructureSecondary("Invalid")
	end

	@testset "TopologicalType" begin
		temp = TopologicalType("Closed")
		@test temp isa TopologicalType{:Closed}
		@test convert(Symbol, temp) == :Closed
		
		@test TopologicalType("Open") isa TopologicalType{:Open}
		@test TopologicalType("Cut") isa TopologicalType{:Cut}
		
		@test_throws ErrorException TopologicalType("Invalid")
	end

	@testset "EncodingType" begin
		temp = EncodingType("ASCII")
		@test temp isa EncodingType{:ASCII}
		@test convert(Symbol, temp) == :ASCII
		
		@test EncodingType("Base64Binary") isa EncodingType{:Base64Binary}
		@test EncodingType("GZipBase64Binary") isa EncodingType{:GZipBase64Binary}
		@test EncodingType("ExternalFileBinary") isa EncodingType{:ExternalFileBinary}
		
		@test_throws ErrorException EncodingType("InvalidEncoding")
	end

	@testset "Endianness" begin
		temp = Endianness("LittleEndian")
		@test temp isa Endianness{:LittleEndian}
		@test convert(Symbol, temp) == :LittleEndian
		
		@test Endianness("BigEndian") isa Endianness{:BigEndian}
		
		@test_throws ErrorException Endianness("MiddleEndian")
	end

	@testset "IndexingOrder" begin
		temp = IndexingOrder("RowMajorOrder")
		@test temp isa IndexingOrder{:RowMajorOrder}
		@test convert(Symbol, temp) == :RowMajorOrder
		
		@test IndexingOrder("ColumnMajorOrder") isa IndexingOrder{:ColumnMajorOrder}
		@test_throws ErrorException IndexingOrder("RandomOrder")
	end

	@testset "CoordinateSystem" begin
		temp = CoordinateSystem("UNKNOWN")
		@test temp isa CoordinateSystem{:UNKNOWN}
		@test convert(Symbol, temp) == :UNKNOWN
		
		@test CoordinateSystem("SCANNER_ANAT") isa CoordinateSystem{:SCANNER_ANAT}
		@test CoordinateSystem("ALIGNED_ANAT") isa CoordinateSystem{:ALIGNED_ANAT}
		@test CoordinateSystem("TALAIRACH") isa CoordinateSystem{:TALAIRACH}
		@test CoordinateSystem("MNI_152") isa CoordinateSystem{:MNI_152}
		
		@test_throws ErrorException CoordinateSystem("INVALID_COORD")
	end

	@testset "GeometricType" begin
		temp = GeometricType("Reconstruction")
		@test temp isa GeometricType{:Reconstruction}
		@test convert(Symbol, temp) == :Reconstruction
		
		@test GeometricType("Anatomical") isa GeometricType{:Anatomical}
		@test GeometricType("Inflated") isa GeometricType{:Inflated}
		@test GeometricType("Spherical") isa GeometricType{:Spherical}
		@test GeometricType("Flat") isa GeometricType{:Flat}
		
		@test_throws ErrorException GeometricType("Cubic")
	end

	@testset "Performance" begin
		# these should be allocation-free and fast when strings are constant
		@test (@allocated NiftiIntent("NIFTI_INTENT_CORREL")) == 0
		@test (@allocated NiftiType("FLOAT32")) == 0
		@test (@allocated CiftiStructure("CORTEX_LEFT")) == 0
		
		# integer construction should also be allocation-free
		@test (@allocated NiftiIntent(2)) == 0
		@test (@allocated NiftiType(16)) == 0
	end

	@testset "Edge cases" begin
		@test_throws ErrorException NiftiIntent("")
		@test validate(NiftiIntent{:CORREL})
		@test !validate(NiftiIntent{:FAKE_INTENT})
		@test validate(NiftiType{:FLOAT32})
		@test !validate(NiftiType{:FAKE_TYPE})
		@test validate(CiftiStructure{:CORTEX_LEFT})
		@test !validate(CiftiStructure{:FAKE_STRUCTURE})
	end

end

