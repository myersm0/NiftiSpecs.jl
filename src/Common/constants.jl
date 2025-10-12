
abstract type NiftiConstant{S} end

function domain(::Type{T}) where T <: NiftiConstant end

function prefix(::Type{T}) where T <: NiftiConstant 
	return ""
end

function validate(::Type{T}) where {S, T <: NiftiConstant{S}}
	return S in domain(T)
end

function extensible(::Type{T}) where T <: NiftiConstant
	return false
end

struct NiftiIntent{S} <: NiftiConstant{S} end
prefix(::Type{NiftiIntent}) = "NIFTI_INTENT_"
domain(::Type{NiftiIntent}) = keys(intent_code_map)

struct NiftiType{S} <: NiftiConstant{S} end
prefix(::Type{NiftiType}) = "NIFTI_TYPE_"
domain(::Type{NiftiType}) = keys(datatype_julia_map)

struct CiftiStructure{S} <: NiftiConstant{S} end
prefix(::Type{CiftiStructure}) = "CIFTI_STRUCTURE_"
domain(::Type{CiftiStructure}) = brain_structures

struct AnatomicalStructurePrimary{S} <: NiftiConstant{S} end
prefix(::Type{AnatomicalStructurePrimary}) = "ANATOMICAL_STRUCTURE_PRIMARY_"
domain(::Type{AnatomicalStructurePrimary}) = structures_primary

struct AnatomicalStructureSecondary{S} <: NiftiConstant{S} end
prefix(::Type{AnatomicalStructureSecondary}) = "ANATOMICAL_STRUCTURE_SECONDARY_"
domain(::Type{AnatomicalStructureSecondary}) = structures_secondary

struct EncodingType{S} <: NiftiConstant{S} end
domain(::Type{EncodingType}) = encoding_types

struct Endianness{S} <: NiftiConstant{S} end
domain(::Type{Endianness}) = endian_types

struct IndexingOrder{S} <: NiftiConstant{S} end
domain(::Type{IndexingOrder}) = indexing_orders

struct TopologicalType{S} <: NiftiConstant{S} end
domain(::Type{TopologicalType}) = topological_types
extensible(::Type{TopologicalType}) = true

struct CoordinateSystem{S} <: NiftiConstant{S} end
domain(::Type{CoordinateSystem}) = coordinate_systems
extensible(::Type{CoordinateSystem}) = true

struct GeometricType{S} <: NiftiConstant{S} end
domain(::Type{GeometricType}) = geometric_types
extensible(::Type{GeometricType}) = true

# generic constructor for all NiftiConstant subtypes
@generated function (::Type{T})(s::AbstractString) where T <: NiftiConstant
	quote
		s_clean = replace(s, Regex("^$(prefix(T))") => "")
		sym = Symbol(s_clean)
		validate($T{sym}) || error("Unknown value for $($T): $s")
		return $(T){sym}()
	end
end

@memoize function NiftiIntent(code::Integer)
	sym = get(inverse(intent_code_map), Int32(code), :UNKNOWN)
	return NiftiIntent{sym}()
end

@memoize function NiftiType(code::Integer)
	sym = get(inverse(datatype_code_map), Int16(code), :UNKNOWN)
	return NiftiType{sym}()
end


