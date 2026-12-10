Class {
	#name : #GtMethodDiffElement,
	#superclass : #GtDiffElement,
	#category : #'GToolkit-Pharo-Coder-Method-UI-Coder - Diff'
}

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

{ #category : #'instance creation' }
GtMethodDiffElement class >> onBeforeCoder: aBeforeCoder afterCoder: anAfterCoder [
	^ self
		onBeforeCoder: aBeforeCoder
		afterCoder: anAfterCoder
		using: GtCharacterGroupDiffSplitter words includeWhitespace
]

{ #category : #'instance creation' }
GtMethodDiffElement class >> onBeforeCoder: aBeforeCoder afterCoder: anAfterCoder using: aSplitter [
	| beforeText afterText change |
	beforeText := self styledTextFor: aBeforeCoder.
	afterText := self styledTextFor: anAfterCoder.
	change := GtDiffBuilder
			computeDifferencesFrom: beforeText asString
			to: afterText asString
			using: aSplitter.
	^ (self onChange: change)
		leftStyler: (GtFromTextStyler new sourceText: beforeText);
		rightStyler: (GtFromTextStyler new sourceText: afterText);
		yourself
]

{ #category : #private }
GtMethodDiffElement class >> styledTextFor: aCoder [
	| viewModel sourceText |
	viewModel := aCoder asCoderViewModel.
	sourceText := viewModel sourceText.
	sourceText isEmpty ifTrue: [ ^ sourceText ].
	viewModel stylers: viewModel addOns wait stylers.
	^ viewModel compositeStyler style: sourceText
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
