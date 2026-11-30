Class {
	#name : #GtRBAddClassChange,
	#superclass : #RBAddClassChange,
	#instVars : [
		'definitionString',
		'properties'
	],
	#category : #'GToolkit-Pharo-GtRefactorings-Changes'
}

{ #category : #private }
GtRBAddClassChange class >> definitionPatterns [
	^ #('`@superclass subclass: `#className uses: `@traitExpression slots: `@slotsExpression classVariables: `@classVariableSlots poolDictionaries: `#poolDictionaries package: `#category'
	'`@superclass subclass: `#className slots: `@slotsExpression classVariables: `@classVariableSlots poolDictionaries: `#poolDictionaries package: `#category'
	'`@superclass subclass: `#className uses: `@traitExpression slots: `@slotsExpression classVariables: `@classVariableSlots package: `#category'
	'`@superclass subclass: `#className slots: `@slotsExpression classVariables: `@classVariableSlots package: `#category')
		flatCollect: [ :each | 
			Array
				with: each
				with:
					(each copyReplaceAll: '`@superclass' with: 'ProtoObject')
						, '. `className superclass: `@superclass' ]
]

{ #category : #'instance creation' }
GtRBAddClassChange class >> definitionString: aString [
	^ self new
				definitionString: aString;
				fillOutDefinition;
				yourself
]

{ #category : #'as yet unclassified' }
GtRBAddClassChange >> asUndoOperation [
	| aClass aCompositeChange |
	aClass := onSystemEnvironment classNamed: self changeClassName.
	aClass isBehavior
		ifFalse: [ ^ GtRBRemoveClassChange removeClassName: self changeClassName ].

	aCompositeChange := changeFactory compositeRefactoryChange.
	aCompositeChange
		addChange: (GtRBAddClassChange definitionString: (self undoClassDefinitionFor: aClass)).
	^ aCompositeChange
]

{ #category : #accessing }
GtRBAddClassChange >> category [
	| placement tag |
	placement := properties
			at: #packageName
			ifAbsent: [ properties at: #category ifAbsent: [ nil ] ].
	placement ifNil: [ ^ nil ].
	tag := properties at: #packageTagName ifAbsent: [ nil ].
	^ tag isEmptyOrNil ifTrue: [ placement ] ifFalse: [ placement , '-' , tag ]
]

{ #category : #accessing }
GtRBAddClassChange >> classInstanceVariableNames [
	"Pharo 12"

	^ properties
		at: #classInstanceVariableNames
		ifAbsent: [ super classInstanceVariableNames ]
]

{ #category : #accessing }
GtRBAddClassChange >> classVariableNames [
	^ (properties
		at: #classVariableNames
		ifAbsent: [ nil ])
			ifNil: [ #() ]
]

{ #category : #accessing }
GtRBAddClassChange >> comment [
	"Pharo 12"

	^ properties at: #comment ifAbsent: [  ]
]

{ #category : #actions }
GtRBAddClassChange >> convertDefinitionString [
	| ast |
	self forPharo13AndNewer: [  ] forOlder: [ ^ definitionString ].
	ast := RBParser
			parseExpression: self definitionString
			onError: [ :msg :pos | ^ definitionString ].
	(ast isMessage and: [ '*subclass:' match: ast keywords first ])
		ifFalse: [ ^ definitionString ].
	^ String
		streamContents: [ :stream | 
			| keywordMap |
			keywordMap := Dictionary new
					at: 'subclass:'
						put: [ :arg | stream << 'builder name: (' << arg formattedCode << ').' ];
					at: 'ephemeronSubclass:'
						put: [ :arg | 
							stream << 'builder name: (' << arg formattedCode
								<< '); layoutClass: EphemeronLayout.' ];
					at: 'immediateSubclass:'
						put: [ :arg | 
							stream << 'builder name: (' << arg formattedCode
								<< '); layoutClass: ImmediateLayout.' ];
					at: 'variableByteSubclass:'
						put: [ :arg | 
							stream << 'builder name: (' << arg formattedCode << '); layoutClass: (('
								<< ast receiver formattedCode << ') checkForCompiledMethodLayout: ('
								<< arg formattedCode << ')).' ];
					at: 'variableDoubleWordSubclass:'
						put: [ :arg | 
							stream << 'builder name: (' << arg formattedCode
								<< '); layoutClass: DoubleWordLayout.' ];
					at: 'variableSubclass:'
						put: [ :arg | 
							stream << 'builder name: (' << arg formattedCode
								<< '); layoutClass: VariableLayout.' ];
					at: 'variableWordSubclass:'
						put: [ :arg | 
							stream << 'builder name: (' << arg formattedCode
								<< '); layoutClass: WordLayout.' ];
					at: 'weakSubclass:'
						put: [ :arg | 
							stream << 'builder name: (' << arg formattedCode
								<< '); layoutClass: WeakLayout.' ];
					at: 'uses:'
						put: [ :arg | stream << 'builder traitComposition: (' << arg formattedCode << ').' ];
					at: 'instanceVariableNames:'
						put: [ :arg | stream << 'builder slotsFromString: (' << arg formattedCode << ').' ];
					at: 'classVariableNames:'
						put: [ :arg | stream << 'builder sharedVariablesFromString: (' << arg formattedCode << ').' ];
					at: 'poolDictionaries:'
						put: [ :arg | stream << 'builder sharedPoolsFromString: (' << arg formattedCode << ').' ];
					at: 'category:'
						put: [ :arg | stream << 'builder category: (' << arg formattedCode << ').' ];
					at: 'package:'
						put: [ :arg | stream << 'builder package: (' << arg formattedCode << ').' ];
					at: 'layout:'
						put: [ :arg | stream << 'builder layoutClass: (' << arg formattedCode << ').' ];
					at: 'slots:'
						put: [ :arg | stream << 'builder slots: (' << arg formattedCode << ').' ];
					at: 'classVariables:'
						put: [ :arg | stream << 'builder sharedVariables: (' << arg formattedCode << ').' ];
					yourself.
			stream << '(' << ast receiver formattedCode
				<< ') classInstaller make: [ :builder | builder superclass: ('
				<< ast receiver formattedCode << '); environment: ('
				<< ast receiver formattedCode << ') environment.'.
			ast keywords
				with: ast arguments
				do: [ :keyword :arg | 
					stream cr.
					(keywordMap at: keyword ifAbsent: [ ^ definitionString ]) cull: arg ].
			stream << ']' ]
]

{ #category : #accessing }
GtRBAddClassChange >> definition [
	^ definitionString ifNil: [ super definition ]
]

{ #category : #accessing }
GtRBAddClassChange >> definitionString [
	^ definitionString
]

{ #category : #accessing }
GtRBAddClassChange >> definitionString: anObject [
	definitionString := anObject
]

{ #category : #private }
GtRBAddClassChange >> fillOutDefinition [
	"Pharo 12"

	| ast ignore |
	ast := RBParser parseExpression: definitionString.
	ignore := IdentitySet new.
	ast
		nodesDo: [ :each | 
			each isDynamicArray ifTrue: [ ignore addAll: each allChildren ].
			(each isMessage and: [ (ignore includes: each) not ])
				ifTrue: [ self updateDefinitionFromMessage: each ] ]
]

{ #category : #actions }
GtRBAddClassChange >> generateChanges [
	"Pharo 12"

	^ definitionString
		ifNotNil: [ (self class compiler
				source: self convertDefinitionString;
				evaluate) fluidInstall ]
		ifNil: [ super generateChanges ]
]

{ #category : #views }
GtRBAddClassChange >> gtPropertiesFor: aView [
	<gtView>
	properties ifNil: [ ^ aView empty ].
	^ aView columnedList
		title: 'Properties';
		items: [ properties associations ];
		column: 'Key' text: [ :each | each key gtDisplayString ];
		column: 'Value' text: [ :each | each value gtDisplayString ];
		send: [ :each | each value ]
]

{ #category : #testing }
GtRBAddClassChange >> hasClassSlots [
	^ properties includesKey: #classInstanceVariableNames
]

{ #category : #comparing }
GtRBAddClassChange >> hash [
	^ definitionString ifNil: [ super hash ] ifNotNil: [ definitionString hash ]
]

{ #category : #initialization }
GtRBAddClassChange >> initialize [
	super initialize.
	properties := Dictionary new
]

{ #category : #accessing }
GtRBAddClassChange >> instanceVariableNames [
	^ properties
		at: #instanceVariableNames
		ifAbsent: [ #() ]
]

{ #category : #private }
GtRBAddClassChange >> namesInArray: arg [
	^ arg statements
		collect: [ :each | 
			| node |
			node := each.
			[ node isMessage ] whileTrue: [ node := node receiver ].
			node isVariable ifTrue: [ node name ] ifFalse: [ node value asString ] ]
]

{ #category : #private }
GtRBAddClassChange >> namesInString: aString [
	| names scanner token |
	names := OrderedCollection new.
	scanner := RBScanner on: (ReadStream on: aString).
	[ scanner atEnd ]
		whileFalse: [ token := scanner next.
			token isIdentifier ifTrue: [ names add: token value ] ].
	^ names asArray
]

{ #category : #accessing }
GtRBAddClassChange >> package [
	"Pharo 12"

	^ self packageName
]

{ #category : #accessing }
GtRBAddClassChange >> packageName [
	^ (properties
		at: #packageName
		ifAbsent: [ properties
				at: #category
				ifPresent: [ :category | (self packageNameFor: category) ifNil: [ category ] ] ])
		ifNotNil: [ :name | name asSymbol ]
]

{ #category : #convenience }
GtRBAddClassChange >> packageNameFor: aString [
	| index |
	(self packageOrganizer includesPackageNamed: aString) ifTrue: [ ^ aString ].
	index := aString lastIndexOf: $-.
	index <= 1 ifTrue: [ ^ nil ].
	^ self packageNameFor: (aString first: index - 1)
]

{ #category : #accessing }
GtRBAddClassChange >> packageTagName [
	^ properties
		at: #packageTagName
		ifPresent: [ :tag | tag isEmptyOrNil ifTrue: [ nil ] ifFalse: [ tag ] ]
		ifAbsent: [ (properties includesKey: #packageName)
				ifTrue: [ nil ]
				ifFalse: [ properties
						at: #category
						ifPresent: [ :category | 
							(self packageNameFor: category)
								ifNotNil: [ :name | name size = category size ifFalse: [ category allButFirst: name size + 1 ] ] ] ] ]
]

{ #category : #printing }
GtRBAddClassChange >> printOn: aStream [
	definitionString
		ifNotNil: [ aStream nextPutAll: definitionString ]
		ifNil: [ super printOn: aStream ]
]

{ #category : #accessing }
GtRBAddClassChange >> sharedPoolNames [
	^ (properties
		at: #sharedPoolNames
		ifAbsent: [ nil ])
			ifNil: [ #() ]
]

{ #category : #accessing }
GtRBAddClassChange >> superclassName [
	^ properties
		at: #superclassName
		ifAbsent: [ nil ]
]

{ #category : #accessing }
GtRBAddClassChange >> tag [
	"Pharo 12"

	^ self packageTagName
]

{ #category : #accessing }
GtRBAddClassChange >> textToDisplay [
	^builder 
		ifNil: [self definition] 
		ifNotNil: [super textToDisplay]
]

{ #category : #private }
GtRBAddClassChange >> updateDefinitionFromMessage: aMessageSend [
	| keywords args |
	keywords := aMessageSend keywords.
	args := aMessageSend arguments.
	(keywords first = 'subclass:'
		or: [ keywords first = '<<' or: [ keywords first endsWith: 'Subclass:' ] ])
		ifTrue: [ properties at: #superclassName put: aMessageSend receiver name.
			className := args first value.
			isMeta := false ].
	keywords
		with: args
		do: [ :key :arg | 
			key = 'instanceVariableNames:'
				ifTrue: [ properties at: #instanceVariableNames put: (self namesInString: arg value) ].
			key = 'slots:'
				ifTrue: [ properties at: #instanceVariableNames put: (self namesInArray: arg) ].
			key = 'classVariableNames:'
				ifTrue: [ properties at: #classVariableNames put: (self namesInString: arg value) ].
			key = 'sharedVariables:'
				ifTrue: [ properties at: #classVariableNames put: (self namesInArray: arg) ].
			key = 'poolDictionaries:'
				ifTrue: [ properties at: #sharedPoolNames put: (self namesInString: arg value) ].
			key = 'sharedPools:'
				ifTrue: [ properties at: #sharedPoolNames put: (self namesInArray: arg) ].
			key = 'classSlots:'
				ifTrue: [ properties at: #classInstanceVariableNames put: (self namesInArray: arg) ].
			key = 'category:' ifTrue: [ properties at: #category put: arg value ].
			key = 'package:' ifTrue: [ properties at: #packageName put: arg value ].
			key = 'tag:' ifTrue: [ properties at: #packageTagName put: arg value ].
			key = 'comment:' ifTrue: [ properties at: #comment put: arg value ] ]
]
