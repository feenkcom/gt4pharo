"
I show names the coder generates for new arguments and variables: they must differ from the names already there, which are Symbols when they come from the class or the AST and Strings when they come from the source.
"
Class {
	#name : #GtPharoCoderFreshNameExamples,
	#superclass : #Object,
	#category : #'GToolkit-Pharo-Coder-Examples-Coder - Method'
}

{ #category : #examples }
GtPharoCoderFreshNameExamples >> defineMethodArgumentsHaveDistinctNames [
	"Defining foo:bar: from the send self foo: 3 bar: anInteger: the literal gives anInteger, the variable gives anInteger too, so the second is anInteger1"

	<gtExample>
	<return: #ByteString>
	| ast node action source |
	ast := GtPharoParser parse: 'foo: anInteger self foo: 3 bar: anInteger'.
	ast allNodesOfType: GtPharoMessageNode do: [ :each | node := each ].
	action := GtDefineMethodFixItAction basicNew.
	action instVarNamed: 'node' put: node.
	source := action methodSource.
	self assert: source equals: 'foo: anInteger bar: anInteger1 '.
	^ source
]

{ #category : #examples }
GtPharoCoderFreshNameExamples >> safeVariableNameAvoidsInstanceVariables [
	"A new variable in Point>>#x must not be named y, an instance variable of Point"

	<gtExample>
	<return: #ByteString>
	| coder aName |
	coder := GtPharoMethodCoder forMethod: Point >> #x.
	aName := coder safeVarNameBasedOn: 'y' in: coder astSync.
	self assert: aName equals: 'y1'.
	self assert: (coder safeVarNameBasedOn: 'z' in: coder astSync) equals: 'z'.
	^ aName
]
