Class {
	#name : #GtPharoSnippetCoder,
	#superclass : #GtPharoSourceCoder,
	#instVars : [
		'behavior'
	],
	#category : #'GToolkit-Pharo-Coder-Method-Coder'
}

{ #category : #'as yet unclassified' }
GtPharoSnippetCoder class >> forSource: aString [
	^ self new sourceCodeSynchronously: (GtCoderExplicitStringSource new source: aString)
]

{ #category : #accessing }
GtPharoSnippetCoder >> behavior [
	^ behavior ifNil: [ super behavior ]
]

{ #category : #accessing }
GtPharoSnippetCoder >> behavior: aBehavior [
	behavior := aBehavior
]

{ #category : #'api - ast' }
GtPharoSnippetCoder >> computeAst: theSourceString [
	^ self class useIncrementalParsing
		ifTrue: [ GtPharoIncrementalParser
				parseWithErrors: theSourceString
				startingAt: GtPharoParser startingStateForMethodSequence
				previous: previousAst ]
		ifFalse: [ GtPharoParser
				parseWithErrors: theSourceString
				startingAt: GtPharoParser startingStateForMethodSequence ]
]

{ #category : #initialization }
GtPharoSnippetCoder >> forSource: aString [
	self sourceCode: (GtCoderExplicitStringSource new source: aString)
]

{ #category : #accessing }
GtPharoSnippetCoder >> implicitVariableNames [
	| variables |
	variables := Set new.
	self astSync
		allNodesDo: [ :each | 
			(each isErrorNode not
				and: [ each isVariable
						and: [ each parent isAssignment
								and: [ each parent variable == each and: [ each whoDefines isNil ] ] ] ])
				ifTrue: [ variables add: each name source ] ].
	^ variables
]

{ #category : #'private - event handling' }
GtPharoSnippetCoder >> implicitVariableReferencesTo: aString do: aBlock [
	self astSync
		allNodesDo: [ :each | 
			(each isVariable
				and: [ (aString sameContentAs: each variableName asString)
						and: [ each whoDefines isNil ] ]) ifTrue: [ aBlock value: each ] ]
]

{ #category : #initialization }
GtPharoSnippetCoder >> initialize [	
	super initialize.

	self forSource: ''
]

{ #category : #'private - actions' }
GtPharoSnippetCoder >> newEvaluationContext [
	^ GtPharoSnippetCoderEvaluationContext new
]

{ #category : #'private - ast rb' }
GtPharoSnippetCoder >> newRbAST: aString [
	| ast |
	ast := self
		parseExpression: aString
		requestor: GtLocalVariablesBindings new.
	ast doSemanticAnalysis.
	^ ast
]

{ #category : #'add-ons' }
GtPharoSnippetCoder >> pasteObjectMenuAddOnsAst: anAst to: coderAddOns from: aCoderViewModel [
	<gtCoderContextMenuAddOns>
	
	| node |

	GtObjectClipboard default hasLastObject ifFalse: [ ^ self ].

	node := self nodeFrom: aCoderViewModel.
	node ifNil: [ ^ self ].
	node isVariable ifFalse: [ ^ self ].

	(coderAddOns
		addContextMenuItem: 'Paste/Bind Object'
		group: BrMenuItemGroupConfiguration editing
		action: [ :viewModel |
			self
				evaluate: node variableName asString, ' := GtObjectClipboard default lastObject'
				inContext: viewModel evaluationContext
				thenDo: [ :result | self notifyEvaluatedWithResult: result ] ]
		id: nil) priority: 1001
]

{ #category : #'api - actions' }
GtPharoSnippetCoder >> profileWithMessageTallyInContext: aGtPharoCoderEvaluationContext [
	^ self
		evaluate: [ :thisCoder | thisCoder currentSourceString ]
		decorated: [ :aSourceString | 'MessageTally on: [ ' , aSourceString , ']' ]
		inContext: aGtPharoCoderEvaluationContext
		thenDo: [ :anEvaluationResult | 
			self
				notifyObjectSpawnFromEvaluationResult: anEvaluationResult
				requesterObject: aGtPharoCoderEvaluationContext requesterObject ]
]
