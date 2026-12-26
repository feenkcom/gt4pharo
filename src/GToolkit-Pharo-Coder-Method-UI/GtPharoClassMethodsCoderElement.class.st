Class {
	#name : #GtPharoClassMethodsCoderElement,
	#superclass : #GtPharoStreamingMethodsCoderElement,
	#instVars : [
		'pendingMethodsStream',
		'pendingScrollTarget'
	],
	#category : #'GToolkit-Pharo-Coder-Method-UI-! Views'
}

{ #category : #'private - updating' }
GtPharoClassMethodsCoderElement >> finishLoadingMethods [
	| aScrollTarget |
	pendingMethodsStream := nil.
	aScrollTarget := pendingScrollTarget.
	pendingScrollTarget := nil.
	aScrollTarget ifNotNil: [ self updateScrollTarget: aScrollTarget ]
]

{ #category : #'private - updating' }
GtPharoClassMethodsCoderElement >> installCompiledMethods: compiledMethods for: aViewModel [
	| wasStreaming |
	wasStreaming := list itemsProvider == listItemsProvider.
	list
		items: (GtPharoMethodCoderViewModelsCollection
				compiledMethods: compiledMethods
				viewModel: aViewModel).
	wasStreaming ifTrue: [ listItemsProvider finish ]
]

{ #category : #'private - updating' }
GtPharoClassMethodsCoderElement >> onStreamingCodersViewModelChanged [
	pendingScrollTarget := nil.
	super onStreamingCodersViewModelChanged
]

{ #category : #'private - updating' }
GtPharoClassMethodsCoderElement >> scrollToTarget: aScrollTarget [
	| index |
	(list itemsProvider == listItemsProvider
		or: [ (aScrollTarget respondsTo: #applicableToCompiledMethod:) not ])
		ifTrue: [ ^ super scrollToTarget: aScrollTarget ].
	index := list itemsProvider currentItems indexOfScrollTarget: aScrollTarget.
	index > 0 ifTrue: [ list scrollToIndex: index offset: 0 ].
	^ AsyncFulfilledPromise new value: true
]

{ #category : #'private - updating' }
GtPharoClassMethodsCoderElement >> updateListItems [
	| aViewModel aMethodsStream aPreviousStream |
	aViewModel := self streamingCodersViewModel.
	aMethodsStream := aViewModel streamingCodersModel itemsStream terminatable.
	aPreviousStream := pendingMethodsStream.
	pendingMethodsStream := aMethodsStream.
	aPreviousStream ifNotNil: [ :each | each terminate ].
	list itemsProvider == listItemsProvider
		ifTrue: [ listItemsProvider stream: aViewModel coderViewModelsStream ].
	self
		enqueueTask: (BlEnqueuedFutureAction new
				name: 'Index filtered compiled methods';
				futureConfiguration: AsyncFutureExecutionConfiguration new userBackgroundPriority;
				action: aMethodsStream toArray;
				onSuccessEnqueueAction: [ :compiledMethods | 
					pendingMethodsStream == aMethodsStream
						ifTrue: [ self installCompiledMethods: compiledMethods for: aViewModel.
							self finishLoadingMethods ] ];
				onFailureEnqueueAction: [ pendingMethodsStream == aMethodsStream
						ifTrue: [ self useStreamingFallback.
							self finishLoadingMethods ] ])
]

{ #category : #'private - updating' }
GtPharoClassMethodsCoderElement >> updateScrollTarget: aScrollTarget [
	pendingMethodsStream
		ifNotNil: [ pendingScrollTarget := aScrollTarget.
			^ self ].
	super updateScrollTarget: aScrollTarget
]

{ #category : #'private - updating' }
GtPharoClassMethodsCoderElement >> useStreamingFallback [
	list itemsProvider == listItemsProvider ifTrue: [ ^ self ].
	listItemsProvider stream: self streamingCodersViewModel coderViewModelsStream.
	list itemsProvider: listItemsProvider
]
