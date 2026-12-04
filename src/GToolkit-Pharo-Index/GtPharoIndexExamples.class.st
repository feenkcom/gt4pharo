Class {
	#name : #GtPharoIndexExamples,
	#superclass : #Object,
	#category : #'GToolkit-Pharo-Index'
}

{ #category : #private }
GtPharoIndexExamples >> addClassVar [
	self class classInstaller new
		makeWithBuilder: (Smalltalk compiler
				evaluate: self class definitionString , '; sharedVariables: { #GtMessageSendIterator }')
]

{ #category : #examples }
GtPharoIndexExamples >> addInstVarRemovesUndeclaredReferences [
	<gtExample>
	[ ((Object << #FooBar)
		slots: {};
		package: self class package name) install.

	#FooBar asClass
		compile: 'accessAndWriteSlotA
	^ slotA := slotA '
		classified: 'accessing'.

	#FooBar asClass addSlot: #slotA.
	self
		assert: ((GtPharoIndex current allSendersOf: #runtimeUndeclaredReadInContext:)
				select: [ :each | each gtIsActive not ]) isEmpty.
	self
		assert: ((GtPharoIndex current allSendersOf: #runtimeUndeclaredWrite:inContext:)
				select: [ :each | each gtIsActive not ]) isEmpty.

	self
		assert: ((GtPharoIndex current allImplementersOf: #accessAndWriteSlotA)
				select: [ :each | each methodClass isObsolete ]) isEmpty ]
		ensure: [ #FooBar asClass removeFromSystem ]
]

{ #category : #private }
GtPharoIndexExamples >> addPoolVar [
	 self class classInstaller new
			makeWithBuilder: (Smalltalk compiler
					evaluate: self class definitionString , '; sharedPools: {GtPharoIndexExamplesPool}') 
]

{ #category : #examples }
GtPharoIndexExamples >> addingAndRemovingClassWords [
	<gtExample>
	| index names |
	index := GtPharoIndex new.
	Collection
		withAllSubclassesDo: [ :each | 
			index
				classAdded: (ClassAdded class: each) ].
	names := (index asyncClassNamesForWord: '') toArray wait.
	self assert: (names includes: 'OrderedCollection').
	self assert: (names includes: 'Array').
	Collection
		withAllSubclassesDo: [ :each | 
			index
				classRemoved: (ClassRemoved class: each ) ].
	self assert: (index asyncClassNamesForWord: '') toArray wait isEmpty.
	^ index
]

{ #category : #examples }
GtPharoIndexExamples >> addingAndRemovingDuplicateWords [
	<gtExample>
	| index selectors |
	index := GtPharoIndex new.
	index
		methodAdded: (MethodAdded method: Collection class >> #with:with:with:with:).
	selectors := (index asyncSelectorsForWord: 'withWithWithWith') toArray wait.
	self assert: selectors size equals: 1.
	self assert: (selectors includes: #with:with:with:with:).
	index
		methodRemoved: (MethodRemoved
				methodRemoved: Collection class >> #with:with:with:with:
				origin: Collection class ).
	selectors := (index asyncSelectorsForWord: '') toArray wait.
	self assert: selectors isEmpty.
	^ index
]

{ #category : #examples }
GtPharoIndexExamples >> addingWords [
	<gtExample>
	| index selectors |
	index := GtPharoIndex new.
	index methodAdded: (MethodAdded method: self class >> #dummyMethod).
	selectors := (index asyncSelectorsForWord: '') toArray wait.
	self assert: selectors size equals: 2.
	self assert: (selectors includes: 'dummyMethod').
	self assert: (selectors includes: 'printString').
	^ index
]

{ #category : #examples }
GtPharoIndexExamples >> anonymousClassMethodAddedIsIgnored [
	<gtExample>
	| index anonymousClass |

	index := GtPharoIndex new.
	anonymousClass := self class newAnonymousSubclass.
	anonymousClass compile: 'dummyMethod ^ self printString'.
	index methodAdded: (MethodAdded method: anonymousClass >> #dummyMethod).
	
	self assert: (index allImplementersOf: #dummyMethod) isEmpty.
	self assert: (index allSendersOf: #printString) isEmpty.
	
	^ index
]

{ #category : #examples }
GtPharoIndexExamples >> anonymousClassMethodRecompiledIsIgnored [
	<gtExample>
	| index anonymousClass |

	index := GtPharoIndex new.
	index methodAdded: (MethodAdded method: self class >> #dummyMethod).
	anonymousClass := self class newAnonymousSubclass.
	anonymousClass compile: 'dummyMethod ^ self printString'.
	index recompiledMethod: anonymousClass >> #dummyMethod.
	
	self 
		assert: (index allImplementersOf: #dummyMethod) asArray 
		equals: { self class >> #dummyMethod }.
	self 
		assert: (index allSendersOf: #printString) asArray 
		equals: { self class >> #dummyMethod }.
		
	^ index
]

{ #category : #examples }
GtPharoIndexExamples >> anonymousClassMethodRemovedKeepsIndexedMethod [
	"If Pharo announces methods removed from anonymous classes, but not methods added to them.
	The removal must not remove the indexed method that has the same selector."
	<gtExample>
	| index anonymousClass |

	index := GtPharoIndex new.
	index methodAdded: (MethodAdded method: self class >> #dummyMethod).
	anonymousClass := self class newAnonymousSubclass.
	anonymousClass compile: 'dummyMethod ^ self printString'.
	
	index
		methodRemoved: (MethodRemoved
				methodRemoved: anonymousClass >> #dummyMethod
				origin: anonymousClass).
				
	self 
		assert: (index allImplementersOf: #dummyMethod) asArray 
		equals: { self class >> #dummyMethod }.
	self 
		assert: (index allSendersOf: #printString) asArray 
		equals: { self class >> #dummyMethod }.
		
	^ index
]

{ #category : #examples }
GtPharoIndexExamples >> anonymousClassReflectiveMethodInstalledIsIgnored [
	<gtExample>
	| index anonymousClass oldMethod newMethod |

	index := GtPharoIndex new.
	index methodAdded: (MethodAdded method: self class >> #dummyMethod).
	anonymousClass := self class newAnonymousSubclass.
	anonymousClass compile: 'dummyMethod ^ self printString'.
	oldMethod := anonymousClass >> #dummyMethod.
	anonymousClass compile: 'dummyMethod ^ self printString size'.
	newMethod := anonymousClass >> #dummyMethod.
	index
		methodModified: (GtReflectiveMethodInstalled new
				oldMethod: oldMethod;
				newMethod: newMethod).
				
	self 
		assert: (index allImplementersOf: #dummyMethod) asArray 
		equals: { self class >> #dummyMethod }.
	self 
		assert: (index allSendersOf: #printString) asArray 
		equals: { self class >> #dummyMethod }.
	self assert: (index allSendersOf: #size) isEmpty.
	
	^ index
]

{ #category : #examples }
GtPharoIndexExamples >> checkGlobalAndClasses [
	<gtExample>
	self assert: (GtPharoIndex current globalCache includes: 'Transcript').
	self assert: (GtPharoIndex current classNameTree includes: 'Transcript') not.
	self assert: (GtPharoIndex current classNameTree includes: self class name).
	^ GtPharoIndex current
]

{ #category : #private }
GtPharoIndexExamples >> checkGtMessageSendIteratorRefs: aBoolean [
	| refs |
	GtMessageSendIterator printString.	"Create >1 refs in this method"
	self assert: GtMessageSendIterator isBehavior equals: aBoolean.
	refs := GtPharoIndex current
			globalVariableReferencesTo: (Object environment bindingOf: 'GtMessageSendIterator' asSymbol).
	self assert: (refs includes: thisContext method) equals: aBoolean.
	self assert: (refs allSatisfy: [ :each | each gtIsActive ])
]

{ #category : #accessing }
GtPharoIndexExamples >> checkInstalledMethod [
	<gtExample>
	| index event symbol originalMethod recompiledMethod |
	symbol := #runtimeUndeclaredReadInContext:.	"Having this causes the method to be recompiled when asking for the ast"
	originalMethod := thisContext method.
	index := GtPharoIndex new.
	event := MethodAdded method: originalMethod.
	originalMethod ast.
	index methodAdded: event.
	self assert: index selectorCache notInstalledMethods isEmpty.
	recompiledMethod := self class compiledMethodAt: originalMethod selector.
	event := MethodModified
			methodChangedFrom: recompiledMethod
			to: recompiledMethod
			oldProtocol: #accessing.
	recompiledMethod ast.
	index methodModified: event.
	self assert: index selectorCache notInstalledMethods isEmpty.
	^ index
]

{ #category : #examples }
GtPharoIndexExamples >> checkReferencesToClassCreatedFromUndeclared [
	<gtExample>
	| refs var |
	[ ((Object << #GtFoo1)
		slots: {};
		package: 'Foo') install.
	#GtFoo1 asClass compile: 'm1 
	^ GtFoo2'.
	((Object << #GtFoo2)
		slots: {};
		package: 'Foo') install.
	var := Smalltalk globals associationAt: #GtFoo2.
	refs := GtPharoIndex current globalVariableReferencesTo: var.
	self assert: (refs includes: thisContext method method).
	self assert: (refs includes: #GtFoo1 asClass >> #m1).
	refs := #GtFoo2 asClass gtReferences contents.
	self assert: (refs includes: #GtFoo1 asClass >> #m1) ]
		ensure: [ Smalltalk globals
				associationAt: #GtFoo1
				ifPresent: [ :assoc | assoc value removeFromSystem ].
			Smalltalk globals
				associationAt: #GtFoo2
				ifPresent: [ :assoc | assoc value removeFromSystem ].
			Undeclared removeKey: #GtFoo2 ifAbsent: [] ].
	refs := GtPharoIndex current globalVariableReferencesTo: var.
	self assert: (refs includes: thisContext method method).
	self assert: refs size = 1.
	^ refs
]

{ #category : #accessing }
GtPharoIndexExamples >> checkReferencesToClassCreatedFromUndeclaredInsideTrait [
	<gtExample>
	| refs var |
	
	[ Trait classInstaller
		make: [ :builder | 
			builder
				beTrait;
				name: #TGtFoo;
				slots: #();
				package: 'Foo';
				environment: Trait environment ].
	Object classInstaller
		make: [ :builder | 
			builder
				superclass: Object;
				name: #GtFoo1T;
				slots: #();
				sharedVariables: #();
				traitComposition: (Smalltalk globals at: #TGtFoo);
				package: 'Foo';
				environment: Object environment ].
	#TGtFoo asClass class
		compile: 'm1 
	^ GtFoo2T'.
	self assert: #GtFoo1T asClass class localMethods isEmpty.
	
	Object classInstaller
		make: [ :builder | 
			builder
				superclass: Object;
				name: #GtFoo2T;
				slots: #();
				package: 'Foo';
				environment: Object environment ].
		
	self assert: #GtFoo1T asClass class localMethods isEmpty.
	var := Smalltalk globals associationAt: #GtFoo2T.
	refs := GtPharoIndex current globalVariableReferencesTo: var.
	self assert: (refs includes: thisContext method method).
	self assert: (refs includes: (Smalltalk globals at: #TGtFoo) class >> #m1).
	refs := #GtFoo2T asClass gtReferences contents.
	self assert: (refs includes: (Smalltalk globals at: #TGtFoo) class >> #m1) ]
		ensure: [ Smalltalk globals
				associationAt: #GtFoo1T
				ifPresent: [ :assoc | assoc value removeFromSystem ].
			Smalltalk globals
				associationAt: #GtFoo2T
				ifPresent: [ :assoc | assoc value removeFromSystem ].
			Smalltalk globals
				associationAt: #TGtFoo
				ifPresent: [ :assoc | assoc value removeFromSystem ].
			Undeclared removeKey: #GtFoo2T ifAbsent: [  ] ].
	refs := GtPharoIndex current globalVariableReferencesTo: var.
	self assert: (refs includes: thisContext method method).
	self assert: refs size = 1.
	^ refs
]

{ #category : #examples }
GtPharoIndexExamples >> checkReflectiveMethodReferences [
	<gtExample>
	| node reflectiveMethod |
	node := GtReferencesPrefixTree new.
	reflectiveMethod := ReflectiveMethod on: Object >> #printString.
	node addReference: reflectiveMethod.
	self assert: node referencesCollection size equals: 1.
	1
		to: 10000
		do: [ :i | 
			node addReference: thisContext method.
			self assert: node referencesCollection size equals: i + 1 ].
	^ node
]

{ #category : #examples }
GtPharoIndexExamples >> checkRemovalsFromObsoleteClasses [
	<gtExample>
	| index refs method |
	index := GtPharoIndex current.
	refs := index selectorCache nodeFor: 'new'.
	self
		assert: refs references isDictionary
		description: 'Test should run on selector with large number of references'.
	[ ((Object << #FooBar)
		slots: {};
		package: self class package name) install.

	#FooBar asClass compile: 'foo ^Object new' classified: 'accessing'.
	method := #FooBar asClass >> #foo.
	self assert: (refs referencesCollection includes: method).
	self assert: (refs references includesKey: #FooBar) ]
		ensure: [ #FooBar asClass removeFromSystem ].
	self assert: (refs referencesCollection includes: method) not.
	self assert: (refs references includesKey: #FooBar) not.
	^ refs
]

{ #category : #examples }
GtPharoIndexExamples >> checkRenameClassUpdatesLargeReferences [
	<gtExample>
	| index refs method |
	index := GtPharoIndex current.
	refs := index selectorCache nodeFor: 'new'.
	self
		assert: refs references isDictionary
		description: 'Test should run on selector with large number of references'.
	[ ((Object << #FooBar)
		slots: {};
		package: self class package name) install.

	#FooBar asClass compile: 'foo ^Object new' classified: 'accessing'.
	method := #FooBar asClass >> #foo.

	self assert: (refs referencesCollection includes: method).
	self assert: (refs references includesKey: #FooBar).

	#FooBar asClass rename: #FooBar1.

	self assert: (refs referencesCollection includes: method).
	self assert: (refs references includesKey: #FooBar) not.
	self assert: (refs references includesKey: #FooBar1) ]
		ensure: [ (Smalltalk at: #FooBar1 ifAbsent: [ Smalltalk at: #FooBar ]) removeFromSystem ].
	self assert: (refs referencesCollection includes: method) not.
	self assert: (refs references includesKey: #FooBar) not.
	self assert: (refs references includesKey: #FooBar1) not.
	^ refs
]

{ #category : #examples }
GtPharoIndexExamples >> classReferenceInsideBlock [
	<gtExample>
	| refs |
	[ OrderedCollection new ] value.
	refs := GtPharoIndex current
			globalVariableReferencesTo: (self class environment bindingOf: ('Ordered' , 'Collection') asSymbol).
	self assert: (refs includes: thisContext method).
	^ refs
]

{ #category : #examples }
GtPharoIndexExamples >> classSideReshapeDoesNotCountClassTwice [
	"A class-side reshape announces the class as added again, but the class is still the same class"

	<gtExample>
	<return: #Symbol>
	| aName aPackageName aClass anIndex |
	aName := ('GtIndexReshape' , (UUID new asString36 first: 6)) asSymbol.
	aPackageName := 'GtIndexReshapeTemporary'.
	anIndex := GtPharoIndex current.
	[ aClass := self temporaryClassNamed: aName in: aPackageName.
	self assert: (anIndex globalCache weightOf: aName) equals: 1.

	aClass class instanceVariableNames: 'default'.
	self assert: (anIndex globalCache weightOf: aName) equals: 1.

	aClass addInstVarNamed: 'value'.
	self assert: (anIndex globalCache weightOf: aName) equals: 1 ]
		ensure: [ self removeTemporaryClassNamed: aName inPackage: aPackageName ].

	self assert: (anIndex globalCache includes: aName) not.
	^ aName
]

{ #category : #examples }
GtPharoIndexExamples >> classVarShadowsClass [
	<gtExample>
	| node originalWeight |
	node := GtPharoIndex current globalCache
			nodeFor: 'GtMessageSendIterator' asSymbol.
	originalWeight := node weight.
	[ self checkGtMessageSendIteratorRefs: true.
	self addClassVar.
	self assert: node weight + 2 equals: originalWeight.
	self checkGtMessageSendIteratorRefs: false.
	self removeClassVar.
	self assert: node weight equals: originalWeight.
	self checkGtMessageSendIteratorRefs: true ]
		ensure: [ (self class classVarNames includes: 'GtMessageSendIterator' asSymbol)
				ifTrue: [ self removeClassVar ] ].
	^ node
]

{ #category : #'examples - dummy environment' }
GtPharoIndexExamples >> dummyEnvironmentOneClassIsBalancedInIndex [
	<gtExample>
	^ self dummyEnvironmentWithPackages: 1 classes: 1
]

{ #category : #'examples - dummy environment' }
GtPharoIndexExamples >> dummyEnvironmentTwoClassesIsBalancedInIndex [
	<gtExample>
	^ self dummyEnvironmentWithPackages: 2 classes: 2
]

{ #category : #'examples - dummy environment' }
GtPharoIndexExamples >> dummyEnvironmentWithPackages: aPackageCount classes: aClassCount [
	"Create and remove a dummy environment and check that the index state of its selectors is the same as before"

	| aBefore anEnvironment anAfterCreate anAfterRemove aSelectors |
	aSelectors := #(#method1: #method2: #method1 #method2).
	aBefore := aSelectors collect: [ :each | self indexStateOf: each ].
	anEnvironment := GtPharoDummyEnvironment
			withPackages: aPackageCount
			classes: aClassCount.
	[ anAfterCreate := aSelectors collect: [ :each | self indexStateOf: each ].
	1
		to: aSelectors size
		do: [ :i | 
			| before after |
			before := aBefore at: i.
			after := anAfterCreate at: i.
			self assert: after second - before second equals: after third - before third.
			self assert: after first - before first >= (after second - before second) ] ]
		ensure: [ anEnvironment removeFromSystem ].
	anAfterRemove := aSelectors collect: [ :each | self indexStateOf: each ].
	self assert: anAfterRemove equals: aBefore.
	^ anAfterRemove
]

{ #category : #private }
GtPharoIndexExamples >> dummyMethod [
	^ self printString
]

{ #category : #examples }
GtPharoIndexExamples >> duplicateWordImplementers [
	<gtExample>
	| methods stream |
	stream := GtPharoIndex current asyncImplementersForWord: 'withWithWithWithWith'.
	methods := stream asyncSimilarCopy toArray wait.
	self assert: (methods includes: Collection class >> #with:with:with:with:with:).
	self assert: (methods includes: Collection class >> #with:with:with:with:) not.
	^ stream
]

{ #category : #examples }
GtPharoIndexExamples >> duplicateWordSelectors [
	<gtExample>
	| selectors stream |
	stream := GtPharoIndex current asyncSelectorsForWord: 'withWithWithWithWith'.
	selectors := stream asyncSimilarCopy toArray wait.
	self assert: (selectors includes: #with:with:with:with:with:).
	self assert: (selectors includes: #with:with:with:with:) not.
	^ stream
]

{ #category : #examples }
GtPharoIndexExamples >> implementer [
	<gtExample>
	| impls |
	impls := GtPharoIndex current implementersOf: thisContext method selector.
	self assert: (impls includes: thisContext method).
	^ impls
]

{ #category : #'examples - dummy environment' }
GtPharoIndexExamples >> indexStateOf: aSelector [
	"Answer the index node weight, the number of indexed implementers and the number of implementers found in the image"

	| aNode |
	aNode := GtPharoIndex current selectorCache nodeFor: aSelector.
	^ {aNode ifNil: [ 0 ] ifNotNil: [ :v | v weight ].
		aNode ifNil: [ 0 ] ifNotNil: [ aNode implementersCollection size ].
		(SystemNavigation default allImplementorsOf: aSelector) size}
]

{ #category : #accessing }
GtPharoIndexExamples >> lowercaseWordSearch [
	<gtExample>
	| results |
	results := (GtPharoIndex current asyncClassNamesForWord: 'prefixtr') toArray
			wait.	"assumes no classes have 'prefixtr' as a word"
	self assert: (results includes: #GtPrefixTree).
	^ results
]

{ #category : #examples }
GtPharoIndexExamples >> messageSendInsideBlock [
	<gtExample>
	| refs |
	[ 4 printString ] ensure: [  ].
	refs := GtPharoIndex current sendersOf: ('print' , 'String') asSymbol.
	self assert: (refs includes: thisContext method).
	^ refs
]

{ #category : #'examples - dummy environment' }
GtPharoIndexExamples >> methodRemovedWhileItsAdditionIsAnnouncedIsNotIndexed [
	"A subscriber of `MethodAdded` can remove the method while the addition is still being announced (`LeDatabaseClassStorage>>#renameTo:method:` does it). The index then receives the addition of a method that is no longer in its class and must not index it. The selector is built at runtime, so that this method does not reference it."

	<gtExample>
	| index selector owner aClass packageName |
	index := GtPharoIndex current.
	selector := ('gtIndexExamples' , 'MethodVanishedWhileAdded'
			, UUID new asString36) asSymbol.
	owner := Object new.
	packageName := 'GtIndexExamplesVanished' , UUID new asString36.
	aClass := Object
			subclass: ('GtIndexExamplesVanished' , UUID new asString36) asSymbol
			instanceVariableNames: ''
			classVariableNames: ''
			package: packageName.
	[ SystemAnnouncer uniqueInstance
		when: MethodAdded
		do: [ :anAnnouncement | 
			anAnnouncement selector == selector
				ifTrue: [ anAnnouncement method removeFromSystem ] ]
		for: owner.
	self
		assert: (index selectorCache nodeFor: selector) isNil
		description: 'The selector must not be indexed before the example'.
	aClass compile: selector asString , ' ^ 1' classified: 'examples'.
	self
		assert: (aClass includesSelector: selector) not
		description: 'The subscriber must have removed the method'.
	self
		assert: (index selectorCache nodeFor: selector) isNil
		description: 'A method that is no longer in its class must not be indexed' ]
		ensure: [ SystemAnnouncer uniqueInstance unsubscribe: owner.
			aClass isObsolete ifFalse: [ aClass removeFromSystem ].
			(PackageOrganizer default includesPackageNamed: packageName)
				ifTrue: [ packageName asPackage removeFromSystem ] ]
]

{ #category : #examples }
GtPharoIndexExamples >> noImplementers [
	<gtExample>
	| impls |
	impls := GtPharoIndex current implementersOf: ('abc123' , 'xyz789') asSymbol.
	self assert: impls isEmpty.
	^ impls
]

{ #category : #examples }
GtPharoIndexExamples >> noSenders [
	<gtExample>
	| refs |
	refs := GtPharoIndex current sendersOf: ('abc123' , 'xyz789') asSymbol.
	self assert: refs isEmpty.
	^ refs
]

{ #category : #examples }
GtPharoIndexExamples >> notAClassReference [
	<gtExample>
	| refs index|
	index := GtPharoIndex new.
	index addSendsFrom: thisContext method.
	super printString.
	[ super printString ] value.
	refs := index globalVariableReferencesTo: self class binding.
	self assert: (refs includes: thisContext method) not.
	^ refs
]

{ #category : #private }
GtPharoIndexExamples >> objectCentricLinkTarget [
	^ self printString
]

{ #category : #examples }
GtPharoIndexExamples >> objectCentricMetaLinkKeepsIndexConsistent [
	"A MetaLink installed for a single object compiles the method into an anonymous subclass,
	and uninstalling it removes the method from that subclass.
	The index must keep the original method and must not keep methods of the anonymous subclass."
	<gtExample>
	| index originalMethod weight object link |

	index := GtPharoIndex current.
	originalMethod := self class >> #objectCentricLinkTarget.
	weight := (index selectorCache nodeFor: #objectCentricLinkTarget) weight.
	object := self class new.
	link := MetaLink new
			metaObject: [ :aReceiver | 42 ];
			selector: #value:;
			arguments: #(receiver);
			control: #instead.
	[ originalMethod ast link: link forObject: object.
	self assert: object objectCentricLinkTarget equals: 42.
	self assert: self objectCentricLinkTarget equals: self printString ]
		ensure: [ link uninstall ].

	self assert: object class equals: self class.
	self
		assert: ((index selectorCache nodeFor: #objectCentricLinkTarget) ifNotNil: [ :aNode | aNode weight ])
		equals: weight.
	self assert: (index implementersOf: #objectCentricLinkTarget) asArray equals: { originalMethod }.
	self assert: ((index sendersOf: #printString) includes: originalMethod).
	self
		assert: ((index allSendersOf: #printString) anySatisfy: [ :each | each methodClass isAnonymous ])
		equals: false.
	self
		assert: ((index allSendersOf: #value:) anySatisfy: [ :each | each methodClass isAnonymous ])
		equals: false.
	^ index
]

{ #category : #examples }
GtPharoIndexExamples >> optimizedIfTrue [
	<gtExample>
	| refs |
	refs := GtPharoIndex current sendersOf: ('if' , 'True:') asSymbol.
	(refs includes: thisContext method) not ifTrue: [ self assert: false ].
	^ refs
]

{ #category : #examples }
GtPharoIndexExamples >> poolVarShadowsClass [
	<gtExample>
	| node originalWeight |
	node := GtPharoIndex current globalCache
			nodeFor: 'GtMessageSendIterator' asSymbol.
	originalWeight := node weight.
	[ self checkGtMessageSendIteratorRefs: true.
	self addPoolVar.
	self assert: node weight + 2 equals: originalWeight.
	self checkGtMessageSendIteratorRefs: false.
	self removePoolVar.
	self assert: node weight equals: originalWeight.
	self checkGtMessageSendIteratorRefs: true ]
		ensure: [ (self class sharedPoolNames includes: 'GtPharoIndexExamplesPool' asSymbol)
				ifTrue: [ self removePoolVar ] ].
	^ node
]

{ #category : #examples }
GtPharoIndexExamples >> recompileMethodUpdatesIndex [
	<gtExample>
	<timeLimit: 180000>
	| processes count time senders |
	senders := #runtimeUndeclaredReadInContext: gtSenders.
	count := senders size.
	processes := OrderedCollection new.
	GtPharoIndex current selectorCache notInstalledMethods isEmpty
		ifFalse: [ GtPharoIndex initializeCache ].
	senders
		do: [ :each | 
			processes
				add: ([ each ast.
					each ast.
					count := count - 1 ] newProcess
						priority: 30;
						yourself) ].
	time := Time millisecondClockValue + 5000.
	[ [ (Delay forMilliseconds: 1) wait.
	count > 0 and: [ Time millisecondClockValue < time ] ] whileTrue.
	processes do: #terminate ] fork.
	processes do: #resume.
	self assert: GtPharoIndex current selectorCache notInstalledMethods isEmpty
]

{ #category : #'examples - dummy environment' }
GtPharoIndexExamples >> recompiledAndRemovedDummyMethodsAreBalancedInIndex [
	<gtExample>
	| aSelectors aBefore anEnvironment aClasses aRecompiled aRemoved |
	aSelectors := #(#method1: #method2:).
	aBefore := aSelectors collect: [ :each | self indexStateOf: each ].
	anEnvironment := GtPharoDummyEnvironment withPackages: 2 classes: 2.
	[ aClasses := anEnvironment dummyPackages
			flatCollect: [ :each | each dummyClasses collect: #realClass ].
	aClasses do: [ :each | each compile: 'method2: a ^ a yourself' ].
	aRecompiled := aSelectors collect: [ :each | self indexStateOf: each ].
	aRecompiled
		do: [ :aState | 
			self assert: aState second equals: aState third.
			self assert: aState first >= aState second ].
	aClasses
		do: [ :each | 
			each removeSelector: #method2:.
			each compile: 'method2: a ^ a' ].
	aRemoved := aSelectors collect: [ :each | self indexStateOf: each ].
	aRemoved do: [ :aState | self assert: aState second equals: aState third ] ]
		ensure: [ anEnvironment removeFromSystem ].
	self
		assert: (aSelectors collect: [ :each | self indexStateOf: each ])
		equals: aBefore.
	^ aBefore
]

{ #category : #'examples - dummy environment' }
GtPharoIndexExamples >> recompilingSilentlyCompiledMethodKeepsSendsBalancedInIndex [
	"A silently compiled method is not indexed: recompiling it must not remove the sends it never added.
	Another class sends the selector too, otherwise the weight would stop at zero."

	<gtExample>
	| aSilentName aKeeperName aPackageName aSentSelector aWeightOf aSilent aKeeper |
	aSilentName := ('GtIndexRecompiled' , 'Silent') asSymbol.
	aKeeperName := ('GtIndexRecompiled' , 'Keeper') asSymbol.
	aPackageName := 'GtIndexRecompiled' , 'Package'.
	aSentSelector := ('gtIndexRecompiled' , 'SentSelector') asSymbol.
	aWeightOf := [ (GtPharoIndex current selectorCache nodeFor: aSentSelector)
			ifNil: [ 0 ]
			ifNotNil: [ :v | v weight ] ].
	[ aKeeper := self temporaryClassNamed: aKeeperName in: aPackageName.
	aKeeper
		compile: 'keep

	^ self ' , aSentSelector.
	self assert: aWeightOf value equals: 1.
	aSilent := self temporaryClassNamed: aSilentName in: aPackageName.
	aSilent
		compileSilently: 'probe

	^ self ' , aSentSelector
		classified: 'examples'.
	self assert: aWeightOf value equals: 1.
	aSilent
		compile: 'probe

	^ self ' , aSentSelector.
	self assert: aWeightOf value equals: 2.
	GtPharoCodeModifier current removeClass: aSilent.
	self assert: aWeightOf value equals: 1 ]
		ensure: [ self removeTemporaryClassNamed: aSilentName inPackage: aPackageName.
			self removeTemporaryClassNamed: aKeeperName inPackage: aPackageName ].
	self assert: aWeightOf value equals: 0.
	^ aSentSelector
]

{ #category : #examples }
GtPharoIndexExamples >> referenceInLiteralArray [
	<gtExample>
	| refs array |
	array := #(2 #(printString) 3).
	refs := GtPharoIndex current sendersOf: array second first.
	self assert: (refs includes: thisContext method).
	^ refs
]

{ #category : #private }
GtPharoIndexExamples >> removeClassVar [
	| definition |
	definition := self class definitionString
			copyReplaceAll: '#GtMessageSendIterator'
			with: ''.
	self class classInstaller new
		makeWithBuilder: (Smalltalk compiler evaluate: definition) 
]

{ #category : #private }
GtPharoIndexExamples >> removePoolVar [
	| definition |
	definition := self class definitionString
			copyReplaceAll: 'GtPharoIndexExamplesPool'
			with: ''.
	self class classInstaller new
			makeWithBuilder: (Smalltalk compiler evaluate: definition) 
]

{ #category : #examples }
GtPharoIndexExamples >> removeTemporaryClassNamed: aName inPackage: aPackageName [
	"Remove the class and make sure that the index does not keep a node of it, whatever the test result is"

	| aGlobalCache |
	Smalltalk globals at: aName ifPresent: [ :aClass | aClass removeFromSystem ].
	PackageOrganizer default
		packageNamed: aPackageName
		ifPresent: [ :aPackage | aPackage removeFromSystem ].
	aGlobalCache := GtPharoIndex current globalCache.
	(aGlobalCache nodeFor: aName)
		ifNotNil: [ :aNode | aGlobalCache remove: aName weight: aNode weight ]
]

{ #category : #examples }
GtPharoIndexExamples >> removedClassIsDroppedFromGlobalCache [
	"A class that does not exist anymore is not in the global cache, even if other methods still reference it"

	<gtExample>
	<return: #Symbol>
	| aName aPackageName aClass aUser anIndex |
	aName := ('GtIndexRemoved' , (UUID new asString36 first: 6)) asSymbol.
	aPackageName := 'GtIndexRemovedTemporary'.
	anIndex := GtPharoIndex current.
	[ aClass := self temporaryClassNamed: aName in: aPackageName.
	aUser := self temporaryClassNamed: (aName , 'User') asSymbol in: aPackageName.
	aUser compile: 'useIt ^ ' , aName.
	self assert: (anIndex globalCache weightOf: aName) equals: 2.

	aClass removeFromSystem.

	self assert: (Smalltalk globals includesKey: aName) not.
	self assert: (anIndex globalCache includes: aName) not ]
		ensure: [ self
				removeTemporaryClassNamed: (aName , 'User') asSymbol
				inPackage: aPackageName.
			self removeTemporaryClassNamed: aName inPackage: aPackageName ].
	^ aName
]

{ #category : #'examples - dummy environment' }
GtPharoIndexExamples >> removingClassTwiceKeepsIndexBalanced [
	"A class removed twice announces its removal twice: the index must not lower the weights twice."

	<gtExample>
	| aSelectors aBefore anEnvironment aClass |
	aSelectors := #(#method1: #method2: #method1 #method2).
	aBefore := aSelectors collect: [ :each | self indexStateOf: each ].
	anEnvironment := GtPharoDummyEnvironment withPackages: 1 classes: 1.
	[ aClass := anEnvironment anyDummyClass realClass.
	GtPharoCodeModifier current removeClass: aClass.
	self
		assert: (aSelectors collect: [ :each | self indexStateOf: each ])
		equals: aBefore.
	GtPharoCodeModifier current removeClass: aClass.
	self
		assert: (aSelectors collect: [ :each | self indexStateOf: each ])
		equals: aBefore ] ensure: [ anEnvironment removeFromSystem ].
	self
		assert: (aSelectors collect: [ :each | self indexStateOf: each ])
		equals: aBefore.
	^ aBefore
]

{ #category : #'examples - dummy environment' }
GtPharoIndexExamples >> removingClassTwiceKeepsSendsBalancedInIndex [
	"The second removal of a class must not lower the weight of the selectors sent by its methods.
	Another class sends the selector too, otherwise the weight would stop at zero."

	<gtExample>
	| aClassName aKeeperName aPackageName aSentSelector aWeightOf aBefore aClass aKeeper |
	aClassName := ('GtIndexTwiceRemoved' , 'Class') asSymbol.
	aKeeperName := ('GtIndexTwiceRemoved' , 'Keeper') asSymbol.
	aPackageName := 'GtIndexTwiceRemoved' , 'Package'.
	aSentSelector := ('gtIndexTwiceRemoved' , 'SentSelector') asSymbol.
	aWeightOf := [ (GtPharoIndex current selectorCache nodeFor: aSentSelector)
			ifNil: [ 0 ]
			ifNotNil: [ :v | v weight ] ].
	[ aKeeper := self temporaryClassNamed: aKeeperName in: aPackageName.
	aKeeper
		compile: 'keep

	^ self ' , aSentSelector.
	aBefore := aWeightOf value.
	self assert: aBefore equals: 1.
	aClass := self temporaryClassNamed: aClassName in: aPackageName.
	aClass
		compile: 'probe

	^ self ' , aSentSelector.
	self assert: aWeightOf value equals: aBefore + 1.
	GtPharoCodeModifier current removeClass: aClass.
	self assert: aWeightOf value equals: aBefore.
	GtPharoCodeModifier current removeClass: aClass.
	self assert: aWeightOf value equals: aBefore ]
		ensure: [ self removeTemporaryClassNamed: aClassName inPackage: aPackageName.
			self removeTemporaryClassNamed: aKeeperName inPackage: aPackageName ].
	self assert: aWeightOf value equals: 0.
	^ aBefore
]

{ #category : #'examples - dummy environment' }
GtPharoIndexExamples >> removingDummyEnvironmentAfterItsClassKeepsIndexBalanced [
	"Managed runs remove the dummy environment of an example that already removed its class"

	<gtExample>
	| aSelectors aBefore anEnvironment |
	aSelectors := #(#method1: #method2: #method1 #method2).
	aBefore := aSelectors collect: [ :each | self indexStateOf: each ].
	anEnvironment := GtPharoDummyEnvironment withPackages: 1 classes: 1.
	anEnvironment anyDummyClass realClass removeFromSystem.
	anEnvironment removeFromSystem.
	self
		assert: (aSelectors collect: [ :each | self indexStateOf: each ])
		equals: aBefore.
	^ aBefore
]

{ #category : #examples }
GtPharoIndexExamples >> removingWords [
	<gtExample>
	| index selectors |
	index := self addingWords.
	index
		methodRemoved: ( MethodRemoved 
			methodRemoved: self class >> #dummyMethod 
			origin: self class ).
	selectors := (index asyncSelectorsForWord: '') toArray wait.
	self assert: selectors size equals: 0.
	^ index
]

{ #category : #examples }
GtPharoIndexExamples >> reshapedClassIsDroppedFromGlobalCacheOnRemoval [
	"A class that was reshaped and removed afterwards does not stay in the global cache"

	<gtExample>
	<return: #Symbol>
	| aName aPackageName aClass anIndex |
	aName := ('GtIndexReshapedRemoved' , (UUID new asString36 first: 6)) asSymbol.
	aPackageName := 'GtIndexReshapedRemovedTemporary'.
	anIndex := GtPharoIndex current.
	[ aClass := self temporaryClassNamed: aName in: aPackageName.
	aClass class instanceVariableNames: 'default'.
	aClass class compile: 'default ^ default'.

	aClass removeFromSystem.

	self assert: (anIndex globalCache includes: aName) not ]
		ensure: [ self removeTemporaryClassNamed: aName inPackage: aPackageName ].
	^ aName
]

{ #category : #examples }
GtPharoIndexExamples >> specialSelector [
	<gtExample>
	| refs |
	refs := GtPharoIndex current sendersOf: ('++' first: 1 + 0) asSymbol.
	self assert: (refs includes: thisContext method).
	^ refs
]

{ #category : #examples }
GtPharoIndexExamples >> symbolIsAlsoClassReference [
	<gtExample>
	| refs |
	refs := GtPharoIndex current
			globalVariableReferencesTo: (self class environment bindingOf: #OrderedCollection).
	self assert: (refs includes: thisContext method).
	^ refs
]

{ #category : #examples }
GtPharoIndexExamples >> temporaryClassNamed: aName in: aPackageName [
	^ (Object << aName)
		package: aPackageName;
		install
]

{ #category : #accessing }
GtPharoIndexExamples >> wordSearchOrdering [
	<gtExample>
	| prefixTree wordTree results names words |
	prefixTree := GtPrefixTree new.
	wordTree := GtNamesPrefixTree new.
	names := #('OneTwoThreeFour' 'TwoThreeFourOne' 'ThreeFourOneTwo' 'FourOneTwoThree').
	words := #('one' 'two' 'three' 'four').
	prefixTree addAll: names.
	prefixTree add: 'One'.
	wordTree addAll: words.
	names
		do: [ :each | words do: [ :word | (wordTree nodeFor: word) addName: each ] ].
	(wordTree nodeFor: 'one') addName: 'One'.

	results := (GtPharoIndex current
			asyncNamesForWord: 'One'
			usingPrefixCache: prefixTree
			andWordCache: wordTree) toArray wait.
	self assert: results first = 'One'.
	self assert: results second = 'OneTwoThreeFour'.
	self assert: results size = 5.

	results := (GtPharoIndex current
			asyncNamesForWord: 'OneTwo'
			usingPrefixCache: prefixTree
			andWordCache: wordTree) toArray wait.
	self assert: results first = 'OneTwoThreeFour'.
	self assert: results last = 'TwoThreeFourOne'.
	self assert: results size = 4.

	results := (GtPharoIndex current
			asyncNamesForWord: 'ThreeOneTwo'
			usingPrefixCache: prefixTree
			andWordCache: wordTree) toArray wait.
	self assert: results first = 'ThreeFourOneTwo'.
	self assert: results size = 4.

	^ results
]
