Extension { #name : #GtPharoMethodTestCaseFailureState }

{ #category : #'*GToolkit-Pharo-TestSuite-UI' }
GtPharoMethodTestCaseFailureState class >> color [
	^BlTheme default status failureBorderColor
]

{ #category : #'*GToolkit-Pharo-TestSuite-UI' }
GtPharoMethodTestCaseFailureState class >> geometry [
	^ BlTriangleGeometry new beTop
]
