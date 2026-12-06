Class {
	#name : #GtPharoMethodTestCaseStateElementExamples,
	#superclass : #Object,
	#category : #'GToolkit-Pharo-TestSuite-Examples'
}

{ #category : #asserting }
GtPharoMethodTestCaseStateElementExamples >> assert: anElement backgroundColor: anExpectedRole [
	| aPaintColor |
	self assert: anElement background class equals: BlPaintBackground.
	self assert: anElement background paint class equals: BlColorPaint.
	aPaintColor := anElement background paint color.
	self assert: (aPaintColor isKindOf: BlThemeableColor).
	self
		assert: (aPaintColor blocResolveForTheme: anElement theme) == anExpectedRole
]

{ #category : #accessing }
GtPharoMethodTestCaseStateElementExamples >> basicStateElement [
	<gtExample>
	| anElement |
	anElement := GtPharoMethodTestCaseStateElement new.
	self assert: anElement testCase isNil.
	^ anElement
]

{ #category : #accessing }
GtPharoMethodTestCaseStateElementExamples >> passingTestCase [

	<gtExample>
	^ GtPharoMethodTestCaseExamples new passedOneUnitTestPharoMethodCoder
		  testCase
]

{ #category : #accessing }
GtPharoMethodTestCaseStateElementExamples >> stateElement_NotExecuted [
	<gtExample>
	| anElement aTestCase |
	anElement := self basicStateElement.
	aTestCase := self passingTestCase.
	aTestCase result: nil.
	anElement testCase: aTestCase.
	self assert: anElement testCase equals: aTestCase.
	self assert: anElement testResult isNil.
	self
		assert: anElement
		backgroundColor: anElement theme status notExecutedBackgroundColor.
	^ anElement
]

{ #category : #accessing }
GtPharoMethodTestCaseStateElementExamples >> stateElement_Success [
	<gtExample>
	| anElement aTestCase |
	anElement := self stateElement_NotExecuted.
	aTestCase := anElement testCase.
	BlUseAsyncFeatures disableDuring: [ aTestCase play ].
	self assert: anElement testCase isPassed.
	self
		assert: anElement
		backgroundColor: anElement theme status successBackgroundColor.
	^ anElement
]

{ #category : #examples }
GtPharoMethodTestCaseStateElementExamples >> statusMarkersUseThemeColors [
	<gtExample>
	<return: #BrHorizontalPane>
	| aPreview someStates |
	someStates := {{GtPharoMethodNotExecutedState.
				#notExecutedBackgroundColor}.
			{GtPharoMethodTestCaseSkippedState.
				#neutralBackgroundColor}.
			{GtPharoMethodTestCasePassedState.
				#successBackgroundColor}.
			{GtPharoMethodTestCaseFailureState.
				#failureBackgroundColor}.
			{GtPharoMethodTestCaseErrorState.
				#errorBackgroundColor}.
			{GtPharoMethodTestCaseNotPassedState.
				#failureBackgroundColor}.
			{GtPharoMethodNotExecutableTestCaseState.
				#paleErrorBackgroundColor}.
			{GtPharoMethodTestCaseUncompleteState.
				#incompleteBackgroundColor}}.
	aPreview := BrHorizontalPane new fitContent.
	{BrGlamorousLightTheme new.
		BrGlamorousDarkTheme new}
		do: [ :aTheme | 
			| aColumn |
			aColumn := BrVerticalPane new
					hExact: 152;
					vFitContent;
					cellSpacing: 4;
					padding: (BlInsets all: 8);
					theme: aTheme;
					background: aTheme default contentBackground.
			aPreview addChild: aColumn.
			aColumn
				addChild: (BrLabel new
						aptitude: BrGlamorousLabelAptitude;
						text: ((aTheme isKindOf: BrGlamorousLightTheme)
								ifTrue: [ 'Light theme' ]
								ifFalse: [ 'Dark theme' ])).
			someStates
				do: [ :aStateAndRole | 
					| aState anElement aRow |
					aState := aStateAndRole first.
					anElement := aState asElement.
					aRow := BrHorizontalPane new
							hMatchParent;
							vFitContent;
							alignCenterLeft;
							cellSpacing: 8;
							addChild: anElement;
							addChild: (BrLabel new
									aptitude: BrGlamorousLabelAptitude;
									text: aState label).
					aColumn addChild: aRow.
					self
						assert: anElement
						backgroundColor: (aTheme status perform: aStateAndRole second) ] ].
	^ aPreview
]
