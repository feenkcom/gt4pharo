Extension { #name : #RGMethodDefinition }

{ #category : #'*GToolkit-Pharo-Coder-Method-UI' }
RGMethodDefinition >> asBrMenu [
	^ GtPharoMethodCoderMenu new forMethod: self compiledMethod
]

{ #category : #'*GToolkit-Pharo-Coder-Method-UI' }
RGMethodDefinition >> asBrMenuWithSelfObjectHolder: aSelfObjectHolder [
	^ GtPharoMethodCoderMenu new 
		forMethod: self compiledMethod;
		selfObjectHolder: aSelfObjectHolder
]

{ #category : #'*GToolkit-Pharo-Coder-Method-UI' }
RGMethodDefinition >> asGtPharoMethodCoder [
	"It is assumed that users wants to see the actual method in all cases."
	|methodCoder|
	
	methodCoder := GtPharoMethodCoder forSmallMethod: 
		(self method ifNil: [ self ]).
	self hasGtHighlighter ifTrue: [	
		methodCoder highlighter: self gtHighlighter ].
						
	^ methodCoder 
]

{ #category : #'*GToolkit-Pharo-Coder-Method-UI' }
RGMethodDefinition >> gtDefaultInspectorTool [
	^ GtPhlowCompositeTool new
		addTool: (GtMethodDefinitionPhlowTool forMethodDefinition: self);
		addTool: super gtDefaultInspectorTool
]

{ #category : #'*GToolkit-Pharo-Coder-Method-UI' }
RGMethodDefinition >> gtSourceFor: aView [
	<gtView>
	<gtToolView>
	
	^ aView explicit
		title: 'Source';
		priority: 5;
		stencil: [ 
			self asGtPharoMethodCoder asExpandedOnlyElement vFitContentLimited ];
		actionButtonIcon: BrGlamorousVectorIcons browse
			tooltip: 'Browse method'
			action: [ :aButton | aButton phlow spawnTool: (GtMethodCoderTool compiledMethod: self method) ]
]
