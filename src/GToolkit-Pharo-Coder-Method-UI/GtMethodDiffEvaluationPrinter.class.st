Class {
	#name : #GtMethodDiffEvaluationPrinter,
	#superclass : #GtSourceCoderEvaluationResultDisplayer,
	#category : #'GToolkit-Pharo-Coder-Method-UI-Coder - Diff'
}

{ #category : #private }
GtMethodDiffEvaluationPrinter >> addAttributesFor: anEvaluationResult within: aTextInterval [
	| attribute |
	anEvaluationResult isSuccess ifFalse: [ ^ #() ].
	attribute := BrTextAdornmentDynamicAttribute new
			beAppend;
			stencil: [ :aPiece :aPane | 
				BrLabel new
					aptitude: BrGlamorousLabelAptitude new glamorousCodeFont;
					id: GtCoderPrintStringElementId;
					text: anEvaluationResult value printString;
					background: aPane theme status neutralBackgroundColor;
					margin: (BlInsets left: 4);
					padding: (BlInsets all: 2);
					beTinySize;
					fitContent ].
	self text
		attribute: attribute
		from: aTextInterval last
		to: aTextInterval last.
	^ {attribute}
]
