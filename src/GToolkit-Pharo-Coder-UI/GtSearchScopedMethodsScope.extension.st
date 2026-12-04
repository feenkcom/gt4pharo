Extension { #name : #GtSearchScopedMethodsScope }

{ #category : #'*GToolkit-Pharo-Coder-UI' }
GtSearchScopedMethodsScope >> asFilterModelItem [
	^ GtFilterModelPluggableItem new
		icon: [ :aScope | aScope icon ];
		object: self
]

{ #category : #'*GToolkit-Pharo-Coder-UI' }
GtSearchScopedMethodsScope >> icon [
	^ (self gtSafeIconNamed: self gtIconName) ifNotNil: [ :v | v asElement ]
]
