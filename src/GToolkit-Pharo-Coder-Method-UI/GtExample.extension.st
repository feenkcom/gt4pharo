Extension { #name : #GtExample }

{ #category : #'*GToolkit-Pharo-Coder-Method-UI' }
GtExample >> gtDependenciesGraphFor: aView [
	<gtView>
	^ aView mondrian
		title: 'Graph';
		priority: 50;
		painting: [ :m | 
			m nodes 
				stencil: [ :each |
					| element |
					element := BlElement new
						geometry: BlEllipseGeometry new;
						border: (BlBorder paint: Color black width: 2);
						size: 20@20;
						aptitude: (BrGlamorousWithExplicitTooltipAptitude new
							showDelay: 100 milliSeconds;
							hideDelay: 100 milliSeconds;
							preferredChildWeight: 1.0;
							content: [ 
								((GtPharoMethodCoder forExample: each) 
									asCoderViewModel expanded: true) asElement
										addAptitude: BrGlamorousPopoverPinnableAptitude new;
										addAptitude: BrGlamorousPopoverResizableAptitude new;
										hMatchParent ]).
					each = self ifTrue: [element background: (BrGlamorousColors primaryBorderColor)].
					element ];
				with: (self withDeepCollect: #directDependencies) asSet.
			m edges 
				fromNearestTightCircle;
				toNearestTightCircle;
				stencil: [ :each | 
					BlParabollaArcElement new curvatureFraction: 0.2;
						border: (BlBorder paint: (Color gray alpha: 0.2) width: 2);
						toHead: (BlArrowheadSimpleArrow new
							border: (BlBorder builder paint: (Color gray alpha: 0.2); width: 2; build))];
				connectToAll: #directDependencies.
			m layout horizontalTree. ]
]
