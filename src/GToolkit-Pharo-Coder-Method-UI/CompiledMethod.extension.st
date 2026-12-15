Extension { #name : #CompiledMethod }

{ #category : #'*GToolkit-Pharo-Coder-Method-UI' }
CompiledMethod >> gtSourceCodeFor: aView [
	<gtView>
	^ aView explicit
		title: 'Source';
		priority: 5;
		actionButtonIcon: BrGlamorousVectorIcons browse 
			tooltip: 'Browse method'
			action: [ :aButton | aButton phlow spawnTool: 
				(GtMethodCoderTool compiledMethod: self method) ];
		stencil: [
			(((GtPharoMethodCoder forSmallMethod: self) asCoderViewModel)
						withHeader;
						expanded: true;
						asExpandedOnlyElement) vFitContentLimited ].
]

{ #category : #'*GToolkit-Pharo-Coder-Method-UI' }
CompiledMethod >> gtViewNodesExplanationWithLinksFor: aView [
	<gtView>
	
	^ aView explicit
		title: 'Syntax explanation' translated;
		priority: 35;
		stencil: [ GtPharoSyntaxExplainer new forMethod: self ].
]
