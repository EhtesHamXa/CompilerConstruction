# C# Compiler Project
## Code by Hamza Ehtesham Farooq (EhtesHamXa)

A complete C# compiler implementation in Ruby that demonstrates the four main phases of compilation:
1. **Lexical Analysis** (Tokenization)
2. **Syntax Analysis** (Parsing)
3. **Semantic Analysis** (Type Checking & Validation)
4. **Abstract Syntax Tree (ATS)** (Tree Building & Optimization)

## Project Structure

```
CompilerConstruction/
├── Analyzer.rb              # Main compiler with all four phases
├── SyntaxAnalyzer.rb        # Syntax analysis implementation
├── SemanticAnalyzer.rb      # Semantic analysis implementation
├── ASTBuilder.rb            # Abstract Syntax Tree builder
├── _cfg.txt                 # Context-Free Grammar rules
├── test_code.txt           # Test C# code for compilation
├── code.txt                # Original test code
├── Token.csv               # Output tokens file
└── README.md               # This file
```

## Compiler Phases

### 1. Lexical Analysis (Tokenization)
- **File**: `Analyzer.rb` (lines 1-255)
- **Purpose**: Converts source code into tokens
- **Features**:
  - Recognizes C# keywords, data types, operators
  - Handles identifiers, literals, and special characters
  - Supports comments (single-line `//` and multi-line `/* */`)
  - Generates tokens with type, value, and line number

### 2. Syntax Analysis (Parsing)
- **File**: `SyntaxAnalyzer.rb`
- **Purpose**: Validates code structure against CFG rules
- **Features**:
  - Implements recursive descent parsing
  - Validates class declarations, method definitions
  - Checks control structures (if, while, for)
  - Generates parse tree
  - Reports syntax errors with line numbers

### 3. Semantic Analysis (Type Checking)
- **File**: `SemanticAnalyzer.rb`
- **Purpose**: Performs semantic validation and type checking
- **Features**:
  - Symbol table management
  - Type compatibility checking
  - Scope validation
  - Variable declaration checking
  - Operation validation

### 4. Abstract Syntax Tree (ATS) Building
- **File**: `ASTBuilder.rb`
- **Purpose**: Creates and optimizes the Abstract Syntax Tree
- **Features**:
  - AST construction from parse tree
  - Tree structure validation
  - Constant folding optimization
  - Dead code elimination
  - Tree traversal and manipulation

## Grammar Rules (CFG)

The compiler implements a subset of C# grammar defined in `_cfg.txt`:

### Class Declarations
```
ClassDeclaration: Accessor ClassModifier class Identifier ClassBase { ClassMemberDeclaration } SemiColon
```

### Method Declarations
```
MethodDeclaration: Accessor MethodModifier ReturnType MemberName ( FormalParameterList ) MethodBody ClassMemberDeclaration
```

### Control Structures
```
SelectionStatement: if ( BooleanExpression ) EmbeddedStatement ElseStatement
IterationStatement: while ( BooleanExpression ) EmbeddedStatement
```

## Usage

### Running the Compiler

1. **Basic Usage**:
   ```bash
   ruby Analyzer.rb
   ```

2. **The compiler will**:
   - Read `test_code.txt` as input
   - Perform lexical analysis (tokenization)
   - Perform syntax analysis (parsing)
   - Perform semantic analysis (type checking)
   - Generate comprehensive reports

### Input File Format

Create a C# source file (e.g., `test_code.txt`) with valid C# syntax:

```csharp
class Calculator
{
    private int result;
    public int Add(int a, int b)
    {
        result = a + b;
        return result;
    }
}

void main()
{
    int x = 10;
    int y = 20;
    int sum = x + y;
}
```

## Output

The compiler generates detailed output for each phase:

### Lexical Analysis Output
```
=== LEXICAL ANALYSIS PHASE ===
Generated tokens with type, value, and line number
```

### Syntax Analysis Output
```
=== SYNTAX ANALYSIS PHASE ===
✓ Parsed class declaration: Calculator
✓ Parsed method declaration: int Add
✓ Parsed field declaration: int result
```

### Semantic Analysis Output
```
=== SEMANTIC ANALYSIS PHASE ===
✓ Declared: int result at line 3
✓ Declared: int a at line 4
✓ Type check passed: int = int at line 6
```

### Final Report
```
=== FINAL COMPILATION REPORT ===
📊 Compilation Summary:
  • Lexical Analysis: ✓ Completed (45 tokens generated)
  • Syntax Analysis: ✓ Passed
  • Semantic Analysis: ✓ Passed
  • AST Building: ✓ Passed

🎉 COMPILATION SUCCESSFUL!
```

## Supported C# Features

### Data Types
- `int`, `char`, `string`, `double`, `bool`, `void`

### Keywords
- `class`, `public`, `private`, `protected`
- `if`, `while`, `for`, `return`
- `new`, `static`, `abstract`, `virtual`

### Operators
- Arithmetic: `+`, `-`, `*`, `/`, `%`
- Assignment: `=`, `+=`, `-=`, `*=`, `/=`, `%=`
- Relational: `==`, `!=`, `<`, `>`, `<=`, `>=`
- Logical: `&&`, `||`, `!`

### Control Structures
- `if` statements with conditions
- `while` loops
- `for` loops
- Block statements `{ }`

## Error Handling

The compiler provides comprehensive error reporting:

### Lexical Errors
- Invalid tokens
- Unrecognized characters

### Syntax Errors
- Missing semicolons
- Mismatched braces
- Invalid statement structure
- Missing parentheses

### Semantic Errors
- Undefined variables
- Type mismatches
- Duplicate declarations
- Scope violations

## Extending the Compiler

### Adding New Features

1. **New Data Types**: Add to `DataType` array in `Analyzer.rb`
2. **New Keywords**: Add to `Keywords` array in `Analyzer.rb`
3. **New Grammar Rules**: Update `_cfg.txt` and `SyntaxAnalyzer.rb`
4. **New Semantic Checks**: Extend `SemanticAnalyzer.rb`

### Example: Adding `float` Type

```ruby
# In Analyzer.rb
DataType = ['int','char','string','double','bool','float']

# In SemanticAnalyzer.rb
@type_table['float'] = 'float'
```

## Technical Details

### Token Format
Each token follows the format: `Type,Value,LineNumber`
- Example: `DataType,int,5`

### Parse Tree Structure
```ruby
{
  type: 'class_declaration',
  name: 'Calculator',
  children: [
    {
      type: 'field_declaration',
      type: 'int',
      name: 'result'
    }
  ]
}
```

### Symbol Table Structure
```ruby
{
  'global' => {
    'Calculator' => { type: 'class', scope: 'global', line: 1 }
  },
  'Calculator' => {
    'result' => { type: 'int', scope: 'Calculator', line: 3 }
  }
}
```

## Future Enhancements

1. **Code Generation**: Add intermediate code generation (IR)
2. **Advanced Optimization**: Implement more optimization passes
3. **Error Recovery**: Add error recovery mechanisms
4. **More C# Features**: Support for interfaces, inheritance, generics
5. **Standard Library**: Add basic standard library support
6. **AST Serialization**: Save/load AST for analysis

## Author

**Hamza Ehtesham Farooq (EhtesHamXa)**
- Course: Compiler Construction
- Implementation: Complete C# compiler in Ruby
- Phases: Lexical, Syntax, and Semantic Analysis

---

*This project demonstrates a complete understanding of compiler construction principles and provides a solid foundation for further compiler development.*
