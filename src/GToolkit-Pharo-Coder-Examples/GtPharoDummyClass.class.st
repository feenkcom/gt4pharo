Class {
	#name : #GtPharoDummyClass,
	#superclass : #GtPharoDummy,
	#instVars : [
		'dummyPackage',
		'realClass',
		'className',
		'dummyMethods',
		'dummyClassMethods',
		'instVarNames',
		'classVariableNames',
		'classSlotNames'
	],
	#category : #'GToolkit-Pharo-Coder-Examples-Dummies'
}

{ #category : #accessing }
GtPharoDummyClass >> addDummyClassMethods: aCollectionOfDummyMethods [
	dummyClassMethods addAll: aCollectionOfDummyMethods.
	aCollectionOfDummyMethods do: [ :eachDummyMethod | eachDummyMethod dummyClass: self ]
]

{ #category : #accessing }
GtPharoDummyClass >> addDummyMethods: aCollectionOfDummyMethods [
	dummyMethods addAll: aCollectionOfDummyMethods.
	aCollectionOfDummyMethods do: [ :eachDummyMethod | eachDummyMethod dummyClass: self ]
]

{ #category : #'api - methods' }
GtPharoDummyClass >> anyDummyKeywordMethod [
	<return: #GtPharoDummyMethod>

	^ self dummyKeywordMethods anyOne
]

{ #category : #'api - methods' }
GtPharoDummyClass >> anyDummyUnaryClassMethod [
	<return: #GtPharoDummyMethod>

	^ self dummyUnaryClassMethods anyOne
]

{ #category : #'api - methods' }
GtPharoDummyClass >> anyDummyUnaryMethod [
	<return: #GtPharoDummyMethod>

	^ self dummyUnaryMethods anyOne
]

{ #category : #'api - inst vars' }
GtPharoDummyClass >> anyInstVarName [
	<return: #Symbol>

	^ self instVarNames anyOne
]

{ #category : #accessing }
GtPharoDummyClass >> className [
	^ className
]

{ #category : #accessing }
GtPharoDummyClass >> className: anObject [
	className := anObject
]

{ #category : #accessing }
GtPharoDummyClass >> classSlotNames [
	"The names of the instance variables of the class side"

	^ classSlotNames ifNil: [ #() ]
]

{ #category : #accessing }
GtPharoDummyClass >> classSlotNames: aCollectionOfSymbols [
	classSlotNames := aCollectionOfSymbols
]

{ #category : #accessing }
GtPharoDummyClass >> classVariableNames [
	^ classVariableNames ifNil: [ #() ]
]

{ #category : #accessing }
GtPharoDummyClass >> classVariableNames: aCollectionOfSymbols [
	classVariableNames := aCollectionOfSymbols
]

{ #category : #'api - methods' }
GtPharoDummyClass >> dummyClassMethods [
	^ dummyClassMethods
]

{ #category : #'api - methods' }
GtPharoDummyClass >> dummyKeywordMethods [
	^ self dummyMethods select: [ :each | each isKeyword ]
]

{ #category : #'api - methods' }
GtPharoDummyClass >> dummyMethods [
	^ dummyMethods
]

{ #category : #accessing }
GtPharoDummyClass >> dummyPackage [
	^ dummyPackage
]

{ #category : #accessing }
GtPharoDummyClass >> dummyPackage: anObject [
	dummyPackage := anObject
]

{ #category : #'api - methods' }
GtPharoDummyClass >> dummyUnaryClassMethods [
	^ self dummyClassMethods select: [ :each | each isUnary ]
]

{ #category : #'api - methods' }
GtPharoDummyClass >> dummyUnaryMethods [
	^ self dummyMethods select: [ :each | each isUnary ]
]

{ #category : #'gt-extensions' }
GtPharoDummyClass >> gtCoderFor: aView [
	<gtView>
	| aRealClass |

	(aRealClass := realClass) ifNil: [ ^ aView empty ].

	^ aView explicit
		title: 'Coder';
		priority: 5;
		stencil: [ GtCoderElement forClass: aRealClass ]
]

{ #category : #'gt-extensions' }
GtPharoDummyClass >> gtPackagesViewChildren [
	^ self dummyMethods , self dummyClassMethods
]

{ #category : #'gt-extensions' }
GtPharoDummyClass >> gtPackagesViewItemText [
	^ self className
]

{ #category : #initialization }
GtPharoDummyClass >> initialize [
	super initialize.
	
	dummyMethods := OrderedCollection new.
	dummyClassMethods := OrderedCollection new
]

{ #category : #accessing }
GtPharoDummyClass >> instVarNames [
	^ instVarNames
]

{ #category : #accessing }
GtPharoDummyClass >> instVarNames: anObject [
	instVarNames := anObject
]

{ #category : #accessing }
GtPharoDummyClass >> realClass [
	^ realClass
]

{ #category : #accessing }
GtPharoDummyClass >> realClass: anObject [
	realClass := anObject
]

{ #category : #removing }
GtPharoDummyClass >> removeFromSystem [
	"An example can remove the class itself. A managed run then removes the dummy environment again:
	removing the obsolete class once more would announce its removal twice."

	realClass ifNil: [ ^ self ].

	realClass isObsolete
		ifFalse: [ GtPharoCodeModifier current removeClass: realClass ].
	realClass := nil
]
