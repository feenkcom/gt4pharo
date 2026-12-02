"
I organize class definitions by dragging them from a source package to a destination package or tag. My destination filter is independent of the source selection.
"
Class {
	#name : #GtClassOrganizerElement,
	#superclass : #BrHorizontalPane,
	#instVars : [
		'sourcePackage',
		'packages',
		'filterField',
		'destinationTree',
		'sourceSelector',
		'classList'
	],
	#category : #'GToolkit-ClassOrganizer-UI'
}

{ #category : #opening }
GtClassOrganizerElement class >> open [
	| space |
	space := BlSpace new
			title: 'Class organizer';
			extent: 900 @ 560.
	space root addChild: self new.
	space show.
	^ space
]

{ #category : #'private - building' }
GtClassOrganizerElement >> dragItemsForRow: aRow [
	| grabbedClass classes preview |
	grabbedClass := aRow constraints infinite holder rowValue.
	classes := classList selectedItems.
	(classes identityIncludes: grabbedClass) ifFalse: [ classes := {grabbedClass} ].
	preview := self newClassDragPreviewFor: grabbedClass.
	classes size > 1
		ifTrue: [ preview text: ('{1} classes' format: {classes size}) ].
	^ classes
		collect: [ :each | 
			BlDragItem new
				sourceElement: aRow;
				domainObject: each;
				stencil: [ each == grabbedClass
						ifTrue: [ preview ]
						ifFalse: [ BlElement new size: 0 @ 0 ] ] ]
]

{ #category : #'private - building' }
GtClassOrganizerElement >> heading: aString [
	^ BrLabel new
		aptitude: BrGlamorousLabelAptitude new bold;
		text: aString
]

{ #category : #'private - accessing' }
GtClassOrganizerElement >> indexOfListedClass: aClass [
	classList viewModel groups loadedGroups
		do: [ :loadedGroup | 
			| index |
			index := loadedGroup group itemsProvider currentItems identityIndexOf: aClass.
			index > 0 ifTrue: [ ^ loadedGroup headerIndex + index ] ].
	^ 0
]

{ #category : #initialization }
GtClassOrganizerElement >> initialize [
	super initialize.
	self
		matchParent;
		background: self theme default contentBackground;
		padding: (BlInsets all: 8);
		cellSpacing: 12.
	packages := #().
	filterField := self newFilterField.
	destinationTree := GtClassOrganizerDestinationTreeElement new.
	sourceSelector := self newSourceSelector.
	classList := self newClassList.
	self
		addChild: (BrVerticalPane new
				matchParent;
				cellSpacing: 6;
				addAptitude: BrGlamorousWithHorizontalResizerAptitude;
				addChild: (self heading: 'Destination packages');
				addChild: filterField;
				addChild: destinationTree).
	self
		addChild: (BrVerticalPane new
				matchParent;
				cellSpacing: 6;
				addChild: (self heading: 'Source package');
				addChild: sourceSelector;
				addChild: classList)
]

{ #category : #'private - building' }
GtClassOrganizerElement >> newClassDragPreviewFor: aClass [
	^ BrLabel new
		id: #classDragPreview;
		aptitude: (BrGlamorousLabelAptitude new padding: (BlInsets all: 5)) + BrShadowAptitude;
		beSmallSize;
		opacity: 0.85;
		margin: (BlInsets all: 5);
		background: self theme default contentBackground;
		geometry: (BlRoundedRectangleGeometry cornerRadius: 5);
		fitContent;
		text: aClass name
]

{ #category : #'private - building' }
GtClassOrganizerElement >> newClassGroupFor: aTag [
	^ BrGroup new
		domainObject: aTag;
		items: (aTag classes asArray sorted: #name ascending);
		itemStencil: [ self newClassRow ];
		itemDataBinder: [ :label :aClass | label text: aClass name ]
]

{ #category : #'private - building' }
GtClassOrganizerElement >> newClassList [
	^ BrGroupedList multiSelection
		headerElementStencil: [ BrLabel new
				aptitude: (BrGlamorousLabelAptitude new
						bold;
						foreground: self theme label metadataTextForeground);
				beSmallSize;
				margin: (BlInsets top: 6 left: 4) ];
		headerDataBinder: [ :label :group | label text: group domainObject name ];
		groups: #()
]

{ #category : #'private - building' }
GtClassOrganizerElement >> newClassRow [
	^ BrLabel new
		aptitude: BrGlamorousListLabelAptitude + BrGlamorousListItemAptitude;
		beSmallSize;
		hMatchParent;
		vFitContent;
		margin: (BlInsets left: 12 right: 4);
		when: BlDragStartEvent do: [ :event | self onClassDragStart: event ]
]

{ #category : #'private - building' }
GtClassOrganizerElement >> newFilterField [
	| field |
	field := BrEditor new
			id: #destinationFilter;
			aptitude: BrGlamorousRegularEditorAptitude + BrGlamorousInputFieldSpacingAptitude;
			hMatchParent;
			vFitContent;
			border: (BlBorder paint: self theme editor borderColor width: 1);
			geometry: (BlRoundedRectangleGeometry cornerRadius: 3);
			beMode: BrTextEditorEditableSingleLineMode new;
			inputFilter: BrTextEditorNoLineBreakInputFilter new;
			text: ('' asRopedText
					attribute: (BrGhostTextAttribute
							for: ('Filter packages…' asRopedText
									foreground: self theme label metadataTextForeground))).
	field editor when: BrTextEditorModifiedEvent do: [ self refreshDestinations ].
	^ field
]

{ #category : #'private - building' }
GtClassOrganizerElement >> newSourceSelector [
	^ GtSpotterDropdownButtonStencil new
		id: #sourcePackageSelector;
		label: 'Select package';
		icon: BrGlamorousVectorIcons search;
		tooltip: 'Choose the source package';
		valuable: [ packages ];
		objectActOn: [ :event :package | 
			package isPharoPackageModel
				ifTrue: [ event beActed.
					self sourcePackage: package ] ];
		asElement
]

{ #category : #'hooks - children' }
GtClassOrganizerElement >> onAddedToSceneGraph [
	super onAddedToSceneGraph.
	SystemAnnouncer uniqueInstance weak
		when: PackageAnnouncement
			send: #onPackagesChanged
			to: self;
		when: PackageTagAnnouncement
			send: #onTagsChanged:
			to: self;
		when: ClassRepackaged
			send: #onClassChanged:
			to: self;
		when: ClassAdded
			send: #onClassChanged:
			to: self;
		when: ClassRemoved
			send: #onClassChanged:
			to: self;
		when: ClassRenamed
			send: #onClassChanged:
			to: self.
	self refreshPackages
]

{ #category : #'private - updating' }
GtClassOrganizerElement >> onClassChanged: anAnnouncement [
	self
		inUIProcessDo: [ ((anAnnouncement packagesAffected includes: sourcePackage)
				or: [ (self indexOfListedClass: anAnnouncement classAffected) > 0 ])
				ifTrue: [ self refreshClasses ] ]
]

{ #category : #'event handling' }
GtClassOrganizerElement >> onClassDragStart: anEvent [
	| row delegate |
	row := anEvent currentTarget.
	delegate := BlDragDelegate new
			items: (self dragItemsForRow: row);
			offset: 0 @ 0.
	anEvent consumed: true.
	row space
		dispatchEvent: (BlSpaceDragLiftEvent new
				dragDelegate: delegate;
				position: anEvent position)
]

{ #category : #'private - updating' }
GtClassOrganizerElement >> onPackagesChanged [
	self inUIProcessDo: [ self refreshPackages ]
]

{ #category : #'hooks - children' }
GtClassOrganizerElement >> onRemovedFromSceneGraph [
	SystemAnnouncer uniqueInstance unsubscribe: self.
	super onRemovedFromSceneGraph
]

{ #category : #'private - updating' }
GtClassOrganizerElement >> onTagsChanged: anAnnouncement [
	self
		inUIProcessDo: [ self refreshDestinations.
			sourcePackage == anAnnouncement package ifTrue: [ self refreshClasses ] ]
]

{ #category : #'private - updating' }
GtClassOrganizerElement >> refreshClasses [
	| tags selectedClasses |
	tags := sourcePackage
			ifNil: [ #() ]
			ifNotNil: [ sourcePackage tags asArray sorted: #name ascending ].
	selectedClasses := classList selectedItems asIdentitySet.
	classList
		deselectAll;
		groups: (tags collect: [ :each | self newClassGroupFor: each ]).
	selectedClasses
		ifNotEmpty: [ classList
				selectSeveral: ((1 to: classList maxSelectionIndex)
						select: [ :index | selectedClasses includes: (classList viewModel itemAt: index) ]) ]
]

{ #category : #'private - updating' }
GtClassOrganizerElement >> refreshDestinations [
	| query matches |
	query := filterField text asString trimBoth.
	matches := query isEmpty
			ifTrue: [ packages ]
			ifFalse: [ packages
					select: [ :each | each name includesSubstring: query caseSensitive: false ] ].
	destinationTree packages: matches
]

{ #category : #'private - updating' }
GtClassOrganizerElement >> refreshPackages [
	packages := self packageOrganizer packages asArray sorted: #name ascending.
	self refreshDestinations.
	self
		sourcePackage: ((packages includes: sourcePackage) ifTrue: [ sourcePackage ])
]

{ #category : #accessing }
GtClassOrganizerElement >> sourcePackage [
	^ sourcePackage
]

{ #category : #accessing }
GtClassOrganizerElement >> sourcePackage: aPackage [
	sourcePackage := aPackage.
	sourceSelector
		label: (aPackage ifNil: [ 'Select package' ] ifNotNil: [ aPackage name ]).
	self refreshClasses
]
