"
I am a refactoring for creating new classes. 

You can define the name, superclass, category and subclasses.

I am used by other refactorings that may create new classes, for example, RBSplitClassRefactoring.

My preconditions verify that I use a valid class name, that does not yet exists as a global variable, 
and the subclasses (if any) were direct subclasses of the superclass.
"
Class {
	#name : #RBAddClassRefactoring,
	#superclass : #RBClassRefactoring,
	#instVars : [
		'category',
		'superclass',
		'subclasses',
		'packageName',
		'tagName'
	],
	#category : #'GToolkit-Pharo-BaseRefactorings-Refactorings'
}

{ #category : #'instance creation' }
RBAddClassRefactoring class >> addClass: aName superclass: aClass subclasses: aCollection category: aSymbol [
	^ self new
		addClass: aName
		superclass: aClass
		subclasses: aCollection
		category: aSymbol
]

{ #category : #'instance creation' }
RBAddClassRefactoring class >> addClass: aName superclass: aClass subclasses: aCollection package: aPackageName tag: aTagName [
	^ (self
		addClass: aName
		superclass: aClass
		subclasses: aCollection
		category: nil)
		package: aPackageName tag: aTagName;
		yourself
]

{ #category : #'instance creation' }
RBAddClassRefactoring class >> model: aRBSmalltalk addClass: aName superclass: aClass subclasses: aCollection category: aSymbol [ 
	^ self new
		model: aRBSmalltalk;
		addClass: aName
			superclass: aClass
			subclasses: aCollection
			category: aSymbol;
		yourself
]

{ #category : #'instance creation' }
RBAddClassRefactoring class >> model: aRBNamespace addClass: aName superclass: aClass subclasses: aCollection package: aPackageName tag: aTagName [
	^ (self
		model: aRBNamespace
		addClass: aName
		superclass: aClass
		subclasses: aCollection
		category: nil)
		package: aPackageName tag: aTagName;
		yourself
]

{ #category : #initialization }
RBAddClassRefactoring >> addClass: aName superclass: aClass subclasses: aCollection category: aSymbol [
	self className: aName.
	superclass := self classObjectFor: aClass.
	subclasses := aCollection collect: [ :each | self classObjectFor: each ].
	category := aSymbol.
	packageName := nil.
	tagName := nil
]

{ #category : #preconditions }
RBAddClassRefactoring >> applicabilityPreconditions [
	| conds |
	conds := OrderedCollection new.
	conds
		add: ((RBCondition isMetaclass: superclass)
				errorMacro: 'Superclass must not be a metaclass') not.
	subclasses
		do: [ :each | 
			conds
				add: ((RBCondition isMetaclass: each)
						errorMacro: 'Subclass must <1?not :>be a metaclass') not.
			conds add: (RBCondition isImmediateSubclass: each of: superclass) ].
	conds add: (RBCondition isValidClassName: className).
	conds add: (RBCondition isGlobal: className in: self model) not.
	packageName
		ifNil: [ conds add: (RBCondition isSymbol: category).
			conds
				add: ((RBCondition withBlock: [ category isNotEmpty ])
						errorMacro: 'Invalid category name') ]
		ifNotNil: [ conds
				add: ((RBCondition withBlock: [ packageName isNotEmpty ])
						errorMacro: 'Invalid package name') ].
	^ self applicabilityPreconditionsFor: conds
]

{ #category : #transforming }
RBAddClassRefactoring >> basicTransform [
	<gtPharoPatch: #Pharo>
	self model
		defineClass: [ :aBuilder | self configureClassBuilder: aBuilder ];
		reparentClasses: subclasses to: (self model classNamed: className asSymbol)
]

{ #category : #transforming }
RBAddClassRefactoring >> configureClassBuilder: aBuilder [
	aBuilder
		superclassName: superclass name;
		name: className.
	packageName
		ifNil: [ aBuilder category: category asString ]
		ifNotNil: [ aBuilder
				package: packageName;
				tag: tagName ]
]

{ #category : #accessing }
RBAddClassRefactoring >> gtDescription [
	^ 'Add class ' , className
]

{ #category : #accessing }
RBAddClassRefactoring >> package: aPackageName tag: aTagName [
	packageName := aPackageName.
	tagName := aTagName isEmptyOrNil ifFalse: [ aTagName ]
]

{ #category : #transforming }
RBAddClassRefactoring >> privateTransform [
	self basicTransform
]

{ #category : #printing }
RBAddClassRefactoring >> storeOn: aStream [
	aStream nextPut: $(.
	self class storeOn: aStream.
	aStream
		nextPutAll: ' addClass: #';
		nextPutAll: className;
		nextPutAll: ' superclass: '.
	superclass storeOn: aStream.
	aStream nextPutAll: ' subclasses: '.
	subclasses asArray storeOn: aStream.
	packageName
		ifNil: [ aStream nextPutAll: ' category: '.
			category storeOn: aStream ]
		ifNotNil: [ aStream nextPutAll: ' package: '.
			packageName storeOn: aStream.
			aStream nextPutAll: ' tag: '.
			tagName storeOn: aStream ].
	aStream nextPut: $)
]

{ #category : #transforming }
RBAddClassRefactoring >> transform [
	self basicTransform
]
