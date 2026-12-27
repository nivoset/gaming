# GDTracery f87e454. Local changes: dropped the unused Modifiers and UniversalModifiers
# classes to avoid retained resources at shutdown, and stripped trailing whitespace.
class_name Tracery
extends RefCounted


# Main grammar
class Grammar extends RefCounted:


	var rng : RandomNumberGenerator = null: get = get_rng, set = set_rng # The random number generator

	var _modifier_lookup : Dictionary = {} # Modifier function table
	var _rules : Dictionary = {} # The rules
	var _save_data : Dictionary = {} # The saved data
	var _expansion_regex : RegEx = null # The expansion regex
	var _save_symbol_regex : RegEx = null # The save symbol regex


	func _init( rules : Dictionary ):
		# Expansion regex
		_expansion_regex = RegEx.new()
		_expansion_regex.compile( "(?<!\\[|:)(?!\\])#.+?(?<!\\[|:)#(?!\\])" )

		# Save symbol regex
		_save_symbol_regex = RegEx.new()
		_save_symbol_regex.compile( "\\[.+?\\]" )

		# Default random number generator
		rng = RandomNumberGenerator.new()

		# Randomize seed
		rng.randomize()

		# Populate the rules list
		_rules = rules.duplicate( true )


	func add_modifier( key : String, object : Object, function : String ) -> void:
		_modifier_lookup[ key ] = [ object, function ]


	func add_modifiers( modifiers : Dictionary ) -> void:
		for k in modifiers.keys():
			_modifier_lookup[ k ] = modifiers[ k ]


	func set_rng( in_rng : RandomNumberGenerator ) -> void:
		rng = in_rng


	func get_rng() -> RandomNumberGenerator:
		return rng


	func flatten( rule : String ) -> String:
		var expansion_matches = _expansion_regex.search_all( rule )

		if expansion_matches.is_empty():
			_resolve_save_symbols( rule )

		for match_result in expansion_matches:
			# Get hold of the match value
			var match_value = match_result.strings[0]

			# Resolve save symbols
			_resolve_save_symbols( match_value )

			# Remove the # surrounding the symbol name
			var match_name = match_value.replace( "#", "" )

			# Remove the save symbols
			match_name = _save_symbol_regex.sub( match_name, "", true )

			# Take match name until the first '.' if it exists
			var dot_index = match_name.find( "." )
			if dot_index >= 0:
				match_name = match_name.substr( 0, dot_index )

			# Get modifiers
			var modifiers = _get_modifiers( match_value )

			# Look for the selected rule in either the rules, saved data or as a standalone rule
			var selected_rule = match_name
			if _rules.has( match_name ):
				selected_rule = _rules[ match_name ]
			elif _save_data.has( match_name ):
				selected_rule = _save_data[ match_name ]

			# A rule is either an array or a single entry/string
			if typeof( selected_rule ) == TYPE_ARRAY:
				var rand_index  = rng.randi() % selected_rule.size()
				var chosen = selected_rule[ rand_index ] as String
				var resolved = flatten( chosen )

				resolved = _apply_modifiers( resolved, modifiers )

				rule = _replace_first( rule, match_value, resolved )
			else:
				var resolved = flatten( selected_rule )

				resolved = _apply_modifiers( resolved, modifiers )

				rule = _replace_first( rule, match_value, resolved )

		# Done
		return rule


	func _resolve_save_symbols( rule : String ) -> void:
		var save_matches = _save_symbol_regex.search_all( rule )
		for match_result in save_matches:
			var match_value = match_result.strings[0]

			var save = match_value.replace( "[", "" ).replace( "]", "" )

			var save_split = save.split(":")

			if save_split.size() == 2:
				var name = save_split[0]
				var data = flatten( save_split[1] )
				_save_data[ name ] = data
			else:
				var name = save
				var data = flatten( "#" + save + "#" )
				_save_data[ name ] = data


	func _get_modifiers( symbol : String ) -> Array[String]:
		var typed_modifiers : Array[String] = []
		var modifiers = symbol.replace( "#", "" ).split( "." )
		typed_modifiers.assign(modifiers)
		typed_modifiers.remove_at( 0 )
		return typed_modifiers


	func _apply_modifiers( resolved : String, modifiers : Array ) -> String:
		for m in modifiers:
			if _modifier_lookup.has( m ):
				var object = _modifier_lookup[ m ][ 0 ]
				var function = _modifier_lookup[ m ][ 1 ]
				resolved = object.call( function, resolved )
		return resolved


	# As suggested by tsmaster
	func _replace_first( string : String, what : String, forwhat : String ) -> String:
		var what_index = string.find( what )
		if what_index > -1:
			var before = string.substr( 0, what_index )
			var after  = string.substr( what_index + what.length(), string.length() - what.length() )
			return before + forwhat + after
		else:
			return string
