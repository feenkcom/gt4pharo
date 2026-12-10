"
I exemplify the label of {{gtClass:GtPharoCompletionStrategy}} that highlights matches found by the Pharo index.
"
Class {
	#name : #GtPharoCompletionStrategyLabelExamples,
	#superclass : #Object,
	#category : #'GToolkit-Pharo-Completer-Examples'
}

{ #category : #examples }
GtPharoCompletionStrategyLabelExamples >> labelWithWordsHighlightsIndexMatches [
	<gtExample>
	<return: #BlText>
	| aText aPlainSize |
	aText := GtPharoCompletionStrategy new labelFor: 'printString' withWords: 'pS'.
	aPlainSize := (aText from: 2 to: 2) iterator attributes size.
	self assert: aText asString equals: 'printString'.
	self assert: (aText from: 1 to: 1) iterator attributes size > aPlainSize.
	self assert: (aText from: 6 to: 6) iterator attributes size > aPlainSize.
	^ aText
]

{ #category : #examples }
GtPharoCompletionStrategyLabelExamples >> matchingIntervalsUseIndex [
	<gtExample>
	<return: #GtPharoCompletionStrategy>
	| aStrategy |
	aStrategy := GtPharoCompletionStrategy new.
	self
		assert: (aStrategy matchingIntervalsIn: 'printString' matching: 'pS') isNotEmpty.
	^ aStrategy
]
