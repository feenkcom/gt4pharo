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
