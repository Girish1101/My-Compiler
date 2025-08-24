%option yylineno

%{
    #include<stdio.h>
    #include<string.h>
    #include<stdlib.h>
    
    /* Global variables for comment handling */
    int nested_count = 0;
    int check_nested = 0;
    
    // Enhanced Symbol Table Structure
    struct SymbolTable{
        char symbol_name[100];
        char symbol_type[50];
        char data_type[50];
        int dimensions;
        int frequency;
        char return_type[50];
        char parameters[200];
        int line_declared;
        int exist;
    } ST[1000];
    
    // Enhanced Constant Table Structure  
    struct ConstantTable{
        char variable_name[100];
        int line_number;
        char value[100];
        char type[50];
        int exist;
    } CT[1000];
    
    int symbol_count = 0;
    int constant_count = 0;
    int error_count = 0;
    int line_count = 0;
    
    // Hash function for efficient table operations
    unsigned long hash(unsigned char *str) {
        unsigned long hash = 5381;
        int c;
        while ((c = *str++))
            hash = ((hash << 5) + hash) + c;
        return hash;
    }
    
    // Search functions
    int search_SymbolTable(char* str) {
        unsigned long temp_val = hash((unsigned char*)str);
        int val = temp_val % 1000;
        
        if (ST[val].exist == 0) {
            return -1;
        }
        
        if (strcmp(ST[val].symbol_name, str) == 0) {
            return val;
        }
        
        for (int i = (val + 1) % 1000; i != val; i = (i + 1) % 1000) {
            if (ST[i].exist == 0) break;
            if (strcmp(ST[i].symbol_name, str) == 0) {
                return i;
            }
        }
        return -1;
    }
    
    int search_ConstantTable(char* str) {
        unsigned long temp_val = hash((unsigned char*)str);
        int val = temp_val % 1000;
        
        if (CT[val].exist == 0) {
            return -1;
        }
        
        if (strcmp(CT[val].variable_name, str) == 0) {
            return val;
        }
        
        for (int i = (val + 1) % 1000; i != val; i = (i + 1) % 1000) {
            if (CT[i].exist == 0) break;
            if (strcmp(CT[i].variable_name, str) == 0) {
                return i;
            }
        }
        return -1;
    }
    
    // Insert functions
    void insert_SymbolTable(char* name, char* type) {
        int found = search_SymbolTable(name);
        
        if (found != -1) {
            ST[found].frequency++;
            return;
        }
        
        unsigned long temp_val = hash((unsigned char*)name);
        int val = temp_val % 1000;
        
        // Find empty slot using linear probing
        while (ST[val].exist == 1) {
            val = (val + 1) % 1000;
        }
        
        strcpy(ST[val].symbol_name, name);
        strcpy(ST[val].symbol_type, type);
        strcpy(ST[val].data_type, "TBD"); // To Be Determined during semantic analysis
        ST[val].dimensions = 0;
        ST[val].frequency = 1;
        strcpy(ST[val].return_type, "TBD");
        strcpy(ST[val].parameters, "TBD");
        ST[val].line_declared = yylineno;
        ST[val].exist = 1;
        symbol_count++;
    }
    
    void insert_ConstantTable(char* name, char* type, char* value) {
        int found = search_ConstantTable(name);
        
        if (found != -1) {
            return; // Already exists
        }
        
        unsigned long temp_val = hash((unsigned char*)name);
        int val = temp_val % 1000;
        
        // Find empty slot using linear probing
        while (CT[val].exist == 1) {
            val = (val + 1) % 1000;
        }
        
        strcpy(CT[val].variable_name, name);
        CT[val].line_number = yylineno;
        strcpy(CT[val].value, value);
        strcpy(CT[val].type, type);
        CT[val].exist = 1;
        constant_count++;
    }
    
    // Print functions
    void print_header() {
        printf("\n");
        printf("================================================================================\n");
        printf("                           C LEXICAL ANALYZER OUTPUT                           \n");
        printf("================================================================================\n");
        printf("%-8s %-20s %-30s\n", "Line", "Token Type", "Lexeme");
        printf("--------------------------------------------------------------------------------\n");
    }
    
    void print_token(char* type, char* lexeme) {
        printf("%-8d %-20s %-30s\n", yylineno, type, lexeme);
    }
    
    void print_error(char* message, char* lexeme) {
        printf("%-8d %-20s %-30s\n", yylineno, "ERROR", message);
        error_count++;
    }
    
    void print_SymbolTable() {
        printf("\n");
        printf("================================================================================\n");
        printf("                                SYMBOL TABLE                                   \n");
        printf("================================================================================\n");
        printf("%-15s %-12s %-10s %-6s %-6s %-12s %-15s %-6s\n", 
               "Name", "Type", "DataType", "Dim", "Freq", "ReturnType", "Parameters", "Line");
        printf("--------------------------------------------------------------------------------\n");
        
        for (int i = 0; i < 1000; i++) {
            if (ST[i].exist == 1) {
                printf("%-15s %-12s %-10s %-6d %-6d %-12s %-15s %-6d\n",
                       ST[i].symbol_name, ST[i].symbol_type, ST[i].data_type,
                       ST[i].dimensions, ST[i].frequency, ST[i].return_type,
                       ST[i].parameters, ST[i].line_declared);
            }
        }
        printf("\nTotal Symbols: %d\n", symbol_count);
    }
    
    void print_ConstantTable() {
        printf("\n");
        printf("================================================================================\n");
        printf("                               CONSTANT TABLE                                  \n");
        printf("================================================================================\n");
        printf("%-20s %-10s %-25s %-15s\n", "Variable Name", "Line", "Value", "Type");
        printf("--------------------------------------------------------------------------------\n");
        
        for (int i = 0; i < 1000; i++) {
            if (CT[i].exist == 1) {
                printf("%-20s %-10d %-25s %-15s\n",
                       CT[i].variable_name, CT[i].line_number, 
                       CT[i].value, CT[i].type);
            }
        }
        printf("\nTotal Constants: %d\n", constant_count);
    }
    
    void print_summary() {
        printf("\n");
        printf("================================================================================\n");
        printf("                              ANALYSIS SUMMARY                                \n");
        printf("================================================================================\n");
        printf("Lines Processed: %d\n", yylineno);
        printf("Total Symbols: %d\n", symbol_count);
        printf("Total Constants: %d\n", constant_count);
        printf("Total Errors: %d\n", error_count);
        
        if (error_count == 0) {
            printf("Status: SUCCESS - No lexical errors found!\n");
        } else {
            printf("Status: FAILED - %d lexical error(s) found!\n", error_count);
        }
        printf("================================================================================\n");
    }
%}

