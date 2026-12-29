Class {
	#name : #GtSnippetSourceChange,
	#superclass : #RBRefactoryChange,
	#instVars : [
		'coderViewModel',
		'oldSource',
		'newSource'
	],
	#category : #'GToolkit-Pharo-Coder-AddOns-Refactoring - Method'
}

{ #category : #api }
GtSnippetSourceChange >> changeString [
	^ 'Update snippet'
]

{ #category : #api }
GtSnippetSourceChange >> coder: aViewModel from: aString to: anotherString [
	coderViewModel := aViewModel.
	oldSource := aString.
	newSource := anotherString
]

{ #category : #api }
GtSnippetSourceChange >> executeNotifying: aBlock [
	| undo |
	coderViewModel sourceText asString = oldSource
		ifFalse: [ self error: 'Snippet changed since preview' ].
	undo := self class new
			coder: coderViewModel
			from: newSource
			to: oldSource.
	coderViewModel
		sourceText: newSource asRopedText
		from: self
		synchronously: true.
	aBlock value.
	^ undo
]

{ #category : #api }
GtSnippetSourceChange >> gtChangedObject [
	^ coderViewModel coderModel
]

{ #category : #api }
GtSnippetSourceChange >> gtDiffChange [
	^ GtDiffBuilder
		computeDifferencesFrom: oldSource
		to: newSource
		using: GtCharacterGroupDiffSplitter words
]

{ #category : #api }
GtSnippetSourceChange >> newSource [
	^ newSource
]
