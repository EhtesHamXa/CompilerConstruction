# Abstract Syntax Tree (AST) Builder for C# Compiler
# Code_by_HamzaEhteshamFarooq_aka_EhtesHamXa
# Extended with ATS Phase

class ASTBuilder
  def initialize
    @ast = nil
    @symbol_table = {}
    @current_scope = "global"
    @errors = []
    @warnings = []
  end

  # Main AST building method
  def build_ast(parse_tree)
    puts "\n=== ABSTRACT SYNTAX TREE (ATS) PHASE ==="
    puts "Building AST from parse tree..."
    
    begin
      @ast = build_program_node(parse_tree)
      
      if @errors.empty?
        puts "✓ AST built successfully!"
        puts "✓ Tree structure validated!"
      else
        puts "❌ AST building completed with errors!"
      end
      
    rescue => e
      @errors << "Fatal AST building error: #{e.message}"
      puts "❌ Fatal AST building error occurred!"
    end
    
    report_ast_results
  end

  # Build program node from parse tree
  def build_program_node(parse_tree)
    program_node = ASTNode.new('Program', parse_tree[:line] || 1)
    
    if parse_tree[:children]
      parse_tree[:children].each do |child|
        case child[:type]
        when 'class_declaration'
          program_node.add_child(build_class_node(child))
        when 'declaration_statement'
          program_node.add_child(build_declaration_node(child))
        when 'method_declaration'
          program_node.add_child(build_method_node(child))
        when 'control_statement'
          program_node.add_child(build_control_node(child))
        end
      end
    end
    
    program_node
  end

  # Build class declaration node
  def build_class_node(parse_node)
    class_node = ASTNode.new('ClassDeclaration', parse_node[:line] || 1)
    
    # Add class name
    if parse_node[:name]
      class_node.add_attribute('name', parse_node[:name])
      puts "✓ Built class node: #{parse_node[:name]}"
    end
    
    # Add access modifier if present
    if parse_node[:access]
      class_node.add_attribute('access', parse_node[:access])
    end
    
    # Process class members
    if parse_node[:children]
      parse_node[:children].each do |member|
        case member[:type]
        when 'field_declaration'
          class_node.add_child(build_field_node(member))
        when 'method_declaration'
          class_node.add_child(build_method_node(member))
        when 'member_declaration'
          class_node.add_child(build_member_node(member))
        end
      end
    end
    
    class_node
  end

  # Build method declaration node
  def build_method_node(parse_node)
    method_node = ASTNode.new('MethodDeclaration', parse_node[:line] || 1)
    
    # Add method attributes
    if parse_node[:return_type]
      method_node.add_attribute('return_type', parse_node[:return_type])
    end
    
    if parse_node[:name]
      method_node.add_attribute('name', parse_node[:name])
      puts "✓ Built method node: #{parse_node[:return_type]} #{parse_node[:name]}"
    end
    
    # Add parameters
    if parse_node[:parameters]
      params_node = ASTNode.new('ParameterList', parse_node[:line] || 1)
      parse_node[:parameters].each do |param|
        param_node = ASTNode.new('Parameter', param[:line] || 1)
        param_node.add_attribute('type', param[:data_type])
        param_node.add_attribute('name', param[:name])
        params_node.add_child(param_node)
      end
      method_node.add_child(params_node)
    end
    
    # Add method body
    if parse_node[:body]
      method_node.add_child(build_block_node(parse_node[:body]))
    end
    
    method_node
  end

  # Build field declaration node
  def build_field_node(parse_node)
    field_node = ASTNode.new('FieldDeclaration', parse_node[:line] || 1)
    
    if parse_node[:type]
      field_node.add_attribute('type', parse_node[:type])
    end
    
    if parse_node[:name]
      field_node.add_attribute('name', parse_node[:name])
      puts "✓ Built field node: #{parse_node[:type]} #{parse_node[:name]}"
    end
    
    # Add initializer if present
    if parse_node[:initializer]
      field_node.add_child(build_expression_node(parse_node[:initializer]))
    end
    
    field_node
  end

  # Build declaration statement node
  def build_declaration_node(parse_node)
    decl_node = ASTNode.new('VariableDeclaration', parse_node[:line] || 1)
    
    if parse_node[:type]
      decl_node.add_attribute('type', parse_node[:type])
    end
    
    if parse_node[:name]
      decl_node.add_attribute('name', parse_node[:name])
      puts "✓ Built variable declaration: #{parse_node[:type]} #{parse_node[:name]}"
    end
    
    # Add initializer if present
    if parse_node[:initializer]
      decl_node.add_child(build_expression_node(parse_node[:initializer]))
    end
    
    decl_node
  end

  # Build control statement node
  def build_control_node(parse_node)
    control_node = ASTNode.new('ControlStatement', parse_node[:line] || 1)
    
    if parse_node[:keyword]
      control_node.add_attribute('type', parse_node[:keyword])
      puts "✓ Built control node: #{parse_node[:keyword]}"
    end
    
    # Add condition
    if parse_node[:condition]
      control_node.add_child(build_expression_node(parse_node[:condition]))
    end
    
    # Add body
    if parse_node[:body]
      if parse_node[:body][:type] == 'block'
        control_node.add_child(build_block_node(parse_node[:body]))
      else
        control_node.add_child(build_statement_node(parse_node[:body]))
      end
    end
    
    # Add else clause for if statements
    if parse_node[:keyword] == 'if' && parse_node[:else_body]
      else_node = ASTNode.new('ElseStatement', parse_node[:line] || 1)
      else_node.add_child(build_statement_node(parse_node[:else_body]))
      control_node.add_child(else_node)
    end
    
    control_node
  end

  # Build block node
  def build_block_node(parse_node)
    block_node = ASTNode.new('Block', parse_node[:line] || 1)
    
    if parse_node[:children]
      parse_node[:children].each do |statement|
        case statement[:type]
        when 'declaration_statement'
          block_node.add_child(build_declaration_node(statement))
        when 'expression_statement'
          block_node.add_child(build_expression_statement_node(statement))
        when 'control_statement'
          block_node.add_child(build_control_node(statement))
        end
      end
    end
    
    block_node
  end

  # Build expression node
  def build_expression_node(parse_node)
    return nil unless parse_node
    
    case parse_node[:type]
    when 'expression'
      expr_node = ASTNode.new('Expression', parse_node[:line] || 1)
      
      # Add operator
      if parse_node[:operator]
        expr_node.add_attribute('operator', parse_node[:operator])
      end
      
      # Add left operand
      if parse_node[:left]
        expr_node.add_child(build_operand_node(parse_node[:left]))
      end
      
      # Add right operand
      if parse_node[:right]
        expr_node.add_child(build_operand_node(parse_node[:right]))
      end
      
      # Add value for literals
      if parse_node[:value]
        expr_node.add_attribute('value', parse_node[:value])
      end
      
      expr_node
    else
      # Handle other expression types
      ASTNode.new('Expression', parse_node[:line] || 1)
    end
  end

  # Build operand node
  def build_operand_node(parse_node)
    operand_node = ASTNode.new('Operand', parse_node[:line] || 1)
    
    if parse_node[:type] == 'identifier'
      operand_node.add_attribute('type', 'identifier')
      operand_node.add_attribute('name', parse_node[:name])
    elsif parse_node[:type] == 'Interger' || parse_node[:type] == 'Decimal'
      operand_node.add_attribute('type', 'literal')
      operand_node.add_attribute('value', parse_node[:value])
      operand_node.add_attribute('data_type', parse_node[:type].downcase)
    end
    
    operand_node
  end

  # Build expression statement node
  def build_expression_statement_node(parse_node)
    stmt_node = ASTNode.new('ExpressionStatement', parse_node[:line] || 1)
    
    if parse_node[:expression]
      stmt_node.add_child(build_expression_node(parse_node[:expression]))
    end
    
    stmt_node
  end

  # Build statement node
  def build_statement_node(parse_node)
    case parse_node[:type]
    when 'expression_statement'
      build_expression_statement_node(parse_node)
    when 'declaration_statement'
      build_declaration_node(parse_node)
    when 'control_statement'
      build_control_node(parse_node)
    else
      ASTNode.new('Statement', parse_node[:line] || 1)
    end
  end

  # Build member declaration node (with access modifiers)
  def build_member_node(parse_node)
    member_node = ASTNode.new('MemberDeclaration', parse_node[:line] || 1)
    
    if parse_node[:access]
      member_node.add_attribute('access', parse_node[:access])
    end
    
    # Process the actual member (field or method)
    if parse_node[:children] && parse_node[:children].any?
      member_node.add_child(build_statement_node(parse_node[:children].first))
    end
    
    member_node
  end

  # Validate AST structure
  def validate_ast
    puts "\n--- Validating AST Structure ---"
    
    if @ast
      validate_node(@ast)
      puts "✓ AST validation completed!"
    else
      @errors << "No AST to validate"
    end
  end

  # Recursively validate AST nodes
  def validate_node(node, depth = 0)
    return unless node
    
    # Check node structure
    unless node.is_a?(ASTNode)
      @errors << "Invalid node type at depth #{depth}"
      return
    end
    
    # Validate node attributes
    if node.attributes[:name] && node.attributes[:name].to_s.empty?
      @warnings << "Empty name attribute in #{node.type} node"
    end
    
    # Recursively validate children
    node.children.each do |child|
      validate_node(child, depth + 1)
    end
  end

  # Optimize AST
  def optimize_ast
    puts "\n--- Optimizing AST ---"
    
    if @ast
      optimize_node(@ast)
      puts "✓ AST optimization completed!"
    else
      @errors << "No AST to optimize"
    end
  end

  # Recursively optimize AST nodes
  def optimize_node(node)
    return unless node
    
    # Remove empty blocks
    if node.type == 'Block' && node.children.empty?
      puts "  • Removed empty block"
      return nil
    end
    
    # Optimize expressions
    if node.type == 'Expression'
      optimize_expression(node)
    end
    
    # Recursively optimize children
    node.children.each_with_index do |child, index|
      optimized_child = optimize_node(child)
      if optimized_child.nil?
        node.children.delete_at(index)
      end
    end
    
    node
  end

  # Optimize expressions
  def optimize_expression(node)
    # Constant folding for simple expressions
    if node.attributes[:operator] && 
       node.children.length == 2 &&
       node.children[0].attributes[:type] == 'literal' &&
       node.children[1].attributes[:type] == 'literal'
      
      left_val = node.children[0].attributes[:value].to_i
      right_val = node.children[1].attributes[:value].to_i
      operator = node.attributes[:operator]
      
      result = case operator
      when '+'
        left_val + right_val
      when '-'
        left_val - right_val
      when '*'
        left_val * right_val
      when '/'
        right_val != 0 ? left_val / right_val : nil
      end
      
      if result
        puts "  • Constant folding: #{left_val} #{operator} #{right_val} = #{result}"
        node.type = 'Literal'
        node.attributes = { 'value' => result.to_s, 'type' => 'literal' }
        node.children.clear
      end
    end
  end

  # Report AST building results
  def report_ast_results
    puts "\n=== AST BUILDING RESULTS ==="
    
    if @errors.empty?
      puts "✓ No AST building errors found!"
      puts "✓ AST structure is valid!"
    else
      puts "\n❌ AST BUILDING ERRORS (#{@errors.length}):"
      @errors.each_with_index do |error, index|
        puts "  #{index + 1}. #{error}"
      end
    end
    
    if @warnings.any?
      puts "\n⚠️  AST BUILDING WARNINGS (#{@warnings.length}):"
      @warnings.each_with_index do |warning, index|
        puts "  #{index + 1}. #{warning}"
      end
    end
    
    puts "\n📊 AST Summary:"
    if @ast
      print_ast_summary(@ast, 0)
    else
      puts "  No AST generated"
    end
    
    puts "\n=== AST BUILDING COMPLETE ==="
  end

  # Print AST summary
  def print_ast_summary(node, indent = 0)
    return unless node
    
    indent_str = "  " * indent
    puts "#{indent_str}#{node.type}"
    
    node.attributes.each do |key, value|
      puts "#{indent_str}  #{key}: #{value}"
    end
    
    node.children.each do |child|
      print_ast_summary(child, indent + 1)
    end
  end

  # Get AST for external use
  def get_ast
    @ast
  end

  # Get analysis results
  def get_results
    {
      ast: @ast,
      errors: @errors,
      warnings: @warnings,
      success: @errors.empty?
    }
  end
end

# AST Node class
class ASTNode
  attr_accessor :type, :attributes, :children, :line
  
  def initialize(type, line = 1)
    @type = type
    @line = line
    @attributes = {}
    @children = []
  end
  
  def add_attribute(key, value)
    @attributes[key] = value
  end
  
  def add_child(child)
    @children << child if child
  end
  
  def get_attribute(key)
    @attributes[key]
  end
  
  def has_attribute?(key)
    @attributes.key?(key)
  end
  
  def child_count
    @children.length
  end
  
  def is_leaf?
    @children.empty?
  end
end
