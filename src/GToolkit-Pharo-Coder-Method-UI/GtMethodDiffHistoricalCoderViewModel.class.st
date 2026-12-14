Class {
	#name : #GtMethodDiffHistoricalCoderViewModel,
	#superclass : #GtPharoMethodCoderViewModel,
	#category : #'GToolkit-Pharo-Coder-Method-UI-Coder - Diff'
}

{ #category : #'add-ons' }
GtMethodDiffHistoricalCoderViewModel >> computeAddOnsFuture [
	^ super computeAddOnsFuture
		map: [ :addOns | 
			self coderModel newAddOns
				ast: addOns ast;
				addStylers: addOns stylers;
				addShortcuts: (addOns shortcuts
						select: [ :shortcut | 
							(shortcut respondsTo: #isSafeForReadOnlyEditor)
								and: [ shortcut isSafeForReadOnlyEditor ] ]);
				addContextMenuActions: addOns contextMenuActions;
				markAsUpdated;
				yourself ]
]

{ #category : #'context menu' }
GtMethodDiffHistoricalCoderViewModel >> computeHeaderContextMenuAstAddOns [
	^ self coderModel newAddOns
]

{ #category : #'context menu' }
GtMethodDiffHistoricalCoderViewModel >> contextMenuItemsFutureFor: anEditorElement selecting: aFilter [
	^ super
		contextMenuItemsFutureFor: anEditorElement
		selecting: [ :action | 
			(action isKindOf: GtCoderContextMenuAction)
				and: [ action isSafeForReadOnlyEditor
						and: [ (action requiresSelectionInReadOnlyEditor not
								or: [ self selection isEmpty not ]) and: [ aFilter value: action ] ] ] ]
]

{ #category : #initialization }
GtMethodDiffHistoricalCoderViewModel >> initialize [
	super initialize.
	self allowsFixItActions: false.
	self preventSaveDueTo: #historicalMethodSource
]
