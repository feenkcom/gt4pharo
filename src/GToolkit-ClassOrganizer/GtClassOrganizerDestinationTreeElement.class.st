Class {
	#name : #GtClassOrganizerDestinationTreeElement,
	#superclass : #GtCoderPackagesTreeElement,
	#category : #'GToolkit-ClassOrganizer-UI'
}

{ #category : #'private - enumeration' }
GtClassOrganizerDestinationTreeElement >> childrenForPackageOrTag: aPackageOrTag [
	aPackageOrTag isPharoPackageModel ifFalse: [ ^ #() ].
	^ (aPackageOrTag tags reject: #isRoot) asArray sorted: #name ascending
]

{ #category : #'event handling' }
GtClassOrganizerDestinationTreeElement >> onDropClassesOnPackageOrTag: anEvent [
	anEvent items ifEmpty: [ ^ self ].
	^ super onDropClassesOnPackageOrTag: anEvent
]

{ #category : #accessing }
GtClassOrganizerDestinationTreeElement >> packages: sortedPackages [
	| expanded |
	expanded := (self viewModel root childrenNodes
			select: #isExpanded
			thenCollect: #value) asSet.
	self items: sortedPackages lazy: [ :each | self childrenForPackageOrTag: each ].
	self viewModel root
		childrenNodesDo: [ :node | (expanded includes: node value) ifTrue: [ node expand ] ]
]
