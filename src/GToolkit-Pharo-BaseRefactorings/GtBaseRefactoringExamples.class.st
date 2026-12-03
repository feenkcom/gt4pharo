Class {
	#name : #GtBaseRefactoringExamples,
	#superclass : #Object,
	#category : #'GToolkit-Pharo-BaseRefactorings-Examples'
}

{ #category : #'as yet unclassified' }
GtBaseRefactoringExamples >> failAddPool [
	<gtExample>
	| refactoring |
	refactoring := GtRBAddPoolVariableRefactoring variable: 'Foo' class: self class.
	^ self shouldThrowError: refactoring
]

{ #category : #'as yet unclassified' }
GtBaseRefactoringExamples >> failAddTrait [
	<gtExample>
	| refactoring |
	refactoring := GtRBAddTraitUsageRefactoring traitName: #Foo class: self class.
	^ self shouldThrowError: refactoring
]

{ #category : #'as yet unclassified' }
GtBaseRefactoringExamples >> failAddTraitUsage [
	<gtExample>
	| refactoring |
	refactoring := GtRBAddTraitUsageToClassByNameRefactoring
			traitName: #Object
			inClassNamed: self class name.
	^ self shouldThrowError: refactoring
]

{ #category : #'create accessors' }
GtBaseRefactoringExamples >> failCreateAccessorsOnMissingVariable [
	<gtExample>
	| refactoring |
	refactoring := RBCreateAccessorsForVariableRefactoring
			instanceVariable: 'foo'
			class: self class.
	^ self shouldThrowError: refactoring
]

{ #category : #'create accessors' }
GtBaseRefactoringExamples >> failCreateAccessorsWithBadInitialization [
	<gtExample>
	| refactoring |
	refactoring := RBCreateAccessorsWithLazyInitializationForVariableRefactoring
			variable: 'array'
			class: OrderedCollection
			classVariable: false
			defaultValue: '#( 43'.
	^ self shouldThrowError: refactoring
]

{ #category : #'as yet unclassified' }
GtBaseRefactoringExamples >> failMoveClassToPackage [
	<gtExample>
	| refactoring |
	refactoring := GtRBMoveClassToPackageRefactoring
			move: #UnknownClass
			to: self class package name.
	^ self shouldThrowError: refactoring
]

{ #category : #'as yet unclassified' }
GtBaseRefactoringExamples >> failPackageClass [
	<gtExample>
	| refactoring |
	refactoring := GtRBPackageClassRefactoring
			class: self class
			packageName: ''
			tagName: 'Foo'.
	^ self shouldThrowError: refactoring
]

{ #category : #'create accessors' }
GtBaseRefactoringExamples >> failRemovePoolVariable [
	<gtExample>
	| refactoring |
	refactoring := GtRBRemovePoolVariableRefactoring
			variable: #Foo
			class: self class.
	^ self shouldThrowError: refactoring
]

{ #category : #'as yet unclassified' }
GtBaseRefactoringExamples >> failRemoveTrait [
	<gtExample>
	| refactoring |
	refactoring := GtRBRemoveTraitUsageRefactoring
			traitName: #TSmaCCParseNodeVisitor
			class: self class.
	^ self shouldThrowError: refactoring
]

{ #category : #'remove class' }
GtBaseRefactoringExamples >> failRemoveUnknownClass [
	<gtExample>
	| refactoring |
	refactoring := RBRemoveClassRefactoring classNames: #(#AsdfFoo).
	^ self shouldThrowError: refactoring
]

{ #category : #'remove class variable' }
GtBaseRefactoringExamples >> failRemoveUnknownClassVariable [
	<gtExample>
	| refactoring |
	refactoring := RBRemoveClassVariableRefactoring
			variable: 'Foo'
			class: self class.
	^ self shouldThrowError: refactoring
]

{ #category : #'remove inst variable' }
GtBaseRefactoringExamples >> failRemoveUnknownInstanceVariable [
	<gtExample>
	| refactoring |
	refactoring := RBRemoveInstanceVariableRefactoring
			variable: 'foo'
			class: self class.
	^ self shouldThrowError: refactoring
]

{ #category : #'rename class variable' }
GtBaseRefactoringExamples >> failRenameClass [
	<gtExample>
	| refactoring |
	refactoring := RBRenameClassRefactoring rename: self class name to: #'Foo 1'.
	^ self shouldThrowError: refactoring
]

{ #category : #'rename class variable' }
GtBaseRefactoringExamples >> failRenameClassVariable [
	<gtExample>
	| refactoring |
	refactoring := RBRenameClassVariableRefactoring
			rename: 'Foo'
			to: 'Bar'
			in: self class.
	^ self shouldThrowError: refactoring
]

{ #category : #'rename class variable' }
GtBaseRefactoringExamples >> failRenameMethod [
	<gtExample>
	| refactoring |
	refactoring := RBRenameMethodRefactoring
			renameMethod: #at:put:
			in: Object
			to: #at:ifAbsent:
			permutation: #(1 2).
	^ self shouldThrowError: refactoring
]

{ #category : #'as yet unclassified' }
GtBaseRefactoringExamples >> failRenamePackage [
	<gtExample>
	| refactoring |
	refactoring := GtRBRenamePackageRefactoring
			from: self class package name , '123'
			to: self class package name.
	^ self shouldThrowError: refactoring
]

{ #category : #'as yet unclassified' }
GtBaseRefactoringExamples >> failRenamePackageTag [
	<gtExample>
	| refactoring |
	refactoring := GtRBRenamePackageTagRefactoring
			packageName: self class package name
			from: 'Examples1'
			to: 'Ex'.
	^ self shouldThrowError: refactoring
]

{ #category : #'create accessors' }
GtBaseRefactoringExamples >> failRenameProtocol [
	<gtExample>
	| refactoring |
	refactoring := GtRBRenameProtocolRefactoring
			renameProtocol: #unknown
			in: self class
			to: #asdf.
	^ self shouldThrowError: refactoring
]

{ #category : #examples }
GtBaseRefactoringExamples >> moveClassToExplicitPackageAndTag [
	<gtExample>
	| model refactoring destination class |
	model := GtRBNamespace new.
	destination := (self class package name , '-PlacementPreview-'
			, UUID new asString) asSymbol.
	refactoring := GtRBMoveClassToPackageRefactoring
			model: model
			move: self class name
			toPackage: destination
			tag: 'Placement-Tag'.
	refactoring primitiveExecute.
	class := model classNamed: self class name.
	self assert: class packageName equals: destination.
	self assert: class tagName equals: 'Placement-Tag'.
	self assert: (model includesPackageNamed: destination).
	self
		assert: (model changes changes
				anySatisfy: [ :change | 
					(change isKindOf: RBClassRepackagingChange)
						and: [ change packageName = destination and: [ change tagName = 'Placement-Tag' ] ] ]).
	^ model
]

{ #category : #examples }
GtBaseRefactoringExamples >> moveClassUsingLegacyCategory [
	<gtExample>
	| model refactoring destination class |
	model := GtRBNamespace new.
	destination := GtRBNamespace.
	refactoring := GtRBMoveClassToPackageRefactoring
			model: model
			move: self class name
			to: destination category.
	refactoring primitiveExecute.
	class := model classNamed: self class name.
	self assert: class packageName equals: destination package name.
	self assert: class tagName equals: destination packageTag name asString.
	self
		assert: (model changes changes
				anySatisfy: [ :change | change isKindOf: GtRBClassPackageChange ]).
	self assert: model changes changes size equals: 1.
	^ model
]

{ #category : #examples }
GtBaseRefactoringExamples >> moveClassesUsingNewLegacyCategory [
	<gtExample>
	| model destination classNames |
	model := GtRBNamespace new.
	destination := ('GtPlacementPreview' , (UUID new asString copyWithout: $-))
			asSymbol.
	classNames := {self class name.
			GtRBMoveClassToPackageRefactoring name}.
	classNames
		do: [ :className | 
			(GtRBMoveClassToPackageRefactoring
				model: model
				move: className
				to: destination) primitiveExecute.
			self assert: (model classNamed: className) packageName equals: destination.
			self assert: (model includesPackageNamed: destination) ].
	self
		assert: (model changes changes count: [ :change | change isKindOf: RBAddPackageChange ])
		equals: 1.
	^ model
]

{ #category : #examples }
GtBaseRefactoringExamples >> removeTraitGivenByTypedName [
	"A trait name typed by the user (a String) is removed from a trait composition, as the precondition finds it"

	<gtExample>
	<return: #GtRBRemoveTraitUsageRefactoring>
	| refactoring |
	refactoring := GtRBRemoveTraitUsageRefactoring
			traitName: 'TSmaCCParseNodeVisitor'
			class: self class.
	self
		assert: (refactoring
				removeTraitFromExpression: (RBParser parseExpression: 'TSmaCCParseNodeVisitor')) isNil.
	self
		assert: (refactoring
				removeTraitFromExpression: (RBParser parseExpression: 'TSmaCCParseNodeVisitor + TGtExampleAssertable'))
				formattedCode
		equals: 'TGtExampleAssertable'.
	^ refactoring
]

{ #category : #examples }
GtBaseRefactoringExamples >> renameProtocolGivenAsAString [
	"The old protocol name can be given as a String: it finds the protocol and its methods (the changes are only generated)"

	<gtExample>
	<return: #GtRBRenameProtocolRefactoring>
	| aProtocolName refactoring |
	aProtocolName := (GtBaseRefactoringExamples >> #failRenameProtocol) protocolName asString.
	refactoring := GtRBRenameProtocolRefactoring
			renameProtocol: aProtocolName
			in: GtBaseRefactoringExamples
			to: 'renamed examples'.
	refactoring generateChanges.
	self assert: refactoring changes changes notEmpty.
	^ refactoring
]

{ #category : #examples }
GtBaseRefactoringExamples >> repackageClassAtExplicitPackageRoot [
	<gtExample>
	| model refactoring destination class |
	model := GtRBNamespace new.
	destination := (self class package name , '-PlacementPreview-'
			, UUID new asString) asSymbol.
	refactoring := GtRBPackageClassRefactoring new
			model: model;
			class: self class
				packageName: destination
				tagName: '';
			yourself.
	refactoring primitiveExecute.
	class := model classNamed: self class name.
	self assert: class packageName equals: destination.
	self assert: class tagName isNil.
	^ class
]

{ #category : #private }
GtBaseRefactoringExamples >> shouldThrowError: refactoring [
	[ refactoring primitiveExecute ]
		on: RBRefactoringError
		do: [ :ex | ^ ex copy freeze ].
	self error: 'Refactoring did not throw an error'
]
