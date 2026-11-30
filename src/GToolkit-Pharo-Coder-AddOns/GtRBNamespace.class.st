Class {
	#name : #GtRBNamespace,
	#superclass : #RBNamespace,
	#category : #'GToolkit-Pharo-Coder-AddOns-Refactoring - Base'
}

{ #category : #packages }
GtRBNamespace >> addPackageNamed: aSymbol [
	| change |
	change := super addPackageNamed: aSymbol.
	(newPackages at: aSymbol)
		ifNil: [ newPackages
				at: aSymbol
				put: (self rbPackageClass existingNamed: aSymbol model: self) ].
	^ change
]

{ #category : #accessing }
GtRBNamespace >> allImplementorsOfIncludingTraits: aSelector [
	| implementers |
	implementers := Set new.
	self newClasses
		do: [ :each | 
			each
				do: [ :cls | (cls directlyDefinesMethod: aSelector) ifTrue: [ implementers add: cls ] ] ].
	self changedClasses
		do: [ :each | 
			each
				do: [ :cls | (cls directlyDefinesMethod: aSelector) ifTrue: [ implementers add: cls ] ] ].
	(GtPharoIndex current implementersOf: aSelector)
		do: [ :each | 
			| cls |
			((environment includesMethod: each)
				and: [ each isFromTrait not
						and: [ (self hasRemoved: each methodClass instanceSide name) not ] ])
				ifTrue: [ each methodClass isTrait
						ifTrue: [ each methodClass users
								do: [ :user | (self classFor: user) ifNotNil: [ :c | implementers add: c ] ] ].
					cls := self classNamed: each methodClass name.
					(cls directlyDefinesMethod: aSelector) ifTrue: [ implementers add: cls ] ] ].
	^ implementers
]

{ #category : #accessing }
GtRBNamespace >> allMethodsWithPragma: aSymbol [
	| methods |
	methods := IdentitySet new.
	self allMethodsWithPragma: aSymbol do: [ :each | methods add: each ].
	^ methods
]

{ #category : #accessing }
GtRBNamespace >> allMethodsWithPragma: aSymbol do: aBlock [
	self
		allReferencesTo: aSymbol
		do: [ :each | each ast pragmaNamed: aSymbol ifPresent: [ :pragma | aBlock value: each ] ]
]

{ #category : #accessing }
GtRBNamespace >> allReferencesToClass: aRBClass do: aBlock [
	| refs |
	refs := OrderedCollection new.
	self newClasses
		do: [ :each | each do: [ :cls | (cls whichSelectorsReferToClass: aRBClass) 
			do: [ :aSelector | 
				refs add: (cls methodFor: aSelector)] ] ].
				
	self changedClasses
		do: [ :each | 
			each
				do: [ :cls | 
					cls newMethods
						do: [ :method | (method refersToClassNamed: aRBClass name) ifTrue: [ refs add: method ] ] ] ].
						
	(GtPharoIndex current globalVariableReferencesTo: aRBClass)
		do: [ :each | 
			| name cls |
			name := each methodClass instanceSide name.
			((self newClasses includesKey: name)
				or: [ (environment includesMethod: each) not
						or: [ cls := self classNamed: each methodClass name.
							(cls hasRemoved: each selector)
								or: [ cls newMethods includesKey: each selector ] ] ])
				ifFalse: [ refs add: (cls methodFor: each selector) ] ].
	refs do: aBlock
]

{ #category : #accessing }
GtRBNamespace >> defineClass: aStringOrBlock [
	^  aStringOrBlock isString
				ifTrue: [ self defineClassWithDefinition: aStringOrBlock ]
				ifFalse: [ super defineClass: aStringOrBlock ] 
]

{ #category : #accessing }
GtRBNamespace >> defineClass: aString withComment: aCommentString [
	| change newClass |
	change := self defineClass: aString.
	newClass := self classNamed: change changeClassName.
	aCommentString ifNotNil: [ newClass comment: aCommentString ].
	^ change
]

{ #category : #accessing }
GtRBNamespace >> defineClassWithDefinition: aString [
	"Mostly copied from superclass' defineClass:, but handles strings instead of blocks"

	| change newClass newClassName |
	change := GtRBAddClassChange definitionString: aString.
	changes addChange: change.
	newClassName := change changeClassName.
	newClass := self classNamed: newClassName.
	newClass
		ifNil: [ | newMetaclass |
			self unmarkAsRemoved: newClassName.
			newClass := self rbClassClass named: newClassName.
			newMetaclass := self rbMetaclassClass named: newClassName.
			newClass model: self.
			newMetaclass model: self.
			newClasses at: newClassName put: (Array with: newClass with: newMetaclass) ].
	newClass superclass: (self classNamed: change superclassName).
	newClass superclass
		ifNil: [ self rootClasses add: newClass.
			newClass classSide superclass: (self classFor: Object class superclass) ]
		ifNotNil: [ newClass classSide superclass: newClass superclass classSide ].
	newClass instanceVariableNames: (change instanceVariableNames ifNil: [ #() ]).
	newClass classVariableNames: (change classVariableNames ifNil: [ #() ]).
	newClass poolDictionaryNames: (change sharedPoolNames ifNil: [ #() ]).
	change hasClassSlots
		ifTrue: [ newClass classSide
				instanceVariableNames: (change classInstanceVariableNames ifNil: [ #() ]) ].
	change comment ifNotNil: [ :comment | newClass comment: comment ].
	newClass packageName: change package.
	newClass tagName: change tag.
	^ change
]

{ #category : #'accessing - classes' }
GtRBNamespace >> packageNamed: aSymbol [
	aSymbol ifNil: [ ^ nil ].
	(self hasPackageRemoved: aSymbol) ifTrue: [ ^ nil ].
	(newPackages includesKey: aSymbol) ifTrue: [ ^ newPackages at: aSymbol ].
	(changedPackages includesKey: aSymbol)
		ifTrue: [ ^ (changedPackages at: aSymbol) first ].
	(self class packageOrganizer hasPackage: aSymbol) ifFalse: [ ^ nil ].
	^ (self createNewPackageFor: aSymbol) first
]

{ #category : #changes }
GtRBNamespace >> performChange: aCompositeRefactoryChange around: aBlock [
	| oldChanges |
	changes addChange: aCompositeRefactoryChange.
	oldChanges := changes.
	changes := aCompositeRefactoryChange.
	aBlock ensure: [ changes := oldChanges ].
	^ aCompositeRefactoryChange
]

{ #category : #accessing }
GtRBNamespace >> privateImplementorsOf: aSelector [
	| implementers |
	implementers := Set new.
	self newClasses
		do: [ :each | 
			each
				do: [ :cls | (cls gtDirectlyDefinesMethod: aSelector) ifTrue: [ implementers add: cls ] ] ].
	self changedClasses
		do: [ :each | 
			each
				do: [ :cls | (cls gtDirectlyDefinesMethod: aSelector) ifTrue: [ implementers add: cls ] ] ].
	(GtPharoIndex current implementersOf: aSelector)
		do: [ :each | 
			((environment includesMethod: each)
				and: [ each isFromTrait not
						and: [ (self hasRemoved: each methodClass instanceSide name) not ] ])
				ifTrue: [ (self classNamed: each methodClass name)
						ifNotNil: [ :cls | (cls directlyDefinesMethod: aSelector) ifTrue: [ implementers add: cls ] ] ] ].
	^ implementers
]

{ #category : #accessing }
GtRBNamespace >> privateReferencesTo: aSelector [
	| refs |
	aSelector isSymbol ifFalse: [ ^ super privateReferencesTo: aSelector ].
	refs := OrderedCollection new.
	self newClasses
		do: [ :each | 
			each
				do: [ :cls | 
					(cls whichSelectorsReferToSymbol: aSelector)
						do: [ :sel | refs add: (cls methodFor: sel) ] ] ].
	self changedClasses
		do: [ :each | 
			each
				do: [ :cls | 
					cls newMethods
						do: [ :method | (method refersToSymbol: aSelector) ifTrue: [ refs add: method ] ] ] ].
	(GtPharoIndex current sendersOf: aSelector)
		do: [ :each | 
			| name cls |
			name := each methodClass instanceSide name.
			((self newClasses includesKey: name)
				or: [ (environment includesMethod: each) not
						or: [ cls := self classNamed: each methodClass name.
							cls isNil
								or: [ (cls hasRemoved: each selector)
										or: [ cls newMethods includesKey: each selector ] ] ] ])
				ifFalse: [ refs add: (cls methodFor: each selector) ] ].
	^ refs
]

{ #category : #changes }
GtRBNamespace >> removeClassNamed: aSymbol [
	"Like the superclass, but the undo of a GtRBRemoveClassChange keeps no reference to the removed class"

	(self classNamed: aSymbol) subclasses
		do: [ :each | self removeClassNamed: each name ].
	removedClasses
		add: aSymbol;
		add: aSymbol , ' class'.
	newClasses removeKey: aSymbol ifAbsent: [  ].
	changedClasses removeKey: aSymbol ifAbsent: [  ].
	self flushCaches.
	^ changes addChange: (GtRBRemoveClassChange removeClassName: aSymbol)
]

{ #category : #changes }
GtRBNamespace >> reparentClasses: aRBClassCollection to: newClass [
	| superClass |
	superClass := self classFor: newClass.
	aRBClassCollection
		do: [ :each | 
			each superclass: superClass.
			each classSide superclass: (superClass ifNotNil: [ superClass classSide ]).
			changes
				addChange: (GtRBChangeSuperclassChange
						change: each name
						toBeUnder: (newClass ifNil: [ nil ] ifNotNil: [ newClass name ])) ]
]

{ #category : #accessing }
GtRBNamespace >> selectorsWithKeyword: aString [
	| selectors |
	selectors := Set
			withAll: ((GtPharoIndex current asyncSelectorsForWord: aString)
					select: [ :each | each keywords includes: aString ]) toArray wait.
	changedClasses
		do: [ :each | 
			each
				do: [ :cls | 
					cls newMethods
						do: [ :method | 
							(method selector keywords includes: aString)
								ifTrue: [ selectors add: method selector ] ] ] ].
	^ selectors
]
