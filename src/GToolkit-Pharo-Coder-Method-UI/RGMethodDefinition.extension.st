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
RGMethodDefinition >> gtDefaultInspectorTool [
	^ GtPhlowCompositeTool new
		addTool: (GtMethodDefinitionPhlowTool forMethodDefinition: self);
		addTool: super gtDefaultInspectorTool
]
