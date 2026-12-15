Extension { #name : #OCProgramNode }

{ #category : #'*GToolkit-Pharo-Coder-AddOns' }
OCProgramNode >> gtInterestingHighlightingIntervals [
	"return a collection of interesting intervals to highlight"
	^ {self start to: self stop}
]

{ #category : #'*GToolkit-Pharo-Coder-AddOns' }
OCProgramNode >> gtSourceCodeFor: aView [
	<gtView>
	self methodNode ifNil: [ ^ aView empty ].
	^ aView explicit
		title: 'Source code';
		priority: 10;
		actionButtonIcon: BrGlamorousVectorIcons browse
			tooltip: 'Browse'
			action: [ :aButton | self methodNode compiledMethod gtBrowseFrom: aButton ];
		stencil: [ (((self methodNode compilationContext
				ifNotNil: [ self methodNode compiledMethod ])
				ifNil: [ (GtPharoMethodCoder forNewMethod: Object)
						sourceCode: (GtCoderExplicitTextSource new text: self methodNode formattedCode) ]
				ifNotNil: [ GtPharoMethodCoder forMethod: self methodNode compiledMethod ])
				highlighter: (GtRBPatternHighlighter new ast: self);
				asExpandedOnlyElement) vFitContentLimited ]
]
