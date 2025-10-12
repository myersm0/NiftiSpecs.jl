
function generate_constructors(T::Type)
	# get the base type name without parameters
	type_name = T isa UnionAll ? T.body.name.name : nameof(T)
	values = domain(T)
	prefix_str = prefix(T)
	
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
	
	if extensible(T)
		if_expr = quote
			unknown_sym = Symbol("UNKNOWN_", s)
			return $type_name{unknown_sym}()
		end
	else
		if_expr = :(error("unknown value: ", s))
	end

	for sym in reverse(collect(values))
		sym_str = string(sym)
		full_str = prefix_str * sym_str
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
		for sym in reverse(collect(values))
			sym_str = string(sym)
			short_sym = Symbol(sym_str)
			if_expr = :(if s === $sym_str
				return $type_name(Val{$(QuoteNode(short_sym))}())
			else
				$if_expr
			end)
		end
	end
	
	@eval @inline function $type_name(s::AbstractString)
		$if_expr
	end
end

# apply to all types
generate_constructors(NiftiIntent)
generate_constructors(NiftiType)
generate_constructors(CiftiStructure)
generate_constructors(AnatomicalStructurePrimary)
generate_constructors(AnatomicalStructureSecondary)
generate_constructors(TopologicalType)
generate_constructors(EncodingType)
generate_constructors(Endianness)
generate_constructors(IndexingOrder)
generate_constructors(CoordinateSystem)
generate_constructors(GeometricType)

# generate integer constructors where applicable
function generate_integer_constructor(T::Type, code_map::Bijection{Symbol, <:Integer})
	type_name = T isa UnionAll ? T.body.name.name : nameof(T)
	
	# build the if-else chain from inside out
	if extensible(T)
		if_expr = quote
			sym = get(inverse($code_map), typeof(x)(x), :UNKNOWN)
			if sym == :UNKNOWN
				error("unknown code for $($string(type_name)): ", x)
			else
				return $type_name{sym}()
			end
		end
	else
		if_expr = :(error("unknown code for $($string($type_name)): ", x))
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


