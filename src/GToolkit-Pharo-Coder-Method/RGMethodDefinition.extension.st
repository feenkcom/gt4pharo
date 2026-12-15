Extension { #name : #RGMethodDefinition }

{ #category : #'*GToolkit-Pharo-Coder-Method' }
RGMethodDefinition >> asGtPharoMethodCoder [
	"It is assumed that users wants to see the actual method in all cases."
	|methodCoder|
	
	methodCoder := GtPharoMethodCoder forSmallMethod: 
		(self method ifNil: [ self ]).
	self hasGtHighlighter ifTrue: [	
		methodCoder highlighter: self gtHighlighter ].
						
	^ methodCoder 
]
