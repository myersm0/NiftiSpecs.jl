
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

@memoize parse_intent(s::String) = get(intent_string_map, s, NiftiIntentUnknown)

parse_intent(code::Integer) = get(intent_code_map, Int32(code), NiftiIntentUnknown)

intent_code(x::NiftiIntent) = intent_code_map(typeof(x))

abstract type BrainStructure end

const brainstructure_map = Bijection{String, DataType}()

macro define_structures(structs...)
	exprs = []
	for st in structs
		name = st
		push!(exprs, quote
			struct $name <: BrainStructure end
			typeobj = $name
			push!(
				brainstructure_map, 
				"CIFTI_STRUCTURE_" * uppercase(replace($name, r"([a-z])([A-Z])" => s"\1_\2")) => typeobj
			)
			push!(brainstructure_map, string(typeobj) => typeobj)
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

@memoize parse_brainstructure(s::String) = get(brainstructure_map, s, BrainStructureOther)

@memoize parse_datatype(x::Integer) = getindex(Dict(
	1 => Bool,
	2 => UInt8,
	4 => Int16,
	8 => Int32,
	16 => Float32,
	32 => ComplexF32,
	64 => Float64,
	256 => Int8,
	512 => UInt16,
	768 => UInt32,
	1024 => Int64,
	1280 => UInt64,
	1792 => ComplexF64,
), x)

@memoize parse_datatype(x::String) = getindex(Dict(
	"NIFTI_TYPE_BOOL" => Bool,
	"NIFTI_TYPE_UINT8" => UInt8,
	"NIFTI_TYPE_INT16" => Int16,
	"NIFTI_TYPE_INT32" => Int32,
	"NIFTI_TYPE_FLOAT32" => Float32,
	"NIFTI_TYPE_COMPLEX64" => ComplexF32,
	"NIFTI_TYPE_FLOAT64" => Float64,
	"NIFTI_TYPE_RGB24" => UInt8,
	"NIFTI_TYPE_INT8" => Int8,
	"NIFTI_TYPE_UINT16" => UInt16,
	"NIFTI_TYPE_UINT32" => UInt32,
	"NIFTI_TYPE_INT64" => Int64,
	"NIFTI_TYPE_UINT64" => UInt64,
	"NIFTI_TYPE_COMPLEX128" => ComplexF64,
), x)


