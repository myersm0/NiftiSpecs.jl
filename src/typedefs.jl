
abstract type NiftiIntent end

const intent_string_map = Bijection{String,DataType}()
const intent_code_map = Bijection{Int32,DataType}()

macro define_intents(intents...)
	exprs = []
	for intent in intents
		name, code = intent.args
		tname = Symbol("NiftiIntent", name)
		push!(exprs, quote
			struct $tname <: NiftiIntent end
			typeobj = $tname
			push!(
				intent_string_map, 
				"NIFTI_INTENT_" * uppercase(replace($name, r"([a-z])([A-Z])" => s"\1_\2")) => typeobj
			)
			push!(intent_code_map, Int32($code) => typeobj)
		end)
	end
	return esc(Expr(:block, exprs...))
end

@define_intents(
	("None", 0), ("Correl", 2), ("Ttest", 3), ("Ftest", 4),
	("Zscore", 5), ("Chisq", 6), ("Beta", 7), ("Binom", 8),
	("Gamma", 9), ("Poisson", 10), ("Normal", 11), ("FtestNonc", 12),
	("ChisqNonc", 13), ("Logistic", 14), ("Laplace", 15), ("Uniform", 16),
	("TtestNonc", 17), ("Weibull", 18), ("Chi", 19), ("Invgauss", 20),
	("Extval", 21), ("Pval", 22), ("Logpval", 23), ("Log10pval", 24),
	("Estimate", 1001), ("Label", 1002), ("Neuroname", 1003), ("Genmatrix", 1004),
	("Symmatrix", 1005), ("Dispvect", 1006), ("Vector", 1007), ("Pointset", 1008),
	("Triangle", 1009), ("Quaternion", 1010), ("Dimless", 1011), ("TimeSeries", 2001),
	("NodeIndex", 2002), ("RgbVector", 2003), ("RgbaVector", 2004), ("Shape", 2005),
	("Unknown", -1)
)

@memoize Base.convert(::Type{NiftiIntent}, s::String) = 
	get(intent_string_map, s, NiftiIntentUnknown)

@memoize Base.convert(::Type{NiftiIntent}, code::Integer) = 
	get(intent_code_map, Int32(code), NiftiIntentUnknown)

Base.convert(::Type{<:Integer}, x::NiftiIntent) = 
	get(intent_code_map, typeof(x), -1)


abstract type BrainStructure end

const brainstructure_map = Bijection{String, DataType}()

macro define_structures(structs...)
	exprs = []
	for st in structs
		name = Symbol(st)
		push!(exprs, quote
			struct $name <: BrainStructure end
			typeobj = $name
			push!(
				brainstructure_map, 
				"CIFTI_STRUCTURE_" * uppercase(replace($st, r"([a-z])([A-Z])" => s"\1_\2")) => typeobj
			)
		end)
	end
	return esc(Expr(:block, exprs...))
end

@define_structures(
	("CortexLeft"), ("CortexRight"),
	("AccumbensLeft"), ("AccumbensRight"),
	("AmygdalaLeft"), ("AmygdalaRight"),
	("BrainStem"),
	("CaudateLeft"), ("CaudateRight"),
	("CerebellumLeft"), ("CerebellumRight"),
	("DiencephalonVentralLeft"), ("DiencephalonVentralRight"),
	("HippocampusLeft"), ("HippocampusRight"),
	("PallidumLeft"), ("PallidumRight"),
	("PutamenLeft"), ("PutamenRight"),
	("ThalamusLeft"), ("ThalamusRight"),
	("Cortex"), ("Cerebellum"),
	("CerebellarWhiteMatterLeft"), ("CerebellarWhiteMatterRight"),
	("OtherWhiteMatter"), ("OtherGreyMatter"),
	("AllWhiteMatter"), ("AllGreyMatter"),
	("OtherBrainStructure")
)

@memoize Base.convert(::Type{BrainStructure}, s::String) = 
	get(brainstructure_map, s, OtherBrainStructure)

abstract type NiftiType end

struct NiftiTypeBool <: NiftiType end
struct NiftiTypeUInt8 <: NiftiType end
struct NiftiTypeInt16 <: NiftiType end
struct NiftiTypeInt32 <: NiftiType end
struct NiftiTypeFloat32 <: NiftiType end
struct NiftiTypeComplex32 <: NiftiType end
struct NiftiTypeFloat64 <: NiftiType end
struct NiftiTypeRGB24 <: NiftiType end
struct NiftiTypeInt8 <: NiftiType end
struct NiftiTypeUInt16 <: NiftiType end
struct NiftiTypeUInt32 <: NiftiType end
struct NiftiTypeInt64 <: NiftiType end
struct NiftiTypeUInt64 <: NiftiType end
struct NiftiTypeComplex64 <: NiftiType end
struct NiftiTypeUnknown	<: NiftiType end

const nifti_type_string_map = Bijection{String, DataType}(
	"NIFTI_TYPE_BOOL" => NiftiTypeBool,
	"NIFTI_TYPE_INT8" => NiftiTypeInt8,
	"NIFTI_TYPE_INT16" => NiftiTypeInt16,
	"NIFTI_TYPE_INT32" => NiftiTypeInt32,
	"NIFTI_TYPE_FLOAT32" => NiftiTypeFloat32,
	"NIFTI_TYPE_COMPLEX32" => NiftiTypeComplex32,
	"NIFTI_TYPE_FLOAT64" => NiftiTypeFloat64,
	"NIFTI_TYPE_INT8" => NiftiTypeInt8,
	"NIFTI_TYPE_UINT16" => NiftiTypeUInt16,
	"NIFTI_TYPE_UINT32" => NiftiTypeUInt32,
	"NIFTI_TYPE_INT64" => NiftiTypeInt64,
	"NIFTI_TYPE_UINT64" => NiftiTypeUInt64,
	"NIFTI_TYPE_COMPLEX64" => NiftiTypeComplex64
)

const nifti_type_type_map = Bijection{DataType, DataType}(
	NiftiTypeBool => Bool,
	NiftiTypeInt8 => UInt8,
	NiftiTypeInt16 => Int16,
	NiftiTypeInt32 => Int32,
	NiftiTypeFloat32 => Float32,
	NiftiTypeComplex32 => ComplexF32,
	NiftiTypeFloat64 => Float64,
	NiftiTypeUInt8 => UInt8,
	NiftiTypeUInt16 => UInt16,
	NiftiTypeUInt32 => UInt32,
	NiftiTypeInt64 => Int64,
	NiftiTypeUInt64 => UInt64,
	NiftiTypeComplex64 => ComplexF64
)

const nifti_type_code_map = Bijection{DataType, Int16}(
	Bool => 1,
	Int8 => 2,
	Int16 => 4,
	Int32 => 8,
	Float32 => 16,
	ComplexF32 => 32,
	Float64 => 64,
	UInt8 => 256,
	UInt16 => 512,
	UInt32 => 768,
	Int64 => 1024,
	UInt64 => 1280,
	ComplexF64 => 1792
)

Base.convert(::Type{NiftiType}, s::AbstractString) =
	nifti_type_string_map[s]()

Base.convert(::Type{String}, dtype::NiftiType) =
	nifti_type_string_map(typeof(dtype))

Base.convert(::Type{<:Integer}, dtype::NiftiType) =
	nifti_type_code_map[typeof(dtype)]






