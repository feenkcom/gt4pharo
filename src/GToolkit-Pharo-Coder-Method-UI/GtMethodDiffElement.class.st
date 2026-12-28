Class {
	#name : #GtMethodDiffElement,
	#superclass : #GtDiffElement,
	#category : #'GToolkit-Pharo-Coder-Method-UI-Coder - Diff'
}

{ #category : #'instance creation' }
GtMethodDiffElement class >> coderForClass: aBehavior source: aString selfSendSource: aSourceLookup [
	| coder |
	coder := GtPharoMethodCoder forClass: aBehavior source: aString.
	aSourceLookup ifNil: [ ^ coder ].
	coder
		attributeNamed: #selfSendExpanderProvider
		put: [ :aSelector :liveExpander :embeddedIdFor | 
			| source attribute |
			source := aSourceLookup value: aSelector.
			source
				ifNil: [ liveExpander value ]
				ifNotNil: [ source
						ifNotEmpty: [ attribute := BrGlamorousTriangleExpanderTextAttributeV2 new.
							attribute
								stencil: [ self
										historicalMethodPaneFor: (self
												coderForClass: aBehavior
												source: source
												selfSendSource: aSourceLookup)
										selector: aSelector
										behavior: aBehavior
										embeddedId: (embeddedIdFor value: attribute id) ].
							attribute ] ] ].
	^ coder
]

{ #category : #'instance creation' }
GtMethodDiffElement class >> forClass: aBehavior from: beforeSource to: afterSource [
	^ self
		onBeforeCoder: (GtPharoMethodCoder forClass: aBehavior source: beforeSource)
		afterCoder: (GtPharoMethodCoder forClass: aBehavior source: afterSource)
]

{ #category : #'instance creation' }
GtMethodDiffElement class >> forClass: aBehavior from: beforeSource to: afterSource using: aSplitter [
	^ self
		onBeforeCoder: (GtPharoMethodCoder forClass: aBehavior source: beforeSource)
		afterCoder: (GtPharoMethodCoder forClass: aBehavior source: afterSource)
		using: aSplitter
]

{ #category : #private }
GtMethodDiffElement class >> historicalMethodPaneFor: aCoder selector: aSelector behavior: aBehavior embeddedId: anEmbeddedId [
	| canSave viewModel coderElement editor |
	canSave := aBehavior notNil and: [ aBehavior isObsolete not ].
	viewModel := canSave
			ifTrue: [ (aBehavior compiledMethodAt: aSelector ifAbsent: [ nil ])
					ifNotNil: [ :method | 
						aCoder
							selector: aSelector;
							protocol: method protocolName ].
				aCoder asCoderViewModel
					contextualBehavior: aBehavior;
					yourself ]
			ifFalse: [ GtMethodDiffHistoricalCoderViewModel new coder: aCoder ].
	coderElement := GtExpandableMethodCoderElement
			embeddedElementFor: viewModel
			id: anEmbeddedId.
	editor := (coderElement query // GtSourceCoderEditorInnerId) anyOne.
	canSave
		ifTrue: [ editor isReadOnly ifTrue: [ editor beMode: BrTextEditorEditableCodeMode new ] ]
		ifFalse: [ editor beReadOnlyWithSelection ].
	^ coderElement
]

{ #category : #private }
GtMethodDiffElement class >> inImageMethodForCoder: aCoder [
	| behavior |
	(aCoder isKindOf: GtPharoMethodCoder) ifFalse: [ ^ nil ].
	behavior := aCoder methodBehavior
			realBehaviorDo: [ :aBehavior | aBehavior ]
			ifAbsent: [ ^ nil ].
	behavior isObsolete ifTrue: [ ^ nil ].
	^ behavior compiledMethodAt: aCoder currentSelector ifAbsent: [ nil ]
]

{ #category : #private }
GtMethodDiffElement class >> isInImageSource: aString forCoder: aCoder [
	| compiledMethod imageSource |
	compiledMethod := self inImageMethodForCoder: aCoder.
	compiledMethod ifNil: [ ^ false ].
	imageSource := compiledMethod sourceCode.
	^ aString = imageSource
		or: [ (self sourceWithoutProtocolHeader: aString) = imageSource ]
]

{ #category : #'instance creation' }
GtMethodDiffElement class >> onBeforeCoder: aBeforeCoder afterCoder: anAfterCoder [
	^ self
		onBeforeCoder: aBeforeCoder
		afterCoder: anAfterCoder
		using: GtCharacterGroupDiffSplitter words includeWhitespace
]

{ #category : #'instance creation' }
GtMethodDiffElement class >> onBeforeCoder: aBeforeCoder afterCoder: anAfterCoder using: aSplitter [
	| beforeViewModel afterViewModel beforeText afterText change |
	beforeViewModel := self viewModelFor: aBeforeCoder.
	afterViewModel := self viewModelFor: anAfterCoder.
	beforeText := self styledTextFor: beforeViewModel.
	afterText := self styledTextFor: afterViewModel.
	change := GtDiffBuilder
			computeDifferencesFrom: beforeText asString
			to: afterText asString
			aligningLinesUsing: aSplitter.
	^ (self onChange: change)
		leftStyler: (GtFromTextStyler new sourceText: beforeText);
		rightStyler: (GtFromTextStyler new sourceText: afterText);
		beforeViewModel: beforeViewModel afterViewModel: afterViewModel;
		yourself
]

{ #category : #private }
GtMethodDiffElement class >> sourceWithoutProtocolHeader: source [
	(source beginsWith: '"protocol: ') ifFalse: [ ^ source ].
	source
		lineIndicesDo: [ :start :last :end | 
			^ (last < end and: [ (source at: last) = $" ])
				ifTrue: [ source allButFirst: end ]
				ifFalse: [ source ] ].
	^ source
]

{ #category : #private }
GtMethodDiffElement class >> styledTextFor: aViewModel [
	| sourceText |
	sourceText := aViewModel sourceText.
	sourceText isEmpty ifTrue: [ ^ sourceText ].
	^ aViewModel compositeStyler style: sourceText
]

{ #category : #private }
GtMethodDiffElement class >> viewModelFor: aCoder [
	| viewModel sourceText addOns |
	(self inImageMethodForCoder: aCoder)
		ifNotNil: [ :method | aCoder selector ifNil: [ aCoder selector: method selector ] ].
	viewModel := aCoder asCoderViewModel.
	sourceText := viewModel sourceText.
	viewModel
		allowsFixItActions: (sourceText isNotEmpty
				and: [ self isInImageSource: sourceText asString forCoder: aCoder ]).
	sourceText isEmpty ifTrue: [ ^ viewModel ].
	addOns := viewModel addOns wait.
	viewModel
		stylers: addOns stylers;
		shortcuts: (addOns shortcuts
				select: [ :shortcut | 
					(shortcut respondsTo: #isSafeForReadOnlyEditor)
						and: [ shortcut isSafeForReadOnlyEditor ] ]).
	^ viewModel
]

{ #category : #converting }
GtMethodDiffElement >> asScrollableDiffFromLabel: beforeLabel toLabel: afterLabel [
	self
		aptitude: GtDiffFlatAptitude;
		vFitContentLimited;
		fromLabel: beforeLabel;
		toLabel: afterLabel;
		moveButtonsToBottom.
	^ (BrVerticalPane new
		hMatchParent;
		vFitContentLimited;
		addChild: self) asScrollableElement
]

{ #category : #private }
GtMethodDiffElement >> beforeViewModel: aBeforeViewModel afterViewModel: anAfterViewModel [
	leftElement coderViewModel: aBeforeViewModel.
	rightElement coderViewModel: anAfterViewModel.
	{aBeforeViewModel coderModel.
		anAfterViewModel coderModel} asIdentitySet
		do: [ :coder | 
			coder announcer weak
				when: GtCoderObjectSpawnRequest
					send: #onCoderObjectSpawnRequest:
					to: self;
				when: GtCoderToolSpawnRequest
					send: #onCoderToolSpawnRequest:
					to: self ]
]

{ #category : #private }
GtMethodDiffElement >> browseMethodIn: aPane onClick: anEvent [
	| viewModel method |
	viewModel := aPane textualCoderViewModel.
	viewModel ifNil: [ ^ self ].
	viewModel sourceText isEmpty ifTrue: [ ^ self ].
	method := self class inImageMethodForCoder: viewModel coderModel.
	method ifNil: [ ^ self ].
	anEvent consumed: true.
	aPane phlow spawnTool: (GtMethodCoderTool compiledMethod: method)
]

{ #category : #accessing }
GtMethodDiffElement >> change: aCompositeDiffChange [
	self releaseCoderPanes.
	super change: aCompositeDiffChange
]

{ #category : #accessing }
GtMethodDiffElement >> diff: aDiffBuilder [
	self releaseCoderPanes.
	super diff: aDiffBuilder
]

{ #category : #initialization }
GtMethodDiffElement >> initialize [
	super initialize.
	leftLabelElement
		when: BlClickEvent
		do: [ :event | self browseMethodIn: leftElement onClick: event ].
	rightLabelElement
		when: BlClickEvent
		do: [ :event | self browseMethodIn: rightElement onClick: event ]
]

{ #category : #initialization }
GtMethodDiffElement >> newTextElement [
	^ GtMethodDiffPaneElement new
		beReadOnlyWithSelection;
		hMatchParent;
		vFitContentLimited;
		aptitude: self editorLook
]

{ #category : #private }
GtMethodDiffElement >> onCoderObjectSpawnRequest: anAnnouncement [
	self
		withPaneForSpawnRequest: anAnnouncement
		do: [ :paneContext | 
			paneContext
				spawnObject: anAnnouncement object
				withDestination: anAnnouncement spawnDestination ]
]

{ #category : #private }
GtMethodDiffElement >> onCoderToolSpawnRequest: anAnnouncement [
	self
		withPaneForSpawnRequest: anAnnouncement
		do: [ :paneContext | 
			paneContext
				spawnTool: anAnnouncement tool
				withDestination: anAnnouncement spawnDestination ]
]

{ #category : #private }
GtMethodDiffElement >> releaseCoderPanes [
	{leftElement.
		rightElement}
		do: [ :pane | 
			pane editor model
				ifNotNil: [ :viewModel | 
					viewModel coderModel announcer unsubscribe: self.
					pane releaseCoderViewModel.
					(pane editor styler isKindOf: GtFromTextStyler)
						ifTrue: [ pane editor styler: BlTextNullStyler new ] ] ]
]

{ #category : #private }
GtMethodDiffElement >> withPaneForSpawnRequest: anAnnouncement do: aBlock [
	| requester |
	requester := anAnnouncement requesterObject asCoderRequesterObject.
	{leftElement.
		rightElement}
		detect: [ :pane | requester isCoderViewModel: pane editor model ]
		ifFound: [ :pane | 
			pane
				enqueueTask: (BlTaskAction new
						action: [ (requester isCoderViewModel: pane editor model)
								ifTrue: [ aBlock value: pane phlow ] ]) ]
		ifNone: [  ]
]
