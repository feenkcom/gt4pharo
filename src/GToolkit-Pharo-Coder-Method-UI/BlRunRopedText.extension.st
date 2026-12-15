Extension { #name : #BlRunRopedText }

{ #category : #'*GToolkit-Pharo-Coder-Method-UI' }
BlRunRopedText >> gtStoreStringFor: aView [
	<gtView>
	^ aView explicit
		title: 'Store on';
		priority: 30;
		stencil: [ (GtPharoSnippetCoder new
				forSource: self storeString;
				format;
				subscribeToSystem;
				asExpandedOnlyElement) vFitContentLimited ];
		actionButtonIcon: BrGlamorousVectorIcons playinspect
			tooltip: 'Do it and go'
			action: [ :button | 
				button phlow
					spawnObject: (Smalltalk compiler evaluate: (String streamContents: [ :s | self storeOn: s ])) ];
		actionUpdateButton
]
