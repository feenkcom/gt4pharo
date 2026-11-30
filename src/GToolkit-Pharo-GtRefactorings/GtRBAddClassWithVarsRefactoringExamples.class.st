Class {
	#name : #GtRBAddClassWithVarsRefactoringExamples,
	#superclass : #GtBaseRefactoringExamples,
	#category : #'GToolkit-Pharo-GtRefactorings-Examples'
}

{ #category : #examples }
GtRBAddClassWithVarsRefactoringExamples >> checkWithNewClasses [
	<gtExample>
	| namespace refactorings |
	namespace := GtRBNamespace new.
	refactorings := {GtRBAddClassWithVarsRefactoring
				model: namespace
				addClass: #Asdf
				superclass: #Object
				subclasses: #()
				category: #Asdf.
			GtRBAddClassWithVarsRefactoring
				model: namespace
				addClass: #Fdsa
				superclass: #Asdf
				subclasses: #()
				category: #Asdf.
			GtRBAddClassWithVarsRefactoring
				model: namespace
				addClass: #SDAF
				superclass: #Asdf
				subclasses: #(Fdsa)
				category: #Asdf}.
	refactorings do: #primitiveExecute.
	self assert: namespace changes changesSize equals: 4.
	self
		assert: (namespace classObjectFor: #SDAF) superclass
		equals: (namespace classObjectFor: #Asdf).
	self
		assert: (namespace classObjectFor: #Fdsa) superclass
		equals: (namespace classObjectFor: #SDAF).
	^ namespace
]

{ #category : #examples }
GtRBAddClassWithVarsRefactoringExamples >> createClassWithInstanceSlots [
	<gtExample>
	| ns r |
	ns := GtRBNamespace new.
	r := (GtRBAddClassWithVarsRefactoring
			model: ns
			addClass: #Something
			superclass: #Object
			subclasses: {}
			category: 'Somewhere' asSymbol)
			instanceVariableNames: {'first'.
					'second'}.
	r primitiveExecute.
	self assert: ns changes changesSize equals: 1.
	^ ns
]

{ #category : #examples }
GtRBAddClassWithVarsRefactoringExamples >> createTaggedClassWithVariablesAndSubclass [
	<gtExample>
	| model refactoring packageName addedClass child |
	model := GtRBNamespace new.
	packageName := self class package name , '-PlacementPreview-'
			, UUID new asString.
	model defineClass: 'Object << #GtPlacementPreviewChild; package: #Unclassified'.
	refactoring := GtRBAddClassWithVarsRefactoring
			model: model
			addClass: #GtPlacementPreviewParent
			superclass: #Object
			subclasses: #(GtPlacementPreviewChild)
			package: packageName
			tag: 'Placement-Tag'.
	refactoring
		instanceVariableNames: #('placementValue');
		classVariableNames: #('GtPlacementPreviewSharedValue');
		primitiveExecute.
	addedClass := model classNamed: #GtPlacementPreviewParent.
	child := model classNamed: #GtPlacementPreviewChild.
	self assert: addedClass packageName asString equals: packageName.
	self assert: addedClass tagName equals: 'Placement-Tag'.
	self
		assert: addedClass instanceVariableNames asArray
		equals: #('placementValue').
	self
		assert: addedClass classVariableNames asArray
		equals: #('GtPlacementPreviewSharedValue').
	self assert: child superclass equals: addedClass.
	self
		assert: (model changes changes
				anySatisfy: [ :change | 
					(change isKindOf: GtRBAddClassChange)
						and: [ change changeClassName = addedClass name ] ]).
	^ addedClass
]

{ #category : #examples }
GtRBAddClassWithVarsRefactoringExamples >> invalidInstanceVariableName [
	<gtExample>
	| ns r |
	ns := GtRBNamespace new.
	r := (GtRBAddClassWithVarsRefactoring
			model: ns
			addClass: #Something
			superclass: #Object
			subclasses: {}
			category: 'Somewhere' asSymbol) instanceVariableNames: {'fir st'}.
	self shouldThrowError: r.
	^ r
]
