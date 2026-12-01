Class {
	#name : #GtPharoParserExamples,
	#superclass : #Object,
	#category : #'GToolkit-Pharo-Parser-Examples'
}

{ #category : #'examples - nesting level' }
GtPharoParserExamples >> arrayNestingLevel [
	<gtExample>
	| ast |
	ast := GtPharoParser 
		parse: '{1}'
		startingAt: GtPharoParser startingStateForStatement.
	self assert: ast nestingLevel = 1.
	^ ast
]

{ #category : #'examples - baselines' }
GtPharoParserExamples >> baselineMethodNamingBrickAsBaselineAndAsPackage [
	"Brick is a baseline (BaselineOfBrick) and a package; this baseline method names the baseline with a String and the package with a Symbol"

	^ 'baseline: spec
	spec for: #common do: [
		spec baseline: ''Brick'' with: [ spec repository: ''github://feenkcom/Brick:main/src'' ].
		spec package: #Brick ]'
]

{ #category : #'examples - baselines' }
GtPharoParserExamples >> baselineNameAlsoUsedAsPackageIsNotABaselineName [
	"The coder offers the baseline actions only for a literal that does not also name a package in the same method"

	<gtExample>
	<return: #GtPharoStringLiteralNode>
	| ast baselineLiteral |
	ast := GtPharoParser parse: self baselineMethodNamingBrickAsBaselineAndAsPackage.
	ast withAllNodesDo: [ :each | ((each isKindOf: GtPharoLiteralNode) and: [ each isString and: [ each literalValue = 'Brick' ] ]) ifTrue: [ baselineLiteral := each ] ].
	self assert: baselineLiteral gtIsBaselineName not.
	^ baselineLiteral
]

{ #category : #'examples - nesting level' }
GtPharoParserExamples >> binarySelectors [
	<gtExample>
	| ast |
	ast := GtPharoParser
			parse: (String
					streamContents: [ :stream | 
						stream nextPut: $1.
						Character specialCharacters
							do: [ :each | 
								stream
									nextPut: each;
									nextPut: $1 ] ])
			startingAt: GtPharoParser startingStateForStatement.
	^ ast
]

{ #category : #'examples - nesting level' }
GtPharoParserExamples >> blockInParensNestingLevel [
	<gtExample>
	| ast |
	ast := GtPharoParser 
		parse: '([1])'
		startingAt: GtPharoParser startingStateForStatement.
	self assert: ast nestingLevel = 2.
	^ ast
]

{ #category : #'examples - nesting level' }
GtPharoParserExamples >> blockNestingLevel [
	<gtExample>
	| ast |
	ast := GtPharoParser 
		parse: '[1]'
		startingAt: GtPharoParser startingStateForStatement.
	self assert: ast nestingLevel = 1.
	^ ast
]

{ #category : #'examples - name and keyword' }
GtPharoParserExamples >> failTemplateVariableNode [
	<gtExample>
	
	[ | ast |
	ast := GtPharoParser parse: '{{self printString}}' startingAt: GtPharoParser startingStateForVariable.
	self assert: ast equals: 'Should not get here' ] on: SmaCCParserError do: [ :ex | ^ ex ]
]

{ #category : #'examples - message send' }
GtPharoParserExamples >> invalidReceiverKeywordMessageSend [
	<gtExample>
	| ast |
	
	ast := GtPharoParser
		parseWithErrors: 'printOn:'
		startingAt: GtPharoParser startingStateForKeywordMessageSend.
	
	self assert: ast receiver isErrorNode.
	self assert: ast message selector equals: #printOn:.
	self assert: ast message arguments size equals: 1.
	self assert: ast message arguments first isErrorNode.
	
	^ ast
]

{ #category : #'examples - nesting level' }
GtPharoParserExamples >> literalArrayNestingLevel [
	<gtExample>
	| ast |
	ast := GtPharoParser 
		parse: '#(1)'
		startingAt: GtPharoParser startingStateForStatement.
	self assert: ast nestingLevel = 1.
	^ ast
]

{ #category : #'examples - defines' }
GtPharoParserExamples >> nestedBlockParameterIsDefinedByBothBlocks [
	"A block parameter that shadows the parameter of the outer block: both blocks define it. whoDefines: passes Symbols"

	<gtExample>
	<return: #GtPharoMethodNode>
	| ast blocks |
	ast := GtPharoParser parse: 'foo ^ [ :x | [ :x | x ] ]'.
	blocks := OrderedCollection new.
	ast allNodesOfType: GtPharoBlockNode do: [ :each | blocks add: each ].
	self assert: blocks size equals: 2.
	self assert: (blocks allSatisfy: [ :each | each defines: #x ]).
	self assert: (blocks noneSatisfy: [ :each | each defines: #y ]).
	^ ast
]

{ #category : #'examples - baselines' }
GtPharoParserExamples >> packageNameAlsoUsedAsBaselineIsNotAPackageName [
	"The coder offers the package actions only for a literal that does not also name a baseline in the same method"

	<gtExample>
	<return: #GtPharoSymbolLiteralNode>
	| ast packageLiteral |
	ast := GtPharoParser parse: self baselineMethodNamingBrickAsBaselineAndAsPackage.
	ast withAllNodesDo: [ :each | ((each isKindOf: GtPharoLiteralNode) and: [ each isSymbol and: [ each literalValue == #Brick ] ]) ifTrue: [ packageLiteral := each ] ].
	self assert: packageLiteral gtIsBaselinePackageName not.
	^ packageLiteral
]

{ #category : #'examples - nesting level' }
GtPharoParserExamples >> parensNestingLevel [
	<gtExample>
	| ast |
	ast := GtPharoParser 
		parse: '(1)'
		startingAt: GtPharoParser startingStateForStatement.
	self assert: ast nestingLevel = 1.
	^ ast
]

{ #category : #'examples - defines' }
GtPharoParserExamples >> primitiveErrorCodeIsDefinedByTheMethod [
	"The error code name of a primitive pragma is a variable of the method"

	<gtExample>
	<return: #GtPharoMethodNode>
	| ast |
	ast := GtPharoParser parse: 'foo <primitive: 60 error: ec> ^ ec'.
	self assert: (ast defines: #ec).
	self assert: (ast defines: #other) not.
	^ ast
]

{ #category : #'examples - nesting level' }
GtPharoParserExamples >> returnInArray [
	<gtExample>
	| ast |
	ast := GtPharoParser parse: 'foo ^ {1. ^2}'.
	^ ast
]

{ #category : #'examples - nesting level' }
GtPharoParserExamples >> rootNestingLevel [
	<gtExample>
	| ast |
	ast := GtPharoParser 
		parse: '1'
		startingAt: GtPharoParser startingStateForStatement.
	self assert: ast nestingLevel isZero.
	^ ast
]

{ #category : #'examples - nesting level' }
GtPharoParserExamples >> twoParensNestingLevel [
	<gtExample>
	| ast |
	ast := GtPharoParser 
		parse: '((1))'
		startingAt: GtPharoParser startingStateForStatement.
	self assert: ast nestingLevel = 2.
	^ ast
]

{ #category : #'examples - message send' }
GtPharoParserExamples >> validKeywordMessageSend [
	<gtExample>
	| ast |

	ast := GtPharoParser
		parseWithErrors: '42 printOn: nil'
		startingAt: GtPharoParser startingStateForKeywordMessageSend.
	
	self assert: ast receiver literalValue equals: 42.
	self assert: ast message selector equals: #printOn:.
	self assert: ast message arguments size equals: 1.
	self assert: ast message arguments first literalValue equals: nil.
	
	^ ast
]

{ #category : #'examples - symbol' }
GtPharoParserExamples >> validLiteralArrayNode [
	<gtExample>
	| ast |

	ast := GtPharoParser 
		parse: '#($a #a "a" 1 1.0)'
		startingAt: GtPharoParser startingStateForStatement.

	self assert: ast literalValue equals: #($a #a "a" 1 1.0).
	self assert: ast values size equals: 4.

	^ ast
]

{ #category : #'examples - symbol' }
GtPharoParserExamples >> validSymbolNode [
	<gtExample>
	| ast |

	ast := GtPharoParser 
		parse: '#hello'
		startingAt: GtPharoParser startingStateForStatement.

	self assert: ast literalValue equals: #hello.
	self assert: ast symbol equals: #hello.
	self assert: ast asSymbol equals: #hello.

	^ ast
]

{ #category : #'examples - name and keyword' }
GtPharoParserExamples >> validVariableNode [
	<gtExample>
	| ast |

	ast := GtPharoParser 
		parse: 'hello'
		startingAt: GtPharoParser startingStateForVariable.

	self assert: ast asString equals: 'hello'.
	self assert: ast asSymbol equals: #hello.
	self assert: ast selector equals: #hello.

	^ ast
]
