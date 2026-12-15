Extension { #name : #GtViewCreator }

{ #category : #'*GToolkit-Pharo-Coder-Method-UI' }
GtViewCreator >> variable [
	| ast |
	ast := GtPharoParser
			parseWithErrors: objectSource
			startingAt: GtPharoParser startingStateForMethodSequence.
	(ast isSequence and: [ ast statements size = 1 ])
		ifTrue: [ ast := ast statements first ].
	ast isVariable ifTrue: [ ^ ast variableName ].
	^ nil
]
