"
I examplify {{gtClass:GtCoderElement}} and its subclasses.

"
Class {
	#name : #GtCoderElementExamples,
	#superclass : #Object,
	#category : #'GToolkit-Pharo-Coder-Examples'
}

{ #category : #'examples - content element' }
GtCoderElementExamples >> basicContentElement [
	<gtExample>
	| anElement |
	anElement := GtCoderContentElement new.
	self assert: anElement navigationModel == GtCoderNavigationModel null.
	self assert: anElement childrenCount isZero.
	^ anElement
]

{ #category : #'examples - navigation model' }
GtCoderElementExamples >> basicNavigationModel [
	<gtExample>
	^ GtCoderNavigationPackagesTagsClassesModel new
]

{ #category : #'examples - playground' }
GtCoderElementExamples >> basicPlaygroundElement [
	<gtExample>
	| anElement |
	anElement := GtCoderPlaygroundElement new.
	self assert: anElement navigationModel == GtCoderNavigationModel null.
	self assert: anElement childrenCount equals: 2.
	^ anElement
]

{ #category : #'examples - toolbar' }
GtCoderElementExamples >> basicToolbarElement [
	<gtExample>
	| anElement |
	anElement := GtCoderToolbarElement new.
	self assert: anElement navigationModel == GtCoderNavigationModel null.
	self assert: anElement childrenCount equals: 1.
	^ anElement
]

{ #category : #'examples - coders' }
GtCoderElementExamples >> classCoder [
	<gtExample>
	^ GtPharoBehaviorCoder forClass: self class
]

{ #category : #'examples - coder element' }
GtCoderElementExamples >> coderElement [
	<gtExample>
	| anElement |
	anElement := GtCoderElement new.
	^ anElement
]

{ #category : #'examples - coder element' }
GtCoderElementExamples >> coderElementWithObject [
	<gtExample>
	| anElement |
	anElement := GtCoderElement forObject: self.
	^ anElement
]

{ #category : #'examples - content element' }
GtCoderElementExamples >> contentElementWithClass [
	<gtExample>
	| anElement |
	anElement := self basicContentElement.
	self pushClassCoderInto: anElement.
	self assert: anElement childrenCount equals: 1.
	^ anElement
]

{ #category : #'examples - content element' }
GtCoderElementExamples >> contentElementWithPackages [
	<gtExample>
	| anElement aModel |
	anElement := self basicContentElement.
	aModel := self basicNavigationModel.
	anElement navigationModel: aModel.
	anElement pushCoder: self packagesCoder.
	self assert: anElement navigationModel equals: aModel.
	self assert: anElement childrenCount equals: 1.
	^ anElement
]

{ #category : #private }
GtCoderElementExamples >> methodViewModelCountIn: aMethodsList [
	^ (aMethodsList parent streamingCodersViewModel instVarNamed: #coderViewModels)
		keys size
]

{ #category : #private }
GtCoderElementExamples >> objectMethodsListIn: aScripter [
	| methods |
	methods := (aScripter element
			allChildrenBreadthFirstSelect: [ :each | each isKindOf: GtPharoStreamingMethodsCoderElement ])
			first.
	^ methods childNamed: GtPharoStreamingMethodsCoderListId
]

{ #category : #'examples - scrolling' }
GtCoderElementExamples >> objectMethodsScrollbar [
	<gtExample>
	<return: #BlScripter>
	| scripter list scrollable methodCount |
	scripter := BlScripter new.
	scripter extent: 600 @ 400.
	scripter element: (GtCoderElement forClass: Object).
	list := self objectMethodsListIn: scripter.
	scrollable := list childNamed: #scrollable.
	methodCount := list parent streamingCodersViewModel compositeFilter size.
	scripter wait
		for: [ scrollable dataSource itemCount = methodCount
					and: [ scrollable computeVerticalScrollExtent > 0 ] ]
			timeout: 5 seconds;
		play.
	scripter
		checkStep: [ :aStep | 
			aStep
				label: 'The list creates view models for a small fraction of the matching methods';
				value: [ | viewModelCount |
						viewModelCount := self methodViewModelCountIn: list.
						viewModelCount > 0 and: [ viewModelCount < (methodCount / 4) ] ]
					equals: true ].
	scripter
		checkStep: [ :aStep | 
			aStep
				label: 'The initial thumb reflects the full filter result';
				// GtPharoStreamingMethodsCoderListId;
				id: #verticalScrollbar;
				id: #scrollbar;
				value: [ :aScrollbar | aScrollbar thumb height < (aScrollbar track height / 4) ]
					equals: true ].
	^ scripter
]

{ #category : #'examples - scrolling' }
GtCoderElementExamples >> objectMethodsScrollbarAfterFilterChange [
	<gtExample>
	<return: #BlScripter>
	| scripter list scrollable viewModel protocolFilter methodCount |
	scripter := self objectMethodsScrollbar.
	list := self objectMethodsListIn: scripter.
	scrollable := list childNamed: #scrollable.
	viewModel := list parent streamingCodersViewModel.
	protocolFilter := GtSearchMethodCategoryFilter
			forCategory: (Object protocolNameOfSelector: #=).
	scripter
		doStep: [ :aStep | 
			aStep
				label: 'Filter to the protocol of Object>>#=';
				action: [ viewModel addOrReplaceFilter: protocolFilter ] ].
	methodCount := viewModel compositeFilter size.
	scripter wait
		for: [ scrollable dataSource itemCount = methodCount
					and: [ scrollable dataSource scrollbarItemCount = methodCount ] ]
			timeout: 5 seconds;
		play.
	scripter
		checkStep: [ :aStep | 
			aStep
				label: 'The narrowed list fits without scrolling';
				value: [ scrollable computeVerticalScrollRange
							<= scrollable computeVerticalScrollExtent ]
					equals: true ].
	^ scripter
]

{ #category : #'examples - scrolling' }
GtCoderElementExamples >> objectMethodsScrollbarAfterScrolling [
	<gtExample>
	<return: #BlScripter>
	| scripter list scrollable viewModelCount visitedFraction |
	scripter := self objectMethodsScrollbar.
	list := self objectMethodsListIn: scripter.
	scrollable := list childNamed: #scrollable.
	viewModelCount := self methodViewModelCountIn: list.
	visitedFraction := viewModelCount / scrollable dataSource itemCount.
	scripter
		doStep: [ :aStep | 
			aStep
				label: 'Scroll halfway through the initially realized methods';
				action: [ scrollable scrollToPosition: viewModelCount // 2 offset: 0 ] ].
	scripter
		checkStep: [ :aStep | 
			aStep
				label: 'The thumb moves by a small fraction of the full track';
				// GtPharoStreamingMethodsCoderListId;
				id: #verticalScrollbar;
				id: #scrollbar;
				value: [ :aScrollbar | 
						| fraction |
						fraction := aScrollbar thumb position y
								/ (aScrollbar track height - aScrollbar thumb height).
						fraction > 0 and: [ fraction < visitedFraction ] ]
					equals: true ].
	^ scripter
]

{ #category : #examples }
GtCoderElementExamples >> objectMethodsScrollbarAfterSeekingToEnd [
	<gtExample>
	<return: #BlScripter>
	| scripter list scrollable scrollbar travel |
	scripter := self objectMethodsScrollbar.
	list := self objectMethodsListIn: scripter.
	scrollable := list childNamed: #scrollable.
	scrollbar := BrInfiniteScrollbarExamples new verticalScrollbarIn: list.
	travel := scrollbar height - scrollbar thumb height.
	scripter mouseMoveOver
		// GtPharoStreamingMethodsCoderListId;
		onBreadthFirstChildOfClass: BlVerticalScrollbarElement;
		id: #thumb;
		play.
	scripter mouseDown play.
	[ scripter mouseMove
		by: 0 @ 12;
		play.
	scripter mouseMove
		by: 0 @ (travel - 10);
		play ] ensure: [ scripter mouseUp play ].
	scripter
		checkStep: [ :aStep | 
			aStep
				label: 'The final filtered method is visible';
				value: [ | lastVisible |
						lastVisible := scrollable layout
								findFirstVisibleChildClosestToEndCompletelyVisible: false
								acceptPartiallyVisible: true.
						scrollable layout childPositionOf: lastVisible ]
					equals: scrollable dataSource scrollbarItemCount ].
	scripter
		checkStep: [ :aStep | 
			aStep
				label: 'Seeking to the end creates view models only around the visited rows';
				value: [ (self methodViewModelCountIn: list) < (scrollable dataSource itemCount / 4) ]
					equals: true ].
	^ scripter
]

{ #category : #'examples - scrollbar' }
GtCoderElementExamples >> objectMethodsScrollbarAfterThumbDrag [
	<gtExample>
	<return: #BlScripter>
	| scripter list scrollable scrollbar midpoint methodCount |
	scripter := self objectMethodsScrollbar.
	list := self objectMethodsListIn: scripter.
	scrollable := list childNamed: #scrollable.
	methodCount := scrollable dataSource itemCount.
	scrollbar := BrInfiniteScrollbarExamples new verticalScrollbarIn: list.
	midpoint := scrollbar track bounds inSpace center.
	scripter mouseMoveOver
		// GtPharoStreamingMethodsCoderListId;
		onBreadthFirstChildOfClass: BlVerticalScrollbarElement;
		id: #thumb;
		play.
	scripter mouseDown play.
	[ scripter mouseMove
		by: 0 @ 12;
		play.
	scripter mouseMove
		label: 'Drag the thumb halfway down the methods scrollbar track';
		to: midpoint;
		play ] ensure: [ scripter mouseUp play ].
	scripter
		checkStep: [ :aStep | 
			aStep
				label: 'The visible methods are near the middle of the result';
				value: [ scrollable findMinMaxChildLayoutPositions first
							between: methodCount / 4
							and: methodCount * 3 / 4 ]
					equals: true ].
	scripter
		checkStep: [ :aStep | 
			aStep
				label: 'The drag creates view models only for a small fraction of the methods';
				value: [ (self methodViewModelCountIn: list) < (methodCount / 4) ]
					equals: true ].
	^ scripter
]

{ #category : #'examples - scrollbar' }
GtCoderElementExamples >> objectMethodsScrollbarAfterTrackClick [
	<gtExample>
	<return: #BlScripter>
	| scripter list scrollable methodCount scrollbar |
	scripter := self objectMethodsScrollbar.
	list := self objectMethodsListIn: scripter.
	scrollable := list childNamed: #scrollable.
	methodCount := scrollable dataSource itemCount.
	scrollbar := BrInfiniteScrollbarExamples new verticalScrollbarIn: list.
	scripter mouseMove
		label: 'Move the pointer halfway down the methods scrollbar track';
		to: scrollbar track bounds inSpace center;
		play.
	scripter mouseDown play.
	scripter mouseUp play.
	scripter
		checkStep: [ :aStep | 
			aStep
				label: 'The visible methods are near the middle of the result';
				value: [ scrollable findMinMaxChildLayoutPositions first
							between: methodCount / 4
							and: methodCount * 3 / 4 ]
					equals: true ].
	scripter
		checkStep: [ :aStep | 
			aStep
				label: 'The click creates view models only for a small fraction of the methods';
				value: [ (self methodViewModelCountIn: list) < (methodCount / 4) ]
					equals: true ].
	^ scripter
]

{ #category : #'examples - coders' }
GtCoderElementExamples >> packagesCoder [
	<gtExample>
	^ GtPharoPackagesCoder forAllPackages
]

{ #category : #'examples - playground' }
GtCoderElementExamples >> playgroundElementWithClass [
	<gtExample>
	| anElement |
	anElement := self basicPlaygroundElement.
	self pushClassCoderInto: anElement.
	self assert: anElement childrenCount equals: 2.
	self assert: anElement children first class equals: GtCoderContentElement.
	self assert: anElement children first childrenCount isZero not.
	self assert: anElement receiver equals: self class.
	^ anElement
]

{ #category : #'examples - support' }
GtCoderElementExamples >> pushClassCoderInto: anElement [
	<gtExample>
	| aModel |
	aModel := self basicNavigationModel.
	anElement navigationModel: aModel.
	anElement pushCoder: self classCoder.
	self assert: anElement navigationModel equals: aModel.
	self assert: aModel selectedClass equals: self class.
]

{ #category : #'examples - toolbar' }
GtCoderElementExamples >> toolbarElementWithClass [
	<gtExample>
	| anElement |
	anElement := self basicToolbarElement.
	self pushClassCoderInto: anElement.
	self assert: anElement childrenCount equals: 1.
	^ anElement
]
