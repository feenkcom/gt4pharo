Class {
	#name : #GtPharoMethodNode,
	#superclass : #GtPharoProgramNode,
	#instVars : [
		'pattern',
		'body'
	],
	#category : #'GToolkit-Pharo-Parser-Parser'
}

{ #category : #generated }
GtPharoMethodNode >> acceptVisitor: aProgramVisitor [
	^ aProgramVisitor visitMethod: self
]

{ #category : #accessing }
GtPharoMethodNode >> argumentNames [
	^ self arguments collect: [ :each | each name value ]
]

{ #category : #accessing }
GtPharoMethodNode >> arguments [
	^ self variables
]

{ #category : #generated }
GtPharoMethodNode >> body [
	^ body
]

{ #category : #generated }
GtPharoMethodNode >> body: aGtPharoSequenceNode [
	self body notNil ifTrue: [ self body parent: nil ].
	body := aGtPharoSequenceNode.
	self body notNil ifTrue: [ self body parent: self ]
]

{ #category : #testing }
GtPharoMethodNode >> defines: aString [
	(self variables anySatisfy: [ :each | each name value sameContentAs: aString ])
		ifTrue: [ ^ true ].
	body pragmas
		do: [ :each | 
			each selectorParts first source = 'primitive:'
				ifTrue: [ each selectorParts
						keysAndValuesDo: [ :i :keyword | 
							(keyword source = 'error:' and: [ (each values at: i) source sameContentAs: aString ])
								ifTrue: [ ^ true ] ] ] ].
	^ false
]

{ #category : #testing }
GtPharoMethodNode >> isMethod [
	^ true
]

{ #category : #accessing }
GtPharoMethodNode >> localVariablesInto: aCollection [
	self variables do: [ :each | aCollection add: each variableName ]
]

{ #category : #accessing }
GtPharoMethodNode >> methodNode [
	^ self
]

{ #category : #generated }
GtPharoMethodNode >> nodeVariables [
	^ #(#pattern #body)
]

{ #category : #acccessing }
GtPharoMethodNode >> numArgs [
	^ pattern variables size
]

{ #category : #generated }
GtPharoMethodNode >> pattern [
	^ pattern
]

{ #category : #generated }
GtPharoMethodNode >> pattern: aGtPharoMethodPatternNode [
	self pattern notNil ifTrue: [ self pattern parent: nil ].
	pattern := aGtPharoMethodPatternNode.
	self pattern notNil ifTrue: [ self pattern parent: self ]
]

{ #category : #accessing }
GtPharoMethodNode >> pragmas [
	^ self body pragmas
]

{ #category : #accessing }
GtPharoMethodNode >> pragmasNamed: aSelector [
	^ self body pragmas select: [ :each | each selector = aSelector ]
]

{ #category : #accessing }
GtPharoMethodNode >> selector [
	"Return a method selector if method pattern parsing was successful or nil otherwise.
	Consider using #selectorDo: instead, as it does not return nil"

	self selectorDo: [ :aSymbol | ^ aSymbol ].
	^ nil
]

{ #category : #accessing }
GtPharoMethodNode >> selectorDo: aBlock [
	"Evaluate a block with a parsed method selector if method pattern is not erroneous"

	pattern isErrorNode
		ifFalse: [ aBlock value: pattern selector ]
]

{ #category : #acccessing }
GtPharoMethodNode >> selectorParts [
	^ pattern selectorParts
]

{ #category : #accessing }
GtPharoMethodNode >> variables [
	^ pattern variables
]
