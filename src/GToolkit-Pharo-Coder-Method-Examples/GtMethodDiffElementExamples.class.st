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
		clickStep: [ :step | 
			step
				// GtDiffButtonsId;
				// BrButton;
				@ 2 ].
	self assertProgress: '2/2' in: scripter.
	scripter
		checkStep: [ :step | 
			step
				// GtDiffNewTextId;
				do: [ :editor | self assert: editor findMinMaxChildLayoutPositions first > 1 ] ].
	scripter
		clickStep: [ :step | 
			step
				// GtDiffButtonsId;
				// BrButton;
				@ 1 ].
	self assertProgress: '1/2' in: scripter.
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
