"
I exemplify the undo and redo of ${class:GtRBAddClassChange}$: classes are referred to by name, so undoing and redoing class definitions also works when classes are removed and restored in between.
My examples use ${method:GtRefactoryChangeManager class>>#isolatedInstanceDuring:}$, so they do not affect the global undo/redo history.
"
Class {
	#name : #GtRBAddClassChangeUndoExamples,
	#superclass : #Object,
	#instVars : [
		'environment'
	],
	#category : #'GToolkit-Pharo-Coder-Examples-Coders'
}

{ #category : #support }
GtRBAddClassChangeUndoExamples >> classNamed: aString [
	"Answer a class name in the dummy package, so that the class is removed with it"

	^ ((self packageName copyReplaceAll: '-' with: '') , aString) asSymbol
]

{ #category : #support }
GtRBAddClassChangeUndoExamples >> classSideSlotDefinersOf: aName [
	"Answer the class-side slots of the class, except those of every class side,
	with the name of the class or trait that defines each of them"

	| aClass |
	aClass := aName asClass.
	^ (aClass classSide allSlots
		reject: [ :each | Object class allSlots includes: each ])
		collect: [ :each | each name -> each definingClass name asString ]
		as: Array
]

{ #category : #cleanup }
GtRBAddClassChangeUndoExamples >> cleanUp [
	environment ifNotNil: [ :anEnvironment | anEnvironment removeFromSystem ].
	environment := nil
]

{ #category : #'examples - namespace' }
GtRBAddClassChangeUndoExamples >> convertToSiblingUndoRedo [
	"The refactoring defines the new class and moves the subclasses under it.
	Redoing it after an undo moves them under the class created again"

	<gtExample>
	^ self
		isolatedChangeManagerDuring: [ :aChangeManager |
			| aRootClass someSubclassNames aNewClassName aRefactoring applied |
			self newEnvironment.
			aRootClass := environment anyDummyRootClass realClass.
			someSubclassNames := {self classNamed: 'SubclassOne'.
					self classNamed: 'SubclassTwo'}.
			someSubclassNames
				do: [ :eachName | (aRootClass << eachName package: self packageName) install ].
			aNewClassName := self classNamed: 'Sibling'.

			aRefactoring := GtChildrenToSiblingsRefactoring
					name: aNewClassName
					class: aRootClass
					subclasses: aRootClass subclasses.
			aRefactoring primitiveExecute.
			self
				assert: (aRefactoring model changes gtAllChanges
						count: [ :each | each isKindOf: GtRBChangeSuperclassChange ])
				equals: someSubclassNames size.
			aRefactoring model changes gtExecuteWithUndo.
			applied := self snapshotOf: {aNewClassName} , someSubclassNames.
			self
				assert: (someSubclassNames
						allSatisfy: [ :each | (Smalltalk at: each) superclass == (Smalltalk at: aNewClassName) ]).

			2
				timesRepeat: [
					aChangeManager undoChange.
					self assert: (Smalltalk includesKey: aNewClassName) not.
					self
						assert: (someSubclassNames
								allSatisfy: [ :each | (Smalltalk at: each) superclass == aRootClass ]).

					aChangeManager redoChange.
					self assert: (self snapshotOf: {aNewClassName} , someSubclassNames) equals: applied ].

			applied ]
]

{ #category : #'examples - undo and redo' }
GtRBAddClassChangeUndoExamples >> createClassAndSubclassUndoRedo [
	"Undoing removes the classes, redoing creates them again.
	The subclass must be created under the restored class, not the removed one"

	<gtExample>
	^ self
		isolatedChangeManagerDuring: [ :aChangeManager | 
			| aName aSubclassName created |
			self newEnvironment.
			aName := self classNamed: 'NewClass'.
			aSubclassName := self classNamed: 'NewSubclass'.
			(GtRBAddClassChange
				definitionString: (self definitionOf: aName superclass: 'Object' slots: '{ #a }'))
				gtExecuteWithUndo.
			(GtRBAddClassChange
				definitionString: (self definitionOf: aSubclassName superclass: aName slots: '{ #b }'))
				gtExecuteWithUndo.
			created := self snapshotOf: {aName. aSubclassName}.

			2
				timesRepeat: [ 
					aChangeManager undoChange; undoChange.
					self assert: (Smalltalk includesKey: aSubclassName) not.
					self assert: (Smalltalk includesKey: aName) not.

					aChangeManager redoChange; redoChange.
					self assert: (self snapshotOf: {aName. aSubclassName}) equals: created ].

			created ]
]

{ #category : #support }
GtRBAddClassChangeUndoExamples >> definitionOf: aClassName superclass: aSuperclassName slots: aSlotsString [
	^ aSuperclassName , ' << #' , aClassName , ' slots: ' , aSlotsString , '; package: '
		, self packageName storeString
]

{ #category : #support }
GtRBAddClassChangeUndoExamples >> isolatedChangeManagerDuring: aBlock [
	"Evaluate aBlock with an isolated change manager.
	The dummy classes are removed before the global change manager is restored,
	so that neither the example nor its clean up affects the global undo/redo history"

	^ GtRefactoryChangeManager
		isolatedInstanceDuring: [ :aChangeManager | [ aBlock cull: aChangeManager ] ensure: [ self cleanUp ] ]
]

{ #category : #examples }
GtRBAddClassChangeUndoExamples >> moveClassToNewLegacyPackageAndUndo [
	<gtExample>
	^ self
		isolatedChangeManagerDuring: [ :changeManager | 
			| sourcePackage targetClass sourceTag destination model |
			self newEnvironment.
			sourcePackage := self packageName.
			targetClass := (self packageOrganizer packageNamed: sourcePackage)
					definedClasses anyOne.
			sourceTag := targetClass packageTagName.
			destination := ('GtPlacementPreview' , (UUID new asString copyWithout: $-))
					asSymbol.
			[ model := GtRBNamespace new.
			(GtRBMoveClassToPackageRefactoring
				model: model
				move: targetClass name
				to: destination) primitiveExecute.
			self assert: (model includesPackageNamed: destination).
			model changes gtExecuteWithUndo.
			self assert: targetClass packageName equals: destination.
			self assert: targetClass packageTag isRoot.
			changeManager undoChange.
			self assert: targetClass packageName equals: sourcePackage.
			self assert: targetClass packageTagName equals: sourceTag.
			self assert: (self packageOrganizer includesPackageNamed: destination) not.
			model ]
				ensure: [ targetClass package: sourcePackage tag: sourceTag.
					self packageOrganizer removePackage: destination ] ]
]

{ #category : #examples }
GtRBAddClassChangeUndoExamples >> moveClassToTaggedPackageUndoRedo [
	<gtExample>
	^ self
		isolatedChangeManagerDuring: [ :changeManager | 
			| className movedClass destination model refactoring |
			self newEnvironment.
			className := self classNamed: 'PlacementSource'.
			model := GtRBNamespace new.
			refactoring := GtRBAddClassWithVarsRefactoring
					model: model
					addClass: className
					superclass: #Object
					subclasses: #()
					package: self packageName
					tag: nil.
			refactoring
				instanceVariableNames: #('placementValue');
				primitiveExecute.
			model changes gtExecuteWithUndo.
			movedClass := Smalltalk classNamed: className.
			self assert: (movedClass instVarNames includes: 'placementValue').
			destination := (self packageName , '-PlacementDestination') asSymbol.
			[ model := GtRBNamespace new.
			refactoring := GtRBMoveClassToPackageRefactoring
					model: model
					move: className
					toPackage: destination
					tag: 'Placement-Tag'.
			refactoring primitiveExecute.
			model changes gtExecuteWithUndo.
			self assert: movedClass packageName equals: destination.
			self assert: movedClass packageTagName equals: 'Placement-Tag'.
			changeManager undoChange.
			self assert: movedClass packageName equals: self packageName.
			self assert: movedClass packageTag isRoot.
			changeManager redoChange.
			self assert: movedClass packageName equals: destination.
			self assert: movedClass packageTagName equals: 'Placement-Tag'.
			changeManager undoChange.
			self assert: movedClass packageName equals: self packageName.
			self assert: movedClass packageTag isRoot.
			model ]
				ensure: [ movedClass package: self packageName tag: nil.
					self packageOrganizer removePackage: destination ] ]
]

{ #category : #support }
GtRBAddClassChangeUndoExamples >> newEnvironment [
	environment := GtPharoDummiesGenerator withPackages: 1 classHierarchy: 1.
	^ environment
]

{ #category : #support }
GtRBAddClassChangeUndoExamples >> packageName [
	^ environment anyDummyPackage realPackage name
]

{ #category : #'examples - undo and redo' }
GtRBAddClassChangeUndoExamples >> redefineSubclassUndoRedo [
	"The redefinition is redone after both classes are removed and created again"

	<gtExample>
	^ self
		isolatedChangeManagerDuring: [ :aChangeManager | 
			| aName aSubclassName redefined |
			self newEnvironment.
			aName := self classNamed: 'NewClass'.
			aSubclassName := self classNamed: 'NewSubclass'.
			(GtRBAddClassChange
				definitionString: (self definitionOf: aName superclass: 'Object' slots: '{ #a }'))
				gtExecuteWithUndo.
			(GtRBAddClassChange
				definitionString: (self definitionOf: aSubclassName superclass: aName slots: '{ #b }'))
				gtExecuteWithUndo.
			(GtRBAddClassChange
				definitionString: (self
						definitionOf: aSubclassName
						superclass: aName
						slots: '{ #b . #c }')) gtExecuteWithUndo.
			redefined := self snapshotOf: {aName. aSubclassName}.
			self assert: (Smalltalk at: aSubclassName) slotNames equals: #(#b #c).

			3 timesRepeat: [ aChangeManager undoChange ].
			self assert: (Smalltalk includesKey: aName) not.

			3 timesRepeat: [ aChangeManager redoChange ].
			self assert: (self snapshotOf: {aName. aSubclassName}) equals: redefined.

			redefined ]
]

{ #category : #'examples - undo and redo' }
GtRBAddClassChangeUndoExamples >> redefinitionRestoresLayoutAndClassSideSlots [
	"An old-style definition drops the class-side slots, special slots and the layout.
	The undo restores them"

	<gtExample>
	^ self
		isolatedChangeManagerDuring: [ :aChangeManager |
			| aName aClass before |
			self newEnvironment.
			aName := self classNamed: 'VariableClass'.
			aClass := (Object << aName
					layout: VariableLayout;
					slots: {#a. #b => WeakSlot};
					package: self packageName) install.
			aClass classSide slots: {#one => WeakSlot. #two}.
			before := self snapshotOf: {aName}.

			(GtRBAddClassChange
				definitionString: 'Object subclass: #' , aName
						, ' instanceVariableNames: ''a'' classVariableNames: '''' poolDictionaries: '''' category: '
						, self packageName storeString) gtExecuteWithUndo.
			self assert: (Smalltalk at: aName) classSide slots isEmpty.
			self assert: (Smalltalk at: aName) slotNames equals: #(#a).

			aChangeManager undoChange.
			self assert: (self snapshotOf: {aName}) equals: before.

			aChangeManager redoChange.
			self assert: (Smalltalk at: aName) slotNames equals: #(#a).

			before ]
]

{ #category : #support }
GtRBAddClassChangeUndoExamples >> snapshotOf: someClassNames [
	"Answer the definitions and class-side slots of the classes,
	and whether their superclasses are the current classes with their names"

	^ someClassNames
		collect: [ :eachName | 
			| aClass |
			aClass := Smalltalk at: eachName ifAbsent: [ nil ].
			eachName
				-> (aClass
						ifNil: [ #missing ]
						ifNotNil: [ {aClass isObsolete.
								aClass superclass
									== (Smalltalk at: aClass superclass name ifAbsent: [ nil ]).
								aClass definitionString.
								aClass classSide slots collect: #definitionString as: Array} ]) ]
		as: Array
]

{ #category : #examples }
GtRBAddClassChangeUndoExamples >> traitRefactoringsPreserveTaggedPlacement [
	<gtExample>
	^ self
		isolatedChangeManagerDuring: [ :changeManager | 
			| name target refactoring assertPlacement applyRefactoring |
			self newEnvironment.
			name := self classNamed: 'TraitPlacement'.
			(GtRBAddClassChange
				definitionString: (self
						definitionOf: name
						superclass: 'Object'
						slots: '{#value}') , '; tag: ''Placement-Tag''; classSlots: {#classValue}')
				gtExecuteWithUndo.
			assertPlacement := [ :hasTrait | 
				target := Smalltalk classNamed: name.
				self assert: target packageName equals: self packageName.
				self assert: target packageTagName equals: 'Placement-Tag'.
				self assert: (target instVarNames includes: 'value').
				self assert: (target classSide instVarNames includes: 'classValue').
				self assert: target hasTraitComposition equals: hasTrait ].
			applyRefactoring := [ :aRefactoring | 
				self assert: (aRefactoring model isKindOf: GtRBNamespace).
				aRefactoring primitiveExecute.
				aRefactoring model changes gtExecuteWithUndo ].
			assertPlacement value: false.
			applyRefactoring
				value: (GtRBAddTraitUsageRefactoring traitName: #TAssertable class: target).
			assertPlacement value: true.
			applyRefactoring
				value: (GtRBRemoveTraitUsageRefactoring traitName: #TAssertable class: target).
			assertPlacement value: false.
			changeManager undoChange.
			assertPlacement value: true.
			changeManager undoChange.
			assertPlacement value: false.
			refactoring := GtRBAddTraitUsageToClassByNameRefactoring
					traitName: #TAssertable
					inClassNamed: name.
			applyRefactoring value: refactoring.
			assertPlacement value: true.
			changeManager undoChange.
			assertPlacement value: false.
			refactoring model ]
]

{ #category : #'examples - undo and redo' }
GtRBAddClassChangeUndoExamples >> undoOfNewClassRemovesIt [
	<gtExample>
	^ self
		isolatedChangeManagerDuring: [ 
			| aClassName anUndoChange |
			self newEnvironment.
			aClassName := self classNamed: 'NewClass'.
			anUndoChange := (GtRBAddClassChange
					definitionString: (self definitionOf: aClassName superclass: 'Object' slots: '{ #a }'))
					asUndoOperation.

			self assert: (anUndoChange isKindOf: GtRBRemoveClassChange).
			self assert: anUndoChange changeClassName equals: aClassName.

			anUndoChange ]
]

{ #category : #'examples - undo and redo' }
GtRBAddClassChangeUndoExamples >> undoOfRedefinitionKeepsClassSideSlotsOfTraits [
	"The undo restores the class-side slot of the trait as a slot of the trait, not of the class.
	The class has no class-side slots of its own: then its class side answers the slots of the trait
	among its #slots, which the undo definition must not list"

	<gtExample>
	^ self
		isolatedChangeManagerDuring: [ :aChangeManager |
			| aTraitName aName before |
			self newEnvironment.
			aTraitName := self classNamed: 'TWithClassSideSlot'.
			aName := self classNamed: 'UsesTraitWithClassSideSlot'.
			(Trait << aTraitName
				classSlots: {#traitClassSideSlot};
				package: self packageName) install.
			(Object << aName
				traits: aTraitName asClass;
				slots: {#a};
				package: self packageName) install.
			before := self classSideSlotDefinersOf: aName.
			self
				assert: before
				equals: {#traitClassSideSlot -> (aTraitName , ' classTrait') asString}.

			(GtRBAddClassChange
				definitionString: 'Object << #' , aName , '
	traits: {' , aTraitName , '};
	slots: { #a . #b };
	package: ' , self packageName storeString) gtExecuteWithUndo.
			self assert: aName asClass slotNames equals: #(#a #b).

			aChangeManager undoChange.
			self assert: aName asClass slotNames equals: #(#a).
			self assert: (self classSideSlotDefinersOf: aName) equals: before.
			self assert: aName asClass classSide localSlots isEmpty.

			aChangeManager redoChange.
			self assert: aName asClass slotNames equals: #(#a #b).
			self assert: (self classSideSlotDefinersOf: aName) equals: before.

			before ]
]

{ #category : #'examples - undo and redo' }
GtRBAddClassChangeUndoExamples >> undoOfRedefinitionKeepsNoClass [
	"The undo of a redefinition restores the definition from a string that includes the class-side slots,
	so it keeps neither the class nor its superclass as objects"

	<gtExample>
	^ self
		isolatedChangeManagerDuring: [
			| aClass anUndoChange |
			self newEnvironment.
			aClass := environment anyDummyRootClass realClass.
			aClass classSide slots: {#aClassSideSlot}.
			anUndoChange := (GtRBAddClassChange
					definitionString: (self
							definitionOf: aClass name
							superclass: 'Object'
							slots: '{}')) asUndoOperation.

			self
				assert: (anUndoChange gtAllChanges collect: #class) asArray
				equals: {GtRBAddClassChange}.
			self
				assert: (anUndoChange gtAllChanges first definitionString
						includesSubstring: 'classSlots: {#aClassSideSlot}').
			anUndoChange gtAllChanges
				do: [ :eachChange |
					eachChange class allInstVarNames
						do: [ :eachName |
							| aValue |
							aValue := eachChange instVarNamed: eachName.
							self assert: aValue isBehavior not.
							self assert: (aValue isKindOf: ShiftClassBuilder) not ] ].

			anUndoChange ]
]
