Extension { #name : #Package }

{ #category : #'*GToolkit-ClassOrganizer' }
Package >> gtClassOrganizerFor: aView [
	<gtView>
	^ aView explicit
		title: 'Class organizer';
		priority: 45;
		question: 'Which classes in this package should move to another package or tag?';
		stencil: [ GtClassOrganizerElement new sourcePackage: self ]
]
