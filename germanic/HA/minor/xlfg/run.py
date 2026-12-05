from pylfg import build_parse_trees




sentence = "the cat sits on the mat"
sentence = "she kisses the cat"

# load grammar and lexicon
grammar = load_grammar("/Users/guhl/Documents/GitHub/SPUND-LX/germanic/HA/minor/xlfg/lfg/lfg-02-sample/eng-sample-gram.txt")
lexicon = load_lexicon("/Users/guhl/Documents/GitHub/SPUND-LX/germanic/HA/minor/xlfg/lfg/lfg-02-sample/eng-sample-lex.txt")
Lexicon = load_lexicon("/Users/guhl/Documents/GitHub/SPUND-LX/germanic/HA/minor/xlfg/lfg/lfg-02-sample/eng-sample-lex.txt")

# parse sentence
trees = build_parse_trees(sentence, grammar, lexicon)

# print the first parse tree
print(trees[0])