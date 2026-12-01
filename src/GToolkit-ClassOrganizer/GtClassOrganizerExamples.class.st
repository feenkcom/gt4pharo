Class {
	#name : #GtClassOrganizerExamples,
	#superclass : #Object,
	#category : #'GToolkit-ClassOrganizer-Examples'
}

{ #category : #private }
GtClassOrganizerExamples >> assertTag: aTagName for: aClass in: aScripter [
	aScripter assert
		// BrColumnedList;
		// BrLabel;
		@ [ :label | label text asString = aClass name ];
		value: [ :label | label parent children second text asString ]
			equals: aTagName;
		play
]

{ #category : #examples }
GtClassOrganizerExamples >> chooseAnotherSource [
	<gtExample>
	<return: #BlScripter>
	| scripter package |
	scripter := self filterKeepsSource.
	package := GtCoderPackagesTreeElement package.
	scripter click
		id: #sourcePackageSelector;
		play.
	(scripter type: package name asString) play.
	scripter wait
		onSpaceRoot;
		forElementCondition: [ :root | 
				(root query // GtStreamingSpotterCandidateElement) all
					anySatisfy: [ :each | each candidate item == package ] ]
			timeout: 5 seconds;
		play.
	scripter doubleClick
		onSpaceRoot;
		// GtStreamingSpotterCandidateElement;
		@ [ :each | each candidate item == package ];
		play.
	self assert: scripter element sourcePackage == package.
	scripter assert
		// BrColumnedList;
		value: [ :list | list items asArray ]
			equals: [ package definedClasses asArray sorted: #name ascending ];
		play.
	scripter assert
		id: #destinationFilter;
		value: [ :field | field text asString ] equals: 'bRiCk';
		play.
	^ scripter
]

{ #category : #private }
GtClassOrganizerExamples >> drag: aClass to: aPackageOrTag in: aScripter [
	aScripter mouseMoveOver
		// BrColumnedList;
		// BrLabel;
		@ [ :label | label text asString = aClass name ];
		play.
	aScripter mouseDown play.
	aScripter mouseMoveOver
		// GtCoderPackagesTreeItemElement;
		@ [ :row | row packageOrTag == aPackageOrTag ];
		play.
	aScripter mouseUp play
]

{ #category : #examples }
GtClassOrganizerExamples >> dropOnCurrentLocation [
	<gtExample>
	<return: #BlScripter>
	^ self
		withTemporaryClassesDo: [ :scripter :moving :sibling :anchor | 
			| tag |
			tag := moving packageTag.
			self
				drag: moving
				to: tag
				in: scripter.
			self assert: moving packageTag == tag.
			self assert: GtRefactoryChangeManager instance hasUndoableOperations not.
			self
				drag: moving
				to: moving package
				in: scripter.
			self assert: moving packageTag isRoot.
			self
				drag: moving
				to: moving package
				in: scripter.
			scripter assert
				// GtCoderPackagesTreeItemElement;
				@ [ :each | each packageOrTag == tag ];
				notExists;
				play.
			scripter do
				block: [ GtRefactoryChangeManager instance undoChange ];
				play.
			self assert: moving package == tag package.
			self assert: moving packageTag name = tag name.
			self assert: GtRefactoryChangeManager instance hasUndoableOperations not.
			self
				assertTag: 'Incoming'
				for: moving
				in: scripter.
			scripter ]
]

{ #category : #examples }
GtClassOrganizerExamples >> filterKeepsSource [
	<gtExample>
	<return: #BlScripter>
	| scripter package |
	scripter := self organizerOnCoder.
	package := scripter element sourcePackage.
	scripter click
		id: #destinationFilter;
		play.
	(scripter type: 'bRiCk') play.
	scripter assert
		// GtClassOrganizerDestinationTreeElement;
		value: [ :tree | tree viewModel root childrenValues asArray ]
			equals: [ (self packageOrganizer packages
					select: [ :each | each name includesSubstring: 'brick' caseSensitive: false ])
					asArray sorted: #name ascending ];
		play.
	self assert: scripter element sourcePackage == package.
	scripter assert
		// BrColumnedList;
		value: [ :list | list items asArray ]
			equals: [ package definedClasses asArray sorted: #name ascending ];
		play.
	^ scripter
]

{ #category : #examples }
GtClassOrganizerExamples >> moveAcrossPackages [
	<gtExample>
	<return: #BlScripter>
	^ self
		withTemporaryClassesDo: [ :scripter :moving :sibling :anchor | 
			| source target |
			source := moving package.
			target := anchor package.
			scripter click
				// BrColumnedList;
				// BrLabel;
				@ [ :label | label text asString = moving name ];
				play.
			self
				drag: moving
				to: anchor packageTag
				in: scripter.
			self assert: moving package == target.
			self assert: moving packageTag == anchor packageTag.
			self assert: scripter element sourcePackage == source.
			scripter assert
				// BrColumnedList;
				value: [ :list | list items asArray ] equals: [ {sibling} ];
				play.
			scripter assert
				// BrColumnedList;
				satisfies: [ :list | list selectedIndices isEmpty ];
				play.
			self
				drag: sibling
				to: target
				in: scripter.
			self assert: sibling package == target.
			self assert: sibling packageTag isRoot.
			scripter assert
				// BrColumnedList;
				satisfies: [ :list | list items isEmpty ];
				play.
			scripter do
				block: [ :element | element sourcePackage: target ];
				play.
			self
				assertTag: 'Ready'
				for: moving
				in: scripter.
			self
				assertTag: 'Uncategorized'
				for: sibling
				in: scripter.
			scripter ]
]

{ #category : #examples }
GtClassOrganizerExamples >> organizerOnCoder [
	<gtExample>
	<return: #BlScripter>
	| package scripter |
	package := self packageOrganizer packageNamed: 'GToolkit-Pharo-Coder-UI'.
	scripter := BlScripter new
			element: (GtClassOrganizerElement new sourcePackage: package).
	scripter assert
		// BrColumnedList;
		value: [ :list | list items asArray ]
			equals: [ package definedClasses asArray sorted: #name ascending ];
		play.
	^ scripter
]

{ #category : #examples }
GtClassOrganizerExamples >> organizerPackage [
	<gtExample>
	<return: #Package>
	| package |
	package := self packageOrganizer packageNamed: 'GToolkit-ClassOrganizer'.
	self assert: (package includesClass: GtClassOrganizerElement).
	self assert: (package includesClass: GtClassOrganizerDestinationTreeElement).
	self assert: (package includesClass: self class).
	self assert: (Package >> #gtClassOrganizerFor:) package == package.
	^ package
]

{ #category : #examples }
GtClassOrganizerExamples >> retagWithinSource [
	<gtExample>
	<return: #BlScripter>
	^ self
		withTemporaryClassesDo: [ :scripter :moving :sibling :anchor | 
			| source |
			source := moving package.
			self
				drag: moving
				to: sibling packageTag
				in: scripter.
			self assert: moving packageTag == sibling packageTag.
			self
				assertTag: 'Ready'
				for: moving
				in: scripter.
			self
				drag: moving
				to: source
				in: scripter.
			self assert: moving package == source.
			self assert: moving packageTag isRoot.
			self
				assertTag: 'Uncategorized'
				for: moving
				in: scripter.
			scripter assert
				// GtClassOrganizerDestinationTreeElement;
				satisfies: [ :tree | tree viewModel root childrenNodes allSatisfy: #isExpanded ];
				play.
			scripter ]
]

{ #category : #private }
GtClassOrganizerExamples >> withTemporaryClassesDo: aBlock [
	^ GtRefactoryChangeManager
		isolatedInstanceDuring: [ | factory prefix moving sibling anchor scripter |
			factory := ClassFactoryForTestCase new.
			prefix := 'GtOrganizer' , UUID new asString36.
			[ moving := factory
					make: [ :builder | 
						builder
							package: prefix , '-Source';
							tag: 'Incoming' ].
			sibling := factory
					make: [ :builder | 
						builder
							package: moving package name;
							tag: 'Ready' ].
			anchor := factory
					make: [ :builder | 
						builder
							package: prefix , '-Target';
							tag: 'Ready' ].
			scripter := BlScripter new
					element: (GtClassOrganizerElement new sourcePackage: moving package).
			scripter click
				id: #destinationFilter;
				play.
			(scripter type: prefix) play.
			scripter do
				// GtClassOrganizerDestinationTreeElement;
				block: [ :tree | tree expandAll ];
				play.
			aBlock
				value: scripter
				value: moving
				value: sibling
				value: anchor ] ensure: [ factory cleanUp ] ]
]
