Class {
	#name : #GtClassOrganizerExamples,
	#superclass : #Object,
	#category : #'GToolkit-ClassOrganizer-Examples'
}

{ #category : #private }
GtClassOrganizerExamples >> assertClassesOf: aPackage in: aScripter [
	| byTag expected |
	byTag := aPackage definedClasses groupedBy: #packageTag.
	expected := (byTag keys asArray sorted: #name ascending)
			flatCollect: [ :tag | {tag} , ((byTag at: tag) asArray sorted: #name ascending) ].
	aScripter assert
		// BrGroupedList;
		value: [ :list | 
				(1 to: list viewModel entityCount)
					collect: [ :index | list viewModel itemAt: index ] ]
			equals: expected;
		play
]

{ #category : #private }
GtClassOrganizerExamples >> assertTag: aTagName for: aClass in: aScripter [
	aScripter assert
		// BrGroupedList;
		// BrLabel;
		@ [ :label | label constraints infinite holder rowValue == aClass ];
		value: [ :label | label text asString ] equals: aClass name;
		value: [ :label | label constraints infinite holder itemType group domainObject name ]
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
	self assertClassesOf: package in: scripter.
	scripter assert
		id: #destinationFilter;
		value: [ :field | field text asString ] equals: 'bRiCk';
		play.
	^ scripter
]

{ #category : #examples }
GtClassOrganizerExamples >> classesGroupedByTag [
	<gtExample>
	<return: #BlScripter>
	^ self
		withTemporaryClassesDo: [ :scripter :moving :sibling :anchor | 
			scripter assert
				// BrGroupedList;
				value: [ :list | 
						| labels |
						labels := (list query // BrLabel) all asArray
								sorted: [ :label | label bounds inSpace top ] ascending.
						labels collect: [ :label | label text asString ] ]
					equals: {moving packageTag name.
							moving name.
							sibling packageTag name.
							sibling name};
				play.
			scripter mouseMoveOver
				// BrGroupedList;
				// BrLabel;
				@ [ :label | label text asString = moving packageTag name ];
				play.
			scripter mouseDown play.
			scripter mouseMoveOver
				id: #destinationFilter;
				play.
			scripter assert
				onSpaceRoot;
				id: #classDragPreview;
				notExists;
				play.
			scripter mouseUp play.
			scripter ]
]

{ #category : #private }
GtClassOrganizerExamples >> clickClass: aClass modifiers: modifiers in: aScripter [
	aScripter click
		modifiers: modifiers;
		// BrGroupedList;
		// BrLabel;
		@ [ :label | label constraints infinite holder rowValue == aClass ];
		play
]

{ #category : #private }
GtClassOrganizerExamples >> drag: aClass to: aPackageOrTag in: aScripter [
	self mouseDownOnClass: aClass in: aScripter.
	aScripter mouseMoveOver
		// GtCoderPackagesTreeItemElement;
		@ [ :row | row packageOrTag == aPackageOrTag ];
		play.
	aScripter mouseUp play
]

{ #category : #examples }
GtClassOrganizerExamples >> dragOutsideSelection [
	<gtExample>
	<return: #BlScripter>
	^ self
		withTemporaryClassesDo: [ :scripter :moving :sibling :anchor | 
			| source originalTag |
			source := moving package.
			originalTag := moving packageTag.
			scripter do
				block: [ :organizer | organizer sourcePackage: anchor package ];
				play.
			self
				drag: anchor
				to: source
				in: scripter.
			scripter do
				block: [ :organizer | organizer sourcePackage: source ];
				play.
			self
				clickClass: moving
				modifiers: BlKeyModifiers new
				in: scripter.
			self
				clickClass: sibling
				modifiers: BlKeyModifiers shift
				in: scripter.
			scripter assert
				// BrGroupedList;
				value: [ :list | list selectedItems ]
					equals: {moving.
							sibling};
				play.
			self
				drag: anchor
				to: sibling packageTag
				in: scripter.
			self assert: anchor packageTag == sibling packageTag.
			self assert: moving packageTag == originalTag.
			scripter assert
				// BrGroupedList;
				value: [ :list | list selectedItems asSet ]
					equals: {moving.
							sibling} asSet;
				play.
			scripter ]
]

{ #category : #examples }
GtClassOrganizerExamples >> dragPreviewFollowsCursor [
	<gtExample>
	<return: #BlScripter>
	^ self
		withTemporaryClassesDo: [ :scripter :moving :sibling :anchor | 
			self mouseDownOnClass: moving in: scripter.
			{anchor package.
				anchor packageTag}
				do: [ :destination | 
					scripter mouseMoveOver
						// GtCoderPackagesTreeItemElement;
						@ [ :row | row packageOrTag == destination ];
						play.
					scripter assert
						onSpaceRoot;
						id: #classDragPreview;
						value: [ :preview | preview text asString ] equals: moving name;
						satisfies: [ :preview | preview width > 0 and: [ preview height > 0 ] ];
						value: [ :preview | (preview bounds inSpace position - preview margin topLeft) rounded ]
							equals: [ (scripter userData at: #mousePosition) rounded ];
						play ].
			scripter mouseUp play.
			self assert: moving packageTag == anchor packageTag.
			scripter assert
				onSpaceRoot;
				id: #classDragPreview;
				notExists;
				play.
			scripter ]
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
	self assertClassesOf: package in: scripter.
	^ scripter
]

{ #category : #examples }
GtClassOrganizerExamples >> matchingPaneFontSizes [
	<gtExample>
	<return: #BlScripter>
	| scripter destinationSize |
	scripter := self organizerOnCoder.
	destinationSize := (scripter element query // GtCoderPackagesTreeItemElement
			// BlTextElement) anyOne defaultFontSizeAttribute.
	scripter assert
		// BrGroupedList;
		value: [ :list | (list query // BlTextElement) all collect: #defaultFontSizeAttribute as: Set ]
			equals: {destinationSize} asSet;
		play.
	^ scripter
]

{ #category : #private }
GtClassOrganizerExamples >> mouseDownOnClass: aClass in: aScripter [
	aScripter mouseMoveOver
		// BrGroupedList;
		// BrLabel;
		@ [ :label | label constraints infinite holder rowValue == aClass ];
		play.
	aScripter mouseDown play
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
			self
				clickClass: moving
				modifiers: BlKeyModifiers new
				in: scripter.
			self
				drag: moving
				to: anchor packageTag
				in: scripter.
			self assert: moving package == target.
			self assert: moving packageTag == anchor packageTag.
			self assert: scripter element sourcePackage == source.
			self assertClassesOf: source in: scripter.
			scripter assert
				// BrGroupedList;
				satisfies: [ :list | list selectedIndices isEmpty ];
				play.
			self
				drag: sibling
				to: target
				in: scripter.
			self assert: sibling package == target.
			self assert: sibling packageTag isRoot.
			scripter assert
				// BrGroupedList;
				value: [ :list | list viewModel entityCount ] equals: 0;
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
GtClassOrganizerExamples >> moveSelectedClasses [
	<gtExample>
	<return: #BlScripter>
	^ self
		withTemporaryClassesDo: [ :scripter :moving :sibling :anchor | 
			| source selected |
			source := moving package.
			selected := {moving.
					sibling} asSet.
			self
				clickClass: moving
				modifiers: BlKeyModifiers new
				in: scripter.
			self
				clickClass: sibling
				modifiers: BlKeyModifiers primary
				in: scripter.
			scripter assert
				// BrGroupedList;
				value: [ :list | list selectedItems asSet ] equals: selected;
				play.
			self
				drag: moving
				to: sibling packageTag
				in: scripter.
			self assert: moving packageTag == sibling packageTag.
			scripter assert
				// BrGroupedList;
				value: [ :list | list selectedItems asSet ] equals: selected;
				play.
			self mouseDownOnClass: sibling in: scripter.
			scripter mouseMoveOver
				// GtCoderPackagesTreeItemElement;
				@ [ :row | row packageOrTag == anchor packageTag ];
				play.
			scripter assert
				onSpaceRoot;
				value: [ :root | 
						(root query // #classDragPreview) all
							collect: [ :label | label text asString ]
							as: Array ]
					equals: #('2 classes');
				play.
			scripter mouseUp play.
			self
				assert: (selected allSatisfy: [ :each | each packageTag == anchor packageTag ]).
			scripter assert
				// BrGroupedList;
				satisfies: [ :list | list selectedItems isEmpty and: [ list viewModel entityCount isZero ] ];
				play.
			scripter do
				block: [ GtRefactoryChangeManager instance undoChange ];
				play.
			self
				assert: (selected
						allSatisfy: [ :each | each package == source and: [ each packageTag name = 'Ready' ] ]).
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
	self assertClassesOf: package in: scripter.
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
				clickClass: moving
				modifiers: BlKeyModifiers new
				in: scripter.
			self
				drag: moving
				to: sibling packageTag
				in: scripter.
			self assert: moving packageTag == sibling packageTag.
			self assertClassesOf: source in: scripter.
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
			scripter assert
				// BrGroupedList;
				value: [ :list | list selectedItems ] equals: {moving};
				play.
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
