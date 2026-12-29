Class {
	#name : #GtInlineSnippetRefactoring,
	#superclass : #RBMethodRefactoring,
	#instVars : [
		'inlineRefactoring',
		'controller',
		'prepared'
	],
	#category : #'GToolkit-Pharo-Coder-AddOns-Refactoring - Method'
}

{ #category : #api }
GtInlineSnippetRefactoring >> gtDescription [
	^ controller refactoringName
]

{ #category : #api }
GtInlineSnippetRefactoring >> inline: aRefactoring for: aController [
	inlineRefactoring := aRefactoring.
	controller := aController.
	self model: aRefactoring model.
	prepared := false
]

{ #category : #api }
GtInlineSnippetRefactoring >> primitiveExecute [
	| source |
	prepared ifTrue: [ ^ self changes ].
	source := controller sourceText asString.
	self changes changes: OrderedCollection new.
	inlineRefactoring primitiveExecute.
	controller addedReturn ifTrue: [ self removeReturn ].
	self changes
		changes: (self changes gtBasicChanges
				reject: [ :change | 
					(change isKindOf: RBAddMethodChange)
						and: [ change selector = controller snippetSelector
								and: [ change changeClass = controller snippetClass ] ] ])
				asOrderedCollection.
	self changes
		addChange: (GtSnippetSourceChange new
				coder: controller sourceCoderViewModel
				from: source
				to: (controller refactoredSnippetCodeFrom: self)).
	prepared := true.
	^ self changes
]

{ #category : #api }
GtInlineSnippetRefactoring >> removeReturn [
	| cls ast |
	cls := self model classFor: controller snippetClass.
	ast := (cls methodFor: controller snippetSelector) ast.
	(ast body statements notEmpty and: [ ast body statements last isReturn ])
		ifFalse: [ ^ self ].
	ast body statements last replaceWith: ast body statements last value copy.
	cls compile: ast formattedCode classified: #accessing
]

{ #category : #api }
GtInlineSnippetRefactoring >> storeOn: aStream [
	aStream nextPutAll: self gtDescription
]