/* Regular definitions */
digit               [0-9]
letter              [a-zA-Z]
alphanum            ({letter}|{digit})
identifier          (_|{letter})({alphanum}|_)*
keyword             auto|break|case|char|const|continue|default|do|double|else|enum|extern|float|for|goto|if|int|long|register|return|short|signed|sizeof|static|struct|switch|typedef|union|unsigned|void|volatile|while
escape_char         \\[abfnrtv\\\'\"]
ws                  [ \t\r\f\v]+

%x MLCOMMENT

%%
\n                 { line_count++; }
{ws}               { /* Ignore whitespace */ }


"#include"[ ]*"<"{letter}({alphanum})*".h>"      { print_token("PREPROCESSOR", yytext); }
"#include"[ ]*"\""{letter}({alphanum})*".h\""    { print_token("PREPROCESSOR", yytext); }
"#define"[ ]+{identifier}([ ]+.*)?               { print_token("PREPROCESSOR", yytext); }
"#"({letter}|{digit}|_)*                         { print_error("Invalid preprocessor directive", yytext); return 0; }

    /* Comments */
"//".*              { print_token("SINGLE_COMMENT", "Single line comment"); }

"/*"               { BEGIN MLCOMMENT; }
<MLCOMMENT>"/*"    { ++nested_count; check_nested = 1; }
<MLCOMMENT>"*"+"/" {
                      if (nested_count) {
                          --nested_count;
                      } else {
                          if (check_nested) {
                              print_token("NESTED_COMMENT", "Nested multi-line comment");
                              check_nested = 0;
                          } else {
                              print_token("MULTI_COMMENT", "Multi-line comment");
                          }
                          BEGIN INITIAL;
                      }
                    }
<MLCOMMENT>"*"+     { /* consume */ }
<MLCOMMENT>[^/*\n]+ { /* consume */ }
<MLCOMMENT>[/]      { /* consume */ }
<MLCOMMENT>\n       { line_count++; }
<MLCOMMENT><<EOF>>  { print_error("Unclosed multi-line comment", ""); return 0; }

    /* String Literals */
\"([^\\\"]|\\.)*\"  { 
                      print_token("STRING", yytext);
                      insert_ConstantTable(yytext, "String", yytext);
                    }
\"([^\\\"]|\\.)*    { print_error("Unclosed string literal", yytext); return 0; }

    /* Character Literals */
\'([^\\']|\\.)\'    { 
                      print_token("CHARACTER", yytext);
                      insert_ConstantTable(yytext, "Character", yytext);
                    }
