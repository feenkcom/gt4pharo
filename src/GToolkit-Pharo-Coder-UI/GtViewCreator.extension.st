Extension { #name : #GtViewCreator }

{ #category : #'*GToolkit-Pharo-Coder-UI' }
GtViewCreator >> showOn: anElement [
	anElement
		enqueueTask: [ | aptitude |
			aptitude := BrGlamorousWithExplicitTooltipAptitude
					content: [ | element coder |
						element := self asElement.
						coder := element userData at: #coder.
						coder addOns
							addContextAction: 'Inspect view' translated
								icon: BrGlamorousVectorIcons playinspect
								action: [ :aCoderUIModel :button | anElement phlow spawnObject: (self evaluateView: coder currentSourceString) ];
							addStyler: (GtViewStyler new object: self object).
						element width: 450.
						element
							when: BlElementRemovedFromSceneGraphEvent
							do: [ :event | anElement removeAptitude: aptitude ].
						element when: BlElementAddedToSceneGraphEvent do: [ :event | element ].
						element
							childWithId: GtSourceCoderEditorId
							ifFound: [ :editor | editor enqueueTask: [ editor requestFocus ] asBlTask ]
							ifNone: [  ].
						element ].
			aptitude hideDelay: nil.
			anElement addAptitude: aptitude.
			aptitude show ] asBlTask
]
