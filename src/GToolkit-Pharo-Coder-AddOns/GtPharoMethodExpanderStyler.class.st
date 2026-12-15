Class {
	#name : #GtPharoMethodExpanderStyler,
	#superclass : #GtGenericPharoStyler,
	#instVars : [
		'variableBindings',
		'lastIndex',
		'evaluationContext'
	],
	#category : #'GToolkit-Pharo-Coder-AddOns-Expander'
}

{ #category : #'as yet unclassified' }
GtPharoMethodExpanderStyler >> = anObject [
	^self class == anObject class
]

{ #category : #'as yet unclassified' }
GtPharoMethodExpanderStyler >> hash [
	^self class hash
]

{ #category : #initialization }
GtPharoMethodExpanderStyler >> initialize [
	super initialize.
	
	lastIndex := 0.
]

{ #category : #visiting }
GtPharoMethodExpanderStyler >> liveExpanderFor: aMessage receiver: aReceiver [
	| aMethodClass anAttribute aBuilder aClass aSelfObject aLookupStartClass |
	aSelfObject := self coderViewModel selfObject.
	aClass := aSelfObject
			ifNil: [ self coderViewModel explicitReceiverClass
					ifNil: [ self coderViewModel coderModel behavior ] ]
			ifNotNil: [ :theSelfObject | theSelfObject class ].
	aLookupStartClass := (aReceiver isVariable and: [ aReceiver isSuper ])
			ifTrue: [ self coderViewModel behavior ifNil: [ aClass ] ]
			ifFalse: [ aClass ].
	aMethodClass := GtPharoProgramNode
			typeOf: aReceiver
			in: aLookupStartClass
			bindings: variableBindings.
	aMethodClass ifNil: [ ^ nil ].
	(aMethodClass canUnderstand: aMessage selector) ifFalse: [ ^ nil ].
	anAttribute := GtPharoMethodExpanderAttribute
			forClass: aMethodClass
			andSelector: aMessage selector.
	aBuilder := GtPharoReceiverAndArgumentBindingsBuilder new
			parentCoderViewModel: coderViewModel;
			parentEvaluationContext: evaluationContext;
			parentSelfObjectHolder: coderViewModel selfObjectHolder;
			parentMessage: aMessage;
			parentExplicitReceiverClass: self coderViewModel explicitReceiverClass;
			parentExample: (coderViewModel example ifNil: [ coderViewModel parentExample ]);
			parentTestCase: (coderViewModel testCase ifNil: [ coderViewModel parentTestCase ]).
	^ anAttribute
		argumentBindingsBuilder: aBuilder;
		yourself
]

{ #category : #private }
GtPharoMethodExpanderStyler >> nextIndex [
	^ lastIndex := (lastIndex ifNil: [ 0 ]) + 1
]

{ #category : #'api - styling' }
GtPharoMethodExpanderStyler >> style: aText ast: theAst [
	variableBindings := self coderViewModel compositeVariableBindingsForStyling.
	evaluationContext := self coderViewModel evaluationContext.
	lastIndex := 0.
	[ super style: aText ast: theAst ]
		ensure: [ 
			variableBindings := nil.
			evaluationContext := nil ]
]

{ #category : #visiting }
GtPharoMethodExpanderStyler >> visitMessage: aMessage [
	| receiver provider attribute position |
	self visitProgram: aMessage.
	aMessage parent ifNil: [ ^ self ].
	receiver := aMessage parent receiver.
	provider := (receiver isVariable and: [ receiver isSelf ])
			ifTrue: [ self coderViewModel coderModel attributeNamed: #selfSendExpanderProvider ].
	attribute := provider
			ifNil: [ self liveExpanderFor: aMessage receiver: receiver ]
			ifNotNil: [ :aProvider | 
				aProvider
					value: aMessage selector
					value: [ self liveExpanderFor: aMessage receiver: receiver ]
					value: [ :anId | GtPharoEmbeddedMethodId forExpanderId: anId ] ].
	attribute ifNil: [ ^ self ].
	attribute id: (GtPharoMethodExpanderId indexed: self nextIndex).
	position := aMessage selectorParts last stopPosition.
	text
		attribute: attribute
		from: position
		to: position
]
