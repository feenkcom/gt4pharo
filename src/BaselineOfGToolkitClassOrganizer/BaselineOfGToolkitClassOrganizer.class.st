Class {
	#name : #BaselineOfGToolkitClassOrganizer,
	#superclass : #BaselineOf,
	#category : #BaselineOfGToolkitClassOrganizer
}

{ #category : #baseline }
BaselineOfGToolkitClassOrganizer >> baseline: spec [
	<baseline>
	spec
		for: #common
		do: [ spec
				package: 'GToolkit-ClassOrganizer';
				group: 'default' with: #('GToolkit-ClassOrganizer') ].
	spec
		for: #needsPharoCoder
		do: [ spec
				baseline: 'GToolkit4Pharo'
					with: [ spec
							repository: 'github://feenkcom/gt4pharo:main/src';
							loads: #('GToolkit-Pharo-Coder-UI') ];
				package: 'GToolkit-ClassOrganizer'
					with: [ spec requires: #('GToolkit4Pharo') ] ].
	spec
		for: #needsSpotter
		do: [ spec
				baseline: 'GToolkitSpotter'
					with: [ spec
							repository: 'github://feenkcom/gtoolkit-spotter:main/src';
							loads: #('GToolkit-Spotter-Extensions') ];
				package: 'GToolkit-ClassOrganizer'
					with: [ spec requires: #('GToolkitSpotter') ] ]
]

{ #category : #accessing }
BaselineOfGToolkitClassOrganizer >> customProjectAttributes [
	^ Array
		streamContents: [ :attributes | 
			(self packageOrganizer hasPackage: 'GToolkit-Pharo-Coder-UI')
				ifFalse: [ attributes nextPut: #needsPharoCoder ].
			(self packageOrganizer hasPackage: 'GToolkit-Spotter-Extensions')
				ifFalse: [ attributes nextPut: #needsSpotter ] ]
]
