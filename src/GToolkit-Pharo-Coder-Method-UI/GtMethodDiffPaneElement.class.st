Class {
	#name : #GtMethodDiffPaneElement,
	#superclass : #BrEditor,
	#instVars : [
		'evaluationPrinter',
		'searchAptitude',
		'evaluationHighlighter'
	],
	#category : #'GToolkit-Pharo-Coder-Method-UI-Coder - Diff'
}

{ #category : #private }
GtMethodDiffPaneElement >> clearEvaluationFeedback [
	self text clearAttributesOfClass: GtSourceCoderErrorAttribute.
	evaluationPrinter hideResultSynchronously.
	evaluationHighlighter
		ifNotNil: [ evaluationHighlighter hideResultSynchronously ]
]

{ #category : #accessing }
GtMethodDiffPaneElement >> coderViewModel: aViewModel [
	self editor model: aViewModel.
	(aViewModel shortcuts
		anySatisfy: [ :shortcut | shortcut isKindOf: GtSourceCoderSearchTextShortcut ])
		ifTrue: [ searchAptitude := BrGlamorousEditorSearchTextAptitude new.
			self addAptitude: searchAptitude.
			self removeShortcutsWithCombination: BlKeyCombination primaryF.
			aViewModel weak
				when: GtSourceCoderViewModelSearchTextRequested
				send: #onSearchRequested:
				to: self ].
	self editor addEditorShortcuts: aViewModel shortcuts.
	aViewModel weak
		when: GtTextualCoderViewModelSelectionChanged
			send: #onCoderSelectionChanged:
			to: self;
		when: GtSourceCoderViewModelEvaluationStatusChanged
			send: #onEvaluationStatusChanged:
			to: self.
	aViewModel coderModel announcer weak
		when: GtCoderPrintAnnouncement
			send: #onPrintRequested:
			to: self;
		when: GtCoderEvaluationAnnouncement
			send: #onCodeEvaluated:
			to: self;
		when: GtCoderParseError
			send: #onCoderParseError:
			to: self
]

{ #category : #actions }
GtMethodDiffPaneElement >> debugWithCoderViewModel: aViewModel [
	^ aViewModel debugOnFailDo: [ nil ]
]

{ #category : #initialization }
GtMethodDiffPaneElement >> initialize [
	super initialize.
	evaluationPrinter := GtMethodDiffEvaluationPrinter new editorElement: self.
	self editor
		when: BrTextEditorSelectionChangedEvent
		do: [ :event | 
			self editor model
				ifNotNil: [ :viewModel | viewModel selection: event selection from: self ] ]
]

{ #category : #'private - event handling' }
GtMethodDiffPaneElement >> onCodeEvaluated: anAnnouncement [
	anAnnouncement evaluationResult isSuccess ifFalse: [ ^ self ].
	self
		withEvaluationRequester: anAnnouncement requesterObject
		do: [ self clearEvaluationFeedback.
			evaluationHighlighter
				ifNil: [ evaluationHighlighter := GtSourceCoderEvaluationHighlighter new
							editorElement: self ].
			evaluationHighlighter
				displayResultSynchronously: anAnnouncement evaluationResult ]
]

{ #category : #'private - event handling' }
GtMethodDiffPaneElement >> onCoderParseError: anAnnouncement [
	self
		withEvaluationRequester: anAnnouncement requesterObject
		do: [ self
				showEvaluationError: (anAnnouncement errorMessage
						copyReplaceAll: '->'
						with: '') trimmed
				at: (anAnnouncement location ifNotNil: [ :position | position - 1 ])
				openOnFirstShow: true ]
]

{ #category : #'private - event handling' }
GtMethodDiffPaneElement >> onCoderSelectionChanged: anAnnouncement [
	| viewModel |
	viewModel := self editor model.
	anAnnouncement source == viewModel ifFalse: [ ^ self ].
	self
		enqueueTask: (BlTaskAction new
				action: [ (self editor model == viewModel
						and: [ viewModel selection = anAnnouncement selection ])
						ifTrue: [ anAnnouncement selection isEmpty
								ifTrue: [ self deselecter all deselect ]
								ifFalse: [ self selecter
										overwrite;
										in: [ :selecter | anAnnouncement shouldUpdateCursor ifFalse: [ selecter withoutCursorUpdate ] ];
										all: anAnnouncement selection;
										select ] ] ])
]

{ #category : #'private - event handling' }
GtMethodDiffPaneElement >> onEvaluationStatusChanged: anAnnouncement [
	| viewModel status |
	viewModel := anAnnouncement textualCoderViewModel.
	status := anAnnouncement evaluationStatus.
	self
		enqueueTask: (BlTaskAction new
				action: [ self editor model == viewModel
						ifTrue: [ (status isKindOf: GtCoderEmbeddedDebugSessionEvaluationStatus)
								ifTrue: [ self
										showEvaluationError: status exception description
										at: (status sourceInterval ifNotNil: [ :interval | interval first ])
										openOnFirstShow: false ].
							status
								handleStatusChangedAnnouncement: anAnnouncement
								sourceCoderElement: self ] ])
]

{ #category : #'private - event handling' }
GtMethodDiffPaneElement >> onPrintRequested: anAnnouncement [
	anAnnouncement evaluationResult isSuccess ifFalse: [ ^ self ].
	self
		withEvaluationRequester: anAnnouncement requesterObject
		do: [ self clearEvaluationFeedback.
			evaluationPrinter displayResultSynchronously: anAnnouncement evaluationResult ]
]

{ #category : #'private - event handling' }
GtMethodDiffPaneElement >> onSearchRequested: anAnnouncement [
	searchAptitude
		ifNotNil: [ searchAptitude onOpenSearchTextDialogEvent: anAnnouncement ]
]

{ #category : #accessing }
GtMethodDiffPaneElement >> releaseCoderViewModel [
	self editor model
		ifNotNil: [ :viewModel | 
			viewModel unsubscribe: self.
			viewModel coderModel announcer unsubscribe: self.
			self editor
				removeEditorShortcuts: viewModel shortcuts;
				model: nil.
			self clearEvaluationFeedback.
			searchAptitude
				ifNotNil: [ self removeAptitude: searchAptitude.
					searchAptitude := nil ] ]
]

{ #category : #private }
GtMethodDiffPaneElement >> showEvaluationError: aMessage at: anIndex openOnFirstShow: shouldOpen [
	| text position attribute |
	self clearEvaluationFeedback.
	text := self text.
	text isEmpty ifTrue: [ ^ self ].
	position := (anIndex ifNil: [ 1 ]) min: text size max: 0.
	attribute := (GtSourceCoderErrorAttribute for: aMessage)
			openOnFirstShow: shouldOpen;
			yourself.
	text
		attribute: attribute
		from: position
		to: position.
	shouldOpen
		ifTrue: [ self
				scrollToPosition: (text asString lineNumberCorrespondingToIndex: (position max: 1)) ]
]

{ #category : #'private - event handling' }
GtMethodDiffPaneElement >> withEvaluationRequester: aRequester do: aBlock [
	(aRequester isCoderViewModel: self editor model) ifFalse: [ ^ self ].
	self
		enqueueTask: (BlTaskAction new
				action: [ (aRequester isCoderViewModel: self editor model) ifTrue: [ aBlock value ] ])
]
