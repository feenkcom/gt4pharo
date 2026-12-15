Extension { #name : #AbstractFileReference }

{ #category : #'*GToolkit-Pharo-Coder-Method-UI' }
AbstractFileReference >> gtPharoScriptFor: aView [
	<gtView>
	
	| parseableTonelTester tonelDefinitionGetter action |
	
	(self isFile and: [ self extension = 'st' or: [self extension = 'ph'] ]) ifFalse: [ ^ aView empty ].
	
	tonelDefinitionGetter := [ 
		self readStreamDo: [ :stream |
			TonelParser parseStream: stream ] ].
			
	parseableTonelTester := [
		[ tonelDefinitionGetter value notEmpty ]
			on: Error
			do: [ :error | false ] ].
			
	action := [
		parseableTonelTester value
			ifTrue: [ tonelDefinitionGetter value do: [ :each | each load ] ]
			ifFalse: [ self asFileReference fileIn ] ].
	
	^ aView explicit
		title: 'Script';
		priority: 1;
		stencil: [ 
			(GtPharoSnippetCoder new 
				forSource: (self readStreamDo: [ :s | s contents ]);
				subscribeToSystem;
				asExpandedOnlyElement) 
					vFitContentLimited ];
		actionButtonLabel: 'Run' 
			action: action;
		actionStencil: [ :tab | 
			BrButton new 
				aptitude: BrGlamorousButtonWithIconAptitude;
				label: 'Save';
				icon: BrGlamorousVectorIcons accept;
				action: [ | query newContents | 
					query := tab viewContentElement query // GtSourceCoderEditorId.
					newContents := query anyOne textualCoderViewModel styledText asString.
					self gtSaveContents: newContents ] ]
]
