# Syntax Analyzer for C# Compiler
# Code_by_HamzaEhteshamFarooq_aka_EhtesHamXa
# Extended with Syntax Analysis Phase

class SyntaxAnalyzer
  def initialize
    @tokens = []
    @current_token_index = 0
    @parse_tree = {}
    @errors = []
    @current_line = 1
  end

  # Main syntax analysis method
  def analyze(tokens)
    puts "\n=== SYNTAX ANALYSIS PHASE ==="
    puts "Parsing #{tokens.length} tokens..."
    
    @tokens = tokens
    @current_token_index = 0
    @errors = []
    
    begin
      # Start parsing from the top-level rule
      @parse_tree = parse_program
      
      if @errors.empty?
        puts "✓ Syntax analysis completed successfully!"
        puts "✓ Parse tree generated successfully!"
      else
        puts "❌ Syntax analysis completed with errors!"
      end
      
    rescue => e
      @errors << "Fatal parsing error: #{e.message}"
      puts "❌ Fatal parsing error occurred!"
    end
    
    report_syntax_results
  end

  # Parse the entire program
  def parse_program
    program = {
      type: 'program',
      children: []
    }
    
    while @current_token_index < @tokens.length
      token = get_current_token
      break if token.nil?
      
      case get_token_type(token)
      when 'class'
        program[:children] << parse_class_declaration
      when 'DataType'
        program[:children] << parse_declaration_statement
      when 'void'
        program[:children] << parse_method_declaration
      when 'if', 'while', 'for'
        program[:children] << parse_control_statement
      else
        # Skip unrecognized tokens
        consume_token
      end
    end
    
    program
  end

  # Parse class declaration
  def parse_class_declaration
    class_node = {
      type: 'class_declaration',
      children: []
    }
    
    # Expect 'class' keyword
    if get_current_token_value == 'class'
      consume_token
      class_node[:keyword] = 'class'
    else
      syntax_error("Expected 'class' keyword")
      return class_node
    end
    
    # Expect identifier
    if get_token_type(get_current_token) == 'ID'
      class_node[:name] = get_current_token_value
      consume_token
    else
      syntax_error("Expected class identifier")
      return class_node
    end
    
    # Expect opening brace
    if get_current_token_value == '{'
      consume_token
      class_node[:opening_brace] = '{'
    else
      syntax_error("Expected '{' after class name")
      return class_node
    end
    
    # Parse class members
    while @current_token_index < @tokens.length && get_current_token_value != '}'
      token = get_current_token
      break if token.nil?
      
      case get_token_type(token)
      when 'DataType'
        class_node[:children] << parse_field_declaration
      when 'void'
        class_node[:children] << parse_method_declaration
      when 'public', 'private', 'protected'
        class_node[:children] << parse_member_declaration
      else
        consume_token # Skip unrecognized tokens
      end
    end
    
    # Expect closing brace
    if get_current_token_value == '}'
      consume_token
      class_node[:closing_brace] = '}'
    else
      syntax_error("Expected '}' to close class")
    end
    
    puts "✓ Parsed class declaration: #{class_node[:name]}"
    class_node
  end

  # Parse method declaration
  def parse_method_declaration
    method_node = {
      type: 'method_declaration',
      children: []
    }
    
    # Parse return type
    if get_token_type(get_current_token) == 'DataType' || get_current_token_value == 'void'
      method_node[:return_type] = get_current_token_value
      consume_token
    else
      syntax_error("Expected return type")
      return method_node
    end
    
    # Parse method name
    if get_token_type(get_current_token) == 'ID'
      method_node[:name] = get_current_token_value
      consume_token
    else
      syntax_error("Expected method identifier")
      return method_node
    end
    
    # Parse parameters
    if get_current_token_value == '('
      consume_token
      method_node[:parameters] = parse_parameter_list
      
      if get_current_token_value == ')'
        consume_token
      else
        syntax_error("Expected ')' after parameters")
      end
    else
      syntax_error("Expected '(' after method name")
    end
    
    # Parse method body
    if get_current_token_value == '{'
      consume_token
      method_node[:body] = parse_block
      
      if get_current_token_value == '}'
        consume_token
      else
        syntax_error("Expected '}' to close method body")
      end
    else
      syntax_error("Expected '{' to start method body")
    end
    
    puts "✓ Parsed method declaration: #{method_node[:return_type]} #{method_node[:name]}"
    method_node
  end

  # Parse field declaration
  def parse_field_declaration
    field_node = {
      type: 'field_declaration',
      children: []
    }
    
    # Parse field type
    if get_token_type(get_current_token) == 'DataType'
      field_node[:type] = get_current_token_value
      consume_token
    else
      syntax_error("Expected field type")
      return field_node
    end
    
    # Parse field name
    if get_token_type(get_current_token) == 'ID'
      field_node[:name] = get_current_token_value
      consume_token
    else
      syntax_error("Expected field identifier")
      return field_node
    end
    
    # Parse initialization (optional)
    if get_current_token_value == '='
      consume_token
      field_node[:initializer] = parse_expression
    end
    
    # Expect semicolon
    if get_current_token_value == ';'
      consume_token
    else
      syntax_error("Expected ';' after field declaration")
    end
    
    puts "✓ Parsed field declaration: #{field_node[:type]} #{field_node[:name]}"
    field_node
  end

  # Parse parameter list
  def parse_parameter_list
    parameters = []
    
    while @current_token_index < @tokens.length && get_current_token_value != ')'
      if get_token_type(get_current_token) == 'DataType'
        param_type = get_current_token_value
        consume_token
        
        if get_token_type(get_current_token) == 'ID'
          param_name = get_current_token_value
          consume_token
          
          parameters << {
            type: 'parameter',
            data_type: param_type,
            name: param_name
          }
        else
          syntax_error("Expected parameter identifier")
          break
        end
        
        # Check for comma
        if get_current_token_value == ','
          consume_token
        elsif get_current_token_value != ')'
          syntax_error("Expected ',' or ')' in parameter list")
          break
        end
      else
        break
      end
    end
    
    parameters
  end

  # Parse block (statements enclosed in braces)
  def parse_block
    block_node = {
      type: 'block',
      children: []
    }
    
    while @current_token_index < @tokens.length && get_current_token_value != '}'
      token = get_current_token
      break if token.nil?
      
      case get_token_type(token)
      when 'DataType'
        block_node[:children] << parse_declaration_statement
      when 'if', 'while', 'for'
        block_node[:children] << parse_control_statement
      when 'ID'
        block_node[:children] << parse_expression_statement
      else
        consume_token # Skip unrecognized tokens
      end
    end
    
    block_node
  end

  # Parse declaration statement
  def parse_declaration_statement
    decl_node = {
      type: 'declaration_statement',
      children: []
    }
    
    # Parse type
    if get_token_type(get_current_token) == 'DataType'
      decl_node[:type] = get_current_token_value
      consume_token
    else
      syntax_error("Expected data type")
      return decl_node
    end
    
    # Parse variable name
    if get_token_type(get_current_token) == 'ID'
      decl_node[:name] = get_current_token_value
      consume_token
    else
      syntax_error("Expected variable identifier")
      return decl_node
    end
    
    # Parse initialization (optional)
    if get_current_token_value == '='
      consume_token
      decl_node[:initializer] = parse_expression
    end
    
    # Expect semicolon
    if get_current_token_value == ';'
      consume_token
    else
      syntax_error("Expected ';' after declaration")
    end
    
    puts "✓ Parsed declaration: #{decl_node[:type]} #{decl_node[:name]}"
    decl_node
  end

  # Parse control statement (if, while, for)
  def parse_control_statement
    control_node = {
      type: 'control_statement',
      children: []
    }
    
    keyword = get_current_token_value
    control_node[:keyword] = keyword
    consume_token
    
    case keyword
    when 'if', 'while'
      # Expect opening parenthesis
      if get_current_token_value == '('
        consume_token
        control_node[:condition] = parse_expression
        
        if get_current_token_value == ')'
          consume_token
        else
          syntax_error("Expected ')' after condition")
        end
        
        # Parse statement or block
        if get_current_token_value == '{'
          consume_token
          control_node[:body] = parse_block
          
          if get_current_token_value == '}'
            consume_token
          else
            syntax_error("Expected '}' to close control block")
          end
        else
          control_node[:body] = parse_statement
        end
      else
        syntax_error("Expected '(' after #{keyword}")
      end
      
    when 'for'
      # Parse for loop
      if get_current_token_value == '('
        consume_token
        control_node[:initializer] = parse_for_initializer
        
        if get_current_token_value == ';'
          consume_token
          control_node[:condition] = parse_expression
          
          if get_current_token_value == ';'
            consume_token
            control_node[:iterator] = parse_expression
            
            if get_current_token_value == ')'
              consume_token
            else
              syntax_error("Expected ')' after for loop header")
            end
          else
            syntax_error("Expected ';' after for condition")
          end
        else
          syntax_error("Expected ';' after for initializer")
        end
        
        # Parse for body
        if get_current_token_value == '{'
          consume_token
          control_node[:body] = parse_block
          
          if get_current_token_value == '}'
            consume_token
          else
            syntax_error("Expected '}' to close for loop body")
          end
        else
          control_node[:body] = parse_statement
        end
      else
        syntax_error("Expected '(' after for")
      end
    end
    
    puts "✓ Parsed control statement: #{keyword}"
    control_node
  end

  # Parse expression
  def parse_expression
    expr_node = {
      type: 'expression',
      children: []
    }
    
    # Simple expression parsing - can be extended for complex expressions
    if get_token_type(get_current_token) == 'ID'
      expr_node[:left] = {
        type: 'identifier',
        name: get_current_token_value
      }
      consume_token
      
      # Check for operators
      if ['+', '-', '*', '/', '=', '==', '!=', '<', '>', '<=', '>='].include?(get_current_token_value)
        expr_node[:operator] = get_current_token_value
        consume_token
        
        if get_token_type(get_current_token) == 'ID' || get_token_type(get_current_token) == 'Interger' || get_token_type(get_current_token) == 'Decimal'
          expr_node[:right] = {
            type: get_token_type(get_current_token),
            value: get_current_token_value
          }
          consume_token
        else
          syntax_error("Expected expression after operator")
        end
      end
    elsif get_token_type(get_current_token) == 'Interger' || get_token_type(get_current_token) == 'Decimal'
      expr_node[:value] = get_current_token_value
      consume_token
    else
      syntax_error("Expected expression")
    end
    
    expr_node
  end

  # Parse for loop initializer
  def parse_for_initializer
    if get_token_type(get_current_token) == 'DataType'
      return parse_declaration_statement
    else
      return parse_expression
    end
  end

  # Parse single statement
  def parse_statement
    if get_current_token_value == ';'
      consume_token
      return { type: 'empty_statement' }
    else
      return parse_expression_statement
    end
  end

  # Parse expression statement
  def parse_expression_statement
    expr = parse_expression
    
    if get_current_token_value == ';'
      consume_token
      return {
        type: 'expression_statement',
        expression: expr
      }
    else
      syntax_error("Expected ';' after expression")
      return expr
    end
  end

  # Parse member declaration (with access modifiers)
  def parse_member_declaration
    member_node = {
      type: 'member_declaration',
      children: []
    }
    
    # Parse access modifier
    if ['public', 'private', 'protected'].include?(get_current_token_value)
      member_node[:access] = get_current_token_value
      consume_token
    end
    
    # Parse the rest as field or method
    if get_token_type(get_current_token) == 'DataType'
      member_node[:children] << parse_field_declaration
    elsif get_current_token_value == 'void'
      member_node[:children] << parse_method_declaration
    else
      syntax_error("Expected member declaration after access modifier")
    end
    
    member_node
  end

  # Helper methods
  def get_current_token
    return nil if @current_token_index >= @tokens.length
    @tokens[@current_token_index]
  end

  def get_current_token_value
    token = get_current_token
    return nil if token.nil?
    token.split(',')[1]
  end

  def get_token_type(token)
    return nil if token.nil?
    token.split(',')[0]
  end

  def consume_token
    @current_token_index += 1
  end

  def syntax_error(message)
    token = get_current_token
    line = token ? token.split(',')[2] : @current_line
    error_msg = "Syntax Error at line #{line}: #{message}"
    @errors << error_msg
    puts "❌ #{error_msg}"
  end

  # Report syntax analysis results
  def report_syntax_results
    puts "\n=== SYNTAX ANALYSIS RESULTS ==="
    
    if @errors.empty?
      puts "✓ No syntax errors found!"
      puts "✓ Parse tree generated successfully!"
      
      puts "\n📊 Parse Tree Summary:"
      print_parse_tree(@parse_tree, 0)
    else
      puts "\n❌ SYNTAX ERRORS (#{@errors.length}):"
      @errors.each_with_index do |error, index|
        puts "  #{index + 1}. #{error}"
      end
    end
    
    puts "\n=== SYNTAX ANALYSIS COMPLETE ==="
  end

  # Print parse tree in a readable format
  def print_parse_tree(node, indent = 0)
    return unless node
    
    indent_str = "  " * indent
    puts "#{indent_str}#{node[:type]}"
    
    node.each do |key, value|
      next if key == :type || key == :children
      if value.is_a?(Hash)
        print_parse_tree(value, indent + 1)
      elsif value.is_a?(Array)
        value.each { |child| print_parse_tree(child, indent + 1) }
      else
        puts "#{indent_str}  #{key}: #{value}"
      end
    end
    
    if node[:children]
      node[:children].each { |child| print_parse_tree(child, indent + 1) }
    end
  end

  # Get analysis results for external use
  def get_results
    {
      errors: @errors,
      parse_tree: @parse_tree,
      success: @errors.empty?
    }
  end
end
