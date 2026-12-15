Extension { #name : #GtExampleWithResult }

{ #category : #'*GToolkit-Pharo-Coder-Method-UI' }
GtExampleWithResult >> gtSourceFor: aView [
	<gtView>
	self example ifNil: [ ^ aView empty ].
	self isMethodDefined ifFalse: [ ^ aView empty ].
	^ aView explicit
		title: 'Source';
		priority: 0;
		stencil: [ (GtPharoMethodCoder forExample: self) asExpandedOnlyElement vFitContentLimited ]
]
