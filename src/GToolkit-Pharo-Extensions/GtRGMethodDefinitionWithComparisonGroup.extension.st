Extension { #name : #GtRGMethodDefinitionWithComparisonGroup }

{ #category : #'*GToolkit-Pharo-Extensions' }
GtRGMethodDefinitionWithComparisonGroup >> gtItemsFor: aView [
	<gtView>
	^(aView list)
		title: 'Items';
		priority: 45;
		withMultipleSelection;
		items: [ self items ];
		itemStencil: [GtPhlowLabelWithIcon new];
		itemDataBinder: [:anElement :aMethod |
			anElement updateForMethod: aMethod ];
		send: [:oneOrMoreMethods :selectionIndexes |
			selectionIndexes size = 1
				ifTrue: [ oneOrMoreMethods ]
				ifFalse: [
					(GtRGMethodDefinitionWithComparisonGroup 
						withAll: oneOrMoreMethods)
							highlighter: self highlighter ] ]
]

{ #category : #'*GToolkit-Pharo-Extensions' }
GtRGMethodDefinitionWithComparisonGroup >> gtViewComparisonFor: aView [
	<gtView>
	^ aView explicit
		title: 'Comparison';
		priority: 3;
		stencil: [ | before after |
			before := self penultimateMethod.
			after := self lastMethod.
			(GtMethodDiffElement
				onBeforeCoder: (GtPharoMethodCoder
						forClass: before methodClass
						source: before sourceCode)
				afterCoder: (GtPharoMethodCoder
						forClass: after methodClass
						source: after sourceCode)
				using: GtSmaCCDiffSplitter forPharo)
				asScrollableDiffFromLabel: before name
				toLabel: after name ]
]

{ #category : #'*GToolkit-Pharo-Extensions' }
GtRGMethodDefinitionWithComparisonGroup >> gtViewMethodsFor: aView [
	<gtView>

	^ aView forward
		title: 'Methods';
		priority: 20;
		object: [
			GtSearchFixedMethodsFilter new 
				withDefinedMethodsFrom: items;
				highlighter: self highlighter;
				label: 'Methods'];
		view: #gtItemsFor: 
]
