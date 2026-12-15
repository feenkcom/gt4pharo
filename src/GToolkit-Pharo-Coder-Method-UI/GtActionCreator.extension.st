Extension { #name : #GtActionCreator }

{ #category : #'*GToolkit-Pharo-Coder-Method-UI' }
GtActionCreator >> actionSourceAST [
	^ [ GtPharoParser
		parse: actionSource
		startingAt: GtPharoParser startingStateForMethodSequence ]
		on: Error
		do: [ :ex | ex return ]
]
