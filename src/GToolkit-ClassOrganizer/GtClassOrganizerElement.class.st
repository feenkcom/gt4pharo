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
GtClassOrganizerElement >> heading: aString [
	^ BrLabel new
		aptitude: BrGlamorousLabelAptitude new bold;
		text: aString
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
GtClassOrganizerElement >> newClassList [
	| list |
	list := BrColumnedList new matchParent.
	list
		rowStencil: ([ self newClassRow ] asStencilBuilder: BrListItemElementStencilBuilder).
	list column
		title: 'Class';
		weight: 2;
		cellStencil: [ BrColumnCellLabelStencil new asElement ];
		dataBinder: [ :label :each | label text: each name ].
	list column
		title: 'Tag';
		weight: 1;
		cellStencil: [ BrColumnCellLabelStencil new asElement ];
		dataBinder: [ :label :each | 
			| tag |
			tag := each packageTag.
			label text: (tag isRoot ifTrue: [ 'Uncategorized' ] ifFalse: [ tag name ]) ].
	list withHeaders.
	^ list
]

{ #category : #'private - building' }
GtClassOrganizerElement >> newClassRow [
	^ (BrGlamorousColumnedListSelectableRowElementStencilBuilder new
		cellSpacing: BrColumn defaultCellSpacing;
		asElement)
		addEventHandler: (BlDragHandler new
				liftItem: [ :row | 
					BlDragItem new
						sourceElement: row;
						domainObject: row constraints infinite holder rowValue;
						stencil: [ :item | (BrColumnCellLabelStencil new text: item domainObject name) asElement ] ])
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
				or: [ classList items includes: anAnnouncement classAffected ])
				ifTrue: [ self refreshClasses ] ]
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
	| classes selectedIndex |
	classes := sourcePackage
			ifNil: [ #() ]
			ifNotNil: [ sourcePackage definedClasses asArray sorted: #name ascending ].
	selectedIndex := 0.
	classList
		selectedItemDo: [ :selected | selectedIndex := classes identityIndexOf: selected ].
	classList
		deselectAll;
		items: classes.
	selectedIndex > 0 ifTrue: [ classList selectOne: selectedIndex ]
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
