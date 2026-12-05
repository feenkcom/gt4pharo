Extension { #name : #GtPharoMethodTestCaseErrorState }

{ #category : #'*GToolkit-Pharo-TestSuite-UI' }
GtPharoMethodTestCaseErrorState class >> color [
	^BlTheme default status errorBorderColor
]

{ #category : #'*GToolkit-Pharo-TestSuite-UI' }
GtPharoMethodTestCaseErrorState class >> geometry [
	^ BlCircleGeometry new
]
