Extension { #name : #GtCreator }

{ #category : #'*GToolkit-Pharo-Coder-Method-UI' }
GtCreator >> asElement [
	| pane valueHolder newMethodElement coder |
	pane := BrVerticalPane new.
	pane padding: (BlInsets all: 10).
	pane hMatchParent.
	pane vFitContentLimited.
	valueHolder := ValueHolder new.
	coder := GtPharoMethodCoder forClass: self behavior source: source.
	coder protocol: #views.
	valueHolder contents: coder asCoderViewModel.
	valueHolder contents shouldHaveHeader: false.
	newMethodElement := GtPharoNewMethodCoderElement new
			hMatchParent;
			vFitContentLimited;
			selfObject: self object;
			behavior: self behavior;
			methodCoderViewModelValueHolder: valueHolder;
			onMethodCoderSaved: [ :event :viewModel | pane enqueueTask: [ pane fireEvent: BrContextMenuHideWish new ] asBlTask ];
			when: GtPhlowObjectToSpawn do: [ :aSpawnEvent | aSpawnEvent consumed: true ].
	pane userData at: #coder put: coder.
	pane addChild: newMethodElement.
	^ pane
]

{ #category : #'*GToolkit-Pharo-Coder-Method-UI' }
GtCreator >> asMenuItem [
	| coder coderViewModel menu |
	coder := GtPharoMethodCoder forClass: self behavior source: source.
	coder protocol: #views.
	coderViewModel := coder asCoderViewModel.
	coderViewModel selfObjectHolder: self selfObjectHolder.
	menu := GtPharoNewMethodCoderMenu new
		coderViewModel: coderViewModel;
		onMethodCoderSaved: [ :event :viewModel :element | ];
		onObjectToSpawn: [ :aSpawnEvent | ].
	^ BrMenuSubmenuItem new
		bePinSubmenuAction;
		hideOnClick: true;
		label: self label;
		submenu: menu;
		group: BrMenuItemGroupConfiguration refactoring
]
