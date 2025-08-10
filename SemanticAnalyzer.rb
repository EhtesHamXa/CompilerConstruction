# Semantic Analyzer for C# Compiler
# Code_by_HamzaEhteshamFarooq_aka_EhtesHamXa
# Extended with Semantic Analysis Phase

class SemanticAnalyzer
  def initialize
    @symbol_table = {}  # Symbol table to store variables, functions, classes
    @current_scope = "global"
    @scope_stack = ["global"]
    @type_table = {
      'int' => 'integer',
      'char' => 'character', 
      'string' => 'string',
      'double' => 'decimal',
      'bool' => 'boolean',
      'void' => 'void'
    }
    @errors = []
    @warnings = []
  end

  # Main semantic analysis method
  def analyze(tokens)
    puts "\n=== SEMANTIC ANALYSIS PHASE ==="
    puts "Analyzing #{tokens.length} tokens..."
    
    # Parse tokens into AST-like structure
    ast = parse_tokens_to_ast(tokens)
    
    # Perform semantic checks
    check_declarations(ast)
    check_types(ast)
    check_scope(ast)
    check_operations(ast)
    
    # Report results
    report_results
  end

  # Parse tokens into a simple AST structure
  def parse_tokens_to_ast(tokens)
    ast = []
    i = 0
    
    while i < tokens.length
      token = tokens[i]
      token_parts = token.split(',')
      token_type = token_parts[0]
      token_value = token_parts[1]
      line_number = token_parts[2].to_i
      
      case token_type
      when 'DataType'
        # Variable/function declaration
        if i + 1 < tokens.length && tokens[i + 1].split(',')[0] == 'ID'
          var_name = tokens[i + 1].split(',')[1]
          ast << {
            type: 'declaration',
            data_type: token_value,
            name: var_name,
            line: line_number
          }
          i += 2
        else
          ast << { type: 'type', value: token_value, line: line_number }
          i += 1
        end
        
      when 'ID'
        # Identifier usage
        ast << { type: 'identifier', name: token_value, line: line_number }
        i += 1
        
      when 'Interger', 'Decimal'
        # Literal values
        ast << { type: 'literal', value: token_value, data_type: token_type.downcase, line: line_number }
        i += 1
        
      when 'string', 'character'
        # String/char literals
        ast << { type: 'literal', value: token_value, data_type: token_type, line: line_number }
        i += 1
        
      when 'ASSIOP'
        # Assignment operation
        if i > 0 && i + 1 < tokens.length
          left = ast.last
          right_token = tokens[i + 1].split(',')
          right = { type: 'identifier', name: right_token[1], line: right_token[2].to_i }
          
          ast << {
            type: 'assignment',
            operator: token_value,
            left: left,
            right: right,
            line: line_number
          }
          i += 2
        else
          ast << { type: 'operator', value: token_value, line: line_number }
          i += 1
        end
        
      when 'PM', 'MDM', 'ROP', 'GOP'
        # Arithmetic/relational/logical operators
        ast << { type: 'operator', operator: token_value, line: line_number }
        i += 1
        
      when 'class'
        # Class declaration
        if i + 1 < tokens.length && tokens[i + 1].split(',')[0] == 'ID'
          class_name = tokens[i + 1].split(',')[1]
          ast << {
            type: 'class_declaration',
            name: class_name,
            line: line_number
          }
          i += 2
        else
          ast << { type: 'keyword', value: token_value, line: line_number }
          i += 1
        end
        
      when 'if', 'while', 'for'
        # Control structures
        ast << { type: 'control', keyword: token_value, line: line_number }
        i += 1
        
      else
        # Other tokens
        ast << { type: 'other', value: token_value, line: line_number }
        i += 1
      end
    end
    
    ast
  end

  # Check variable and function declarations
  def check_declarations(ast)
    puts "\n--- Checking Declarations ---"
    
    ast.each do |node|
      case node[:type]
      when 'declaration'
        var_name = node[:name]
        var_type = node[:data_type]
        
        if @symbol_table[@current_scope] && @symbol_table[@current_scope][var_name]
          @errors << "Error: Variable '#{var_name}' already declared in scope at line #{node[:line]}"
        else
          # Add to symbol table
          @symbol_table[@current_scope] ||= {}
          @symbol_table[@current_scope][var_name] = {
            type: var_type,
            scope: @current_scope,
            line: node[:line]
          }
          puts "✓ Declared: #{var_type} #{var_name} at line #{node[:line]}"
        end
        
      when 'class_declaration'
        class_name = node[:name]
        if @symbol_table['global'] && @symbol_table['global'][class_name]
          @errors << "Error: Class '#{class_name}' already declared at line #{node[:line]}"
        else
          @symbol_table['global'] ||= {}
          @symbol_table['global'][class_name] = {
            type: 'class',
            scope: 'global',
            line: node[:line]
          }
          puts "✓ Declared: class #{class_name} at line #{node[:line]}"
        end
      end
    end
  end

  # Check type compatibility
  def check_types(ast)
    puts "\n--- Checking Type Compatibility ---"
    
    ast.each do |node|
      case node[:type]
      when 'assignment'
        left = node[:left]
        right = node[:right]
        
        if left[:type] == 'identifier' && right[:type] == 'identifier'
          left_var = find_variable(left[:name])
          right_var = find_variable(right[:name])
          
          if left_var && right_var
            if !type_compatible?(left_var[:type], right_var[:type])
              @errors << "Error: Type mismatch in assignment at line #{node[:line]}. Cannot assign #{right_var[:type]} to #{left_var[:type]}"
            else
              puts "✓ Type check passed: #{left_var[:type]} = #{right_var[:type]} at line #{node[:line]}"
            end
          elsif !left_var
            @errors << "Error: Undefined variable '#{left[:name]}' at line #{node[:line]}"
          elsif !right_var
            @errors << "Error: Undefined variable '#{right[:name]}' at line #{node[:line]}"
          end
        end
      end
    end
  end

  # Check scope rules
  def check_scope(ast)
    puts "\n--- Checking Scope Rules ---"
    
    ast.each do |node|
      case node[:type]
      when 'identifier'
        var_name = node[:name]
        unless find_variable(var_name)
          @errors << "Error: Undefined variable '#{var_name}' at line #{node[:line]}"
        else
          puts "✓ Variable '#{var_name}' found in scope at line #{node[:line]}"
        end
      end
    end
  end

  # Check operation validity
  def check_operations(ast)
    puts "\n--- Checking Operations ---"
    
    ast.each do |node|
      case node[:type]
      when 'operator'
        operator = node[:operator] || node[:value]
        
        case operator
        when '+', '-', '*', '/', '%'
          # Arithmetic operations
          puts "✓ Arithmetic operator '#{operator}' at line #{node[:line]}"
        when '==', '!=', '<', '>', '<=', '>='
          # Relational operations
          puts "✓ Relational operator '#{operator}' at line #{node[:line]}"
        when '&&', '||'
          # Logical operations
          puts "✓ Logical operator '#{operator}' at line #{node[:line]}"
        end
      end
    end
  end

  # Helper method to find variable in symbol table
  def find_variable(var_name)
    # Search in current scope first, then global scope
    if @symbol_table[@current_scope] && @symbol_table[@current_scope][var_name]
      return @symbol_table[@current_scope][var_name]
    elsif @symbol_table['global'] && @symbol_table['global'][var_name]
      return @symbol_table['global'][var_name]
    end
    nil
  end

  # Check if two types are compatible
  def type_compatible?(type1, type2)
    # Basic type compatibility rules
    return true if type1 == type2
    
    # Numeric type compatibility
    numeric_types = ['int', 'double', 'decimal']
    return true if numeric_types.include?(type1) && numeric_types.include?(type2)
    
    # String compatibility
    return true if (type1 == 'string' && type2 == 'string')
    
    # Boolean compatibility
    return true if (type1 == 'bool' && type2 == 'bool')
    
    false
  end

  # Report analysis results
  def report_results
    puts "\n=== SEMANTIC ANALYSIS RESULTS ==="
    
    if @errors.empty? && @warnings.empty?
      puts "✓ No semantic errors found!"
      puts "✓ No warnings generated!"
    else
      if @errors.any?
        puts "\n❌ SEMANTIC ERRORS (#{@errors.length}):"
        @errors.each_with_index do |error, index|
          puts "  #{index + 1}. #{error}"
        end
      end
      
      if @warnings.any?
        puts "\n⚠️  WARNINGS (#{@warnings.length}):"
        @warnings.each_with_index do |warning, index|
          puts "  #{index + 1}. #{warning}"
        end
      end
    end
    
    puts "\n📊 Symbol Table Summary:"
    @symbol_table.each do |scope, symbols|
      puts "  Scope: #{scope} (#{symbols.length} symbols)"
      symbols.each do |name, info|
        puts "    - #{name}: #{info[:type]} (line #{info[:line]})"
      end
    end
    
    puts "\n=== SEMANTIC ANALYSIS COMPLETE ==="
  end

  # Get analysis results for external use
  def get_results
    {
      errors: @errors,
      warnings: @warnings,
      symbol_table: @symbol_table,
      success: @errors.empty?
    }
  end
end
