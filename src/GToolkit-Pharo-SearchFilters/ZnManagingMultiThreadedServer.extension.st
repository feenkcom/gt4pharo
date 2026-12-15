Extension { #name : #ZnManagingMultiThreadedServer }

{ #category : #'*GToolkit-Pharo-SearchFilters' }
ZnManagingMultiThreadedServer >> gtOptionsFor: aView [
	<gtView>
	^ aView forward 
		title: 'Options';
		priority: 50;
		object: [ | allBindings |
			allBindings := self localOptions allBindings.
			(((GtSearchInheritedMethodsFilter forClass: ZnManagingMultiThreadedServer)
					withSuperclassesUpTo: ZnServer)
				& (#optionAt:ifAbsent: gtReferences | #optionAt:ifAbsentPut: gtReferences)) contents 
					do: [ :each | | selector |
						selector := each selector.
						selector numArgs isZero ifTrue: [ 
							allBindings at: selector put: (self perform: selector) ] ].
			OrderedDictionary withAll: (allBindings associations sort: #key ascending) ];
		view: #gtTreeFor:
]
