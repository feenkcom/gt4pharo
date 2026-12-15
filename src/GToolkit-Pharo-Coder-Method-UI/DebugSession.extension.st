Extension { #name : #DebugSession }

{ #category : #'*GToolkit-Pharo-Coder-Method-UI' }
DebugSession >> gtViewInterruptedContextFor: aView [
	<gtView>
	(self interruptedProcess isNil
		or: [ self interruptedProcess isSuspended not or: [ self interruptedContext isNil ] ])
		ifTrue: [ ^ aView empty ].
	^ aView explicit
		title: 'Interrupted context';
		priority: 105;
		stencil: [ | methodCoder pcRange |
			methodCoder := GtPharoMethodCoder forMethod: self interruptedContext compiledCode  method.
			pcRange := self pcRangeForContext: self interruptedContext.
			(methodCoder currentSourceText from: pcRange first to: pcRange last)
				attributes: {BlTextUnderlineAttribute new
							color: BrGlamorousColors errorBackgroundColor;
							beNotOverwritableByStyler}.
			(methodCoder asCoderViewModel expanded: true) asElement ]
]
