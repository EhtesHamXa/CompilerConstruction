# Test file for AST functionality
# This demonstrates the AST building capabilities

require_relative 'ASTBuilder'

# Create a simple test parse tree
test_parse_tree = {
  type: 'program',
  children: [
    {
      type: 'class_declaration',
      name: 'TestClass',
      line: 1,
      children: [
        {
          type: 'field_declaration',
          type: 'int',
          name: 'value',
          line: 2
        },
        {
          type: 'method_declaration',
          return_type: 'int',
          name: 'getValue',
          line: 3,
          parameters: [
            { data_type: 'int', name: 'x', line: 3 }
          ],
          body: {
            type: 'block',
            children: [
              {
                type: 'expression_statement',
                expression: {
                  type: 'expression',
                  operator: '+',
                  left: { type: 'identifier', name: 'x' },
                  right: { type: 'Interger', value: '5' }
                }
              }
            ]
          }
        }
      ]
    }
  ]
}

puts "=== AST TEST ==="
puts "Testing AST building with sample parse tree..."

# Create AST builder and build AST
ast_builder = ASTBuilder.new
ast_results = ast_builder.build_ast(test_parse_tree)

# Validate and optimize
ast_builder.validate_ast
ast_builder.optimize_ast

puts "\n=== AST TEST COMPLETE ==="
puts "AST built successfully: #{ast_results[:success]}"
puts "Errors: #{ast_results[:errors].length}"
puts "Warnings: #{ast_results[:warnings].length}"
