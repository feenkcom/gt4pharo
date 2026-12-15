Extension { #name : #Class }

{ #category : #'*GToolkit-Pharo-Coder-Method-UI' }
Class >> gtDefinitionFor: aView [

	<gtView>
	<gtClassView>
	^ aView explicit 
		title: 'Definition';
		priority: 20;
		stencil: [
			| aCoder anElement |
			aCoder := GtPharoBehaviorDefinitionSnippetCoder forBehavior: self.
			aCoder subscribeToSystem.
			anElement := aCoder asExpandedOnlyElement vFitContentLimited.
			anElement ]
]

{ #category : #'*GToolkit-Pharo-Coder-Method-UI' }
Class >> gtMethodsFor: aView [
	<gtView>
	^ aView explicit
		title: 'Methods';
		priority: 2;
		stencil: [ 
			| methodsCoder methodsCoderViewModel |
			methodsCoder := GtPharoStreamingMethodsCoder forBehavior: self.
			methodsCoderViewModel := GtPharoStreamingMethodsCoderViewModel new
				streamingCodersModel: methodsCoder;
				shouldExpandByDefault: false;
				shouldHaveHeaderByDefault: true.
			GtPharoStreamingMethodsCoderElement new
				streamingCodersViewModel: methodsCoderViewModel ]
]
