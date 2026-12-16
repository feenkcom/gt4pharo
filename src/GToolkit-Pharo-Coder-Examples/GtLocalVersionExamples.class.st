Class {
	#name : #GtLocalVersionExamples,
	#superclass : #Object,
	#category : #'GToolkit-Pharo-Coder-Examples-UI'
}

{ #category : #examples }
GtLocalVersionExamples >> firstLocalRevisionDiff [
	<gtExample>
	| method version element scripter |
	method := GtPharoDummyOneObject >> #number.
	version := GtLocalVersion
			change: method gtChangeRecords first
			previousChange: nil
			currentMethod: method.
	element := GtLocalVersionElement new
			localVersion: version;
			yourself.
	element expander expand.
	scripter := BlScripter new.
	scripter
		extent: 800 @ 400;
		element: element.
	scripter
		checkStep: [ :step | 
			step
				// GtMethodDiffElement;
				// GtDiffOldTextId;
				do: [ :editor | self assert: editor text asString isEmpty ] ].
	scripter
		assertStep: [ :step | 
			step
				exists;
				// GtMethodDiffElement;
				// GtDiffNewTextId;
				// (GtPharoMethodExpanderId indexed: 1) ].
	scripter
		assertStep: [ :step | 
			step
				exists;
				// BlLocalVersionAcceptVersionButtonId ].
	scripter
		assertStep: [ :step | 
			step
				notExists;
				// #'local-version-element--accept-previous-change' ].
	^ scripter
]

{ #category : #examples }
GtLocalVersionExamples >> inlineClassCollapseResizesLocalVersion [
	<gtExample>
	| method scripter list row expander bar accept collapsedHeight assertControlsAdjacent |
	method := GtMethodDiffElementExamples >> #ribbonFollowsExpandedCode.
	scripter := BlScripter new
			extent: 1000 @ 550;
			element: (GtInspector createOn: method);
			yourself.
	scripter inspectorStep
		clickOnTabWithName: 'Local versions';
		assertSelectedTabWithName: 'Local versions';
		play.
	list := (scripter element query // BrInfiniteListElement) all
			detect: [ :each | (each query // GtLocalVersionElement) anyOne notNil ].
	row := (list query // GtLocalVersionElement) all first.
	scripter doStep: [ :step | step block: [ row expander expand ] ].
	expander := ((row query // GtDiffNewTextId) anyOne query
			// BrInlineExpanderElement) anyOne.
	bar := (row query // GtDiffButtonsId) anyOne.
	accept := (row query // BlLocalVersionAcceptVersionButtonId) anyOne.
	assertControlsAdjacent := [ self
			assert: accept bounds inSpace top
			equals: bar bounds inSpace bottom ].
	collapsedHeight := row height.
	assertControlsAdjacent value.
	scripter
		clickStep: [ :step | 
			step
				// GtDiffNewTextId;
				// expander id;
				onTopMost ].
	self assert: expander isExpanded.
	self assert: row height > collapsedHeight.
	assertControlsAdjacent value.
	scripter
		clickStep: [ :step | 
			step
				// GtDiffNewTextId;
				// expander id;
				onTopMost ].
	self assert: expander isCollapsed.
	self assert: row height equals: collapsedHeight.
	assertControlsAdjacent value.
	^ scripter
]

{ #category : #examples }
GtLocalVersionExamples >> localRevisionInspectorDiffs [
	<gtExample>
	| method earlierRecord version scripter |
	method := GtPharoDummyOneObject >> #number.
	earlierRecord := (GtPharoDummyTwoObject >> #anotherNumber) gtChangeRecords
			first.
	version := GtLocalVersion
			change: method gtChangeRecords first
			previousChange: earlierRecord
			currentMethod: method.
	scripter := BlScripter new.
	scripter
		extent: 800 @ 400;
		element: (GtInspector createOn: version).
	scripter inspectorStep
		assertSelectedTabWithName: 'Diff';
		play.
	scripter
		checkStep: [ :step | 
			step
				// GtMethodDiffElement;
				do: [ :diff | 
					self assert: diff fromLabel equals: 'Previous'.
					self assert: diff toLabel equals: 'Changed' ] ].
	scripter
		checkStep: [ :step | 
			step
				// GtMethodDiffElement;
				// GtDiffOldTextId;
				do: [ :editor | self assert: editor text asString equals: earlierRecord sourceCode ] ].
	scripter inspectorStep
		clickOnTabWithName: 'Diff (current)';
		assertSelectedTabWithName: 'Diff (current)';
		play.
	scripter
		checkStep: [ :step | 
			step
				// GtMethodDiffElement;
				do: [ :diff | 
					self assert: diff fromLabel equals: 'Version'.
					self assert: diff toLabel equals: 'Image' ] ].
	scripter
		assertStep: [ :step | 
			step
				exists;
				// GtMethodDiffElement;
				// GtDiffNewTextId;
				// (GtPharoMethodExpanderId indexed: 1) ].
	^ scripter
]

{ #category : #'as yet unclassified' }
GtLocalVersionExamples >> testGtBaseMethodHasTimestamp [
	<gtExample>
	| method localVersion timeStamp |
	
	method := BlElement>>#addChild:.
	localVersion := method gtLocalVersions first.
	timeStamp := method gtLocalVersions first timeStamp.
	
	self assert: timeStamp notNil.
	self assert: timeStamp ~= DateAndTime new.
	
	^ localVersion
]

{ #category : #'as yet unclassified' }
GtLocalVersionExamples >> testPharoBaseMethodHasTimestamp [
	<gtExample>
	| method localVersion timeStamp |
	
	method := Object >> #at:.
	localVersion := method gtLocalVersions first.
	timeStamp := method gtLocalVersions first timeStamp.
	
	self assert: timeStamp notNil.
	self assert: timeStamp ~= DateAndTime new.
	
	^ localVersion
]

{ #category : #examples }
GtLocalVersionExamples >> twoVersionButtonsAcceptTheirRevisions [
	<gtExample>
	| method timestamp accepted previous changed version row scripter |
	method := GtPharoDummyOneObject >> #number.
	timestamp := method gtChangeRecords first timeStamp.
	accepted := OrderedCollection new.
	previous := MockObject new
			on: #sourceCode respond: 'number' , String cr , '	^ 1';
			on: #gtLoadWithUndo verify: [ accepted add: #previous ];
			yourself.
	changed := MockObject new
			on: #timeStamp respond: timestamp;
			on: #sourceCode respond: 'number' , String cr , '	^ 2';
			on: #timeStamp respond: timestamp;
			on: #gtLoadWithUndo verify: [ accepted add: #changed ];
			yourself.
	version := GtLocalVersion
			change: changed
			previousChange: previous
			currentMethod: method.
	row := GtLocalVersionElement new
			localVersion: version;
			yourself.
	row expander expand.
	scripter := BlScripter new
			extent: 800 @ 400;
			element: row;
			yourself.
	{GtDiffOldTextId -> #'local-version-element--accept-previous-change'.
		GtDiffNewTextId -> BlLocalVersionAcceptVersionButtonId}
		do: [ :pair | 
			| editor button |
			editor := (row query // pair key) anyOne.
			button := (row query // pair value) anyOne.
			self
				assert: button bounds inSpace left
				equals: editor bounds inSpace left + editor padding left.
			self assert: editor bounds inSpace right >= button bounds inSpace right.
			self assert: editor bounds inSpace bottom <= button bounds inSpace top.
			scripter clickStep: [ :step | step // pair value ] ].
	self assert: accepted asArray equals: #(previous changed).
	^ scripter
]