\'([^\\']|\\.)*     { print_error("Unclosed character literal", yytext); return 0; }
\'([^\\']|\\.)([^\\']|\\.)+\' { print_error("Invalid character literal", yytext); return 0; }

    /* Keywords */
{keyword}           { print_token("KEYWORD", yytext); }

    /* Numeric Constants */
[+-]?{digit}+       { 
                      print_token("INTEGER", yytext);
                      insert_ConstantTable(yytext, "Integer", yytext);
                    }
[+-]?{digit}*\.{digit}+([eE][+-]?{digit}+)?     { 
                      print_token("FLOAT", yytext);
                      insert_ConstantTable(yytext, "Float", yytext);
                    }
[+-]?{digit}+\.{digit}*([eE][+-]?{digit}+)?     { 
                      print_token("FLOAT", yytext);
                      insert_ConstantTable(yytext, "Float", yytext);
                    }

    /* Operators */
"++"                { print_token("OPERATOR", yytext); }
"--"                { print_token("OPERATOR", yytext); }
"+"                 { print_token("OPERATOR", yytext); }
"-"                 { print_token("OPERATOR", yytext); }
"*"                 { print_token("OPERATOR", yytext); }
"/"                 { print_token("OPERATOR", yytext); }
"%"                 { print_token("OPERATOR", yytext); }
"="                 { print_token("OPERATOR", yytext); }
"=="                { print_token("OPERATOR", yytext); }
"!="                { print_token("OPERATOR", yytext); }
"<"                 { print_token("OPERATOR", yytext); }
">"                 { print_token("OPERATOR", yytext); }
"<="                { print_token("OPERATOR", yytext); }
">="                { print_token("OPERATOR", yytext); }
"&&"                { print_token("OPERATOR", yytext); }
"||"                { print_token("OPERATOR", yytext); }
"!"                 { print_token("OPERATOR", yytext); }
"&"                 { print_token("OPERATOR", yytext); }
"|"                 { print_token("OPERATOR", yytext); }
"^"                 { print_token("OPERATOR", yytext); }
"~"                 { print_token("OPERATOR", yytext); }
"<<"                { print_token("OPERATOR", yytext); }
">>"                { print_token("OPERATOR", yytext); }
"+="                { print_token("OPERATOR", yytext); }
"-="                { print_token("OPERATOR", yytext); }
"*="                { print_token("OPERATOR", yytext); }
"/="                { print_token("OPERATOR", yytext); }
"%="                { print_token("OPERATOR", yytext); }
"&="                { print_token("OPERATOR", yytext); }
"|="                { print_token("OPERATOR", yytext); }
"^="                { print_token("OPERATOR", yytext); }
"<<="               { print_token("OPERATOR", yytext); }
">>="               { print_token("OPERATOR", yytext); }

    /* Punctuation */
"("                 { print_token("LEFT_PAREN", yytext); }
")"                 { print_token("RIGHT_PAREN", yytext); }
"{"                 { print_token("LEFT_BRACE", yytext); }
"}"                 { print_token("RIGHT_BRACE", yytext); }
"["                 { print_token("LEFT_BRACKET", yytext); }
"]"                 { print_token("RIGHT_BRACKET", yytext); }
";"                 { print_token("SEMICOLON", yytext); }
","                 { print_token("COMMA", yytext); }
"."                 { print_token("DOT", yytext); }
"->"                { print_token("ARROW", yytext); }

    /* Function calls - identifier followed by opening parenthesis */
{identifier}[ ]*"(" { 
                      // Remove spaces and parenthesis for clean function name
                      char func_name[100];
                      int i = 0, j = 0;
                      while (yytext[i] != '(' && yytext[i] != ' ' && yytext[i] != '\t') {
                          func_name[j++] = yytext[i++];
                      }
                      func_name[j] = '\0';
                      
                      print_token("FUNCTION_CALL", func_name);
                      insert_SymbolTable(func_name, "Function");
                      
                      // Put back the '(' for proper parsing
                      yyless(strlen(func_name));
                    }

    /* Identifiers */
{identifier}        { 
                      print_token("IDENTIFIER", yytext);
                      insert_SymbolTable(yytext, "Variable");
                    }

    /* Error handling */
.                   { 
                      char error_msg[100];
                      sprintf(error_msg, "Illegal character '%s'", yytext);
                      print_error(error_msg, yytext);
                      return 0;
                    }

%%

int yywrap() {
    return 1;
}

int main(int argc, char *argv[]) {
    extern FILE *yyin;
    char filename[100];
    
    // Get input filename
    if (argc > 1) {
        strcpy(filename, argv[1]);
    } else {
        printf("Enter input filename: ");
        scanf("%s", filename);
    }
    
    yyin = fopen(filename, "r");
    if (!yyin) {
        printf("Error: Cannot open file '%s'\n", filename);
        return 1;
    }
    
    printf("Analyzing file: %s\n", filename);
    print_header();
    
    yylex();
    
    fclose(yyin);
    
    print_SymbolTable();
    print_ConstantTable();
    print_summary();
    
    return 0;
}