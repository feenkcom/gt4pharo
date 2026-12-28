Class {
	#name : #GtMethodDiffElementExamples,
	#superclass : #Object,
	#category : #'GToolkit-Pharo-Coder-Method-Examples-Examples'
}

{ #category : #examples }
GtMethodDiffElementExamples >> addedMethod [
	<gtExample>
	| source scripter |
	source := 'foo ^ self yourself'.
	scripter := self scripterFrom: '' to: source.
	self
		assertPane: GtDiffOldTextId
		shows: ''
		in: scripter.
	self
		assertPane: GtDiffNewTextId
		shows: source
		in: scripter.
	self
		assertExpanderIn: GtDiffNewTextId
		changes: 'yourself'
		in: scripter.
	^ scripter
]

{ #category : #private }
GtMethodDiffElementExamples >> assertComparisonPane: anEditorId expands: aCompiledMethod in: aScripter [
	aScripter
		clickStep: [ :step | 
			step
				label: 'Expand the message send in its own method class';
				// GtMethodDiffElement;
				// anEditorId;
				// (GtPharoMethodExpanderId indexed: 1) ].
	aScripter
		checkStep: [ :step | 
			step
				label: 'Check the expanded method resolved to the expected class';
				// GtMethodDiffElement;
				// anEditorId;
				// (GtPharoEmbeddedMethodId indexed: 1);
				do: [ :element | 
					self
						assert: element textualCoderViewModel coder compiledMethod == aCompiledMethod ] ]
]

{ #category : #private }
GtMethodDiffElementExamples >> assertDeletionRibbonOn: aParagraph in: anEditor scripter: aScripter [
	| point actual expected |
	point := (anEditor bounds inSpace right - anEditor padding right - 5)
			@ aParagraph bounds inSpace center y.
	actual := aScripter space asSpartaForm colorAt: point floor.
	expected := anEditor theme diffElement deletedLineBackgroundColor
			blocResolveColorForTheme: anEditor theme.
	#(red green blue alpha)
		do: [ :channel | 
			self
				assert: ((actual perform: channel) - (expected perform: channel)) abs <= (1 / 255) ]
]

{ #category : #private }
GtMethodDiffElementExamples >> assertExpanderIn: anEditorId changes: aSelector in: aScripter [
	| expanderId embeddedId |
	expanderId := GtPharoMethodExpanderId indexed: 1.
	embeddedId := GtPharoEmbeddedMethodId indexed: 1.
	aScripter
		checkStep: [ :step | 
			step
				label: 'Check the changed selector has a diff highlight';
				// anEditorId;
				do: [ :editor | 
					| text index |
					text := editor text.
					index := text asString findString: aSelector.
					self assert: index > 0.
					self
						assert: ((text attributesAt: index)
								anySatisfy: [ :attribute | attribute isKindOf: GtDiffTextHighlightAttribute ]) ] ].
	aScripter
		clickStep: [ :step | 
			step
				label: 'Expand the changed message send';
				// anEditorId;
				// expanderId;
				onTopMost ].
	aScripter
		assertStep: [ :step | 
			step
				label: 'Check the embedded method is displayed';
				exists;
				// anEditorId;
				// embeddedId;
				// GtSourceCoderEditorId ].
	aScripter
		clickStep: [ :step | 
			step
				label: 'Collapse the changed message send';
				// anEditorId;
				// expanderId;
				onTopMost ].
	aScripter
		assertStep: [ :step | 
			step
				label: 'Check the embedded method was removed';
				notExists;
				// anEditorId;
				// embeddedId ]
]

{ #category : #private }
GtMethodDiffElementExamples >> assertImplementors: aSelector from: anEditorId in: aScripter [
	aScripter
		assertStep: [ :step | 
			step
				label: 'Check the focused pane opened the expected implementors';
				onScripter;
				satisfies: [ :scripter | 
					scripter events reversed
						detectEventOfClass: GtPhlowObjectToSpawn
						ifFound: [ :event | 
							(event object isKindOf: GtSearchImplementorsFilter)
								and: [ event object selector = aSelector
										and: [ event sourceElement id = anEditorId asBlocElementId ] ] ]
						ifNone: [ false ] ] ]
]

{ #category : #private }
GtMethodDiffElementExamples >> assertPane: anEditorId shows: aString in: aScripter [
	aScripter
		checkStep: [ :step | 
			step
				// anEditorId;
				do: [ :editor | 
					self assert: editor isReadOnly.
					self assert: editor text asString equals: aString ] ]
]

{ #category : #private }
GtMethodDiffElementExamples >> assertProgress: aString in: aScripter [
	aScripter
		checkStep: [ :step | 
			step
				// GtDiffButtonsId;
				// BrLabel;
				do: [ :label | self assert: label text asString equals: aString ] ]
]

{ #category : #examples }
GtMethodDiffElementExamples >> browseBehaviorInDiffPane [
	<gtExample>
	| scripter |
	scripter := self scripterFrom: 'foo ^ Point new' to: 'foo ^ Array new'.
	scripter
		doStep: [ :step | 
			step
				// GtDiffOldTextId;
				block: [ :pane | 
					pane requestFocus.
					pane editor moveCursorTo: (pane text asString findString: 'Point') + 1 ] ].
	scripter
		shortcutStep: [ :step | 
			step
				combination: GtSourceCoderBrowseBehaviorShortcut new combinationForPlatform;
				// GtDiffOldTextId ].
	scripter
		assertStep: [ :step | 
			step
				label: 'Check the pane opened the class coder';
				onScripter;
				satisfies: [ :aScripter | 
					aScripter events reversed
						detectEventOfClass: GtPhlowObjectToSpawn
						ifFound: [ :event | (event tool isKindOf: GtClassCoderTool) and: [ event object == Point ] ]
						ifNone: [ false ] ] ].
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> browseImplementorsFromDiffContextMenu [
	<gtExample>
	| before after scripter |
	before := 'foo ^ self yourself'.
	after := 'foo ^ self class'.
	scripter := self scripterFrom: before to: after.
	{GtDiffOldTextId -> #yourself.
		GtDiffNewTextId -> #class}
		do: [ :side | 
			self
				openContextMenuAt: side value asString
				inDiffPane: side key
				in: scripter.
			scripter
				assertStep: [ :step | 
					step
						exists;
						onPopover;
						// GtTextualCoderCopyContextMenuItemId ].
			scripter
				assertStep: [ :step | 
					step
						notExists;
						onPopover;
						// GtSourceCoderDoItAndGoActionId ].
			scripter
				checkStep: [ :step | 
					step
						onPopover;
						do: [ :popover | 
							| items |
							items := (popover query // GtCoderMenuActionItemElement) result.
							self assert: items isNotEmpty.
							self
								assert: (items
										allSatisfy: [ :item | item menuModel coderContextMenuAction isSafeForReadOnlyEditor ]).
							self
								assert: (items
										noneSatisfy: [ :item | 
											| title |
											title := item menuModel coderContextMenuAction title asString.
											#('Cut' 'Paste' 'Format' 'Save' 'Rename')
												anySatisfy: [ :prefix | title beginsWith: prefix ] ]) ] ].
			scripter
				clickStep: [ :step | 
					step
						onPopover;
						// GtCoderMenuActionItemElement;
						@ [ :item | 
							item menuModel coderContextMenuAction title asString
								beginsWith: 'Browse implementors' ] ].
			self
				assertImplementors: side value
				from: side key
				in: scripter ].
	self
		assertPane: GtDiffOldTextId
		shows: before
		in: scripter.
	self
		assertPane: GtDiffNewTextId
		shows: after
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> browseImplementorsInBothPanes [
	<gtExample>
	| scripter |
	scripter := self scripterFrom: 'foo ^ self yourself' to: 'foo ^ self class'.
	scripter
		doStep: [ :step | 
			step
				// GtDiffOldTextId;
				block: [ :pane | 
					pane requestFocus.
					pane editor moveCursorTo: (pane text asString findString: 'yourself') + 1 ] ].
	scripter
		shortcutStep: [ :step | 
			step
				label: 'Browse implementors at the cursor in the before pane';
				combination: GtSourceCoderBrowseImplementorsShortcut new combinationForPlatform;
				// GtDiffOldTextId ].
	self
		assertImplementors: #yourself
		from: GtDiffOldTextId
		in: scripter.
	scripter
		doStep: [ :step | 
			step
				// GtDiffNewTextId;
				block: [ :pane | 
					| start |
					pane requestFocus.
					start := pane text asString findString: 'class'.
					pane selecter
						from: start - 1 to: start + 4;
						select ] ].
	scripter
		shortcutStep: [ :step | 
			step
				label: 'Browse implementors of the selection in the after pane';
				combination: GtSourceCoderBrowseImplementorsShortcut new combinationForPlatform;
				// GtDiffNewTextId ].
	self
		assertImplementors: #class
		from: GtDiffNewTextId
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> comparisonViewResolvesEachMethodClass [
	<gtExample>
	| before after group scripter |
	before := GtPharoDummyOneObject >> #number.
	after := GtPharoDummyTwoObject >> #anotherNumber.
	group := GtRGMethodDefinitionWithComparisonGroup
			withAll: {before.
					after}.
	scripter := BlScripter new.
	scripter
		extent: 1000 @ 500;
		element: (GtInspector createOn: group).
	scripter inspectorStep
		assertSelectedTabWithName: 'Comparison';
		play.
	scripter
		checkStep: [ :step | 
			step
				label: 'Check the comparison labels identify the two methods';
				// GtMethodDiffElement;
				do: [ :diff | 
					self assert: diff fromLabel equals: before name.
					self assert: diff toLabel equals: after name ] ].
	self
		assertComparisonPane: GtDiffOldTextId
		expands: GtPharoDummyOneObject >> #one
		in: scripter.
	self
		assertComparisonPane: GtDiffNewTextId
		expands: GtPharoDummyTwoObject >> #number
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> debugDiffSelection [
	<gtExample>
	| before after scripter debugger |
	before := 'foo ^ 40 + 2'.
	after := 'foo ^ 40 + 3'.
	scripter := self scripterFrom: before to: after.
	self
		select: '40 + 3'
		inDiffPane: GtDiffNewTextId
		in: scripter.
	debugger := GtPharoDummyDebugger
			useDuring: [ scripter
					shortcutStep: [ :step | 
						step
							combination: GtSourceCoderDebugShortcut new combinationForPlatform;
							// GtDiffNewTextId ] ].
	self assert: debugger debugSession notNil.
	self assert: debugger sourceCode equals: '40 + 3'.
	self
		assertPane: GtDiffOldTextId
		shows: before
		in: scripter.
	self
		assertPane: GtDiffNewTextId
		shows: after
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> diffContextMenuActionsOptIn [
	<gtExample>
	| before after scripter chosen |
	before := GtPharoMethodCoder forClass: Object source: 'foo ^ self yourself'.
	after := GtPharoMethodCoder forClass: Object source: 'foo ^ self class'.
	(before addOns
		addContextMenuItem: 'Safe fixture action'
		action: [ chosen := #safe ]
		id: #safeFixtureAction) safeForReadOnlyEditor: true.
	before addOns
		addContextMenuItem: 'Unmarked fixture action'
		action: [ chosen := #unmarked ]
		id: #unmarkedFixtureAction.
	scripter := BlScripter new.
	scripter
		extent: 800 @ 400;
		element: (GtMethodDiffElement onBeforeCoder: before afterCoder: after).
	self
		openContextMenuAt: 'yourself'
		inDiffPane: GtDiffOldTextId
		in: scripter.
	scripter
		assertStep: [ :step | 
			step
				notExists;
				onPopover;
				// #unmarkedFixtureAction ].
	scripter
		clickStep: [ :step | 
			step
				onPopover;
				// #safeFixtureAction ].
	self assert: chosen equals: #safe.
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> diffContextMenuRechecksEvaluationSelection [
	<gtExample>
	| source scripter |
	source := 'foo ^ 40 + 2'.
	scripter := self scripterFrom: source to: 'foo ^ 40 + 3'.
	self
		select: '40 + 2'
		inDiffPane: GtDiffOldTextId
		in: scripter.
	self
		openContextMenuAt: '40 + 2'
		inDiffPane: GtDiffOldTextId
		in: scripter.
	scripter
		assertStep: [ :step | 
			step
				exists;
				onPopover;
				// GtSourceCoderDoItAndGoActionId ].
	scripter
		doStep: [ :step | 
			step
				// GtDiffOldTextId;
				block: [ :pane | pane deselecter all deselect ] ].
	scripter
		clickStep: [ :step | 
			step
				onPopover;
				// GtSourceCoderDoItAndGoActionId ].
	scripter
		assertStep: [ :step | 
			step
				onScripter;
				satisfies: [ :aScripter | 
					aScripter events reversed
						detectEventOfClass: GtPhlowObjectToSpawn
						ifFound: [ :event | false ]
						ifNone: [ true ] ] ].
	self
		assertPane: GtDiffOldTextId
		shows: source
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> diffPanesOnlyInstallSafeShortcuts [
	<gtExample>
	| before after scripter expected |
	before := 'foo ^ self yourself'.
	after := 'foo ^ self class'.
	scripter := self scripterFrom: before to: after.
	expected := {GtSourceCoderBrowseImplementorsShortcut.
			GtSourceCoderBrowseReferencesShortcut.
			GtSourceCoderBrowseBehaviorShortcut.
			GtSourceCoderFoldNoiseShortcut.
			GtSourceCoderSelectStatementUpShortcut.
			GtSourceCoderSelectStatementDownShortcut.
			GtSourceCoderPlayAndInspectShortcut.
			GtSourceCoderPlayShortcut.
			GtSourceCoderDebugShortcut.
			GtSourceCoderPrintItShortcut.
			GtSourceCoderSearchTextShortcut} asSet.
	{GtDiffOldTextId -> before.
		GtDiffNewTextId -> after}
		do: [ :side | 
			scripter
				checkStep: [ :step | 
					step
						// side key;
						do: [ :pane | 
							| classes |
							classes := Set new.
							pane editor editorShortcuts
								do: [ :shortcut | 
									(shortcut isKindOf: GtSourceCoderShortcut)
										ifTrue: [ self assert: shortcut isSafeForReadOnlyEditor.
											classes add: shortcut class ] ].
							self assert: (classes includesAll: expected).
							self assert: pane isReadOnly ] ].
			scripter
				doStep: [ :step | 
					step
						// side key;
						block: [ :pane | 
							pane requestFocus.
							pane editor moveCursorTo: 7 ] ].
			{GtSourceCoderFormatShortcut.
				GtSourceCoderMoveStatementDownShortcut.
				GtSourceCoderSaveShortcut}
				do: [ :shortcutClass | 
					scripter
						shortcutStep: [ :step | 
							step
								combination: shortcutClass new combinationForPlatform;
								// side key ] ].
			scripter
				checkStep: [ :step | 
					step
						// side key;
						do: [ :pane | 
							self assert: pane text asString equals: side value.
							self assert: pane editor model sourceText asString equals: side value.
							self assert: pane editor hasSelection not ] ] ].
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> evaluateAndInspectDiffSelection [
	<gtExample>
	| before after scripter |
	before := 'foo ^ 40 + 2'.
	after := 'foo ^ 40 + 3'.
	scripter := self scripterFrom: before to: after.
	{GtDiffOldTextId -> 42.
		GtDiffNewTextId -> 43}
		do: [ :side | 
			self
				select: '40 + ' , (side value - 40) printString
				inDiffPane: side key
				in: scripter.
			scripter
				shortcutStep: [ :step | 
					step
						combination: GtSourceCoderPlayAndInspectShortcut new combinationForPlatform;
						// side key ].
			scripter
				assertStep: [ :step | 
					step
						label: 'Check that the selected expression opened in the inspector';
						onScripter;
						satisfies: [ :aScripter | 
							aScripter events reversed
								detectEventOfClass: GtPhlowObjectToSpawn
								ifFound: [ :event | event object = side value ]
								ifNone: [ false ] ] ] ].
	self
		assertPane: GtDiffOldTextId
		shows: before
		in: scripter.
	self
		assertPane: GtDiffNewTextId
		shows: after
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> evaluateSelectionFromDiffContextMenu [
	<gtExample>
	| before after scripter |
	before := 'foo ^ 40 + 2'.
	after := 'foo ^ 40 + 3'.
	scripter := self scripterFrom: before to: after.
	self
		select: '40 + 3'
		inDiffPane: GtDiffNewTextId
		in: scripter.
	self
		openContextMenuAt: '40 + 3'
		inDiffPane: GtDiffNewTextId
		in: scripter.
	scripter
		clickStep: [ :step | 
			step
				onPopover;
				// GtSourceCoderDoItAndGoActionId ].
	scripter
		assertStep: [ :step | 
			step
				onScripter;
				satisfies: [ :aScripter | 
					aScripter events reversed
						detectEventOfClass: GtPhlowObjectToSpawn
						ifFound: [ :event | event object = 43 ]
						ifNone: [ false ] ] ].
	self
		assertPane: GtDiffOldTextId
		shows: before
		in: scripter.
	self
		assertPane: GtDiffNewTextId
		shows: after
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> fixItActionsOnlyForInImageSource [
	<gtExample>
	| method currentSource historicalSource inImageSource scripter |
	method := GtMethodAdviceExampleRunner class >> #newExampleMethod.
	currentSource := method sourceCode.
	historicalSource := currentSource copyReplaceAll: 'add: 1' with: 'add: 5'.
	inImageSource := '"protocol: ' , method protocolName , '"' , String cr
			, currentSource.
	scripter := BlScripter new
			extent: 800 @ 400;
			element: (GtMethodDiffElement
					forClass: method methodClass
					from: historicalSource
					to: inImageSource);
			yourself.
	scripter
		checkStep: [ :step | 
			step
				// GtDiffOldTextId;
				do: [ :pane | 
					| start attributes |
					self assert: pane textualCoderViewModel allowsFixItActions not.
					start := pane text asString findString: 'add: 5'.
					self assert: start > 0.
					attributes := pane text attributesAt: start + 3.
					self
						assert: (attributes anySatisfy: [ :each | each isKindOf: GtFixItAttribute ]) not.
					self
						assert: (attributes anySatisfy: [ :each | each isKindOf: GtFixItMarkerAttribute ]) not.
					self
						assert: (attributes anySatisfy: [ :each | each isKindOf: BlTextHighlightAttribute ]) ] ].
	scripter
		checkStep: [ :step | 
			step
				// GtDiffNewTextId;
				do: [ :pane | 
					| start attributes |
					self assert: pane textualCoderViewModel allowsFixItActions.
					start := pane text asString findString: 'add: 1'.
					self assert: start > 0.
					attributes := pane text attributesAt: start + 3.
					self
						assert: (attributes anySatisfy: [ :each | each isKindOf: GtFixItAttribute ]) ] ].
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> foldNoiseInReadOnlyDiffPane [
	<gtExample>
	| method source scripter wasFolded |
	method := GtPharoMethodCoderExamples >> #instrumentedMethod.
	source := method sourceCode.
	scripter := self scripterFrom: source to: ''.
	scripter
		checkStep: [ :step | 
			step
				// GtDiffOldTextId;
				do: [ :pane | wasFolded := (self instrumentationFolderIn: pane) isFolded ] ].
	scripter
		shortcutStep: [ :step | 
			step
				combination: GtSourceCoderFoldNoiseShortcut new combinationForPlatform;
				// GtDiffOldTextId ].
	scripter
		checkStep: [ :step | 
			step
				// GtDiffOldTextId;
				do: [ :pane | 
					self assert: (self instrumentationFolderIn: pane) isFolded equals: wasFolded not.
					self assert: pane text asString equals: source.
					self assert: pane editor model sourceText asString equals: source ] ].
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> historicalExpansionSavesOnTheClassSide [
	<gtExample>
	| environment target behavior selector restoredProtocol results |
	environment := GtPharoDummiesGenerator withPackages: 1 classHierarchy: 1.
	[ target := environment anyDummyLeafClass realClass.
	behavior := target classSide.
	selector := #gtRestoredHistoricalMethod.
	results := #('gtRestoredHistoricalMethod ^ 1' 'gtRestoredHistoricalMethod ^ 2')
			collect: [ :source | 
				| coder element |
				coder := GtPharoMethodCoder forClass: behavior source: source.
				element := GtMethodDiffElement
						historicalMethodPaneFor: coder
						selector: selector
						behavior: behavior
						embeddedId: (GtPharoEmbeddedMethodId indexed: 1).
				self assert: element textualCoderViewModel save.
				self assert: (target includesSelector: selector) not.
				restoredProtocol
					ifNil: [ restoredProtocol := (behavior >> selector) protocolName ]
					ifNotNil: [ self assert: (behavior >> selector) protocolName equals: restoredProtocol ].
				target perform: selector ].
	self assert: results equals: #(1 2).
	^ results ] ensure: [ environment removeFromSystem ]
]

{ #category : #examples }
GtMethodDiffElementExamples >> identicalSources [
	<gtExample>
	| source scripter |
	source := 'foo ^ self yourself'.
	scripter := self scripterFrom: source to: source.
	self
		assertPane: GtDiffOldTextId
		shows: source
		in: scripter.
	self
		assertPane: GtDiffNewTextId
		shows: source
		in: scripter.
	self assertProgress: '0/0' in: scripter.
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> inheritanceButtonsOnHistoricalSource [
	<gtExample>
	| before after scripter |
	before := 'initialize' , String cr , ' super initialize'.
	after := (GtMethodDiffElement >> #initialize) sourceCode.
	scripter := BlScripter new
			extent: 800 @ 400;
			element: (GtMethodDiffElement
					forClass: GtMethodDiffElement
					from: before
					to: after);
			yourself.
	{GtDiffOldTextId -> before.
		GtDiffNewTextId -> after}
		do: [ :pane | 
			scripter
				checkStep: [ :step | 
					step
						// pane key;
						do: [ :editor | self assert: editor textualCoderViewModel sourceText asString equals: pane value ] ].
			scripter
				checkStep: [ :step | 
					step
						// pane key;
						// GtPharoMethodCoderOverridingOverriddenElement;
						do: [ :button | 
							self assert: button visibility equals: BlVisibility visible.
							self assert: button children isNotEmpty ] ] ].
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> inlineExpanders [
	<gtExample>
	| before after scripter |
	before := 'foo ^ self yourself'.
	after := 'foo ^ self class'.
	scripter := self scripterFrom: before to: after.
	self
		assertPane: GtDiffOldTextId
		shows: before
		in: scripter.
	self
		assertPane: GtDiffNewTextId
		shows: after
		in: scripter.
	self
		assertExpanderIn: GtDiffOldTextId
		changes: 'yourself'
		in: scripter.
	self
		assertExpanderIn: GtDiffNewTextId
		changes: 'class'
		in: scripter.
	^ scripter
]

{ #category : #private }
GtMethodDiffElementExamples >> instrumentationFolderIn: aPane [
	aPane editor
		styledTextAttributesDo: [ :attributes | 
			attributes
				detect: [ :attribute | 
					attribute class == GtTextFolderAttribute
						or: [ attribute class == BrGlamorousFolderTextAttributeV2 ] ]
				ifFound: [ :attribute | ^ attribute ] ].
	self error: 'Expected a folding attribute in the method diff'
]

{ #category : #examples }
GtMethodDiffElementExamples >> labelsOpenCurrentMethods [
	<gtExample>
	| before after diff scripter tools |
	before := GtPharoDummyOneObject >> #number.
	after := GtPharoDummyTwoObject class >> #sum21Reference.
	diff := GtMethodDiffElement
			onBeforeCoder: (GtPharoMethodCoder forClass: before methodClass source: 'number ^ 42')
			afterCoder: (GtPharoMethodCoder forClass: after methodClass source: after sourceCode).
	diff
		fromLabel: 'Before';
		toLabel: 'After'.
	tools := OrderedCollection new.
	diff
		when: GtPhlowObjectToSpawn
		do: [ :event | 
			tools add: event tool.
			event consumed: true ].
	scripter := BlScripter new element: diff.
	scripter clickStep: [ :step | step // GtDiffOldLabelId ].
	scripter clickStep: [ :step | step // GtDiffNewLabelId ].
	self assert: tools size equals: 2.
	self assert: (tools allSatisfy: [ :tool | tool isKindOf: GtMethodCoderTool ]).
	self
		assert: (tools collect: #compiledMethod) asArray
		equals: {before.
				after}.
	tools
		do: [ :tool | 
			| coderScripter |
			coderScripter := BlScripter new element: tool asElement.
			coderScripter
				checkStep: [ :step | 
					step
						label: 'Check that the current method is expanded in the coder';
						// GtExpandableMethodCoderElement;
						@ [ :element | 
							element isExpanded
								and: [ element textualCoderViewModel compiledMethod == tool compiledMethod ] ];
						exists ] ].
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> labelsWithoutCurrentMethodsDoNothing [
	<gtExample>
	| diff scripter spawned |
	diff := GtMethodDiffElement
			onBeforeCoder: (GtMethodDiffElement
					coderForClass: nil
					source: 'isNil ^ true'
					selfSendSource: nil)
			afterCoder: (GtPharoMethodCoder
					forClass: Object
					source: 'gtMissingDiffLabelExampleMethod ^ 42').
	diff
		fromLabel: 'Before';
		toLabel: 'After'.
	spawned := false.
	diff
		when: GtPhlowObjectToSpawn
		do: [ :event | 
			spawned := true.
			event consumed: true ].
	scripter := BlScripter new element: diff.
	scripter clickStep: [ :step | step // GtDiffOldLabelId ].
	scripter clickStep: [ :step | step // GtDiffNewLabelId ].
	self assert: spawned not.
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> navigateBetweenChanges [
	<gtExample>
	| beforeLines afterLines before after scripter |
	beforeLines := OrderedCollection with: 'foo' with: '	self class.'.
	1 to: 40 do: [ :index | beforeLines add: '	self yourself.' ].
	beforeLines add: '	^ 1'.
	afterLines := beforeLines copy.
	afterLines add: '	self hash.' beforeIndex: 3.
	afterLines add: '	self printString.' beforeIndex: 4.
	afterLines at: afterLines size put: '	^ 2'.
	before := String cr join: beforeLines.
	after := String cr join: afterLines.
	scripter := self scripterFrom: before to: after.
	self assertProgress: '1/2' in: scripter.
	scripter
		shortcutStep: [ :step | 
			step
				combination: BlKeyCombination builder primary arrowDown build;
				// GtDiffNewTextId ].
	self assertProgress: '2/2' in: scripter.
	scripter
		checkStep: [ :step | 
			step
				// GtDiffNewTextId;
				do: [ :editor | self assert: editor findMinMaxChildLayoutPositions first > 1 ] ].
	scripter
		shortcutStep: [ :step | 
			step
				combination: BlKeyCombination builder primary arrowUp build;
				// GtDiffNewTextId ].
	self assertProgress: '1/2' in: scripter.
	^ scripter
]

{ #category : #private }
GtMethodDiffElementExamples >> openContextMenuAt: aSubstring inDiffPane: anEditorId in: aScripter [
	| position |
	aScripter
		checkStep: [ :step | 
			step
				// anEditorId;
				do: [ :pane | 
					| offset bounds |
					offset := (pane text asString findString: aSubstring) - 1
							+ (aSubstring size // 2).
					bounds := pane children first globalCursorBoundsForIndex: offset.
					position := pane globalPointToLocal: bounds center ] ].
	aScripter
		secondaryClickStep: [ :step | 
			step
				// anEditorId;
				localPosition: position ]
]

{ #category : #examples }
GtMethodDiffElementExamples >> playInReadOnlyDiffPane [
	<gtExample>
	| before after scripter |
	before := 'foo ^ 40 + 2'.
	after := 'foo ^ 40 + 3'.
	scripter := self scripterFrom: before to: after.
	self
		select: '40 + 2'
		inDiffPane: GtDiffOldTextId
		in: scripter.
	scripter
		shortcutStep: [ :step | 
			step
				combination: GtSourceCoderPlayShortcut new combinationForPlatform;
				// GtDiffOldTextId ].
	scripter
		checkStep: [ :step | 
			step
				// GtDiffOldTextId;
				do: [ :pane | 
					| attributes |
					attributes := pane text attributesAt: before size.
					self
						assert: (attributes
								anySatisfy: [ :each | 
									(each isKindOf: GtPlaygroundEvaluatedCodeButtonAttribute)
										and: [ each result = 42 ] ]) ] ].
	self
		assertPane: GtDiffOldTextId
		shows: before
		in: scripter.
	self
		assertPane: GtDiffNewTextId
		shows: after
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> printDiffSelectionWithoutEditing [
	<gtExample>
	| before after scripter |
	before := 'foo ^ 40 + 2'.
	after := 'foo ^ 40 + 3'.
	scripter := self scripterFrom: before to: after.
	self
		select: '40 + 3'
		inDiffPane: GtDiffNewTextId
		in: scripter.
	scripter
		shortcutStep: [ :step | 
			step
				combination: GtSourceCoderPrintItShortcut new combinationForPlatform;
				// GtDiffNewTextId ].
	scripter
		checkStep: [ :step | 
			step
				// GtDiffNewTextId;
				// GtCoderPrintStringElementId;
				do: [ :result | self assert: result text asString equals: '43' ] ].
	self
		assertPane: GtDiffOldTextId
		shows: before
		in: scripter.
	self
		assertPane: GtDiffNewTextId
		shows: after
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> removedMethod [
	<gtExample>
	| source scripter |
	source := 'foo ^ self yourself'.
	scripter := self scripterFrom: source to: ''.
	self
		assertPane: GtDiffOldTextId
		shows: source
		in: scripter.
	self
		assertPane: GtDiffNewTextId
		shows: ''
		in: scripter.
	self
		assertExpanderIn: GtDiffOldTextId
		changes: 'yourself'
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> replacingMethodDiffReleasesShortcutContext [
	<gtExample>
	| scripter |
	scripter := self scripterFrom: 'foo ^ self yourself' to: 'foo ^ self class'.
	scripter
		doStep: [ :step | 
			step
				block: [ :diff | 
					diff
						change: (GtDiffBuilder
								computeDifferencesFrom: 'bar ^ 1'
								to: 'bar ^ 2'
								using: GtCharacterGroupDiffSplitter words) ] ].
	{GtDiffOldTextId -> 'bar ^ 1'.
		GtDiffNewTextId -> 'bar ^ 2'}
		do: [ :side | 
			scripter
				checkStep: [ :step | 
					step
						// side key;
						do: [ :pane | 
							self assert: pane editor model isNil.
							self assert: pane text asString equals: side value.
							pane editor editorShortcuts
								do: [ :shortcut | self assert: (shortcut isKindOf: GtSourceCoderShortcut) not ] ] ] ].
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> ribbonFollowsExpandedCode [
	<gtExample>
	| lines before after scripter expanderId collapsedY expandedY |
	lines := OrderedCollection withAll: #('foo' '	self sum21.' '	1.').
	40 timesRepeat: [ lines add: '	0.' ].
	lines add: '	^ 3'.
	before := String cr join: lines.
	lines at: 3 put: '	2.'.
	lines at: lines size put: '	^ 4'.
	after := String cr join: lines.
	scripter := BlScripter new.
	scripter
		extent: 800 @ 400;
		element: (GtMethodDiffElement
				forClass: GtPharoDummyOneObject class
				from: before
				to: after).
	expanderId := GtPharoMethodExpanderId indexed: 1.
	scripter
		doStep: [ :step | 
			step
				label: 'Scroll to the method header';
				// GtDiffOldTextId;
				block: [ :editor | editor scrollToPosition: 1 ] ].
	scripter
		checkStep: [ :step | 
			step
				// GtDiffOldTextId;
				do: [ :editor | collapsedY := (editor children at: 3) bounds inSpace center y ] ].
	scripter
		clickStep: [ :step | 
			step
				label: 'Open the inline method';
				// GtDiffOldTextId;
				// expanderId;
				onTopMost ].
	scripter
		checkStep: [ :step | 
			step
				label: 'Check the ribbon follows the source line below the expanded method';
				// GtDiffOldTextId;
				do: [ :editor | 
					| line |
					line := editor children at: 3.
					expandedY := line bounds inSpace center y.
					self assert: expandedY > collapsedY.
					self
						assertDeletionRibbonOn: line
						in: editor
						scripter: scripter ] ].
	scripter
		doStep: [ :step | 
			step
				label: 'Scroll the old source to the final change';
				// GtDiffOldTextId;
				block: [ :editor | editor scrollToPosition: editor lineCount ] ].
	scripter
		checkStep: [ :step | 
			step
				label: 'Check the last change is visible and highlighted';
				// GtDiffOldTextId;
				do: [ :editor | 
					self assert: (editor visibleText asString includesSubstring: '^ 3').
					self
						assertDeletionRibbonOn: editor children last
						in: editor
						scripter: scripter ] ].
	scripter
		doStep: [ :step | 
			step
				label: 'Scroll back to the expanded method';
				// GtDiffOldTextId;
				block: [ :editor | editor scrollToPosition: 1 ] ].
	scripter
		checkStep: [ :step | 
			step
				label: 'Check the ribbon is still aligned after scrolling back';
				// GtDiffOldTextId;
				do: [ :editor | 
					| line |
					line := editor children at: 3.
					self assert: line bounds inSpace center y equals: expandedY.
					self
						assertDeletionRibbonOn: line
						in: editor
						scripter: scripter ] ].
	scripter
		clickStep: [ :step | 
			step
				label: 'Close the inline method';
				// GtDiffOldTextId;
				// expanderId;
				onTopMost ].
	scripter
		checkStep: [ :step | 
			step
				label: 'Check the ribbon returns to its original position after collapse';
				// GtDiffOldTextId;
				do: [ :editor | 
					| line |
					line := editor children at: 3.
					self assert: line bounds inSpace center y equals: collapsedY.
					self
						assertDeletionRibbonOn: line
						in: editor
						scripter: scripter ] ].
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> runtimeErrorFromPlayInDiffPane [
	<gtExample>
	| before after scripter debugSession |
	before := 'foo ^ (1 / 0) + (40 + 2)'.
	after := 'foo ^ 1 / 2'.
	scripter := self scripterFrom: before to: after.
	self
		select: '1 / 0'
		inDiffPane: GtDiffOldTextId
		in: scripter.
	[ scripter
		doStep: [ :step | 
			step
				// GtDiffOldTextId;
				block: [ :pane | 
					| keyEvent failure exception |
					keyEvent := BlShortcutEvent new currentTarget: pane.
					debugSession := GtDebugSessionCreationExamples new
							forkedDebugSessionOn: [ GtSourceCoderPlayShortcut new performDueTo: keyEvent ]
							withException: GtCoderEvaluationUnhandledError.
					self assert: debugSession notNil.
					failure := debugSession exception.
					exception := failure exception.
					debugSession exception: exception.
					self
						assert: (failure requesterObject
								notifyShowDebuggerRequest: debugSession
								dueTo: exception
								sourceString: failure sourceString
								sourceInterval: failure sourceInterval
								evaluationInfo: (GtCoderEvaluationUnhandledErrorInformation new
										requesterObject: failure requesterObject;
										evaluatedCode: failure evaluatedCode;
										sourceString: failure sourceString;
										sourceInterval: failure sourceInterval;
										sourceCoder: failure sourceCoder)) ] ].
	scripter
		assertStep: [ :step | 
			step
				exists;
				// GtDiffOldTextId;
				// GtSourceCoderErrorButtonElementId ].
	scripter
		assertStep: [ :step | 
			step
				notExists;
				// GtDiffNewTextId;
				// GtSourceCoderErrorButtonElementId ].
	self
		select: '40 + 2'
		inDiffPane: GtDiffOldTextId
		in: scripter.
	scripter
		shortcutStep: [ :step | 
			step
				combination: GtSourceCoderPlayShortcut new combinationForPlatform;
				// GtDiffOldTextId ].
	scripter
		assertStep: [ :step | 
			step
				notExists;
				// GtDiffOldTextId;
				// GtSourceCoderErrorButtonElementId ].
	self
		assertPane: GtDiffOldTextId
		shows: before
		in: scripter.
	self
		assertPane: GtDiffNewTextId
		shows: after
		in: scripter ] ensure: [ debugSession ifNotNil: [ debugSession terminate ] ].
	^ scripter
]

{ #category : #private }
GtMethodDiffElementExamples >> scripterFrom: beforeSource to: afterSource [
	^ BlScripter new
		extent: 800 @ 400;
		element: (GtMethodDiffElement
				forClass: Object
				from: beforeSource
				to: afterSource) showButtons;
		yourself
]

{ #category : #examples }
GtMethodDiffElementExamples >> searchInReadOnlyDiffPane [
	<gtExample>
	| before after scripter |
	before := 'foo ^ self yourself'.
	after := 'foo ^ self class'.
	scripter := self scripterFrom: before to: after.
	scripter
		doStep: [ :step | 
			step
				// GtDiffOldTextId;
				block: [ :pane | pane requestFocus ] ].
	scripter
		shortcutStep: [ :step | 
			step
				combination: GtSourceCoderSearchTextShortcut new combinationForPlatform;
				// GtDiffOldTextId ].
	scripter
		assertStep: [ :step | 
			step
				exists;
				onPopover;
				// BrEditorSearchTextElement ].
	scripter type
		text: 'yourself';
		play.
	scripter
		checkStep: [ :step | 
			step
				// GtDiffOldTextId;
				do: [ :pane | 
					self
						assert: ((pane text attributesAt: (before findString: 'yourself'))
								anySatisfy: [ :attribute | attribute isKindOf: BrEditorSearchTextMark ]) ] ].
	self
		assertPane: GtDiffOldTextId
		shows: before
		in: scripter.
	self
		assertPane: GtDiffNewTextId
		shows: after
		in: scripter.
	^ scripter
]

{ #category : #private }
GtMethodDiffElementExamples >> select: aSubstring inDiffPane: anEditorId in: aScripter [
	aScripter
		doStep: [ :step | 
			step
				// anEditorId;
				block: [ :pane | 
					| start |
					pane requestFocus.
					start := pane text asString findString: aSubstring.
					pane selecter
						overwrite;
						from: start - 1 to: start + aSubstring size - 1;
						select ] ]
]

{ #category : #examples }
GtMethodDiffElementExamples >> selectStatementsInReadOnlyDiffPane [
	<gtExample>
	| before after scripter |
	before := String cr join: #('foo' '	1 + 2.' '	^ 4 + 5').
	after := String cr join: #('foo' '	1 + 2.' '	^ 4 + 6').
	scripter := self scripterFrom: before to: after.
	{{'1 + 2'.
			GtSourceCoderSelectStatementDownShortcut.
			'^ 4 + 5'}.
		{'^ 4 + 5'.
			GtSourceCoderSelectStatementUpShortcut.
			'1 + 2'}}
		do: [ :scenario | 
			self
				select: scenario first
				inDiffPane: GtDiffOldTextId
				in: scripter.
			scripter
				shortcutStep: [ :step | 
					step
						combination: scenario second new combinationForPlatform;
						// GtDiffOldTextId ].
			scripter
				checkStep: [ :step | 
					step
						// GtDiffOldTextId;
						do: [ :pane | 
							self
								assert: (pane editor selectedText asString includesSubstring: scenario third) ] ] ].
	self
		assertPane: GtDiffOldTextId
		shows: before
		in: scripter.
	self
		assertPane: GtDiffNewTextId
		shows: after
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> selectedSyntaxErrorMarkerFollowsCompilerPosition [
	<gtExample>
	| scripter |
	{{'foo ^ [ :x | x ] value: 3'.
			'value:'.
			-1}.
		{'foo ^ (1 + 2)'.
			'1 +'.
			2}}
		do: [ :fixture | 
			| source selection expectedAnchor |
			source := fixture first.
			selection := fixture second.
			expectedAnchor := (source findString: selection) + fixture third.
			scripter := self scripterFrom: source to: 'foo ^ 4'.
			self
				select: selection
				inDiffPane: GtDiffOldTextId
				in: scripter.
			scripter
				shortcutStep: [ :step | 
					step
						combination: GtSourceCoderPlayShortcut new combinationForPlatform;
						// GtDiffOldTextId ].
			scripter
				checkStep: [ :step | 
					step
						label: 'Check the marker appears at the compiler’s insertion point';
						// GtDiffOldTextId;
						do: [ :pane | 
							| anchors |
							anchors := OrderedCollection new.
							pane text
								findAttributesSuchThat: [ :attribute | attribute isKindOf: GtSourceCoderErrorAttribute ]
								indicesDo: [ :start :stop :attribute | anchors add: (start to: stop) ].
							self assert: anchors asArray equals: {expectedAnchor to: expectedAnchor}.
							self assert: pane text asString equals: source ] ] ].
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> syntaxErrorThenPlayInDiffPane [
	<gtExample>
	| before after scripter |
	before := 'foo ^ (1 + 2)'.
	after := 'foo ^ (1 + 3)'.
	scripter := self scripterFrom: before to: after.
	{GtSourceCoderPlayShortcut.
		GtSourceCoderDebugShortcut}
		do: [ :shortcutClass | 
			self
				select: '1 +'
				inDiffPane: GtDiffOldTextId
				in: scripter.
			scripter
				shortcutStep: [ :step | 
					step
						combination: shortcutClass new combinationForPlatform;
						// GtDiffOldTextId ].
			scripter
				assertStep: [ :step | 
					step
						exists;
						// GtDiffOldTextId;
						// GtSourceCoderErrorButtonElementId ].
			scripter
				shortcutStep: [ :step | 
					step
						combination: BlKeyCombination escape;
						onPopover;
						// GtSourceCoderErrorContentElementId;
						// BlTextElement ] ].
	self
		select: '1 + 2'
		inDiffPane: GtDiffOldTextId
		in: scripter.
	scripter
		shortcutStep: [ :step | 
			step
				combination: GtSourceCoderPlayShortcut new combinationForPlatform;
				// GtDiffOldTextId ].
	scripter
		assertStep: [ :step | 
			step
				notExists;
				// GtDiffOldTextId;
				// GtSourceCoderErrorButtonElementId ].
	self
		assertPane: GtDiffOldTextId
		shows: before
		in: scripter.
	self
		assertPane: GtDiffNewTextId
		shows: after
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> tokenHighlightsStayWithinInsertedLine [
	<gtExample>
	| before after diff scripter |
	before := 'foo
		self foo.
		self baz'.
	after := 'foo
		self foo.
		self bar.
		self baz'.
	diff := GtMethodDiffElement
			forClass: Object
			from: before
			to: after
			using: GtSmaCCDiffSplitter forPharo.
	scripter := BlScripter new
			extent: 800 @ 400;
			element: diff;
			yourself.
	scripter
		checkStep: [ :step | 
			step
				// GtDiffNewTextId;
				do: [ :editor | 
					| text highlighted start outlinedRanges |
					text := editor text.
					start := text asString findString: 'self bar.'.
					highlighted := (1 to: text size)
							select: [ :index | 
								(text attributesAt: index)
									anySatisfy: [ :attribute | attribute isKindOf: GtDiffTextHighlightAttribute ] ].
					self
						assert: (highlighted collect: [ :index | index - start ]) asArray
						equals: #(0 1 2 3 5 6 7 8).
					outlinedRanges := (diff instVarNamed: 'syncScrollRanges') ranges
							select: #isDifference.
					self
						assert: (outlinedRanges
								collect: [ :range | 
									{range rightFirst.
										range rightLast} ]) asArray
						equals: #(#(2 3)) ] ].
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> tokenHighlightsWhitespaceInMultilineString [
	<gtExample>
	| before after scripter |
	before := 'foo
		self foo: ''.
		This is some text
		self baz'''.
	after := before copyReplaceAll: 'some text' with: 'some  text'.
	scripter := BlScripter new
			extent: 800 @ 400;
			element: (GtMethodDiffElement
					forClass: Object
					from: before
					to: after
					using: GtSmaCCDiffSplitter forPharo);
			yourself.
	scripter
		checkStep: [ :step | 
			step
				// GtDiffNewTextId;
				do: [ :editor | 
					| text whitespaceStart highlighted |
					text := editor text.
					whitespaceStart := (text asString findString: 'some  text') + 'some' size.
					highlighted := (1 to: text size)
							select: [ :index | 
								(text attributesAt: index)
									anySatisfy: [ :attribute | attribute isKindOf: GtDiffTextHighlightAttribute ] ].
					self
						assert: highlighted asArray
						equals: {whitespaceStart.
								whitespaceStart + 1} ] ].
	^ scripter
]

{ #category : #examples }
GtMethodDiffElementExamples >> undeclaredVariableMarkerPrecedesName [
	<gtExample>
	| variable scripter |
	variable := 'GtMethodDiffUndeclaredVariableFixture'.
	{'foo ^ ' , variable.
		'foo' , String cr , variable}
		do: [ :source | 
			scripter := self scripterFrom: source to: 'foo ^ 2'.
			self
				select: variable
				inDiffPane: GtDiffOldTextId
				in: scripter.
			scripter
				shortcutStep: [ :step | 
					step
						combination: GtSourceCoderPlayShortcut new combinationForPlatform;
						// GtDiffOldTextId ].
			scripter
				checkStep: [ :step | 
					step
						label: 'Check the marker is anchored before the variable on its line';
						// GtDiffOldTextId;
						do: [ :pane | 
							| start button line |
							start := source findString: variable.
							self
								assert: ((pane text attributesAt: start - 1)
										anySatisfy: [ :attribute | attribute isKindOf: GtSourceCoderErrorAttribute ]).
							self
								assert: ((pane text attributesAt: start)
										anySatisfy: [ :attribute | attribute isKindOf: GtSourceCoderErrorAttribute ])
										not.
							button := (pane query // GtSourceCoderErrorButtonElementId) anyOne.
							line := pane children at: (source lineNumberCorrespondingToIndex: start).
							self
								assert: (line bounds inSpace asRectangle containsPoint: button bounds inSpace center).
							self assert: pane text asString equals: source ] ] ].
	^ scripter
]
