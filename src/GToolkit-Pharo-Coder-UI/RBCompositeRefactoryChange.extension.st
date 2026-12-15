Extension { #name : #RBCompositeRefactoryChange }

{ #category : #'*GToolkit-Pharo-Coder-UI' }
RBCompositeRefactoryChange >> gtApplyingChangesFor: aView [
	<gtView>
	^ aView explicit
		title: 'Applying changes';
		stencil: [ | pane changesElement applyButton progress |
			pane := BrVerticalPane new.
			pane matchParent.
			changesElement := GtFilteredChangesElement new.
			changesElement vFitContentLimited.
			changesElement changes: self.
			changesElement
				margin: (BlInsets
						top: 5
						left: 10
						bottom: 5
						right: 10).
			pane addChild: changesElement.
			pane addAptitude: (BrLayoutResizerAptitude new inherit: changesElement).
			progress := BrProgress new.
			progress aptitude: BrGlamorousProgressBarAptitude.
			progress
				margin: (BlInsets
						top: 5
						left: 10
						bottom: 15
						right: 10).
			progress
				constraintsDo: [ :c | 
					c horizontal matchParent.
					c vertical matchParent ].
			progress visibility: BlVisibility hidden.
			applyButton := BrButton new
					icon: BrGlamorousVectorIcons accept;
					beSmallSize;
					aptitude: BrGlamorousButtonWithIconAptitude new;
					label: 'Save';
					margin: (BlInsets
							top: 0
							left: 10
							bottom: 10
							right: 0);
					action: [ applyButton disable.
						self changesSize > 1 ifTrue: [ progress visibility: BlVisibility visible ].
						progress fraction: 0.
						(changesElement
							applyChangesWithProgress: [ :fraction | progress enqueueTask: (BlTaskAction new action: [ progress fraction: fraction ]) ])
							then: [ :undo | 
								pane
									enqueueTask: (BlTaskAction new
											action: [ progress visibility: BlVisibility hidden.
												applyButton enable ]) ] ];
					yourself.
			pane
				addChild: (BrHorizontalPane new
						vFitContent;
						hMatchParent;
						addChild: applyButton as: #applyButton;
						addChild: progress).
			pane ]
]

{ #category : #'*GToolkit-Pharo-Coder-UI' }
RBCompositeRefactoryChange >> recursivelyRemoveChange: aChange [
	self removeChange: aChange.
	changes do: [ :each | each recursivelyRemoveChange: aChange ]
]
