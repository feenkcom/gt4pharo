Extension { #name : #DebugSession }

{ #category : #'*GToolkit-Pharo-Coder-UI' }
DebugSession >> gtViewInterruptedStackFor: aView [
	<gtView>
	(self interruptedProcess isNil
		or: [ self interruptedProcess isSuspended not or: [ self interruptedContext isNil ] ])
		ifTrue: [ ^ aView empty ].
	^ aView explicit
		title: 'Interrupted stack' translated;
		priority: 108;
		stencil: [ | stack methodsCoder |
			self flag: 'Replace me with an implementation for a group of contexts!'.
			stack := self interruptedContext stack.
			methodsCoder := GtPharoMethodsCoder
					forItems: (stack collect: [ :aContext | aContext compiledCode method ]).
			methodsCoder coders
				withIndexDo: [ :methodCoder :index | 
					| pcRange |
					pcRange := self pcRangeForContext: (stack at: index).
					(methodCoder currentSourceText from: pcRange first to: pcRange last)
						attributes: {BlTextUnderlineAttribute new
									color: BrGlamorousColors errorBackgroundColor;
									beNotOverwritableByStyler} ].
			methodsCoder asCoderViewModel expandCoder: methodsCoder coders first ]
]

{ #category : #'*GToolkit-Pharo-Coder-UI' }
DebugSession >> gtViewSuspendedStackFor: aView [
	<gtView>
	(self interruptedProcess isNil or: [ self interruptedProcess isSuspended not ])
		ifTrue: [ ^ aView empty ].
	^ aView explicit
		title: 'Suspended stack' translated;
		priority: 108;
		stencil: [ | stack methodsCoder |
			self flag: 'Replace me with an implementation for a group of contexts!'.
			stack := self interruptedProcess suspendedContext stack.
			methodsCoder := GtPharoMethodsCoder
					forItems: (stack collect: [ :aContext | aContext compiledCode method ]).
			methodsCoder coders
				withIndexDo: [ :methodCoder :index | 
					| pcRange |
					pcRange := self pcRangeForContext: (stack at: index).
					(methodCoder currentSourceText from: pcRange first to: pcRange last)
						attributes: {BlTextUnderlineAttribute new
									color: BrGlamorousColors errorBackgroundColor;
									beNotOverwritableByStyler} ].
			methodsCoder asCoderViewModel expandCoder: methodsCoder coders first ]
]
