Extension { #name : #GtFilterExampleFailureState }

{ #category : #'*GToolkit-Pharo-TestSuite-UI' }
GtFilterExampleFailureState >> color [
	^ BlTheme default status failureBackgroundColor
]

{ #category : #'*GToolkit-Pharo-TestSuite-UI' }
GtFilterExampleFailureState >> geometry [
	^ BlTriangleGeometry new beTop
]
