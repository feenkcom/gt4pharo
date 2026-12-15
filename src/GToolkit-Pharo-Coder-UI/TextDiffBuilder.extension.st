Extension { #name : #TextDiffBuilder }

{ #category : #'*GToolkit-Pharo-Coder-UI' }
TextDiffBuilder >> asElement [
	^ (GtDiffElement onDiff: self) aptitude: GtDiffShadowAptitude
]
