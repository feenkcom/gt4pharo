Extension { #name : #GtPharoMethodTestCaseErrorState }

{ #category : #'*GToolkit-Pharo-TestSuite-UI' }
GtPharoMethodTestCaseErrorState class >> color [
	^ BlTheme default status errorBackgroundColor
]

{ #category : #'*GToolkit-Pharo-TestSuite-UI' }
GtPharoMethodTestCaseErrorState class >> geometry [
	^ BlCircleGeometry new
]
