
function generate_constructors(T::Type, value_source, prefix_str::String="")
	# get the base type name without parameters
	type_name = if T isa UnionAll
		T.body.name.name
	else
		nameof(T)
	end
	
	# collect all values
	values = if isa(value_source, Bijection)
		collect(keys(value_source))
	else
		collect(value_source)
	end
	
	# generate Val methods
	for sym in values
		sym_str = string(sym)
		full_str = prefix_str * sym_str
		
		# pre-compute the symbols at compile time
		full_sym = Symbol(full_str)
		short_sym = Symbol(sym_str)
		
		# method for full string
		if !isempty(prefix_str)
			@eval @inline function $type_name(::Val{$(QuoteNode(full_sym))})
				$type_name{$(QuoteNode(sym))}()
			end
		end
		
		# method for short string
		@eval @inline function $type_name(::Val{$(QuoteNode(short_sym))})
			$type_name{$(QuoteNode(sym))}()
		end
	end
	
	# build the dispatcher WITHOUT uppercase, WITH pre-computed symbols
	if_expr = :(error("Unknown value: ", s))
	
	for sym in reverse(values)
		sym_str = string(sym)
		full_str = prefix_str * sym_str
		
		# pre-compute the symbols
		full_sym = Symbol(full_str)
		short_sym = Symbol(sym_str)
		
		if !isempty(prefix_str)
			# check exact string, use pre-computed symbol
			if_expr = :(if s === $full_str
				return $type_name(Val{$(QuoteNode(full_sym))}())
			else
				$if_expr
			end)
		else
			if_expr = :(if s === $sym_str
				return $type_name(Val{$(QuoteNode(short_sym))}())
			else
				$if_expr
			end)
		end
	end
	
	# also check without prefix
	if !isempty(prefix_str)
		for sym in reverse(values)
			sym_str = string(sym)
			short_sym = Symbol(sym_str)
			
			if_expr = :(if s === $sym_str
				return $type_name(Val{$(QuoteNode(short_sym))}())
			else
				$if_expr
			end)
		end
	end
	
	 # create the function (no allocations)
	@eval @inline function $type_name(s::AbstractString)
		$if_expr
	end
end

# apply to all types
generate_constructors(NiftiIntent, intent_code_map, "NIFTI_INTENT_")
generate_constructors(NiftiType, datatype_code_map, "NIFTI_TYPE_")
generate_constructors(CiftiStructure, brain_structures, "CIFTI_STRUCTURE_")
generate_constructors(AnatomicalStructurePrimary, structures_primary, "ANATOMICAL_STRUCTURE_PRIMARY_")
generate_constructors(AnatomicalStructureSecondary, structures_secondary, "ANATOMICAL_STRUCTURE_SECONDARY_")
generate_constructors(TopologicalType, topological_types, "")
generate_constructors(EncodingType, encoding_types, "")
generate_constructors(Endianness, endian_types, "")
generate_constructors(IndexingOrder, indexing_orders, "")
generate_constructors(CoordinateSystem, coordinate_systems, "")
generate_constructors(GeometricType, geometric_types, "")

# generate integer constructors where applicable
function generate_integer_constructor(T::Type, code_map::Bijection{Symbol, <:Integer})
	type_name = if T isa UnionAll
		T.body.name.name
	else
		nameof(T)
	end
	
	# build the if-else chain from inside out
	if_expr = quote
		sym = get(inverse($code_map), typeof(x)(x), :UNKNOWN)
		if sym == :UNKNOWN
			error("Unknown code for $($string(type_name)): ", x)
		else
			return $type_name{sym}()
		end
	end
	
	# build from the end backwards
	for (sym, code) in reverse(collect(code_map))
		if_expr = :(if x == $code
			return $type_name{$(QuoteNode(sym))}()
		else
			$if_expr
		end)
	end
	
	@eval @inline function $type_name(x::Integer)
		$if_expr
	end
end

generate_integer_constructor(NiftiIntent, intent_code_map)
generate_integer_constructor(NiftiType, datatype_code_map)


