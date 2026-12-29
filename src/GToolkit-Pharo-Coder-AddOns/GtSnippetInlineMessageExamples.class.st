Class {
	#name : #GtSnippetInlineMessageExamples,
	#superclass : #Object,
	#instVars : [
		'inlineValue'
	],
	#classVars : [
		'InlineSharedValue'
	],
	#category : #'GToolkit-Pharo-Coder-AddOns-Examples'
}

{ #category : #api }
GtSnippetInlineMessageExamples >> applyAndUndo [
	<gtExample>
	| r change undo |
	r := self knownReceiver.
	change := r changes changes last.
	undo := r changes execute.
	[ self assert: (self class includesSelector: #inlineValue).
	self assert: (self class includesSelector: #inlineValue:).
	self
		assert: change gtChangedObject currentSourceString
		equals: change newSource ] ensure: [ undo execute ].
	self assert: (self class includesSelector: #inlineValue) not.
	self assert: (self class includesSelector: #inlineValue:) not.
	self
		assert: change gtChangedObject currentSourceString
		equals: 'target incrementInlineValue'.
	^ change
]

{ #category : #api }
GtSnippetInlineMessageExamples >> cancelPreview [
	<gtExample>
	| c |
	c := self controllerFor: #incrementInlineValue known: true.
	c saveSource.
	c safelyExecute.
	c cancelRefactoring.
	self assert: c sourceText asString equals: 'target incrementInlineValue'.
	self assert: (self class includesSelector: #inlineValue) not.
	^ c
]

{ #category : #api }
GtSnippetInlineMessageExamples >> controllerFor: selector known: known [
	| source tree coder controller |
	source := 'target ' , selector.
	tree := GtPharoParser
			parse: source
			startingAt: GtPharoParser startingStateForStatement.
	coder := (GtPharoSnippetCoder forSource: source) asCoderViewModel.
	controller := known
			ifTrue: [ GtSnippetInlineMessageRefactoringController new
					messageNode: tree;
					implementorClass: self class;
					snippetClass: UndefinedObject ]
			ifFalse: [ GtSnippetUnknownReceiverInlineMessageRefactoringController new
					node: tree;
					implementor: self class ].
	^ controller
		sourceCoderViewModel: coder;
		documentId: coder documentId;
		yourself
]

{ #category : #api }
GtSnippetInlineMessageExamples >> incrementInlineValue [
	inlineValue := inlineValue + 1.
	^ inlineValue
]

{ #category : #api }
GtSnippetInlineMessageExamples >> inlineWithoutAccessors [
	<gtExample>
	| c |
	c := self controllerFor: #simpleInline known: true.
	c safelyExecute.
	self assert: c sourceText asString equals: '42'.
	^ c
]

{ #category : #api }
GtSnippetInlineMessageExamples >> knownReceiver [
	<gtExample>
	^ self
		previewFor: #incrementInlineValue
		known: true
		accessors: #(inlineValue inlineValue:)
		on: self class
]

{ #category : #api }
GtSnippetInlineMessageExamples >> playgroundSource [
	<gtExample>
	| source |
	source := (GtPharoMethodCoder forMethod: self class >> #simpleInline)
			inlinedPlaygroundSourceForReceiver: 'target'
			for: nil.
	self assert: source equals: '42'.
	^ source
]

{ #category : #api }
GtSnippetInlineMessageExamples >> previewFor: selector known: known accessors: selectors on: behavior [
	| c r vm changes attribute |
	c := self controllerFor: selector known: known.
	r := c refactoring.
	attribute := c createRefactoringChangesAttributeFor: r onCompletion: [  ].
	self assert: attribute showWhenCreated equals: known.
	vm := attribute createRefactoringsViewModel.
	self assert: (vm computeRefactoringsFrom: c) errorMessages isEmpty.
	changes := r changes changes.
	self assert: changes size equals: selectors size + 1.
	self
		assert: (changes allButLast
				collect: [ :each | 
					self assert: each changeClass equals: behavior.
					each selector ]) asSet
		equals: selectors asSet.
	self assert: (changes last isKindOf: GtSnippetSourceChange).
	self assert: changes last gtDiffChange notNil.
	self assert: (changes last newSource includes: $^) not.
	self assert: c sourceText asString equals: 'target ' , selector.
	^ r
]

{ #category : #api }
GtSnippetInlineMessageExamples >> readInlineSharedValue [
	^ InlineSharedValue + 1
]

{ #category : #api }
GtSnippetInlineMessageExamples >> simpleInline [
	^ 42
]

{ #category : #api }
GtSnippetInlineMessageExamples >> unknownReceiver [
	<gtExample>
	^ self
		previewFor: #readInlineSharedValue
		known: false
		accessors: #(inlineSharedValue inlineSharedValue:)
		on: self class class
]
