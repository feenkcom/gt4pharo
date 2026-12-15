Extension { #name : #GtPharoSyntaxExplainer }

{ #category : #'*GToolkit-Pharo-Coder-Method-UI' }
GtPharoSyntaxExplainer >> constructsList [
	| verticalContainer messageNodesGroup variableNodesGroup arrayNodesGroup literalValueNodesGroup otherNodesGroup sourceCode ast detectedConstructs |
	sourceCode := method sourceCode.
	ast := GtPharoParser parseWithErrors: sourceCode startingAt: GtPharoParser startingStateForMethod.
	detectedConstructs := GtPharoSyntaxExplanationStyler new style: sourceCode asRopedText ast: ast; detectedConstructs.
	verticalContainer := BrVerticalPane new
		fitContent;
		padding: (BlInsets all: 10).
	otherNodesGroup := self verticalGroupElement hExact: 80.
	#(PragmaNode ReturnNode BlockNode AssignmentNode CascadeNode CommentNode) do: [ :each |
			(detectedConstructs includes: each) 
				ifTrue: [ otherNodesGroup addChild: (self explanationLabelFor: each) ]
				ifFalse: [ otherNodesGroup addChild: (self regularLabelFor: each) ] ].
	messageNodesGroup := self verticalGroupElement.
	#(UnaryNode BinaryNode KeywordNode ) do: [ :each |
			(detectedConstructs includes: each) 
				ifTrue: [ messageNodesGroup addChild: (self explanationLabelFor: each) ]
				ifFalse: [ messageNodesGroup addChild: (self regularLabelFor: each) ] ].
	variableNodesGroup := self verticalGroupElement.
	#(TemporaryNode ArgumentNode GlobalNode SelfNode SuperNode ThisContextNode) do: [ :each |
			(detectedConstructs includes: each) 
				ifTrue: [ variableNodesGroup addChild: (self explanationLabelFor: each) ]
				ifFalse: [ variableNodesGroup addChild: (self regularLabelFor: each) ] ].
	arrayNodesGroup := self verticalGroupElement.
	#(ArrayNode LiteralArrayNode) do: [ :each |
			(detectedConstructs includes: each) 
				ifTrue: [ arrayNodesGroup addChild: (self explanationLabelFor: each) ]
				ifFalse: [ arrayNodesGroup addChild: (self regularLabelFor: each) ] ].
	literalValueNodesGroup := self verticalGroupElement.
	#(IntegerNode FloatNode CharacterNode SymbolNode StringNode) do: [ :each |
			(detectedConstructs includes: each) 
				ifTrue: [ literalValueNodesGroup addChild: (self explanationLabelFor: each) ]
				ifFalse: [ literalValueNodesGroup addChild: (self regularLabelFor: each) ] ].	
	
	verticalContainer addChildren: { 
		self horizontalGroupElement addChildren: {
			self groupLabelWithText: 'Messages'.
			self dividerBarElement.
			messageNodesGroup}.
		self horizontalGroupElement addChildren: {
			self groupLabelWithText: 'Variables'.
			self dividerBarElement.
			variableNodesGroup}.
		self horizontalGroupElement addChildren: {
			self groupLabelWithText: 'Arrays'.
			self dividerBarElement.
			arrayNodesGroup}.
		self horizontalGroupElement addChildren: {
			self groupLabelWithText: 'Literals'.
			self dividerBarElement.
			literalValueNodesGroup}.
		self horizontalGroupElement addChildren: {
			self groupLabelWithText: 'Others'.
			self dividerBarElement.
			otherNodesGroup}}.

	^ verticalContainer asScrollableElement 
		constraintsDo: [:c | c horizontal fitContent. c vertical matchParent.];
		background: Color white;
		aptitude: BrShadowAptitude new
]

{ #category : #'*GToolkit-Pharo-Coder-Method-UI' }
GtPharoSyntaxExplainer >> create [
	| mainContainer constructsContainer coderElement leftContainer rightContainer rightContainerLabel leftContainerLabel |
	
	mainContainer := BrHorizontalPane new
		matchParent;
		padding: (BlInsets all: 5).
	mainContainer explainer isExplanationHolder: true.
			
	leftContainer := BrVerticalPane new
		hFitContent;
		vMatchParent;
		padding: (BlInsets all: 5);
		margin: (BlInsets right: 20).
			
	rightContainer := BrVerticalPane new
		matchParent;
		padding: (BlInsets all: 5).

	tooltipsContainer := BrEditor new
		text: '' asRopedText;
		padding: (BlInsets all: 10);
		margin: (BlInsets top: 10 right: 0 bottom: 0 left: 0);
		constraintsDo: [ :c |
			c horizontal matchParent ];
		visibility: BlVisibility gone;
		border: (BlBorder paint: BrGlamorousColors textHighlightColor width: 2);
		aptitude: BrShadowAptitude + BrGlamorousEditorAptitude;
		vFitContent;
		background: BrGlamorousColors textHighlightColor.
	
	tooltipsTarget := BrButton new
		constraintsDo: [ :c | c ignoreByLayout ];
		size: 0 @ 0;
		elevation: (BlRelativeElevation elevation: 10);
		geometry: BlCircleGeometry new.

	constructsContainer := self constructsList.

	leftContainerLabel := (BrLabel new
		text: ('Pharo constructs:' asRopedText 
			glamorousRegularFont; 
			foreground: Color gray);
		aptitude: BrGlamorousLabelAptitude;
		hFitContent;
		margin: (BlInsets top: 0 right: 0 bottom: 5 left: 0)).
	rightContainerLabel := (BrLabel new
		text: ('Method:' asRopedText
			glamorousRegularFont; 
			foreground: Color gray);
		aptitude: BrGlamorousLabelAptitude;
		margin: (BlInsets top: 0 right: 0 bottom: 5 left: 5)).

	coder := GtPharoMethodCoder new forMethod: method.
	coder explanationLink: GtPharoSyntaxExplanationStyler new.
	coderElement := (coder asCoderViewModel expanded: true) asElement margin: (BlInsets all: 0).
	coderElement vMatchParent.

	leftContainer addChild: leftContainerLabel.
	leftContainer addChild: constructsContainer.

	rightContainer addChild: rightContainerLabel.
	rightContainer addChild: coderElement.
	rightContainer addChild: tooltipsContainer.

	mainContainer addChild: leftContainer.
	mainContainer addChild: rightContainer.

	^ mainContainer
]
